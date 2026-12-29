// Everything drawn over the 3D view: labels, subtitles, questions, papers, the notice at the end and the filing cabinet.
import { ENDINGS, DRAWERS, TOTAL } from '../core/endings.js';
import { RULES } from '../core/texts.js';
import { ITEMS } from '../core/codes.js';
import { spiral } from './room.js';

const $ = (id) => document.getElementById(id);
const el = (tag, props = {}, ...kids) => { const o = document.createElement(tag); for (const k in props) { if (k === 'class') o.className = props[k]; else if (k.startsWith('on')) o[k] = props[k]; else if (props[k] !== undefined) (k in o ? (o[k] = props[k]) : o.setAttribute(k, props[k])); } o.append(...kids.flat().filter((x) => x !== null && x !== undefined && x !== false)); return o; };
const NAMES = { control: 'Control', door: '', you: '', sys: '', other: 'The other guard', operator: 'Operator', phone: 'Phone', mum: 'Mum', caller: 'Caller', fish: 'Gerald', radio: 'Radio', tape: 'Tape', inspector: 'Inspector' };
const rich = (t) => t.split(/\*([^*]+)\*/).map((x, i) => (i % 2 ? el('em', {}, x) : x)).filter((x) => x !== '');
const num = (n) => String(n).padStart(3, '0');
export const art = (name) => { const c = el('canvas', { width: 380, height: 380 }), x = c.getContext('2d'); if (name === 'spiral') spiral(x, 190, 190, 118); else { const P = (n) => [190 + (((n - 1) % 3) - 1) * 112, 190 + (Math.floor((n - 1) / 3) - 1) * 112]; x.strokeStyle = '#23356e'; x.fillStyle = '#23356e'; x.lineWidth = 11; x.lineCap = x.lineJoin = 'round'; x.beginPath(); [3, 2, 1, 4, 5, 6, 9, 8, 7].forEach((n, i) => { const [a, b] = P(n); i ? x.lineTo(a + 2, b - 2) : x.moveTo(a, b); }); x.stroke(); for (let n = 1; n <= 9; n++) { x.beginPath(); x.arc(...P(n), 15, 0, 7); x.fill(); } } return c; };

