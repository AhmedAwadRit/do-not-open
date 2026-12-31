shader_type spatial;
render_mode cull_disabled;
uniform float k = 0.0;
void vertex() { float R = 0.050; float edge = 0.154 * (1.0 - k * 1.25) + 0.002; if (VERTEX.x > edge) { float a = min((VERTEX.x - edge) / R, 3.05); float rest = VERTEX.x - edge - a * R; VERTEX.x = edge + R * sin(a) + rest * cos(a); VERTEX.y += R * (1.0 - cos(a)) + rest * sin(a); NORMAL = vec3(-sin(a), cos(a), 0.0); } }
void fragment() { float glue = smoothstep(0.05, 0.02, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y))); ALBEDO = vec3(0.80, 0.75, 0.62) * (1.0 - 0.30 * glue); ROUGHNESS = 0.95; if (!FRONT_FACING) NORMAL = -NORMAL; }
