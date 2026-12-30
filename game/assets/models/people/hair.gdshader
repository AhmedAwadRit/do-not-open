shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Strips of strands. Light runs along the hair, not across it.
uniform vec3 tint : source_color = vec3(0.2, 0.15, 0.1);
uniform float grey : hint_range(0.0, 1.0) = 0.0;
uniform float wet : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D strand_tex : source_color, filter_linear_mipmap_anisotropic;
void fragment() {
	vec4 s = texture(strand_tex, UV); float v = s.r;
	vec3 c = tint * (0.45 + 1.5 * v); float lone = smoothstep(0.62, 0.9, v) * grey; c = mix(c, vec3(0.42, 0.41, 0.39) * (0.5 + v), lone);
	ALBEDO = c * (1.0 - 0.4 * wet); ALPHA = clamp(s.a * 1.35, 0.0, 1.0); ROUGHNESS = mix(0.52, 0.26, wet); SPECULAR = mix(0.35, 0.6, wet);
	ANISOTROPY = 0.75; ANISOTROPY_FLOW = vec2(0.0, 1.0);
	NORMAL_MAP = vec3(0.5 + (v - 0.5) * 0.35, 0.5, 1.0); BACKLIGHT = c * 0.25;
}
