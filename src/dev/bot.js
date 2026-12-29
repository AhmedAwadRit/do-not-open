// Plays the walkthroughs with the mouse and the keyboard, the way a person would: stand somewhere you can walk to, look, click.
// In the browser console:  const { bot } = await import('/src/dev/bot.js'); await bot();
import { WALKTHROUGHS } from './walkthroughs.js';
const D = () => window.__dno, canvas = document.getElementById('view'), pad = (n) => String(n).padStart(2, '0');
const yieldNow = () => new Promise((r) => { const c = new MessageChannel(); c.port1.onmessage = () => r(); c.port2.postMessage(0); });
const fire = (el, type, o = {}) => el.dispatchEvent(new MouseEvent(type, { bubbles: true, cancelable: true, button: 0, ...o }));
const key = (code, k = /^(Key|Digit)/.test(code) ? code.replace(/^(Key|Digit)/, '').toLowerCase() : code) => { window.dispatchEvent(new KeyboardEvent('keydown', { code, key: k })); window.dispatchEvent(new KeyboardEvent('keyup', { code, key: k })); };
const run = (sec, dt = 0.1) => { for (let t = 0; t < sec - 1e-6 && !D().g.state.over; t += dt) D().step(Math.min(dt, sec - t), false); D().G.scene.updateMatrixWorld(); }; // nothing is drawn, so move the meshes by hand
const pointTo = (x, y) => { const c = D().cursor; let dx = x - c.x, dy = y - c.y; while (Math.abs(dx) + Math.abs(dy) > 0.5) { const a = Math.max(-300, Math.min(300, dx)), b = Math.max(-300, Math.min(300, dy)); fire(window, 'mousemove', { movementX: a, movementY: b }); dx -= a; dy -= b; } };

/* where a person can stand */
let cells = {};
function floor(small) {
  if (cells[small]) return cells[small];
  const r = small ? 0.07 : 0.27, st = 0.15, C = D().R.colliders, ok = (x, z) => Math.abs(x) <= 4.5 - r && z >= -3.95 + r && z <= 4 - r && C.every((c) => Math.hypot(x - Math.max(c[0], Math.min(x, c[2])), z - Math.max(c[1], Math.min(z, c[3]))) >= r);
  const seen = new Set(['0,21']), q = [[0, 21]], out = []; while (q.length) { const [i, j] = q.pop(); out.push([i * st, j * st]); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = (i + a) + ',' + (j + b); if (!seen.has(k) && ok((i + a) * st, (j + b) * st)) { seen.add(k); q.push([i + a, j + b]); } } } return (cells[small] = out);
}
const spotOf = {};
export function stand(id) { // find a place and a direction from which the crosshair lands on it
  const { g, R, P, G, THREE, look } = D(), small = g.state.small, reach = small ? 1.5 : 2.9, box = new THREE.Box3(), pts = [], v = new THREE.Vector3();
  const on = (o) => { for (; o; o = o.parent) if (!o.visible) return false; return true; };
  const at = ([x, z], p) => { P.pos.set(x, 0, z); P.vel.set(0, 0, 0); P.eye = small ? 0.17 : 1.62; P.face(p.x, p.y, p.z); P.update(0, g.state); G.camera.updateMatrixWorld(); const t = look(); return t && t.id === id && t.far <= reach; };
  if (spotOf[id + small] && at(...spotOf[id + small])) return true;
  for (const root of R.spots[id] || []) root.traverse((o) => { if (o.isMesh && on(o)) { box.setFromObject(o); if (box.isEmpty()) return; const c = box.getCenter(new THREE.Vector3()); pts.push(c); for (const k of [0.25, 0.75]) pts.push(v.lerpVectors(box.min, box.max, k).clone(), new THREE.Vector3(c.x + (box.max.x - box.min.x) * (k - 0.5), c.y + (box.max.y - box.min.y) * (0.5 - k), c.z + (box.max.z - box.min.z) * (k - 0.5))); } });
  if (!pts.length) return false; const best = floor(small).map((c) => [c, Math.abs(Math.hypot(c[0] - pts[0].x, c[1] - pts[0].z) - (small ? 0.4 : 1.15))]).sort((a, b) => a[1] - b[1]).slice(0, 420).map((a) => a[0]);
  let tries = 0; for (const c of best) for (const p of pts.slice(0, 14)) { if (tries++ > 2600) return false; if (at(c, p)) { spotOf[id + small] = [c, p]; return true; } } return false;
}

