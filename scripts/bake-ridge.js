import { readFileSync, writeFileSync } from "node:fs";
import { bakeWind } from "@living-scenes/director";
const at = name => new URL("../"+name, import.meta.url);
const source = JSON.parse(readFileSync(at("examples/ridge.json"),"utf8"));
writeFileSync(at("godot/ridge.json"), JSON.stringify(bakeWind(source))+"\n");
