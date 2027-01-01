import {execFileSync} from "node:child_process";
import {mkdtempSync,readFileSync,rmSync,writeFileSync,existsSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import assert from "node:assert/strict";

const slug="living-scenes";
const name="@charter-worlds/"+slug;
const dir=mkdtempSync(join(tmpdir(),slug+"-"));
const opts={encoding:"utf8",timeout:90000,stdio:["ignore","pipe","pipe"],windowsHide:true};
const run=(...args)=>execFileSync(process.execPath,args,{...opts,cwd:dir});
const npm=process.env.npm_execpath;
assert.ok(npm,"Use npm run smoke");
try {
  const [pack]=JSON.parse(execFileSync(process.execPath,[npm,"pack","--ignore-scripts","--json","--pack-destination",dir],opts));
  assert.equal(pack.name,name);
  assert.equal(pack.version,JSON.parse(readFileSync("package.json")).version);
  const files=new Set(pack.files.map(x=>x.path));
  for(const path of ["LICENSE","ART.md","README.md","godot/finish/manifest.json","godot/finish/wood.png","godot/sounding_house/main.tscn"])assert.ok(files.has(path),path);
  for(const path of files)assert.doesNotMatch(path,/(^|\/)(node_modules|\.godot|\.env|site|test|packages|\.github)(\/|$)|\.(?:log|uid|import)$/);
  writeFileSync(join(dir,"package.json"),'{"private":true,"type":"module"}');
  run(npm,"install","--ignore-scripts","--no-audit","--no-fund","--omit=optional","./"+pack.filename);
  const base=join(dir,"node_modules",name);
  const entry=join(base,"dist/cli/main.js");
  assert.ok(existsSync(join(dir,"node_modules",".bin",slug+(process.platform==="win32"?".cmd":""))));
  assert.match(run(entry,"--help"),/SCENE VISIT/);
  assert.ok(!existsSync(join(dir,"node_modules","@ai-rpg-engine")));
  const pair=[join(base,"examples/lamp.json"),join(base,"examples/tick.json")];
  assert.deepEqual(JSON.parse(run(entry,...pair)),JSON.parse(readFileSync(join(base,"godot/lamp.json"))));
  assert.throws(()=>run(entry,...pair,"--world","snapshot.json"),e=>e.stderr.includes("--world needs @ai-rpg-engine/modules"));
  run("--input-type=module","-e",'import {direct} from "@charter-worlds/living-scenes";if(!direct)process.exit(1)');
  console.log(pack.name,pack.version,files.size,"files",pack.size,"bytes, clean installation passed");
} finally {
  rmSync(dir,{recursive:true,force:true});
}
