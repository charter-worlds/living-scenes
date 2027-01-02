import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import test from "node:test";
import { suspendedPose } from "@living-scenes/director";
const rig = JSON.parse(readFileSync(new URL("../godot/sounding_house/rig.json", import.meta.url)));
test("independent, absolute, bounded hinges and a separate return", () => {
  const t = Math.atan(1.98 / .49) / 1.98;
  const p = suspendedPose(rig, t);
  assert.ok(Math.abs(p.outer - 8 * Math.PI / 180) < 1e-10);
  assert.ok(p.inner < 0);
  assert.equal(suspendedPose(rig, -1).outer, 0);
  assert.equal(suspendedPose(rig, 0).inner, 0);
  assert.equal(suspendedPose(rig, Number.MAX_VALUE).inner, 0);
  assert.ok(Math.abs(p.returnDelay - .2) < 1e-10);
  for (let frame = 0; frame < 1200; frame++) {
    const sample = suspendedPose(rig, frame / 60);
    assert.ok(Math.abs(sample.outer) <= p.outer && Math.abs(sample.inner) <= Math.PI / 30);
  }
  assert.deepEqual(suspendedPose(rig, t), p);
});
test("reject unsafe numbers and surplus fields", () => {
  for (const patch of [{reflectionMeters: -1}, {reflectionMeters: Infinity}, {audio: true},
    {outer:{...rig.outer,peakDegrees:31}}, {inner:{...rig.inner,decay:0}}])
    assert.throws(() => suspendedPose({...rig,...patch}, 0));
  assert.throws(() => suspendedPose(null, 0));
  assert.throws(() => suspendedPose(rig, NaN));
  assert.throws(() => suspendedPose(rig, Infinity));
  assert.throws(() => suspendedPose(rig, "0.5"));
});
test("cached rig revalidates when mutated in place", () => {
  const mutable = structuredClone(rig);
  const t = 0.4;
  const first = suspendedPose(mutable, t);
  assert.deepEqual(suspendedPose(mutable, t), first);
  mutable.outer.peakDegrees = 4;
  const half = suspendedPose(mutable, t);
  assert.ok(Math.abs(half.outer - first.outer / 2) < 1e-12);
  mutable.reflectionMeters = 34.3;
  assert.ok(Math.abs(suspendedPose(mutable, t).returnDelay - 0.1) < 1e-12);
  mutable.outer.peakDegrees = 31;
  assert.throws(() => suspendedPose(mutable, t));
});
