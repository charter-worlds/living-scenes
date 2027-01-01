"""Fit only rigid lift and local Z pitch from a locked orthographic shot.
OpenCV + NumPy offline. Output is plain data. The game needs neither dependency.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path

import numpy as np



def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def rotation(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def project(rig, xyz):
    a = np.array([rig["right"], rig["down"]])
    return (np.asarray(xyz) - rig["origin"]) @ a.T + [rig["width"]/2, rig["height"]/2]


def anchors(part):
    return np.array([m["local"] for m in part["markers"]])


def world(part, lift=0., pitch=0.):
    rest = part["rest"]
    return anchors(part) @ rotation(pitch).T @ rest["basis"] + rest["origin"] + [0, lift, 0]


def track(ref, image, points, cv2):
    """Fixed reference per frame prevents integration drift. Test both directions."""
    opt = dict(winSize=(21, 21), maxLevel=2, criteria=(3, 30, .01))
    p = points.astype(np.float32)
    q, good, _ = cv2.calcOpticalFlowPyrLK(ref, image, p, None, **opt)
    back, checked, _ = cv2.calcOpticalFlowPyrLK(image, ref, q, None, **opt)
    ok = (good[:, 0] & checked[:, 0]).astype(bool)
    ok &= np.linalg.norm(p - back, axis=1) <= 1.5
    for i in np.flatnonzero(ok):
        if (np.minimum(p[i], q[i]) < 8).any() or (np.maximum(p[i], q[i]) >= np.array(ref.shape[::-1])-8).any():
            ok[i] = False
            continue
        x = cv2.getRectSubPix(ref, (15, 15), tuple(p[i])).astype(float)
        y = cv2.getRectSubPix(image, (15, 15), tuple(q[i])).astype(float)
        x -= x.mean()
        y -= y.mean()
        ok[i] = np.linalg.norm(x) >= 45 and np.sum(x*y) > .60*np.linalg.norm(x)*np.linalg.norm(y)
    return q-p, ok


def camera(delta, ok, holdout):
    keep = ok.copy()
    keep[holdout] = False
    if keep.sum() < 3:
        return None
    center = np.median(delta[keep], axis=0)
    keep &= np.linalg.norm(delta-center, axis=1) < 1.75
    if keep.sum() < 3 or not ok[holdout]:
        return None
    center = np.median(delta[keep], axis=0)
    if np.linalg.norm(delta[holdout]-center) > 2.25:
        return None
    return center


def within(part, h, angle):
    if not (abs(h) <= part["maxLift"] and abs(angle) <= part["maxPitch"]):
        return False
    if "tether" in part:
        t = part["tether"]
        here = part["rest"]["origin"] + np.array([0, h, 0])
        here += np.array(part["rest"]["basis"]).T @ rotation(angle) @ t["socket"]
        return np.linalg.norm(here-t["post"]) <= t["length"]
    return True


def solve(rig, part, delta, ok):
    """Two constrained DOFs. Robust Gauss-Newton with an analytic Jacobian."""
    xyz = anchors(part)
    count = max(5, math.ceil(len(xyz)*.55))
    log = {"tracked": int(ok.sum())}
    def supported(mask):
        return (mask.sum() >= count and xyz[mask, 0].min() < 0 < xyz[mask, 0].max()
                and np.ptp(xyz[mask, 0]) >= .60*np.ptp(xyz[:, 0]))
    if not supported(ok):
        return dict(log, reason="coverage")
    a = np.array([rig["right"], rig["down"]])
    b = np.array(part["rest"]["basis"]).T
    local = xyz[ok]
    turn = local.copy()
    turn[:, 0], turn[:, 1], turn[:, 2] = -local[:, 1], local[:, 0], 0
    h, angle = 0., 0.
    for _ in range(6):
        rot = rotation(angle)
        predicted = (local @ rot.T - local) @ b.T @ a.T + h*a[:, 1]
        err = delta[ok] - predicted
        jac = np.stack([np.broadcast_to(a[:, 1], err.shape), turn @ rot.T @ b.T @ a.T], axis=2)
        weight = 1 / np.sqrt(np.maximum(1., np.linalg.norm(err, axis=1)/1.35))
        step, _, rank, _ = np.linalg.lstsq((jac*weight[:, None, None]).reshape(-1, 2),
                                           (err*weight[:, None]).reshape(-1), rcond=None)
        if rank < 2:
            return dict(log, reason="unobservable")
        h, angle = [float(x) for x in (step + [h, angle])]
    error = np.linalg.norm(delta - (world(part, h, angle)-world(part)) @ a.T, axis=1)
    log.update(lift=h, pitch=angle, residual=float(np.median(error[ok])))
    if not supported(ok & (error <= 2.5)) or log["residual"] > 1.75:
        log["reason"] = "deformation"
    elif not within(part, h, angle):
        log["reason"] = "limits"
    return log


def project_controls(rig):
    if rig["format"] != "scene-rig/1" or rig["projection"] != "orthographic":
        raise ValueError("This solver requires a calibrated orthographic shot")
    if len(rig["locks"]) < 4 or rig["holdout"] not in rig["locks"]:
        raise ValueError("Need three camera locks and an independent holdout")
    groups = {"fixed": project(rig, list(rig["locks"].values()))}
    for name, part in rig["parts"].items():
        if name in groups or len(part["markers"]) < 5:
            raise ValueError("Invalid part name or insufficient markers")
        groups[name] = project(rig, world(part))
    return groups


def measure(rig, ref, movie, cv2):
    expected = (rig["height"], rig["width"])
    if ref is None or ref.shape != expected:
        raise ValueError("Check reference dimensions")
    groups = project_controls(rig)
    points = np.concatenate(list(groups.values()))
    cap = cv2.VideoCapture(str(movie), cv2.CAP_FFMPEG, [cv2.CAP_PROP_N_THREADS, 1])
    frames = []
    try:
        fps = cap.get(cv2.CAP_PROP_FPS)
        if not cap.isOpened() or not 1 <= fps <= 240:
            raise ValueError("Expected a readable constant-rate clip")
        while True:
            ret, frame = cap.read()
            if not ret:
                break
            if frame.shape[:2] != expected:
                raise ValueError("Movie and rig dimensions differ")
            delta, ok = track(ref, cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY), points, cv2)
            row = {}
            start = 0
            for name, group in groups.items():
                row[name] = [(points[i] + delta[i]).tolist() if ok[i] else None
                             for i in range(start, start+len(group))]
                start += len(group)
            frames.append(row)
        if len(frames) < 2 or len(frames) != round(cap.get(cv2.CAP_PROP_FRAME_COUNT)):
            raise ValueError("Incomplete video")
    finally:
        cap.release()
    return fps, frames


def observations(rig, base, samples):
    if not isinstance(samples, list) or len(base) != len(samples):
        raise ValueError("Keep the marker order. Use null for an occluded point")
    delta = np.zeros_like(base)
    ok = np.zeros(len(base), dtype=bool)
    for i, point in enumerate(samples):
        if point is None:
            continue
        if (not isinstance(point, list) or len(point) != 2 or
                not all(type(v) in (int, float) and math.isfinite(v) for v in point)
                or not 0 <= point[0] < rig["width"] or not 0 <= point[1] < rig["height"]):
            raise ValueError("Expected a visible pixel pair or null")
        delta[i] = point-base[i]
        ok[i] = True
    return delta, ok


def fit_points(rig, receipt, rig_hash):
    """Numeric interface for a tracker or model. No media decoder needed."""
    required = {"format", "sources", "fps", "locks", "frames"}
    if (not isinstance(receipt, dict) or set(receipt) != required or
            receipt["format"] != "scene-points/1" or receipt["locks"] != list(rig["locks"])):
        raise ValueError("Bad point layout or camera lock order")
    sources = receipt["sources"]
    if (not isinstance(sources, dict) or set(sources) != {"rig", "reference", "video"} or
            sources["rig"] != rig_hash or not all(isinstance(v, str) and len(v) == 64 and
            all(c in "0123456789abcdef" for c in v) for v in sources.values())):
        raise ValueError("Expected rig fingerprint and source receipts")
    fps = receipt["fps"]
    if (type(fps) not in (int, float) or not 1 <= fps <= 240 or
            not isinstance(receipt["frames"], list) or not 2 <= len(receipt["frames"]) <= 100000):
        raise ValueError("Bad frame rate or duration")
    base = project_controls(rig)
    holdout = receipt["locks"].index(rig["holdout"])
    frames = []
    for index, samples in enumerate(receipt["frames"]):
        if not isinstance(samples, dict) or samples.keys() != base.keys():
            raise ValueError("Unexpected target or missing part")
        delta, ok = observations(rig, base["fixed"], samples["fixed"])
        shift = camera(delta, ok, holdout)
        row = {"frame":index, "parts":{}}
        if shift is not None:
            row["drift"] = shift.tolist()
            row["fixedBefore"] = float(np.linalg.norm(delta[holdout]))
            row["fixedAfter"] = float(np.linalg.norm(delta[holdout]-shift))
        for name, part in rig["parts"].items():
            delta, ok = observations(rig, base[name], samples[name])
            row["parts"][name] = (solve(rig, part, delta-shift, ok) if shift is not None
                                  else {"reason":"camera"})
        frames.append(row)
    return frames


def bake(rig, fps, frames, sources):
    """Only export sustained observations. No bridging across unverified poses."""
    tracks = {}
    for name, part in rig["parts"].items():
        runs = [[]]
        for row in frames:
            m = row["parts"][name]
            if "reason" in m:
                runs.append([])
            else:
                runs[-1].append([row["frame"], m["lift"], m["pitch"]])
        best = max(runs, key=len)
        if len(best) < max(5, math.ceil(.75*fps)+1):
            continue
        # Symmetric 45 ms filter. Restrict to measured intervals, validate again.
        k = np.asarray(best)
        times = k[:, 0]/fps
        values = []
        for t in times:
            w = np.exp(-.5*((times-t)/.045)**2)
            w[np.abs(times-t) > .14] = 0
            h, angle = np.average(k[:, 1:], weights=w, axis=0)
            if not within(part, h, angle):
                break
            values.append([round(float(h), 8), round(float(angle), 8)])
        if len(values) == len(best):
            tracks[name] = {"mesh":part["mesh"], "first":best[0][0], "samples":values}
    return {"format":"scene-motion/1", "fps":fps, "sources":sources, "tracks":tracks}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("rig", "out", "report"):
        parser.add_argument("--"+name, type=Path, required=True)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--points", type=Path, help="consume a scene-points/1 file")
    mode.add_argument("--video", type=Path, help="measure a constant-rate shot")
    parser.add_argument("--reference", type=Path)
    parser.add_argument("--save-points", type=Path)
    parser.add_argument("--only", help="export just one named binding")
    args = parser.parse_args()
    rig = json.loads(args.rig.read_text(encoding="utf-8"))
    if args.only and args.only not in rig["parts"]:
        parser.error("Unknown binding")
    if args.points:
        if args.reference or args.save_points:
            parser.error("--reference and --save-points require video mode")
        data = json.loads(args.points.read_text(encoding="utf-8"))
    else:
        if not args.reference:
            parser.error("Video mode needs an independent --reference")
        import cv2
        cv2.setNumThreads(1)
        cv2.ocl.setUseOpenCL(False)
        sources = {k:digest(getattr(args, k)) for k in ("rig", "reference", "video")}
        fps, rows = measure(rig, cv2.imread(str(args.reference), 0), args.video, cv2)
        data = dict(format="scene-points/1", fps=fps, sources=sources, locks=list(rig["locks"]), frames=rows)
    frames = fit_points(rig, data, digest(args.rig))
    if args.save_points:
        args.save_points.write_text(json.dumps(data, allow_nan=False, separators=(",", ":"))+"\n")
    fps, sources = data["fps"], data["sources"]
    clip = bake(rig, fps, frames, sources)
    if args.only:
        clip["tracks"] = {k:v for k,v in clip["tracks"].items() if k == args.only}
    print((args.video or args.points).name, fps, len(frames), "frames")
    for key in ("fixedBefore", "fixedAfter"):
        v = [r[key] for r in frames if key in r]
        print(key, len(v), np.round(np.percentile(v, [50, 95]), 3) if v else "missing")
    from collections import Counter
    for name in rig["parts"]:
        entries = [r["parts"][name] for r in frames]
        tr = clip["tracks"].get(name, {})
        print(name, Counter(e.get("reason", "ok") for e in entries), "kept", tr.get("first"), len(tr.get("samples", [])))
    args.report.write_text(json.dumps(dict(fps=fps, sources=sources, frames=frames), allow_nan=False, indent=2)+"\n")
    args.out.write_text(json.dumps(clip, allow_nan=False, separators=(",", ":"))+"\n")
    return 0 if clip["tracks"] else 2


if __name__ == "__main__":
    raise SystemExit(main())
