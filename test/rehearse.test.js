import test from "node:test";
import assert from "node:assert/strict";
import { Script } from "node:vm";
import { render, scenarios } from "../examples/rehearse.js";

test("each rehearsal state is projected separately without engine globals or relationship values", () => {
  const {choices, high, wake} = scenarios();
  assert.equal(Object.keys(choices).length,36);
  for (const [key,p] of Object.entries(choices)) {
    const [h, memory, informed, alongside] = key.split("/");
    const heat = Number(h);
    const [boatman, watchman, porter] = p.people;
    assert.equal(porter.play, heat >= high && informed === "true" ? "lower_eyes" : "sort_linen");
    assert.equal(watchman.play, heat >= high ? "reach_for_whistle" : heat >= wake ? "study_face" : "check_ledger");
    const moored = alongside === "true";
    assert.equal(p.layers.some(l=>l.id==="rope"),moored);
    assert.equal(p.layers.some(l=>l.id==="skiff"),moored);
    assert.equal(p.actions.some(a=>a.id==="descend"),moored);
    assert.equal(p.cues.length,moored ? 1 : 0);
    if (memory === "threat") assert.equal(boatman.play,"back_away");
    if (memory === "help" && moored)
      assert.equal(boatman.play,heat >= high ? "hide_ticket" : "offer_hand");
    assert.doesNotMatch(JSON.stringify(p), /globals|scores|cognition|knowledge|when|heat/);
  }
});

test("offline player compiles, embeds no footage and loads no external scripts", () => {
  const artifact=render();
  assert.doesNotMatch(artifact,/BIND|data:video|https?:|<script src/);
  const source=artifact.match(/<script>([\s\S]+)<\/script>/)[1];
  new Script(source);
});
