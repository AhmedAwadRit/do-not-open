shader_type spatial;
// The iris as a real funnel, for the lowest quality and for looking at the model without its cornea.
render_mode specular_disabled;
uniform sampler2D iris_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform float pupil = 0.34; uniform vec2 shut; uniform vec3 gaze;
varying float v_r;
void vertex() { float w = UV2.x; float r = w > 0.0 ? pupil * (w > 1.2 ? 0.02 : 1.05) : mix(pupil, 1.0, UV.y); VERTEX.xy = normalize(VERTEX.xy) * r * 0.4875; v_r = UV.y; }
void fragment() { vec2 p = (UV2.x > 0.0) ? vec2(0.0) : UV; ALBEDO = UV2.x > 0.0 ? vec3(0.004) : texture(iris_map, vec2(p.x, clamp(v_r, 0.004, 0.99))).rgb; ROUGHNESS = 0.6; }
