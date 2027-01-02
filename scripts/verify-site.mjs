import assert from "node:assert/strict";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join, resolve } from "node:path";

const distDir = resolve("site/dist");
const basePrefix = "/living-scenes";
const requiredRoutes = [
  "index.html",
  "handbook/index.html",
  "handbook/getting-started/index.html",
  "handbook/reference/index.html",
];

assert.ok(existsSync(distDir), "site/dist is missing; build the site first");

for (const route of requiredRoutes) {
  const full = join(distDir, route);
  assert.ok(existsSync(full), `Missing required built route: ${route}`);
  const html = readFileSync(full, "utf8");
  assert.ok(html.length > 0, `Built route is empty: ${route}`);
  assert.match(html, /<!doctype html>|<html\b/i, `Invalid HTML document: ${route}`);
}

const htmlFiles = [];
function collect(dir) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) collect(full);
    else if (entry.isFile() && entry.name.endsWith(".html")) htmlFiles.push(full);
  }
}
collect(distDir);
assert.ok(htmlFiles.length >= requiredRoutes.length, "Expected built HTML pages");

let checkedLinks = 0;
const hrefPattern = /\bhref="([^"]+)"/g;
for (const file of htmlFiles) {
  const html = readFileSync(file, "utf8");
  for (const match of html.matchAll(hrefPattern)) {
    const raw = match[1];
    if (!raw.startsWith(basePrefix + "/") && raw !== basePrefix) continue;
    const clean = raw.split(/[?#]/, 1)[0];
    const rel = clean.slice(basePrefix.length).replace(/^\/+/, "");
    const candidate = join(distDir, rel);
    const ok =
      (existsSync(candidate) && statSync(candidate).isFile()) ||
      (existsSync(join(candidate, "index.html")) && statSync(join(candidate, "index.html")).isFile());
    assert.ok(ok, `Broken internal link ${raw} in ${file}`);
    checkedLinks++;
  }
}

const rehearsalPath = resolve("examples/rehearsal.html");
if (existsSync(rehearsalPath)) {
  const rehearsal = readFileSync(rehearsalPath, "utf8");
  assert.match(rehearsal, /http-equiv="Content-Security-Policy"/i, "Offline rehearsal HTML must keep a CSP meta tag");
}

console.log(`Site verification passed: ${htmlFiles.length} HTML pages, ${checkedLinks} internal links checked`);
