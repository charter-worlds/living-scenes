<p align="center">
  <a href="README.ja.md">日本語</a> | <a href="README.zh.md">中文</a> | <a href="README.es.md">Español</a> | <a href="README.md">English</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.it.md">Italiano</a> | <a href="README.pt-BR.md">Português (BR)</a>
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

**Living Scenes** permet d’attribuer une horloge commune aux objets de Godot. Répétez une scène, mettez-la en pause au milieu d’une action et examinez-la sous tous les angles.

Une rafale de vent atteint l’herbe, puis le drapeau de signalisation, puis une girouette. Recherchez le même moment à partir d’une autre caméra et la girouette sera toujours à l’endroit où vous l’avez laissée. Jouez à Last Post avec `godot --path godot res://last_post/main.tscn`. Appuyez sur T pour mettre en pause entre le drapeau et la girouette.

![Last Post à trois quarts de seconde, avant que la girouette ne bouge](docs/last-post.png)

## Utilisez-le

Ouvrez le fichier `godot/project.godot` et appuyez sur F5 pour The Sounding House. Godot 4.7 exécute les exemples directement. Pour la version npm, utilisez Node.js 24.2 ou une version ultérieure sur Windows, macOS ou Linux.

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

Le compilateur écrit un paquet de mouvement. Copiez `godot/addons/living_scenes` dans votre projet et associez le paquet à votre propre pivot. L’entrée facultative `--world` nécessite `@ai-rpg-engine/modules@4.3.0`.

## À partir du code source

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

Consultez le [guide de l’opérateur](HANDBOOK.md) pour connaître les commandes de la scène et l’horloge hôte, ainsi que pour le dépannage et la récupération. La version 0.1.x est prise en charge.

## Sécurité et confiance

L’interface en ligne de commande lit la scène, visite et tout instantané local facultatif. Elle affiche du JSON ou remplace le fichier de sortie nommé. L’hôte gère l’état du jeu et décide quels nœuds peuvent bouger. Les outils nécessitent un accès ordinaire aux fichiers. Ils fonctionnent hors ligne, sans télémétrie, et ne demandent pas d’informations d’identification. Utilisez des projets et des données d’entrée fiables. Consultez la section [sécurité](SECURITY.md).

## Licence

[MIT](LICENSE) pour le code et [CC BY 4.0](ART.md) pour les éléments graphiques. Mentionnez Charter Worlds et indiquez toutes les modifications.

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
