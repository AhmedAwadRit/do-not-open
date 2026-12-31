shader_type spatial;
render_mode unshaded;
uniform float heat = 1.0;
varying vec3 w;
void vertex() { w = VERTEX; }
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() { float f = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.7); float g = 0.94 + 0.06 * sin(w.z * 90.0 + 1.5 * h(floor(w.zx * 14.0))); vec3 cold = vec3(0.012, 0.010, 0.010); vec3 red = vec3(0.9, 0.06, 0.004); vec3 org = vec3(2.6, 0.75, 0.10); vec3 wht = vec3(5.0, 3.4, 1.9); vec3 c = heat < 0.33 ? mix(cold, red, heat * 3.0) : heat < 0.66 ? mix(red, org, heat * 3.0 - 1.0) : mix(org, wht, heat * 3.0 - 2.0); ALBEDO = c * mix(0.10, 1.0, f * f) * g; }
