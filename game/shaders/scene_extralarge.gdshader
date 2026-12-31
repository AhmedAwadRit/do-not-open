shader_type spatial;
render_mode cull_disabled;
// A pizza. UV: the place on it, 1 = the rim, so that slices of the same one belong together; UV2.x: 1 where it was cut or bitten through; UV2.y: height above the box, metres
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { return vn(p) * 0.52 + vn(p * 2.1 + 5.3) * 0.28 + vn(p * 4.3 + 1.7) * 0.20; }
vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }
// the nearest slice of sausage: x: distance in its radii, y: which one
vec2 sausage(vec2 p) {
	vec2 best = vec2(9.0, 0.0);
	for (int i = 0; i < 17; i++) {
		float n = float(i); float a = i < 5 ? n * 1.2566 + 0.35 : (n - 5.0) * 0.5236 + 0.16; float r = i < 5 ? 0.33 : 0.665; a += 0.16 * sin(n * 4.1); r += 0.035 * sin(n * 2.7);
		vec2 d = p - r * vec2(cos(a), sin(a)); float w = atan(d.y, d.x); float s = length(d) / (0.098 + 0.007 * sin(n * 5.0) + 0.004 * sin(w * 3.0 + n * 2.0));
		if (s < best.x) best = vec2(s, n);
	}
	return best;
}
float high(vec2 p) {
	vec2 s = sausage(p); float r = length(p); float on = smoothstep(1.02, 0.94, s.x);
	float h = 0.55 * fbm(p * 13.0) + 0.10 * vn(p * 70.0) + on * (0.16 + 0.22 * smoothstep(0.55, 0.96, s.x));
	return mix(h, 0.9 * fbm(p * 8.0) + 0.16 * vn(p * 46.0), smoothstep(0.83, 0.88, r));
}
void fragment() {
	vec2 p = UV; float r = length(p); float big = fbm(p * 6.0 + 3.0); float small = fbm(p * 21.0); float h = high(p);
	vec3 cheese = mix(lin(vec3(0.86, 0.60, 0.24)), lin(vec3(0.95, 0.80, 0.50)), smoothstep(0.32, 0.66, small)); float rough = 0.36;
	cheese = mix(cheese, lin(vec3(0.62, 0.15, 0.05)), smoothstep(0.60, 0.74, big + 0.10 * small) * 0.80);                         // sauce looks through
	cheese = mix(cheese, lin(vec3(0.52, 0.27, 0.09)), smoothstep(0.62, 0.78, fbm(p * 10.0 + 11.0)) * 0.85);                       // browned blisters
	vec2 s = sausage(p); float on = smoothstep(1.03, 0.97, s.x); cheese *= 1.0 - 0.45 * smoothstep(1.35, 1.0, s.x) * (1.0 - on);
	vec3 meat = mix(lin(vec3(0.66, 0.17, 0.09)), lin(vec3(0.36, 0.06, 0.03)), smoothstep(0.62, 1.0, s.x + 0.25 * (small - 0.5))); meat = mix(meat, lin(vec3(0.80, 0.42, 0.30)), smoothstep(0.66, 0.80, vn(p * 62.0 + s.y)) * 0.6);
	vec3 c = mix(cheese, meat, on); rough = mix(rough, 0.30, on);
	float rim = smoothstep(0.80, 0.845, r + 0.05 * (small - 0.5)); c = mix(c, lin(vec3(0.50, 0.10, 0.03)), smoothstep(0.76, 0.82, r + 0.05 * (big - 0.5)) * (1.0 - rim) * 0.85);
	vec3 dough = mix(lin(vec3(0.84, 0.60, 0.32)), lin(vec3(0.60, 0.33, 0.12)), smoothstep(0.30, 0.68, big + 0.22 * (small - 0.5))); dough = mix(dough, lin(vec3(0.22, 0.11, 0.05)), smoothstep(0.66, 0.80, fbm(p * 15.0 + 31.0)) * 0.8); dough = mix(dough, lin(vec3(0.93, 0.86, 0.74)), smoothstep(0.60, 0.80, vn(p * 90.0)) * 0.22);
	c = mix(c, dough, rim); rough = mix(rough, 0.85, rim);
	vec3 crumb = mix(lin(vec3(0.93, 0.83, 0.62)), lin(vec3(0.80, 0.62, 0.38)), fbm(p * 60.0 + vec2(UV2.y * 900.0))); crumb = mix(crumb, c, smoothstep(0.0065, 0.0085, UV2.y) * (1.0 - rim)); crumb = mix(crumb, lin(vec3(0.62, 0.38, 0.17)), smoothstep(0.0022, 0.0006, UV2.y));
	c = mix(c, crumb, UV2.x); rough = mix(rough, 0.9, UV2.x);
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX); float dhx = dFdx(h); float dhy = dFdy(h); vec3 q = cross(dpy, NORMAL); vec3 w = cross(NORMAL, dpx); float det = dot(dpx, q);
	NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dhx * q + dhy * w) * 0.0032 * (1.0 - UV2.x));
	ALBEDO = c; ROUGHNESS = rough; SPECULAR = 0.45; AO = mix(0.75, 1.0, smoothstep(0.25, 0.6, h)); AO_LIGHT_AFFECT = 0.4;
}
