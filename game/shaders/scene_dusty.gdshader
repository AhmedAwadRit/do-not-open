shader_type spatial;
render_mode blend_mix, depth_draw_never;
uniform float k = 0.0;
uniform vec3 col : source_color;
uniform sampler2D cloud : repeat_enable;
varying vec3 n;
varying vec3 p;
void vertex() { n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { float g = texture(cloud, p.xz * 9.0 + p.y * 5.0).r; ALBEDO = col * (0.75 + 0.5 * g); ROUGHNESS = 1.0; SPECULAR = 0.05; ALPHA = clamp(k * (0.35 + 0.9 * n.y + 0.5 * (g - 0.5)) * 1.3, 0.0, 0.96); }
