shader_type spatial;
render_mode cull_disabled;
// Cloth of everybody's clothes. The sheets hold shade, folds and seams; the colour of the cloth is given per person.
uniform vec3 tint : source_color = vec3(1.0);
uniform sampler2D col_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform float relief = 1.0;
uniform float weave = 0.10;      // depth of the threads, gone at a distance
uniform float threads = 2600.0;   // per width of the sheet
uniform float wet : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec4 c = texture(col_tex, UV); vec3 orm = texture(orm_tex, UV).rgb; vec2 n = texture(nrm_tex, UV).rg * 2.0 - 1.0;
	vec2 t = UV * threads; float fade = clamp(1.0 - max(fwidth(t.x), fwidth(t.y)) * 2.2, 0.0, 1.0) * weave;
	n = n * relief + vec2(cos((t.x + t.y) * 3.14159), sin((t.x - t.y) * 3.14159)) * fade;
	NORMAL_MAP = vec3(n * 0.5 + 0.5, 1.0); NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = c.rgb * tint * (1.0 - 0.55 * wet); ROUGHNESS = mix(orm.g, 0.34, wet * 0.8); METALLIC = orm.b; SPECULAR = mix(0.32, 0.5, wet);
	AO = orm.r; AO_LIGHT_AFFECT = 0.35;
	RIM = 0.10 * (1.0 - wet); RIM_TINT = 0.8;
}
