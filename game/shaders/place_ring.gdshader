shader_type spatial;
// The rings of the planet, from the noise picture.
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D cloud : repeat_enable, filter_linear_mipmap;
void fragment(){ float r = length(UV - 0.5) * 2.0; float d = texture(cloud, vec2(r * 2.3, 0.3)).b * 0.6 + texture(cloud, vec2(r * 7.0, 0.7)).a * 0.4; float k = smoothstep(0.55, 0.58, r) * smoothstep(1.0, 0.97, r) * mix(0.25, 1.0, smoothstep(0.35, 0.65, d)) * (1.0 - smoothstep(0.80, 0.81, r) * smoothstep(0.84, 0.83, r)); ALBEDO = vec3(0.92, 0.78, 0.62) * 0.75; ALPHA = k * 0.85; }
