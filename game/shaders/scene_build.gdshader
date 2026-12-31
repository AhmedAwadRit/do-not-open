shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform vec2 size; uniform float gap;
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }
void fragment() {
	vec2 p = (UV - 0.5) * size; float d = box(p, size * 0.5 - 0.004, 0.004); float w = max(fwidth(d), 0.00005);
	float dark = 1.0 - smoothstep(gap * 0.5 - w * 0.5, gap * 0.5 + w * 0.5, abs(d)); float rim = 1.0 - smoothstep(0.0, w * 1.5, abs(d - gap * 0.5 - w * 0.6));
	ALBEDO = mix(vec3(0.62, 0.66, 0.64), vec3(0.004), dark); ROUGHNESS = mix(0.35, 1.0, dark); METALLIC = 0.0; SPECULAR = mix(0.5, 0.0, dark);
	ALPHA = clamp(max(dark, rim * 0.35 * step(0.0, p.y)), 0.0, 1.0) * smoothstep(0.0, 0.0004, gap);
}
