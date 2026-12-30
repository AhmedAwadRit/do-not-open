shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
// Ink that answers only to the violet lamp.
uniform sampler2D atlas : filter_nearest_mipmap;
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 ink : source_color = vec3(0.4, 1.0, 0.6);
global uniform vec4 violet_at; // xyz lamp, w strength
global uniform vec4 violet_dir; // xyz direction, w how much shows with no lamp at all
varying vec3 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = world - violet_at.xyz; float l = length(d);
	float cone = smoothstep(0.88, 0.965, dot(d / l, violet_dir.xyz)) * smoothstep(3.6, 0.9, l);
	float k = max(cone * violet_at.w, violet_dir.w);
	float t = texture(atlas, rect.xy + UV * rect.zw).a;
	ALBEDO = ink * (1.9 + 0.16 * sin(TIME * 9.0 + world.x * 4.0)); ALPHA = t * k;
}
