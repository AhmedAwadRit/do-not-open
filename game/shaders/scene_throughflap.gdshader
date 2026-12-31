shader_type spatial;
uniform sampler2D see : source_color, filter_linear;
void fragment() { vec2 w = vec2(sin(TIME * 2.1 + UV.x * 30.0), cos(TIME * 1.7 + UV.y * 26.0)) * 0.0016; vec3 r = texture(see, vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + w).rgb; float g = dot(r, vec3(0.3, 0.6, 0.1)); ALBEDO = vec3(0.96, 0.92, 0.84) * 0.22; EMISSION = mix(vec3(1.9, 1.72, 1.42), r * vec3(0.85, 0.62, 0.52), 0.88 * smoothstep(0.02, 0.10, abs(g - 0.62))); ROUGHNESS = 0.35; SPECULAR = 0.2; }
