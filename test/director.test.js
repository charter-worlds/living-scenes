import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { direct, parseScene, Scene, focus, sample, auditRoom, forgeLayers } from "@living-scenes/director";
import { fromEngine } from "@living-scenes/ai-rpg";
import { HEAT_WAKE_THRESHOLD as wake, HEAT_ESCALATION_THRESHOLD as escalate,
  HEAT_KEY, getCognition, addMemory, deriveNpcRelationshipPure, runWorldTick } from "@ai-rpg-engine/modules";
import { scene, landing, visit } from "../examples/engine.js";

const read = p => JSON.parse(readFileSync(p));
const fixture = read("examples/visit.json");
const view = direct(scene, fixture);
const actor = (packet, id) => packet.people.find(p => p.id === id)?.play;

test("the checked-in Godot packet is generated, and omits all private state", () => {
  assert.deepEqual(view, read("godot/landing.json"));
  assert.deepEqual(view.people, fromEngine(scene,landing().world,visit).people);
  assert.doesNotMatch(JSON.stringify(view), /trust|fear|greed|loyalty|heat|when|moored|knowledge/);
  const empty = direct(scene, {tick:1});
  assert.deepEqual(empty.people,[]);
  assert.deepEqual(empty.actions.map(a=>a.id), ["read"]);
  assert.deepEqual(empty.layers.map(a=>a.id), ["reeds","lantern"]);
  assert.equal(empty.cues.length,0);
});

test("authored IDs, fields, queries and unknown facts fail safely", () => {
  const bad = changes => assert.throws(() => Scene.parse({...scene, ...changes}));
  const [a] = scene.layers;
  bad({layers:[a, a]});
  bad({layers:[{ ...a, field:"typo" }]});
  bad({layers:[{ ...a, kind:"glow",amplitude:2 }]});
  bad({id:"constructor"});
  bad({id:"../../escape"});
  bad({fields:[{id:"gust",period:0}]});
  bad({unexpected:true});
  assert.throws(()=>direct(scene, {tick:2,people:{typo:{knowledge:"stranger"}}}));
  assert.throws(()=>direct(scene, {tick:2,flags:{seen:"false"}}));
  assert.throws(()=>direct({...scene,fields:scene.fields.map(f=>({...f,wavelength:5e-324}))},fixture));
  const testScene={...scene, actions:[{...scene.actions[0], when:{blocked:false}}]};
  assert.equal(direct(testScene,{tick:0}).actions.length,0);
  assert.equal(direct(testScene,{tick:0,flags:{blocked:false}}).actions.length,1);
});

test("wind travels, a pinned prop lags, shelter attenuates, reduced motion works on seek", () => {
  const layer = {id:"one",at:[0,0],kind:"sway",field:"wind",amplitude:8};
  const {layers:[a,b,c]}=direct({schema:1,id:"moor",zone:"west",
    fields:[{id:"wind",period:8,wavelength:800}],
    layers:[layer,{...layer,id:"two",at:[100,0],lag:1,shelter:0.5},
      {...layer,id:"three",shelter:1}]},{tick:0});
  for (const t of [0,0.25,1,3,8,13.25,1000]) {
    assert.ok(Math.abs(sample(a,t)/2-sample(b,t+2))<1e-10);
    assert.equal(Math.abs(sample(c,t)),0);
    assert.equal(sample(a,t,true),0);
  }
  assert.throws(()=>sample(a,NaN));
});

test("one focus, hysteresis, line-of-sight allowlist and immediate removal", () => {
  const all=new Set(["steps","board"]);
  assert.equal(focus(view.actions,[449,268],new Set()),null);
  assert.equal(focus(view.actions,[491,271],all,"descend").id,"descend");
  assert.equal(focus(view.actions,[491,271],all).id,"read");
  assert.equal(focus(view.actions,[500,271],all,"descend").id,"read");
  assert.equal(focus(view.actions,[0,0],all),null);
  const gone = direct(scene,{...fixture,flags:{moored:false,stairs_open:true}});
  assert.equal(focus(gone.actions,[449,268],all,"descend"),null);
  assert.equal(actor(gone,"boatman"),"watch_stairs");
});

test("Charter and World Forge retain the source identifiers and report gaps", () => {
  const room={id:scene.id,hotspots:[{interactableId:"steps"}]};
  assert.deepEqual(auditRoom(scene,room),["board"]);
  assert.throws(()=>auditRoom(scene,{...room,id:"elsewhere"}));
  const project={zones:[{id:"west"}],ambientLayers:["fog","rain","glow"].map((type,i)=>
    ({id:"layer-"+i,type,zoneIds:[i===2?"east":"west"],intensity:.4}))};
  const items=forgeLayers(project,"west");
  assert.deepEqual(items.map(i=>i.suggestedKind),["bob",null]);
  items[0].source.intensity=4;
  assert.equal(project.ambientLayers[0].intensity,.4);
  assert.throws(()=>forgeLayers(project,"north"));
  assert.deepEqual(forgeLayers({zones:project.zones},"west"),[]);
});

