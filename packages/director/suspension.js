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

function displacement({peakDegrees, radiansPerSecond: w, decay: k}, t) {
  const peak = Math.atan(w / k) / w;
  return peakDegrees * Math.PI / 180 * Math.exp(k * (peak - t)) *
    Math.sin(w * t) / Math.sin(w * peak);
}

// Sample elapsed seconds since contact. The host owns the outcome and clock.
export function suspendedPose(packet, seconds) {
  const rig = Suspension.parse(packet);
  const t = z.number().finite().parse(seconds);
  return {
    outer: t <= 0 || t > 1000 ? 0 : displacement(rig.outer, t),
    inner: t <= 0 || t > 1000 ? 0 : displacement(rig.inner, t),
    returnDelay: rig.reflectionMeters / 343
  };
}
