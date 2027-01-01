<p align="center">
  <a href="README.ja.md">日本語</a> | <a href="README.zh.md">中文</a> | <a href="README.es.md">Español</a> | <a href="README.fr.md">Français</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.it.md">Italiano</a> | <a href="README.md">English</a>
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

**Living Scenes** oferece aos objetos do Godot um relógio comum. Ensaiar uma cena, pausá-la no meio da ação e examiná-la de qualquer ângulo.

Uma rajada de vento atinge a grama, depois a bandeira de sinalização e, em seguida, uma giraveta. Procurar o mesmo momento a partir de outra câmera e a giraveta ainda estará onde você a deixou. Reproduzir Last Post com `godot --path godot res://last_post/main.tscn`. Pressionar T para pausar entre a bandeira e a giraveta.

![Last Post em três quartos de segundo, antes que a giraveta se mova](docs/last-post.png)

## Use-o

Abrir o arquivo `godot/project.godot` e pressionar F5 para The Sounding House. O Godot 4.7 executa os exemplos diretamente. Para a versão npm, usar o Node.js 24.2 ou mais recente no Windows, macOS ou Linux.

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

O compilador escreve um pacote de movimento. Copiar `godot/addons/living_scenes` para o seu projeto e vincular o pacote ao seu próprio ponto de referência. A entrada opcional `--world` requer `@ai-rpg-engine/modules@4.3.0`.

## A partir do código-fonte

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

Consultar o [guia do operador](HANDBOOK.md) para os controles da cena e o relógio do host, solução de problemas e recuperação. A versão 0.1.x é suportada.

## Segurança e confiança

A CLI lê a cena, visita e qualquer instantâneo local opcional. Imprime JSON ou substitui o arquivo de saída nomeado. O host possui o estado do jogo e decide quais nós podem se mover. As ferramentas requerem acesso normal a arquivos. Elas são executadas offline, sem telemetria, e não solicitam credenciais. Usar projetos e entradas confiáveis. Consultar [segurança](SECURITY.md).

## Licença

[MIT](LICENSE) para o código e [CC BY 4.0](ART.md) para a arte. Dar crédito a Charter Worlds e anotar quaisquer alterações.

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
