// Small 3D models. The same model is used on the desk, in your hand and in the inventory strip.
import { THREE, C, M, mat, box, cyl, ball, torus, plane, capsule, rot, group, at, lathe, print, type, FONT, mesh, speckle } from './gfx.js';

const paper = (w, h, draw) => { const p = print(w, h, draw, 0, 0.002, 0, { ppm: 1100, rough: 0.95 }); p.rotation.x = -Math.PI / 2; return group(box(w, 0.002, h, C.paper, 0, 0, 0, 0), p); };
const key = (color, scale, teeth) => {
  const m = mat(color, { rough: 0.35, metal: 0.9 });
  const o = group(rot(torus(0.016, 0.004, m, -0.035, 0, 0), Math.PI / 2), rot(cyl(0.004, 0.004, 0.06, m, 0.01, 0, 0, 10), 0, 0, Math.PI / 2));
  teeth.forEach((t, i) => o.add(box(0.006, 0.004, t, m, 0.036 - i * 0.009, 0, t / 2, 0.001)));
  o.scale.setScalar(scale); return o;
};
const label = (r, h, y, draw) => {
  const p = print(r * Math.PI * 2, h, draw, 0, 0, 0, { ppm: 900 }); p.geometry = new THREE.CylinderGeometry(r, r, h, 28, 1, true); p.position.y = y; return p;
};
export function mug(level, color) {
  const w = mat('#f3ede0', { rough: 0.25 });
  const o = group(lathe([[0, 0.004], [0.034, 0.004], [0.036, 0], [0.04, 0.006], [0.041, 0.095], [0.0385, 0.097], [0.037, 0.093], [0.036, 0.012], [0, 0.012]], w, 0, 0, 0), torus(0.026, 0.006, w, 0.052, 0.05, 0));
  o.add(label(0.0413, 0.05, 0.05, (x, W, H) => { x.fillStyle = '#f3ede0'; x.fillRect(0, 0, W, H); type(x, 'YOU DON\'T HAVE\nTO OPEN IT\nTO WORK HERE', W * 0.5, H / 2, H * 0.24, { weight: 800, color: C.green }); }));
  if (level) { const l = cyl(0.0365, 0.0365, 0.002, mat(color, { rough: 0.08 }), 0, 0.082, 0); l.castShadow = false; o.add(l); }
  return o;
}
export function goldfish(s = 1) {
  const m = mat('#ef7d1a', { rough: 0.3, metal: 0.25 }), f = mat('#f7a43a', { rough: 0.4, transparent: true, opacity: 0.85, side: THREE.DoubleSide });
  const body = ball(0.03, m, 0, 0, 0); body.scale.set(1.45, 1, 0.65);
  const fin = (pts) => { const sh = new THREE.Shape(pts.map((p) => new THREE.Vector2(...p))); return mesh(new THREE.ShapeGeometry(sh), f); };
  const tail = group(fin([[0, 0], [-0.045, 0.034], [-0.034, 0], [-0.045, -0.034]])); tail.position.x = -0.038;
  const top = fin([[0.018, 0.024], [-0.004, 0.052], [-0.028, 0.02]]);
  const o = group(body, tail, top);
  for (const z of [-1, 1]) o.add(ball(0.0062, '#fff', 0.028, 0.008, z * 0.0155, 10), ball(0.0036, '#111', 0.0315, 0.009, z * 0.0185, 8));
  o.userData.tail = tail; o.scale.setScalar(s); return o;
}
export function cat() {
  const fur = mat('#d99a4e', { rough: 0.95 }), light = mat('#f3e3c7', { rough: 0.95 }), dark = mat('#3a2a1c', { rough: 0.6 });
  const body = capsule(0.085, 0.1, fur, 0, 0.13, -0.02); body.rotation.x = 0.28; body.scale.set(1, 1, 1.1);
  const chest = ball(0.06, light, 0, 0.15, 0.05);
  const head = group(ball(0.072, fur, 0, 0, 0)); head.position.set(0, 0.31, 0.04);
  for (const s of [-1, 1]) {
    const ear = mesh(new THREE.ConeGeometry(0.026, 0.05, 4), fur, s * 0.04, 0.066, 0); ear.rotation.set(0, Math.PI / 4, -s * 0.25); head.add(ear);
    head.add(ball(0.011, mat('#b7d65a', { rough: 0.1, glow: '#5f7a10', emissiveIntensity: 0.4 }), s * 0.028, 0.012, 0.062, 10));
    const pupil = ball(0.006, '#0a0a0a', s * 0.028, 0.012, 0.071, 8); pupil.scale.set(0.6, 1.3, 0.6); head.add(pupil);
  }
  head.add(ball(0.022, light, 0, -0.02, 0.058, 12), ball(0.006, '#b0606a', 0, -0.009, 0.078, 8));
  const paws = [-1, 1].map((s) => { const p = capsule(0.022, 0.09, fur, s * 0.045, 0.06, 0.075); return p; });
  const tail = torus(0.09, 0.018, fur, 0.02, 0.03, 0.02, Math.PI * 1.1); tail.rotation.x = Math.PI / 2;
  const stripes = [0, 1, 2].map((i) => { const t = torus(0.083 - i * 0.004, 0.006, dark, 0, 0.1 + i * 0.045, -0.03 - i * 0.006, Math.PI); t.rotation.set(Math.PI / 2 + 0.2, 0, Math.PI); return t; });
  const o = group(body, chest, head, paws, tail, stripes); o.userData.head = head; o.userData.tail = tail; return o;
}
const can = (color, draw) => group(cyl(0.031, 0.031, 0.105, mat(color, { rough: 0.3, metal: 0.5 }), 0, 0.055, 0), cyl(0.026, 0.031, 0.008, M.steel(), 0, 0.111, 0), cyl(0.031, 0.027, 0.006, M.steel(), 0, 0.001, 0), label(0.0314, 0.09, 0.055, draw));
const bag = (color, draw) => { const b = box(0.12, 0.17, 0.04, mat(color, { rough: 0.35 }), 0, 0.085, 0, 0.019); const p = print(0.1, 0.13, draw, 0, 0.085, 0.0212); return group(b, p, box(0.12, 0.012, 0.006, mat(color, { rough: 0.35 }), 0, 0.17, 0, 0.002)); };
const flat = (bg, fg, text, size = 0.3) => (x, w, h) => { x.fillStyle = bg; x.fillRect(0, 0, w, h); type(x, text, w / 2, h / 2, h * size, { weight: 900, width: 125, color: fg, max: w * 0.86 }); };
const card = (bg, draw) => { const p = print(0.086, 0.054, (x, w, h) => { x.fillStyle = bg; x.fillRect(0, 0, w, h); draw(x, w, h); }, 0, 0.0016, 0, { ppm: 3000, rough: 0.4 }); p.rotation.x = -Math.PI / 2; return group(box(0.088, 0.002, 0.056, bg, 0, 0, 0, 0.0008), p); };

