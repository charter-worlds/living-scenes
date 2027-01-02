import { Scene, Visit } from "./schema.js";
export { Scene, Visit };

const parsedScenes = new WeakSet();

export function parseScene(scene) {
  if (scene && typeof scene === "object" && parsedScenes.has(scene)) return scene;
  const parsed = Scene.parse(scene);
  parsedScenes.add(parsed);
  return parsed;
}

const allow = (requirements, flags) =>
  Object.entries(requirements).every(([key, value]) => Object.hasOwn(flags, key) && flags[key] === value);

function performance(role, person, flags) {
  if (person.knowledge === "stranger") return role.idle;
  for (const rule of role.rules) {
    if (rule.heat && (person.knowledge !== "briefed" || person.heat !== rule.heat)) continue;
    if (!allow(rule.when, flags)) continue;
    if (Object.entries(rule.min).every(([key, value]) => person.scores?.[key] >= value))
      return rule.play;
  }
  return role.idle;
}

// Strip all hidden flags, proposed alternatives and NPC beliefs before transmission.
export function direct(scene, visit) {
  const s = parseScene(scene);
  const { flags, people, tick } = Visit.parse(visit);
  const peopleIds = new Set(s.people.map(p => p.id));
  for (const id of Object.keys(people)) {
    if (!peopleIds.has(id)) throw Error("Unknown scene person " + id);
  }
  const fieldById = new Map();
  for (const f of s.fields) {
    const theta = f.heading * Math.PI / 180;
    fieldById.set(f.id, {
      period: f.period,
      phase: f.phase,
      wavelength: f.wavelength,
      cos: Math.cos(theta),
      sin: Math.sin(theta),
    });
  }
  const active = items => items.filter(i => allow(i.when, flags)).map(({when, ...rest}) => rest);
  const effects = items => active(items).map(({field, lag, ...item}) => {
    const f = fieldById.get(field);
    const travel = item.at[0] * f.cos + item.at[1] * f.sin;
    const offset = f.phase - lag / f.period - travel / f.wavelength;
    if (!Number.isFinite(offset)) throw Error("Invalid wave offset " + item.id);
    return { ...item, period: f.period, phase: offset - Math.floor(offset) };
  });
  return {
    schema: s.schema, id: s.id, tick, layers: effects(s.layers), cues: effects(s.cues),
    actions: active(s.actions),
    people: s.people.filter(p => Object.hasOwn(people, p.id)).map(role => ({
      id: role.id, play: performance(role, people[role.id], flags),
    })),
  };
}

// The phase has no hidden clock. A seek, a return visit and uninterrupted play agree.
export function sample(layer, seconds, reduced = false) {
  if (!Number.isFinite(seconds)) throw Error("Invalid scene time");
  const turn = (seconds / layer.period + layer.phase) * Math.PI * 2;
  return reduced ? 0 : (1 - layer.shelter) * layer.amplitude *
    (0.8 * Math.sin(turn) + 0.2 * Math.sin(2 * turn));
}

// The caller supplies line of sight and reachability. No nearby action bypasses a wall.
export function focus(actions, [x, y], reachable, previous = "") {
  let best = null;
  let bestDist = Infinity;
  let held = null;
  let heldDist = Infinity;
  for (const a of actions) {
    if (!reachable.has(a.target)) continue;
    const d = Math.hypot(a.at[0] - x, a.at[1] - y);
    if (d > a.radius) continue;
    if (d < bestDist) {
      bestDist = d;
      best = a;
    }
    if (a.id === previous) {
      held = a;
      heldDist = d;
    }
  }
  if (held && heldDist <= bestDist + 6) return held;
  return best;
}

export function auditRoom(scene, room) {
  const s = parseScene(scene);
  if (room.id !== s.id || !Array.isArray(room.hotspots)) throw Error("Mismatched Charter room");
  const hotspotIds = new Set(room.hotspots.map(h => h.interactableId));
  return s.actions.filter(a => !hotspotIds.has(a.target)).map(a => a.target);
}

// Preserve source IDs and all layer data until an artist binds the zone to actual art.
export function forgeLayers(project, zone) {
  if (!project.zones.some(z => z.id === zone)) throw Error("Unknown World Forge zone");
  return (project.ambientLayers ?? []).filter(l => l.zoneIds.includes(zone)).map(layer => ({
    source: structuredClone(layer), zone, needsBinding: true,
    suggestedKind: new Map([["glow", "glow"], ["dust", "sway"], ["fog", "bob"]]).get(layer.type) ?? null,
  }));
}
export { Wind, bakeWind, windSample } from "./wind.js";
export { Suspension, suspendedPose } from "./suspension.js";
