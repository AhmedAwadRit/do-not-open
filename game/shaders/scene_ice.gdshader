shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float k = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
float feather(vec2 p) { float a = 0.5; float s = 0.0; for (int i = 0; i < 5; i++) { float w = 1.0 - abs(2.0 * n(p) - 1.0); s += a * w * w; p = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80)) * p * 2.1 + 3.7; a *= 0.55; } return s; }
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() { vec2 q = (SCREEN_UV - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0); float r = length(q * vec2(0.80, 1.15)) * 1.55; float c = feather(q * 5.0 + 0.6 * vec2(n(q * 4.0), n(q * 4.0 + 9.0))); float e = smoothstep(1.02 - 0.42 * k, 1.42 - 0.30 * k, r + 0.42 * c); ALBEDO = mix(vec3(0.20, 0.34, 0.44), vec3(0.80, 0.92, 1.0), c * c * 1.2); ALPHA = clamp(e * (0.25 + 0.85 * c), 0.0, 0.93) * min(1.0, k * 1.6); }
