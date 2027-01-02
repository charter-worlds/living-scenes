import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

function luminance(hex) {
  const clean = hex.replace(/^#/, "");
  assert.match(clean, /^[0-9a-f]{6}$/i, `Expected 6-digit hex color, got ${hex}`);
  const channels = [0, 2, 4].map(i => {
    const s = parseInt(clean.slice(i, i + 2), 16) / 255;
    return s <= 0.04045 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2];
}

function contrastRatio(fg, bg) {
  const l1 = luminance(fg);
  const l2 = luminance(bg);
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
}

function extractToken(css, name) {
  const match = css.match(new RegExp(`${name}\\s*:\\s*(#[0-9a-f]{6})`, "i"));
  assert.ok(match, `Missing CSS token ${name}`);
  return match[1];
}

test("showcase control and surface borders meet WCAG 2.2 SC 1.4.11 (3.0:1)", () => {
  const css = readFileSync("site/src/styles/showcase.css", "utf8");
  const bg = extractToken(css, "--bg");
  const rule = extractToken(css, "--rule");
  const choiceMatch = css.match(/\.choice\{[^}]*border:\s*1px\s+solid\s+(#[0-9a-f]{6})/i);
  const viewerMatch = css.match(/\.viewer\{[^}]*border:\s*1px\s+solid\s+(#[0-9a-f]{6})/i);
  const viewerBgMatch = css.match(/\.viewer\{[^}]*background:\s*(#[0-9a-f]{6})/i);
  const controlsBgMatch = css.match(/\.controls\{[^}]*background:\s*(#[0-9a-f]{6})/i);
  assert.ok(choiceMatch && viewerMatch && viewerBgMatch && controlsBgMatch);

  for (const [label, border, surface] of [
    ["--rule vs --bg", rule, bg],
    ["--rule vs .controls", rule, controlsBgMatch[1]],
    ["--rule vs .viewer", rule, viewerBgMatch[1]],
    [".choice vs --bg", choiceMatch[1], bg],
    [".viewer border vs --bg", viewerMatch[1], bg],
    [".viewer border vs .viewer", viewerMatch[1], viewerBgMatch[1]],
  ]) {
    const ratio = contrastRatio(border, surface);
    assert.ok(ratio >= 3.0, `${label} (${border} vs ${surface}) = ${ratio.toFixed(2)}:1 < 3.0:1`);
  }
});

test("starlight dark and light borders meet WCAG 2.2 SC 1.4.11 (3.0:1)", () => {
  const css = readFileSync("site/src/styles/starlight-custom.css", "utf8");
  const darkBlock = css.match(/:root\[data-theme='dark'\]\s*\{([\s\S]*?)\}/)?.[1];
  const lightBlock = css.match(/:root\[data-theme='light'\]\s*\{([\s\S]*?)\}/)?.[1];
  assert.ok(darkBlock && lightBlock, "Expected dark and light theme blocks");

  for (const [mode, block, surfaces] of [
    ["dark", darkBlock, ["--sl-color-bg", "--sl-color-gray-6", "--ec-frm-trmTtbBg"]],
    ["light", lightBlock, ["--sl-color-bg", "--sl-color-gray-6"]],
  ]) {
    for (const token of ["--sl-color-hairline-light", "--sl-color-hairline", "--st-border-control", "--ec-brdCol"]) {
      const border = extractToken(block, token);
      for (const surfaceToken of surfaces) {
        const surface = extractToken(block, surfaceToken);
        const ratio = contrastRatio(border, surface);
        assert.ok(ratio >= 3.0, `${mode} ${token} vs ${surfaceToken} (${border} vs ${surface}) = ${ratio.toFixed(2)}:1 < 3.0:1`);
      }
    }
  }

  assert.match(css, /site-search button\[data-open-modal\][\s\S]*?border-color:\s*var\(--st-border-control\)/);
  assert.match(darkBlock, /--sl-color-gray-5:\s*#27272a/i);
});

test("rehearsal offline player control borders meet WCAG 2.2 SC 1.4.11 (3.0:1)", () => {
  const html = readFileSync("examples/rehearsal.html", "utf8");
  const bg = extractToken(html, "--bg");
  const line = extractToken(html, "--line");
  const controlMatch = html.match(/button,select,\.file\{[^}]*background:\s*(#[0-9a-f]{6})[^}]*border:\s*1px\s+solid\s+(#[0-9a-f]{6})/i);
  assert.ok(controlMatch, "Expected control background and border rule");
  const [, controlBg, controlBorder] = controlMatch;

  for (const [label, border, surface] of [
    ["control border vs --bg", controlBorder, bg],
    ["control border vs control bg", controlBorder, controlBg],
    ["--line vs --bg", line, bg],
  ]) {
    const ratio = contrastRatio(border, surface);
    assert.ok(ratio >= 3.0, `${label} (${border} vs ${surface}) = ${ratio.toFixed(2)}:1 < 3.0:1`);
  }
});