test("real AI RPG Engine heat thresholds do not tell strangers anything", () => {
  for(const [heat,clip] of [[wake-1,"check_ledger"],[wake,"study_face"],[escalate-1,"study_face"],[escalate,"reach_for_whistle"]]){
    const w=landing(heat).world;
    const snapshot=structuredClone(w);
    const packet=fromEngine(scene,w,visit);
    assert.equal(actor(packet,"watchman"),clip);
    assert.equal(actor(packet,"porter"),"sort_linen");
    assert.equal(actor(fromEngine(scene,w,{...visit,knowledge:{porter:"familiar"}}),"porter"),"sort_linen");
    assert.equal(actor(fromEngine(scene,w),"watchman"),"check_ledger");
    assert.deepEqual(w,snapshot);
  }
});

test("prior help, forgotten help, fear, departure and missing observers are distinct", () => {
  const e=landing(),w=e.world;
  const play=()=>actor(fromEngine(scene,w,visit),"boatman");
  assert.equal(play(),"hide_ticket");
  w.meta.tick+=11;
  assert.equal(play(),"watch_stairs");
  assert.equal(actor(fromEngine(scene,landing(escalate,"threat").world,visit),"boatman"),"back_away");
  w.entities.boatman.zoneId="far-away";
  assert.equal(play(),undefined);
  delete w.entities.boatman;
  assert.equal(play(),undefined);
  assert.throws(()=>fromEngine(scene,w,{knowledge:{intruder:"briefed"}}));
  assert.throws(()=>fromEngine(scene,w,fixture));
  w.globals[HEAT_KEY]=-1;
  assert.throws(()=>fromEngine(scene,w,visit));
  w.entities.captain.zoneId="far-away";
  assert.throws(()=>fromEngine(scene,w,visit));
});

test("new rules for greed and loyalty use the engine's scores without a new ledger", () => {
  const w=landing(escalate,"none").world;
  w.entities.boatman.tags=["merchant"];
  w.entities.boatman.faction="wharf";
  const c=getCognition(w,"boatman");
  addMemory(w,c,"was-helped",w.meta.tick,{helperId:w.playerId});
  const scores=deriveNpcRelationshipPure(w,"boatman","captain");
  assert.equal(scores.greed,70);
  assert.equal(scores.trust,30);
  assert.ok(scores.loyalty>0);
  const alt=structuredClone(scene);
  alt.people[0].rules=[{play:"quote_night_rate",min:{greed:60,loyalty:1},when:{moored:true}}];
  assert.equal(actor(fromEngine(alt,w,visit),"boatman"),"quote_night_rate");
  assert.equal(actor(fromEngine(alt,w,{...visit, flags:{moored:false}}),"boatman"),"coil_line");
});

test("a real quiet world tick changes the projection without advancing time in the scene", () => {
  const e=landing(escalate);
  assert.equal(actor(fromEngine(scene,e.world,visit),"watchman"),"reach_for_whistle");
  for(let i=0;i<40 && e.world.globals[HEAT_KEY]>=escalate;i++) runWorldTick(e);
  assert.ok(e.world.globals[HEAT_KEY]<escalate);
  assert.equal(actor(fromEngine(scene,e.world,visit),"watchman"),"study_face");
});

test("a zone can contain multiple rooms and off-duty or incapacitated observers", () => {
  const world=landing().world;
  const here=present=>fromEngine(scene,world,{...visit,present}).people.map(p=>p.id);
  assert.deepEqual(here(["watchman"]),["watchman"]);
  assert.deepEqual(here([]),[]);
  assert.throws(()=>here(["watchmen"]),/Unknown observer/);
  world.entities.watchman.resources.hp=0;
  assert.deepEqual(here(["watchman","porter"]),["porter"]);
  world.entities.watchman.resources.hp=1;
  world.entities.porter.zoneId="far-away";
  assert.deepEqual(here(["watchman","porter"]),["watchman"]);
  delete world.globals[HEAT_KEY];
  assert.equal(actor(fromEngine(scene,world,visit),"watchman"),"check_ledger");
});

test("parseScene reuses validated scenes across director, room audit and engine adapter", () => {
  const parsed = parseScene(scene);
  assert.strictEqual(parseScene(parsed), parsed);
  assert.deepEqual(direct(parsed, fixture), view);
  assert.deepEqual(auditRoom(parsed, { id: scene.id, hotspots: [{ interactableId: "steps" }] }), ["board"]);
  assert.deepEqual(fromEngine(parsed, landing().world, visit).people, view.people);
  assert.throws(() => parseScene(null));
});
