// Renderer, materials, painted textures and small geometry helpers.
import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
export { THREE };

export const C = {
  pink: '#f08fa6', pinkDeep: '#d9718c', green: '#1f3a33', greenDark: '#13241f', lino: '#2f5147',
  bone: '#e9e2d0', bone2: '#cfc6b0', brass: '#c39a4a', iron: '#4b4f50', steel: '#9aa09e', black: '#161817',
  red: '#d3151f', cobalt: '#2447a8', wood: '#9c6a43', paper: '#f4efe0', rubber: '#22211f', yellow: '#f2c230',
};

/* ---------- painted textures */
export function canvas(w, h, draw) {
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  draw(c.getContext('2d'), w, h, c);
  return c;
}
export function tex(w, h, draw, { repeat, data, aniso = 8 } = {}) {
  const t = new THREE.CanvasTexture(canvas(w, h, draw));
  if (!data) t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = aniso;
  if (repeat) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...repeat); }
  return t;
}
let seed = 11;
export const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
export const range = (a, b) => a + rnd() * (b - a);
export function speckle(x, w, h, n, colors, r0, r1, alpha = 1) {
  for (let i = 0; i < n; i++) {
    x.globalAlpha = alpha * range(0.4, 1); x.fillStyle = colors[Math.floor(rnd() * colors.length)];
    x.beginPath(); x.ellipse(rnd() * w, rnd() * h, range(r0, r1), range(r0, r1), rnd() * 3, 0, 7); x.fill();
  }
  x.globalAlpha = 1;
}
// Paint-roller stipple, used as a bump map on walls and cast metal.
export const stipple = (size, repeat, soft = 1) => tex(size, size, (x, w, h) => {
  x.fillStyle = '#808080'; x.fillRect(0, 0, w, h);
  const im = x.getImageData(0, 0, w, h), d = im.data, a = new Float32Array(w * h);
  for (let i = 0; i < a.length; i++) a[i] = rnd();
  for (let p = 0; p < soft; p++) for (let y = 0; y < h; y++) for (let i = 0; i < w; i++) a[y * w + i] = (a[y * w + i] * 2 + a[y * w + (i + 1) % w] + a[((y + 1) % h) * w + i]) / 4;
  for (let i = 0; i < a.length; i++) d[i * 4] = d[i * 4 + 1] = d[i * 4 + 2] = 128 + (a[i] - 0.5) * 200;
  x.putImageData(im, 0, 0);
}, { repeat, data: true });

/* ---------- materials */
const cache = new Map();
export function mat(color, o = {}) {
  const k = color + JSON.stringify({ ...o, map: o.map?.uuid, bumpMap: o.bumpMap?.uuid });
  if (cache.has(k)) return cache.get(k);
  const { rough = 0.7, metal = 0, glow, ...rest } = o;
  const m = new THREE.MeshStandardMaterial({ color, roughness: rough, metalness: metal, ...rest });
  if (glow) { m.emissive = new THREE.Color(glow); m.emissiveIntensity = o.emissiveIntensity ?? 1; }
  cache.set(k, m);
  return m;
}
export const own = (m) => m.clone(); // for things that change colour on their own
export const M = {
  brass: () => mat(C.brass, { rough: 0.32, metal: 0.95 }),
  steel: () => mat(C.steel, { rough: 0.38, metal: 0.9 }),
  iron: () => mat(C.iron, { rough: 0.55, metal: 0.8 }),
  bone: () => mat(C.bone, { rough: 0.55 }),
  black: () => mat(C.black, { rough: 0.5 }),
  rubber: () => mat(C.rubber, { rough: 0.95 }),
  glass: () => mat('#ffffff', { rough: 0.05, metal: 0, transparent: true, opacity: 0.16, depthWrite: false }),
};

