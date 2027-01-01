# Saving motion on scenery

A moored boat is a useful first case. It can rise and pitch. Its planks should keep their shape, its lamp should move with the hull and its mooring should stay tied. Start with a mesh that already fits the scene. Decide which motions are possible before measuring them.

This experimental path supports one locked orthographic camera, a constant sample rate and two channels per rigid pivot. It fits world Y lift in meters and local Z pitch in radians. One orthographic view leaves depth unresolved. Sway across the image, camera zoom, parallax and changes of shape can contaminate or invalidate the fit. Check the actual shot and a known-motion control before accepting a take.

## Bind once

Place a Node3D pivot at the wanted rotation center. Use local X along the long axis, Y up and Z across. Use uniform scale. Parent the mesh and any rigid fittings to the pivot. With both nodes in the tree in their reference pose, call `mesh_binding.gd` from the Godot add-on.

```gdscript
var kit = preload("res://addons/living_scenes/mesh_binding.gd")
var part = kit.capture(pivot, mesh_instance, marks, .18, .06)
```

Give `marks` at least five well-spaced controls spanning both ends of the pivot. A Vector3 in pivot space snaps to the nearest triangle corner. To place one inside a face use `{"triangle":12,"barycentric":[.25,.25,.5]}`. Indices refer to `Mesh.get_faces()` in triples. Save the returned mesh fingerprint, ordered markers and bind pose together. The fingerprint includes quantized vertex order, mesh-to-pivot transform and instance scale. Moving the pivot and mesh together preserves this key. Capture a new reference for a new shot.

## Three files

1. `scene-rig/1` describes the trusted scene and camera. Set width and height in pixels, projection to `orthographic`, origin to the world point at image center or camera position, and right and down to the camera axes scaled to pixels per meter. A world point projects to image center plus its relative position dotted with each axis. Supply a `locks` dictionary of distributed fixed world points and a `holdout` key excluded from the translation fit. Supply at least four fixed points in total, ideally six or more. Each entry of `parts` comes from capture. Optional `tether` holds a local socket, world post and maximum length. Optional `surface` is fixed registration geometry.
2. `scene-points/1` holds observations. Preserve the ordered lock names in `locks`, the rig's marker ordering per part, `fps` and SHA-256 `sources` for the rig, reference and input video. Each entry of `frames` is an object with `fixed` and one array per part. Each point is [x,y] in absolute pixels or null if hidden. A model or an ordinary tracker can supply this file. The rig and list of allowed bindings belong to the host.
3. `scene-motion/1` holds `fps`, the same input fingerprints and `tracks`. A track holds `mesh`, the zero-based `first` frame and `samples` of [lift,pitch]. Sample i is at (first + i) / fps seconds. A fingerprint establishes correspondence to a given input. It does not authenticate whoever supplied the observations.

## Fit offline

Use Python 3.11+ with NumPy. Video mode additionally needs OpenCV with the FFmpeg backend and CAP_PROP_N_THREADS. Keep the independently rendered reference at the same size and crop as the video. The fitter reads a constant-rate clip. Convert a variable-rate source to a fixed timebase first.

```sh
python tools/fit_motion.py --rig shot.rig.json --reference reference.png --video input.mp4 --save-points points.json --out take.json --report fit.json
python tools/fit_motion.py --rig shot.rig.json --points points.json --only boat --out boat.json --report fit.json
```

The second command needs only point data and the rig. The export excludes anything outside the selected binding. Exit 2 with empty tracks means no usable run survived. Check the report before use.

The tracker compares each frame with the same reference. It drops patches that fail the reverse trip or have low correlation. The camera correction is a robust translation. The holdout has to agree within 2.25 pixels. Both ends of a hull must remain supported after fitting. At least five markers and at least 55 percent must stay within 2.5 pixels, with median residual at most 1.75 pixels. These thresholds are study defaults for a 1280 by 704 reference. Recalibrate for a different resolution.

The solver keeps the longest uninterrupted run spanning at least 0.75 seconds and five frames. Smoothing uses a centered 45 ms Gaussian within the run. The solver checks motion and tether limits before and after smoothing. It never fills missing frames or manufactures a loop. Treat a short partial fit as a review sample.

## Play in Godot

Use the trusted host's live mesh key and its own limits for each entry in `bindings`. Keep a fixed reference pose. Sampling relative to the previous rendered frame will drift.

```gdscript
var take = preload("res://addons/living_scenes/motion.gd").new()
var allowed = {"boat":{"mesh":kit.binding(pivot, mesh_instance),"maxLift":.18,"maxPitch":.06}}
var ok = take.mount(packet, allowed, FileAccess.get_sha256("res://shot.rig.json"))
if ok and take.covers("boat", seconds):
    pivot.global_transform = take.pose("boat", seconds, bind_pose)
```

Mount rejects unknown targets, mismatched keys, malformed data and nonfinite or out-of-range samples. A failed mount clears the prior tracks. The host handles attachment constraints, blends and reduced motion. Keep weather, gameplay, sound and input under their existing owners.

Run `python -m unittest discover -s tools -p test_fit_motion.py` and `node scripts/verify-godot.js` from the repository root.
