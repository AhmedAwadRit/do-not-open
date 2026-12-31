shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// The way through the fifth cup: a tunnel of tea with a skin of colours on it, and the rings that cups leave.
uniform sampler2D cloud : filter_linear_mipmap, repeat_enable;
uniform float speed = 1.0;
varying vec2 q;
void vertex() { q = UV; }
vec3 film(float x) { return 0.5 + 0.5 * cos(6.2832 * (x + vec3(0.02, 0.36, 0.68))); }
float ring(vec2 p, vec2 at, float r, float w) { float d = abs(length(p - at) - r); return smoothstep(w, w * 0.25, d); }
void fragment() {
	float t = TIME * speed; vec2 u = vec2(q.x / 6.2832 * 3.0, q.y * 0.45 - t * 0.30); float n = texture(cloud, u * vec2(0.34, 0.30)).r, m = texture(cloud, u * vec2(0.9, 0.7) + n * 0.25 + vec2(0.0, -t * 0.05)).g, k = texture(cloud, u * 2.3 + m * 0.2).b;
	float h = n * 0.6 + m * 0.3 + k * 0.1; vec3 tea = mix(vec3(0.10, 0.026, 0.006), vec3(0.62, 0.24, 0.055), smoothstep(0.25, 0.8, h));
	float rg = 0.0; for (int i = 0; i < 3; i++) { vec2 c = u * vec2(2.0, 1.7) + float(i) * vec2(0.37, 0.61); vec2 id = floor(c); vec2 f = fract(c) - 0.5; float s = fract(sin(dot(id + float(i), vec2(12.9, 78.2))) * 4375.5); rg = max(rg, ring(f, vec2(s - 0.5, fract(s * 7.0) - 0.5) * 0.25, 0.20 + 0.10 * fract(s * 13.0), 0.022) * step(0.35, s) * smoothstep(0.15, 0.6, texture(cloud, c * 0.7).g + 0.2)); }
	tea = mix(tea, vec3(0.055, 0.012, 0.003), rg * 0.9);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.4); vec3 oil = film(h * 2.6 + fres * 1.3 - t * 0.08 + rg * 0.3);
	ALBEDO = tea; ROUGHNESS = 0.10 + 0.12 * k; SPECULAR = 0.8; METALLIC = 0.0;
	EMISSION = tea * 0.35 + oil * oil * (0.10 + 0.75 * fres) * smoothstep(0.30, 0.62, m) * 0.9 + oil * rg * 0.25;
	vec2 e = vec2(0.01, 0.0); float hx = texture(cloud, (u + e.xy) * vec2(0.9, 0.7) + n * 0.25).g - m, hy = texture(cloud, (u + e.yx) * vec2(0.9, 0.7) + n * 0.25).g - m; NORMAL_MAP = vec3(clamp(vec2(hx, hy) * 5.0 + 0.5, 0.0, 1.0), 1.0); NORMAL_MAP_DEPTH = 1.0;
}
