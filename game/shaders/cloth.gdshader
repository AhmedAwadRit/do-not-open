shader_type spatial;
// Shirt cloth: folds from a sheet, the weave drawn at its real size and faded out before it can flicker, and the soft light edge of short fibres.
render_mode specular_schlick_ggx, cull_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0); uniform vec2 threads = vec2(620.0, 1150.0);
varying vec3 v_n; varying flat float v_mirrored;
void vertex() { v_mirrored = determinant(mat3(MODEL_MATRIX)) < 0.0 ? 1.0 : 0.0; }
void fragment() {
	// The left arm is the right one mirrored, and the engine then calls every front a back. The outside of the cloth, whichever way the triangle lies:
	vec3 n0 = normalize(NORMAL) * (FRONT_FACING ? 1.0 : -1.0); bool turned = FRONT_FACING == (v_mirrored > 0.5); bool inside = turned && dot(n0, VIEW) < 0.0; bool crook = turned && !inside; float away = dot(n0, VIEW); if (inside) n0 = -n0; // crook: turned over in the bend of the arm, still the outside
	vec4 c = texture(col_map, UV); vec3 n = bend(frame_of(n0, VERTEX, UV), texture(nrm_map, UV).xy, 1.0); vec2 q = UV * threads; float f = 1.0 - smoothstep(0.25, 0.6, max(fwidth(q.x), fwidth(q.y)));
	vec2 s = sin(q * 6.2831853); float over = step(0.0, sin(q.x * 3.14159265) * sin(q.y * 3.14159265)); n = bend(frame_of(n, VERTEX, UV), vec2(0.5) + 0.5 * vec2(s.x * over, s.y * (1.0 - over)), 0.22 * f);
	ALBEDO = c.rgb * tint * (1.0 + 0.10 * f * (s.x * s.y)); NORMAL = n; v_n = n0; ROUGHNESS = c.a; SPECULAR = 0.25; if (inside && UV.y <= 0.25) { ALBEDO *= 0.55; AO = 0.4; }
	// The depth of a fold gets no light: triangles turned over, the inside seen anywhere but at the cuff, and fronts whose cloth looks away from the eye. Lit by the way their cloth points they were a bright slit at the elbow; so they are lit like their neighbours, and darker.
	// Never quite straight at the eye: where NORMAL is the same as VIEW the engine's light divides nothing by nothing, and a Mac's card shows a white-hot point that the glow makes a cloud of
	float deep = inside && UV.y <= 0.25 ? 0.0 : max(crook ? 0.3 : 0.0, smoothstep(0.10, -0.06, away)); ALBEDO *= 1.0 - 0.45 * deep; NORMAL = normalize(mix(NORMAL, VIEW, 0.96 * deep)); SPECULAR *= 1.0 - deep; ROUGHNESS = mix(ROUGHNESS, 1.0, deep);
	float e = 1.0 - max(dot(n0, VIEW), 0.0); RIM = 0.12 * e * (1.0 - deep); RIM_TINT = 0.8;
}
