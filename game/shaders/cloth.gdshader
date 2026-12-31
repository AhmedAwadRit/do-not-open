shader_type spatial;
// Shirt cloth: folds from a sheet, the weave drawn at its real size and faded out before it can flicker, and the soft light edge of short fibres.
render_mode specular_schlick_ggx, cull_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0); uniform vec2 threads = vec2(620.0, 1150.0);
varying vec3 v_n;
void fragment() {
	vec3 n0 = normalize(NORMAL); bool inside = false; if (!FRONT_FACING) { inside = dot(n0, VIEW) > 0.0; if (!inside) n0 = -n0; } // the engine has turned the back already. A triangle turned over in the crook of the arm is still the outside: lit as the inside it was a bright slit
	 vec4 c = texture(col_map, UV); vec3 n = bend(frame_of(n0, VERTEX, UV), texture(nrm_map, UV).xy, 1.0); vec2 q = UV * threads; float f = 1.0 - smoothstep(0.25, 0.6, max(fwidth(q.x), fwidth(q.y)));
	vec2 s = sin(q * 6.2831853); float over = step(0.0, sin(q.x * 3.14159265) * sin(q.y * 3.14159265)); n = bend(frame_of(n, VERTEX, UV), vec2(0.5) + 0.5 * vec2(s.x * over, s.y * (1.0 - over)), 0.22 * f);
	ALBEDO = c.rgb * tint * (1.0 + 0.10 * f * (s.x * s.y)); NORMAL = n; v_n = n0; ROUGHNESS = c.a; SPECULAR = 0.25; if (inside) { ALBEDO *= 0.55; AO = 0.4; }
	float e = 1.0 - max(dot(n0, VIEW), 0.0); RIM = 0.25 * e; RIM_TINT = 0.8;
}
