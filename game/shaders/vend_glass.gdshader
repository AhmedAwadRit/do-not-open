shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_schlick_ggx, shadows_disabled;
// A pane with hands on it. Red: grease. Green: dust, and the arcs of a cloth. You see them best when light comes in low.
uniform sampler2D marks : hint_default_black, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 inside : source_color = vec3(0.80, 0.90, 1.0);
uniform float glow = 0.3; // how much of the light inside the marks catch

void fragment() {
	vec2 m = texture(marks, UV).rg;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = vec3(0.17, 0.19, 0.20);
	ROUGHNESS = clamp(0.045 + m.r * 0.34 + m.g * 0.22, 0.0, 1.0);
	SPECULAR = 0.45;
	ALPHA = clamp(0.012 + m.r * 0.085 + m.g * 0.060 + f * 0.22, 0.0, 1.0);
	EMISSION = inside * glow * (m.r * 0.10 + m.g * 0.12) * (1.0 + 2.0 * f);
}
