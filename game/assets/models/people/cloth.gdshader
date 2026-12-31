shader_type spatial;
render_mode cull_disabled;
// Cloth of everybody's clothes. The sheets hold shade, folds and seams; the colour of the cloth is given per person.
uniform vec3 tint : source_color = vec3(1.0);
uniform sampler2D col_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform float relief = 1.0;
uniform float limit = 0.38;      // steepest slope of a baked fold
uniform float weave = 0.10;      // depth of the threads, gone at a distance
uniform float threads = 2600.0;   // per width of the sheet
uniform sampler2D tape_tex : source_color, filter_linear_mipmap_anisotropic; // name tapes, eight strips one under the other
uniform float tape = -1.0;       // which strip; -1: the 0417 of the sheet
uniform bool plain = false;      // no tie and no collar: what the children wear under the coat
uniform float wet : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec4 c = texture(col_tex, UV); vec3 orm = texture(orm_tex, UV).rgb; vec2 n = texture(nrm_tex, UV).rg * 2.0 - 1.0;
	if (plain) { c.rgb = vec3(0.80); n = vec2(0.0); }
	if (tape >= 0.0 && UV.x > 0.640 && UV.x < 0.800 && UV.y > 0.008 && UV.y < 0.070) { vec2 s = (UV - vec2(0.640, 0.008)) / vec2(0.160, 0.062); c.rgb = textureGrad(tape_tex, vec2(s.x, (tape + clamp(s.y, 0.02, 0.98)) / 8.0), dFdx(s) * vec2(1.0, 0.125), dFdy(s) * vec2(1.0, 0.125)).rgb; n = vec2(0.0); }
	vec2 t = UV * threads; float fade = clamp(1.0 - max(fwidth(t.x), fwidth(t.y)) * 2.2, 0.0, 1.0) * weave;
	float steep = length(n); n *= min(1.0, limit / max(steep, 0.001)) * mix(1.0, 0.45, smoothstep(limit, 1.0, steep)); // where an arm bends, the baked folds stand almost upright and turned into black and white scribble
	vec2 px = UV * vec2(textureSize(nrm_tex, 0)); float far = smoothstep(0.8, 2.6, max(length(dFdx(px)), length(dFdy(px)))); // folds smaller than a few dots of the screen only sparkle against a light from behind
	n = n * relief * (1.0 - 0.65 * far) + vec2(cos((t.x + t.y) * 3.14159), sin((t.x - t.y) * 3.14159)) * fade;
	NORMAL_MAP = vec3(n * 0.5 + 0.5, 1.0); NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = c.rgb * tint * (1.0 - 0.55 * wet); ROUGHNESS = mix(orm.g, 0.34, wet * 0.8); METALLIC = orm.b; SPECULAR = mix(0.32, 0.5, wet);
	AO = orm.r; AO_LIGHT_AFFECT = 0.35;
	if (!FRONT_FACING && dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL; // a triangle turned over in a sharp fold is still the outside of the cloth
	RIM = 0.10 * (1.0 - wet); RIM_TINT = 0.8;
}