/* ---------- geometry */
const geo = new Map();
const g = (k, f) => { if (!geo.has(k)) geo.set(k, f()); return geo.get(k); };
const asMat = (m) => (typeof m === 'string' ? mat(m) : m);
export function mesh(geometry, m, x = 0, y = 0, z = 0) {
  const o = new THREE.Mesh(geometry, asMat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; return o;
}
export const box = (w, h, d, m, x, y, z, r = 0.012) => mesh(r > 0
  ? g(`r${w},${h},${d},${r}`, () => new RoundedBoxGeometry(w, h, d, 2, Math.min(r, w / 2.01, h / 2.01, d / 2.01)))
  : g(`b${w},${h},${d}`, () => new THREE.BoxGeometry(w, h, d)), m, x, y, z);
export const cyl = (r1, r2, h, m, x, y, z, seg = 24) => mesh(g(`c${r1},${r2},${h},${seg}`, () => new THREE.CylinderGeometry(r1, r2, h, seg)), m, x, y, z);
export const ball = (r, m, x, y, z, seg = 20) => mesh(g(`s${r},${seg}`, () => new THREE.SphereGeometry(r, seg, Math.ceil(seg * 0.7))), m, x, y, z);
export const torus = (r, t, m, x, y, z, arc = Math.PI * 2) => mesh(g(`t${r},${t},${arc}`, () => new THREE.TorusGeometry(r, t, 12, 40, arc)), m, x, y, z);
export const plane = (w, h, m, x, y, z) => mesh(g(`p${w},${h}`, () => new THREE.PlaneGeometry(w, h)), m, x, y, z);
export const capsule = (r, l, m, x, y, z) => mesh(g(`k${r},${l}`, () => new THREE.CapsuleGeometry(r, l, 6, 18)), m, x, y, z);
export const rot = (o, x = 0, y = 0, z = 0) => { o.rotation.set(x, y, z); return o; };
export const group = (...kids) => { const o = new THREE.Group(); kids.flat().forEach((k) => k && o.add(k)); return o; };
export const at = (o, x, y, z, ry = 0) => { o.position.set(x, y, z); o.rotation.y = ry; return o; };
export const lathe = (pts, m, x, y, z, seg = 32) => mesh(new THREE.LatheGeometry(pts.map((p) => new THREE.Vector2(...p)), seg), m, x, y, z);

// A flat printed surface: draw(ctx, w, h) in a canvas scaled to the given size in metres.
export function print(w, h, draw, x, y, z, { ppm = 700, rough = 0.75, glow, metal = 0, transparent } = {}) {
  const t = tex(Math.round(w * ppm), Math.round(h * ppm), draw);
  const m = new THREE.MeshStandardMaterial({ map: t, roughness: rough, metalness: metal, transparent: !!transparent });
  if (glow) { m.emissive = new THREE.Color('#fff'); m.emissiveMap = t; m.emissiveIntensity = glow; }
  const o = plane(w, h, m, x, y, z); o.castShadow = false; return o;
}
export const FONT = { sign: '"Archivo"', h1: '"Reenie Beanie"', h2: '"Covered By Your Grace"', h3: '"Nanum Pen Script"', crt: '"VT323"' };
export function type(x, text, px, py, size, { font = FONT.sign, weight = 700, width = 100, color = '#161817', align = 'center', max, lead = 1.1, track = 0 } = {}) {
  x.fillStyle = color; x.textAlign = align; x.textBaseline = 'middle';
  const set = (s) => { x.font = `${weight} ${s}px ${font}`; if ('fontStretch' in x) x.fontStretch = width >= 120 ? 'expanded' : width <= 80 ? 'condensed' : 'normal'; if ('letterSpacing' in x) x.letterSpacing = track * s + 'px'; };
  const lines = String(text).split('\n');
  set(size);
  if (max) { const w = Math.max(...lines.map((l) => x.measureText(l).width)); if (w > max) { size *= max / w; set(size); } }
  lines.forEach((l, i) => x.fillText(l, px, py + (i - (lines.length - 1) / 2) * size * lead));
  return size;
}

/* ---------- renderer and post */
const Grade = {
  uniforms: { tDiffuse: { value: null }, time: { value: 0 }, grain: { value: 0.035 }, vig: { value: 0.55 }, tint: { value: new THREE.Vector3(1, 1, 1) }, wash: { value: new THREE.Vector4(0, 0, 0, 0) }, warp: { value: 0 }, mono: { value: 0 }, off: { value: 0 } },
  vertexShader: 'varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
  fragmentShader: `uniform sampler2D tDiffuse; uniform float time,grain,vig,warp,mono,off; uniform vec3 tint; uniform vec4 wash; varying vec2 vUv;
  float h(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
  void main(){
    vec2 uv=vUv; vec2 c=uv-.5;
    uv += warp*vec2(sin(uv.y*9.+time*2.3),cos(uv.x*8.+time*1.9))*.012;
    if(off>0.){ float s=max(.0015,pow(1.-min(off*1.4,1.),3.)); uv.y=.5+c.y/s; if(abs(uv.y-.5)>.5){ gl_FragColor=vec4(0.,0.,0.,1.); return; } }
    float ca=dot(c,c)*.0035;
    vec3 col=vec3(texture2D(tDiffuse,uv+c*ca).r,texture2D(tDiffuse,uv).g,texture2D(tDiffuse,uv-c*ca).b);
    col=mix(col,vec3(dot(col,vec3(.3,.6,.1))),mono);
    col*=tint;
    col*=mix(1.,smoothstep(.95,.25,length(c*vec2(1.05,.95))),vig*.55);
    col+=(h(vUv*vec2(1.,1.)+fract(time))-.5)*grain;
    col=mix(col,wash.rgb,wash.a);
    if(off>0.) col+=off*(1.-off)*3.;
    gl_FragColor=vec4(col,1.);
  }`,
};

export function createGfx(el) {
  const renderer = new THREE.WebGLRenderer({ canvas: el, antialias: false, powerPreference: 'high-performance' });
  renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFShadowMap; renderer.shadowMap.autoUpdate = false;
  renderer.toneMapping = THREE.NeutralToneMapping; renderer.toneMappingExposure = 1.0;
  const scene = new THREE.Scene(); scene.background = new THREE.Color('#0b0d0c');
  const camera = new THREE.PerspectiveCamera(70, 1, 0.03, 80); camera.rotation.order = 'YXZ';
  scene.add(camera);
  const target = new THREE.WebGLRenderTarget(4, 4, { type: THREE.HalfFloatType, samples: 4 });
  const composer = new EffectComposer(renderer, target);
  composer.addPass(new RenderPass(scene, camera));
  const bloom = new UnrealBloomPass(new THREE.Vector2(4, 4), 0.28, 0.7, 0.92); composer.addPass(bloom);
  composer.addPass(new OutputPass());
  const grade = new ShaderPass(Grade); composer.addPass(grade);
  const G = { renderer, scene, camera, composer, bloom, grade: grade.uniforms, quality: 1, THREE };
  G.resize = () => {
    const w = innerWidth || 1280, h = innerHeight || 720, dpr = Math.min(devicePixelRatio || 1, G.quality >= 1 ? 1.75 : 1) * (G.quality < 0.5 ? 0.75 : 1);
    renderer.setPixelRatio(dpr); renderer.setSize(w, h, false); composer.setPixelRatio(dpr); composer.setSize(w, h);
    camera.aspect = w / h; camera.fov = G.fov ?? (w < h ? 88 : 70); camera.updateProjectionMatrix();
  };
  // Light the metal with the room itself, so the pink gets into everything.
  G.bakeEnvironment = (hide = []) => {
    const pm = new THREE.PMREMGenerator(renderer);
    hide.forEach((o) => (o.visible = false));
    const rt = pm.fromScene(scene, 0.02, 0.1, 40, { position: new THREE.Vector3(0, 1.6, 0) });
    hide.forEach((o) => (o.visible = true));
    scene.environment = rt.texture; pm.dispose();
  };
  addEventListener('resize', G.resize); G.resize();
  return G;
}
