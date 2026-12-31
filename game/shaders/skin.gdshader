shader_type spatial;
// Skin of hands and faces: a painted sheet, real-size pores over it, light that travels under the surface, two layers of shine.
render_mode specular_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable; // alpha = roughness
uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pore_map : filter_linear_mipmap_anisotropic, repeat_enable; // normal, height, cavity: 12 mm of skin
uniform vec3 tint : source_color = vec3(1.0); uniform float bump = 1.0; uniform float pores = 0.5; uniform float thin = 0.35; // how much light comes through: fingers, lips, ears
uniform vec3 blood : source_color = vec3(0.75, 0.24, 0.16); uniform float damp = 0.0; // sweat
varying vec2 cu; varying vec3 v_round; varying vec4 v_k;
void vertex() { cu = CUSTOM0.xy; } // how much of the pores show, nail
void fragment() {
	vec3 n0 = normalize(NORMAL); vec4 c = texture(col_map, UV), k = mix(texture(pore_map, UV2), texture(pore_map, mat2(vec2(0.81, 0.59), vec2(-0.59, 0.81)) * UV2 * 0.53), 0.45); float nail = smoothstep(0.4, 0.7, cu.y);
	vec3 n = bend(frame_of(n0, VERTEX, UV), texture(nrm_map, UV).xy, bump); n = bend(frame_of(n, VERTEX, UV2), k.xy, pores * cu.x);
	ALBEDO = c.rgb * tint * mix(1.0, 0.86 + 0.16 * k.a, cu.x); NORMAL = n; ROUGHNESS = c.a; SPECULAR = 0.0; AO = mix(1.0, k.a, 0.35 * cu.x); AO_LIGHT_AFFECT = 0.0; v_round = n0; v_k = vec4(c.a, mix(1.0, k.a, 0.8 * cu.x), nail, 0.0);
}
void light() {
	vec3 lc = LIGHT_COLOR * ATTENUATION; float r = v_k.x; vec3 w = blood * blood * 0.62;
	DIFFUSE_LIGHT += soft_light(dot(NORMAL, LIGHT), dot(v_round, LIGHT), w) * lc / PI; DIFFUSE_LIGHT += blood * vec3(0.8, 0.35, 0.25) * thin * pow(clamp(dot(VIEW, -normalize(LIGHT + v_round * 0.45)), 0.0, 1.0), 3.0) * lc / PI;
	SPECULAR_LIGHT += v_k.y * (0.85 * gloss(NORMAL, VIEW, LIGHT, r, 0.028) + 0.22 * gloss(NORMAL, VIEW, LIGHT, r * 0.6, 0.028)) * lc * SPECULAR_AMOUNT + (v_k.z * 0.5 + damp * 0.6) * gloss(normalize(mix(NORMAL, v_round, 0.5)), VIEW, LIGHT, 0.22, 0.04) * lc * SPECULAR_AMOUNT;
}
