import {mkdirSync,readFileSync,readdirSync,writeFileSync} from "node:fs";
import {join} from "node:path";
import assert from "node:assert/strict";

// Emit a single package. No workspace symlinks or workspace manifests travel.
for (const name of ["director","cli","ai-rpg"]) {
  const dest=join("dist",name);
  mkdirSync(dest,{recursive:true});
  const source=join("packages",name);
  for(const file of readdirSync(source).filter(f=>f.endsWith(".js"))) {
    const code=readFileSync(join(source,file),"utf8")
      .replaceAll('"@living-scenes/director"','"../director/index.js"')
      .replaceAll('"@living-scenes/ai-rpg"','"../ai-rpg/index.js"')
      .replace("--world needs @living-scenes/ai-rpg and its engine dependencies. Install the full workspace",
        "--world needs @ai-rpg-engine/modules. Install @ai-rpg-engine/modules@4.3.0");
    assert.ok(!code.includes("@living-scenes/"),"Unresolved workspace in "+file);
    writeFileSync(join(dest,file),code,{mode:name==="cli"?0o755:0o644});
  }
}
