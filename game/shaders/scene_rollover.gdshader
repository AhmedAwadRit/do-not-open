shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.98, 78.23))) * 43758.5); }
void fragment() { vec3 d = normalize(w - CAMERA_POSITION_WORLD); float g = 0.150 + 0.022 * smoothstep(-0.6, 0.6, d.y) + 0.030 * exp(-pow(d.y * 3.0, 2.0)); ALBEDO = vec3(g, g, g * 1.012) + (h(FRAGCOORD.xy) - 0.5) / 400.0; }
