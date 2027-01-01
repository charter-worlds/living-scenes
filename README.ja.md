<p align="center">
  <a href="README.md">English</a> | <a href="README.zh.md">中文</a> | <a href="README.es.md">Español</a> | <a href="README.fr.md">Français</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.it.md">Italiano</a> | <a href="README.pt-BR.md">Português (BR)</a>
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

**Living Scenes** は、Godot のオブジェクトに共通の時計を追加します。シーンをリハーサルし、動作中に一時停止して、あらゆる角度から確認します。

風が草に、次に信号旗に、そして風見鶏に当たります。別のカメラから同じ瞬間を調べると、風見鶏はあなたが離れたときの場所に留まっています。`godot --path godot res://last_post/main.tscn`で「Last Post」を再生します。旗と風見鶏の間で一時停止するには、T キーを押します。

![風見鶏が動く前の、0.75 秒時点の「Last Post」](docs/last-post.png)

## 使用方法

`godot/project.godot`ファイルを開き、The Sounding House を再生するには、F5を押します。Godot 4.7 は、サンプルを直接実行します。npm リリースの場合、Windows では Node.js 24.2 以降、または macOS、Linux を使用します。

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

コンパイラはモーションパケットを書き込みます。`godot/addons/living_scenes`をプロジェクトにコピーし、パケットを独自のピボットにバインドします。オプションの`--world`入力には、`@ai-rpg-engine/modules@4.3.0`が必要です。

## ソースから

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

シーンコントロール、ホストクロック、トラブルシューティング、および復旧については、[オペレーターガイド](HANDBOOK.md)を参照してください。バージョン 0.1.x がサポートされています。

## セキュリティと信頼

CLI はシーン、訪問、およびオプションのローカルスナップショットを読み込みます。JSON を出力するか、指定された出力ファイルを置き換えます。ホストはゲームの状態を管理し、どのノードを移動できるかを決定します。これらのツールには、通常のファイルアクセスが必要です。オフラインで実行され、テレメトリは送信されず、認証情報は要求されません。信頼できるプロジェクトと入力を使用してください。[セキュリティ](SECURITY.md)を参照してください。

## ライセンス

コードは [MIT](LICENSE)、アートは [CC BY 4.0](ART.md) です。Charter Worlds にクレジットを表示し、変更があればその旨を明記してください。

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
