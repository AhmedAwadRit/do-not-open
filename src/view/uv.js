// Writing that only shows under the violet torch.
import { THREE, tex, type, FONT, plane, rnd, range } from './gfx.js';
import { UV } from '../core/texts.js';

export function buildUV(R, G) {
  const uni = { uPos: { value: new THREE.Vector3() }, uDir: { value: new THREE.Vector3(0, 0, -1) }, uOn: { value: 0 }, uTime: { value: 0 }, uAll: { value: 0 } };
  const list = [];
  const make = (id, w, h, draw, color) => {
    const t = tex(Math.round(w * 520), Math.round(h * 520), (x, W, H) => { x.clearRect(0, 0, W, H); draw(x, W, H); });
    const m = new THREE.ShaderMaterial({
      uniforms: { ...uni, map: { value: t }, col: { value: new THREE.Color(color) } }, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: -2, toneMapped: false,
      vertexShader: 'varying vec2 vUv; varying vec3 vW; void main(){ vUv=uv; vec4 w=modelMatrix*vec4(position,1.); vW=w.xyz; gl_Position=projectionMatrix*viewMatrix*w; }',
      fragmentShader: `uniform sampler2D map; uniform vec3 col,uPos,uDir; uniform float uOn,uTime,uAll; varying vec2 vUv; varying vec3 vW;
        void main(){ vec3 d=vW-uPos; float l=length(d); float a=dot(d/l,uDir); float cone=smoothstep(.86,.965,a)*smoothstep(4.6,1.2,l); float k=max(cone*uOn,uAll); float t=texture2D(map,vUv).a; if(t*k<.004) discard; gl_FragColor=vec4(col*(1.7+.12*sin(uTime*9.+vW.x*4.)),t*k); }`,
    });
    const p = plane(w, h, m, 0, 0, 0); p.castShadow = p.receiveShadow = false; p.userData.ghost = true; p.renderOrder = 5; p.raycast = () => {};
    list.push({ id, mesh: p }); return p;
  };
  const words = (text, font, weight = 400, lines) => (x, W, H) => { const l = lines || text; const n = l.split('\n').length; type(x, l, W / 2, H / 2, (H / n) * 0.82, { font, weight, color: '#fff', max: W * 0.95, lead: 0.92 }); };
  const wall = (o, side, along, y, rz = 0) => {
    const e = 0.012;
    if (side === 'N') o.position.set(along, y, -4 + e); if (side === 'S') { o.position.set(along, y, 4 - e); o.rotation.y = Math.PI; }
    if (side === 'E') { o.position.set(4.5 - e, y, along); o.rotation.y = -Math.PI / 2; } if (side === 'W') { o.position.set(-4.5 + e, y, along); o.rotation.y = Math.PI / 2; }
    o.rotation.z = rz; R.root.add(o); return o;
  };
  const green = '#7dffb4', yellow = '#f6ff6b', cyan = '#6bf3ff', orange = '#ffb36b';
  // the four guards' numbers
  wall(make('first', 0.42, 0.42, words(UV.first, FONT.h2, 400, 'I was\nFIRST\nmy number\nis 9'), yellow), 'S', -1.62, 1.3, 0.05);
  const v2 = make('second', 0.5, 0.44, words(UV.second, FONT.h1, 400, 'SECOND guard here\n3\npass it on'), cyan); v2.position.set(0.4925, 1.55, -0.1); v2.rotation.y = Math.PI / 2; R.vending.add(v2);
  const v3 = make('third', 0.36, 0.32, words(UV.third, FONT.h3, 400, '6\nwas third. sorry\nabout the chair'), orange); v3.position.set(0, 0.84, 0.258); R.chairSeat.add(v3);
  const v4 = make('fourth', 0.44, 0.36, words(UV.fourth, FONT.h1, 400, 'number four\nthey gave me\n1'), green); v4.rotation.x = -Math.PI / 2; v4.position.set(0.32, 0.006, 0.72); R.root.add(v4);
  // everything else
  wall(make('phone', 0.7, 0.16, words(UV.phone, FONT.h2), green), 'E', 0.62, 1.12, -0.03);
  wall(make('safe', 0.74, 0.24, words(UV.safe, FONT.h1, 400, 'his watch, his watch,\nthen the year'), cyan), 'W', -0.7, 1.05, 0.02);
  wall(make('hollow', 0.5, 0.5, (x, W, H) => { x.strokeStyle = '#fff'; x.lineWidth = 26; x.lineCap = 'round'; x.beginPath(); x.moveTo(W * 0.2, H * 0.17); x.lineTo(W * 0.82, H * 0.85); x.moveTo(W * 0.78, H * 0.2); x.lineTo(W * 0.16, H * 0.8); x.stroke(); }, yellow), 'N', -3.2, 1.05);
  wall(make('mirror', 0.4, 0.46, (x, W, H) => { type(x, 'the answer is', W / 2, H * 0.14, H * 0.17, { font: FONT.h3, weight: 400, color: '#fff' }); const P = (n) => [W * (0.24 + ((n - 1) % 3) * 0.26), H * (0.36 + Math.floor((n - 1) / 3) * 0.23)]; x.strokeStyle = '#fff'; x.lineWidth = 15; x.lineCap = x.lineJoin = 'round'; x.beginPath(); [1, 4, 7, 8, 9, 6, 3].forEach((n, i) => (i ? x.lineTo(...P(n)) : x.moveTo(...P(n)))); x.stroke(); x.fillStyle = '#fff'; for (let n = 1; n <= 9; n++) { x.beginPath(); x.arc(...P(n), 11, 0, 7); x.fill(); } }, yellow), 'S', -3.45, 1.6).position.z -= 0.024;
  const vf = make('vend', 0.17, 0.12, words(UV.vend, FONT.h2, 400, 'F 6'), yellow); vf.position.set(0.35, 0.98, 0.396); R.vending.add(vf);
  const dr = make('door', 1.25, 0.13, words(UV.door, FONT.h2), green); dr.position.set(0, 1.5, 0.012); R.slab.add(dr);
  const d2 = make('door2', 1.3, 0.36, words('', FONT.h1, 400, 'it is a different room\nevery time'), cyan); d2.position.set(0, 0.62, 0.05); d2.scale.setScalar(0.7); R.slab.add(d2);
  // fingerprints on four keys, freshest first
  const fp = make('keypad', 0.26, 0.37, (x, W, H) => { const P = { 7: [-0.068, -0.054, 1], 2: [0, 0.078, 0.62], 5: [0, 0.012, 0.36], 8: [0, -0.054, 0.17] }; for (const k in P) { const [a, b, o] = P[k], cx = W / 2 + a * 520, cy = H / 2 - b * 520; x.globalAlpha = o; x.strokeStyle = '#fff'; x.lineWidth = 1.6; for (let i = 1; i < 6; i++) { x.beginPath(); x.ellipse(cx + 1, cy, i * 1.9, i * 2.4, 0.3, 0, 6); x.stroke(); } x.globalAlpha = o * 0.55; x.fillStyle = '#fff'; x.beginPath(); x.ellipse(cx, cy, 10, 13, 0.3, 0, 7); x.fill(); } x.globalAlpha = 1; }, green); fp.position.set(1.64, 1.57, -3.93); R.root.add(fp);
  wall(make('keypad2', 0.42, 0.24, words('', FONT.h3, 400, 'fingers fade.\nbrightest = first'), cyan), 'N', 2.08, 1.62, 0.04).position.y = 1.18;
  const cl = make('ceiling', 1.9, 0.3, words(UV.ceiling, FONT.h1), orange); cl.rotation.set(Math.PI / 2, 0, 0); cl.position.set(-2.2, 3.185, 1.2); R.root.add(cl);
  wall(make('lift', 1.1, 0.2, words('', FONT.h2, 400, 'nobody ever comes back for their coat'), orange), 'S', -2.3, 2.3, 0.02);
  wall(make('window', 0.8, 0.16, words('', FONT.h1, 400, 'knock harder than that'), green), 'W', -2.4, 1.02, -0.02);
  // one set of bare footprints, from the door to the lift. None going back.
  for (let i = 0; i < 11; i++) { const f = make('steps', 0.12, 0.26, (x, W, H) => { x.fillStyle = '#fff'; x.beginPath(); x.ellipse(W * 0.5, H * 0.74, W * 0.24, H * 0.15, 0, 0, 7); x.fill(); x.beginPath(); x.ellipse(W * 0.5, H * 0.42, W * 0.32, H * 0.17, 0, 0, 7); x.fill(); for (let k = 0; k < 5; k++) { x.beginPath(); x.arc(W * (0.2 + k * 0.15), H * (0.2 - Math.sin((k + 0.5) / 5 * 3.1) * 0.06), W * (0.085 - k * 0.008), 0, 7); x.fill(); } }, cyan); f.rotation.set(-Math.PI / 2, 0, Math.PI + range(-0.1, 0.1)); f.position.set((i % 2 ? 0.11 : -0.11) + 0.75 + Math.sin(i * 0.7) * 0.1, 0.0045, -2.9 + i * 0.62); f.scale.x = i % 2 ? 1 : -1; R.root.add(f); }

  const light = new THREE.SpotLight('#6a35ff', 0, 6, 0.42, 0.55, 1.1); light.position.set(0.16, -0.16, -0.2); light.target.position.set(0, 0, -4); G.camera.add(light, light.target);
  const v = new THREE.Vector3(), d = new THREE.Vector3();
  return {
    uni, light, list,
    update(g, dt, t, on) {
      uni.uOn.value += ((on ? 1 : 0) - uni.uOn.value) * (1 - Math.exp(-dt * 14)); uni.uTime.value = t; light.intensity = 26 * uni.uOn.value;
      G.camera.getWorldPosition(uni.uPos.value); G.camera.getWorldDirection(uni.uDir.value);
      if (!on) return;
      for (const { id, mesh } of list) { mesh.getWorldPosition(v); d.copy(v).sub(uni.uPos.value); const l = d.length(); if (l < 3 && d.dot(uni.uDir.value) / l > 0.95) g.uvSeen(id); }
    },
  };
}
