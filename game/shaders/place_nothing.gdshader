shader_type spatial;
// Nothing at all: an even grey without a horizon, broken up a little so that no steps show.
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
varying vec3 w;
void vertex(){ w = VERTEX; }
float h(vec2 p){ return fract(sin(dot(p, vec2(12.98, 78.23))) * 43758.5); }
void fragment(){ vec3 d = normalize(w); float g = 0.215 + 0.020 * smoothstep(-0.6, 0.6, d.y) + 0.030 * exp(-pow(d.y * 3.0, 2.0)); ALBEDO = vec3(g, g, g * 1.012) + (h(FRAGCOORD.xy) - 0.5) / 400.0; }
