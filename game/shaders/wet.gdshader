shader_type spatial;
// The inside of a mouth. kind 0 = gums, 1 = palate, cheeks and throat, 2 = tongue. No picture: everything is made of the pore sheet at different sizes.
render_mode specular_disabled, cull_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D pore_map : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D vein_map : filter_linear_mipmap_anisotropic, repeat_enable; // the vessels of the eye serve here too
uniform int kind = 0; uniform float dim : hint_range(0.0, 1.0) = 1.0; uniform vec3 tint : source_color = vec3(1.0);
varying vec4 cu; varying vec3 v_round; varying vec4 v_k;
void vertex() { cu = CUSTOM0; }
void fragment() {
	vec3 n0 = normalize(NORMAL) * (FRONT_FACING ? 1.0 : -1.0); mat3 f = frame_of(n0, VERTEX, UV); vec3 c, n; float ro = 0.4, ao = 1.0, wet = 1.0; vec4 a = texture(pore_map, UV * 0.55), b = texture(pore_map, UV * 0.13 + 0.37); vec4 v = texture(vein_map, UV * 0.10 + vec2(0.31, 0.12));
	if (kind == 0) { // firm and stippled near the teeth, loose and red further off
		float firm = cu.x * (1.0 - cu.y); c = mix(vec3(0.42, 0.115, 0.105), vec3(0.60, 0.265, 0.235), firm); c = mix(c, vec3(0.46, 0.095, 0.085), smoothstep(0.55, 1.0, cu.z) * 0.45 + (1.0 - smoothstep(0.0, 0.5, cu.x)) * 0.35); c *= 0.86 + 0.28 * b.b; c = mix(c, vec3(0.24, 0.02, 0.022), clamp(v.r * 1.3 + v.g * 0.5, 0.0, 0.8) * (1.0 - firm * 0.8)); n = bend(f, a.xy, 0.55 * firm + 0.15); n = bend(frame_of(n, VERTEX, UV), b.xy, 0.35); ro = 0.36; ao = cu.w; }
	else if (kind == 1) { c = mix(vec3(0.47, 0.155, 0.135), vec3(0.20, 0.022, 0.022), smoothstep(0.1, 0.75, cu.y)) * (0.84 + 0.3 * b.b); c = mix(c, vec3(0.20, 0.012, 0.015), clamp(v.r * 1.2 + v.g * 0.5, 0.0, 0.75)); n = bend(f, b.xy, 0.55); n = bend(frame_of(n, VERTEX, UV), a.xy, 0.25); ao = mix(1.0, 0.03, smoothstep(0.45, 1.0, cu.y)); ro = 0.34; }
	else { // the top is furred, the edges are smooth and red
		vec4 h = texture(pore_map, UV * 1.35); float fur = cu.x * cu.z; c = mix(vec3(0.44, 0.115, 0.105), vec3(0.56, 0.30, 0.255), fur * (0.45 + 0.5 * b.b)); c = mix(c, vec3(0.50, 0.075, 0.070), smoothstep(0.80, 0.93, texture(pore_map, UV * 0.31 + 0.2).b) * fur * 0.8); c *= mix(1.0, 0.62 + 0.6 * h.b, fur); n = bend(f, h.xy, 1.0 * fur + 0.1); n = bend(frame_of(n, VERTEX, UV), b.xy, 0.5); ao = mix(1.0, 0.12, cu.y); ro = 0.42; wet = 0.8; }
	ALBEDO = c * tint; NORMAL = n; ROUGHNESS = ro; SPECULAR = 0.0; AO = ao * dim; AO_LIGHT_AFFECT = 0.0; v_round = normalize(mix(n, n0, 0.55)); v_k = vec4(ro, ao * dim, wet, 0.0);
}
void light() {
	vec3 lc = LIGHT_COLOR * ATTENUATION * v_k.y; DIFFUSE_LIGHT += soft_light(dot(NORMAL, LIGHT), dot(v_round, LIGHT), vec3(0.50, 0.16, 0.13)) * lc / PI; SPECULAR_LIGHT += (0.5 * gloss(NORMAL, VIEW, LIGHT, v_k.x, 0.03) + v_k.z * gloss(v_round, VIEW, LIGHT, 0.17, 0.03)) * lc * SPECULAR_AMOUNT;
}
