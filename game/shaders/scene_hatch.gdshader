shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// A flat square that looks like a shaft: the ray goes on behind it and finds a wall or the ground. Warm light comes from below.
uniform float k = 0.0; // how far the light has come up
uniform float deep = 1.3;
varying vec3 at;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { at = VERTEX; }
void fragment() {
	vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; vec3 d = normalize(at - eye); vec3 o = vec3(at.x, 0.0, at.z); vec2 b = vec2(0.27);
	vec2 t = abs((sign(d.xz) * b - o.xz) / max(abs(d.xz), vec2(1e-5)));
	float tg = deep / max(-d.y, 1e-4); float tw = min(t.x, t.y); float tt = min(tw, tg); vec3 p = o + d * tt; float down = clamp(-p.y / deep, 0.0, 1.0);
	vec3 c; float glow = 0.10 + 1.5 * pow(down, 1.15);
	if (tg < tw) { c = vec3(1.0, 0.70, 0.36) * (0.75 + 0.35 * n(p.xz * 14.0)); glow = 1.4; }
	else {
		bool side = t.x < t.y; vec2 w = side ? vec2(p.z, p.y) : vec2(p.x, p.y); float course = smoothstep(0.0, 0.10, abs(fract(w.y * 7.0) - 0.5) * 2.0); c = vec3(0.66, 0.50, 0.36) * (0.55 + 0.45 * course) * (0.70 + 0.5 * n(w * 22.0)) * (side ? 0.80 : 1.0);
		if (!side && d.z > 0.0) { // the ladder goes on down
			float stile = 1.0 - smoothstep(0.016, 0.021, abs(abs(p.x) - 0.19)); float rung = (1.0 - smoothstep(0.012, 0.017, abs(fract((p.y - 0.05) / 0.26) - 0.5) * 0.26)) * step(abs(p.x), 0.19);
			c = mix(c * (0.75 + 0.25 * smoothstep(0.02, 0.07, abs(abs(p.x) - 0.17))), vec3(0.95, 0.62, 0.30), max(stile, rung));
		}
		c *= mix(vec3(1.0, 0.84, 0.66), vec3(1.25, 0.74, 0.34), clamp(down * 1.8, 0.0, 1.0));
	}
	ALBEDO = c * glow * k;
}
