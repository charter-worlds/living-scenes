# Driving a Living Scenes stage from a host clock

A mounted [Stage](../godot/addons/living_scenes/stage.gd) samples environmental layers and emits timed cues. Choose **one** source of elapsed time per stage.

- **Automatic.** Add the stage to the tree and leave processing enabled. Godot's process callback calls `advance(delta)` for you.
- **Manual.** Add the stage, call `set_process(false)` and pass your playback steps to `advance(delta)`. Supplying a manual step while automatic processing is enabled counts time twice.

## Mount and play

In this example the host has a Node3D named Lift with a child named Roll. The compiled packet has two active layers, a bob named `hull` and a sway named `roll`. Connect cue listeners before playback. Supply the current absolute playback position when replacing a visit to preserve phase.

```gdscript
extends Node3D

var stage := preload("res://addons/living_scenes/stage.gd").new()

func _ready() -> void:
    add_child(stage)
    stage.set_process(false)
    stage.cue_reached.connect(on_cue)

func show_visit(packet: Dictionary, seconds: float) -> bool:
    return stage.mount(packet, {"hull": $Lift, "roll": $Lift/Roll}, seconds)

func playback_step(delta: float) -> void:
    stage.advance(delta)

func on_cue(id: String, at: Vector2, caption: String, audible: bool) -> void:
    print(id, " ", at, " ", caption, " audible=", audible)
```

The host calls `show_visit` once the node is ready and supplies `playback_step` with elapsed **seconds** during playback. The host owns audio playback, actor timing and gameplay. For a 3D room interpret the cue's two coordinates in the authored ground plane.

| Operation | Pose and cue behaviour |
| --- | --- |
| `advance(delta: float) -> void` | A positive finite step updates the pose and emits cues crossing a period boundary after the previous time through the new time, inclusive at the end. A long step emits at most once per cue in packet order. Zero, negative and nonfinite steps do nothing. |
| `seek(seconds)` | Silently samples an absolute position, even when paused. Use for scrubbing, skipping and loading. Rewinding allows a periodic cue to be crossed again during subsequent playback. |
| `stage.paused = true` | Both manual and automatic steps hold the current time and emit nothing. Resume with the next ordinary step. |
| `stage.muted = true` | Cues still carry captions and positions with `audible = false`. The host decides how to present them. |
| `stage.reduced_motion = true` | The next sample restores prop poses and brightness. Timed cues continue. |

For a one-second period at phase zero, advance from 0 to 0.75, pause, resume and advance 0.25. Expect one cue at 1.0. Seeking to 4.0 is silent. Advancing by 3.5 from there reports one crossing for that cue despite passing several periods.

## One transform per pivot

Mount now rejects two active bob or sway layers bound to the same Node2D or Node3D, including two of the same kind. Previously one transform could overwrite another. Use a parent for lift and a child for roll. The child inherits the parent's motion and rotates about its own pivot. A glow can share a moving Node2D or Light3D. Sampling a 3D glow leaves the current transform alone.

A conflicting mount returns `false` before the previous room releases its bindings. Keep playing that room, correct the new binding map and retry. Call `unmount()` when leaving or replacing a timeline with an older tick.

The [headless verifier](../godot/verify.gd) covers callback and manual stepping with identical deltas, silence on seek, pause, muted catch-up, rejected room replacement and nested transforms. Run `npm run check:godot` from the workspace root.
