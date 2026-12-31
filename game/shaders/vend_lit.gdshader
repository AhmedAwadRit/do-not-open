shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Print on milky plastic with a lamp behind it: the machine's header and its keys.
uniform sampler2D page : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float glow = 0.5;
uniform float tubes = 0.0; // 1: two tubes lie behind it, their ends are tired
instance uniform float lit = 1.0;
varying vec3 at;

void vertex() { at = VERTEX; }

void fragment() {
	vec3 c = texture(page, UV).rgb;
	float k = 1.0;
	if (tubes > 0.5) {
		float a = exp(-pow((at.y - 0.040) / 0.036, 2.0)), b = exp(-pow((at.y + 0.044) / 0.036, 2.0));
		float ends = 1.0 - 0.55 * smoothstep(0.24, 0.37, abs(at.x + 0.02)), old = 1.0 - 0.30 * smoothstep(-0.36, 0.10, at.x);
		k = 0.42 + 0.75 * (a * old + b) * ends;
	}
	ALBEDO = c * 0.55;
	ROUGHNESS = 0.40;
	SPECULAR = 0.12; // the room's lamp in front of it burned a white hole into the lettering
	EMISSION = c * mix(c, vec3(1.0), 0.25) * glow * lit * k;
}
