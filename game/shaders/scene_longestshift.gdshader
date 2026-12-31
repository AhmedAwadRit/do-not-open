shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;
uniform float ph = 0.0;
uniform float blur = 1.0;
uniform float vis = 1.0;
void fragment() { vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x) + r * 0.25; float lobe = smoothstep(-0.25, 0.35, cos(4.0 * (a - ph))); float ring = smoothstep(0.10, 0.16, r) * smoothstep(1.0, 0.93, r); ALBEDO = vec3(0.30, 0.31, 0.32); ROUGHNESS = 0.5; ALPHA = ring * vis * mix(lobe * 0.92, 0.55 + 0.12 * cos(2.0 * a - ph * 0.21), blur); }
