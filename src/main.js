// Wires the rules (core) to the room (view): input, camera, sound, saving.
import { Game, BY_ID } from './core/game.js';
import { HOTSPOTS } from './core/world.js';
import { stationAt } from './core/codes.js';
import { THREE, createGfx, FONT } from './view/gfx.js';
import { buildRoom } from './view/room.js';
import { buildUV } from './view/uv.js';
import { createStage } from './view/stage.js';
import { createPlayer } from './view/player.js';
import { createAudio } from './view/audio.js';
import { createUI } from './view/ui.js';
import { itemModel, HOLD } from './view/items.js';
import { guard } from './view/people.js';

const $ = (id) => document.getElementById(id), query = new URLSearchParams(location.search);
const KEY = 'do-not-open', read = (k) => { try { return JSON.parse(localStorage.getItem(k)) || {}; } catch { return {}; } }, write = (k, v) => { try { localStorage.setItem(k, JSON.stringify(v)); } catch { /* private window: play without saving */ } };
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const set = Object.assign({ sens: 1, vol: 0.8, quality: matchMedia('(pointer: coarse)').matches ? 0.6 : 1, shake: calm ? 0 : 1 }, read(KEY + '/settings'));

async function boot() {
  const faces = [`800 40px ${FONT.sign}`, `400 40px ${FONT.h1}`, `400 40px ${FONT.h2}`, `400 40px ${FONT.h3}`, `400 40px ${FONT.crt}`];
  await Promise.race([Promise.all(faces.map((f) => document.fonts.load(f))), new Promise((r) => setTimeout(r, 4000))]);
  await new Promise((r) => setTimeout(r, 30));

  const canvas = $('view'), G = createGfx(canvas), R = buildRoom(G), uv = buildUV(R, G), P = createPlayer(G, R, canvas), audio = createAudio(), cam = G.camera, scene = G.scene;
  const testing = query.has('play') || query.has('fresh');
  const g = new Game({ save: testing ? {} : read(KEY), onSave: (s) => !testing && write(KEY, s) });
  let mode = 'title', focus = null, focusK = 0, blend = null, shake = 0, hover = null, hoverPart = null, held = null, handUp = 0, thud = [], spinK = 0, black = 0, wheelTo = null, lastSfx = '', titleK = 0;
  const vec = (a) => new THREE.Vector3(...a);

  /* ---------------------------------------------------------------- pictures of items for the strip at the bottom */
  const thumbs = {}, tScene = new THREE.Scene(), tCam = new THREE.PerspectiveCamera(26, 1, 0.01, 10); tScene.background = new THREE.Color('#20342d'); tScene.add(new THREE.HemisphereLight('#fff', '#7a5a50', 1.6)); { const d = new THREE.DirectionalLight('#fff', 2.6); d.position.set(1, 2, 1.6); tScene.add(d); }
  const thumb = (id) => {
    if (!thumbs[id]) {
      const o = itemModel(id), w = new THREE.Group(); w.add(o); const h = HOLD[id]; const flat = ['keycard', 'redcard', 'resign', 'resign_signed', 'tape', 'handbookc', 'coin'].includes(id); o.rotation.set(flat ? 1.0 : 0.2, flat ? 0.25 : h ? h[2] * 0.6 + 0.3 : 0.5, h && !flat ? h[3] : 0); if (id === 'axe') o.rotation.set(0, 0.4, -0.7); if (id === 'cat' || id === 'duck') o.rotation.set(0.1, 0.5, 0);
      tScene.add(w); const b = new THREE.Box3().setFromObject(w), c = b.getCenter(new THREE.Vector3()), r = b.getSize(new THREE.Vector3()).length() / 2; tCam.position.set(c.x, c.y + r * 0.7, c.z + r * 4.1); tCam.lookAt(c); tScene.environment = scene.environment;
      const r2 = G.renderer, pr = r2.getPixelRatio(), n = 112; r2.setRenderTarget(null); r2.setViewport(0, 0, n / pr, n / pr); r2.setScissor(0, 0, n / pr, n / pr); r2.setScissorTest(true); r2.render(tScene, tCam);
      const cv = document.createElement('canvas'); cv.width = cv.height = n; cv.getContext('2d').drawImage(canvas, 0, canvas.height - n, n, n, 0, 0, n, n); r2.setScissorTest(false); r2.setViewport(0, 0, innerWidth, innerHeight); tScene.remove(w); thumbs[id] = cv;
    }
    const c = document.createElement('canvas'); c.width = c.height = 112; c.getContext('2d').drawImage(thumbs[id], 0, 0); return c;
  };

  /* ---------------------------------------------------------------- interface */
  const U = createUI(g, {
    settings: set, thumb, sfx: (n) => audio.play(n), overlay: () => { cursor.x = innerWidth / 2; cursor.y = innerHeight * 0.52; }, free: () => P.unlock(),
    start: () => { audio.start(); P.lock(); begin(); }, resume: () => { P.lock(); mode = 'play'; U.hideScreen(); U.hud(true); }, quit: () => { mode = 'play'; U.hideScreen(); g.act('quit'); },
    goHome: () => { audio.start(); g.reset(); g.end('instincts'); }, toTitle: () => title(),
    apply: (k) => { write(KEY + '/settings', set); apply(k); }, wipe: () => { g.save.found = {}; g.save.hinted = {}; g.save.hints = 3; g.save.last = []; g.save.trophy = 0; g.onSave(g.save); g.reset(); R.trophies(0); },
  });
  const cursor = { x: innerWidth / 2, y: innerHeight / 2 };
  const S = createStage(G, R, P, U, audio, uv);
  const apply = (k) => { P.sens = set.sens; audio.volume(set.vol); if (!k || k === 'quality') { G.quality = set.quality; G.bloom.enabled = set.quality > 0.5; G.resize(); } };
  P.touch = U.touch = matchMedia('(pointer: coarse)').matches; apply();
  const busy = () => !!(U.menu || U.reading), overlay = () => busy() || !!focus || mode === 'card';

  function title() { mode = 'title'; focus = null; P.enabled = false; S.stop(); g.reset(); R.trophies(g.foundCount()); U.hud(false); U.title(); P.unlock(); black = 1; }
  function begin() {
    const from = mode === 'title'; S.stop(); g.start(); mode = 'play'; focus = null; focusK = 0; P.reset(); P.enabled = true; shake = 0; thud = []; spinK = 0; wheelTo = null; U.hideScreen(); U.hud(true); U.bag();
    const n = g.foundCount(); R.trophies(n); const tr = [10, 25, 50, 100].filter((x) => n >= x).length; if (tr > (g.save.trophy || 0)) { g.save.trophy = tr; g.onSave(g.save); setTimeout(() => U.toast('There is something new in the room.'), 1500); }
    if (from) blend = { p: cam.position.clone(), q: cam.quaternion.clone(), t: 0, d: 1.5 }; else { blend = null; black = 1; }
    if (!g.save.seenIntro) { intro = 0; }
  }
  let intro = -1;
  const lock = () => { if (!P.touch && !document.pointerLockElement && !P.noLock) P.lock(); };
  function pause() { if (mode !== 'play' || S.active) return; leave(); mode = 'pause'; P.keys = {}; U.pause(); U.hud(false); P.unlock(); }

  /* ---------------------------------------------------------------- listening to the rules */
  g.on('reset', () => { S.stop(); R.reset(); audio.stopLoops(); U.clear?.(); U.peep(false); U.slats(false); })
    .on('say', (m) => { U.say(m); audio.speak(m.who, m.text); }).on('toast', U.toast).on('sfx', ({ name, arg }) => { lastSfx = name; audio.play(name, arg); })
    .on('menu', U.openMenu).on('menuclose', U.closeMenu).on('read', U.openRead).on('readclose', U.closeRead).on('unfocus', () => leave())
    .on('strike', () => (shake = Math.max(shake, 0.3))).on('peep', (v) => U.peep(v)).on('hide', (v) => { U.slats(v); if (v) { leave(); P.face(0, 1.4, -4); } else P.pos.set(-2.45, 0, 3.1); }).on('ring', () => {})
    .on('term', ({ in: i, out }) => { const L = R.term.lines || (R.term.lines = []); const secret = !g.state.terminal.in && i ? '*'.repeat(i.length) : i; L.push('> ' + secret, ...out); while (L.length > 60) L.shift(); })
    .on('fx', ({ name, arg }) => FX[name]?.(arg))
    .on('ending', (e) => { leave(); U.closeMenu(); U.closeRead(); U.peep(false); U.slats(false); U.label(null); U.help(''); U.hud(false); P.enabled = false; mode = 'card'; card = e; U.hideScreen(); audio.stopLoops();
      const dark = /darkguards|blackout|off|alarm|static/.test(e.ending.scene.fx || '') || ['dark', 'hell', 'mouth'].includes(e.ending.scene.door), warm = ['confetti', 'daylight', 'plant', 'fish'].includes(e.ending.scene.fx) || ['light', 'party', 'cats', 'bedroom'].includes(e.ending.scene.door);
      S.play(e.ending, () => { U.card(e); cursor.x = innerWidth / 2; cursor.y = innerHeight / 2; audio.play('ending', warm ? 'warm' : dark ? 'dark' : e.ending.scene.fade ? 'flat' : 'odd'); if (e.isNew) setTimeout(() => audio.play('newending'), 420); }); });
  let card = null;
  const FX = {
    shake: (a) => (shake = Math.max(shake, a * 1.6)), foam: (w) => { const p = w === 'camera' ? R.lensPos : w === 'door' ? vec([0, 1.5, -3.7]) : cam.position.clone().add(vec([0, -0.2, -0.8]).applyQuaternion(cam.quaternion)); for (let i = 0; i < 3; i++) setTimeout(() => R.puff(p.x + (i - 1) * 0.12, p.y, p.z), i * 120); },
    doorknocks: (p) => { let t = 0.1; for (const n of p) { for (let i = 0; i < n; i++) { thud.push(t); t += 0.36; } t += 0.75; } }, wheel: () => (wheelTo = (R.wheelTurn || 0) + 8), spin: () => (spinK = 1), letter: () => (R.flap = 1), feed: () => (R.feedK = 1),
    vendrock: () => { R.vendRock = 1; shake = 0.35; }, vendslide: () => {}, shrink: () => { shake = 0.3; }, grow: () => { shake = 0.3; }, cat: () => (R.catFlap = 1.6), goldrise: () => (shake = 0.2), alarm: () => (shake = 0.2),
  };

  /* ---------------------------------------------------------------- pointing at things */
  R.root.traverse((o) => { if (o.isSprite || o.isLine || o.isPoints || o.material?.opacity === 0.72) o.raycast = () => {}; });
  const parts = {}; R.root.traverse((o) => { if (o.userData.part && typeof o.userData.arg !== 'function') (parts[o.userData.spot] ||= {})[o.userData.arg] = o; });
  const ray = new THREE.Raycaster(); ray.camera = cam; const ndc = new THREE.Vector2(); const seen = (o) => { for (; o; o = o.parent) if (!o.visible) return false; return true; };
  const aim = () => { if (P.locked && !overlay()) ndc.set(0, 0); else ndc.set((cursor.x / innerWidth) * 2 - 1, 1 - (cursor.y / innerHeight) * 2); ray.setFromCamera(ndc, cam); };
  const solid = (o) => !o.userData.ghost, inside = (o, p) => { for (o = o.parent; o; o = o.parent) if (o === p) return true; return false; };
  function look() {
    aim(); ray.far = 14; const hits = ray.intersectObject(R.root, true);
    if (focus) { const ok = [focus, ...(R.focus[focus].extra || [])]; for (const h of hits) { if (!seen(h.object)) continue; let o = h.object; for (; o && !o.userData.spot; o = o.parent); if (!o) continue; if (o.userData.spot === focus && o.userData.part) return { id: focus, o, h }; if (o.userData.spot !== focus && (ok.includes(o.userData.spot) || HOTSPOTS[o.userData.spot]?.when) && g.visible(o.userData.spot)) return { id: o.userData.spot, o, h }; } return null; }
    let first = null; // the soft click area of a big thing gives way to a small thing kept inside it
    for (const h of hits) { if (!seen(h.object)) continue; let o = h.object; for (; o && (!o.userData.spot || o.userData.part); o = o.parent); if (!o) { if (h.object.userData.ghost || h.object.material?.opacity < 0.3) continue; return first; } if (!g.visible(o.userData.spot)) continue; const t = { id: o.userData.spot, o, h, far: h.distance };
      if (first) { if (inside(o, first.o) || (/^(p_|hb)/.test(t.id) && t.far - first.far < 1.2)) return t; if (solid(h.object)) break; continue; } if (solid(h.object)) return t; first = t; }
    return first;
  }
  const reach = () => (g.state.small ? 1.5 : 2.9);

  function enter(id) { focus = id; focusK = Math.min(focusK, 0.001); cursor.x = innerWidth / 2; cursor.y = innerHeight / 2; P.keys = {}; const f = R.focus[id]; U.help(P.touch ? THUMBS[id] : `${f.help} <kbd>Q</kbd> or right-click to step back.`); $('tback').hidden = false; if (P.touch && id === 'terminal') { typing.hidden = false; typing.firstElementChild.value = R.term.input = ''; typing.firstElementChild.focus(); } }
  const THUMBS = { keypad: 'Four digits.', pattern: 'Drag across the dots.', terminal: 'Type below.', phone: 'Tap a number, then CALL. Tap the handset to hang up.', radio: 'ON, then drag the dial. Hold a tape and tap to play it.', noticeboard: 'Tap a memo to lift it.', locker: 'Tap a wheel to turn it.', fusebox: 'Tap a breaker to flip it.', vending: 'Letter, then number. Hold a coin and tap to pay.', thermostat: 'Tap the arrows.', safe: 'Hold an arrow to turn. Tap the dial to set each of three numbers.' };
  const typing = $('typing'); typing.onsubmit = (e) => { e.preventDefault(); const i = typing.firstElementChild, l = i.value.toUpperCase(); i.value = R.term.input = ''; audio.play('enter'); if (focus === 'terminal') g.act('terminal', l); }; typing.oninput = () => { R.term.input = typing.firstElementChild.value.toUpperCase().slice(0, 28); audio.play('key2'); };
  function leave() { if (!focus) return; focus = null; drag = null; U.help(''); $('tback').hidden = typing.hidden = true; typing.firstElementChild.blur(); }
  function use(id) {
    const s = g.state, h = HOTSPOTS[id], p = g.prompt(id); if (!p) return;
    const first = p.use || (id === 'phone' && s.ring) || (id === 'fusebox' && !s.fuseOpen), can = R.focus[id] && (h.focus === true || (h.focus === 'dial' && !s.locker.open)) && !s.hiding && g.canReach(id);
    const was = s.inv.length; g.act(id); if (g.state.over) return;
    if (can && !(p.use && id !== 'vending') && !g.state.menu) enter(id); else if (can && first && id === 'phone') enter(id);
  }
  /* pressing a control you have stepped up to */
  let drag = null, repeat = 0;
  function pressPart(t) {
    const { id, o, h } = t; if (id !== focus) return g.act(id); const a = o.userData.arg; o.userData.press = 1;
    if (id === 'pattern') { drag = { kind: 'pattern', path: [a] }; R.patternDraw(drag.path, false); audio.play('tick'); return; }
    if (typeof a === 'function') { drag = { kind: 'dial', o }; return g.act(id, a(h)); }
    if (id === 'radio' && (a === 'up' || a === 'down')) return g.act('radio', g.state.radio.f + (a === 'up' ? 0.1 : -0.1));
    if (id === 'safe') { if (a === 'SET') return g.act('safe', R.safeNum); drag = { kind: 'safe', d: a === 'L' ? -1 : 1, t: 0.35 }; return turnSafe(drag.d); }
    if (id === 'thermostat') { drag = { kind: 'thermo', d: a, t: 0.4 }; } g.act(id, a);
  }
  const turnSafe = (d) => { R.safeNum = (R.safeNum + d + 100) % 100; audio.play('dialtick'); };
  const tap = (id, a) => { const o = parts[id]?.[a]; if (o) o.userData.press = 1; g.act(id, a); };
  function endDrag() {
    if (drag?.kind === 'pattern') { const p = drag.path; lastSfx = ''; g.act('pattern', p); const ok = lastSfx === 'unlock'; R.patternDraw(p, ok); setTimeout(() => !drag && R.patternDraw([], false), ok ? 1500 : 550); } drag = null;
  }
  function dragging(dt) {
    if (!drag) return; if (drag.kind === 'pattern' || drag.kind === 'dial') { const t = look(); if (!t || t.id !== focus) return; const a = t.o.userData.arg; if (drag.kind === 'pattern') { if (typeof a === 'number' && !drag.path.includes(a)) { drag.path.push(a); audio.play('tick'); R.patternDraw(drag.path, false); } } else if (typeof a === 'function') { const f = Math.round(a(t.h) * 10) / 10; if (f !== g.state.radio.f) g.act('radio', f); } return; }
    drag.t -= dt; if (drag.t < 0) { drag.t = drag.kind === 'safe' ? 0.07 : 0.11; if (drag.kind === 'safe') turnSafe(drag.d); else g.act('thermostat', drag.d); }
  }

  /* ---------------------------------------------------------------- mouse */
  let hold = null, down = null, hoverEl = null;
  const dom = () => document.elementFromPoint(cursor.x, cursor.y)?.closest?.('button,#bag li');
  const poke = () => g.poke();
  function primary() { // a click, a tap or E
    audio.start(); if (S.active && !S.carded) { if (S.t > 0.4) S.skip(); return; } if (mode !== 'play') return; poke(); const s = g.state; if (s.over) return;
    if (busy()) return; if (s.hiding) return g.act('locker'); if (s.peeping) return g.act('peephole');
    const t = look(); if (focus) { if (t) pressPart(t); return; }
    if (!t || t.far > reach()) return; if (t.id === 'redbutton' && s.cover && !g.prompt(t.id).use) { hold = { t: 0, on: false }; return; } use(t.id);
  }
  function release() { if (hold) { const h = hold; hold = null; U.holdRing(0); if (h.on) g.release(); if (!g.state.over) g.act('redbutton'); } endDrag(); }
  canvas.addEventListener('mousedown', (e) => {
    if (P.touch) return; e.preventDefault(); canvas.focus(); if (P.locked && overlay()) { const b = e.button === 0 && dom(); if (b) { b.click(); return; } if (U.reading && e.button === 0 && !document.elementFromPoint(cursor.x, cursor.y)?.closest('.sheet')) return g.closeRead(); if (U.reading && e.button === 0) return U.turn(1); }
    if (e.button === 2) { if (focus) leave(); else if (U.reading) g.closeRead(); else if (mode === 'play') g.self(); return; } if (e.button !== 0) return;
    if (mode === 'play' && !P.locked && !P.noLock && !busy() && !focus) lock(); if (!P.locked && !overlay() && mode === 'play') { down = { x: e.clientX, y: e.clientY, moved: 0 }; const t = look(); if (t?.id !== 'redbutton') return; } primary();
  });
  addEventListener('mouseup', (e) => { if (P.touch || e.button) return; if (down) { const d = down; down = null; if (d.moved < 7 && !hold) primary(); } release(); });
  addEventListener('mousemove', (e) => {
    if (P.touch) return; const mx = e.movementX || 0, my = e.movementY || 0; if (Math.abs(mx) + Math.abs(my) > 1) poke();
    if (P.locked) {
      if (Math.abs(mx) > 400 || Math.abs(my) > 400) return; // some browsers report one huge jump after locking
      if (overlay()) { cursor.x = Math.max(0, Math.min(innerWidth - 1, cursor.x + mx)); cursor.y = Math.max(0, Math.min(innerHeight - 1, cursor.y + my)); const b = dom(); if (b !== hoverEl) { if (hoverEl && !hoverEl.closest('#choices')) hoverEl.classList.remove('sel'); hoverEl = b; if (b?.closest('#choices')) U.pick(+b.dataset.n - 1); else if (b?.tagName === 'BUTTON') b.classList.add('sel'); } } else if (mode === 'play' && !S.active && !g.state.peeping) P.look(mx, my);
    } else { cursor.x = e.clientX; cursor.y = e.clientY; if (down && mode === 'play' && !overlay()) { down.moved += Math.abs(mx) + Math.abs(my); if (down.moved > 6 && !hold) P.look(-mx * 1.6, -my * 1.6); } }
  });
  addEventListener('contextmenu', (e) => e.preventDefault());
  addEventListener('wheel', (e) => {
    const d = Math.sign(e.deltaY); if (!d) return; if (P.locked && mode === 'card') { const b = document.elementFromPoint(cursor.x, cursor.y)?.closest('[data-scroll]'); if (b) b.scrollTop += e.deltaY; return; } if (mode !== 'play') return; poke();
    if (U.menu) return U.pick(U.sel + d); if (U.reading) { const sh = document.querySelector('.sheet'); if (sh && sh.scrollHeight > sh.clientHeight + 4) sh.scrollTop += e.deltaY; else U.turn(d); return; }
    if (focus === 'radio') return g.act('radio', g.state.radio.f - d * 0.1); if (focus === 'safe') return turnSafe(-d); if (focus === 'thermostat') return g.act('thermostat', -d); if (focus) return;
    const v = g.state.inv; if (v.length) { let i = v.indexOf(g.state.held) + d; if (i < -1) i = v.length - 1; if (i >= v.length || i < 0) { if (g.state.held) g.hold(g.state.held); } else g.hold(v[i]); }
  }, { passive: true });
  document.addEventListener('pointerlockchange', () => { const was = P.locked; P.locked = document.pointerLockElement === canvas; if (P.locked) P.everLocked = true; else if (was && mode === 'play' && !S.active) pause(); });

  /* ---------------------------------------------------------------- keys */
  const KONAMI = ['ArrowUp', 'ArrowUp', 'ArrowDown', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'ArrowLeft', 'ArrowRight', 'KeyB', 'KeyA']; let kon = 0;
  const MOVE = ['KeyW', 'KeyA', 'KeyS', 'KeyD', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'];
  addEventListener('keydown', (e) => {
    const c = e.code, k = e.key; if (e.ctrlKey && !MOVE.includes(c) || e.metaKey || e.altKey) return; const s = g.state; audio.start();
    if (S.active && !S.carded) { if (['Space', 'Enter', 'Escape'].includes(c) && S.t > 0.4) S.skip(); return; }
    if (mode !== 'play') {
      const kind = U.kind(); if (c === 'Escape') { if (kind === 'cabinet' || kind === 'settings') U.back(); else if (kind === 'pause') document.querySelector('.big').click(); return; }
      if (kind === 'card' && c === 'KeyR') { P.lock(); begin(); return; }
      if (['ArrowDown', 'ArrowUp', 'ArrowRight', 'ArrowLeft'].includes(c) && kind !== 'settings') { const b = [...document.querySelectorAll('#screen button')], i = b.indexOf(document.activeElement); b[(i + (/Down|Right/.test(c) ? 1 : -1) + b.length) % b.length]?.focus(); e.preventDefault(); } return;
    }
    poke(); kon = c === KONAMI[kon] ? kon + 1 : c === KONAMI[0] ? 1 : 0; if (kon === 10) { kon = 0; return g.act('konami'); }
    if (U.menu) { if (/^[1-9]$/.test(k)) return g.choose(+k - 1); if (c === 'ArrowDown' || c === 'KeyS') return U.pick(U.sel + 1); if (c === 'ArrowUp' || c === 'KeyW') return U.pick(U.sel - 1); if (['Enter', 'Space', 'KeyE'].includes(c)) { e.preventDefault(); return !e.repeat && g.choose(U.sel); } if (c !== 'Escape') return; }
    if (U.reading) { if (['ArrowRight', 'KeyD', 'Space', 'Enter', 'KeyE'].includes(c)) { e.preventDefault(); return !e.repeat && U.turn(1); } if (['ArrowLeft', 'KeyA'].includes(c)) return U.turn(-1); if (['KeyQ', 'Escape', 'Backspace'].includes(c)) return g.closeRead(); return; }
    if (focus) {
      if (c === 'Escape') { leave(); return; }
      if (focus === 'terminal') { e.preventDefault(); const T = R.term; if (k === 'Enter') { const l = T.input; T.input = ''; audio.play('enter'); g.act('terminal', l); } else if (k === 'Backspace') { T.input = T.input.slice(0, -1); audio.play('key2'); } else if (k.length === 1 && T.input.length < 28) { T.input += k.toUpperCase(); audio.play('key2'); } return; }
      if (focus === 'keypad' && /^\d$/.test(k)) return tap('keypad', k); if (focus === 'keypad' && k === 'Backspace') return tap('keypad', 'C');
      if (focus === 'phone') { if (/^\d$/.test(k)) return tap('phone', k); if (k === 'Enter') return tap('phone', 'D'); if (k === 'Backspace') return tap('phone', 'C'); if (k === 'h' || k === 'H') return tap('phone', 'H'); }
      if (focus === 'vending' && /^[a-f1-9]$/i.test(k)) return tap('vending', k.toUpperCase());
      if (focus === 'radio') { if (c === 'ArrowLeft') return g.act('radio', s.radio.f - 0.1); if (c === 'ArrowRight') return g.act('radio', s.radio.f + 0.1); if (k === 'Enter') return tap('radio', 'power'); }
      if (focus === 'safe') { if (c === 'ArrowLeft' || c === 'KeyA') return turnSafe(-1); if (c === 'ArrowRight' || c === 'KeyD') return turnSafe(1); if (k === 'Enter' || c === 'Space') return g.act('safe', R.safeNum); }
      if (focus === 'locker' && /^[1-3]$/.test(k)) return tap('locker', +k - 1); if (focus === 'thermostat' && (c === 'ArrowUp' || c === 'ArrowDown')) return tap('thermostat', c === 'ArrowUp' ? 1 : -1);
      if (c === 'KeyQ' || c === 'KeyS' || (MOVE.includes(c) && c.startsWith('Key'))) { leave(); if (c !== 'KeyQ') P.keys[c] = true; } return;
    }
    if (c === 'Escape' || c === 'KeyP' || c === 'Tab') { e.preventDefault(); return pause(); }
    if (MOVE.includes(c)) { e.preventDefault(); if (s.peeping) g.act('peephole'); else if (s.sitting) g.act('chair'); else if (s.hiding && !e.repeat) g.act('locker'); }
    P.keys[c] = true; if (e.repeat) return; if (/^[1-9]$/.test(k) && s.inv[+k - 1]) return g.hold(s.inv[+k - 1]); if (c === 'KeyF') return g.self(); if (c === 'KeyE' || c === 'Space') { e.preventDefault(); primary(); }
  });
  addEventListener('keyup', (e) => { P.keys[e.code] = false; if (e.code === 'KeyE' || e.code === 'Space') release(); });
  addEventListener('blur', () => { P.keys = {}; release(); });

  /* ---------------------------------------------------------------- fingers */
  const touches = new Map(), stick = $('stick');
  canvas.addEventListener('touchstart', (e) => { e.preventDefault(); if (!P.touch) { P.touch = U.touch = true; U.hud(mode === 'play'); } audio.start(); for (const t of e.changedTouches) { cursor.x = t.clientX; cursor.y = t.clientY; const role = mode === 'play' && !overlay() && t.clientX < innerWidth * 0.42 && t.clientY > innerHeight * 0.4 && ![...touches.values()].some((q) => q.role === 'stick') ? 'stick' : 'look'; touches.set(t.identifier, { role, x: t.clientX, y: t.clientY, sx: t.clientX, sy: t.clientY, moved: 0, at: performance.now() }); if (role === 'stick') { stick.style.left = t.clientX + 'px'; stick.style.top = t.clientY + 'px'; stick.classList.add('on'); } else if (focus) primary(); else if (mode === 'play' && !busy()) { const q = look(); if (q?.id === 'redbutton' && q.far < reach()) primary(); } } }, { passive: false });
  canvas.addEventListener('touchmove', (e) => { e.preventDefault(); poke(); for (const t of e.changedTouches) { const q = touches.get(t.identifier); if (!q) continue; const dx = t.clientX - q.x, dy = t.clientY - q.y; q.x = t.clientX; q.y = t.clientY; q.moved += Math.abs(dx) + Math.abs(dy); if (q.role === 'stick') { const a = q.x - q.sx, b = q.y - q.sy, l = Math.max(1, Math.hypot(a, b) / 46); P.stick.x = a / 46 / l; P.stick.y = b / 46 / l; stick.firstElementChild.style.transform = `translate(${a / l}px,${b / l}px)`; } else { cursor.x = q.x; cursor.y = q.y; if (mode === 'play' && !overlay() && !hold) P.look(-dx * 2.6, -dy * 2.6); } } }, { passive: false });
  const lift = (e) => { e.preventDefault(); for (const t of e.changedTouches) { const q = touches.get(t.identifier); touches.delete(t.identifier); if (!q) continue; const quick = performance.now() - q.at < 420, sx = q.x - q.sx, sy = q.y - q.sy; if (mode === 'play' && !focus && !busy()) { const c = q.moved > 40 && quick ? (Math.abs(sx) > Math.abs(sy) ? (sx > 0 ? 'ArrowRight' : 'ArrowLeft') : sy > 0 ? 'ArrowDown' : 'ArrowUp') : q.moved < 12 && kon > 7 ? KONAMI[kon] : ''; if (c) { kon = c === KONAMI[kon] ? kon + 1 : c === KONAMI[0] ? 1 : 0; if (kon === 10) { kon = 0; g.act('konami'); continue; } if (kon > 8) continue; } } if (q.role === 'stick') { P.stick.x = P.stick.y = 0; stick.classList.remove('on'); stick.firstElementChild.style.transform = ''; } if (hold || drag) release(); else if (!focus && q.moved < 12 && performance.now() - q.at < 500) { cursor.x = q.x; cursor.y = q.y; primary(); release(); } if (!touches.size && !overlay()) { cursor.x = innerWidth / 2; cursor.y = innerHeight / 2; } } };
  canvas.addEventListener('touchend', lift, { passive: false }); canvas.addEventListener('touchcancel', lift, { passive: false });
  $('tself').onclick = () => g.self(); $('tback').onclick = leave; $('tpause').onclick = pause; $('tback').hidden = $('tself').hidden = true;

  let hiddenAt = 0; document.addEventListener('visibilitychange', () => { if (document.hidden) hiddenAt = performance.now(); else { last = performance.now(); if (mode === 'play') g.wasAway((performance.now() - hiddenAt) / 1000); } });

  /* ---------------------------------------------------------------- your hand, the security camera */
  const hand = new THREE.Group(); cam.add(hand); const models = {}; const eyeCam = new THREE.PerspectiveCamera(78, 4 / 3, 0.1, 20); eyeCam.position.copy(R.lensPos); eyeCam.lookAt(-0.6, 0.5, 0.6); const you = guard('#23352f'); you.visible = false; scene.add(you);
  function handUpdate(dt, t) {
    const s = g.state, want = mode === 'play' && !focus && !s.small && !s.hiding && !s.peeping ? s.held : null;
    if (want !== held) { handUp = Math.max(0, handUp - dt * 7); if (handUp <= 0) { held = want; hand.clear(); if (held) { const m = (models[held] ||= itemModel(held)), h = HOLD[held] || [1.3, 0.1, 0.5, 0]; m.scale.setScalar(h[0]); m.rotation.set(h[1], h[2], h[3]); m.position.set(h[4] || 0, h[5] || 0, h[6] || 0); m.traverse((o) => { o.castShadow = false; }); hand.add(m); } } } else handUp = Math.min(1, handUp + dt * 5);
    const e = 1 - (1 - handUp) ** 3, v = Math.min(1, P.vel.length()), asp = Math.min(1, cam.aspect / 1.5); hand.position.set(0.27 * asp + Math.sin(P.bob) * 0.006 * v, -0.21 - (1 - e) * 0.25 + Math.abs(Math.cos(P.bob)) * 0.007 * v + Math.sin(t * 1.3) * 0.0015, -0.5); hand.visible = !!held && !S.active;
  }
  let cctvAt = 0;
  function cctv(t) {
    if (t < cctvAt) return; cctvAt = t + 0.2; const s = g.state, sp = R.spots.cctv?.[0], hv = hand.visible; if (sp) sp.visible = false; hand.visible = false; R.camBody.visible = false; const gv = R.ghost.visible;
    you.visible = mode === 'play' && !s.hiding; you.position.set(P.pos.x, s.sitting ? -0.42 : 0, P.pos.z); you.rotation.y = P.yaw + Math.PI; you.scale.setScalar(s.small ? 0.1 : 1); you.userData.arms[1].rotation.x = s.held ? -1 : 0;
    if (s.ch === 4 && !S.active) { const k = Math.floor(Math.min(1, s.chFor / 24) * 8) / 8; R.ghost.visible = true; R.ghost.position.set(-3.4 + k * 6.5, 0, 3 - k * 5.4); R.ghost.lookAt(R.lensPos.x, 0, R.lensPos.z); }
    G.renderer.setRenderTarget(R.camTarget); G.renderer.render(scene, eyeCam); G.renderer.setRenderTarget(null); you.visible = false; R.ghost.visible = gv; if (sp) sp.visible = true; hand.visible = hv; R.camBody.visible = true;
  }

  /* ---------------------------------------------------------------- the loop */
  const signAt = new THREE.Vector3(), m4 = new THREE.Matrix4(), q1 = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0), pt = new THREE.Vector3(), fp = new THREE.Vector3(), fl = new THREE.Vector3(), par = { x: 0, y: 0 };
  P.onStep = () => audio.play('step'); let last = performance.now(), T = 0, shadowAt = 0, slow = 0, lookAt = 0, aside = 0;
  function frame(now) {
    requestAnimationFrame(frame); const dt = Math.min(0.1, (now - last) / 1000); last = now; step(dt);
  }
  function step(dt, render = true) {
    T += dt; const s = g.state;
    if (mode === 'play') { g.tick(dt); if (hold) { hold.t += dt; U.holdRing(hold.on ? Math.min(1, s.holdFor / 8) : hold.t > 0.15 ? 0.02 : 0); if (!hold.on && hold.t > 0.5) { hold.on = true; g.press('redbutton'); } } dragging(dt); }
    for (let i = thud.length - 1; i >= 0; i--) { thud[i] -= dt; if (thud[i] <= 0) { thud.splice(i, 1); R.doorShake = 1; shake = Math.max(shake, 0.12); } }
    if (wheelTo !== null) { R.wheelTurn += (wheelTo - R.wheelTurn) * Math.min(1, dt * 2.2); if (wheelTo - R.wheelTurn < 0.05) wheelTo = null; }
    R.focused = focus; R.update(g.state, g, dt, T);
    if (S.active) S.update(dt, T);
    else if (mode === 'title' || (mode !== 'play' && !s.started)) {
      R.sign.getWorldPosition(signAt); par.x += ((cursor.x / innerWidth - 0.5) - par.x) * Math.min(1, dt * 2); par.y += ((cursor.y / innerHeight - 0.5) - par.y) * Math.min(1, dt * 2); const tall = innerWidth < innerHeight, z = tall ? 2.5 : 1.42;
      cam.position.set(signAt.x + (tall ? 0 : -0.34) + par.x * 0.22 + Math.sin(T * 0.21) * 0.02, signAt.y - 0.16 - par.y * 0.1 + Math.sin(T * 0.33) * 0.012, signAt.z + z); m4.lookAt(cam.position, pt.set(signAt.x + (tall ? 0 : -0.3), signAt.y - (tall ? 0.3 : 0.2), signAt.z), up); cam.quaternion.setFromRotationMatrix(m4);
    } else if (mode === 'play' || mode === 'pause') {
      P.enabled = mode === 'play' && !focus && !busy() && !s.hiding && !s.peeping; if (!P.enabled) P.vel.multiplyScalar(0.8); P.update(mode === 'play' ? dt : 0, s);
      if (s.hiding) { cam.position.set(-2.45, 1.5, 3.4); }
      if (spinK > 0 && set.shake) { spinK = Math.max(0, spinK - dt * 0.9); const e = 1 - spinK; cam.rotation.y += (e < 0.5 ? 2 * e * e : 1 - (-2 * e + 2) ** 2 / 2) * Math.PI * 2; } else spinK = 0;
      focusK += ((focus ? 1 : 0) - focusK) * (1 - Math.exp(-dt * 11)); if (focus) { const f = R.focus[focus]; fp.set(...f.pos); fl.set(...f.look); if (cam.aspect < 1.15) { fp.sub(fl).multiplyScalar(Math.min(focus === 'terminal' ? 1.1 : 1.9, 1.15 / cam.aspect)).add(fl); if (focus === 'terminal') fl.y -= 0.07; } }
      if (focusK > 0.002) { m4.lookAt(fp, fl, up); q1.setFromRotationMatrix(m4); cam.position.lerp(fp, focusK); cam.quaternion.slerp(q1, focusK); }
      if (blend) { blend.t += dt; const k = Math.min(1, blend.t / blend.d), e = k < 0.5 ? 4 * k ** 3 : 1 - (-2 * k + 2) ** 3 / 2; cam.position.lerpVectors(blend.p, pt.copy(cam.position), e); q1.copy(cam.quaternion); cam.quaternion.slerpQuaternions(blend.q, q1, e); if (k >= 1) blend = null; }
      if (shake > 0) { shake = Math.max(0, shake - dt * 1.3); if (set.shake) { cam.position.x += Math.sin(T * 71) * 0.014 * shake; cam.position.y += Math.sin(T * 57) * 0.017 * shake; } }
    }
    if (black > 0 && !S.active) { black = Math.max(0, black - dt * 2.6); G.grade.wash.value.set(0.03, 0.05, 0.045, black); } else if (S.active) black = 0;
    if (s.small || s.thermo) { const w = mode === 'play' && s.thermo >= 34 ? (s.thermo - 33) / 7 * 0.35 : 0; if (!S.active) { G.grade.warp.value = w; const c = mode === 'play' && s.thermo <= 9 ? (10 - s.thermo) / 6 : 0; G.grade.tint.value.set(1 - c * 0.13 + w * 0.12, 1 - c * 0.03, 1 + c * 0.08 - w * 0.12); } }
    // make room for the notice at the end: what matters stays in the free part of the screen
    aside += ((mode === 'card' && S.carded && U.kind() === 'card' && innerWidth > innerHeight * 1.2 ? 1 : 0) - aside) * (1 - Math.exp(-dt * 3.2)); if (mode !== 'card') aside = 0;
    if (aside > 0.001) cam.setViewOffset(innerWidth, innerHeight, -innerWidth * 0.17 * aside, 0, innerWidth, innerHeight); else if (cam.view?.enabled) cam.clearViewOffset();
    cam.updateMatrixWorld(); handUpdate(dt, T); uv.update(g, dt, T, mode === 'play' && s.held === 'torch' && !focus || (mode === 'play' && s.held === 'torch'));

    if (mode === 'play' && !S.active) {
      U.tick(); U.bag(); const t = s.hiding || s.peeping || busy() ? null : look(); hover = t && !focus && t.far <= reach() ? t : null; g.lookAt(!focus && t ? t.id : null);
      const lk = (P.locked || P.touch) && !focus; U.label(hover ? g.prompt(t.id) : focus && t && t.id !== focus ? g.prompt(t.id) : null, lk ? undefined : cursor.x, cursor.y + 24); U.cross(!overlay() && (P.locked || P.touch) && !s.hiding && !s.peeping); canvas.classList.toggle('hot', !!hover || !!(focus && t));
      if (!focus) U.help(s.hiding ? 'Click to climb out. Time passes quickly in here.' : s.peeping ? 'Click to stop looking.' : s.sitting && !busy() ? 'Time goes faster in the chair. Walk to get up.' : intro >= 0 ? INTRO[Math.min(INTRO.length - 1, Math.floor(intro / 6))] : ''); if (intro >= 0 && !busy() && !focus) { intro += dt; if (intro > 6 * INTRO.length) { intro = -1; g.save.seenIntro = true; g.onSave(g.save); } }
    }
    const vm = P.locked && overlay(); $('mouse').hidden = !vm; if (vm) $('mouse').style.transform = `translate(${cursor.x}px,${cursor.y}px)`;
    U.overlay(dt, T); audio.update(s, g.lightsOn() && (R.dim ?? 1) > 0.3, Math.hypot(P.pos.x, P.pos.z + 4), dt, s.radio.on ? stationAt(s.radio.f) : null);
    if (!render) return; if (T > shadowAt || S.active) { shadowAt = T + 0.09; G.renderer.shadowMap.needsUpdate = true; } if (R.root.visible) cctv(T); G.grade.time.value = T % 61; G.composer.render(dt);
  }
  const INTRO = P.touch ? ['Left thumb walks, right thumb looks, tap to do things.', 'Hold something and tap things with it.'] : ['<kbd>WASD</kbd> to walk, <kbd>Shift</kbd> to hurry. Click to do things.', 'Number keys hold what you carry. Click things with it, or <kbd>F</kbd> to use it on yourself.'];

  /* ---------------------------------------------------------------- opening */
  const ghosts = []; scene.traverse((o) => { if (o.isSprite || o.userData.ghost) ghosts.push(o); }); R.update(g.state, g, 0.016, 0); G.renderer.shadowMap.needsUpdate = true; const vis = ghosts.filter((o) => o.visible); vis.forEach((o) => (o.visible = false)); G.bakeEnvironment([]); vis.forEach((o) => (o.visible = true)); scene.environmentIntensity = 0.42;
  window.__dno = { g, G, R, P, S, U, THREE, step, look, use, enter, leave, begin, title, get mode() { return mode; }, get focus() { return focus; }, cursor, audio, pose: (x, z, a, b, c) => { P.pos.set(x, 0, z); P.eye = g.state.small ? 0.17 : 1.62; P.face(a, b, c); }, run: (sec) => { for (let i = 0; i < sec * 30; i++) step(1 / 30, false); step(1 / 60); } };
  if (query.has('play')) { const { compile, WALKTHROUGHS } = await import('./dev/walkthroughs.js'); const id = query.get('play'); begin(); black = 0; if (!WALKTHROUGHS[id].startsWith('fast')) g.tick(21); const steps = compile(id, g); let i = 0; const go = () => { if (g.state.over || i >= steps.length) return; const st = steps[i++]; try { st.run(); } catch (e) { console.error(id, st.label, e); return; } setTimeout(go, +(query.get('pace') || 350)); }; setTimeout(go, 300); } else title();
  requestAnimationFrame((n) => { last = n; frame(n); $('boot').classList.add('bye'); setTimeout(() => $('boot').remove(), 800); });
}
boot().catch((e) => { console.error(e); const p = document.querySelector('#boot p'); if (p) p.textContent = /webgl/i.test(e.message) ? 'This room needs WebGL to exist, and your browser has it switched off.' : 'Something went wrong while painting the walls: ' + e.message; });
export { BY_ID };
