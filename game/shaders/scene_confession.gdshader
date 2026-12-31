shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D view : source_color;
uniform sampler2D cloud : repeat_enable;
uniform float mist = 0.0;
void fragment() { vec2 u = vec2(1.0 - UV.x, UV.y); vec3 c = texture(view, u).rgb; float n = texture(cloud, UV * vec2(1.6, 1.0) + vec2(0.0, TIME * 0.01)).r; float m = smoothstep(1.0, 0.0, distance(UV, vec2(0.5, 0.86)) - mist * 0.60 + 0.34 * n) * clamp(mist * 3.0, 0.0, 1.0); ALBEDO = mix(vec3(0.02), vec3(0.21, 0.23, 0.24), m); EMISSION = mix(c * 0.85, c * 0.10 + vec3(0.02), m); ROUGHNESS = mix(0.06, 0.8, m); SPECULAR = 0.6; }
