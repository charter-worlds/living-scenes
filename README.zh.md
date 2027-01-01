<p align="center">
  <a href="README.ja.md">日本語</a> | <a href="README.md">English</a> | <a href="README.es.md">Español</a> | <a href="README.fr.md">Français</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.it.md">Italiano</a> | <a href="README.pt-BR.md">Português (BR)</a>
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

**实时场景**为 Godot 中的道具提供了一个通用的时钟。可以排练一个场景，在动作进行到一半时暂停，并从任何角度进行观察。

一阵风吹过草地，然后吹到信号旗，再吹到风向标。从另一个摄像机视角查看同一时刻，会发现风向标仍然停留在你刚才的位置。使用 `godot --path godot res://last_post/main.tscn` 播放“最后的号角”。按下 T 键可以在信号旗和风向标之间暂停。

![在零点七五秒时，“最后的号角”播放，风向标尚未移动](docs/last-post.png)

## 使用方法

打开 `godot/project.godot` 文件，然后按 F5 键以访问“声音之屋”。Godot 4.7 可以直接运行示例。对于 npm 发布，请在 Windows、macOS 或 Linux 上使用 Node.js 24.2 或更高版本。

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

编译器会生成一个运动数据包。将 `godot/addons/living_scenes` 复制到你的项目中，并将该数据包绑定到你自己的枢轴点。可选的 `--world` 输入需要 `@ai-rpg-engine/modules@4.3.0`。

## 从源代码

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

请参阅[操作员指南](HANDBOOK.md)，了解场景控制和主机时钟、故障排除和恢复。支持版本 0.1.x。

## 安全与信任

命令行界面会读取场景、访问内容以及任何可选的本地快照。它会打印 JSON 或替换指定的输出文件。主机拥有游戏状态，并决定哪些节点可以移动。这些工具需要普通的文件访问权限。它们可以离线运行，无需遥测，也不会请求凭据。请使用受信任的项目和输入。请参阅[安全](SECURITY.md)。

## 许可

代码采用[MIT](LICENSE)许可，艺术作品采用[CC BY 4.0](ART.md)许可。请注明 Charter Worlds，并记录任何修改。

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
