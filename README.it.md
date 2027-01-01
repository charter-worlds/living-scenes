<p align="center">
  <a href="README.ja.md">日本語</a> | <a href="README.zh.md">中文</a> | <a href="README.es.md">Español</a> | <a href="README.fr.md">Français</a> | <a href="README.hi.md">हिन्दी</a> | <a href="README.md">English</a> | <a href="README.pt-BR.md">Português (BR)</a>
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

**Living Scenes** fornisce agli oggetti di Godot un orologio comune. Metti in scena una scena, mettila in pausa a metà azione e osservala da qualsiasi angolazione.

Una folata di vento raggiunge l'erba, poi la bandiera di segnalazione, poi una banderuola. Cerca lo stesso momento da un'altra telecamera e la banderuola sarà ancora nella posizione in cui l'hai lasciata. Riproduci Last Post con `godot --path godot res://last_post/main.tscn`. Premi T per mettere in pausa tra la bandiera e la banderuola.

![Last Post a tre quarti di secondo, prima che la banderuola si muova](docs/last-post.png)

## Usalo

Apri il file `godot/project.godot` e premi F5 per The Sounding House. Godot 4.7 esegue gli esempi direttamente. Per la versione npm, utilizza Node.js 24.2 o successivo su Windows, macOS o Linux.

```sh
npm install @charter-worlds/living-scenes@0.1.0
npx living-scenes node_modules/@charter-worlds/living-scenes/examples/lamp.json node_modules/@charter-worlds/living-scenes/examples/tick.json --out lamp.json
```

Il compilatore scrive un pacchetto di movimento. Copia `godot/addons/living_scenes` nel tuo progetto e associa il pacchetto al tuo punto di riferimento. L'input opzionale `--world` richiede `@ai-rpg-engine/modules@4.3.0`.

## Dal codice sorgente

```sh
npm ci --ignore-scripts
npm run verify
npm run check:scenes
```

Consulta la [guida per l'operatore](HANDBOOK.md) per i controlli della scena e l'orologio host, la risoluzione dei problemi e il ripristino. È supportata la versione 0.1.x.

## Sicurezza e affidabilità

La CLI legge la scena, la visita e qualsiasi istantanea locale opzionale. Stampa in formato JSON o sostituisce il file di output specificato. L'host gestisce lo stato del gioco e decide quali nodi possono muoversi. Gli strumenti richiedono l'accesso ordinario ai file. Funzionano offline, senza telemetria e non richiedono credenziali. Utilizza progetti e input affidabili. Consulta la sezione [sicurezza](SECURITY.md).

## Licenza

[MIT](LICENSE) per il codice e [CC BY 4.0](ART.md) per gli elementi grafici. Riconosci Charter Worlds e indica eventuali modifiche.

<p align="center">Built by <a href="https://mcp-tool-shop.github.io/">MCP Tool Shop</a></p>
