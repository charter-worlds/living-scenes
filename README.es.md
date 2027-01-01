<p align="center">
  <a href="README.ja.md">日本語</a> | <a href="README.zh.md">中文</a> | <a href="README.md">English</a> | <a href="README.fr.md">Français</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.it.md">Italiano</a> | <a href="README.pt-BR.md">Português (BR)</a>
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

**Living Scenes** proporciona a los objetos de Godot un reloj común. Ensaya una escena, páusala en medio de la acción e inspecciónala desde cualquier ángulo.

Una ráfaga de viento llega a la hierba, luego a la bandera de señal y, finalmente, a la veleta. Busca el mismo momento desde otra cámara y verás que la veleta sigue en la posición en la que la dejaste. Reproduce Last Post con `godot --path godot res://last_post/main.tscn`. Presiona T para pausar entre la bandera y la veleta.

![Last Post a tres cuartos de segundo, antes de que la veleta se mueva](docs/last-post.png)

## Úsalo

Abre el archivo `godot/project.godot` y presiona F5 para The Sounding House. Godot 4.7 ejecuta los ejemplos directamente. Para la versión de npm, usa Node.js 24.2 o una versión más reciente en Windows, macOS o Linux.

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

El compilador escribe un paquete de movimiento. Copia `godot/addons/living_scenes` en tu proyecto y vincula el paquete a tu propio punto de pivote. La entrada opcional `--world` requiere `@ai-rpg-engine/modules@4.3.0`.

## Desde el código fuente

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

Consulta la [guía del operador](HANDBOOK.md) para obtener información sobre los controles de la escena y el reloj del host, la solución de problemas y la recuperación. Se admite la versión 0.1.x.

## Seguridad y confianza

La CLI lee la escena, la visita y cualquier instantánea local opcional. Imprime JSON o reemplaza el archivo de salida especificado. El host posee el estado del juego y decide qué nodos pueden moverse. Las herramientas requieren acceso normal a los archivos. Se ejecutan sin conexión, sin telemetría y no solicitan credenciales. Utiliza proyectos y entradas de confianza. Consulta [seguridad](SECURITY.md).

## Licencia

[MIT](LICENSE) para el código y [CC BY 4.0](ART.md) para el arte. Da crédito a Charter Worlds y anota cualquier cambio.

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
