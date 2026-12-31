shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Planets and moons: lit by one far sun, with weather, craters and a thin line of air.
uniform sampler2D cloud : filter_linear_mipmap, repeat_enable;
uniform int kind = 0; // 0 a banded giant, 1 a moon, 2 a sea with clouds
uniform vec3 a : source_color = vec3(0.85, 0.62, 0.40);
uniform vec3 b : source_color = vec3(0.45, 0.24, 0.18);
uniform vec3 sun = vec3(0.7, 0.4, 0.5);
varying vec3 n0;
void vertex() { n0 = NORMAL; }
void fragment() {
	vec3 p = normalize(n0); vec2 u = vec2(atan(p.x, p.z) / 6.2832, p.y); vec3 c; float bump = 0.0; vec3 w = abs(p); w = pow(w, vec3(4.0)); w /= w.x + w.y + w.z;
	vec4 f = texture(cloud, p.yz * 0.55) * w.x + texture(cloud, p.xz * 0.55) * w.y + texture(cloud, p.xy * 0.55) * w.z; vec4 g = texture(cloud, p.yz * 1.9 + 0.3) * w.x + texture(cloud, p.xz * 1.9) * w.y + texture(cloud, p.xy * 1.9 + 0.6) * w.z;
	if (kind == 0) { float s = texture(cloud, vec2(u.x * 2.0 + TIME * 0.002, u.y * 1.2)).g - 0.5; float y = u.y + s * 0.07; float q = 0.5 + 0.5 * sin(y * 26.0 + 2.0 * sin(y * 7.0)); c = mix(b, a, q); c = mix(c, vec3(0.95, 0.88, 0.76), smoothstep(0.62, 0.8, texture(cloud, vec2(u.x * 5.0, y * 3.0)).b) * 0.35); float e = length((vec2(u.x - 0.10, (p.y + 0.30) * 0.30)) * vec2(1.0, 1.0)); c = mix(c, vec3(0.62, 0.18, 0.09), smoothstep(0.050, 0.030, e)); }
	else if (kind == 1) { bump = (f.g - 0.5) * 0.9 + (g.g - 0.5) * 0.6; c = mix(a, b, smoothstep(0.42, 0.60, f.r)) * (0.75 + 0.5 * g.g); }
	else { float l = smoothstep(0.52, 0.56, f.g); c = mix(b, a, l); c = mix(c, vec3(0.92), smoothstep(0.50, 0.68, g.r * 0.6 + f.b * 0.4) * 0.9); }
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 vw = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float l = dot(nw, normalize(sun)); float d = smoothstep(-0.06, 0.55, l + bump * 0.35 * (1.0 - l)); float rim = pow(1.0 - clamp(dot(nw, vw), 0.0, 1.0), 4.0);
	ALBEDO = c * (d * 1.5 + 0.006) + (kind == 1 ? vec3(0.0) : mix(a, vec3(0.6, 0.7, 1.0), 0.6) * rim * smoothstep(-0.15, 0.4, l) * 0.9);
}
