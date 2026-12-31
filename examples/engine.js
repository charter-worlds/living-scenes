import { createTestEngine } from "@ai-rpg-engine/core";
import { createCognitionCore, getCognition, addMemory, HEAT_KEY, HEAT_ESCALATION_THRESHOLD } from "@ai-rpg-engine/modules";
import { fromEngine } from "@living-scenes/ai-rpg";
import { readFileSync } from "node:fs";

export const scene = JSON.parse(readFileSync(new URL("./landing.json", import.meta.url), "utf8"));
export const visit = {
  flags: { moored: true, stairs_open: true },
  knowledge: { boatman: "briefed", watchman: "briefed" },
};

export function landing(heat = HEAT_ESCALATION_THRESHOLD, memory = "help") {
  // The engine owns both the ledger and the memory of help.
  const engine = createTestEngine({
    modules: [createCognitionCore()],
    globals: { [HEAT_KEY]: heat },
    entities: ["captain", "watchman", "porter", "boatman"].map(id => ({
      id, name: id, zoneId: scene.zone, tags: id === "watchman" ? ["guard"] : [],
      stats: {}, resources: {}, statuses: [], inventory: [], traits: [],
    })),
    playerId: "captain", startZone: scene.zone,
  });
  const w = engine.world;
  if (memory === "help")
    addMemory(w, getCognition(w, "boatman"), "was-helped", w.meta.tick, { helperId: w.playerId });
  if (memory === "threat") {
    w.entities.boatman.relations = { "player-fear": 50 };
    addMemory(w, getCognition(w, "boatman"), "was-attacked", w.meta.tick, { attackerId: w.playerId });
  }
  return engine;
}

if (import.meta.main)
  console.log(JSON.stringify(fromEngine(scene, landing().world, visit), null, 2));
