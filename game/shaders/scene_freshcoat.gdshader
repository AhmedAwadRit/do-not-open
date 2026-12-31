shader_type spatial;
render_mode cull_disabled;
instance uniform float k = 0.0;
instance uniform float H = 2.6;
instance uniform vec2 size = vec2(0.5, 2.6);
uniform vec3 paper : source_color;
uniform vec3 ink : source_color;
uniform float rows = 22.0;
uniform float seed = 0.0;
varying float roll;
float h2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { float y = VERTEX.y; float edge = H * (1.0 - k) + 0.02; float r0 = 0.05 + 0.030 * H * k; roll = 0.0; if (k > 0.0 && y > edge) { float a = (y - edge) / r0; float r = r0 * (1.0 + 0.012 * a); VERTEX.y = max(0.004, edge + r * sin(a)); VERTEX.z += r * (1.0 - cos(a)); NORMAL = vec3(0.0, sin(a), cos(a)); roll = 1.0; } }
void fragment() { vec2 m = UV * size; vec2 g = vec2(m.x * 34.0, m.y * rows / 2.6 * 2.6); float row = floor(g.y); float f = fract(g.y); float w = vn(vec2(g.x * 1.0 + row * 13.0, row + seed)); float word = step(0.30, vn(vec2(g.x * 0.22 + row * 7.0, row * 3.1 + seed))); float line = 0.42 + 0.26 * (w - 0.5) + 0.16 * sin(g.x * 2.6 + row * 3.0); float st = smoothstep(0.11, 0.04, abs(f - line)) * word; float big = step(0.86, h2(vec2(row, seed))) ; float blot = vn(m * 3.0 + seed); vec3 col = paper * (0.80 + 0.28 * blot) * (0.94 + 0.10 * vn(m * 60.0)); col = mix(col, ink, st * (0.62 + 0.3 * big)); ALBEDO = FRONT_FACING ? col : paper * 0.80 * (0.8 + 0.3 * blot); ROUGHNESS = 0.95; if (!FRONT_FACING) NORMAL = -NORMAL; }
