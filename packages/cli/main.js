#!/usr/bin/env node
import { readFileSync, writeFileSync, renameSync, rmSync } from "node:fs";
import { resolve } from "node:path";
import { parseArgs } from "node:util";
import { direct, Scene, auditRoom, forgeLayers } from "@living-scenes/director";
import { fromEngine } from "@living-scenes/ai-rpg";

const read = file => JSON.parse(readFileSync(file, "utf8").replace(/^\uFEFF/, ""));
const usage = "living-scenes SCENE VISIT [--world SNAPSHOT] [--forge PROJECT] [--rooms MANIFEST] [--out PATH]";
function main() {
  const { values: v, positionals } = parseArgs({
    allowPositionals: true, options: {
      help: { type: "boolean" }, world: { type: "string" }, rooms: { type: "string" },
      forge: { type: "string" }, out: { type: "string" },
    },
  });
  if (v.help) return console.log(usage);
  if (positionals.length !== 2) throw Error(usage);
  const scene = Scene.parse(read(positionals[0]));
  const visit = read(positionals[1]);
  if (v.rooms) {
    const room = read(v.rooms).rooms.find(r => r.id === scene.id);
    if (!room) throw Error("Unknown Charter room " + scene.id);
    const missing = auditRoom(scene, room);
    if (missing.length) throw Error("Missing Charter hotspots: " + missing.join(", "));
  }
  const packet = v.world ? fromEngine(scene, read(v.world), visit) : direct(scene, visit);
  if (v.forge) {
    const layers = forgeLayers(read(v.forge), scene.zone);
    for (const item of layers) console.error("Unbound World Forge ambient layer " + item.source.id);
    packet.ambient = layers;
  }
  const json = JSON.stringify(packet, null, 2) + "\n";
  if (!v.out) return process.stdout.write(json);
  const target = resolve(v.out);
  if ([...positionals,v.world,v.rooms,v.forge].some(f => f && resolve(f).toLowerCase() === target.toLowerCase()))
    throw Error("Refusing to overwrite an input");
  const tmp = target + "." + process.pid + ".tmp";
  writeFileSync(tmp, json, { flag: "wx" });
  try { renameSync(tmp, target); } finally { rmSync(tmp, { force: true }); }
}
try { main(); } catch (e) {
  console.error("living-scenes:", e.message);
  process.exitCode = 1;
}
