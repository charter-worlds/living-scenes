import { deriveNpcRelationshipPure, HEAT_KEY, HEAT_WAKE_THRESHOLD,
  HEAT_ESCALATION_THRESHOLD } from "@ai-rpg-engine/modules";
import { z } from "zod";
import { parseScene, direct } from "@living-scenes/director";

function severity(value) {
  if (!Number.isFinite(value) || value < 0) throw Error("Invalid engine heat");
  if (value >= HEAT_ESCALATION_THRESHOLD) return "pursued";
  if (value >= HEAT_WAKE_THRESHOLD) return "noticed";
  return "quiet";
}

// Knowledge is a per-observer decision by the host, never inferred from global heat.
// The pure reader avoids populating missing cognition or mutating a live save.
const hostVisit = z.strictObject({
  present: z.array(z.string()).optional(),
  knowledge: z.record(z.string(), z.enum(["stranger", "familiar", "briefed"])).default({}),
  flags: z.record(z.string(), z.boolean()).default({}),
});

export function fromEngine(scene, world, visit = {}) {
  const { knowledge, flags, present } = hostVisit.parse(visit);
  const s = parseScene(scene);
  const peopleIds = new Set(s.people.map(p => p.id));
  for (const id of [...Object.keys(knowledge), ...(present ?? [])]) {
    if (!peopleIds.has(id)) throw Error("Unknown observer " + id);
  }
  const presentSet = present ? new Set(present) : null;
  const player = world.entities[world.playerId];
  if (!player || player.zoneId !== s.zone) throw Error("Player outside scene zone");
  const people = {};
  for (const { id } of s.people) {
    // The host may narrow a whole zone to just this room, shift or camera.
    if (presentSet && !presentSet.has(id)) continue;
    if (!Object.hasOwn(world.entities, id) || id === player.id) continue;
    const entity = world.entities[id];
    if (entity.zoneId !== s.zone) continue;
    // Noncombatants need no combat stat. A depleted HP pool does suppress performance.
    if (entity.resources.hp !== undefined && !(entity.resources.hp > 0)) continue;
    const known = Object.hasOwn(knowledge, id) ? knowledge[id] : "stranger";
    const observation = { knowledge: known };
    if (known !== "stranger")
      observation.scores = deriveNpcRelationshipPure(world, id, world.playerId);
    if (known === "briefed")
      observation.heat = severity(world.globals[HEAT_KEY] ?? 0);
    people[id] = observation;
  }
  return direct(s, { tick: world.meta.tick, flags, people });
}
