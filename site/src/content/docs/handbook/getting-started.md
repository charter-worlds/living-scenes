---
title: Hang a lamp
description: Compile a scene with a tick-only visit and mount it on a Node2D.
sidebar:
  order: 1
---

## Run the example

```sh
godot --path godot res://lamp.tscn
```

The lamp hangs below the origin of its Node2D. Its chain and glass rotate together. Press **Space** once to restore the rest transform, then again to resume.

![A brass lantern suspended from a timber beam](/living-scenes/media/lamp.png)

## Change the swing

In `examples/lamp.json` change the layer's `amplitude` from 9 to 20 degrees. The field controls time, and the layer controls what moves. The visit in `examples/tick.json` needs only `{"tick":0}`.

With Node.js 24.2 or newer, run from the repository root.

```sh
npm ci --ignore-scripts
node packages/cli/main.js examples/lamp.json examples/tick.json --out godot/lamp.json
godot --path godot res://lamp.tscn
```

When using the npm distribution, install `@charter-worlds/living-scenes` and use `npx living-scenes` in place of `node packages/cli/main.js`. Use paths to the two JSON files in your own project. The optional RPG adapter is unnecessary for this example.

## Use your artwork

Copy `godot/addons/living_scenes` into the destination project's `addons` folder. Put the compiled packet at `res://lamp.json`. Under a Node2D create a Node2D named Hook, then place a visible Sprite2D under Hook with a positive Y offset.

```gdscript
extends Node2D

var stage = preload("res://addons/living_scenes/stage.gd").new()

func _ready():
    add_child(stage)
    var packet = JSON.parse_string(FileAccess.get_file_as_string("res://lamp.json"))
    if not stage.mount(packet, {"lamp": $Hook}):
        push_error("Check the lamp binding")

func _exit_tree():
    stage.unmount()
```

Set `stage.set_process(false)` after adding it if you supply the clock. Call `stage.advance(delta)` during playback or `stage.seek(seconds)` for a silent inspection. Use separate parent and child pivots to combine a lift and a roll. Restore the original amplitude before comparing fixtures.

[Inspect the other scenes](../reference/)
