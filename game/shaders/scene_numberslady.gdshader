shader_type spatial;
render_mode unshaded, depth_test_disabled, fog_disabled, shadows_disabled;
uniform float k = 0.0;
void fragment() { vec2 p = UV * 2.0 - 1.0; ALBEDO = vec3(0.004, 0.003, 0.004); ALPHA = k * smoothstep(1.0, 0.45, length(p)); }
