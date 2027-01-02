import { z } from "zod";

export const id = z.string().regex(/^[a-z][a-z0-9_-]{0,63}$/).refine(
  s => !Object.hasOwn(Object.prototype, s) && s !== "prototype",
  "Expected a safe scene identifier",
);
const unit = z.number().min(0).max(1);
const label = z.string().trim().min(1).max(120);
const point = z.tuple([z.number(), z.number()]);
const flags = z.record(id, z.boolean()).default({});
const list = shape => z.array(z.strictObject(shape)).max(256).default([]);

const field = {
  id, period: z.number().min(0.2).max(600),
  wavelength: z.number().positive().max(1e6),
  heading: z.number().min(-360).max(360).default(0),
  phase: unit.default(0),
};
const attachment = {
  id, field: id, at: point, lag: z.number().min(0).max(60).default(0),
  when: flags,
};
const layer = {
  ...attachment,
  kind: z.enum(["sway", "bob", "glow"]),
  amplitude: z.number().min(-360).max(360),
  shelter: unit.default(0),
};
const cue = { ...attachment, caption: label };
const action = {
  id, target: id, label, at: point, radius: z.number().positive(),
  when: flags,
};

export const score = z.object({
  trust: z.number().min(-100).max(100),
  fear: z.number().min(0).max(100),
  greed: z.number().min(0).max(100),
  loyalty: z.number().min(0).max(100),
}).strict();
const role = {
  id, idle: id,
  rules: list({
    play: id,
    heat: z.enum(["quiet", "noticed", "pursued"]).optional(),
    min: z.strictObject({
      trust: z.number().min(-100).max(100).optional(),
      fear: z.number().min(0).max(100).optional(),
      greed: z.number().min(0).max(100).optional(),
      loyalty: z.number().min(0).max(100).optional(),
    }).default({}),
    when: flags,
  }),
};
export const Scene = z.strictObject({
  schema: z.literal(1), id, zone: id, fields: list(field),
  layers: list(layer), cues: list(cue), actions: list(action), people: list(role),
}).superRefine((s, ctx) => {
  const ids = new Set();
  const fieldIds = new Set(s.fields.map(f => f.id));
  const issue = message => ctx.addIssue({ code: "custom", message });
  for (const item of [...s.fields, ...s.layers, ...s.cues, ...s.actions, ...s.people]) {
    if (ids.has(item.id)) issue("Duplicate id " + item.id);
    ids.add(item.id);
    if ("field" in item && !fieldIds.has(item.field))
      issue("Missing field " + item.field);
    if (item.kind === "glow" && Math.abs(item.amplitude) > 1)
      issue("Glow amplitude must fit in ±1");
  }
});
export const Visit = z.strictObject({
  tick: z.int().nonnegative(),
  flags,
  people: z.record(id, z.strictObject({
    knowledge: z.enum(["stranger", "familiar", "briefed"]),
    heat: z.enum(["quiet", "noticed", "pursued"]).optional(),
    scores: score.optional(),
  })).default({}),
});
