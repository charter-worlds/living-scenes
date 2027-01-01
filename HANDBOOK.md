# Living Scenes

The last public ferry left at dusk. A line still pulls against a post. Somewhere below the wall a hull knocks against the steps. The timetable has a second set of crossings, all at the change of shift at the infirmary.

This toolkit rehearses small details like these in a game. Give it the facts of a visit and it selects the visible props, environmental cues, actions and performances. The host game owns time, knowledge, movement and consequences.

## See it in Godot

Open `godot/project.godot` in Godot 4.7 and press F5. You can also launch any example directly from the repository root. The examples draw their own scenery and use checked-in motion data. No Node installation, generator, private art, or network connection is needed to play them.

| Scene | Command | What to try |
| --- | --- | --- |
| [The Sounding House](godot/sounding_house/README.md) | `godot --path godot res://sounding_house/main.tscn` | A drops the ram on the bell. B braces the same rail with a shield. |
| [Last Post](godot/last_post/README.md) | `godot --path godot res://last_post/main.tscn` | T pauses the gust between the flag and vane. Press 4 to reverse the camera. |
| [One lamp](godot/lamp.gd) | `godot --path godot res://lamp.tscn` | Space releases the moving pivot and restores its rest pose. |

## Make a prop move

Open [lamp.json](examples/lamp.json) and change `amplitude` from 9 to 20 degrees. Compile the source with a [visit](examples/tick.json) containing only `{"tick":0}`. Use Node 24.2 or newer with npm workspaces. The full workspace also supplies the optional RPG integration for `--world`.

```sh
npm ci --ignore-scripts
node packages/cli/main.js examples/lamp.json examples/tick.json --out godot/lamp.json
godot --path godot res://lamp.tscn
```

The lamp draws below the origin of its Node2D. Sway rotates that origin's axes while its position stays fixed. To use your own artwork, replace `draw_lamp` with a Sprite2D child below the same pivot. The [stage](godot/addons/living_scenes/stage.gd) binds the packet's `lamp` ID to the pivot. On unmount the stage restores the original transform.

Run `npm run check:scenes` for the Godot examples, motion comparisons and strike timing checks. Restore the original lamp amplitude and regenerate its packet before running fixture tests.

## Try the night landing

Use Node 24.2 or newer and npm with workspaces. The headless check also needs Godot 4, tested with 4.7. Set `GODOT_BIN` to your console executable if it is outside PATH.

```sh
npm ci --ignore-scripts
npm run preview
```

Open `preview.html` locally. The builder creates a new file and refuses to overwrite an existing one. Supply another filename with `npm run preview -- take-two.html`. The preview opens in an anchor view without media. **Open plate** loads a local 16∶9 background video, or place your own `water.mp4` beside the HTML. [The registration points](examples/rehearse.js) use a 1600 × 900 canvas. Adjust them for other artwork. No video ships with this project.

1. Leave heat at **Pursued**. Change what the boatman remembers. The watchman's orders stay the same. The boatman's response changes.
2. Brief the porter. Lower heat to **Noticed** and watch him go back to work.
3. Focus the canvas and use the arrows and Enter, or tap the rope and timetable. **Show actions** reveals the targets. Clear **Boat alongside** while inspecting the rope. The line, the cue, the focus and the action should leave together.
4. Try **Explore** with the controls hidden. Pause holds the scene. Reduce motion keeps the captions and actions available.

The browser rehearses 36 visits precomputed with AI RPG Engine. The cast appears as text describing the requested performances. The hull knock is captioned. The rehearsal has no actor art, sound assets, pathfinding or campaign save. The browser file contains **all** alternatives for comparison. Ship only the chosen packet to a game client.

## Who gets to react?

[The room](examples/landing.json) lists rules in priority order. First match wins. `when` requires every named flag to be present and equal, including explicit false values. Missing facts never grant permission. The room also names the idle clip for each person.

| What the host supplies | What can change the performance |
| --- | --- |
| Absent from the visit | No performance |
| Stranger or unspecified awareness | Idle work only |
| Familiar | The person's trust, fear, greed, loyalty and applicable circumstances |
| Briefed | The same evidence plus the current heat band |

[The engine adapter](packages/ai-rpg/index.js) reads the engine's own heat key, thresholds and pure relationship calculation. It neither ticks the world nor creates missing cognition. At the pinned version the watch notices the captain at 10 and pursues him at 25. An earlier kindness can lose its effect as memory ages. In the attack example the boatman has a pre-existing fear of 50 as well as a recent attack. A single attack need not frighten every person into backing away.

For the installed package, include the optional `@ai-rpg-engine/modules@4.3.0` dependency.

```js
import { fromEngine } from "@charter-worlds/living-scenes/ai-rpg";

const packet = fromEngine(scene, engine.world, {
  present: ["boatman", "watchman", "porter"],
  knowledge: { boatman: "briefed", watchman: "briefed" },
  flags: { moored: true, stairs_open: true },
});
```

Without `present`, the adapter considers all authored roles in the player's zone. Supply the current cast when a zone spans several rooms. An empty list clears the cast. Absent entities, the player, entities in another zone and those with depleted HP are excluded. Civilians can omit HP. The host determines who witnessed an event, who was briefed and who is on duty. It can revoke access at any time. Send another packet after a relevant change.

