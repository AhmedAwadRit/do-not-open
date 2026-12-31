shader_type spatial;
render_mode unshaded;
uniform float a = 0.0;
varying vec3 p;
float h(vec3 q){ return fract(sin(dot(floor(q), vec3(12.9, 78.2, 37.7))) * 43758.5); }
float n(vec3 q){ vec3 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h(q), h(q + vec3(1,0,0)), f.x), mix(h(q + vec3(0,1,0)), h(q + vec3(1,1,0)), f.x), f.y), mix(mix(h(q + vec3(0,0,1)), h(q + vec3(1,0,1)), f.x), mix(h(q + vec3(0,1,1)), h(q + vec3(1,1,1)), f.x), f.y), f.z); }
void vertex(){ p = VERTEX; }
void fragment(){ float f = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); vec3 d = normalize(p) * 30.0; float cl = smoothstep(0.45, 0.85, n(d) * 0.6 + n(d * 2.7) * 0.4); float ld = smoothstep(0.52, 0.60, n(d * 0.6 + 9.0)); float li = ld * smoothstep(0.80, 0.98, n(d * 9.0)); ALBEDO = (mix(vec3(0.006, 0.016, 0.05), vec3(0.018, 0.020, 0.022), ld) + cl * vec3(0.05, 0.07, 0.11) + li * vec3(0.34, 0.17, 0.05) + vec3(0.10, 0.42, 1.0) * 3.2 * pow(f, 5.0) + vec3(0.6, 0.85, 1.0) * 2.0 * pow(f, 22.0)) * a; ALPHA = a; }
