shader_type spatial;
render_mode depth_draw_never, cull_disabled;
// Red paint from a flat brush, one ribbon for every stroke. UV.x: -1..1 across the brush, UV.y: metres along the stroke; UV2.x: when the brush comes by (0..1);
// COLOR.r: length of the stroke times 3, COLOR.g: a number of its own, COLOR.b: 1 for paint that runs down
uniform float k = 0.0;   // how much of the line is written
uniform float run = 0.0; // how far the paint has run
uniform vec3 red : source_color = vec3(0.60, 0.012, 0.018);
float h1(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); float n = i.x + i.y * 57.0; return mix(mix(h1(n), h1(n + 1.0), f.x), mix(h1(n + 57.0), h1(n + 58.0), f.x), f.y); }
// x: how thick the paint lies, y: how much of the board it covers
vec2 paint(vec2 q, float len, float own) {
	float hair = 0.6 * vn(vec2(q.x * 7.0 + own * 311.0, q.y * 16.0)) + 0.4 * vn(vec2(q.x * 17.0 + own * 173.0, q.y * 34.0 + 9.0));
	float side = own * 90.0 + (q.x > 0.0 ? 40.0 : 0.0);
	float edge = 1.0 - abs(q.x) - 0.16 * vn(vec2(side, q.y * 150.0)) - 0.10 * vn(vec2(side + 7.0, q.y * 620.0));
	float a = smoothstep(0.02, 0.14, edge);
	a *= smoothstep(0.0, 0.0016, q.y + 0.0050 - 0.0034 * hair - 0.0022 * q.x * q.x);         // set down
	a *= smoothstep(0.0, 0.0018, len + 0.0052 - q.y - 0.0072 * hair - 0.0012 * q.x * q.x);   // and lifted: every hair leaves at its own place
	float dry = 0.05 + 0.40 * smoothstep(0.45, 1.05, q.y / len) * (0.55 + 0.45 * own); a *= smoothstep(dry - 0.13, dry + 0.05, hair);
	float t = a * (0.42 + 0.58 * hair) + 0.40 * a * smoothstep(0.34, 0.10, edge);            // the brush pushes the paint to its sides
	return vec2(t, a);
}
vec2 drop(vec2 q, float len) { float x = q.x * 0.0030; float tip = len * run; float d = max(abs(x) - mix(0.0014, 0.0009, clamp(q.y / max(tip, 0.001), 0.0, 1.0)), q.y - tip); d = min(d, length(vec2(x, q.y - tip)) - 0.0021); float a = smoothstep(0.0003, -0.0003, d) * step(0.02, run); return vec2(a * (0.7 + 0.5 * smoothstep(0.0, -0.0018, d)), a); }
vec2 at(vec2 q, vec4 c) { return c.b > 0.5 ? drop(q, c.r / 3.0) : paint(q, c.r / 3.0, c.g); }
void fragment() {
	if (UV2.x > k) discard;
	vec2 p = at(UV, COLOR); if (p.y < 0.01) discard;
	float dx = at(UV + vec2(0.05, 0.0), COLOR).x - p.x; float dy = at(UV + vec2(0.0, 0.0005), COLOR).x - p.x;
	NORMAL = normalize(NORMAL - TANGENT * dx * 1.5 - BINORMAL * dy * 0.7);
	ALBEDO = red * mix(1.25, 0.72, clamp(p.x, 0.0, 1.0)); ROUGHNESS = mix(0.45, 0.20, clamp(p.x, 0.0, 1.0)); SPECULAR = 0.5; ALPHA = p.y * mix(0.74, 1.0, smoothstep(0.30, 0.62, p.x));
}
