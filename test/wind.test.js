import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { bakeWind, windSample } from "@living-scenes/director";
const example = JSON.parse(readFileSync(new URL("../examples/ridge.json", import.meta.url)));
const packet = bakeWind(example);
test("one front, three sites, different material responses",()=>{
  assert.deepEqual(packet.sites.map(s=>s.arrival),[0,.5,1]);
  assert.deepEqual(packet.cues.map(c=>c.id),["bank","signal","arrow"]);
  assert.ok(packet.cues[2].at>1);
  assert.equal(packet.sites[2].samples.filter(x=>x>=.27).length>5,true);
  for (const {id,arrival,samples} of packet.sites) {
    assert.equal(windSample(packet,id,arrival-.0001),0);
    assert.equal(windSample(packet,id,arrival),0);
    assert.equal(windSample(packet,id,40),0);
    assert.ok(samples.every(v=>Math.abs(v)<=(id==="arrow"?16*Math.PI/180+.0000001:1)));
  }
  assert.equal(windSample(packet,"arrow",.75),0);
  assert.ok(windSample(packet,"signal",.75)>.25);
  assert.ok(windSample(packet,"bank",.75)>.5);
  assert.equal(windSample(packet,"signal",.75,.3),0);
  const times=[.456,.75,1.2,1.8,2.505,2.99];
  const views=t=>packet.sites.map(s=>windSample(packet,s.id,t));
  assert.deepEqual(times.map(views).reverse(),[...times].reverse().map(views));
  assert.deepEqual(packet,bakeWind(example));
  assert.deepEqual(JSON.parse(JSON.stringify(packet)),packet);
});
test("arrival comes from world coordinates, with no screen dependency",()=>{
  assert.deepEqual(bakeWind({...example,origin:[10,0],heading:180}).sites.map(s=>s.arrival),[1,.5,0]);
  assert.deepEqual(bakeWind({...example,heading:90}).sites.map(s=>s.arrival),[0,0,0]);
  assert.deepEqual(bakeWind({...example,speed:4}).sites.map(s=>s.arrival),[0,1,2]);
  const quiet=bakeWind({...example,strength:0});
  assert.deepEqual(quiet.cues,[]);
  assert.ok(quiet.sites.every(s=>s.samples.every(v=>v===0)));
  for (const bearingChange of [0,5,-5]) {
    const p=bakeWind({...example,bearingChange});
    assert.equal(p.cues.length,2);
    assert.equal(Math.sign(windSample(p,"arrow",1.6)),Math.sign(bearingChange));
  }
  const shade=bakeWind({...example,sites:example.sites.map(x=>({...x,shelter:1}))});
  assert.deepEqual(shade.cues,[]);
  const reverse=bakeWind({...example,bearingChange:-22});
  assert.ok(windSample(reverse,"arrow",1.8)<0);
  assert.equal(reverse.cues.length,3);
});
test("reject lost bindings, invalid motion and commands masquerading as weather",()=>{
  for (const change of [{origin:[6,0]},{speed:0},{speed:Infinity},{sites:[]},
    {heading:181},{strength:NaN},{sites:[...example.sites,example.sites[0]]},
    {sites:[{...example.sites[0],at:[4000,0]}]},
    {sites:[{...example.sites[0],release:"sled"}]}])
    assert.throws(()=>bakeWind({...example,...change}));
  assert.throws(()=>windSample(packet,"missing",0));
  assert.throws(()=>windSample(packet,"arrow",NaN));
  assert.throws(()=>windSample(packet,"bank",1,-2));
});
test("windSample cached site index stays accurate across repeated lookups",()=>{
  const copy = structuredClone(packet);
  assert.equal(windSample(copy,"signal",.75),windSample(packet,"signal",.75));
  assert.equal(windSample(copy,"bank",.75),windSample(packet,"bank",.75));
  copy.sites.pop();
  assert.throws(()=>windSample(copy,"arrow",.75));
  assert.equal(windSample(copy,"bank",.75),windSample(packet,"bank",.75));
});
