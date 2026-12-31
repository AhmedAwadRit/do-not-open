shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back, ambient_light_disabled, fog_disabled, skip_vertex_transform; // fog_disabled: or the dust in the air is added on every stroke, and the writing shows with no lamp
// Ink that answers only to the violet lamp. The lamp is a real light with a real shadow, so writing shows where the beam lands:
// not behind a chair, not on the far side of a door, weaker at an angle and further away.
uniform sampler2D atlas : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 ink : source_color = vec3(0.4, 1.0, 0.6);
uniform float dense = 2000.0; // points of the sheet per metre
uniform float strength = 1.0; // how much is left of it
uniform float age = 0.35; // 0 fresh, 1 rubbed and patchy
uniform float glow = 0.0; // light it has kept: set by ink.gd for ink that stores it
uniform vec3 read_from = vec3(0.0); // direction to the eye it was written for, in its own space
uniform float read_angle = 180.0; // degrees; beyond it the strokes break up
global uniform vec4 violet_dir; // w: how much shows with no lamp at all
varying vec3 at;
varying float seen;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	at = VERTEX;
	vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; float l = length(v);
	// ink.gd lays it on the surface; this only keeps it from flickering. A rug or a mat on top still hides it.
	VERTEX = v * (1.0 - min(0.003, 0.02 * l) / l); NORMAL = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	seen = 1.0;
	if (read_angle < 179.0) {
		vec3 eye = normalize((inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz);
		seen = 1.0 - smoothstep(read_angle * 0.85, read_angle * 1.15, degrees(acos(clamp(dot(eye, normalize(read_from)), -1.0, 1.0))));
	}
}
void fragment() {
	// the size is worked out by hand: at the edge of a triangle the card guesses it wrong, and then every edge glows
	float lod = log2(max(1.0, dense * -VERTEX.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y))) - 0.3;
	float t = textureLod(atlas, rect.xy + UV * rect.zw, max(0.0, lod)).a;
	vec2 e = min(UV, 1.0 - UV); t *= smoothstep(0.0, 0.012, min(e.x, e.y)); // nothing of the neighbour on the sheet
	vec2 p = at.xy * 90.0; float rub = noise(p) * 0.6 + noise(p * 3.7) * 0.4; float wear = noise(at.xy * 11.0 + 3.0);
	t *= mix(1.0, smoothstep(0.18, 0.62, rub * 0.75 + wear * 0.45), age); // ink sits in the grain and goes where hands went
	t *= mix(0.10, 1.0, seen);
	ALBEDO = vec3(0.0); METALLIC = 0.0; ROUGHNESS = 1.0; SPECULAR = 0.0;
	EMISSION = ink * (violet_dir.w * 1.9 + glow);
	ALPHA = clamp(t * strength, 0.0, 1.0);
}
void light() {
	float violet = max(0.0, LIGHT_COLOR.b - 2.5 * max(LIGHT_COLOR.r, LIGHT_COLOR.g)); // white, amber and green light leave it alone
	violet *= smoothstep(12.0, 25.0, LIGHT_COLOR.b / max(LIGHT_COLOR.g, 0.00001)); // and so does ordinary blue: torchlight off a blue wall, a police car. The lamp has next to no green in it.
	float facing = clamp(dot(NORMAL, LIGHT) * 1.35, 0.0, 1.0);
	float k = violet * ATTENUATION * facing; // more light than it can answer to does nothing
	SPECULAR_LIGHT += ink * (1.0 - exp(-k * 1.6)) * 2.3;
}
