shader_type spatial;
uniform float face = 0.0;
varying vec3 o;
float h3(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float vn(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { o = VERTEX; }
void fragment() { float edge = 0.10 * (vn(o * 26.0) - 0.5); float black = smoothstep(0.50, 0.54, vn(o * vec3(2.4, 2.6, 2.9) + 7.3) + edge) * smoothstep(0.62, 0.72, o.y + edge); if (face > 0.5) black = smoothstep(0.030, 0.042, abs(o.x) + 0.10 * edge + 0.10 * max(0.0, o.z - 0.20)); vec3 col = mix(vec3(0.60, 0.55, 0.47), vec3(0.030, 0.026, 0.024), black); float nose = face * smoothstep(0.315, 0.345, o.z + 0.2 * edge); col = mix(col, vec3(0.60, 0.33, 0.30), nose); ALBEDO = col * (0.80 + 0.30 * vn(o * vec3(90.0, 30.0, 90.0))); ROUGHNESS = mix(0.88, 0.45, nose); }
