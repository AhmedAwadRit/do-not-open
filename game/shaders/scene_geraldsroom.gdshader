shader_type spatial;
render_mode cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 at = vec2(0.0);
uniform float k = 0.0;
uniform float ring = 9.0;
varying vec2 p;
float f(vec2 q) { float d = length(q - at); float w = 0.0035 * sin(q.x * 9.0 + TIME * 1.1) * sin(q.y * 7.0 - TIME * 0.9) + 0.0022 * sin(q.y * 23.0 + q.x * 11.0 + TIME * 2.3); float r = d - ring; return w + k * exp(-d * d / 0.022) + 0.016 * exp(-ring * 1.2) * sin(r * 34.0) * exp(-r * r * 60.0); }
void vertex() { p = VERTEX.xy; float e = 0.004; float z = f(p); VERTEX.z += z; NORMAL = normalize(vec3(-(f(p + vec2(e, 0.0)) - z) / e, -(f(p + vec2(0.0, e)) - z) / e, 1.0)); }
void fragment() { vec3 n = NORMAL; vec2 s = n.xy * 0.085; vec3 b = texture(scr, SCREEN_UV - s).rgb; float fr = pow(1.0 - clamp(abs(dot(n, VIEW)), 0.0, 1.0), 3.0); ALBEDO = vec3(0.02, 0.05, 0.05); ROUGHNESS = 0.08; SPECULAR = 0.35; EMISSION = b * vec3(0.80, 0.97, 0.98) + vec3(0.10, 0.34, 0.36) * (0.05 + 0.6 * fr + 0.9 * smoothstep(0.05, 0.7, length(n.xy)) * 0.25); }
