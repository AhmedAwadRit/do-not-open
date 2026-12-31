shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform sampler2D n1 : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float below = 0.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX.y += 0.012 * sin(w.x * 5.0 + TIME * 1.9) + 0.010 * sin(w.z * 6.0 - TIME * 1.5); }
void fragment() { vec3 a = texture(n1, w.xz * 0.55 + TIME * 0.03).rgb; vec3 b = texture(n1, w.zx * 0.9 - TIME * 0.04).rgb; NORMAL_MAP = normalize(a + b); NORMAL_MAP_DEPTH = 1.3; float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0); ALBEDO = mix(vec3(0.02, 0.09, 0.11), vec3(0.10, 0.30, 0.34), below); EMISSION = vec3(0.10, 0.30, 0.34) * (0.10 + 0.5 * below * f); ROUGHNESS = 0.05; SPECULAR = 0.7; ALPHA = mix(0.62 + 0.3 * f, 0.55, below); }
