import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { tmpdir } from "node:os";
import { landing, visit, scene } from "../examples/engine.js";

const run=(...args)=>execFileSync(process.execPath,["packages/cli/main.js",...args],{
  encoding:"utf8",timeout:10000,stdio:["ignore","pipe","pipe"],
});
const path="examples/landing.json", input="examples/visit.json";
test("actual CLI, engine snapshot, room manifest and ambient import", t=>{
  const dir=mkdtempSync(join(tmpdir(),"living-scenes-"));
  t.after(()=>rmSync(dir,{recursive:true,force:true}));
  function fixture(name,value){
    const file=join(dir,name+".json");
    writeFileSync(file,JSON.stringify(value));
    return file;
  }
  const world=fixture("world",landing().world);
  const local=fixture("perspective",visit);
  const room={id:scene.id,hotspots:[{interactableId:"steps"},{interactableId:"board"}]};
  const rooms=fixture("rooms",{rooms:[room]});
  const forge=fixture("forge",{zones:[{id:scene.zone}],
    ambientLayers:[{id:"dust-1",zoneIds:[scene.zone],type:"dust",intensity:0.1}]});
  const target=join(dir,"scene.json");
  run(path,local,"--world",world,"--rooms",rooms,"--forge",forge,"--out",target);
  const packet=JSON.parse(readFileSync(target));
  assert.equal(packet.people[0].play,"hide_ticket");
  assert.equal(packet.ambient[0].source.id,"dust-1");
  assert.equal(packet.ambient[0].needsBinding,true);
  assert.deepEqual(JSON.parse(run(path,input)),JSON.parse(readFileSync("godot/landing.json")));
  assert.match(run("--help"),/SCENE VISIT/);
  assert.throws(()=>run(),/SCENE VISIT/);
  assert.throws(()=>run(path,input,"--out",input),/overwrite/);
  assert.throws(()=>run(path,input,"--rooms",fixture("missing",{rooms:[]})),/Unknown Charter/);
  assert.throws(()=>run(path,input,"--rooms",fixture("gap",{rooms:[{...room,hotspots:[]}]})),/steps, board/);
  assert.throws(()=>run(path,local,"--world",world,"--out",world),/overwrite/);
});
