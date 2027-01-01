import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { suspendedPose } from "@living-scenes/director";

const exe = process.env.GODOT_BIN || (process.platform === "win32" ? "godot_console.exe" : "godot");
function run(args, expected) {
  const r = spawnSync(exe, ["--headless", "--single-threaded-scene", "--quit-after", "10",
    "--path", "godot", ...args], {
    stdio: ["ignore", "pipe", "pipe"], encoding: "utf8", windowsHide: true, timeout: 30000
  });
  if (r.error) throw r.error;
  const log = r.stdout + r.stderr;
  console.log(log);
  assert.equal(r.status, 0);
  assert.doesNotMatch(log, /ERROR|FAIL|instances were leaked/);
  assert.match(log, expected);
  return log;
}
run(["--script", "res://verify_resonance.gd"], /Resonance checks [1-9]\d*, failures 0/);
run(["res://lamp.tscn", "--", "--test"], /Lamp PASS/);
const output = run(["res://sounding_house/main.tscn", "--", "--test"], /Foundry .* PASS/);
const samples = JSON.parse(output.match(/^SUSPENSION (.*)$/m)[1]);
assert.equal(samples.length, 9);
const rig = JSON.parse(readFileSync("godot/sounding_house/rig.json", "utf8"));
for (const [t, outer, inner, delay] of samples) {
  const pose = suspendedPose(rig, t);
  assert.ok(Math.abs(outer - pose.outer) < 1e-7);
  assert.ok(Math.abs(inner - pose.inner) < 1e-7);
  assert.ok(Math.abs(delay - pose.returnDelay) < 1e-7);
}
console.log("Suspension parity", samples.length * 3, "values");
