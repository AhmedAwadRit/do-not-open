shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 col;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p); float ray = exp(-abs(p.y) * 26.0) * max(0.0, 1.0 - abs(p.x)) * 0.10; ALBEDO = col * (exp(-r * r * 90.0) * 1.4 + 0.16 * pow(max(0.0, 1.0 - r), 3.0) + ray); }
