# living-scenes: how it works

Mapped at 2027-01-01 from commit 1faff8a by Atlas 1.29.0.

## What this is

Direct wind, props and sound cues in Godot with repeatable, seekable motion and three playable scenes. (written by a person)

12 parts, in GDScript (24 files), JavaScript (22 files), Astro (3 files), CSS (3 files), Python (2 files), TypeScript (2 files), HTML (1 file) and shell (1 file). Work enters through 6 doors; the busiest is Verify, which reaches 6 parts. It publishes to npm. It deploys a site to GitHub Pages. People run living-scenes. People import @charter-worlds/living-scenes. People run the game.

## What changed since 2027-01-01 (23d3f4a)

- Publish (.github/workflows/publish.yml) is no longer a door.
- Publish (.github/workflows/release.yml) is a new door. It starts by hand. It runs scripts/build.js, scripts/smoke.mjs and test/.
- examples/lamp.json is now also read by .github/workflows/release.yml.
- examples/tick.json is now also read by .github/workflows/release.yml.
- package.json is now also read by .github/workflows/release.yml.
- 1 file moved, across 1 part.

## What comes in

1. **Verify.** On a pull request; on a push. Runs scripts/build.js, scripts/smoke.mjs, site/astro.config.mjs and 9 more.
2. **Publish.** By hand. On a tag push, it runs scripts/build.js, scripts/smoke.mjs and test/.
3. **Documentation.** By hand. On main, it runs site/astro.config.mjs and site/src/.
4. **the game** (what Godot runs). Starts godot/sounding_house/main.tscn.
5. **@charter-worlds/living-scenes** (the package people import). Loads dist/director/index.js, built from a source this map cannot place.
6. **living-scenes** (a command people run). Runs dist/cli/main.js, built from a source this map cannot place.

## What happens through Verify

1. The workflow runs scripts/build.js and scripts/smoke.mjs in scripts, site/astro.config.mjs and site/src/ in the site, and test/ in test.
2. That reaches ai-rpg (1 file), director (4 files) and examples (2 files).
3. It writes to dist/, which is not tracked.

## Who reads the results

Verify writes only to dist/, which is not tracked.

## The other doors

**Publish** runs scripts/build.js, scripts/smoke.mjs and test/ on a tag push, reaches ai-rpg, director and examples, writes to dist/, which is not tracked, and publishes to npm on a tag push.

**Documentation** runs site/astro.config.mjs and site/src/ on main, and deploys the site when run by hand with publish true.

**the game** (what Godot runs) starts godot/sounding_house/main.tscn.

**@charter-worlds/living-scenes** (the package people import) loads dist/director/index.js, built from a source this map cannot place.

**living-scenes** (a command people run) runs dist/cli/main.js, built from a source this map cannot place.

## What breaks what

- **director** is imported by 4 parts (ai-rpg, cli, examples, scripts), and by 1 more only from tests; it sits on the path of 2 doors.
- **ai-rpg** is imported by 2 parts (cli, examples), and by 1 more only from tests; it sits on the path of 2 doors.
- **examples** is imported only from tests, by 1 part (test), and sits on the path of 2 doors.
- **scripts** is imported by no other part and sits on the path of 2 doors.
- **the site** is imported by no other part and sits on the path of 2 doors.
- **test** is imported by no other part and sits on the path of 2 doors.

## What tends to change together

No two source files changed together often enough to name.

Window: 180 days; a pair counts from 3 shared commits, since the window holds fewer than 30 qualifying commits.

## What no test touches

- **godot** is imported by no test.
- **scripts** is imported by no test.

cli is touched by tests only through a spawn: a test runs its files as a child process.

tools/test_fit_motion.py runs in no workflow.

verify.sh runs in no workflow.

## Written but never read

No place this map can see is written, so none goes unread.

## Helpers that look duplicated

No two parts export a helper that looks alike.

## Generated, never hand-edited

Nothing in this repository writes to a tracked place this map can see.

## Hand-authored

People write .github/, the repository root and site/. The data in docs/ is written by no code this map names; 3 writes with paths built at run time may land here.

## Where to start

godot/sounding_house/main.tscn → godot/sounding_house/main.gd → godot/sounding_house/hall.gd → godot/sounding_house/forge.gd → godot/last_post/build.gd

Read those in order to follow one run of the game end to end. This path follows the game (what Godot runs) from its entry, since Verify runs only tests and scripts that import no code here.

## What this map cannot see

- 3 writes and 6 reads use paths built at run time and are not named here.
- 1 write goes to places this repository does not track, so it is not listed as generated.
- 4 writes and 4 reads go to a path their caller passes, not to this repository.
- 1 write and 3 reads go to a temporary directory, not to this repository.
- 8 commands are built at run time and not followed, 1 of them in tests.
- Statistics confidence is low: fewer than 30 qualifying commits in the window, and fewer than 25 source files reach 10 revisions.

Regenerate with `npx --yes @dogfood-lab/atlas map`.
