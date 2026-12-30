shader_type spatial;
// The skin of the giant face: a painted sheet, pores, lips that are wet towards the inside, and folds that come with the smile.
render_mode specular_disabled, cull_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic, repeat_disable; // alpha = roughness
uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, repeat_disable; // xy skin at rest
uniform sampler2D fold_map : filter_linear_mipmap_anisotropic, repeat_disable; // xy folds of the smile, z their depth
uniform sampler2D pore_map : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec3 tint : source_color = vec3(1.0); uniform float smile = 0.0; uniform float pores = 0.55; uniform float dim : hint_range(0.0, 1.0) = 1.0; uniform float spit = 1.0;
varying vec4 cu; varying vec3 v_round; varying vec4 v_k;
void vertex() { cu = CUSTOM0; }
void fragment() {
	vec3 n0 = normalize(NORMAL) * (FRONT_FACING ? 1.0 : -1.0); float inner = cu.z, lip = cu.w; vec4 c = texture(col_map, UV), k = mix(texture(pore_map, UV2), texture(pore_map, mat2(vec2(0.81, 0.59), vec2(-0.59, 0.81)) * UV2 * 0.53), 0.45); vec3 fo = texture(fold_map, UV).xyz; float s = clamp(smile, 0.0, 1.3) * (1.0 - inner);
	vec3 n = bend(frame_of(n0, VERTEX, UV), mix(texture(nrm_map, UV).xy, vec2(0.5), inner), 1.0); n = bend(frame_of(n, VERTEX, UV), fo.xy, s); n = bend(frame_of(n, VERTEX, UV2), k.xy, pores * cu.x + 0.10); vec4 b = texture(pore_map, UV2 * 0.17);
	vec3 raw = vec3(0.45, 0.130, 0.115) * (0.8 + 0.35 * b.b); ALBEDO = mix(c.rgb * tint * mix(1.0, 0.82 + 0.20 * k.a, cu.x) * mix(vec3(1.0), vec3(0.72, 0.56, 0.52), (1.0 - fo.z) * s), raw, inner); NORMAL = n; float w = max(inner, lip * 0.55 * spit); ROUGHNESS = mix(c.a, 0.32, w); SPECULAR = 0.0;
	v_round = n0; v_k = vec4(ROUGHNESS, mix(mix(1.0, k.a, 0.8 * cu.x) * mix(1.0, fo.z, s), dim, inner), w, lip); AO = v_k.y; AO_LIGHT_AFFECT = 0.0;
}
void light() {
	vec3 lc = LIGHT_COLOR * ATTENUATION; float r = v_k.x; float d = mix(1.0, v_k.y, step(0.6, v_k.z)); DIFFUSE_LIGHT += soft_light(dot(NORMAL, LIGHT), dot(v_round, LIGHT), vec3(0.40, 0.16, 0.11)) * d * lc / PI; DIFFUSE_LIGHT += vec3(0.45, 0.07, 0.04) * (0.25 + 0.6 * v_k.w) * pow(clamp(dot(VIEW, -normalize(LIGHT + v_round * 0.45)), 0.0, 1.0), 3.0) * lc / PI;
	SPECULAR_LIGHT += (v_k.y * (0.80 * gloss(NORMAL, VIEW, LIGHT, r, 0.028) + 0.25 * gloss(NORMAL, VIEW, LIGHT, r * 0.6, 0.028)) + v_k.z * d * gloss(normalize(mix(NORMAL, v_round, 0.35)), VIEW, LIGHT, 0.16, 0.03)) * lc * SPECULAR_AMOUNT;
}
