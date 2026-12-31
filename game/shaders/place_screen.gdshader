shader_type spatial;
// A monitor that shows the picture of a camera.
render_mode unshaded;
uniform sampler2D pic : source_color, filter_linear;
void fragment(){ vec2 u = UV; u += (u - 0.5) * dot(u - 0.5, u - 0.5) * 0.06; float l = dot(texture(pic, u).rgb, vec3(0.3, 0.6, 0.1)); l = pow(l, 0.75); float ln = 0.80 + 0.20 * sin(u.y * 790.0); float roll = 0.92 + 0.08 * sin(u.y * 5.0 - TIME * 1.6); vec2 e = smoothstep(vec2(0.0), vec2(0.05), u) * smoothstep(vec2(0.0), vec2(0.05), 1.0 - u); ALBEDO = (vec3(0.16, 1.0, 0.46) * l * 2.4 + vec3(0.006, 0.050, 0.022)) * ln * roll * e.x * e.y; }
