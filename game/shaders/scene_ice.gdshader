shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Ice on a pane, growing in from the rim: plates of crystal, each a fern with its own direction, needles at an angle to its spine.
uniform float k = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
// the plate this point belongs to: xy = the point in the plate's own directions, z = how far from its middle, w = its number
vec4 plate(vec2 p, float seed) {
	vec2 i = floor(p); float best = 9.0; vec4 o = vec4(0.0);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = i + vec2(float(x), float(y)); vec2 v = p - (c + vec2(h(c + seed), h(c + seed + 17.3))); float a = h(c + seed + 5.1) * 6.283;
		vec2 q = vec2(v.x * cos(a) + v.y * sin(a), v.y * cos(a) - v.x * sin(a)); float d = length(q * vec2(0.55, 1.5));
		if (d < best) { best = d; o = vec4(q, d, h(c + seed + 9.7)); }
	}
	return o;
}
float fern(vec2 b, float f, float sd) {
	float u = b.x; float w = abs(b.y); float sg = sign(b.y); float s = u - w * 0.62;
	float n1 = n(vec2(s * f, w * f * 0.10 + sg * 3.0 + sd)); float n2 = n(vec2(s * f * 2.7 + 5.0, w * f * 0.22 + sg * 7.0 + sd)); float n3 = n(vec2((u + w * 1.5) * f * 3.1, (w - u * 0.6) * f * 0.35));
	return clamp(0.95 * smoothstep(0.38, 0.92, n1) + 0.55 * smoothstep(0.45, 0.95, n2) + 0.30 * smoothstep(0.5, 0.95, n3) + 0.45 * exp(-w * 26.0) * (0.5 + 0.5 * n(vec2(u * 20.0, sd))), 0.0, 1.0);
}
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() {
	vec2 q = (SCREEN_UV - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0); float r = length(q * vec2(0.80, 1.15)) * 1.55; vec2 p = q * 4.2 + 0.35 * vec2(n(q * 3.0), n(q * 3.0 + 9.0));
	vec4 a = plate(p, 0.0); vec4 b = plate(p * 2.3 + 4.0, 31.0); float f1 = fern(a.xy, 34.0, a.w * 40.0); float f2 = fern(b.xy, 22.0, b.w * 40.0);
	float edge = 1.10 - 0.50 * k; float g1 = clamp((r + 0.34 * a.w - 0.34 * a.z - edge) * 3.2, 0.0, 1.0); float g2 = clamp((r + 0.22 * b.w - 0.24 * b.z - edge - 0.10) * 3.2, 0.0, 1.0);
	float body = max(smoothstep(0.0, 0.55, f1 + g1 * 1.1 - 1.0) * (0.12 + 0.60 * f1), smoothstep(0.0, 0.55, f2 + g2 * 1.2 - 1.0) * (0.16 + 0.60 * f2));
	float haze = smoothstep(edge - 0.12, edge + 0.75, r + 0.10 * n(q * 5.0)); float rim = smoothstep(edge + 0.05, edge + 0.62, r + 0.12 * n(q * 7.0)); float grain = 0.5 * n(q * 150.0) + 0.5 * n(q * 310.0);
	float lum = clamp(0.35 + 0.55 * f1 * g1 + 0.35 * f2 * g2 + 0.25 * rim + 0.2 * (grain - 0.5), 0.0, 1.0); vec3 col = mix(vec3(0.34, 0.46, 0.55), vec3(0.86, 0.94, 1.0), lum) * 0.8;
	ALBEDO = pow(col, vec3(2.2)); ALPHA = clamp(clamp(1.0 - (1.0 - body) * (1.0 - 0.55 * haze) + rim * (0.20 + 0.25 * f2 + 0.15 * f1), 0.0, 1.0) * (0.84 + 0.32 * grain), 0.0, 0.94) * min(1.0, k * 1.6);
}
