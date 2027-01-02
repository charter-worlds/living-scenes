import { z } from "zod";
import { id } from "./schema.js";

// Horizontal world coordinates in metres, +X east and +Z south.
// The propagation heading and the local change of wind bearing are independent.
const point = z.tuple([z.number().min(-1e5).max(1e5), z.number().min(-1e5).max(1e5)]);
const unit = z.number().min(0).max(1);
const member = z.strictObject({
  id, at: point, shelter: unit.default(0),
  caption: z.string().trim().min(1).max(100).optional(),
});
export const Wind = z.strictObject({
  origin: point,
  speed: z.number().min(.1).max(100),
  heading: z.number().min(-360).max(360),
  bearingChange: z.number().min(-45).max(45),
  strength: unit, duration: z.number().min(.5).max(15),
  sites: z.array(z.discriminatedUnion("kind", [
    member.extend({kind:z.literal("grass")}),
    member.extend({kind:z.literal("cloth")}),
    member.extend({kind:z.literal("vane"), stop:z.number().positive().max(60)}),
  ])).min(1).max(128),
}).superRefine((v,ctx) => {
  if (new Set(v.sites.map(s => s.id)).size !== v.sites.length)
    ctx.addIssue({code:"custom",message:"Duplicate wind site"});
});

const hz = 60;
const rad = Math.PI / 180;
const round = n => Math.round(n * 1e7) / 1e7 || 0;
function ramp(x) {
  const u = Math.max(0,Math.min(1,x));
  return u*u*(3-2*u);
}

export function bakeWind(input) {
  const wind = Wind.parse(input);
  const {origin,speed,duration} = wind;
  const east = Math.cos(wind.heading*rad), south = Math.sin(wind.heading*rad);
  const cues = [];
  const sites = wind.sites.map(({id,at,kind,stop,caption,shelter}) => {
    const arrival = round(((at[0]-origin[0])*east+(at[1]-origin[1])*south)/speed);
    if (arrival < 0 || arrival > 120) throw Error("Place the front upstream of " + id + " within 120 seconds");
    // The clip begins at this site's arrival. Everything is at rest before then.
    const gain = wind.strength*(1-shelter);
    const samples = [0];
    let angle=0, velocity=0, contact=null;
    const limit = (stop ?? 0)*rad;
    const tail = kind === "vane" ? 2 : 0;
    for (let i=1; i<=Math.ceil((duration+tail)*hz); i++) {
      const t=i/hz, u=t/duration;
      const pressure=gain*ramp(u/.19)*ramp((1-u)/.45)*(.93+.07*Math.sin(t*9));
      if (kind !== "vane") {
        samples.push(round(pressure));
        continue;
      }
      // Damped shaft with a bilateral hard stop. Integrate once during authoring.
      const target=pressure*wind.bearingChange*rad;
      velocity += (108*(target-angle)-14*velocity)/hz;
      angle += velocity/hz;
      if (Math.abs(angle) >= limit) {
        angle = Math.sign(angle)*limit;
        velocity=0;
        contact ??= t;
      }
      samples.push(Math.min(limit, Math.max(-limit, round(angle))));
    }
    samples[samples.length-1]=0;
    const delay = kind==="vane" ? contact : (kind==="cloth" ? .24 : 0);
    if (caption && gain>0 && delay!==null)
      cues.push({id,at:round(arrival+delay),caption});
    return {id,kind,at,arrival,samples};
  });
  return {format:"living-wind/1", hz, origin, speed, direction:[round(east),round(south)],
    sites, cues:cues.sort((a,b)=>a.at-b.at)};
}

const siteIndexCache = new WeakMap();

function siteLookup(packet, id) {
  let index = siteIndexCache.get(packet);
  if (!index || index.size !== packet.sites.length) {
    index = new Map(packet.sites.map(s => [s.id, s]));
    siteIndexCache.set(packet, index);
  }
  return index.get(id);
}

export function windSample(packet,id,seconds,lag=0) {
  if (!Number.isFinite(seconds) || !Number.isFinite(lag) || lag<0)
    throw Error("Expected a finite time and nonnegative delay");
  const site=siteLookup(packet,id);
  if (!site) throw Error("Unknown wind site " + id);
  const f=(seconds-site.arrival-lag)*packet.hz;
  if (f<=0 || f>=site.samples.length-1) return 0;
  const k=Math.floor(f);
  return site.samples[k]+(site.samples[k+1]-site.samples[k])*(f-k);
}