function hands() {
  const d = D(), { g, U, R, P, G, THREE } = d, s = () => g.state, fail = (m) => { throw new Error(m); };
  let staring = false; const settle = (t = 0.25) => run(t, 0.05), v = new THREE.Vector3();
  const up = () => { for (let i = 0; i < 4 && (d.focus || s().peeping || s().sitting || s().hiding || s().reading); i++) { if (s().reading) key('KeyQ'); else if (d.focus) key(d.focus === 'terminal' ? 'Escape' : 'KeyQ'); else { key('KeyS'); } settle(0.6); } };
  const hold = (item) => { if (d.focus && s().held !== (item === 'none' ? null : item) && !(item === 'none')) up(); if (item === 'none') { if (s().held) { if (d.focus) up(); key('Digit' + (s().inv.indexOf(s().held) + 1), String(s().inv.indexOf(s().held) + 1)); } } else if (s().held !== item) { const i = s().inv.indexOf(item); if (i < 0) fail('not carrying ' + item); if (i > 8) { for (let k = 0; k < 20 && s().held !== item; k++) window.dispatchEvent(new WheelEvent('wheel', { deltaY: 100 })); } else key('Digit' + (i + 1), String(i + 1)); } settle(0.3); if ((s().held || 'none') !== item) fail('could not hold ' + item + ', holding ' + s().held); };
  const click = () => { fire(canvas, 'mousedown'); fire(canvas, 'mouseup'); settle(0.15); };
  const visible = (id) => { for (let i = 0; i < 80 && !g.visible(id); i++) run(0.1); if (!g.visible(id)) fail(id + ' is not there'); };
  const go = (id) => { visible(id); if (d.focus && (R.focus[d.focus].extra || []).includes(id) && inFocus(id, null)) return click(); up(); settle(0.05); let t = null, ok = false; for (let i = 0; i < 5; i++) { ok = stand(id); if (ok) { d.step(0.02, false); t = d.look(); if (t && t.id === id) return click(); } settle(0.6); } fail(ok ? 'aimed at ' + id + ', got ' + (t && t.id) : 'cannot reach ' + id + (s().small ? ' (small)' : '')); };
  const inFocus = (id, arg) => { let hit = null; const cands = []; for (const r of R.spots[id] || []) r.traverse((o) => { if (!o.isMesh) return; if (arg === null) return cands.push(o); let q = o; for (; q && !q.userData.part; q = q.parent); if (q && q.userData.arg === arg) cands.push(o); }); const box = new THREE.Box3(); for (const o of cands) { box.setFromObject(o); for (const [a, b] of [[0.5, 0.5], [0.3, 0.3], [0.7, 0.7], [0.3, 0.7], [0.7, 0.3]]) { v.set(box.min.x + (box.max.x - box.min.x) * a, box.min.y + (box.max.y - box.min.y) * b, box.min.z + (box.max.z - box.min.z) * a).project(G.camera); if (Math.abs(v.x) > 0.99 || Math.abs(v.y) > 0.99) continue; pointTo((v.x + 1) / 2 * innerWidth, (1 - v.y) / 2 * innerHeight); const t = d.look(); if (t && t.id === id && (arg === null || t.o.userData.arg === arg)) { hit = t; break; } } if (hit) break; } return hit; };
  const step = (id) => { if (d.focus === id) return settle(0.05); hold('none'); go(id); if (d.focus !== id && !s().over) { settle(0.3); if (d.focus !== id) go(id); } if (s().over) return; if (d.focus !== id) fail('did not step up to ' + id); settle(0.9); };
  const part = (id, a) => { if (s().over) return; step(id); if (s().over) return; let ok = inFocus(id, a); for (let i = 0; i < 4 && !ok; i++) { settle(0.4); ok = inFocus(id, a); } if (!ok) fail('cannot point at ' + id + ' ' + a); click(); };
  const V = {
    do(rest) {
      const [, id, item, arg] = rest.match(/^(\S+)(?: with (\S+))?(?: (\S+))?$/); if (id === 'quit') { up(); key('KeyP'); const b = [...document.querySelectorAll('.big')].find((x) => x.textContent === 'Quit'); if (!b) fail('no quit button'); b.click(); return; } if (id === 'konami') { up(); for (const c of ['ArrowUp', 'ArrowUp', 'ArrowDown', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'ArrowLeft', 'ArrowRight', 'KeyB', 'KeyA']) key(c); return; }
      if (arg !== undefined) { const n = /^-?[\d.]+$/.test(arg) ? +arg : arg; if (id === 'safe') { step('safe'); for (let i = 0; i < 101 && R.safeNum !== n; i++) window.dispatchEvent(new WheelEvent('wheel', { deltaY: ((n - R.safeNum + 100) % 100) < 50 ? -100 : 100 })); if (R.safeNum !== n) fail('safe stuck at ' + R.safeNum); return part('safe', 'SET'); } if (id === 'radio' && typeof n === 'number') { step('radio'); for (let i = 0; i < 400 && Math.abs(s().radio.f - n) > 0.04; i++) window.dispatchEvent(new WheelEvent('wheel', { deltaY: s().radio.f < n ? -100 : 100 })); settle(); return; } return part(id, n); }
      hold(item || 'none'); go(id);
    },
    wait: (n) => { if (!staring && +n > 10 && !s().sitting && !s().hiding && !d.focus) P.yaw += Math.PI; run(+n); }, close: () => { key('KeyQ'); settle(); },
    pick(t) { for (let i = 0; i < 60 && !U.menu; i++) run(0.1); const m = U.menu; if (!m) fail('no menu for ' + t); const i = m.choices.findIndex((c) => c.t.includes(t)); if (i < 0) fail('no choice ' + t); const r = document.querySelectorAll('#choices button')[i].getBoundingClientRect(); pointTo(r.left + r.width / 2, r.top + r.height / 2); fire(canvas, 'mousedown'); fire(canvas, 'mouseup'); if (U.menu === m) fail('click missed the choice ' + t); settle(); },
    key(c) { if (c === 'NOW') { const n = g.now(); c = pad(n.getHours()) + pad(n.getMinutes()); } for (const k of c) part('keypad', k); settle(0.4); },
    draw(c) { step('pattern'); const n = [...c].map(Number); inFocus('pattern', n[0]) || fail('no dot ' + n[0]); fire(canvas, 'mousedown'); for (const k of n.slice(1)) { inFocus('pattern', k) || fail('no dot ' + k); settle(0.05); } fire(canvas, 'mouseup'); settle(0.3); },
    dial(c) { hold('none'); if (d.focus !== 'phone') step('phone'); for (const k of c) part('phone', k); part('phone', 'D'); settle(0.4); },
    vend(c) { for (const k of c) part('vending', k); run(1); },
    term(c) { step('terminal'); for (const k of c) key('Key' + k.toUpperCase(), k); key('Enter'); settle(0.3); },
    self(i) { up(); hold(i); fire(canvas, 'mousedown', { button: 2 }); settle(0.3); },
    sit() { hold('none'); go('chair'); V.pick('Sit'); settle(); if (!s().sitting) fail('not sitting'); },
    until(n) { let k = 0; while (s().t < +n && !s().over && k++ < 20000) { fire(window, 'mousemove', { movementX: k % 2 ? 2 : -2 }); if (U.menu) g.choose(0); run(0.4); } },
    see(id) { up(); hold('torch'); if (!stand(id)) fail('cannot see ' + id); run(1); if (!s().tags['uv_' + id]) fail('the torch did not find ' + id); },
    look(id) { up(); if (!stand(id)) fail('cannot see ' + id); staring = true; run(0.2); },
    press(id) { hold('none'); up(); if (!stand(id)) fail('cannot reach ' + id); d.step(0.02, false); fire(canvas, 'mousedown'); settle(0.8); if (s().holding !== id) fail('not holding'); },
    away: (n) => g.wasAway(+n), title: () => { d.title(); [...document.querySelectorAll('.big')].find((b) => b.textContent === 'Go home').click(); }, fast: () => {},
    repeat(r) { const [e, n] = r.split(' '); for (let i = 0; i < +n; i++) { g.end(e); d.begin(); P.locked = true; run(21); } }, findall() { for (const k of Object.keys(WALKTHROUGHS)) if (k !== 'nothingleft') g.save.found[k] = 1; d.begin(); P.locked = true; run(21); },
  };
  return V;
}

