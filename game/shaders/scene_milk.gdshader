shader_type spatial;
// Milk with somebody looking into it. A white liquid shows no colours of its own accord: what is bright above it makes it brighter, what is dark makes it darker, and it is never quite still
uniform sampler2D see : source_color, filter_linear;
uniform vec3 mid; uniform float size = 0.4; // the middle of it in the world, and how wide it is
varying vec3 there;
uniform vec3 sky = vec3(0.52, 0.36, 0.34); // what the empty part of that picture looks like
void vertex() { there = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 c = there.xz - mid.xz; float r = length(c) / size; vec2 out_ = c / max(length(c), 0.001);
	vec2 w = out_ * sin(r * 26.0 - TIME * 2.6) * 0.0042 * smoothstep(0.0, 0.35, r) + vec2(sin(TIME * 1.3 + c.y * 22.0), cos(TIME * 1.1 + c.x * 19.0)) * 0.0022;
	vec2 at = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + w; vec3 s = vec3(0.0); float n = 0.0;
	for (int i = 0; i < 12; i++) { float a = float(i) * 2.39996; float q = sqrt((float(i) + 0.5) / 12.0); s += texture(see, at + vec2(cos(a), sin(a) * 1.78) * q * 0.0052).rgb; n += 1.0; }
	vec3 k = clamp(s / n / sky, 0.0, 1.5); k = pow(k, vec3(0.80)); k = mix(vec3(dot(k, vec3(0.3, 0.6, 0.1))), k, 0.62);
	float rim = smoothstep(1.0, 0.86, r); vec3 milk = vec3(1.18, 1.05, 0.90);
	ALBEDO = vec3(0.96, 0.92, 0.84) * 0.12; EMISSION = milk * mix(vec3(0.92), vec3(0.16) + 0.84 * k, 0.94 * rim) * (0.90 + 0.10 * rim); ROUGHNESS = 0.18; SPECULAR = 0.35;
}
