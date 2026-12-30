shader_type spatial;
// What is wet: only its shine, added to what lies under it. Used for the tear film, the rims of the lids and spit.
render_mode blend_add, depth_draw_never, fog_disabled, cull_back;
#include "res://shaders/flesh.gdshaderinc"
uniform float rough = 0.075; uniform float amount = 1.0; uniform float uneven = 0.02; uniform float grain = 9.0;
uniform vec2 shut = vec2(0.0); uniform vec3 gaze = vec3(0.0, 0.0, 1.0); uniform float lids = 0.0;
uniform vec3 catch_at = vec3(0.0); uniform float catch_r = 0.0; uniform vec3 catch_c : source_color = vec3(1.0); uniform float catch_e = 0.0; // a bright round thing in the room that it mirrors
varying vec3 ob; varying vec3 wp; varying vec3 v_n; varying float fade;
float h1(vec3 p) { return fract(sin(dot(p, vec3(41.3, 289.1, 113.7))) * 43758.5); }
float ns(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { if (lids > 0.5) { VERTEX = lid_move(VERTEX, NORMAL, CUSTOM0, shut, gaze); NORMAL = lid_turn(NORMAL, CUSTOM0, shut); } ob = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 p = ob * grain; float e = 0.12; vec3 g = vec3(ns(p + vec3(e, 0, 0)) - ns(p - vec3(e, 0, 0)), ns(p + vec3(0, e, 0)) - ns(p - vec3(0, e, 0)), ns(p + vec3(0, 0, e)) - ns(p - vec3(0, 0, e))) / (2.0 * e);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(g, 0.0)).xyz * uneven / max(length(MODEL_MATRIX[0].xyz), 1e-5)); ALBEDO = vec3(0.0); ROUGHNESS = rough; SPECULAR = 0.35 * amount; v_n = NORMAL; ALPHA = 1.0;
	if (catch_e > 0.0) { vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz), wv = normalize(wp - CAMERA_POSITION_WORLD), rf = reflect(wv, wn), to = catch_at - wp; float D = length(to), a = acos(clamp(dot(rf, to / D), -1.0, 1.0)), R = atan(catch_r / D); EMISSION = catch_c * catch_e * pow(1.0 - smoothstep(R * 0.15, R * 1.1, a), 1.3) * (0.025 + 0.9 * pow(1.0 - max(dot(-wv, wn), 0.0), 5.0)) * 12.0; }
}
void light() { SPECULAR_LIGHT += (gloss(v_n, VIEW, LIGHT, rough, 0.025) + 0.07 * gloss(v_n, VIEW, LIGHT, rough * 2.6, 0.025)) * LIGHT_COLOR * ATTENUATION * SPECULAR_AMOUNT * amount; }
