shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Flames on an upright card: noise that rises, narrow at the top, torn at the edges. seed makes each card its own.
uniform sampler2D cloud : filter_linear_mipmap, repeat_enable;
uniform float seed = 0.0;
uniform float bright = 1.0;
void fragment() {
	vec2 u = vec2(UV.x, 1.0 - UV.y); float t = TIME * 0.62 + seed * 3.7;
	float n = texture(cloud, vec2(u.x * 0.34 + seed, u.y * 0.30 - t * 0.55)).r * 0.6 + texture(cloud, vec2(u.x * 0.85 - seed, u.y * 0.62 - t)).g * 0.4;
	float sway = (texture(cloud, vec2(seed * 0.7, u.y * 0.22 - t * 0.4)).b - 0.5) * 0.55 * u.y; float x = abs(u.x - 0.5 + sway) * 2.0;
	float tongue = 0.62 + 0.38 * sin(u.x * 17.0 + seed * 9.0 + t * 1.3); float top = mix(0.98, 0.45, x) * mix(0.55, 1.0, tongue);
	float body = (1.0 - smoothstep(0.25, 0.95, x)) * smoothstep(top, top * 0.55, u.y) * smoothstep(0.0, 0.07, u.y); float f = smoothstep(0.16, 0.86, body * (0.42 + n * 1.20));
	vec3 c = mix(vec3(0.75, 0.07, 0.005), vec3(1.0, 0.27, 0.025), smoothstep(0.05, 0.60, f)); c = mix(c, vec3(1.0, 0.50, 0.10), smoothstep(0.60, 1.0, f) * (1.0 - u.y * 0.7));
	ALBEDO = c * f * bright; ALPHA = f;
}