export const MODELS = {
  keycard: () => card('#f4efe0', (x, w, h) => { x.fillStyle = C.pink; x.fillRect(0, 0, w, h * 0.26); type(x, 'GUARD', w * 0.06, h * 0.14, h * 0.16, { align: 'left', weight: 900, width: 125, color: '#3a1520' }); type(x, '0417', w * 0.4, h * 0.58, h * 0.36, { align: 'left', weight: 800, color: C.green }); x.fillStyle = '#c9bfa6'; x.fillRect(w * 0.06, h * 0.36, w * 0.27, h * 0.54); x.fillStyle = '#4a3426'; x.beginPath(); x.ellipse(w * 0.195, h * 0.58, w * 0.075, h * 0.15, 0, 0, 7); x.fill(); x.fillStyle = C.green; x.fillRect(w * 0.1, h * 0.76, w * 0.19, h * 0.14); }),
  redcard: () => card('#b3121b', (x, w, h) => { type(x, 'MANAGEMENT', w / 2, h * 0.5, h * 0.2, { weight: 900, width: 125, color: '#f7e6c8', max: w * 0.84 }); x.fillStyle = '#1a1a1a'; x.fillRect(0, h * 0.76, w, h * 0.13); }),
  pen: () => group(rot(cyl(0.004, 0.004, 0.12, mat(C.pinkDeep, { rough: 0.3 }), 0, 0, 0, 12), 0, 0, Math.PI / 2), rot(cyl(0.001, 0.004, 0.014, M.brass(), 0.067, 0, 0, 12), 0, 0, -Math.PI / 2), box(0.035, 0.0025, 0.003, M.brass(), -0.04, 0.005, 0, 0.001)),
  mug: () => mug(false), mug_tea: () => mug(true, '#7a3f16'), mug_water: () => mug(true, '#9fc4c9'),
  mug_fish: () => { const o = mug(true, '#5fa3b5'); const f = goldfish(0.8); f.position.set(0, 0.092, 0); f.rotation.z = 0.9; o.add(f); return o; },
  resign: () => paper(0.15, 0.2, (x, w, h) => { x.fillStyle = C.paper; x.fillRect(0, 0, w, h); type(x, 'FORM R-1', w * 0.1, h * 0.1, h * 0.06, { align: 'left', weight: 900, width: 125 }); x.fillStyle = '#777'; for (let i = 0; i < 6; i++) x.fillRect(w * 0.1, h * (0.24 + i * 0.07), w * (i % 3 === 2 ? 0.5 : 0.8), 2); type(x, 'SIGNED ____________', w * 0.1, h * 0.86, h * 0.04, { align: 'left', weight: 600 }); }),
  resign_signed: () => paper(0.15, 0.2, (x, w, h) => { x.fillStyle = C.paper; x.fillRect(0, 0, w, h); type(x, 'FORM R-1', w * 0.1, h * 0.1, h * 0.06, { align: 'left', weight: 900, width: 125 }); type(x, 'I quit', w * 0.55, h * 0.84, h * 0.14, { font: FONT.h1, weight: 400, color: C.cobalt }); }),
  fishfood: () => group(cyl(0.028, 0.028, 0.075, mat('#2f7f8e', { rough: 0.5 }), 0, 0.038, 0), cyl(0.029, 0.029, 0.016, mat(C.yellow, { rough: 0.4 }), 0, 0.083, 0), label(0.0284, 0.05, 0.036, flat('#2f7f8e', '#fff', 'FLAKES\nFOR MANAGEMENT', 0.26))),
  brasskey: () => key(C.brass, 1, [0.01, 0.014]), ironkey: () => key('#5b5f60', 1.9, [0.018, 0.012, 0.018]),
  matkey: () => { const k = key('#b9b9b4', 1.2, [0.008, 0.012, 0.009, 0.013]); k.add(ball(0.009, mat(C.cobalt, { rough: 1 }), -0.055, 0, 0)); return k; },
  coin: () => { const c = cyl(0.014, 0.014, 0.003, M.brass(), 0, 0, 0, 32); return group(c, box(0.007, 0.004, 0.012, M.brass(), 0, 0, 0, 0.001)); },
  tape: () => { const p = print(0.09, 0.04, (x, w, h) => { x.fillStyle = C.paper; x.fillRect(0, 0, w, h); type(x, 'for the next one', w / 2, h * 0.3, h * 0.42, { font: FONT.h3, weight: 400, color: '#24358a' }); x.fillStyle = '#222'; x.fillRect(w * 0.25, h * 0.55, w * 0.5, h * 0.35); x.fillStyle = '#eee'; for (const k of [0.36, 0.64]) { x.beginPath(); x.arc(w * k, h * 0.72, h * 0.12, 0, 7); x.fill(); } }, 0, 0.0065, -0.004, { ppm: 2400 }); p.rotation.x = -Math.PI / 2; return group(box(0.1, 0.012, 0.064, mat('#2b2b2e', { rough: 0.4 }), 0, 0, 0, 0.003), p); },
  handbookc: () => MODELS.handbook(),
  handbook: () => { const p = print(0.15, 0.2, (x, w, h) => { x.fillStyle = C.green; x.fillRect(0, 0, w, h); type(x, 'GUARD\'S\nHANDBOOK', w * 0.1, h * 0.2, h * 0.095, { align: 'left', weight: 900, width: 125, color: '#f0c9d2', max: w * 0.8 }); type(x, 'It is all in here.', w * 0.1, h * 0.9, h * 0.045, { align: 'left', weight: 500, color: '#c9b48a' }); x.strokeStyle = 'rgba(80,45,15,.55)'; x.lineWidth = 7; x.beginPath(); x.arc(w * 0.68, h * 0.6, w * 0.2, 0.3, 6.1); x.stroke(); }, 0, 0.0145, 0, { ppm: 1500 }); p.rotation.x = -Math.PI / 2; return group(box(0.156, 0.004, 0.206, C.green, 0, 0.012, 0, 0.001), box(0.15, 0.018, 0.2, C.paper, 0.001, 0.002, 0, 0.001), box(0.156, 0.004, 0.206, C.green, 0, -0.008, 0, 0.001)); },
  torch: () => { const b = mat('#26262b', { rough: 0.45 }); return group(rot(cyl(0.017, 0.017, 0.12, b, 0, 0, 0.03), Math.PI / 2), rot(cyl(0.028, 0.018, 0.045, b, 0, 0, -0.05), -Math.PI / 2), rot(cyl(0.0245, 0.0245, 0.004, mat('#7a4dff', { rough: 0.1, glow: '#5a2bff', emissiveIntensity: 2.2 }), 0, 0, -0.0735), Math.PI / 2), box(0.008, 0.006, 0.02, C.pinkDeep, 0, 0.019, 0.01, 0.002)); },
  torch_dead: () => { const o = MODELS.torch(); o.children[2].material = mat('#39265e', { rough: 0.1 }); return o; },
  battery: () => group(box(0.026, 0.048, 0.017, mat('#2a2a2a', { rough: 0.4 }), 0, 0.024, 0, 0.002), box(0.0265, 0.016, 0.0175, mat(C.brass, { rough: 0.3, metal: 0.8 }), 0, 0.038, 0, 0.002), cyl(0.0035, 0.0035, 0.005, M.steel(), -0.006, 0.05, 0, 10), cyl(0.0045, 0.0045, 0.005, M.steel(), 0.006, 0.05, 0, 6)),
  axe: () => { const b = mat(C.red, { rough: 0.4 }); const sh = new THREE.Shape(); sh.moveTo(-0.02, 0.035); sh.lineTo(0.05, 0.03); sh.quadraticCurveTo(0.1, 0.05, 0.115, 0.075); sh.quadraticCurveTo(0.13, 0, 0.115, -0.075); sh.quadraticCurveTo(0.09, -0.04, 0.05, -0.03); sh.lineTo(-0.02, -0.035); const e = new THREE.ExtrudeGeometry(sh, { depth: 0.014, bevelEnabled: true, bevelSize: 0.003, bevelThickness: 0.003, bevelSegments: 2 }); const head = mesh(e, b, 0, 0.3, -0.007); const edge = box(0.012, 0.13, 0.006, M.steel(), 0.118, 0.3, 0, 0.002); return group(box(0.03, 0.66, 0.02, mat('#b98b56', { rough: 0.7 }), 0, 0, 0, 0.009), head, edge, box(0.05, 0.05, 0.02, b, -0.03, 0.3, 0, 0.004)); },
  extinguisher: () => { const r = mat(C.red, { rough: 0.28 }); return group(lathe([[0, 0], [0.07, 0], [0.076, 0.01], [0.076, 0.33], [0.06, 0.38], [0.025, 0.4], [0.022, 0.42], [0, 0.42]], r, 0, 0, 0), box(0.03, 0.02, 0.09, M.black(), 0, 0.45, 0.02, 0.004), box(0.02, 0.012, 0.1, M.black(), 0, 0.475, 0.03, 0.004), torus(0.075, 0.008, M.rubber(), 0.01, 0.37, 0.02, Math.PI), label(0.0768, 0.12, 0.2, (x, w, h) => { x.fillStyle = C.red; x.fillRect(0, 0, w, h); x.fillStyle = C.bone; x.fillRect(w * 0.33, h * 0.1, w * 0.34, h * 0.8); type(x, 'FOAM', w / 2, h * 0.4, h * 0.3, { weight: 900, width: 125, max: w * 0.3 }); type(x, 'for nearly everything', w / 2, h * 0.7, h * 0.12, { weight: 500, max: w * 0.3 }); })); },
  screwdriver: () => group(rot(cyl(0.013, 0.011, 0.075, mat(C.yellow, { rough: 0.3, transparent: true, opacity: 0.92 }), -0.045, 0, 0, 8), 0, 0, Math.PI / 2), rot(cyl(0.0032, 0.0032, 0.09, M.steel(), 0.035, 0, 0, 10), 0, 0, Math.PI / 2), box(0.012, 0.0018, 0.006, M.steel(), 0.082, 0, 0, 0.0005)),
  crisps: () => bag('#c9b68c', flat('#c9b68c', '#5a4a2a', 'BEIGE\nCRISPS')), chocolate: () => group(box(0.1, 0.14, 0.012, mat('#5a2a86', { rough: 0.35 }), 0, 0.07, 0, 0.003), print(0.09, 0.12, flat('#5a2a86', '#f2c230', 'CHOC', 0.3), 0, 0.07, 0.0068)),
  sandwich: () => { const sh = new THREE.Shape([[0, 0], [0.13, 0], [0, 0.13]].map((p) => new THREE.Vector2(...p))); const s = (d, c, z) => { const m = mesh(new THREE.ExtrudeGeometry(sh, { depth: d, bevelEnabled: false }), mat(c, { rough: 0.9 }), -0.05, 0.002, z); return m; }; return group(s(0.014, '#e8cf9c', -0.024), s(0.006, '#7fb04a', -0.01), s(0.01, '#f5e08a', -0.004), s(0.005, '#fff', 0.006), s(0.014, '#e8cf9c', 0.011)); },
  cola: () => can('#7a1420', flat('#7a1420', '#f4efe0', 'COLA', 0.4)), smallcan: () => { const o = can('#e8e4d6', (x, w, h) => { x.fillStyle = '#e8e4d6'; x.fillRect(0, 0, w, h); type(x, 'small', w / 2, h / 2, h * 0.16, { weight: 700, color: C.green }); }); o.scale.set(0.8, 0.8, 0.8); return o; },
  pizza: () => { const p = print(0.34, 0.34, (x, w, h) => { x.fillStyle = '#d9c39a'; x.fillRect(0, 0, w, h); type(x, 'PIZZA', w / 2, h * 0.42, h * 0.24, { weight: 900, width: 125, color: C.red, max: w * 0.8 }); type(x, 'leave in lift', w / 2, h * 0.68, h * 0.12, { font: FONT.h2, weight: 400, color: '#333' }); }, 0, 0.0235, 0); p.rotation.x = -Math.PI / 2; return group(box(0.36, 0.045, 0.36, mat('#d9c39a', { rough: 0.95 }), 0, 0, 0, 0.004), p); },
  signhalf: () => { const p = signPlate(1.2, 0.26, 'UNTIL PAINT IS DRY', 0.5, 'top'); p.scale.setScalar(0.28); return p; },
  duck: () => { const y = mat(C.yellow, { rough: 0.35 }); const b = ball(0.034, y, 0, 0.03, 0); b.scale.set(1, 0.85, 1.25); const t = mesh(new THREE.ConeGeometry(0.014, 0.03, 12), y, 0, 0.044, -0.042); t.rotation.x = -0.9; const beak = ball(0.011, '#ee7a1a', 0, 0.071, 0.045, 12); beak.scale.set(1.2, 0.5, 1); return group(b, ball(0.024, y, 0, 0.074, 0.02), t, beak, ball(0.0035, '#111', 0.011, 0.081, 0.039, 8), ball(0.0035, '#111', -0.011, 0.081, 0.039, 8)); },
  cat: () => cat(),
};
// White enamel sign with a snapped edge; used on the door and for the missing half.
export function signPlate(w, h, text, size, broken) {
  const jag = [0, 0.4, 0.15, 0.7, 0.35, 0.9, 0.5, 0.25, 0.8, 0.45, 0.65, 0.1, 0.5].map((v) => v * 0.035);
  const sh = new THREE.Shape(), n = jag.length - 1;
  if (broken === 'bottom') { sh.moveTo(-w / 2, h / 2); sh.lineTo(w / 2, h / 2); for (let i = n; i >= 0; i--) sh.lineTo(-w / 2 + (w * i) / n, -h / 2 + jag[i]); }
  else if (broken === 'top') { sh.moveTo(w / 2, -h / 2); sh.lineTo(-w / 2, -h / 2); for (let i = 0; i <= n; i++) sh.lineTo(-w / 2 + (w * i) / n, h / 2 + jag[i] - 0.012); }
  else { sh.moveTo(-w / 2, -h / 2); sh.lineTo(w / 2, -h / 2); sh.lineTo(w / 2, h / 2); sh.lineTo(-w / 2, h / 2); }
  const plateGeo = new THREE.ExtrudeGeometry(sh, { depth: 0.012, bevelEnabled: false });
  const face = new THREE.ShapeGeometry(sh), uv = face.attributes.uv, ps = face.attributes.position;
  for (let i = 0; i < uv.count; i++) uv.setXY(i, ps.getX(i) / w + 0.5, (ps.getY(i) + h / 2) / (h + 0.04));
  const p = print(w, h + 0.04, (x, W, H) => {
    x.fillStyle = '#f5f1e6'; x.fillRect(0, 0, W, H);
    speckle(x, W, H, 160, ['#d8cfb8', '#e6dcc4'], 1, 5, 0.6);
    x.strokeStyle = C.red; x.lineWidth = H * 0.035;
    const m = H * 0.06; x.beginPath();
    if (broken !== 'top') { x.moveTo(m, H); x.lineTo(m, m + 6); x.lineTo(W - m, m + 6); x.lineTo(W - m, H); } else { x.moveTo(m, 0); x.lineTo(m, H - m); x.lineTo(W - m, H - m); x.lineTo(W - m, 0); }
    x.stroke();
    type(x, text, W / 2, H * (broken === 'bottom' ? 0.5 : 0.52), H * size, { weight: 900, width: 125, color: C.red, max: W * 0.86, lead: 0.94 });
    for (const [a, b] of [[0.05, 0.14], [0.95, 0.14]]) { x.fillStyle = 'rgba(120,60,20,.5)'; x.beginPath(); x.ellipse(W * a, H * (broken === 'top' ? 1 - b : b) + 8, 9, 16, 0, 0, 7); x.fill(); }
  }, 0, 0, 0, { ppm: 900, rough: 0.28 });
  p.geometry = face; p.position.z = 0.0128;
  return group(mesh(plateGeo, mat('#e2dccb', { rough: 0.3 })), p);
}
export const itemModel = (id) => { const o = MODELS[id] ? MODELS[id]() : ball(0.03, '#f0f'); return group(o); };
// How each item sits in the hand: [scale, rx, ry, rz, dx, dy]
export const HOLD = {
  keycard: [1.6, 1.1, 0.2, 0], redcard: [1.6, 1.1, 0.2, 0], pen: [1.4, 0, 0.6, 0.9], resign: [1, 1.0, 0.15, 0], resign_signed: [1, 1.0, 0.15, 0], tape: [1.4, 1.0, 0.2, 0], handbookc: [1, 1.05, 0.2, 0],
  brasskey: [1.8, 0.6, -0.5, 0.5], ironkey: [1.4, 0.6, -0.5, 0.5], matkey: [1.6, 0.6, -0.5, 0.5], coin: [2.2, 1.1, 0.3, 0], axe: [1, -0.25, -1.9, 0.12, 0.05, -0.12], extinguisher: [0.8, 0, 0.6, 0, 0.05, -0.32], screwdriver: [1.5, 0.2, 1.2, 0.3],
  torch: [1.35, 0.03, 0.06, 0, 0.0, 0.02], torch_dead: [1.35, 0.1, 0.2, 0.1], pizza: [0.75, 0.15, 0.4, 0, 0, -0.12], signhalf: [1.1, -0.2, -0.2, 0], duck: [1.6, 0, 2.6, 0], cat: [1, 0, 2.7, 0, 0.02, -0.3], mug: [1.25, 0, 0.9, 0], mug_tea: [1.25, 0, 0.9, 0], mug_water: [1.25, 0, 0.9, 0], mug_fish: [1.25, 0.2, 0.9, 0], sandwich: [1.2, 0, -0.4, 0],
};
