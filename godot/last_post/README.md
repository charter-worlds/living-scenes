# Wind across a ridge

Last Post is a worked example of one finite gust reaching several scene-owned props. Use the existing director's periodic layers for continuous sway. Use `bakeWind` when a disturbance should arrive once and settle.

## Run the study

With the workspace dependencies and Godot 4.7 available, run from the repository root.

```sh
npm run bake:wind
npm run check:wind
godot --path godot res://last_post/main.tscn
```

The checked-in sample is ready to play without Node. **T** pauses at 0.75 s. Switch from **0** to **4** to inspect the same pose from the other side. **5** shows the tactical angle. Drag the timeline to seek. Use **R** for reduced motion.

## Research grounding

- Charlotte Py, Emmanuel de Langre and Bruno Moulia (2006), [A Frequency Lock-In Mechanism in the Interaction Between Wind and Crop Canopies](https://www.cambridge.org/core/journals/journal-of-fluid-mechanics/article/abs/frequency-lockin-mechanism-in-the-interaction-between-wind-and-crop-canopies/2BCE3B780C200E56CC08A8B1DCA2AF29). Canopies move in coherent waves, with plant mechanics shaping their response. The example uses one traveling front and seeded variation in local blade response.
- Kurt Pelzer (2004), [Rendering Countless Blades of Waving Grass](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-7-rendering-countless-blades-waving-grass). Synchrony exposes clumps and flat cards can vanish at certain angles. This bank distributes the blades across different headings and anchors their roots.
- Rony Goldenthal, David Harmon, Raanan Fattal, Michel Bercovier and Eitan Grinspun (2007), [Efficient Simulation of Inextensible Cloth](https://www.cs.columbia.edu/cg/ESIC/esic.html). Length constraints limit unwanted stretching. The demo uses a narrower construction with a pinned hoist and fixed segment lengths along the top and bottom edges.
- W. J. G. Pinsker (1963), [The Static and Dynamic Response Properties of Incidence Vanes with Aerodynamic and Internal Viscous Damping](https://reports.aerade.cranfield.ac.uk/handle/1826.2/665). Inertia and damping shape vane response. The authoring tool bakes a damped shaft with a physical travel limit. A gust with zero bearing change produces no turn or stop cue.

## How to bind a new scene

Use [the ridge source](../../examples/ridge.json) as a reference. Author positions in metres in the horizontal X,Z plane. A heading of zero travels east along +X. A positive angle points toward +Z. Arrival is the displacement from the front origin projected onto its travel direction and divided by speed. Put every site downstream of the initial front.

```js
import { bakeWind, windSample } from "@living-scenes/director";
const take = bakeWind(source);
const angleInRadians = windSample(take, "arrow", 1.6);
```

The validated, portable `living-wind/1` packet holds 60 Hz curves relative to each site's own arrival. Grass and cloth receive normalized pressure. A vane receives radians. Shelter attenuates its input. The packet never carries a game command, scene path or node reference.

In Godot, supply a dictionary of allowed IDs and kinds to [wind.gd](../addons/living_scenes/wind.gd). Bind the IDs to the host's own meshes. Call `play_start()` when deliberately starting the take. Use `advance(dt)` during uninterrupted playback. Use `seek(seconds)` for preview, skip, loading and rewind. The signal `cue(id, caption, audible)` fires only for crossed cues or an explicit new start. Reduced motion suppresses movement and keeps the caption channel separate. A host can mute sound while retaining captions.

The example starts at B1, D1 and F1 with a propagation speed of 8 m/s. A 22° change of local bearing meets a 16° stop. The cloth edge is reconstructed from 48 fixed-length strips. The gust crosses 32 grass samples over a 3 m bank. The shader uses each blade's stored root, height fraction and stable seed. The demonstration layout assumes an eastward gust and a vertical mast. For a different orientation, align the grass bend axis and rest geometry in the host.

These are artist-tunable responses. This study does not calculate aerodynamic pressure, general cloth collisions, or free-moving rigging. No audio recordings ship with this fixture. Keep scenery cues separate from orders and combat outcomes.
