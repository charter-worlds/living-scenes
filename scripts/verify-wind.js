import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { bakeWind, windSample } from "@living-scenes/director";

const take=bakeWind(JSON.parse(readFileSync("examples/ridge.json","utf8")));
assert.deepEqual(JSON.parse(readFileSync("godot/ridge.json","utf8")),take,"regenerate the ridge clip");
const exe=process.env.GODOT_BIN || (process.platform==="win32" ? "godot_console.exe" : "godot");
const result=spawnSync(exe,["--headless","--single-threaded-scene","--quit-after","10",
  "--path","godot","--script","res://verify_wind.gd"],
  {stdio:["ignore","pipe","pipe"],encoding:"utf8",windowsHide:true,timeout:30000});
if (result.error) throw result.error;
const log=result.stdout+result.stderr;
console.log(log);
assert.equal(result.status,0);
assert.doesNotMatch(log,/ERROR|FAIL/);
assert.match(log,/Wind checks \d+, failures 0/);
const rows=JSON.parse(log.match(/^WIND (.*)$/m)[1]);
for (const [time,...actual] of rows)
  take.sites.forEach(({id},i)=>assert.ok(Math.abs(windSample(take,id,time)-actual[i])<1e-8,id));
console.log("Wind parity",rows.length*take.sites.length,"samples");

const integration=spawnSync(exe,["--headless","--single-threaded-scene","--quit-after","10",
  "--path","godot","res://last_post/main.tscn","--","--test"],
  {stdio:["ignore","pipe","pipe"],encoding:"utf8",windowsHide:true,timeout:30000});
if (integration.error) throw integration.error;
const report=integration.stdout+integration.stderr;
console.log(report);
assert.equal(integration.status,0);
assert.doesNotMatch(report,/ERROR|FAIL/);
assert.match(report,/Ridge check PASS/);
