# Resonance in Godot 4

Use one clock for one impact that can produce a single delayed reflection. The clock is a RefCounted object. It creates no nodes, streams, audio buses or timers. The scene chooses the sound, its position, and whether to play it. No cue changes game state.

## Wire an impact

Copy [resonance.gd](../godot/addons/living_scenes/resonance.gd) to `res://addons/living_scenes/`. This example belongs on the host node. Connect the signal to the host's sound or caption handler.

```gdscript
extends Node3D

signal impact_cue(kind: String, leg: String)
const Resonance = preload("res://addons/living_scenes/resonance.gd")
var impact := Resonance.new()

func on_confirmed_hit(kind: String) -> void:
    dispatch(impact.start(kind, 0.20))

func _process(delta: float) -> void:
    dispatch(impact.advance(delta))

func dispatch(cues: Array) -> void:
    for cue in cues:
        impact_cue.emit(cue["kind"], cue["leg"])

func skip_or_reset() -> void:
    impact.cancel()
```

At a bell strike, route the direct cue to a marker on the moving rim. Route the return to a quieter, fixed marker down the shaft. The 0.20 s delay is an example. For a shield that makes no reflection, cancel any pending bell and play the shield directly in the host. Zero delay still schedules a return.

Start once at the actual impact, after any elapsed time before the hit has been accounted for. Advance from one clock only. If a frame straddles the hit, pass just the time after impact. A fixed-step host can replace the process callback with its own playback step. While paused, pass zero or stop advancing.

## Contract

| Call | Result |
| --- | --- |
| `start(kind: String, delay_s: float) -> Array` | Replaces any pending return. A valid start gives one dictionary, for example `{"kind": "bell", "leg": "direct"}`, at time zero. |
| `advance(delta: float) -> Array` | Returns `[]` until a positive step reaches or passes the deadline. Then gives one dictionary with the same kind and leg `"return"`. Even a large step produces at most one return. |
| `seek(time_s: float) -> void` | Sets the pending clock to absolute seconds since the impact. Reaching or passing the deadline silently discards the return. Rewinding before the deadline moves a still-pending clock. A discarded, fired or cancelled return stays spent. |
| `cancel() -> void` | Clears the clock silently. Safe to repeat. Only a fresh start arms it again. |

A blank or whitespace-only kind, negative time, infinity or NaN clears pending work without emitting anything. Zero delta pauses, including when the delay is zero. Seeking to zero with a zero delay consumes that return silently. The boundary comparison allows relative rounding error of one part in a trillion, capped at one nanosecond.

## Playback responsibilities

- **Skip, retry or leave the scene.** Cancel before the next advance. Stop already playing sounds and discard any queued host callbacks separately. Cancellation cannot withdraw a cue already handed to the host.
- **Scrub.** Seek relative to the last impact. Cancel if scrubbing before the impact. A deliberate replay starts a fresh clock when the hit occurs again.
- **Mute.** Continue advancing and discard audio at the receiver. Captions may still use the same cues. Silent playback then leaves no backlog.
- **Overlap.** Reusing a clock supersedes its prior return, even for the same kind. Give simultaneous independent sources separate instances and keep their markers with the host.

## Headless check

From the repository root, use the Godot 4 console executable available on your machine.

```sh
godot --headless --path godot --script res://verify_resonance.gd
```

[The verifier](../godot/verify_resonance.gd) checks payloads, frame boundaries, replacement, cancellation, seek, invalid input and independent clocks. Expect a `Resonance checks` summary with zero failures and exit code 0. This verifies the clock only. Check placement, audibility and stopping active voices in the host scene.
