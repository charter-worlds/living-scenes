# living-scenes: how it works

Mapped at 2027-01-02 from commit 7f1b25a by Atlas 1.28.0.

## What this is

Direct wind, props and sound cues in Godot with repeatable, seekable motion and three playable scenes. (written by a person)

12 parts, in JavaScript (26 files), GDScript (24 files), Astro (3 files), CSS (3 files), Python (2 files), TypeScript (2 files), HTML (1 file) and shell (1 file). Work enters through 8 doors; the busiest is Verify, which reaches 6 parts. It publishes a package to npm, chosen at run time. It deploys a site to GitHub Pages. People run living-scenes. People run the game.

## What changed since 2027-01-01 (90a3e95)

- Verify now also runs scripts/verify-site.mjs.
- CodeQL (.github/workflows/codeql.yml) is a new door. It starts on a pull request to main; on a push to main; on a schedule (`37 6 * * 1`), Monday at 06:37 UTC; or by hand. It runs no file this map can see.
- Documentation now also runs scripts/verify-site.mjs.
- And 1 more change to a door.
- 5 files added and 19 changed content, across 8 parts.

## What comes in

1. **Verify.** On a pull request; on a push. Runs scripts/build.js, scripts/check-artifact.mjs, scripts/smoke.mjs and 12 more.
2. **Publish.** By hand. On a tag push, it runs scripts/build.js, scripts/check-artifact.mjs, scripts/smoke.mjs and 8 more.
3. **Documentation.** By hand. On main, it runs scripts/verify-site.mjs, site/astro.config.mjs and site/src/.
4. **CodeQL.** On a pull request to main; on a push to main; on a schedule (`37 6 * * 1`), Monday at 06:37 UTC; or by hand. Runs no file this map can see.
5. **OpenSSF Scorecard.** On a `branch_protection_rule` event; on a schedule (`29 17 * * 5`), Friday at 17:29 UTC; or by hand. Runs no file this map can see.
6. **the game** (what Godot runs). Starts godot/sounding_house/main.tscn.
7. **@charter-worlds/living-scenes** (the package's entry, not published from here). Loads dist/director/index.js, built from a source this map cannot place.
8. **living-scenes** (a command people run). Runs dist/cli/main.js, built from a source this map cannot place.

## What happens through Verify

1. The workflow runs 4 files in scripts, site/astro.config.mjs and site/src/ in the site, and test/ in test.
2. That reaches ai-rpg (1 file), director (4 files) and examples (2 files).
3. It writes to dist/, which is not tracked.
4. It uploads coverage to Codecov.

## Who reads the results

Verify writes only to dist/, which is not tracked.

## The other doors

**Publish** runs scripts/build.js, scripts/check-artifact.mjs, scripts/smoke.mjs and 8 more on a tag push, reaches ai-rpg, director and examples, writes to dist/, which is not tracked, and publishes a package to npm, chosen at run time, on a tag push.

**Documentation** runs scripts/verify-site.mjs, site/astro.config.mjs and site/src/ on main, and deploys the site when run by hand with publish true.

**CodeQL** runs no file this map can see and scans code with CodeQL.

**OpenSSF Scorecard** runs no file this map can see and uploads a SARIF report to code scanning.

**the game** (what Godot runs) starts godot/sounding_house/main.tscn.

**@charter-worlds/living-scenes** (the package's entry, not published from here) loads dist/director/index.js, built from a source this map cannot place.

**living-scenes** (a command people run) runs dist/cli/main.js, built from a source this map cannot place.

## What breaks what

- **director** is imported by 4 parts (ai-rpg, cli, examples, scripts), and by 1 more only from tests; it sits on the path of 2 doors.
- **ai-rpg** is imported by 2 parts (cli, examples), and by 1 more only from tests; it sits on the path of 2 doors.
- **scripts** is imported only from tests, by 1 part (test), and sits on the path of 3 doors.
- **examples** is imported only from tests, by 1 part (test), and sits on the path of 2 doors.
- **the site** is imported by no other part and sits on the path of 2 doors.
- **test** is imported by no other part and sits on the path of 2 doors.

## What tends to change together

No two source files changed together often enough to name.

Window: 180 days; a pair counts from 3 shared commits, since the window holds fewer than 30 qualifying commits.

## What no test touches

- **godot** is imported by no test.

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

.github/workflows/ci.yml → scripts/check-artifact.mjs → scripts/verified-archive.mjs

Read those in order to follow one pull request end to end.

## What this map cannot see

- 3 writes and 9 reads use paths built at run time and are not named here.
- 1 write goes to places this repository does not track, so it is not listed as generated.
- 5 writes and 8 reads go to a path their caller passes, not to this repository.
- 9 reads go to the directory the command is run in (examples/ and site/), not to this repository.
- 2 writes and 5 reads go to a temporary directory, not to this repository.
- 1 read goes to the directory the command is run in (site/) or a path its caller passes, not to this repository.
- 12 commands are built at run time and not followed, 1 of them in tests.
- Statistics confidence is low: fewer than 30 qualifying commits in the window, and fewer than 25 source files reach 10 revisions.

Regenerate with `npx --yes @dogfood-lab/atlas map`.
