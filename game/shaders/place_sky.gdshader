shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// The sky behind windows and over the meadow. night 0: a clear morning, 1: a moonlit night, 2: space.
uniform sampler2D cloud : filter_linear_mipmap, repeat_enable;
uniform float night = 0.0;
// dome 1: a sphere round everything. It is drawn at the far end of what the camera can see (40 m), whatever its size, or it would be cut off there.
instance uniform float dome = 0.0;
void vertex() { vec4 p = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)); if (dome > 0.5) { p.z = p.w * 0.00001; } POSITION = p; }
float h31(vec3 p) { p = fract(p * vec3(127.1, 311.7, 74.7)); p += dot(p, p.yzx + 19.19); return fract((p.x + p.y) * p.z); }
void fragment() {
	vec3 d = normalize((INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz); d = normalize(d); float y = d.y; vec3 c;
	float a = atan(d.x, d.z) / 6.2832; // the seam lies behind the guard room
	if (night < 0.5) {
		c = mix(vec3(0.96, 0.80, 0.60), vec3(0.42, 0.63, 0.90), smoothstep(-0.02, 0.30, y)); c = mix(c, vec3(0.16, 0.36, 0.74), smoothstep(0.2, 0.9, y));
		vec2 u = d.xz / max(0.08, y + 0.10); float n = texture(cloud, u * 0.045 + TIME * 0.0006).r * 0.62 + texture(cloud, u * 0.14 + 0.3 + TIME * 0.001).g * 0.38; float m = smoothstep(0.50, 0.72, n) * smoothstep(0.0, 0.16, y);
		c = mix(c, mix(vec3(0.74, 0.76, 0.82), vec3(1.25, 1.12, 0.98), smoothstep(0.52, 0.80, n)), m * 0.85); float sun = max(0.0, dot(d, normalize(vec3(0.55, 0.42, -0.70)))); c += vec3(1.0, 0.75, 0.42) * (pow(sun, 6.0) * 0.22 + pow(sun, 60.0) * 0.5 + smoothstep(0.9994, 0.9998, sun) * 14.0); c *= 1.15;
	} else {
		float band = exp(-pow((dot(d, normalize(vec3(0.55, 0.75, 0.25))) - 0.05) / 0.20, 2.0)); vec2 u = vec2(a * 3.0, y * 1.5); float n = texture(cloud, u * 0.5).r, n2 = texture(cloud, u * 1.7 + 0.2).g;
		c = mix(vec3(0.010, 0.018, 0.052), vec3(0.003, 0.004, 0.012), smoothstep(0.0, 0.7, y)); if (night < 1.5) c += vec3(0.030, 0.030, 0.045) * exp(-max(y, 0.0) * 5.0);
		if (night > 1.5) { c += band * vec3(0.170, 0.145, 0.250) * smoothstep(0.30, 0.75, n) * mix(0.35, 1.2, n2); c += band * band * vec3(0.34, 0.15, 0.15) * smoothstep(0.55, 0.85, n * 0.6 + n2 * 0.5); c *= 1.0 - 0.75 * band * smoothstep(0.52, 0.70, texture(cloud, u * 0.9 + 0.61).b); c += vec3(0.02, 0.05, 0.07) * smoothstep(0.55, 0.9, texture(cloud, u * 0.35 + 0.8).g); }
		for (int i = 0; i < 2; i++) { vec3 q = d * (i == 0 ? 90.0 : 170.0); vec3 id = floor(q); float r = h31(id); if (r > (night > 1.5 ? 0.955 : 0.985)) { vec3 o = fract(q) - 0.5 - (vec3(h31(id + 3.1), h31(id + 7.7), h31(id + 1.3)) - 0.5) * 0.6; float s = fract(r * 913.0); c += mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.85, 0.65), fract(r * 77.0)) * exp(-dot(o, o) * 60.0) * s * s * 1.6 * (0.8 + 0.2 * sin(TIME * (1.0 + s * 3.0) + r * 900.0)); } }
	}
	ALBEDO = c;
}
