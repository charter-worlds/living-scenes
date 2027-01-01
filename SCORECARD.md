# Living Scenes release review

Version 0.1.0 · January 1, 2027

## Starting point

The first audit stopped at the missing ship gate. The original repository had a private manifest, no public license, no publishing workflow and no operator security policy. The package was not ready for public distribution.

## Local evidence

| Area | Reproduction | What this verifies |
| --- | --- | --- |
| Source | `npm ci --ignore-scripts`, then `npm run verify` | Portable compilation, optional world snapshots and motion samples |
| Package | `npm run smoke` | The actual archive installs in an empty consumer directory with no workspace links |
| Engine | `npm run check:scenes` | Stage, wind, resonance, lamp and suspended bell behavior |
| Site | Run `npm ci --ignore-scripts` and `npm run build` in `site` | The homepage, three handbook routes and Pagefind index build together |
| Art | [Provenance](godot/finish/CREDITS.md) | Four named source maps with individual checksums |

The two comparison clips contain 144 Godot frames each at 30 fps. The control sets all three arrival times to zero. The explicit capture uses the same view and samples without emitting gameplay events.

## Release conditions

Check [the gate](SHIP_GATE.md) and the final published artifacts separately. CI checks and GitHub settings must be verified on the target repository. The npm workflow requires an explicit dispatch on a version tag after the registry trust relationship is configured.
