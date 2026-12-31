shader_type spatial;
render_mode specular_schlick_ggx;
// The big monitor: a green tube behind thick glass. The picture is a camera signal: soft sideways, ruled into lines, slow to fade.
uniform sampler2D feed : source_color, filter_linear, repeat_disable;
uniform float power = 1.0;
uniform float snow = 0.0;
uniform float roll = 0.0;
uniform float gain = 1.0;
uniform float swim = 0.0; // the picture has not been set: it leans and drifts
uniform float lines = 312.0;
uniform float hiss = 0.035;
uniform vec2 grid = vec2(640.0, 408.0);
uniform vec3 phosphor : source_color = vec3(0.36, 1.0, 0.50);
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float lum(vec2 uv) { return dot(texture(feed, uv).rgb, vec3(0.30, 0.59, 0.11)); }
float signal(vec2 uv) { // limited bandwidth, with the small echo a long cable adds
	vec2 dx = vec2(1.0 / grid.x, 0.0);
	return 0.46 * lum(uv) + 0.27 * (lum(uv - dx) + lum(uv + dx)) + 0.06 * (lum(uv - dx * 2.2) + lum(uv + dx * 2.2)) - 0.06 * (lum(uv - dx * 4.5) + lum(uv + dx * 4.5));
}
void fragment() {
	vec2 c = UV - 0.5; float r2 = dot(c, c); vec2 uv = 0.5 + c * (1.0 + 0.09 * r2);
	float t = TIME; float line = floor(uv.y * lines);
	uv.y = fract(uv.y + roll);
	uv = mix(uv, vec2(uv.x + (uv.y - 0.5) * 0.035 + 0.009 * sin(uv.y * 11.0 + t * 1.7) + 0.004 * sin(uv.y * 31.0 - t * 2.3), 0.5 + (uv.y - 0.5) * 1.05), swim);
	uv.x += (h(vec2(line, floor(t * 25.0))) - 0.5) * (0.0008 + 0.012 * snow) + 0.0006 * sin(uv.y * 9.0 + t * 1.3);
	float py = uv.y * lines, near = (floor(py) + 0.5) / lines; float soft = clamp(fwidth(py) * 1.4 - 0.35, 0.0, 1.0);
	float v = signal(vec2(uv.x, mix(near, uv.y, soft)));
	float n = h(vec2(floor(uv.x * grid.x * 0.6), line) + floor(t * 25.0) * vec2(0.37, 0.71)) - 0.5;
	v = mix(v, clamp(0.45 + n * 1.3, 0.0, 1.0), clamp(snow, 0.0, 1.0)); v += n * hiss * (1.0 - 0.5 * v);
	v *= 1.0 + 0.035 * sin((uv.y + t * 0.11) * 6.283); // mains hum, drifting
	v = clamp(v, 0.0, 1.2);
	float f = abs(fract(py) - 0.5) * 2.0; float beam = mix(exp(-f * f * mix(3.0, 1.1, clamp(v, 0.0, 1.0))), 0.72, soft); // bright lines grow fat and close the gaps
	float halo = 0.0; for (int i = 0; i < 8; i++) { float a = float(i) * 0.785 + 0.3; halo += lum(uv + vec2(cos(a), sin(a) * 1.55) * (i % 2 == 0 ? 0.012 : 0.03)); } halo *= 0.125;
	float inside = smoothstep(0.0, 0.006, uv.x) * smoothstep(1.0, 0.994, uv.x) * smoothstep(0.0, 0.008, UV.y) * smoothstep(1.0, 0.992, UV.y);
	float e = (pow(v, 1.25) * beam * 1.35 + 0.012) * (1.0 - 1.0 * r2) + halo * 0.07;
	vec3 col = mix(phosphor, vec3(0.80, 1.0, 0.86), clamp(v * v * 0.55, 0.0, 0.6)) * e * inside;
	float on = step(0.001, power) * smoothstep(0.0, 0.02, power - abs(c.y) * 2.0 * step(power, 0.999));
	EMISSION = col * gain * on * 1.55; ALBEDO = vec3(0.020, 0.026, 0.023); ROUGHNESS = 0.14; SPECULAR = 0.22; METALLIC = 0.0;
}
