shader_type spatial;
// The great zero and what mirrors it in the floor.
render_mode unshaded, fog_disabled, shadows_disabled, blend_mix;
uniform float faint = 1.0;
varying vec3 n;
varying vec3 p;
void vertex(){ n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); p = VERTEX; }
void fragment(){ float l = 0.5 + 0.5 * n.y; float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5); float g = mix(0.105, 0.300, l * l * 0.7 + 0.3 * smoothstep(-0.5, 0.9, n.x)); g = mix(g, 0.235, f * 0.55); ALBEDO = vec3(g, g, g * 1.012); ALPHA = faint; }
