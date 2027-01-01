# The Sounding House

The foundry casts the river ward's last flood bell on the edge of an old lift shaft. Try the test ram with and without a shield jammed into the rail. The second trial uses the same mechanism, camera and clock. Both are effects of an outcome supplied by the host.

## Start

With Godot 4.7 on PATH, run from the repository root.

```sh
godot --path godot res://sounding_house/main.tscn
```

Use **1–7** to visit the survey views, **Q / E** or right drag to turn, and the wheel to zoom. Use **A** for a clear rail, **B** for a braced rail. **Space** pauses. **Home**, **End**, arrow keys and the timeline inspect the result silently. **R** reduces motion, **M** mutes all audio.

## Research grounding

- Giovanni Meneghetti and Barbara Rossi (2010), [An analytical model based on lumped parameters for the dynamic analysis of church bells](https://doi.org/10.1016/j.engstruct.2010.07.010). They compared calculated periods and impact accelerations with measurements. We keep the clapper on a separate local pivot and constrain its arc below the mouth clearance.
- J. Woodhouse and colleagues (2012), [The Dynamics of a Ringing Church Bell](https://doi.org/10.1155/2012/681787). The clapper can make repeated contacts in large swings. In our small swing the ram supplies the only impact. The sound from below is a reflection.
- Andreas Rupp and Michael Plitzner (2016), [Fatigue Crack Detection on Unique Church Bells by Modal Analysis](https://www.ndt.net/article/wcndt2016/papers/fr2c3.pdf). Cracking affected individual modes differently. Our casting has a few split modes with audible beating and a visible fissure. The exact frequencies are original sound design choices.
- Miguel Carvalho, Vincent Debut and José Antunes (2021), [Physical modelling techniques for the dynamical characterization and sound synthesis of historical bells](https://www.nature.com/articles/s40494-021-00620-2). Faster decay of high modes leaves the lower ringing sound. The demo combines independent decays with a short noisy attack.
- Robert P. O’Shea, Shane G. Blackburn and Hiroshi Ono (1994), [Contrast as a depth cue](https://pubmed.ncbi.nlm.nih.gov/7941367/). Lower contrast can increase perceived distance. The shaft falls into a cooler haze behind successive ledges.
- Michael Burns and Adam Finkelstein (2008), [Adaptive Cutaways for Comprehensible Rendering of Polygonal Scenes](https://doi.org/10.1145/1457515.1409107). Local cutaways preserve surrounding structure. The south view keeps the lip as a reference while revealing the target behind it.

## Reuse the mechanism

The motion packet contains just the two local hinge responses and an extra acoustic path length. No motion track owns a game outcome. The bind pose has a horizontal X axle. A negative rotation about X carries the bottom of the bell toward positive Z. Parent the two rigid hangers and the bell under the axle. Parent the inner hinge under the crown. Keep the outer pivot and sound return on the stationary structure.

```gdscript
var rig = preload("res://addons/living_scenes/suspension.gd").new()

func bind(data: Dictionary) -> bool:
    return rig.mount(data)

func inspect(seconds_after_contact: float) -> void:
    var angles = rig.sample(seconds_after_contact)
    $Yoke.rotation.x = -angles.x
    $Yoke/Crown/Clapper.rotation.x = -angles.y
```

[rig.json](rig.json) records the signed first peak in degrees, damped frequency in radians per second and exponential decay per second. Peak amplitude is limited to 30 degrees, frequency to 0.15–60 rad/s and decay to 0.05–10 per second. Zero displacement applies before the strike, after 1,000 s, and on a failed mount. Use the director's `suspendedPose` to inspect the same angles in JavaScript. This is a pair of independently tuned responses under a shared transform. It does not solve for collisions, acoustics or joint forces.

[The echo clock](../../docs/resonance.md) only schedules the direct and reflected cue. The host moves the direct emitter with the lip, leaves the return down the shaft and explicitly stops transient playback on a seek. A 68.6 m excess path at 343 m/s gives 0.20 s. This is an authored reflection. The room listener stays near the rail as the camera zooms. The inspection view slices the near part of the casting while keeping the lip and straps. On side and rear views a narrow opening in the foreground masonry keeps the crest and rail visible. The host selects the sightline in this example. This technique assumes an orthographic camera and the foundry’s specific framing.

## Verification

With the repository dependencies installed, run `node --test test/suspension.test.js` and `npm run check:foundry`. The second command runs the native cue tests, opens the scene headlessly, samples both branches and compares numerical values to the director. Also inspect a rendered take with sound. A headless run cannot judge the clarity of a cutaway, the quality of an impact, or the audibility of a return.
