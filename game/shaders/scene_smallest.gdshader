shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float k = 0.0;
void fragment() { float e = smoothstep(0.0, 0.35, UV.y) * smoothstep(1.0, 0.65, UV.y); float x = UV.x; ALBEDO = vec3(1.0, 0.97, 0.90) * k * e * (0.022 * exp(-x * 2.6) + 0.42 * exp(-x * 60.0)); }
