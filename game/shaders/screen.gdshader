shader_type spatial;
render_mode unshaded, shadows_disabled;
// The big monitor: whatever is on the feed, squeezed into a handful of greens.
uniform sampler2D feed : source_color, filter_nearest;
uniform float power = 1.0;
uniform float snow = 0.0;
uniform float roll = 0.0;
uniform float gain = 1.0;
uniform vec2 grid = vec2(320.0, 204.0);
uniform vec3 lo : source_color = vec3(0.012, 0.045, 0.024);
uniform vec3 hi : source_color = vec3(0.42, 0.95, 0.52);
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y); uv = vec2(UV.x, UV.y);
	vec2 c = uv - 0.5;
	float r2 = dot(c, c); uv = 0.5 + c * (1.0 + 0.10 * r2);
	uv.y = fract(uv.y + roll);
	uv.x += 0.004 * snow * sin(uv.y * 90.0 + TIME * 40.0);
	vec2 px = floor(uv * grid), q = (px + 0.5) / grid;
	float v = dot(texture(feed, q).rgb, vec3(0.30, 0.59, 0.11));
	float n = h(px + floor(TIME * 24.0));
	v = mix(v, n, clamp(snow, 0.0, 1.0));
	v += (n - 0.5) * 0.045;
	float bayer = mod(px.x + mod(px.y, 2.0) * 2.0, 4.0) / 4.0 - 0.375;
	v = clamp(floor(v * 7.0 + bayer * 0.8 + 0.5) / 7.0, 0.0, 1.0);
	vec3 col = mix(lo, hi, v) * (0.35 + 0.9 * v);
	float line = 0.80 + 0.20 * step(0.35, fract(uv.y * grid.y));
	float vig = 1.0 - 1.1 * r2;
	float edge = step(0.0, uv.x) * step(uv.x, 1.0);
	col *= line * vig * edge * gain;
	float sq = smoothstep(0.0, 0.02, power - abs(c.y) * 2.0 * step(power, 0.999));
	col = mix(vec3(0.004, 0.007, 0.006), col, step(0.001, power) * sq);
	float glare = smoothstep(0.55, 0.0, length(c - vec2(-0.28, 0.30))) * 0.012;
	ALBEDO = col * 1.25 + glare;
}
