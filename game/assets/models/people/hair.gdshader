shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Strips of strands. Light is worked out along the hair: a dull shine across the lie of the strands and a second one in the colour of the hair.
uniform vec3 tint : source_color = vec3(0.2, 0.15, 0.1);
uniform float grey : hint_range(0.0, 1.0) = 0.0;
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D strand_tex : source_color, filter_linear_mipmap_anisotropic;
varying vec3 along;
varying float strand;
varying vec3 own;
void vertex() { along = mat3(MODELVIEW_MATRIX) * BINORMAL; }
void fragment() {
	vec4 s = texture(strand_tex, UV); strand = s.r;
	vec3 c = tint * (0.40 + 1.35 * strand); float lone = smoothstep(0.60, 0.85, strand) * grey; c = mix(c, vec3(0.40, 0.39, 0.37) * (0.45 + strand), lone); own = c * (1.0 - 0.4 * wet);
	ALBEDO = own; ALPHA = clamp(s.a * 1.7 - 0.06, 0.0, 1.0); ROUGHNESS = mix(0.75, 0.40, wet); SPECULAR = mix(0.12, 0.35, wet); BACKLIGHT = c * 0.2;
}
void light() {
	vec3 t = normalize(along); vec3 h = normalize(LIGHT + VIEW); float nl = dot(NORMAL, LIGHT); float tl = dot(t, LIGHT);
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * clamp((nl + 0.25) / 1.25, 0.0, 1.0) * mix(0.72, 1.0, sqrt(max(1.0 - tl * tl, 0.0)));
	float j = (strand - 0.5) * 0.55; float a = dot(normalize(t + NORMAL * (0.10 + j)), h); float b = dot(normalize(t - NORMAL * (0.16 - j)), h);
	float s1 = pow(max(1.0 - a * a, 0.0), mix(45.0, 130.0, wet)); float s2 = pow(max(1.0 - b * b, 0.0), 11.0); float face = clamp(nl * 1.6 + 0.15, 0.0, 1.0);
	SPECULAR_LIGHT += ATTENUATION * LIGHT_COLOR / PI * face * (s1 * mix(0.035, 0.22, wet) * (0.5 + strand) + s2 * own * 0.55);
}