export function createUI(game, hooks) {
  const U = { menu: null, reading: null, page: 0, sel: 0, set: hooks.settings };
  const hud = $('hud'), screen = $('screen'), ask = $('ask'), reader = $('reader'), label = $('label'), cross = $('cross');
  let kind = null; // which full screen is up

  /* ---------------------------------------------------------------- on duty */
  U.hud = (on) => { hud.hidden = !on; $('touch').hidden = !(on && U.touch); };
  let clock = '', strikes = -1;
  U.tick = () => { const c = game.clock(), s = game.state; if (c !== clock) $('clock').textContent = clock = c; if (s.strikes !== strikes) { strikes = s.strikes; [...$('strikes').children].forEach((d, i) => d.classList.toggle('on', i < strikes)); } };
  let shown = '';
  U.label = (p, x, y) => { const k = p ? p.verb + '|' + p.name + '|' + p.use : ''; if (k !== shown) { shown = k; label.classList.toggle('on', !!p); label.classList.toggle('use', !!p?.use); cross.classList.toggle('on', !!p); if (p) label.replaceChildren(el('b', {}, p.verb), p.name); } if (p && x !== undefined) { const w = label.offsetWidth / 2 + 8; label.style.left = Math.max(w, Math.min(innerWidth - w, x)) + 'px'; label.style.top = Math.min(innerHeight - 70, y) + 'px'; } else if (x === undefined && label.style.left) label.style.left = label.style.top = ''; };
  U.cross = (on) => (cross.style.display = on ? '' : 'none');
  U.holdRing = (k) => { cross.classList.toggle('hold', k > 0); if (k > 0) cross.style.setProperty('--k', k * 100 + '%'); };
  let helpKey; U.help = (html) => { if (html !== helpKey) { helpKey = html; $('help').innerHTML = html || ''; } };
  U.say = ({ who, text, dur }) => {
    const box = $('subs'), n = NAMES[who]; [...box.children].forEach((p) => { if (p.dataset.who === who || box.children.length > 1) p.remove(); });
    const p = el('p', { class: who }, el('span', {}, n ? el('b', {}, n) : null, rich(text))); p.dataset.who = who; box.append(p); clearTimeout(p.t); setTimeout(() => p.remove(), (dur || Math.max(2.8, 1.6 + text.length * 0.062)) * 1000);
  };
  U.toast = (t) => { const rule = /^Rule \d+ broken/.test(t), li = el('li', { class: rule ? 'rule' : '' }, t); $('toasts').append(li); while ($('toasts').children.length > 4) $('toasts').firstChild.remove(); setTimeout(() => li.classList.add('bye'), rule ? 4600 : 2800); setTimeout(() => li.remove(), rule ? 5000 : 3200); };
  let bagKey = '', had = new Set();
  U.bag = () => {
    const s = game.state, k = s.inv.join() + '|' + s.held; if (k === bagKey) return; bagKey = k; const now = new Set(s.inv);
    $('bag').replaceChildren(...s.inv.map((it, i) => el('li', { class: (it === s.held ? 'on ' : '') + (had.has(it) ? '' : 'new'), title: ITEMS[it].name, onclick: () => game.hold(it) }, hooks.thumb(it), i < 9 && !U.touch ? el('span', {}, String(i + 1)) : null))); had = now;
    const h = $('held'); if (!s.held) h.replaceChildren(); else h.replaceChildren(ITEMS[s.held].name, ...(U.touch ? [] : [' \u00a0 ', el('kbd', {}, 'F'), ' use on yourself'])); $('tself').hidden = !s.held;
  };
  U.clear = () => { $('subs').replaceChildren(); $('toasts').replaceChildren(); U.closeMenu(); U.closeRead(); had = new Set(game.state.inv); bagKey = ''; };

  /* ---------------------------------------------------------------- questions */
  U.openMenu = (m) => {
    U.menu = m; U.sel = 0; const n = NAMES[m.who];
    $('slip').replaceChildren(...(m.letter ? [m.letter, ...(m.art ? [art(m.art)] : [])] : [])); $('asktext').hidden = !m.text; $('asktext').replaceChildren(...(n ? [el('b', {}, n)] : []), rich(m.text || ''));
    $('choices').replaceChildren(...m.choices.map((c, i) => el('li', {}, el('button', { 'data-n': i + 1, onclick: () => game.choose(i), onpointerenter: () => U.pick(i) }, c.t)))); ask.hidden = false; U.pick(0); hooks.overlay();
  };
  U.pick = (i) => { if (!U.menu) return; const b = $('choices').querySelectorAll('button'); U.sel = (i + b.length) % b.length; b.forEach((e, k) => e.classList.toggle('sel', k === U.sel)); };
  U.closeMenu = () => { U.menu = null; ask.hidden = true; hooks.overlay?.(); };

  /* ---------------------------------------------------------------- papers */
  U.openRead = ({ doc }) => { U.reading = doc; U.page = 0; reader.hidden = false; drawPage(); hooks.overlay(); };
  U.closeRead = () => { U.reading = null; reader.hidden = true; reader.replaceChildren(); hooks.overlay?.(); };
  U.turn = (d) => { const d2 = U.reading; if (!d2) return; const n = U.page + d; if (n >= d2.pages.length) return game.closeRead(); if (n < 0) return; U.page = n; hooks.sfx('paper'); drawPage(); };
  function drawPage() {
    const d = U.reading, p = d.pages[U.page], many = d.pages.length > 1;
    const body = p.rules ? el('ol', {}, RULES.map((r, i) => el('li', { class: game.state.rules[i + 1] ? 'broken' : '' }, r))) : el('div', { class: p.hand || '' }, (p.p || []).map((t) => el('p', {}, rich(t))));
    reader.replaceChildren(el('div', { class: 'sheet ' + d.style, 'data-scroll': '1' }, p.h ? el('h2', {}, p.h) : null, body, d.art ? art(d.art) : null),
      el('div', { class: 'turn' }, many ? el('button', { onclick: () => U.turn(-1) }, 'Back') : null, many ? el('span', {}, `${U.page + 1} of ${d.pages.length}`) : null, many && U.page < d.pages.length - 1 ? el('button', { class: 'sel', onclick: () => U.turn(1) }, 'Next page') : null, el('button', { onclick: () => game.closeRead() }, 'Put down')));
  }

  /* ---------------------------------------------------------------- full screens */
  const show = (k, ...kids) => { kind = k; screen.hidden = !k; screen.className = ''; screen.replaceChildren(...kids); };
  U.kind = () => kind;
  U.hideScreen = () => show(null);
  const big = (text, fn, small) => el('button', { class: 'big', onclick: fn }, text, small ? el('small', {}, small) : null);
  U.title = () => {
    const n = game.foundCount();
    show('title', el('nav', { class: 'title' }, big(game.finale ? 'Start your last shift' : 'Start your shift', hooks.start), n ? big('Incident reports', () => U.cabinet('title'), `${n} of ${TOTAL}`) : null, big('Settings', () => U.settings('title')), big('Go home', hooks.goHome)),
      U.touch ? '' : el('p', { class: 'how' }, el('kbd', {}, 'WASD'), ' to walk, mouse to look, click to do things. Headphones help.'));
  };
  U.pause = () => { show('pause', el('nav', { class: 'title' }, big('Back to the door', hooks.resume), big('Incident reports', () => U.cabinet('pause'), `${game.foundCount()} of ${TOTAL}`), big('Settings', () => U.settings('pause')), big('Quit', hooks.quit))); screen.className = 'dimmed'; };
  U.card = ({ ending: e, isNew }) => {
    const found = game.foundCount(), inD = ENDINGS.filter((x) => x.drawer === e.drawer), have = inD.filter((x) => game.save.found[x.id]).length, times = game.save.found[e.id];
    show('card', el('section', { class: 'notice' + (isNew ? '' : ' seen'), 'data-scroll': '1' }, el('header', {}, `Ending ${num(e.n)}`, el('em', {}, isNew ? 'New' : `Seen ${times} times`)), el('h1', {}, e.title), el('p', { class: 'body' }, rich(e.text)),
      el('p', { class: 'meta' }, `${found} of ${TOTAL} endings found. ${e.drawer}: ${have} of ${inD.length}.` + (isNew ? ` You have earned a hint (${game.save.hints} to spend).` : '')),
      el('div', { class: 'row' }, el('button', { class: 'btn', onclick: hooks.start }, 'Another shift', U.touch ? null : el('kbd', {}, 'R')), el('button', { class: 'btn alt', onclick: () => U.cabinet('card', e) }, 'Incident reports'), el('button', { class: 'btn alt', onclick: hooks.toTitle }, 'Title')))); U.last = { ending: e, isNew };
  };
  const back = (from) => (from === 'title' ? U.title() : from === 'pause' ? U.pause() : U.card(U.last));
  let drawer = DRAWERS[0];
  U.cabinet = (from, focus) => {
    if (focus) drawer = focus.drawer; hooks.free();
    const again = kind === 'cabinet', list = ENDINGS.filter((e) => e.drawer === drawer), F = game.save.found, H = game.save.hinted;
    const files = el('div', { class: 'files', 'data-scroll': '1' }, el('p', {}, list[0].blurb), list.map((e) => F[e.id]
      ? el('article', { id: 'e' + e.n }, el('b', {}, num(e.n)), el('h3', {}, e.title), el('small', {}, F[e.id] > 1 ? `${F[e.id]} times` : ''), el('p', {}, rich(e.text)))
      : el('article', { class: 'no' }, el('b', {}, num(e.n)), el('h3', {}, 'Not filed yet'), H[e.id] ? el('small', {}, 'Hint') : el('button', { disabled: game.save.hints < 1, onclick: () => { const y = screen.querySelector('.files').scrollTop; game.hint(e.id); hooks.sfx('paper'); U.cabinet(from); screen.querySelector('.files').scrollTop = y; } }, 'Spend a hint'), H[e.id] ? el('p', {}, e.hint) : null)));
    show('cabinet', el('div', { class: 'cabinet' + (again ? ' still' : '') }, el('header', {}, el('h1', {}, 'Incident reports'), el('p', {}, `${game.foundCount()} of ${TOTAL} filed. ${game.save.hints} ${game.save.hints === 1 ? 'hint' : 'hints'} to spend, one more for each new ending.`), el('button', { class: 'btn', onclick: () => back(from) }, 'Close')),
      el('div', { class: 'drawers', 'data-scroll': '1' }, DRAWERS.map((d) => { const a = ENDINGS.filter((e) => e.drawer === d); return el('button', { class: d === drawer ? 'on' : '', onclick: () => { drawer = d; hooks.sfx('drawer'); U.cabinet(from); } }, d, el('span', {}, `${a.filter((e) => F[e.id]).length} of ${a.length}`)); })), files));
    U.back = () => back(from); if (focus) requestAnimationFrame(() => document.getElementById('e' + focus.n)?.scrollIntoView({ block: 'center' }));
  };
  U.settings = (from) => {
    const s = U.set, range = (k, min, max, step) => el('input', { type: 'range', min, max, step, value: s[k], oninput: (ev) => { s[k] = +ev.target.value; hooks.apply(k); } }), seg = (k, o) => el('span', { class: 'seg' }, o.map(([v, t]) => el('button', { class: s[k] === v ? 'on' : '', onclick: () => { s[k] = v; hooks.apply(k); U.settings(from); } }, t)));
    show('settings', el('div', { class: 'panel' }, el('h1', {}, 'Settings'), el('label', {}, 'Look speed', range('sens', 0.3, 2.5, 0.05)), el('label', {}, 'Sound', range('vol', 0, 1, 0.02)), el('label', {}, 'Detail', seg('quality', [[1, 'High'], [0.6, 'Medium'], [0.3, 'Low']])), el('label', {}, 'Camera shake', seg('shake', [[1, 'On'], [0, 'Off']])),
      game.foundCount() ? el('button', { class: 'plain', onclick: (ev) => { if (ev.target.dataset.sure) { hooks.wipe(); U.settings(from); } else { ev.target.dataset.sure = 1; ev.target.textContent = 'Shred every report? Click again to do it.'; } } }, 'Shred all incident reports') : null, big('Done', () => back(from)))); screen.className = 'dimmed'; U.back = () => back(from);
  };

  /* ---------------------------------------------------------------- things right in front of your eyes */
  const over = $('over'), x = over.getContext('2d'); const E = { peep: 0, peepT: 0, eye: 0, eyeT: 0, lids: 0, slats: 0, grille: 0, frost: 0 }; let on = { peep: false, slats: false, grille: false, frost: false }, dirty = false;
  U.peep = (v) => { on.peep = v; if (v) { E.peepT = 0; } }; U.eye = (n) => { E.eye = n; E.eyeT = 0; if (!n) on.peep = false; else on.peep = true; }; U.lids = (k) => (E.lids = k); U.slats = (v) => (on.slats = v); U.grille = (v) => (on.grille = v); U.frost = (v) => (on.frost = v);
  U.overlay = (dt, t) => {
    for (const k of ['peep', 'slats', 'grille', 'frost']) E[k] += ((on[k] ? 1 : 0) - E[k]) * (1 - Math.exp(-dt * (k === 'frost' ? 1.2 : 11))); const any = E.peep > 0.01 || E.slats > 0.01 || E.grille > 0.01 || E.frost > 0.01 || E.lids > 0.005;
    if (!any) { if (dirty) { x.clearRect(0, 0, over.width, over.height); dirty = false; } return; }
    dirty = true; const W = Math.round(innerWidth / 2), H = Math.round(innerHeight / 2); if (over.width !== W || over.height !== H) { over.width = W; over.height = H; } x.clearRect(0, 0, W, H);
    if (E.peep > 0.01) {
      E.peepT += dt; E.eyeT += dt; const r = Math.min(W, H) * 0.43, cx = W / 2, cy = H / 2, age = E.eye ? 14 : E.peepT; x.globalAlpha = E.peep; x.fillStyle = '#050706'; x.fillRect(0, 0, W, H); x.save(); x.beginPath(); x.arc(cx, cy, r, 0, 7); x.clip();
      const dx = Math.sin(t * 0.7) * r * 0.06 + Math.sin(t * 2.9) * r * 0.012, dy = Math.cos(t * 0.53) * r * 0.05, pr = r * (1.42 - Math.min(1, age / 13) * 0.86) * (1 + Math.sin(t * 1.3) * 0.02) * (E.eye === 1 ? 1 - Math.min(0.35, E.eyeT * 0.4) : 1);
      const g = x.createRadialGradient(cx + dx, cy + dy, pr * 0.94, cx + dx, cy + dy, r * 1.7); g.addColorStop(0, '#0a0503'); g.addColorStop(0.05, '#6b3414'); g.addColorStop(0.32, '#b0662a'); g.addColorStop(0.7, '#5a2b10'); g.addColorStop(1, '#241006'); x.fillStyle = g; x.fillRect(0, 0, W, H);
      x.strokeStyle = 'rgba(255,190,110,.17)'; x.lineWidth = 1; for (let i = 0; i < 120; i++) { const a = i * 0.05236 + Math.sin(i * 7) * 0.03; x.beginPath(); x.moveTo(cx + dx + Math.cos(a) * pr * 1.02, cy + dy + Math.sin(a) * pr * 1.02); x.lineTo(cx + dx + Math.cos(a) * (pr + r * (0.3 + ((i * 37) % 10) * 0.05)), cy + dy + Math.sin(a) * (pr + r * (0.3 + ((i * 37) % 10) * 0.05))); x.stroke(); }
      x.fillStyle = '#080302'; x.beginPath(); x.arc(cx + dx, cy + dy, pr, 0, 7); x.fill();
      x.fillStyle = 'rgba(255,225,232,.22)'; x.beginPath(); x.ellipse(cx + dx * 0.4 - r * 0.32, cy + dy * 0.4 - r * 0.34, r * 0.13, r * 0.08, -0.6, 0, 7); x.fill(); x.fillStyle = 'rgba(255,200,212,.1)'; x.beginPath(); x.ellipse(cx + r * 0.3, cy + r * 0.38, r * 0.2, r * 0.06, -0.5, 0, 7); x.fill();
      if (E.eye === 2) { const k = Math.min(1, E.eyeT * 6) * r * 1.1; x.fillStyle = '#c98f7c'; x.fillRect(0, cy - r, W, k); x.fillRect(0, cy + r - k * 0.95, W, k); x.fillStyle = 'rgba(190,225,235,.5)'; for (let i = 0; i < 16; i++) { x.beginPath(); x.ellipse(cx + Math.sin(i * 5.1) * r * 0.8, cy + Math.cos(i * 3.7) * r * 0.7 + E.eyeT * r * 0.3 * (1 + (i % 3)), r * 0.03, r * 0.07, 0, 0, 7); x.fill(); } }
      x.restore(); const v = x.createRadialGradient(cx, cy, r * 0.7, cx, cy, r); v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,.95)'); x.fillStyle = v; x.beginPath(); x.arc(cx, cy, r + 1, 0, 7); x.fill(); x.strokeStyle = '#3a2c12'; x.lineWidth = r * 0.02; x.beginPath(); x.arc(cx, cy, r, 0, 7); x.stroke(); x.globalAlpha = 1;
    }
    if (E.slats > 0.01) { x.globalAlpha = E.slats; x.fillStyle = '#0a1012'; const n = 5, top = H * 0.2, gap = H * 0.115, hh = H * 0.052, l = W * 0.16, w = W * 0.68; x.beginPath(); x.rect(0, 0, W, H); for (let i = 0; i < n; i++) x.roundRect(l, top + i * gap, w, hh, hh * 0.4); x.fill('evenodd'); x.fillStyle = 'rgba(150,190,196,.32)'; for (let i = 0; i < n; i++) x.fillRect(l + hh * 0.3, top + i * gap + hh, w - hh * 0.6, 1.5); x.globalAlpha = 1; }
    if (E.grille > 0.01) { x.globalAlpha = E.grille; x.fillStyle = '#090b0a'; const g = H / 7; for (let i = -1; i < 9; i++) x.fillRect(0, i * g, W, g * 0.4); x.fillRect(0, 0, W * 0.07, H); x.fillRect(W * 0.93, 0, W * 0.07, H); x.globalAlpha = 1; }
    if (E.frost > 0.01) { const g = x.createRadialGradient(W / 2, H / 2, Math.min(W, H) * 0.25, W / 2, H / 2, Math.max(W, H) * 0.62); g.addColorStop(0, 'rgba(225,242,250,0)'); g.addColorStop(1, `rgba(225,242,250,${0.92 * E.frost})`); x.fillStyle = g; x.fillRect(0, 0, W, H); x.strokeStyle = `rgba(255,255,255,${0.35 * E.frost})`; x.lineWidth = 1; for (let i = 0; i < 70; i++) { const a = i * 2.4, R = Math.max(W, H) * (0.62 - ((i * 13) % 10) * 0.018), px = W / 2 + Math.cos(a) * R * 0.95, py = H / 2 + Math.sin(a) * R * 0.62; for (let k = -2; k <= 2; k++) { x.beginPath(); x.moveTo(px, py); x.lineTo(px - Math.cos(a + k * 0.35) * H * 0.12, py - Math.sin(a + k * 0.35) * H * 0.12); x.stroke(); } } }
    if (E.lids > 0.005) { const k = E.lids * H * 0.62; x.fillStyle = '#070303'; x.beginPath(); x.moveTo(0, 0); x.lineTo(W, 0); x.lineTo(W, k * 0.55); x.quadraticCurveTo(W / 2, k * 1.3, 0, k * 0.55); x.fill(); x.beginPath(); x.moveTo(0, H); x.lineTo(W, H); x.lineTo(W, H - k * 0.55); x.quadraticCurveTo(W / 2, H - k * 1.3, 0, H - k * 0.55); x.fill(); if (E.lids > 0.97) x.fillRect(0, 0, W, H); }
  };
  return U;
}
