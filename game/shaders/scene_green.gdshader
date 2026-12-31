shader_type spatial;
render_mode unshaded;
uniform sampler2D pic : source_color, filter_linear;
uniform float power = 1.5;
void fragment() { vec2 u = UV - 0.5; u *= 1.0 + 0.10 * dot(u, u); vec2 q = u + 0.5; float l = 0.0; for (int i = -1; i < 2; i++) { l += dot(texture(pic, q + vec2(float(i) * 0.0022, 0.0)).rgb, vec3(0.33, 0.56, 0.11)) / 3.0; } l = pow(l, 0.85) * power + 0.025; l *= 0.84 + 0.16 * sin(q.y * 620.0); l *= 0.96 + 0.04 * sin(q.y * 9.0 - TIME * 3.0); l *= 1.0 - 1.3 * dot(u, u); l *= step(abs(u.x), 0.5) * step(abs(u.y), 0.5); ALBEDO = vec3(0.10, 0.92, 0.38) * l + vec3(0.6, 0.5, 0.5) * max(0.0, l - 0.9); }