export async function bot(ids = Object.keys(WALKTHROUGHS)) {
  const d = D(), { g, P } = d, bad = [], note = (id, m) => { bad.push(id + ': ' + m); console.warn('BOT', id, m); }; window.__bot = { done: 0, of: ids.length, bad, now: '' }; const T0 = performance.now(); const real = P.lock; P.lock = () => {};
  for (const id of ids) {
    window.__bot.now = id; g.save.found = {}; g.save.last = []; g.save.seenIntro = true; P.touch = false; d.begin(); P.locked = true; let at = '';
    try { const V = hands(); if (!WALKTHROUGHS[id].startsWith('fast')) run(21); for (const st of WALKTHROUGHS[id].split(/;\s*/).filter(Boolean)) { if (g.state.over) break; at = st; const i = st.indexOf(' '), v = i < 0 ? st : st.slice(0, i); V[v](i < 0 ? '' : st.slice(i + 1)); await null; } run(3); if (g.state.over !== id) note(id, 'ended as ' + g.state.over + ' (last step "' + at + '")'); } catch (e) { note(id, '"' + at + '" ' + e.message); }
    window.__bot.done++; await yieldNow();
  }
  P.lock = real; P.locked = false; window.__bot.sec = Math.round((performance.now() - T0) / 1000); return bad;
}
// Which things can never be clicked from anywhere on the floor? (in the state the room is in now)
export const unreachable = () => Object.keys(D().R.spots).filter((id) => D().g.visible(id) && !stand(id));
