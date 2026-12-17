"use strict";
// SideQuest for the web. Progress is kept in this browser (localStorage). Every quest pack and 3 rerolls a day are unlocked here.
const VIBES = { explore: ["Explore", "🗺️", "#ff9500"], create: ["Create", "🎨", "#ff2d55"], connect: ["Connect", "🤝", "#007aff"], learn: ["Learn", "💡", "#af52de"], chill: ["Chill", "🌿", "#34c759"], bold: ["Bold", "⚡️", "#ff3b30"] };
const PACKS = { starter: ["Starter Trail", "Everyday quests to get you moving.", "🚶"], urban: ["Urban Explorer", "Hidden corners of your own town.", "🏙️"], nightowl: ["Night Owl", "Quests that only work after dark.", "🌙"],
  courage: ["Social Courage", "Small brave moments with real people.", "🫶"], polyglot: ["Polyglot & Brain", "Bite-sized learning, out in the world.", "📚"] };
const XP = { 1: 40, 2: 75, 3: 120 }, DIFF = { 1: "Easy", 2: "Medium", 3: "Hard" }, REROLLS = 3;
const Q = Object.fromEntries(QUESTS.map(([id, title, detail, vibe, d, slots, pack]) => [id, { id, title, detail, vibe, d, slots, pack, xp: XP[d] }]));
let st = Object.assign({ xp: 0, journal: [], vibe: null, day: "", qid: null, accepted: false, rerolls: 0, onboarded: false, packs: Object.keys(PACKS) }, K.get("state", {}));
let tab = "today", openEntry = null;
const $ = document.getElementById("app");
const save = () => { try { K.set("state", st); return true; } catch { K.toast("Browser storage is full. Delete some journal photos."); return false; } };
const dayKey = (d = new Date()) => K.iso(K.day(d));
const slotNow = () => { const h = new Date().getHours(); return h >= 5 && h < 12 ? "morning" : h < 17 && h >= 12 ? "afternoon" : h < 22 && h >= 17 ? "evening" : "night"; };
const fits = (q, s) => !q.slots.length || q.slots.includes(s);
function hash(str) { let h = 2166136261; for (const c of str) { h ^= c.charCodeAt(0); h = Math.imul(h, 16777619); } return h >>> 0; }
function pick(salt) {
  const slot = slotNow(), cut = Date.now() - 21 * 864e5, recent = new Set(st.journal.filter((e) => e.date > cut).map((e) => e.qid));
  const avail = Object.values(Q).filter((q) => st.packs.includes(q.pack)), vibeOk = (q) => !st.vibe || q.vibe === st.vibe;
  const pool = [avail.filter((q) => vibeOk(q) && fits(q, slot) && !recent.has(q.id)), avail.filter((q) => vibeOk(q) && !recent.has(q.id)), avail.filter((q) => fits(q, slot) && !recent.has(q.id)), avail].find((p) => p.length);
  if (!pool) return null; const w = pool.flatMap((q) => (q.pack === "starter" ? [q] : [q, q]));
  let h = hash(`${dayKey()}|${st.vibe || "any"}|${salt}`); h = Math.imul(h ^ (h >>> 15), 2246822507) >>> 0; return w[h % w.length].id;
}
function refresh() { const k = dayKey(); if (st.day !== k) { st.day = k; st.rerolls = 0; st.accepted = false; st.qid = pick(0); save(); } else if (!st.qid) { st.qid = pick(0); save(); } }
const doneToday = () => st.journal.some((e) => dayKey(new Date(e.date)) === dayKey());
const need = (l) => 50 * (l - 1) * l;
const level = () => { let l = 1; while (st.xp >= need(l + 1)) l++; return l; };
const rank = (l) => (l === 1 ? "Homebody" : l === 2 ? "Wanderer" : l <= 4 ? "Scout" : l <= 6 ? "Pathfinder" : l <= 9 ? "Trailblazer" : l <= 14 ? "Adventurer" : "Legend");
function streak() { const days = new Set(st.journal.map((e) => dayKey(new Date(e.date)))); let d = K.day(); if (!days.has(K.iso(d))) d = K.addDays(d, -1); let n = 0; while (days.has(K.iso(d))) { n++; d = K.addDays(d, -1); } return n; }
function best() { const ds = [...new Set(st.journal.map((e) => dayKey(new Date(e.date))))].sort(); let b = 0, r = 0, p = null; for (const k of ds) { r = p && K.iso(K.addDays(K.parse(p), 1)) === k ? r + 1 : 1; b = Math.max(b, r); p = k; } return b; }
const count = (v) => st.journal.filter((e) => e.vibe === v).length;
function badges() {
  const t = st.journal.length, ph = st.journal.filter((e) => e.photo).length, vs = new Set(st.journal.map((e) => e.vibe)).size, b = best();
  return [["👟", "First Step", "Complete your first quest", t >= 1], ["🔟", "Regular", "Complete 10 quests", t >= 10], ["⭐️", "Seasoned", "Complete 50 quests", t >= 50], ["🔥", "On a Roll", "3-day streak", b >= 3],
    ["🔥", "Week Warrior", "7-day streak", b >= 7], ["⚡️", "Unstoppable", "30-day streak", b >= 30], ["📸", "Shutterbug", "10 quests with photo proof", ph >= 10], ["✨", "Renaissance", "A quest in every vibe", vs === 6],
    ["🛡️", "Brave Heart", "5 Bold quests", count("bold") >= 5], ["👥", "People Person", "5 Connect quests", count("connect") >= 5]];
}
function setTab(t) { tab = t; openEntry = null; render(); scrollTo(0, 0); }
function render() {
  if (!st.onboarded) return onboarding();
  refresh();
  K.tabs([["today", "🧭", "Today"], ["journal", "📖", "Journal"], ["packs", "🎒", "Packs"], ["profile", "🏅", "Profile"]], tab, setTab);
  ({ today, journal, packs, profile })[tab]();
}
function onboarding() {
  $.innerHTML = `<div style="text-align:center;padding:40px 8px 10px"><div style="font-size:72px">🧭</div><h1 style="font-size:40px;margin:8px 0">SideQuest</h1>
    <p class="sub" style="font-size:17px">Every day, one small real-world adventure. Do it, snap proof, earn XP and build your quest journal.</p>
    <h3>What's your vibe?</h3><div class="vibes" style="flex-wrap:wrap;justify-content:center">${Object.entries(VIBES).map(([k, v]) => `<span style="--v:${v[2]}" onclick="st.vibe='${k}';st.onboarded=true;st.qid=null;save();render()">${v[1]} ${v[0]}</span>`).join("")}</div>
    <button class="ghost" onclick="st.onboarded=true;save();render()">Surprise me</button></div>`;
}
function today() {
  const l = level(), lo = need(l), hi = need(l + 1), q = Q[st.qid], done = doneToday(), last = st.journal[0];
  const v = q ? VIBES[q.vibe] : null;
  $.innerHTML = `<header class="top"><h1>Today</h1></header>
    <div class="card lvl"><div class="grow"><b>Level ${l} · ${rank(l)}</b><div class="progress" style="margin:8px 0 4px"><div style="width:${((st.xp - lo) / (hi - lo)) * 100}%"></div></div><span class="small">${hi - st.xp} XP to level ${l + 1}</span></div>
      <div class="streak">🔥<b>${streak()}</b></div></div>
    <div class="sec">Today's vibe</div>
    <div class="vibes"><span style="--v:#8e8e93" class="${!st.vibe ? "on" : ""}" onclick="setVibe(null)">🎲 Any</span>${Object.entries(VIBES).map(([k, x]) => `<span style="--v:${x[2]}" class="${st.vibe === k ? "on" : ""}" onclick="setVibe('${k}')">${x[1]} ${x[0]}</span>`).join("")}</div>
    ${done ? `<div class="card" style="text-align:center;padding:28px 16px"><div style="font-size:56px">🏆</div><h2 style="margin:6px 0">Quest complete!</h2><b style="color:var(--acc)">${last ? `${K.esc(last.title)} · +${last.xp} XP` : ""}</b>
        <p class="sub">A new quest unlocks tomorrow. Come back to keep your streak going.</p></div>`
      : q ? `<div class="quest" style="--v:${v[2]};margin-top:12px"><div class="meta">${v[1]} ${v[0].toUpperCase()} · ${DIFF[q.d].toUpperCase()} · ${q.xp} XP</div><h2>${K.esc(q.title)}</h2><p>${K.esc(q.detail)}</p>
        ${st.accepted ? `<button class="wide" onclick="complete()">✓ I did it</button>` : `<button class="wide" onclick="st.accepted=true;save();render();K.buzz()">Accept quest</button>`}
        <button class="ghost wide" style="margin-top:8px" onclick="reroll()" ${st.rerolls >= REROLLS ? "disabled" : ""}>🎲 Reroll (${REROLLS - st.rerolls} left)</button></div>`
      : `<div class="empty"><div class="e">❓</div>No quest found. Try another vibe.</div>`}
    <p class="small" style="text-align:center;margin:16px">Be safe, respect people and places, and skip any quest that doesn't suit you.</p>`;
}
function setVibe(v) { st.vibe = v; if (!doneToday() && !st.accepted) st.qid = pick(st.rerolls); save(); render(); }
function reroll() { if (st.rerolls >= REROLLS || doneToday()) return; st.rerolls++; st.accepted = false; const prev = st.qid; let n = pick(st.rerolls), a = 0; while (n === prev && a < 5) n = pick(st.rerolls * 31 + ++a); st.qid = n; save(); render(); }
let proof = null;
function complete() {
  const q = Q[st.qid]; proof = null;
  K.sheet("Complete quest", `<div class="card" style="margin-top:0"><b>${K.esc(q.title)}</b><div class="small">${q.xp} XP + streak bonus + 15 XP for photo proof</div></div>
    <button class="gray wide" id="f-ph" onclick="document.getElementById('cam').click()">📷 Add photo proof</button>
    <div class="form" style="margin-top:12px"><div class="field"><textarea id="f-n" rows="4" placeholder="How did it go? (optional)"></textarea></div></div>`, { saveLabel: "Done", onSave: () => {
    const earned = q.xp + Math.min(streak(), 7) * 5 + (proof ? 15 : 0), before = level();
    st.journal.unshift({ id: K.uid(), qid: q.id, title: q.title, vibe: q.vibe, xp: earned, date: Date.now(), note: K.val("f-n").trim(), photo: proof });
    st.xp += earned; st.accepted = false;
    if (!save()) { st.journal.shift(); st.xp -= earned; return false; }
    render(); celebrate(earned, level() > before);
  } });
}
document.getElementById("cam").addEventListener("change", (e) => {
  const f = e.target.files[0]; if (!f) return; const img = new Image();
  img.onload = () => { const s = Math.min(1, 700 / Math.max(img.width, img.height)), cv = document.createElement("canvas"); cv.width = img.width * s; cv.height = img.height * s;
    cv.getContext("2d").drawImage(img, 0, 0, cv.width, cv.height); proof = cv.toDataURL("image/jpeg", 0.7); URL.revokeObjectURL(img.src); const b = document.getElementById("f-ph"); if (b) b.textContent = "📷 Photo added ✓"; };
  img.src = URL.createObjectURL(f); e.target.value = "";
});
function celebrate(xp, up) {
  const l = level(), d = document.createElement("div"); d.className = "pop"; d.onclick = () => d.remove();
  d.innerHTML = `<div><div class="e">🎉</div><div class="x">+${xp} XP</div><b>${up ? "Level up! " : ""}Level ${l} · ${rank(l)}</b><p class="small">Tap to close</p></div>`;
  document.body.appendChild(d); K.buzz(40); setTimeout(() => d.remove(), 3500);
}
function journal() {
  if (openEntry) { const e = st.journal.find((x) => x.id === openEntry); if (!e) { openEntry = null; return journal(); } const v = VIBES[e.vibe];
    $.innerHTML = `<header class="top"><button class="ghost" onclick="openEntry=null;render()">‹ Journal</button></header>
      <div class="small">${v[1]} ${v[0]} · ${K.fmtDate(e.date, { weekday: "long", month: "long", day: "numeric", year: "numeric" })}</div><h1 style="margin:6px 0">${K.esc(e.title)}</h1><b style="color:var(--acc)">+${e.xp} XP</b>
      ${e.photo ? `<img class="jphoto" src="${e.photo}" alt="">` : ""}
      <div class="sec">Notes</div><div class="form"><div class="field"><textarea rows="5" placeholder="Add a note" onchange="st.journal.find(x=>x.id==='${e.id}').note=this.value;save();K.toast('Saved')">${K.esc(e.note)}</textarea></div></div>
      <button class="danger wide" onclick="if(confirm('Delete this entry? Its XP is removed too.')){const e=st.journal.find(x=>x.id==='${e.id}');st.xp=Math.max(0,st.xp-e.xp);st.journal=st.journal.filter(x=>x!==e);save();openEntry=null;render()}">Delete entry</button>`; return; }
  $.innerHTML = `<header class="top"><h1>Journal</h1></header>
    ${st.journal.length ? `<div class="list">${st.journal.map((e) => { const v = VIBES[e.vibe]; return `<div class="item" onclick="openEntry='${e.id}';render();scrollTo(0,0)"><div class="icon" style="background:${v[2]}22">${e.photo ? `<img src="${e.photo}" style="width:100%;height:100%;object-fit:cover;border-radius:inherit">` : v[1]}</div>
      <div class="grow"><b>${K.esc(e.title)}</b><span class="small">${K.fmtDate(e.date)}${e.note ? " · " + K.esc(e.note.slice(0, 40)) : ""}</span></div><b style="color:var(--acc)">+${e.xp}</b></div>`; }).join("")}</div>`
      : `<div class="empty"><div class="e">📖</div>Your journal is empty.<br>Complete today's quest to start it.</div>`}`;
}
function packs() {
  $.innerHTML = `<header class="top"><h1>Packs</h1></header><p class="sub" style="margin:0 4px 8px">Every pack is unlocked on the web. Turn packs off to keep them out of your daily pick.</p>
    <div class="list">${Object.entries(PACKS).map(([k, p]) => { const n = Object.values(Q).filter((q) => q.pack === k).length, on = st.packs.includes(k);
      return `<div class="item"><div class="icon" style="background:var(--line)">${p[2]}</div><div class="grow"><b>${p[0]}</b><span class="small">${n} quests · ${p[1]}</span></div>
        <input type="checkbox" ${on ? "checked" : ""} ${k === "starter" ? "disabled" : ""} onchange="togglePack('${k}',this.checked)"></div>`; }).join("")}</div>`;
}
function togglePack(k, on) { st.packs = on ? [...new Set([...st.packs, k])] : st.packs.filter((x) => x !== k); if (!st.accepted && !doneToday()) st.qid = pick(st.rerolls); save(); }
function profile() {
  const l = level();
  $.innerHTML = `<header class="top"><h1>Profile</h1></header>
    <div class="card" style="text-align:center"><div style="font-size:48px;font-weight:900">${l}</div><div class="small">LEVEL</div><b>${rank(l)}</b><div class="small">${st.xp} XP total · ${need(l + 1) - st.xp} to next level</div></div>
    <div class="grid2"><div class="card"><div class="small">Current streak</div><b style="font-size:22px">🔥 ${streak()}</b></div><div class="card"><div class="small">Best streak</div><b style="font-size:22px">🏆 ${best()}</b></div></div>
    <div class="sec">Vibes</div><div class="list">${Object.entries(VIBES).map(([k, v]) => `<div class="item"><span>${v[1]}</span><div class="grow">${v[0]}</div><b>${count(k)}</b></div>`).join("")}</div>
    <div class="sec">Badges</div><div class="badges">${badges().map(([i, n, d, ok]) => `<div class="${ok ? "" : "off"}"><i>${i}</i><div><b>${n}</b><span>${d}</span></div></div>`).join("")}</div>
    <div class="list" style="margin-top:18px"><div class="item" onclick="K.download('sidequest-journal.csv',K.csv([['Date','Quest','Vibe','XP','Note'],...st.journal.map(e=>[new Date(e.date).toISOString().slice(0,10),e.title,e.vibe,e.xp,e.note])]))">📤<div class="grow">Export journal (CSV)</div>›</div>
      <div class="item" style="color:var(--red)" onclick="if(confirm('Reset all XP, streaks and journal entries?')){st=Object.assign(st,{xp:0,journal:[],qid:null,accepted:false,rerolls:0});save();render()}">🗑️<div class="grow">Reset progress</div></div></div>
    <p class="small" style="text-align:center;margin:16px">Your journal stays in this browser.<br><a href="https://github.com/mabram12/sidequest-daily">Source on GitHub</a></p>`;
}
render();
