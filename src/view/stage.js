// Plays each ending as a short scene in the live room, then hands over to the report card.
import { THREE, C, M, mat, own, box, cyl, ball, plane, rot, group, at, print, type, FONT, mesh, rnd, range, tex } from './gfx.js';
import { buildChamber } from './chamber.js';
import { person, guard } from './people.js';
import { itemModel } from './items.js';
import { DRESS } from './props.js';

const io = (k) => (k < 0.5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2), out = (k) => 1 - Math.pow(1 - k, 3), inn = (k) => k * k * k, lin = (k) => k;
const V = (x, y, z) => new THREE.Vector3(x, y, z);

export function createStage(G, R, P, ui, audio, uv) {
  const S = { active: false }; let jobs = [], ticks = [], props = [], undo = null, token = 0, shake = 0, chamber = null, base = null, hold = null;
  const cam = G.camera, gr = G.grade;
  const tween = (dur, fn, e = io) => { const my = token; return new Promise((res) => jobs.push({ t: 0, dur, fn: (k) => fn(e(k)), res, my })); };
  const wait = (d) => tween(d, () => {}, lin);
  const tick = (f) => ticks.push(f);
  const prop = (o, parent = R.root) => { parent.add(o); props.push(o); return o; };
  const q = (from, to, roll = 0) => { const m = new THREE.Matrix4().lookAt(from, to, V(0, 1, 0)); const a = new THREE.Quaternion().setFromRotationMatrix(m); return roll ? a.multiply(new THREE.Quaternion().setFromAxisAngle(V(0, 0, 1), roll)) : a; };
  const move = (pos, look, dur = 1.4, { roll = 0, e = io } = {}) => { const p0 = base.p.clone(), q0 = base.q.clone(), q1 = q(pos, look, roll); return tween(dur, (k) => { base.p.lerpVectors(p0, pos, k); base.q.slerpQuaternions(q0, q1, k); }, e); };
  const wash = (color, to, dur, e = lin) => { const c = new THREE.Color(color), w = gr.wash.value, a0 = w.w; return tween(dur, (k) => { w.x = c.r; w.y = c.g; w.z = c.b; w.w = a0 + (to - a0) * k; }, e); };
  const flash = (color = '#fff', a = 0.9, d = 0.5) => { gr.wash.value.w = a; const c = new THREE.Color(color); Object.assign(gr.wash.value, { x: c.r, y: c.g, z: c.b }); return wash(color, 0, d, out); };
  const light = (i, color, int, x, y, z) => { const l = R.lights.fx[i]; l.color.set(color); l.intensity = int; l.position.set(x, y, z); return l; };
  const sfx = (n, a) => audio.play(n, a);
  const dim = (to, d = 0.5) => { const a = R.dim ?? 1; return tween(d, (k) => (R.dim = a + (to - a) * k), lin); };
  const visitor = (o, stop = 1.9, x = 0) => { R.liftForce = 1; prop(o); o.position.set(x, 0, 4.7); o.rotation.y = Math.PI; sfx('ding'); return tween(1.7, (k) => { o.position.z = 4.7 - (4.7 - stop) * k; o.position.y = Math.abs(Math.sin(k * 14)) * 0.025; }); };
  const after = (d, f) => wait(d).then(f);
  const carry = (o, p, r, s = 1) => { const h = prop(group(o), G.scene); o.scale.setScalar(s); o.rotation.set(...r); const off = V(...p); tick((dt, t) => { h.position.copy(base.p).add(off.clone().applyQuaternion(base.q)); h.quaternion.copy(base.q); h.position.y += Math.sin(t * 2) * 0.002; }); };
  const particles = (n, make, area, fall, spin = 3) => { const ps = Array.from({ length: n }, () => { const o = make(); o.position.set(range(-area, area), range(3.4, 7), range(-3.4, 3)); o.userData.r = [rnd() * spin, rnd() * spin, rnd() * spin]; o.userData.v = range(0.7, 1.3) * fall; o.castShadow = false; return prop(o); }); tick((dt, t) => ps.forEach((o, i) => { if (o.position.y > 0.02) { o.position.y -= o.userData.v * dt; o.position.x += Math.sin(t * 2 + i) * dt * 0.25; o.rotation.x += o.userData.r[0] * dt; o.rotation.y += o.userData.r[1] * dt; } else { o.rotation.set(-Math.PI / 2, 0, o.rotation.z); } })); };

  /* ---------------------------------------------------------------- behind the door */
  const load = (kind) => { if (chamber) { R.root.remove(chamber.o); chamber.dispose(); } chamber = buildChamber(kind); chamber.t = 0; R.root.add(chamber.o); const l = chamber.light, L = R.lights.chamber; L.color.set(l.color); L.position.set(l.pos[0], l.pos[1], l.pos[2] - 4.3); L.userData.max = l.int; if (chamber.sky) G.scene.background.set(chamber.sky); };
  const swing = (to, dur, e = io) => { const a = R.doorAngle, L = R.lights.chamber, i0 = L.intensity; return tween(dur, (k) => { R.doorAngle = a + (to - a) * k; L.intensity = i0 + (L.userData.max - i0) * Math.min(1, k * 1.5); }, e); };
  async function openDoor(sc, id) {
    const kind = sc.door;
    if (kind === 'inside') { await move(V(0, 1.6, -2.9), V(0, 1.6, -4), 1.1); await wash('#0b0d0c', 1, 0.25); load('inside'); R.lights.chamber.intensity = R.lights.chamber.userData.max; R.slab.visible = false; base.p.set(0, 1.55, -8.5); base.q.copy(q(base.p, V(0, 1.6, -4.3))); await wash('#0b0d0c', 0, 0.9); return void move(V(0, 1.6, -7), V(0, 1.75, -4.3), 4, { e: out }); }
    if (kind === 'slam') { load('slam'); await move(V(0, 1.6, -1.1), V(0, 1.4, -4), 1); sfx('creak'); await swing(0.1, 1.3); await wait(0.9); await swing(0, 0.09, inn); sfx('smash'); shake = 1; R.doorShake = 1.6; R.lights.chamber.intensity = 0; return void move(V(0, 0.75, -0.2), V(0, 1.2, -4), 0.5, { e: out }); }
    load(kind === 'flicker' ? 'stars' : kind);
    const falling = sc.fx === 'doorfall';
    await move(falling ? V(0, 1.6, 0.4) : V(0.12, 1.58, -0.75), V(0, 1.4, -4.4), 1.15);
    if (falling) { sfx('creak'); await tween(1.5, (k) => (R.slab.rotation.x = k * 0.16)); R.lights.chamber.intensity = R.lights.chamber.userData.max; await tween(0.55, (k) => (R.slab.rotation.x = 0.16 + (Math.PI / 2 - 0.2) * k), inn); sfx('smash'); shake = 1.4; R.puff(0, 0.1, -2.2); await wait(0.4); return void move(V(0, 1.62, 0.1), V(0, 1.3, -6), 3.5, { e: out }); }
    if (chamber.crack) { sfx('creak'); await swing(0.16, 1.8); await move(V(0.55, 1.5, -2.5), V(0.9, 1.5, -5.6), 1.6); return; }
    if (id === 'dingdong') { sfx('creak'); }
    sfx('creak'); shake = 0.25;
    const sw = swing(sc.slow ? 2.0 : 1.98, sc.slow ? 4 : 2.4);
    if (sc.slow) { await wait(1.6); }
    if (id === 'delegation') { R.hideInsp = true; const i = prop(person({ coat: '#3a3f55', hat: true })); i.position.set(0.3, 0, -1.4); i.rotation.y = Math.PI; await wait(1.2); await tween(2, (k) => { i.position.z = -1.4 - k * 5; i.position.y = Math.abs(Math.sin(k * 16)) * 0.03; }); await swing(0, 1.6); sfx('clunk'); return; }
    await wait(sc.slow ? 1 : 1.1);
    const go = move(V(0, 1.55, sc.enter ? -2.9 : -2.75), V(0, kind === 'stars' ? 2 : 1.35, -7.5), sc.enter ? 2 : 2.6, { e: out });
    if (kind === 'flicker') { for (const k of ['water', 'hell', 'party', 'cats', 'bedroom', 'mouth', 'stars', 'light']) { await wait(0.36); load(k); R.lights.chamber.intensity = R.lights.chamber.userData.max; sfx('channel'); } }
    await Promise.all([sw, go]);
    if (sc.enter) { if (chamber.bright) wash('#fff6e4', 0.94, 2.2); await move(V(0, 1.5, -4.9), V(0, 1.4, -8.6), 2.4, { e: io }); }
    if (chamber.bright && !sc.enter) wash('#fff6e4', 0.35, 2);
    if (kind === 'dark') await wait(0.6);
  }

  /* ---------------------------------------------------------------- camera moves */
  const CAM = {
    async lift() { R.liftForce = 1; R.hideRelief = false; const f = base.p.z < 0 ? 1.5 : 1.1; await move(V(0, 1.6, 2.5), V(0, 1.5, 5), f); await move(V(0.25, 1.6, 4.85), V(0.2, 1.5, 6), 1.1); await move(V(0.25, 1.6, 4.9), V(0, 1.42, -4), 1.1); await wait(DRESS[S.id] ? 1.4 : 0); R.liftForce = 0; sfx('ding'); await wait(1.1); const fl = ['B-18', 'B-15', 'B-11', 'B-6', 'B-2', 'G']; sfx('rumble'); shake = 0.12; tick((dt, t) => { base.p.y = 1.6 + Math.sin(t * 30) * 0.002; }); for (const x of fl) { R.liftText = x; await wait(0.14); } },
    async sit() { await move(V(2.62, 1.16, 0.12), V(0, 1.35, -4), 1.5); move(V(2.5, 1.18, 0.05), V(0, 1.4, -4), 8, { e: lin }); await wait(2); },
    async fall() { shake = 0.8; await move(V(base.p.x, 0.16, base.p.z + 0.3), V(base.p.x + 0.5, 0.5, base.p.z - 3), 0.55, { roll: 1.35, e: inn }); sfx('knock'); shake = 0.6; await wait(1.8); },
    async step() { const d = V(0, 0, -1).applyQuaternion(base.q); await move(base.p.clone().addScaledVector(d, -0.45).setY(Math.max(1.2, base.p.y)), base.p.clone().addScaledVector(d, 2), 2.6, { e: out }); await wait(0.6); },
    async pedestal() { await move(V(-1.62, 1.48, -1.42), V(-1.95, 0.99, -2.2), 1.2); await wait(1.9); },
    async museum() { await move(V(-0.9, 1.75, 0.3), V(-1.95, 0.75, -2.0), 1.6); await wait(2.4); },
    async statue() { await wash('#c9c4b4', 1, 0.8); base.p.set(-0.75, 1.5, -1.75); base.q.copy(q(base.p, V(0, 1.12, 0.3))); await wash('#c9c4b4', 0, 1.2); await move(V(0.85, 1.35, -1.5), V(0, 1.1, 0.3), 3.6); },
    async turn() { await move(V(-0.1, 1.6, -0.4), V(0, 1.45, 4), 1.2); await wait(2.4); },
    async descend() { await move(V(0, 1.6, 1.4), V(0, 1.2, -4), 1); sfx('rumble'); let n = 0; tick((dt) => { n += dt; shake = 0.3; R.dim = Math.max(0, Math.sin(n * (3 + n * 1.6)) > 0 ? 1 : 0.06); base.p.y = 1.6 - Math.min(0.5, n * 0.1); }); await wait(3.4); },
    async doorstare() { if (['lunchbreak', 'duet', 'habit'].includes(S.id)) { await move(V(0, 1.4, -0.9), V(0, 0.55, -3.9), 1.5); move(V(0, 1.2, -1.35), V(0, 0.4, -3.6), 7, { e: lin }); return void (await wait(2.6)); } await move(V(0, 1.6, -1.3), V(0, 1.42, -4), 1.5); move(V(0, 1.58, -2), V(0, 1.42, -4), 7, { e: lin }); await wait(2.4); },
    async fadeaway() { move(V(3.9, 2.85, -3.4), V(0, 0.4, 0.8), 4.5); tween(4, (k) => (gr.mono.value = k * 0.6)); const g = prop(guard('#23352f')); g.position.set(P.pos.x, 0, P.pos.z); g.lookAt(4, 0, -3.5); g.userData.arms[1].rotation.x = -2.8; g.traverse((o) => { if (o.material) { o.material = o.material.clone(); o.material.transparent = true; } }); tick((dt, t) => { g.userData.arms[1].rotation.z = Math.sin(t * 6) * 0.35; const a = Math.max(0, 1 - S.t / 4.4); g.traverse((o) => { if (o.material) o.material.opacity = a; }); }); await wait(4.4); },
    async cctv() { await move(V(3.62, 1.72, -0.78), V(4.3, 1.7, -0.78), 1.3); R.cctvNoise = 1; const g = R.ghost; g.visible = true; g.position.set(4.0, 1.05, -3.3); await wait(2.8); },
    async spin() { await move(V(0, 1.62, 0.2), V(0, 1.55, -4), 1); const q0 = base.q.clone(); tween(9, (k) => base.q.copy(q0).premultiply(new THREE.Quaternion().setFromAxisAngle(V(0, 1, 0), k * Math.PI * 2)), lin); await wait(3.2); },
    async spinfast() { await move(V(2.62, 1.16, 0.12), V(0, 1.3, -1), 0.6); sfx('spin'); const q0 = base.q.clone(); tween(4.4, (k) => { base.q.copy(q0).premultiply(new THREE.Quaternion().setFromAxisAngle(V(0, 1, 0), k * Math.PI * 9.1)); gr.warp.value = Math.sin(k * 3.14) * 1.6; }, out); await wait(4.2); },
    async letterbox() { R.flap = 0.5; await move(V(0, 0.92, -3.25), V(0, 0.79, -4), 1.4); R.flap = 1; sfx('flap'); await wait(2); },
    async peep() { base.p.set(0, 1.62, -3.6); await wait(0.2); ui.eye(1); await wait(1.8); ui.eye(2); sfx('splash'); shake = 0.7; R.doorShake = 1; await wait(1.4); },
    async flap() { await move(V(0, 0.42, -3.0), V(0, 0.2, -4), 1.4); R.catFlap = 2; sfx('flap'); await wait(1.8); },
    async hollow() { await move(V(-3.1, 1.35, -2.5), V(-3.2, 1.05, -4), 1); await wait(0.5); await move(V(-3.2, 1.1, -3.9), V(-3.2, 1.05, -5), 1.6, { e: inn }); await wash('#2a1a10', 1, 0.3); R.root.visible = false; const back = prop(new THREE.Group(), G.scene); const soil = mat('#4a3426', { rough: 1 }); back.add(plane(16, 16, soil, 0, -0.01, 0), box(2.7, 2.95, 0.3, '#1a2f29', 0, 1.47, 0), box(0.02, 2.6, 0.32, mat('#ffe9b0', { glow: '#ffdf9a', emissiveIntensity: 3 }), 1.12, 1.35, 0.01), box(2.2, 0.03, 0.34, mat('#ffe9b0', { glow: '#ffdf9a', emissiveIntensity: 3 }), 0, 0.02, 0.02)); back.children[0].rotation.x = -Math.PI / 2; for (let i = 0; i < 40; i++) { const r = cyl(0.01, 0.03, range(0.5, 2), '#6b4a30', range(-5, 5), 3.4, range(-5, 3), 6); r.rotation.set(range(-0.4, 0.4), 0, range(-0.4, 0.4)); back.add(r); } const l = new THREE.HemisphereLight('#ffe2b8', '#8a5a3a', 2.2); back.add(l); G.scene.background.set('#3a2417'); base.p.set(3.4, 1.5, 3.6); base.q.copy(q(base.p, V(0, 1.2, 0))); G.scene.environmentIntensity = 0.1; const gl = new THREE.PointLight('#ffdf9a', 9, 0, 1.5); gl.position.set(1.3, 1.3, 0.9); prop(gl, G.scene); await wash('#2a1a10', 0, 0.8); let a = 0.75; tick((dt) => { a += dt * 0.16; base.p.set(Math.sin(a) * 4.6, 1.5, Math.cos(a) * 4.6); base.q.copy(q(base.p, V(0, 1.2, 0))); }); await wait(2.6); },
    async float() { tween(5, (k) => (R.flood = 0.55 + k * 1.75)); R.fishLoose = true; const f = itemModel('duck'); f.scale.setScalar(2); const g = prop(R.fish.clone()); g.visible = true; g.scale.setScalar(2.4); tick((dt, t) => { base.p.y = Math.max(base.p.y, R.waterY + 0.22) + Math.sin(t * 1.4) * 0.002; const a = S.t * 0.55; g.position.set(Math.sin(a) * 2.2, R.waterY - 0.16 + Math.sin(t * 2) * 0.03, -1.4 + Math.cos(a) * 1.3); g.rotation.y = a + Math.PI; }); await move(V(0, 2.4, 1.6), V(0, 1.9, -4), 5, { e: lin }); },
    async sleep() { await move(V(2.62, 1.1, 0.12), V(0.2, 1.0, -4), 1.4); for (const [a, d] of [[0.7, 0.8], [0.2, 0.5], [0.85, 0.9], [0.45, 0.5], [1, 1.2]]) await tween(d, (k) => ui.lids(a * k + (ui._lid || 0) * (1 - k))).then(() => (ui._lid = a)); R.doorAngle = 0.5; load('light'); R.lights.chamber.intensity = 20; await wait(0.7); await tween(1.4, (k) => { ui.lids(1 - k * 0.6); R.doorAngle = 0.5 * (1 - k); R.lights.chamber.intensity = 20 * (1 - k); }); sfx('clunk'); },
    async window() { await move(V(-2.7, 1.65, -2.4), V(-4.5, 1.7, -2.4), 1); await wait(0.5); await move(V(-3.75, 1.7, -2.4), V(-5, 1.72, -2.4), 2.4); },
    async camera() { await move(V(3.9, 2.85, -3.35), V(0.4, 0.6, 1.4), 1.6); await wait(2); },
    async ascend() { await move(V(-2.35, 1.35, -1.35), V(-3.8, 1.5, -2.4), 1.3); await move(V(-2.7, 2.3, -1.6), V(-3.75, 3.3, -2.35), 1.7); await move(V(-3.35, 2.95, -2.1), V(-3.7, 5, -2.35), 1.3); },
    async tank() { await move(V(-3.35, 1.16, 1.2), V(-4.2, 1.06, 1.2), 1.3); await wait(2.4); },
    async hatch() { await move(V(0.9, 2.1, 2.9), V(-0.35, 0.4, 0.6), 1.2); await wait(2.4); },
    async mirror() { await move(V(-3.45, 1.55, 3.15), V(-3.45, 1.55, 4), 1.2); await wait(2.6); },
    async vend() { await move(V(-2.3, 1.55, 1.7), V(-4.5, 1.2, 2.72), 1.1); await wait(2.4); },
    async vent() { await move(V(-3.7, 0.42, -0.7), V(-4.6, 0.42, -0.7), 1.2); await wash('#050505', 1, 0.7); await wait(0.6); R.root.visible = false; const c = buildChamber('blueempty'); const g = guard('#2d3f78'); g.position.set(0, 0, -3.4); g.rotation.y = Math.PI; c.o.add(g); prop(c.o, G.scene); const l = new THREE.PointLight('#e8f0ff', 26, 0, 1.4); l.position.set(0, 2.7, -7); prop(l, G.scene); base.p.set(2.2, 2.75, -5.2); base.q.copy(q(base.p, V(0, 0.9, -8.2))); G.scene.environmentIntensity = 0.3; ui.grille(true); await wash('#050505', 0, 1); tick(() => { if (S.t > 5) g.userData.head.rotation.x = -0.25; }); await wait(2.4); },
    async mouse() { await move(V(4.0, 0.1, -3.05), V(4.6, 0.06, -3.05), 1.4); await wash('#1c0b10', 1, 0.5); R.root.visible = false; const c = buildChamber('mirror'); prop(c.o, G.scene); c.o.children.filter((x) => x.userData.head).forEach((x) => { const m = new THREE.Group(); m.position.copy(x.position); const gy = mat('#9a938c', { rough: 0.95 }), pk = mat('#e8a5b0'); const b = ball(0.42, gy, 0, 0.42, 0); b.scale.set(0.85, 1.05, 0.8); const h = ball(0.28, gy, 0, 1.02, 0.05); m.add(b, h, ball(0.045, pk, 0, 0.98, 0.34), cyl(0.2, 0.19, 0.12, '#23352f', 0, 1.28, 0.04), box(0.26, 0.02, 0.16, M.black(), 0, 1.23, 0.2)); for (const s of [-1, 1]) { const e = ball(0.17, gy, s * 0.25, 1.2, 0); e.scale.z = 0.3; m.add(e, ball(0.03, '#111', s * 0.1, 1.07, 0.3)); } c.o.add(m); x.visible = false; }); const l = new THREE.PointLight('#fff0dc', 24, 0, 1.4); l.position.set(0, 2.7, -5.9); prop(l, G.scene); base.p.set(0.5, 1.2, -4.4); base.q.copy(q(base.p, V(0, 1, -7))); G.scene.environmentIntensity = 0.3; await wash('#1c0b10', 0, 1); await wait(2); },
    async stomp() { await move(V(0, 0.16, 1.1), V(0, 1.4, 2.2), 0.8); const sh = prop(group(box(1.1, 0.45, 2.6, M.black(), 0, 0, 0, 0.18), box(1.16, 0.12, 2.7, M.rubber(), 0, -0.25, 0, 0.04), cyl(0.45, 0.5, 3, '#1d2322', 0, 1.6, -0.6))); sh.position.set(0, 4, 1.3); await wait(0.6); await tween(1.1, (k) => (sh.position.y = 4 - 3.55 * k), inn); sfx('smash'); shake = 1; await wash('#050505', 1, 0.12); await wait(0.9); },
  };

  /* ---------------------------------------------------------------- effects */
  const FX = {
    alarm() { R.fxAlarm = true; }, thud() { sfx('smash'); shake = 0.9; R.doorShake = 1; }, snap() { sfx('snap'); shake = 0.2; },
    eggs() { sfx('ding'); for (const s of [-1, 1]) { const e = ball(0.026, mat('#f3dcc0', { rough: 0.45 }), s * 0.05, 0.93, 0.13, 20); e.scale.y = 1.3; const c = cyl(0.026, 0.018, 0.03, '#fff', s * 0.05, 0.91, 0.13, 20); prop(e, R.pedestal); prop(c, R.pedestal); tween(1.6, (k) => { e.position.y = 0.93 + k * 0.095; c.position.y = 0.91 + k * 0.072; }); } R.cdText = '00'; },
    confetti() { const cs = [C.pink, C.cobalt, C.yellow, '#fff', '#5fae6d', C.red]; particles(170, () => mesh(new THREE.PlaneGeometry(0.035, 0.055), mat(cs[Math.floor(rnd() * 6)], { side: THREE.DoubleSide })), 3, 1.5, 7); sfx('applause'); [523, 659, 784].forEach((_, i) => setTimeout(() => sfx('note', [1, 3, 5][i]), i * 120)); },
    blackout() { sfx('clockstop'); dim(0, 0.25); }, notes() { for (let i = 1; i <= 8; i++) setTimeout(() => S.active && sfx('note', i), i * 190); }, smash() { sfx('smash'); shake = 0.9; for (let i = 0; i < 26; i++) { const s = mesh(new THREE.CircleGeometry(range(0.02, 0.06), 3), M.glass()); s.position.copy(base.p).add(V(0, -0.4, -1).applyQuaternion(base.q)); const v = V(range(-2, 2), range(0.5, 3), range(-2, 2)); prop(s); tick((dt) => { v.y -= 9 * dt; s.position.addScaledVector(v, dt); if (s.position.y < 0.02) { s.position.y = 0.02; v.set(0, 0, 0); } s.rotation.x += v.x * dt * 4; }); } },
    bell() { sfx('screw'); setTimeout(() => S.active && sfx('chime'), 900); },
    visitor(id) { if (id === 'delegation') return; if (id === 'underfoot') { return; } const who = { response: () => { const p = person({ coat: '#c6562c', hair: '#6a4a2a' }); p.userData.head.add(cyl(0.11, 0.14, 0.12, '#f2c230', 0, 0.13, 0), cyl(0.18, 0.18, 0.014, '#f2c230', 0, 0.075, 0)); return p; }, identity: () => guard('#23352f'), camerashy: () => person({ coat: '#7d8f9c', hair: '#5a2f1a' }) }[id]?.() || guard('#3a3f55'); if (id === 'camerashy') { visitor(who, 1.2, 0.4).then(() => tween(2, (k) => { who.position.x = 0.4 + 2.9 * k; who.position.z = 1.2 - 3.9 * k; who.rotation.y = Math.PI - 0.75; }).then(() => (who.userData.head.rotation.x = -0.5))); } else visitor(who, id === 'identity' ? 1.7 : 2.1).then(() => { if (id === 'identity') who.userData.head.rotation.x = 0.25; }); },
    police() { R.liftForce = 1; sfx('ding'); const a = visitor(person({ coat: '#1c2f5a', hat: true }), 2, -0.5), b = person({ coat: '#1c2f5a', hat: true }); prop(b); b.position.set(0.5, 0, 4.8); b.rotation.y = Math.PI; tween(2, (k) => (b.position.z = 4.8 - 2.5 * k)); tick((dt, t) => { light(0, '#2a5bff', Math.sin(t * 9) > 0 ? 30 : 0, -1.5, 2, 2.6); light(1, '#ff2a2a', Math.sin(t * 9) > 0 ? 0 : 30, 1.5, 2, 2.6); }); return a; },
    flashes() { let n = 0; tick((dt) => { n -= dt; if (n < 0) { n = range(0.1, 0.45); flash('#ffffff', range(0.4, 0.85), 0.2); sfx('click'); } }); },
    trolley() { const d = group(box(0.9, 1.75, 0.09, '#24463d', 0, 1.1, 0), box(1, 0.05, 0.6, M.steel(), 0, 0.17, 0), ...[-0.4, 0.4].flatMap((x) => [-0.2, 0.2].map((z) => ball(0.06, M.rubber(), x, 0.07, z))), box(0.3, 0.38, 0.03, C.paper, 0.12, 1.0, 0.07), cyl(0.03, 0.03, 0.05, M.brass(), 0.35, 1.1, 0.07)); d.children[d.children.length - 1].rotation.x = Math.PI / 2; const sg = print(0.6, 0.2, (x, w, h) => { x.fillStyle = '#f5f1e6'; x.fillRect(0, 0, w, h); type(x, 'HELLO', w / 2, h * 0.55, h * 0.7, { weight: 900, width: 125, color: C.red }); }, 0, 1.68, 0.052); d.add(sg); return visitor(d, 1.9); },
    mail() { sfx('mail'); particles(130, () => { const e = group(box(0.2, 0.13, 0.004, '#fbfaf4', 0, 0, 0, 0), box(0.012, 0.09, 0.006, '#d9d2c0', 0.03, 0.03, 0, 0)); e.children[1].rotation.z = 0.9; return e; }, 3.6, 1.3, 2); let n = 0, g = 0.22; tick((dt) => { n -= dt; if (n < 0 && S.t < 6) { n = g; g = Math.max(0.06, g * 0.93); sfx('mail'); } }); },
    static() { tween(2, (k) => (gr.grain.value = 0.035 + 0.14 * k)); }, disco() { audio.disco = true; R.doorSway = true; let n = 0; dim(0.12); tick((dt, t) => { const h = Math.floor(t * 4.2); light(0, ['#ff2a8a', '#2affd0', '#ffd02a', '#5a4bff'][h % 4], 26, Math.sin(t * 2.2) * 2.6, 2.4, Math.cos(t * 1.9) * 2); light(1, ['#5a4bff', '#ffd02a', '#ff2a8a', '#2affd0'][h % 4], 26, -Math.sin(t * 2.2) * 2.6, 2.4, -Math.cos(t * 1.9) * 2); n -= dt; if (n < 0) { n = 0.48; R.doorShake = 0.35; } }); },
    uvdoor() { dim(0, 0.8); const m = new THREE.MeshBasicMaterial({ color: '#7a4dff', toneMapped: false, transparent: true, opacity: 0 }); const y = 1.325; [[0.012, 2.65, -1.095, y], [0.012, 2.65, 1.095, y], [2.2, 0.012, 0, 2.648], [2.2, 0.014, 0, 0.008]].forEach(([w, h, x, yy]) => { const b = box(w, h, 0.01, m, x, yy, -3.955, 0); b.castShadow = false; prop(b); }); const h = [-1, 1].map((s) => { const p = print(0.16, 1.5, (x, w, hh) => { x.clearRect(0, 0, w, hh); x.translate(w / 2, hh / 2); x.rotate(s * Math.PI / 2); type(x, 'HELLO', 0, 0, w * 1.05, { font: FONT.h2, weight: 400, color: '#7dffb4' }); }, s * 1.24, 1.5, -3.83, { transparent: true, glow: 2.4 }); p.material.opacity = 0; prop(p); return p; }); light(0, '#6a35ff', 0, 0, 1.4, -3.4); tween(3, (k) => { m.opacity = k; h.forEach((p) => (p.material.opacity = Math.max(0, k * 2 - 1))); R.lights.fx[0].intensity = k * 7; uv.uni.uAll.value = k * 0.85; }); },
    locker() { ui.slats(true); }, knocks() { R.dim = 0.7; setTimeout(() => S.active && (sfx('smash'), (R.doorShake = 2), (shake = 1)), 2100); setTimeout(() => S.active && (sfx('smash'), (R.doorShake = 2), (shake = 1.1)), 2700); },
    eye() { ui.peep(true); }, hole() { sfx('axewall'); shake = 0.6; const h = prop(mesh(new THREE.CircleGeometry(0.42, 9), new THREE.MeshBasicMaterial({ color: '#120a06' }), -3.2, 1.05, -3.975)); h.scale.y = 1.35; R.puff(-3.2, 1, -3.7); },
    flood() { }, off() { tween(1.1, (k) => (gr.off.value = Math.min(1, k)), lin); sfx('clockstop'); }, darkguards() { for (let i = 0; i < 26; i++) { const g = guard(['#5a6a88', '#66788f', '#4d5c78'][i % 3]); const a = (i / 26) * Math.PI * 2, r = i % 2 ? 2.4 : 3.4; g.position.set(Math.sin(a) * r * 1.1, 0, Math.cos(a) * r); if (Math.abs(g.position.x) > 4.2 || g.position.z < -3.6 || g.position.z > 3.7) continue; g.lookAt(1.08, 0, 4); prop(g); } light(0, '#8fa6e8', 0, 0, 2.9, 0); tween(3, (k) => (R.lights.fx[0].intensity = k * 3.4)); },
    melt() { sfx('pour'); const m = R.wallMat; m.map = null; m.needsUpdate = true; m.color.set(C.pink); const cs = ['#8fb4ea', C.pink, '#8fb4ea', '#e77f98'].map((c) => new THREE.Color(c)); const a = new THREE.Color(); tick(() => { const k = Math.min(3.99, S.t * 0.9), i = Math.floor(k); a.copy(i ? cs[i - 1] : new THREE.Color(C.pink)).lerp(cs[i], k - i); m.color.copy(a); m.roughness = 0.12; }); gr.warp.value = 0.7; const drip = Array.from({ length: 90 }, () => { const s = rnd() > 0.5 ? 1 : -1; const d = prop(ball(0.016, mat('#e77f98', { rough: 0.05 }), s * 4.47, range(0.5, 3.1), range(-3.8, 3.8), 8)); d.scale.y = range(2, 9); d.userData.v = range(0.15, 0.6); return d; }); tick((dt) => drip.forEach((d) => { d.position.y -= d.userData.v * dt; if (d.position.y < 0) d.position.y = 3.1; })); },
    click() { sfx('breaker'); R.cdText = '31'; }, blue() { const m = R.wallMat; tween(3.4, (k) => { if (k > 0.05 && m.map) { m.map = null; m.needsUpdate = true; } m.color.set(C.pink).lerp(new THREE.Color('#8fb4ea'), k); }); },
    frost() { tween(2, (k) => gr.tint.value.set(1 - 0.2 * k, 1 - 0.05 * k, 1 + 0.12 * k)); ui.frost(true); }, daylight() { sfx('glassbreak'); light(0, '#fff3c8', 0, -3.6, 1.8, -2.4); tween(3.4, (k) => { R.lights.fx[0].intensity = k * 60; R.meadow.material.emissiveIntensity = 0.85 + k * 1.6; }, inn); },
    spark() { sfx('spark'); shake = 1; flash('#e8f6ff', 1, 0.3); let n = 0; tick((dt) => { n += dt; R.dim = n < 1.6 && rnd() > 0.5 ? 1.4 : 0; if (n < 1.4 && rnd() < dt * 8) flash('#dff2ff', 0.6, 0.12); }); },
    plant() { sfx('strain'); }, fish() { R.fishPose = (f, t) => { f.position.lerp(V(0.02, 0.27 + Math.sin(t * 1.4) * 0.008, 0.1), 0.05); const k = Math.min(1, S.t / 2); f.rotation.y += ((S.t < 3 ? 0.15 : Math.PI - 0.15) - f.rotation.y) * 0.05; f.scale.setScalar(1.7 + k * 0.9); f.userData.tail.rotation.y = Math.sin(t * 5) * 0.3; }; setTimeout(() => S.active && sfx('mail'), 2200); },
    hatch() { R.hatchOpen = 1; sfx('creak'); R.rugK = 1; light(0, '#ffd48a', 0, -0.35, 0.25, 0.7); tween(1.6, (k) => (R.lights.fx[0].intensity = k * 16)); const ps = Array.from({ length: 7 }, (_, i) => { const p = person({ coat: '#0d1110', skin: '#0d1110', hair: '#0d1110', eyes: false }); p.position.set(-0.35, -2.2, 0.7); p.userData.d = 1 + i * 0.5; prop(p); return p; }); tick(() => ps.forEach((p) => { const k = Math.max(0, S.t - p.userData.d); p.position.y = Math.min(0, -2.2 + k * 2.4); if (k > 0.95) { p.position.z = 0.7 + (k - 0.95) * 1.1; p.position.x = -0.35 + Math.sin(p.userData.d * 5) * (k - 0.95) * 0.5; } })); },
    mirror() { R.mirrorHold = true; const y = R.mirrorYou; tick(() => { const k = Math.max(0, S.t - 2.2); y.position.x = -Math.min(0.42, k * 0.32); if (k > 1.3) R.dim = Math.max(0.15, 1 - (k - 1.3)); }); }, vendslide() { sfx('vendslide'); const d = prop(group(box(0.95, 2.05, 0.05, '#e8e1cd', 0, 1.02, 0), print(0.5, 0.18, (x, w, h) => { x.fillStyle = '#2f7d4a'; x.fillRect(0, 0, w, h); type(x, 'OPEN', w / 2, h * 0.55, h * 0.8, { weight: 900, width: 125, color: '#fff' }); }, 0, 1.55, 0.028), ball(0.03, M.brass(), 0.38, 1.0, 0.05), ball(0.05, M.brass(), 0.2, 2.02, 0.07))); d.position.set(-4.47, 0, 2.95); d.rotation.y = Math.PI / 2; tween(2, (k) => (R.vendSlide = k * 1.15)); setTimeout(() => S.active && sfx('chime'), 2300); },
    shake() { tween(1.5, (k) => (gr.warp.value = k * 1.4)); shake = 0.5; }, coin() { const c = prop(itemModel('coin')); c.scale.setScalar(2.2); const p = base.p.clone().add(V(0, 0, -1.1).applyQuaternion(base.q)); c.position.set(p.x, 0.035, p.z); tick((dt) => { c.rotation.set(Math.PI / 2, 0, S.t * Math.max(0, 14 - S.t * 5)); }); hold = c; },
    footprints() { for (let i = 0; i < 12; i++) { const f = mesh(new THREE.CircleGeometry(0.06, 16), new THREE.MeshStandardMaterial({ color: '#0c1d1a', roughness: 0.02, transparent: true, opacity: 0 }), (i % 2 ? 0.1 : -0.1) + 0.2, 0.006, -3.4 + i * 0.34); f.rotation.x = -Math.PI / 2; f.scale.y = 1.9; f.castShadow = false; prop(f); tick(() => (f.material.opacity = Math.min(0.85, Math.max(0, S.t - 3 - i * 0.22) * 4))); } },
  };

  /* ---------------------------------------------------------------- running */
  S.play = async (ending, onCard) => {
    S.stop(true); const my = ++token; S.active = true; S.t = 0; S.id = ending.id; const sc = ending.scene; S.skip = () => { if (S.active && my === token && !S.carded) { S.carded = true; onCard(); } }; S.carded = false;
    base = { p: cam.position.clone(), q: cam.quaternion.clone() }; G.handOff?.();
    if (sc.title) return S.skip();
    undo = DRESS[ending.id]?.({ R, G, S, gr, uv, prop, tick: (f) => tick((dt, t) => f(dt, t, S.t)), tween, wait, after, carry, sfx, light, base: () => base }) || null; if (typeof undo !== 'function') undo = null;
    const run = async () => {
      if (sc.cam === 'camera' || sc.cam === 'step') await wait(0.1);
      if (sc.fx && sc.fx !== 'doorfall') FX[sc.fx]?.(ending.id);
      if (ending.id === 'underfoot') { const i = person({ coat: '#3a3f55', hat: true, clip: true }); i.scale.setScalar(1); visitor(i, 2.3); }
      if (ending.id === 'dingdong') await wait(0.6);
      if (sc.cam && !sc.door) { if (sc.cam === 'step' && ending.id === 'onitsedge') { const p = hold.position; await move(V(p.x + 0.1, 0.35, p.z + 0.55), p.clone(), 1.6); await wait(2); } else await CAM[sc.cam](); }
      if (sc.door) { if (sc.cam === 'flap') { await CAM.flap(); load(sc.door); R.slab.visible = false; R.lights.chamber.intensity = R.lights.chamber.userData.max; base.p.set(0, 0.45, -4.6); base.q.copy(q(base.p, V(0, 3.4, -9))); await wait(2.4); } else await openDoor(sc, ending.id); }
      if (!sc.cam && !sc.door) await wait(sc.fx === 'locker' ? 3 : 1.8);
      if (sc.fade) await wash(sc.fade, 0.82, 1.1);
    };
    run().then(() => { if (my === token) S.skip(); }).catch((e) => { if (e !== 'stop') console.error(e); if (my === token) S.skip(); });
  };
  S.stop = (soft) => {
    token++; undo?.(); undo = null; jobs = []; ticks = []; props.forEach((o) => o.parent?.remove(o)); props = []; if (chamber) { R.root.remove(chamber.o); chamber.dispose(); chamber = null; }
    shake = 0; S.active = false; gr.wash.value.set(0, 0, 0, 0); gr.warp.value = 0; gr.mono.value = 0; gr.off.value = 0; gr.grain.value = 0.035; gr.tint.value.set(1, 1, 1); uv.uni.uAll.value = 0; R.root.visible = true; G.scene.background.set('#0b0d0c'); audio.disco = false; R.wallMat.roughness = 0.62;
    ui.eye(0); ui.lids(0); ui._lid = 0; ui.slats(false); ui.grille(false); ui.frost(false); ui.peep(false); if (!soft) audio.stopLoops();
  };
  S.update = (dt, t) => {
    if (!S.active) return; S.t += dt;
    const js = jobs; jobs = []; for (const j of js) { if (j.my !== token) continue; j.t += dt; const k = Math.min(1, j.t / j.dur); j.fn(k); if (k < 1) jobs.push(j); else j.res(); }
    for (const f of ticks) f(dt, t); if (chamber) { chamber.t += dt; chamber.tick?.(chamber.t, dt); }
    shake = Math.max(0, shake - dt * 1.1); cam.position.copy(base.p); cam.quaternion.copy(base.q);
    if (shake > 0) { cam.position.x += Math.sin(t * 71) * 0.018 * shake; cam.position.y += Math.sin(t * 57) * 0.022 * shake; }
  };
  S.camTo = (p, look) => { base = { p: V(...p), q: q(V(...p), V(...look)) }; };
  return S;
}
