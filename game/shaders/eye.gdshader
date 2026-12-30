shader_type spatial;
// An eyeball. It looks where `look` points (in the ball's own space).
render_mode specular_schlick_ggx;
uniform vec3 look = vec3(0.0, 1.0, 0.0);
uniform float pupil = 0.34;
uniform vec3 iris_a : source_color = vec3(0.36, 0.42, 0.20);
uniform vec3 iris_b : source_color = vec3(0.10, 0.15, 0.07);
varying vec3 o;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = normalize(VERTEX); }
void fragment() {
	vec3 d = normalize(look), p = normalize(o);
	vec3 s = normalize(cross(d, abs(d.y) > 0.9 ? vec3(1, 0, 0) : vec3(0, 1, 0))), t = cross(d, s);
	float a = acos(clamp(dot(p, d), -1.0, 1.0)), th = atan(dot(p, t), dot(p, s));
	a = floor(a * 90.0) / 90.0; th = floor(th * 40.0) / 40.0;
	float r = a / 0.62;
	float v = smoothstep(0.62, 0.78, n(vec2(th * 5.0, a * 9.0)) * 0.6 + n(vec2(th * 14.0, a * 22.0)) * 0.4) * smoothstep(0.7, 2.4, a * 2.2);
	vec3 c = mix(vec3(0.62, 0.58, 0.50), vec3(0.48, 0.10, 0.08), v * 0.8);
	c = mix(c, vec3(0.40, 0.20, 0.16), smoothstep(1.2, 2.2, a) * 0.7);
	vec3 ir = mix(iris_a, iris_b, n(vec2(th * 9.0, r * 3.0)) * 0.8 + 0.4 * smoothstep(0.7, 1.0, r));
	c = mix(c, ir, step(r, 1.0)); c = mix(c, iris_b * 0.4, step(0.92, r) * step(r, 1.02)); c = mix(c, vec3(0.004), step(r, pupil));
	ALBEDO = c; ROUGHNESS = 0.06; SPECULAR = 0.7; EMISSION = c * 0.04;
}
