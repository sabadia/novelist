"""Build ``review.html``: a self-contained, offline page for rating the blinded pairs.

The page embeds ``review.json`` only. It never contains ``private-key.json``, so it cannot reveal
which sample came from which arm. Ratings are saved in the browser as you go and downloaded as
``ratings.json`` in the format ``evaluation.review.score`` reads.
"""

import json
from pathlib import Path

from evaluation.review import DIMENSIONS

TEMPLATE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Blinded scene review</title>
<style>
  body { font: 16px/1.55 system-ui, "Noto Sans Bengali", sans-serif; max-width: 1180px;
         margin: 0 auto; padding: 1rem; color: #1a1c1f; }
  header { position: sticky; top: 0; background: #fff; padding: .5rem 0; border-bottom: 1px solid #ccc;
           display: flex; gap: 1rem; align-items: center; flex-wrap: wrap; z-index: 2; }
  .case { border: 1px solid #ccc; border-radius: 8px; margin: 1.5rem 0; padding: 1rem; }
  .brief { background: #f5f6f8; border-radius: 6px; padding: .75rem 1rem; font-size: .93rem; }
  .brief p { margin: .3rem 0; }
  .pair { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; margin-top: 1rem; }
  @media (max-width: 900px) { .pair { grid-template-columns: 1fr; } }
  .sample { border: 1px solid #ddd; border-radius: 6px; padding: .75rem; }
  .text { white-space: pre-wrap; max-height: 28rem; overflow: auto; border-bottom: 1px solid #eee;
          padding-bottom: .5rem; }
  .impact { font-size: .88rem; background: #fafafa; padding: .5rem; margin: .5rem 0; }
  .scores { display: grid; grid-template-columns: auto 1fr; gap: .25rem .75rem; align-items: center; }
  textarea { width: 100%; box-sizing: border-box; }
  button { font: inherit; padding: .4rem .9rem; }
  .missing { outline: 2px solid #c0392b; }
</style>
</head>
<body>
<header>
  <strong>Blinded scene review</strong>
  <label>Reviewer name <input id="reviewer" size="16"></label>
  <span id="progress"></span>
  <button id="download">Download ratings.json</button>
  <span id="message"></span>
</header>
<p>Rate each scene from 1 (fails substantially) to 5 (reads as finished). A <em>critical defect</em>
makes the scene unusable without a rewrite, such as an unauthorised reveal or a reversed injury.
Read the canon constraints first. Then choose which scene you prefer, or a tie.</p>
<main id="cases"></main>
<script id="data" type="application/json">__DATA__</script>
<script>
const PAIRS = JSON.parse(document.getElementById("data").textContent);
const DIMENSIONS = __DIMENSIONS__;
const STORE = "novelist-review-" + PAIRS.map(p => p.fixture.id).join(",");
const state = JSON.parse(localStorage.getItem(STORE) || "null") || {reviewer: "", ratings: {}, preferences: {}};

function el(tag, attrs, ...children) {
  const node = document.createElement(tag);
  for (const [key, value] of Object.entries(attrs || {})) {
    if (key === "class") node.className = value; else node.setAttribute(key, value);
  }
  for (const child of children) node.append(child);
  return node;
}
const save = () => { localStorage.setItem(STORE, JSON.stringify(state)); progress(); };
function sampleState(id) {
  return state.ratings[id] || (state.ratings[id] = {scores: {}, impact_score: undefined, critical_defect: "", continuity_notes: ""});
}
function impactBlock(raw) {
  let passages = [];
  try { passages = JSON.parse(raw).passages || []; } catch (e) { return el("div", {class: "impact"}, raw); }
  if (!passages.length) return el("div", {class: "impact"}, "Impact check: no affected passages listed.");
  const box = el("div", {class: "impact"}, "Impact check: passages the edit is said to affect");
  for (const p of passages) box.append(el("div", {}, "\\u201c" + p.quote + "\\u201d \\u2014 " + p.reason));
  return box;
}
function sampleCard(pair, id, label) {
  const data = pair.samples[id], mine = sampleState(id);
  const card = el("div", {class: "sample"}, el("h3", {}, "Scene " + label));
  card.append(el("div", {class: "text"}, data.text), impactBlock(data.impact));
  const grid = el("div", {class: "scores"});
  for (const name of DIMENSIONS) {
    const select = el("select", {"data-sample": id, "data-dim": name}, el("option", {value: ""}, "\\u2014"));
    for (let n = 1; n <= 5; n++) select.append(el("option", {value: String(n)}, String(n)));
    select.value = mine.scores[name] || "";
    select.onchange = () => { mine.scores[name] = select.value ? Number(select.value) : undefined; save(); };
    grid.append(el("label", {}, name), select);
  }
  const impact = el("select", {"data-sample": id, "data-dim": "impact_score"}, el("option", {value: ""}, "\u2014"));
  for (let n = 1; n <= 5; n++) impact.append(el("option", {value: String(n)}, String(n)));
  impact.value = mine.impact_score || "";
  impact.onchange = () => { mine.impact_score = impact.value ? Number(impact.value) : undefined; save(); };
  grid.append(el("label", {title: "Do the passages listed by the impact check really depend on the edit, and are none missing?"}, "impact check"), impact);
  const defect = el("textarea", {rows: 2, placeholder: "Critical defect (leave empty if none)"});
  defect.value = mine.critical_defect; defect.oninput = () => { mine.critical_defect = defect.value; save(); };
  const notes = el("textarea", {rows: 2, placeholder: "Continuity or impact notes (optional)"});
  notes.value = mine.continuity_notes; notes.oninput = () => { mine.continuity_notes = notes.value; save(); };
  card.append(grid, defect, notes);
  return card;
}
function render() {
  const root = document.getElementById("cases");
  for (const pair of PAIRS) {
    const f = pair.fixture, ids = Object.keys(pair.samples).sort();
    const brief = el("div", {class: "brief"},
      el("p", {}, el("strong", {}, "Brief: "), f.brief),
      el("p", {}, el("strong", {}, "Canon to respect: "), f.canon),
      el("p", {}, el("strong", {}, "Earlier event: "), f.past),
      el("p", {}, el("strong", {}, "Scene intent: "), f.scene),
      el("p", {}, el("strong", {}, "Edit being assessed: "), f.revision));
    const box = el("section", {class: "case", id: "case-" + f.id}, el("h2", {}, f.id + " \\u00b7 " + f.genre), brief);
    const row = el("div", {class: "pair"});
    ids.forEach((id, i) => row.append(sampleCard(pair, id, "AB"[i])));
    const choice = el("div", {}, el("strong", {}, "Preferred scene: "));
    for (const value of ["A", "B", "tie"]) {
      const radio = el("input", {type: "radio", name: "pref-" + f.id, value});
      radio.checked = state.preferences[f.id] === value;
      radio.onchange = () => { state.preferences[f.id] = value; save(); };
      choice.append(el("label", {}, radio, " " + (value === "tie" ? "tie" : "Scene " + value) + "  "));
    }
    box.append(row, choice);
    root.append(box);
  }
}
function missing() {
  const gaps = [];
  if (!state.reviewer.trim()) gaps.push("reviewer name");
  for (const pair of PAIRS) {
    for (const id of Object.keys(pair.samples)) {
      const scores = sampleState(id).scores;
      if (DIMENSIONS.some(d => !scores[d]) || !sampleState(id).impact_score) gaps.push(id);
    }
    if (!state.preferences[pair.fixture.id]) gaps.push(pair.fixture.id + " preference");
  }
  return gaps;
}
function progress() {
  document.getElementById("progress").textContent = missing().length ? missing().length + " item(s) left" : "complete";
}
document.getElementById("reviewer").value = state.reviewer;
document.getElementById("reviewer").oninput = e => { state.reviewer = e.target.value; save(); };
document.getElementById("download").onclick = () => {
  const gaps = missing(), message = document.getElementById("message");
  if (gaps.length) { message.textContent = "Missing: " + gaps.slice(0, 3).join(", ") + (gaps.length > 3 ? "\\u2026" : ""); return; }
  message.textContent = "";
  const ratings = Object.entries(state.ratings).map(([sample, r]) => ({
    sample, reviewer: state.reviewer.trim(), scores: r.scores, impact_score: r.impact_score,
    critical_defect: r.critical_defect, continuity_notes: r.continuity_notes, impact_notes: ""}));
  const blob = new Blob([JSON.stringify({ratings, preferences: state.preferences}, null, 2)], {type: "application/json"});
  const link = el("a", {href: URL.createObjectURL(blob), download: "ratings.json"});
  link.click();
};
render(); progress();
</script>
</body>
</html>
"""


def build_review_page(run_dir: Path) -> Path:
    """Write ``review.html`` next to ``review.json`` and return its path."""
    pairs = json.loads((run_dir / "review.json").read_text(encoding="utf-8"))
    # "</" would end the script element early; escaping the slash keeps the JSON valid.
    data = json.dumps(pairs, ensure_ascii=False).replace("</", "<\\/")
    html = TEMPLATE.replace("__DATA__", data).replace(
        "__DIMENSIONS__", json.dumps(list(DIMENSIONS))
    )
    out = run_dir / "review.html"
    out.write_text(html, encoding="utf-8")
    return out
