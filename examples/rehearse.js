// Build an offline rehearsal. The input plate is optional and stays beside the output.
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { landing, scene, visit } from "./engine.js";
import { fromEngine } from "@living-scenes/ai-rpg";
import { sample, focus } from "@living-scenes/director";
import { HEAT_WAKE_THRESHOLD, HEAT_ESCALATION_THRESHOLD } from "@ai-rpg-engine/modules";

export function scenarios() {
  // Register a particular plate without changing the room used for engine tests.
  const quay = structuredClone(scene);
  const anchors = { reeds:[947,372], lantern:[1084,608], rope:[565,538],
    skiff:[280,950], timber:[280,950], descend:[565,538], read:[1084,681] };
  for (const item of [...quay.layers, ...quay.cues, ...quay.actions])
    item.at = anchors[item.id];
  quay.actions[0].label = "Look over the wall";
  quay.actions[1].radius = 80;
  const choices={};
  for (const heat of [0, HEAT_WAKE_THRESHOLD, HEAT_ESCALATION_THRESHOLD]) {
    for (const memory of ["help","none","threat"]) {
      const {world}=landing(heat,memory);
      for (const briefed of [false,true]) for (const moored of [false,true]) {
        const knowledge={...visit.knowledge};
        if (briefed) knowledge.porter="briefed";
        const frame=fromEngine(quay,world,{knowledge,flags:{moored,stairs_open:moored}});
        choices[[heat,memory,briefed,moored].join("/")]=frame;
      }
    }
  }
  return {choices,wake:HEAT_WAKE_THRESHOLD,high:HEAT_ESCALATION_THRESHOLD};
}
export function render() {
  const html=readFileSync(join(dirname(fileURLToPath(import.meta.url)),"rehearsal.html"),"utf8");
  // Only these trusted functions and the projected packets enter the player.
  const payload=JSON.stringify(scenarios()).replaceAll("<","\\u003c");
  return html.replace("/* BIND */",()=>[sample.toString(),focus.toString(),"const data="+payload+";"].join("\n"));
}
if (import.meta.main) {
  const path=process.argv[2] ?? "preview.html";
  writeFileSync(path,render(),{flag:"wx"});
  console.log("Created",path);
}
