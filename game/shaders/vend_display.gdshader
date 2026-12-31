shader_type spatial;
render_mode specular_schlick_ggx;
// Eight cells of fourteen segments behind a brown window.
uniform int cells[8];
uniform vec3 colour : source_color = vec3(1.0, 0.42, 0.10);
uniform float power = 1.0;
const float N = 8.0;

float line(vec2 p, vec2 a, vec2 b, float w) { vec2 d = b - a; float h = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0); return length(p - a - d * h) - w; }

void fragment() {
	vec2 uv = vec2(UV.x * N, 1.0 - UV.y);
	float cell = floor(uv.x); vec2 p = vec2(fract(uv.x), uv.y);
	p = (p - 0.5) * vec2(1.0, 2.04); // a cell is 20.6 by 42 mm
	p.x -= p.y * 0.10;
	const float X = 0.27, Y = 0.62; float g = 0.055, w = 0.035;
	vec2 a[14] = { vec2(-X, Y), vec2(X, Y), vec2(X, 0.0), vec2(-X, -Y), vec2(-X, 0.0), vec2(-X, Y), vec2(-X, 0.0), vec2(0.0, 0.0), vec2(-X, Y), vec2(0.0, Y), vec2(X, Y), vec2(X, -Y), vec2(0.0, 0.0), vec2(-X, -Y) };
	vec2 b[14] = { vec2(X, Y), vec2(X, 0.0), vec2(X, -Y), vec2(X, -Y), vec2(-X, -Y), vec2(-X, 0.0), vec2(0.0, 0.0), vec2(X, 0.0), vec2(0.0, 0.0), vec2(0.0, 0.0), vec2(0.0, 0.0), vec2(0.0, 0.0), vec2(0.0, -Y), vec2(0.0, 0.0) };
	int bits = cells[int(clamp(cell, 0.0, 7.0))];
	float on = 0.0, off = 0.0, halo = 0.0, aa = max(fwidth(uv.x), fwidth(uv.y) * 2.04) * 0.8; // from the whole window: inside a cell it jumps at every border
	for (int i = 0; i < 14; i++) {
		vec2 d = normalize(b[i] - a[i]) * g; float s = line(p, a[i] + d, b[i] - d, (i > 7 && i != 9 && i != 12) ? w * 0.8 : w);
		float k = 1.0 - smoothstep(-aa, aa, s);
		if ((bits & (1 << i)) != 0) { on = max(on, k); halo = max(halo, exp(-max(s, 0.0) * 13.0)); } else off = max(off, k);
	}
	ALBEDO = vec3(0.016, 0.009, 0.006) + colour * off * 0.012;
	ROUGHNESS = 0.26;
	SPECULAR = 0.22;
	EMISSION = (mix(colour, vec3(1.0, 0.75, 0.45), 0.35 * on) * on * 3.2 + colour * halo * 0.22) * power;
}
