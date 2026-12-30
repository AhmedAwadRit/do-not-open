shader_type spatial;
// The skin round the eye, its wet edge, and (with hair = 1) the lashes. The lids close by turning about the middle of the ball.
render_mode specular_disabled, cull_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable; // alpha = roughness
uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D white_map : filter_linear_mipmap_anisotropic, repeat_disable; uniform float red = 1.3;
uniform sampler2D pore_map : filter_linear_mipmap_anisotropic, repeat_enable; // normal, height, cavity: 12 mm of skin
uniform vec2 shut = vec2(0.0); uniform vec3 gaze = vec3(0.0, 0.0, 1.0); uniform vec3 tint : source_color = vec3(1.0); uniform float bump = 1.0; uniform float pores = 0.42; uniform float hair = 0.0; uniform float blood = 1.0; uniform float raw = 0.0; // raw = 1: the caruncle, flesh without skin
varying vec4 cu; varying vec3 v_round; varying vec3 v_wet; varying vec4 v_k;
void vertex() { cu = CUSTOM0; if (raw < 0.5) { VERTEX = lid_move(VERTEX, NORMAL, CUSTOM0, shut, gaze); NORMAL = lid_turn(NORMAL, CUSTOM0, shut); } }
void fragment() {
	vec3 n0 = normalize(NORMAL) * (FRONT_FACING ? 1.0 : -1.0); float wet = clamp(cu.w, 0.0, 1.0);
	if (hair > 0.5) { ALBEDO = mix(vec3(0.020, 0.012, 0.008), vec3(0.075, 0.042, 0.022), UV.x * UV.x) * tint; ROUGHNESS = 0.4; NORMAL = n0; v_round = n0; v_wet = n0; v_k = vec4(0.42, 1.0, 0.0, 1.0); }
	else if (raw > 0.5) { float g = texture(pore_map, UV * 2.3).b - 0.5; vec2 wu = vec2(0.5) + normalize(UV) * vec2(1.0, -1.0) * asin(min(length(UV), 0.999)) / 3.5; vec4 w = texture(white_map, wu); vec3 cw = mix(vec3(0.50, 0.465, 0.425), vec3(0.44, 0.16, 0.13), 0.80 * smoothstep(0.95, 1.75, asin(min(length(UV), 0.999)))); cw = mix(cw, vec3(0.36, 0.135, 0.165), clamp(w.g * red * 0.62, 0.0, 0.8)); cw = mix(cw, vec3(0.34, 0.016, 0.012), clamp(w.r * 1.05, 0.0, 0.97)); ALBEDO = mix(mix(cw, vec3(0.40, 0.125, 0.105) * (1.0 + 0.5 * g), smoothstep(0.12, 1.0, UV2.y)), vec3(0.42, 0.145, 0.115) * (1.0 + 0.5 * g), UV2.x); NORMAL = normalize(n0 + (VIEW_MATRIX * vec4(texture(pore_map, UV * 1.6).xy - 0.5, 0.0, 0.0)).xyz * 0.6 * UV2.y); ROUGHNESS = 0.35; v_round = n0; v_wet = NORMAL; v_k = vec4(0.4, 0.4, 0.55, 0.0); }
	else {
		vec4 c = texture(col_map, UV), k = mix(texture(pore_map, UV2), texture(pore_map, mat2(vec2(0.81, 0.59), vec2(-0.59, 0.81)) * UV2 * 1.63), 0.45); float dry = 1.0 - wet; vec3 n = bend(frame_of(n0, VERTEX, UV), texture(nrm_map, UV).xy, bump); vec3 np = bend(frame_of(n, VERTEX, UV2), k.xy, pores * dry);
		float thin = 1.0 - smoothstep(0.0, 1.0, dry); ALBEDO = c.rgb * tint * mix(1.0, 0.84 + 0.18 * k.a, dry) * mix(vec3(1.0), vec3(1.05, 0.80, 0.76), wet * blood * 0.3); NORMAL = np; ROUGHNESS = c.a; v_round = n0; v_wet = normalize(mix(np, n0, 0.55)); v_k = vec4(c.a, mix(1.0, k.a, dry), wet, 0.0); AO = mix(1.0, k.a, 0.5 * dry);
	}
	SPECULAR = 0.0;
}
void light() {
	vec3 lc = LIGHT_COLOR * ATTENUATION; float r = v_k.x;
	if (v_k.w > 0.5) { vec3 h = normalize(VIEW + LIGHT); DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT) * 0.5 + 0.4, 0.0, 1.0) * lc / PI; SPECULAR_LIGHT += 0.35 * gloss(NORMAL, VIEW, LIGHT, r, 0.045) * lc * SPECULAR_AMOUNT; }
	else {
		DIFFUSE_LIGHT += soft_light(dot(NORMAL, LIGHT), dot(v_round, LIGHT), vec3(0.42, 0.19, 0.13)) * lc / PI; DIFFUSE_LIGHT += vec3(0.50, 0.07, 0.03) * pow(clamp(dot(VIEW, -normalize(LIGHT + v_round * 0.5)), 0.0, 1.0), 3.0) * 0.35 * lc / PI;
		SPECULAR_LIGHT += v_k.y * (0.80 * gloss(NORMAL, VIEW, LIGHT, min(0.95, r * 1.05), 0.028) + 0.28 * gloss(NORMAL, VIEW, LIGHT, r * 0.55, 0.028)) * lc * SPECULAR_AMOUNT + v_k.z * 1.3 * gloss(v_wet, VIEW, LIGHT, 0.11, 0.03) * lc * SPECULAR_AMOUNT;
	}
}
