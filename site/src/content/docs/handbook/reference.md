---
title: Wind and resonance
description: Check the time of a gust, follow two pivots and cancel a pending sound.
sidebar:
  order: 2
---

## Wind

```sh
godot --path godot res://last_post/main.tscn
```

The source is `examples/ridge.json`. The baked motion in `godot/ridge.json` is sampled at 60 Hz. The wind travels along X at 8 m/s. The grass at 2 m receives the gust at 0 seconds. The flag at 6 m follows at 0.50 seconds and the vane at 10 m starts at 1.00 second.

Press **T** to inspect 0.75 seconds, then **4** to reverse the view. The vane should still be at rest. Use **R** for reduced motion. The [two takes](/living-scenes/) use the same Godot camera. The control assigns all three sites an arrival time of zero for that capture only.

## Bell

```sh
godot --path godot res://sounding_house/main.tscn
```

**A** sends the ram down the clear rail. The bell swings on its axle and the clapper follows on a second pivot. The shaft returns a reflection 0.20 seconds after impact. **B** braces the rail with a shield. Listen for the short contact and the absence of that reflection.

Use **Q** and **E** to orbit. The timeline seeks silently. **R** reduces motion and **M** mutes playback.

```gdscript
var echo = preload("res://addons/living_scenes/resonance.gd").new()

func on_contact(braced: bool):
    if braced:
        echo.cancel()
        return [{"kind":"shield","leg":"direct"}]
    return echo.start("bell", 0.20)
```

Pass the elapsed time since contact into the first `advance` call. On subsequent frames pass only the new delta. The scheduler returns events. Your audio host selects a sound and position. On skip, cancel pending returns and stop sounds already playing. Seeking beyond a return consumes it silently.

## Compile a visit

```sh
node packages/cli/main.js examples/landing.json examples/visit.json
```

The CLI writes JSON to stdout unless you supply `--out PATH`. Use `--rooms MANIFEST` to check interaction targets or `--forge PROJECT` for ambient suggestions. For `--world SNAPSHOT`, install `@ai-rpg-engine/modules@4.3.0` and pass a visit that says who is present and what each person knows. The adapter reads a snapshot and leaves the game clock alone.

For the full checks, run `npm run verify` and `npm run check:scenes` from the repository root. The [host clock guide](https://github.com/charter-worlds/living-scenes/blob/main/docs/host-clock.md) covers playback and pause.
