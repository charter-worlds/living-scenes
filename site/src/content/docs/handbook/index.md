---
title: Direct a living scene
description: Play a complete Godot example and trace the motion back to its cause.
sidebar:
  order: 0
---

At Last Post the signal flag moves before the weather vane. Half a second separates them. Turn the camera around and the order stays the same.

![Grass bends while the vane waits for the gust](/living-scenes/media/travel.png)

Open the [source project](https://github.com/charter-worlds/living-scenes) in Godot 4.7. The examples include their motion data and artwork. No server or model is needed.

| Example | First action | What to inspect |
| --- | --- | --- |
| One lamp | Space | The hook stays fixed and the rest pose returns |
| Last Post | T, then 4 | A paused gust seen from the other side |
| The Sounding House | A, then B | The shield changes what moves and what you hear |

[Move one prop](./getting-started/) or [inspect the wind and bell](./reference/).

## Use in your game

The host supplies facts about a visit and owns movement, decisions and time. A director packet selects what the scene can show. Bind the selected IDs to your own nodes. Only the example projects use the included artwork.

[MIT](https://github.com/charter-worlds/living-scenes/blob/main/LICENSE) covers the code. To reuse the example art, credit Charter Worlds, link [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) and describe your changes.

[Compare the two takes](/living-scenes/)
