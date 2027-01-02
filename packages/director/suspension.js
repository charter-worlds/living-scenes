import { z } from "zod";

// Damped response to an impulse, normalized to the first peak.
// Each hinge is local to its parent. Positive travel is towards +Z.
const hinge = z.strictObject({
  peakDegrees: z.number().min(-30).max(30),
  radiansPerSecond: z.number().min(.15).max(60),
  decay: z.number().min(.05).max(10)
});
export const Suspension = z.strictObject({
  format: z.literal("suspension/1"),
  outer: hinge, inner: hinge,
  reflectionMeters: z.number().min(0).max(343)
});

const compiledCache = new WeakMap();

function compileHinge({ peakDegrees, radiansPerSecond: w, decay: k }) {
  const peak = Math.atan(w / k) / w;
  return { peakDegrees, w, k, peak, scale: peakDegrees * Math.PI / 180 / Math.sin(w * peak) };
}

function matches(packet, cached) {
  const { outer, inner } = packet;
  return packet.format === "suspension/1" &&
    packet.reflectionMeters === cached.reflectionMeters &&
    outer === cached.outerRef && inner === cached.innerRef &&
    outer.peakDegrees === cached.outer.peakDegrees &&
    outer.radiansPerSecond === cached.outer.w &&
    outer.decay === cached.outer.k &&
    inner.peakDegrees === cached.inner.peakDegrees &&
    inner.radiansPerSecond === cached.inner.w &&
    inner.decay === cached.inner.k;
}

function resolveRig(packet) {
  if (packet && typeof packet === "object") {
    const cached = compiledCache.get(packet);
    if (cached && matches(packet, cached)) return cached;
  }
  const rig = Suspension.parse(packet);
  const compiled = {
    outerRef: packet.outer,
    innerRef: packet.inner,
    reflectionMeters: rig.reflectionMeters,
    outer: compileHinge(rig.outer),
    inner: compileHinge(rig.inner),
    returnDelay: rig.reflectionMeters / 343,
  };
  compiledCache.set(packet, compiled);
  return compiled;
}

function displacement(h, t) {
  return h.scale * Math.exp(h.k * (h.peak - t)) * Math.sin(h.w * t);
}

// Sample elapsed seconds since contact. The host owns the outcome and clock.
export function suspendedPose(packet, seconds) {
  const rig = resolveRig(packet);
  if (typeof seconds !== "number" || !Number.isFinite(seconds))
    throw new TypeError("Expected a finite time");
  return {
    outer: seconds <= 0 || seconds > 1000 ? 0 : displacement(rig.outer, seconds),
    inner: seconds <= 0 || seconds > 1000 ? 0 : displacement(rig.inner, seconds),
    returnDelay: rig.returnDelay
  };
}
