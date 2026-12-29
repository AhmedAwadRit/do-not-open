// Peg people. Everyone in the game who has a body.
import { THREE, C, M, mat, box, cyl, ball, capsule, group, rot, print } from './gfx.js';
export function person({ coat = '#23352f', skin = '#d5a381', hat, clip, hair = '#3a2a1e', apron, tie, eyes = true } = {}) {
  const c = mat(coat, { rough: 0.8 }), s = mat(skin, { rough: 0.7 }), o = new THREE.Group();
  const legs = [-1, 1].map((k) => capsule(0.075, 0.6, mat('#1d2322', { rough: 0.9 }), k * 0.085, 0.4, 0));
  const shoes = [-1, 1].map((k) => box(0.11, 0.07, 0.24, M.black(), k * 0.085, 0.035, 0.03, 0.03));
  const torso = capsule(0.19, 0.38, c, 0, 1.12, 0); torso.scale.set(1.05, 1, 0.72);
  const arms = [-1, 1].map((k) => { const a = new THREE.Group(); a.position.set(k * 0.225, 1.36, 0); a.add(capsule(0.058, 0.42, c, 0, -0.24, 0), ball(0.056, s, 0, -0.53, 0, 14)); a.rotation.z = k * 0.08; return a; });
  const head = new THREE.Group(); head.position.y = 1.6; const sk = ball(0.125, s, 0, 0, 0, 24); sk.scale.set(0.92, 1.08, 0.96); head.add(sk);
  if (eyes) for (const k of [-1, 1]) head.add(ball(0.013, '#15110f', k * 0.043, 0.012, 0.115, 10));
  if (hair) { const h = ball(0.131, mat(hair, { rough: 0.95 }), 0, 0.028, -0.02, 22); h.scale.set(0.95, 0.98, 0.95); head.add(h); sk.position.z = 0.014; if (eyes) head.children.filter((e, i) => i === 1 || i === 2).forEach((e) => (e.position.z = 0.13)); }
  if (hat) head.add(cyl(0.135, 0.125, 0.07, c, 0, 0.115, -0.01), rot(box(0.18, 0.012, 0.1, M.black(), 0, 0.085, 0.13, 0.005), 0.2), ball(0.013, M.brass(), 0, 0.12, 0.125, 10));
  o.add(...legs, ...shoes, torso, ...arms, head, capsule(0.05, 0.06, s, 0, 1.45, 0));
  if (tie) o.add(rot(box(0.05, 0.26, 0.008, tie, 0, 1.2, 0.142, 0.004), -0.04));
  if (!apron && !tie) for (let i = 0; i < 3; i++) o.add(ball(0.01, M.brass(), 0, 1.32 - i * 0.11, 0.14, 10));
  if (clip) { arms[0].rotation.x = -1.1; arms[1].rotation.x = -1.0; o.add(rot(box(0.22, 0.3, 0.012, '#8a5c38', 0, 1.2, 0.36, 0.004), -0.5), rot(box(0.19, 0.25, 0.004, C.paper, 0, 1.205, 0.369, 0), -0.5)); }
  Object.assign(o.userData, { head, arms, torso }); return o;
}
export const guard = (coat) => person({ coat, hat: true });
// Thighs along the seat, shins down to the floor, everything above lowered to match.
export const sit = (p) => {
  const [a, b, c, d, ...rest] = [...p.children]; rest.forEach((o) => { o.position.y -= 0.28; o.position.z -= 0.06; });
  for (const [l, sh] of [[a, c], [b, d]]) { const shin = l.clone(); shin.scale.y = 0.62; shin.position.set(l.position.x, 0.28, 0.38); p.add(shin); l.rotation.x = Math.PI / 2; l.scale.y = 0.62; l.position.set(l.position.x, 0.54, 0.15); sh.position.set(l.position.x, 0.035, 0.42); }
  return p;
};
