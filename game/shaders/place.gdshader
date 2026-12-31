shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Walls, floors, ceilings and mouldings behind the door (view/sets/shell.gd builds them).
// A scanned surface at real size, a printed pattern on it if there is one, and what happened since: shade in the corners,
// boots at the bottom, water from the top, a path worn across the floor. CUSTOM0 = metres to the four edges, UV2.x = 0 wall, 1 floor, 2 ceiling, 3 trim.
uniform sampler2D map_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D map_b : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_black;
uniform sampler2D ink : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_black;
uniform sampler2D cloud : filter_linear_mipmap, repeat_enable, hint_default_black;
uniform float rep = 0.7;
uniform bool turn = false;
uniform vec3 tint = vec3(1.0);
uniform float ink_rep = 1.0;
uniform float ink_on = 0.0;
uniform float ink_dent = 0.0;
uniform vec3 ink_a = vec3(0.5);
uniform vec3 ink_b = vec3(0.2);
uniform vec3 dirt = vec3(0.035, 0.026, 0.018);
uniform float grime = 0.5;
uniform float damp = 0.0;
uniform float path = 0.0;
uniform float gloss = 0.0;
uniform float bump = 1.0;
uniform float shade = 1.0;
uniform float metal = 0.0;
uniform float wet = 0.0;
uniform float glow = 0.0;
varying vec4 edge;
varying vec3 p;
varying flat float kind;
void vertex() { edge = CUSTOM0; p = VERTEX; kind = UV2.x; }
void fragment() {
	vec2 uv = vec2(UV.x, -UV.y); vec2 st = (turn ? uv.yx : uv) * rep;
	vec4 a = texture(map_a, st); vec3 b = texture(map_b, st).rgb; vec4 n1 = texture(cloud, uv * 0.13 + 0.37), n2 = texture(cloud, uv * 0.47);
	vec3 col = a.rgb * tint * mix(0.84, 1.16, n1.r) * mix(0.93, 1.07, n2.r); float rough = a.a; vec2 tilt = b.rg * 2.0 - 1.0; if (turn) tilt = tilt.yx * vec2(1.0, 1.0);
	float dent = 0.0;
	if (ink_on > 0.0) {
		vec3 k = texture(ink, uv * ink_rep).rgb; float l = dot(a.rgb, vec3(0.33)) * 1.25; float faded = ink_on * mix(1.0, 0.72, n1.g);
		col = mix(col, ink_a * l, min(k.r * faded, 1.0)); col = mix(col, ink_b * l, min(k.g * faded, 1.0)); /* over 1: thin strokes stay readable from far away */ dent = k.b * ink_dent; col *= 1.0 - dent * 0.35;
	}
	vec4 q = exp(-max(edge, vec4(0.0)) / 0.17); vec4 wq = exp(-max(edge, vec4(0.0)) / 0.75); float ao = 1.0;
	for (int i = 0; i < 4; i++) ao *= (1.0 - 0.34 * q[i] * shade) * (1.0 - 0.20 * wq[i] * shade);
	float boots = 0.0, runs = 0.0, worn = 0.0;
	if (kind < 0.5 || kind > 2.5) {
		boots = exp(-edge.x / 0.20) * smoothstep(0.30, 0.66, n2.g + 0.25 * q.x);
		float s = texture(cloud, vec2(uv.x * 0.9, uv.y * 0.045 + 0.2)).g; runs = smoothstep(0.52, 0.80, s + 0.10 * wq.y) * exp(-edge.y / 1.3) * damp;
		float ring = smoothstep(0.60, 0.64, n1.g + 0.12 * wq.y); runs = max(runs, (ring * 0.35 + (ring - smoothstep(0.64, 0.70, n1.g + 0.12 * wq.y)) * 0.5) * damp);
	} else if (kind < 1.5) {
		worn = exp(-p.x * p.x / 0.20) * path * smoothstep(0.25, 0.6, n2.g); boots = (q.x + q.y + q.z + q.w) * 0.55 * smoothstep(0.25, 0.6, n2.g) + smoothstep(0.58, 0.78, n2.r) * 0.45;
	} else { float ring = smoothstep(0.58, 0.62, n1.g); runs = (ring * 0.45 + (ring - smoothstep(0.62, 0.68, n1.g)) * 0.6) * damp; boots = 0.25 * (q.x + q.y + q.z + q.w); }
	float corner = (q.z + q.w + q.y) * 0.22 * smoothstep(0.3, 0.7, n2.b) + (1.0 - b.b) * 0.18 * smoothstep(0.2, 0.7, n1.b);
	float d = clamp((boots * 0.85 + corner) * grime, 0.0, 0.92);
	col = mix(col, dirt, d); col = mix(col, col * vec3(0.52, 0.42, 0.28) + dirt * 0.4, clamp(runs, 0.0, 1.0)); col = mix(col, col * 1.28 + 0.012, worn); rough = mix(rough, 0.92, d * 0.7); rough = clamp(rough - gloss - worn * 0.18, 0.05, 1.0);
	float w2 = wet * smoothstep(0.35, 0.62, n1.b + (1.0 - b.b) * 0.25 + 0.2 * wet); col *= mix(1.0, 0.55, w2); rough = mix(rough, 0.05, w2);
	ALBEDO = col * mix(1.0, ao, 0.6); ROUGHNESS = rough; METALLIC = metal * (1.0 - d); SPECULAR = 0.42; AO = ao; AO_LIGHT_AFFECT = 0.35;
	NORMAL_MAP = vec3(clamp(tilt * (1.0 - 0.8 * w2) * 0.5 + 0.5, vec2(0.0), vec2(1.0)), 1.0); NORMAL_MAP_DEPTH = bump;
	if (glow > 0.0) EMISSION = col * glow;
}
