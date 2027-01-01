<p align="center">
  <a href="README.md">English</a> | <a href="README.ja.md">日本語</a> | <a href="README.zh.md">中文</a> | <a href="README.es.md">Español</a> | <a href="README.fr.md">Français</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.it.md">Italiano</a> | <a href="README.pt-BR.md">Português (BR)</a>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/mcp-tool-shop-org/brand/main/logos/living-scenes/readme.png" width="400" alt="Living Scenes">
</p>

<p align="center">
  <a href="https://github.com/charter-worlds/living-scenes/actions/workflows/ci.yml"><img src="https://github.com/charter-worlds/living-scenes/actions/workflows/ci.yml/badge.svg" alt="Verify"></a>
  <a href="https://codecov.io/gh/charter-worlds/living-scenes"><img src="https://codecov.io/gh/charter-worlds/living-scenes/graph/badge.svg" alt="Coverage"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/code-MIT-457268" alt="MIT code"></a>
  <a href="ART.md"><img src="https://img.shields.io/badge/art-CC_BY_4.0-9f5f30" alt="CC BY 4.0 art"></a>
  <a href="https://charter-worlds.github.io/living-scenes/"><img src="https://img.shields.io/badge/visit-handbook-1e434c" alt="Website"></a>
</p>

**Living Scenes** gives Godot props a common clock. Rehearse a scene, pause it mid-action and inspect it from any angle.

A gust reaches the grass, then the signal flag, then a weather vane. Seek to the same moment from another camera and the vane is still where you left it. Play Last Post with `godot --path godot res://last_post/main.tscn`. Press T to pause between the flag and the vane.

![Last Post at three quarters of a second, before the vane moves](docs/last-post.png)

## Use it

Open the `godot/project.godot` file and press F5 for The Sounding House. Godot 4.7 runs the examples directly. For the npm release use Node.js 24.2 or newer on Windows, macOS or Linux.

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

The compiler writes a motion packet. Copy `godot/addons/living_scenes` into your project and bind the packet to your own pivot. The optional `--world` input needs `@ai-rpg-engine/modules@4.3.0`.

## From source

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

See the [operator guide](HANDBOOK.md) for scene controls and the host clock, troubleshooting and recovery. Version 0.1.x is supported.

## Security and trust

The CLI reads the scene, visit and any optional local snapshot. It prints JSON or replaces the named output file. The host owns game state and decides which nodes can move. The tools require ordinary file access. They run offline without telemetry and do not request credentials. Use trusted projects and inputs. See [security](SECURITY.md).

## License

[MIT](LICENSE) for code and [CC BY 4.0](ART.md) for art. Credit Charter Worlds and note any changes.

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