## Build and check a packet

```sh
node examples/engine.js
node packages/cli/main.js examples/landing.json examples/visit.json
npm run demo
npm run coverage
npm run check:godot
```

The first command uses an actual engine world. The second uses the portable [visit fixture](examples/visit.json). `demo` regenerates [the Godot fixture](godot/landing.json). The tests verify both paths, including changes after a world tick. The Godot check mounts real nodes, plays test clips and compares the sampled transforms with the JavaScript director.

```text
living-scenes SCENE VISIT [--world SNAPSHOT] [--forge PROJECT] [--rooms MANIFEST] [--out PATH]
```

- Use `--world` with an engine world object and a visit containing the adapter options above. Without it the visit contains a tick, flags and per-person observations. Both paths validate their input and emit a single director packet. `--out` replaces an output file. Keep source inputs separate.
- `--rooms` checks action targets against the matching Charter room's `hotspots[].interactableId`. It cannot determine sight lines or physical reach.
- `--forge` collects matching World Forge ambient layers by zone with original metadata and `needsBinding`. These are authoring records. Bind them to art and omit this flag when preparing gameplay packets. Suggested layer types require review.
- [The schema](packages/director/schema.js) defines the accepted scene IDs and ranges. Use unique lowercase IDs. Coordinates, radius and wavelength share room units. Period and lag are seconds. Heading is in degrees and phase is in cycles. A gust travels along its heading. Shelter damps the response. Sway rotates in degrees around the authored pivot, bob offsets vertical position, and glow scales RGB while retaining alpha.

## Mount in Godot

Copy `godot/addons/living_scenes` into the host project. Put each moving prop on its own Node2D or Node3D pivot. Let the host toggle visibility when an object leaves and reserve separate AnimationPlayers for the cast. [The headless scene](godot/verify.gd) exercises the full contract.

```gdscript
var stage = preload("res://addons/living_scenes/stage.gd").new()
add_child(stage)
var bindings = {
    "reeds": $Reeds, "rope": $Line, "lantern": $Lamp,
    "skiff": $Boat, "boatman": $Boatman/AnimationPlayer
}
if not stage.mount(packet, bindings, scene_seconds):
    push_error("Could not bind this visit")
```

Mount a compiled, trusted packet. Pass the host clock on each update to preserve phase. Missing active props, missing bound clips and older ticks for the same room reject the mount. Call `unmount()` when changing timelines or returning to an earlier save. A seek is silent and reconstructs transforms relative to the original pivots. `paused` holds the environmental clock. `reduced_motion` restores prop positions on the next sample. The host controls character playback and audio.

### A harbor in 3D

[Four moorings](examples/outer-harbor.json) share one swell and one gust. At each mooring a parent moves up and down, its hull rolls, a pennant swings and a cabin lamp changes brightness. Give each effect its own pivot. Use the same distance unit for wavelength and ground positions. For the example, use meters and write ground coordinates as `[x, z]`.

```sh
node packages/cli/main.js examples/outer-harbor.json examples/outer-visit.json --out outer-harbor.json
```

| Layer | 2D target | 3D target |
| --- | --- | --- |
| bob | Add to parent-space Y in canvas units | Add to parent-space Y in world units |
| sway | Rotate in degrees about the pivot | Rotate in degrees about the original local Z axis |
| glow | Multiply the original RGB tint | Multiply the original energy of a Light3D |

The host can set `stage.motion_scale` from zero to one to vary wind strength. Set `stage.set_process(false)` when the host owns playback. Use [`stage.advance(delta)`](docs/host-clock.md) to move forward with cues and `stage.seek(seconds)` to scrub. Use separate parent and child pivots for translation and rotation. Seeking emits no timed cues. Keep interaction coordinates in the host’s 2D room plane.

### Signals

| Signal | Host responsibility |
| --- | --- |
| `performance_requested(actor_id, clip)` | Observe the change or dispatch it to an unbound actor. Bound players start automatically. |
| `cue_reached(cue_id, position, caption, audible)` | Show the caption and optionally play a spatial sound if audible. |
| `action_requested(hotspot, verb, tick)` | Validate the intent against the current world before executing it. |

Call `focus_at(position, reachable)` in room coordinates with only visible and reachable hotspot IDs. Use the returned label for one prompt. `request(verb, position, reachable)` rechecks focus with a fresh allowlist. Nearby targets retain focus within six room units of the closest distance to avoid flicker. No scene action directly mutates a save.

## Daily checks and recovery

Use `living-scenes --help` for the available arguments. Normal output goes to stdout and diagnostics to stderr. No logs are written by default. Redirect stdout for quiet operation. There is no verbose or stack trace mode. Exit 0 means success, 1 means invalid input and 2 indicates an operational failure. Partial results are never treated as success.

A missing optional adapter leaves portable compilation available. For a rejected packet keep the last working mount and inspect the reported field. Restore source data, recompile into a fresh output and compare it before replacing the active packet. After skipping playback, stop host audio and cancel any pending return.

Use `npm run smoke` to check an actual tarball in a new temporary project. This development check runs npm and may contact the registry. For a host-driven clock see [manual playback](docs/host-clock.md) and [resonance](docs/resonance.md).
