import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync } from "node:fs";
import { join } from "node:path";
import { tmpdir } from "node:os";

test("a one-light room compiles without an RPG installation", t => {
  const root = mkdtempSync(join(tmpdir(), "lantern-"));
  t.after(() => rmSync(root, {recursive:true,force:true}));
  const target = join(root, "node_modules", "@living-scenes");
  mkdirSync(target, {recursive:true});
  cpSync("packages/director", join(target, "director"), {recursive:true});
  cpSync("node_modules/zod", join(root, "node_modules", "zod"), {recursive:true});
  cpSync("packages/cli/main.js", join(root, "cli.mjs"));
  const run = (...args) => execFileSync(process.execPath, [join(root, "cli.mjs"), ...args],
    { encoding: "utf8", timeout: 10000, stdio: ["ignore","pipe","pipe"], windowsHide: true });
  assert.match(run("--help"), /SCENE VISIT/);
  const files = ["examples/lamp.json", "examples/tick.json"];
  assert.deepEqual(JSON.parse(run(...files)), JSON.parse(readFileSync("godot/lamp.json","utf8")));
  assert.throws(() => run(...files, "--world", "missing.json"), /--world needs @living-scenes\/ai-rpg/);
});
