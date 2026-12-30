shader_type spatial;
// Tight curls: thin layers of the scalp, each letting through less. COLOR.r how dense the hair is there, COLOR.g how high this layer lies
uniform vec3 tint : source_color = vec3(0.03, 0.025, 0.02);
uniform float grey : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D curl_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec4 info;
void vertex() { info = COLOR; }
void fragment() {
	vec4 c = texture(curl_tex, UV); float d = clamp(info.r, 0.0, 1.0);
	if (c.a * sqrt(d) < info.g * 0.60 + 0.14) discard;
	vec3 k = mix(tint, vec3(0.38), smoothstep(0.75, 0.95, texture(curl_tex, UV * 0.37).a) * grey);
	ALBEDO = k * mix(0.35, 1.25, info.g) * (0.6 + 0.6 * c.r); ROUGHNESS = 0.72; SPECULAR = 0.25; AO = 0.5 + 0.5 * info.g; AO_LIGHT_AFFECT = 0.4;
}
