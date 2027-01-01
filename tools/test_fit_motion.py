"""No decoder, media, engine or model required."""
import copy
import math
import unittest

import numpy as np

import fit_motion as fit


KEY = "a"*64


def example():
    part = dict(mesh=KEY, rest=dict(origin=[0, 0, 0], basis=np.eye(3).tolist()),
                markers=[dict(local=[x, .1, z]) for x in [-2, -1, .1, 1, 2] for z in [-.5, .5]],
                maxLift=.2, maxPitch=.10)
    rig = dict(format="scene-rig/1", projection="orthographic", width=1000, height=700,
               right=[70, 0, 0], down=[0, -56, 42], origin=[0, 0, 0],
               locks=dict(a=[-4, 0, -4], b=[4, 0, -4], c=[-4, 0, 4], d=[4, 0, 4], e=[0, 0, 4]),
               holdout="e", parts=dict(boat=part))
    base = fit.project_controls(rig)
    drift = [12., -7.]
    xy = fit.project(rig, fit.world(part, .082, -.041)) + drift
    one = dict(fixed=(base["fixed"] + drift).tolist(), boat=xy.tolist())
    receipt = dict(format="scene-points/1", fps=12, locks=list(rig["locks"]),
                   sources=dict(rig=KEY, reference=KEY, video=KEY),
                   frames=[copy.deepcopy(one) for _ in range(14)])
    return rig, receipt


def run(r, data):
    frames = fit.fit_points(r, data, KEY)
    return fit.bake(r, data["fps"], frames, data["sources"])["tracks"], frames


class TestRig(unittest.TestCase):
    def setUp(self):
        self.rig, self.data = example()

    def test_rigid(self):
        for row in self.data["frames"]:
            row["fixed"][1][0] += 30
            row["boat"][2] = None
        tracks, rows = run(self.rig, self.data)
        self.assertEqual(0, rows[0]["fixedAfter"])
        self.assertGreater(rows[0]["fixedBefore"], 12)
        self.assertEqual(tracks["boat"]["mesh"], KEY)
        self.assertEqual(tracks["boat"]["samples"], [[.082, -.041]]*14)

    def test_lost_locks_and_holdout(self):
        self.data["frames"][0]["fixed"][:3] = [None]*3
        self.data["frames"][1]["fixed"][-1][0] += 10
        self.data["frames"][2]["fixed"][0][0] += 50
        self.data["frames"][2]["fixed"][1][0] -= 50
        tracks, rows = run(self.rig, self.data)
        self.assertEqual(tracks["boat"]["first"], 3)
        self.assertEqual(len(tracks["boat"]["samples"]), 11)
        self.assertEqual(rows[1]["parts"]["boat"]["reason"], "camera")

    def test_no_bridging(self):
        self.data["frames"][6]["boat"][:5] = [None]*5
        tracks, rows = run(self.rig, self.data)
        self.assertEqual(rows[6]["parts"]["boat"]["reason"], "coverage")
        self.assertFalse(tracks)

    def test_neither_end_supported(self):
        self.data["frames"][0]["boat"][:4] = [None]*4
        self.assertEqual(run(self.rig, self.data)[0]["boat"]["first"], 1)

    def test_warp(self):
        for f in self.data["frames"]:
            for i, v in enumerate(f["boat"]):
                v[0] += 6*(-1)**i
        tracks, rows = run(self.rig, self.data)
        self.assertFalse(tracks)
        self.assertEqual(rows[1]["parts"]["boat"]["reason"], "deformation")

    def test_limits_and_rope(self):
        self.rig["parts"]["boat"]["maxPitch"] = .02
        self.assertFalse(run(self.rig, self.data)[0])
        part = self.rig["parts"]["boat"]
        part.update(maxPitch=.1, tether=dict(post=[2, 1, 0], socket=[2, 0, 0], length=.5))
        self.assertFalse(run(self.rig, self.data)[0])
        part["tether"]["length"] = 1.1
        self.assertTrue(run(self.rig, self.data)[0])

    def test_bad_input(self):
        for bad in (dict(format="x"), dict(sources={}), dict(frames=[]), dict(fps=math.nan),
                    dict(locks=list("edcba")), dict(camera=[0, 0])):
            with self.assertRaises(ValueError):
                fit.fit_points(self.rig, {**self.data, **bad}, KEY)
        with self.assertRaises(ValueError):
            fit.fit_points(self.rig, self.data, "b"*64)
        for p in ([0, 799], [-5, 80], [50, 50, 1], ["3", 1], [True, 20], [math.inf, 2]):
            self.data["frames"][0]["boat"][0] = p
            with self.assertRaises(ValueError):
                run(self.rig, self.data)
        self.data["frames"][0]["boat"] = []
        with self.assertRaises(ValueError):
            run(self.rig, self.data)

    def test_never_write_to_actors_or_geometry(self):
        self.data["frames"][0]["grid"] = [[0., 1.]]
        with self.assertRaises(ValueError):
            run(self.rig, self.data)

    def test_singular(self):
        self.rig["down"] = [0, 0, 70]
        for row in self.data["frames"]:
            row["fixed"] = fit.project_controls(self.rig)["fixed"].tolist()
        self.assertEqual(run(self.rig, self.data)[1][0]["parts"]["boat"]["reason"], "unobservable")

    def test_reference_safety(self):
        for bad in [dict(projection="perspective"), dict(parts={"fixed":{}}), dict(holdout="ghost")]:
            with self.assertRaises(ValueError):
                fit.project_controls({**self.rig, **bad})


if __name__ == "__main__":
    unittest.main()
