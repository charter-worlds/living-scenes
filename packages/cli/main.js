#!/usr/bin/env node
import { readFileSync, writeFileSync, renameSync, rmSync } from "node:fs";
import { resolve } from "node:path";
import { parseArgs } from "node:util";
import { direct, parseScene, auditRoom, forgeLayers } from "@living-scenes/director";

const read = file => JSON.parse(readFileSync(file, "utf8").replace(/^\uFEFF/, ""));
const usage = "living-scenes SCENE VISIT [--world SNAPSHOT] [--forge PROJECT] [--rooms MANIFEST] [--out PATH]";
async function adapter() {
  try {
    return await import("@living-scenes/ai-rpg");
  } catch (error) {
    if (error.code !== "ERR_MODULE_NOT_FOUND") throw error;
    throw Error("--world needs @living-scenes/ai-rpg and its engine dependencies. Install the full workspace or omit --world and supply a visit JSON.");
  }
}

async function main() {
  const { values: v, positionals } = parseArgs({
    allowPositionals: true, options: {
      help: { type: "boolean" }, world: { type: "string" }, rooms: { type: "string" },
      forge: { type: "string" }, out: { type: "string" },
    },
  });
  if (v.help) return console.log(usage);
  if (positionals.length !== 2) throw Error(usage);
  const scene = parseScene(read(positionals[0]));
  const visit = read(positionals[1]);
  if (v.rooms) {
    const room = read(v.rooms).rooms.find(r => r.id === scene.id);
    if (!room) throw Error("Unknown Charter room " + scene.id);
    const missing = auditRoom(scene, room);
    if (missing.length) throw Error("Missing Charter hotspots: " + missing.join(", "));
  }
  const packet = v.world ? (await adapter()).fromEngine(scene, read(v.world), visit) : direct(scene, visit);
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
try { await main(); } catch (e) {
  const runtime=["EACCES","EPERM","EROFS","ENOSPC"].includes(e.code);
  const message=e.code==="ENOENT"?"A required input is missing":
    e.syscall?"File operation failed":e.name==="ZodError"?"Scene or visit has invalid fields":
    e instanceof SyntaxError?"Invalid JSON":e.message;
  console.error("living-scenes:", runtime?"SCENE_RUNTIME":"SCENE_INPUT", message);
  console.error("Hint:",runtime?"Check output permissions and disk space.":"Check the scene and visit. Run living-scenes --help for arguments.");
  process.exitCode = runtime?2:1;
}
