import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { sample } from "@living-scenes/director";

const exe = process.env.GODOT_BIN || (process.platform === "win32" ? "godot_console.exe" : "godot");
const args = ["--headless", "--single-threaded-scene", "--max-fps", "30", "--quit-after", "15",
  "--path", "godot", "--script", "res://verify.gd"];
const result = spawnSync(exe, args, {
  encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], timeout: 30000, windowsHide: true,
});
if (result.error) throw result.error;
const log = result.stdout + result.stderr;
process.stdout.write(log);
assert.equal(result.status, 0);
assert.doesNotMatch(log, /(?:ERROR:|^FAIL )/m);
assert.match(log, /^Living Scenes Godot [1-9]\d* checks, 0 failures\s*$/m);
const views = [
  [JSON.parse(log.match(/^SAMPLES (.*)$/m)[1]), 1.25],
  [JSON.parse(log.match(/^SPATIAL (.*)$/m)[1]), 1.31],
];
const {layers} = JSON.parse(readFileSync("godot/landing.json", "utf8"));
for (const [samples, time] of views) {
  assert.equal(Object.keys(samples).length, layers.length);
  for (const layer of layers) {
    const axis = ["sway","bob","glow"].indexOf(layer.kind);
    const expected = sample(layer, time);
    for (let i = 0; i < 3; i++) {
      assert.ok(Math.abs(samples[layer.id][i] - (i === axis ? expected : 0)) < 0.0001, layer.id);
    }
  }
  console.log("Director / Godot parity", layers.length, "anchors at", time, "s");
}

const resonance = spawnSync(exe, [...args.slice(0,-1),"res://verify_resonance.gd"], {
  encoding:"utf8", stdio:["ignore","pipe","pipe"],timeout:30000,windowsHide:true
});
const transcript = resonance.stdout+resonance.stderr;
process.stdout.write(transcript);
assert.equal(resonance.status,0);
assert.doesNotMatch(transcript,/ERROR:|^FAIL /m);
assert.match(transcript,/^Resonance checks [1-9]\d*, failures 0\s*$/m);
