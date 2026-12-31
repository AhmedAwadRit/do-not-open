shader_type spatial;
// Teeth: enamel over yellow dentine, always wet. Light goes in and comes out softer; at the biting edge it goes right through and the dark behind shows.
render_mode specular_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic, repeat_disable; // alpha = how thin
uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, repeat_disable; // xy normal, z roughness
uniform float dim : hint_range(0.0, 1.0) = 1.0; // how much light gets past the lips
varying vec2 cu; varying vec3 v_round; varying vec3 v_k;
void vertex() { cu = CUSTOM0.xy; }
void fragment() {
	vec3 n0 = normalize(NORMAL); vec4 c = texture(col_map, UV), k = texture(nrm_map, UV); float face = clamp(dot(n0, VIEW), 0.0, 1.0); float thin = c.a * c.a; float root = smoothstep(0.24, 0.36, cu.y);
	ALBEDO = c.rgb * mix(vec3(1.0), vec3(0.52, 0.60, 0.68), thin * 0.55) * mix(0.45, 1.0, root) * mix(0.75, 1.0, face); NORMAL = bend(frame_of(n0, VERTEX, UV), k.xy, 0.8); ROUGHNESS = k.z; SPECULAR = 0.0; v_round = n0; v_k = vec3(k.z, cu.x * mix(0.5, 1.0, root) * dim, thin); AO = v_k.y; AO_LIGHT_AFFECT = 0.0;
}
void light() {
	vec3 lc = LIGHT_COLOR * ATTENUATION; DIFFUSE_LIGHT += soft_light(dot(NORMAL, LIGHT), dot(v_round, LIGHT), vec3(0.42, 0.33, 0.24)) * v_k.y * lc / PI; DIFFUSE_LIGHT += vec3(0.55, 0.42, 0.30) * v_k.z * pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), 2.0) * 0.5 * lc / PI;
	vec3 w = normalize(mix(NORMAL, v_round, 0.6)); SPECULAR_LIGHT += (gloss(w, VIEW, LIGHT, 0.13, 0.035) + 0.35 * gloss(NORMAL, VIEW, LIGHT, 0.22 + v_k.x * 0.8, 0.05)) * v_k.y * lc * SPECULAR_AMOUNT;
}
