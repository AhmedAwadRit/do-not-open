shader_type spatial;
render_mode unshaded;
uniform sampler2D pic : source_color, filter_linear;
void fragment() { vec2 u = UV; u += (u - 0.5) * dot(u - 0.5, u - 0.5) * 0.06; float l = smoothstep(0.0, 0.32, dot(texture(pic, u).rgb, vec3(0.55, 0.35, 0.10))); float ln = 0.84 + 0.16 * sin(u.y * 790.0); float roll = 0.94 + 0.06 * sin(u.y * 5.0 - TIME * 1.6); vec2 e = smoothstep(vec2(0.0), vec2(0.05), u) * smoothstep(vec2(0.0), vec2(0.05), 1.0 - u); ALBEDO = (vec3(0.16, 1.0, 0.46) * l * 1.15 + vec3(0.003, 0.022, 0.010)) * ln * roll * e.x * e.y; }
