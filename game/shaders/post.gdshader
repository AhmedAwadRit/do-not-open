shader_type canvas_item;
// The last pass: everything the eye or the lens does to the picture.
uniform sampler2D view : hint_screen_texture, filter_linear;
uniform float grain = 0.022;
uniform float vignette = 0.34;
uniform float warp = 0.0;
uniform float mono = 0.0;
uniform float off = 0.0; // a television being switched off
uniform float lids = 0.0;
uniform float peep = 0.0;
uniform float slats = 0.0;
uniform float grille = 0.0;
uniform float frost = 0.0;
uniform float bright = 1.0;
uniform float fringe = 0.0005;
uniform vec4 wash : source_color = vec4(0.0);
uniform vec3 tint = vec3(1.0);
uniform vec2 peep_at = vec2(0.5);
uniform float lines = 1080.0;
uniform float sharp = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 uv = SCREEN_UV, c = uv - 0.5; float asp = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x; float r2 = dot(c * vec2(asp, 1.0), c * vec2(asp, 1.0));
	if (warp > 0.0) { float a = warp * 0.5 * r2 * sin(TIME * 1.3) * 2.0; c = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * c; uv = 0.5 + c * (1.0 + warp * 0.10 * sin(TIME * 2.1 + r2 * 14.0)); }
	float sq = 1.0;
	if (off > 0.0) { float hh = mix(1.0, 0.004, smoothstep(0.0, 0.55, off)), ww = mix(1.0, 0.0, smoothstep(0.5, 1.0, off)); vec2 q = (uv - 0.5) / vec2(max(ww, 0.0001), hh); sq = step(abs(q.x), 0.5) * step(abs(q.y), 0.5); uv = 0.5 + q; }
	vec2 fr = (uv - 0.5) * fringe * (1.0 + warp * 6.0);
	vec3 col = vec3(textureLod(view, uv + fr, 0.0).r, textureLod(view, uv, 0.0).g, textureLod(view, uv - fr, 0.0).b);
	if (sharp > 0.0) { vec2 q = SCREEN_PIXEL_SIZE; vec3 a = textureLod(view, uv + vec2(q.x, 0.0), 0.0).rgb, b = textureLod(view, uv - vec2(q.x, 0.0), 0.0).rgb, d = textureLod(view, uv + vec2(0.0, q.y), 0.0).rgb, e2 = textureLod(view, uv - vec2(0.0, q.y), 0.0).rgb; vec3 lo = min(col, min(min(a, b), min(d, e2))), hi = max(col, max(max(a, b), max(d, e2))); col = clamp(col + (col * 4.0 - a - b - d - e2) * 0.25 * sharp, lo * 0.96, hi * 1.04); }
	if (frost > 0.0) { // needles: two layers of thin ridges, turned against each other, and powder between them
		vec2 p = uv * vec2(asp, 1.0); vec2 p1 = mat2(vec2(0.83, 0.56), vec2(-0.56, 0.83)) * p, p2 = mat2(vec2(0.39, -0.92), vec2(0.92, 0.39)) * p; p2 += 0.012 * n(p * 40.0);
		float a = 1.0 - abs(2.0 * n(p1 * vec2(22.0, 70.0)) - 1.0), b = 1.0 - abs(2.0 * n(p2 * vec2(48.0, 170.0)) - 1.0); a *= a; b *= b;
		float e = smoothstep(0.75 - frost * 0.6, 1.1, sqrt(r2) * 1.7 + a * 0.17 + b * 0.12 + n(p * 9.0) * 0.22 + n(p * 300.0) * 0.07);
		col = mix(col, vec3(0.75, 0.86, 0.95) * (0.52 + 0.13 * a + 0.15 * b + 0.16 * n(p * 620.0)), e * frost);
	}
	col *= tint * bright;
	col = mix(col, vec3(dot(col, vec3(0.3, 0.59, 0.11))) * vec3(0.92, 0.98, 1.05), mono);
	col += off > 0.0 ? vec3(off * 0.8) * sq : vec3(0.0); col *= sq;
	vec2 px = floor(SCREEN_UV * vec2(lines * asp, lines));
	float g = h(px + floor(TIME * 24.0) * 1.37) - 0.5;
	col += g * grain * (0.35 + 0.9 * (1.0 - smoothstep(0.0, 0.7, dot(col, vec3(0.33)))));
	col *= 1.0 - vignette * smoothstep(0.12, 0.95, r2);
	col = mix(col, wash.rgb, wash.a);
	if (slats > 0.0) { float y = fract(SCREEN_UV.y * 7.0 + 0.2); float o = smoothstep(0.0, 0.05, y - 0.24) * smoothstep(0.0, 0.05, 0.72 - y); o *= step(abs(SCREEN_UV.x - 0.5), 0.34); col = mix(col, mix(vec3(0.004, 0.006, 0.010), col * 0.9, o), slats); }
	if (grille > 0.0) { float x = fract(SCREEN_UV.x * 16.0), y = fract(SCREEN_UV.y * 5.0 + 0.1); float o = smoothstep(0.0, 0.06, x - 0.07) * smoothstep(0.0, 0.06, 0.93 - x) * smoothstep(0.0, 0.02, y - 0.05); col = mix(col, col * o, grille); }
	if (peep > 0.0) { vec2 q = (SCREEN_UV - 0.5) * vec2(asp, 1.0) + vec2(sin(TIME * 0.7), cos(TIME * 0.9)) * 0.004; float r = length(q); float m = 1.0 - smoothstep(0.30, 0.335, r); float ring = smoothstep(0.03, 0.0, abs(r - 0.35)) * 0.05; col = mix(col, col * m + vec3(0.8, 0.6, 0.3) * ring, peep); }
	if (lids > 0.001) { float edge = 0.52 * (1.0 - lids) * (1.0 - 1.6 * c.x * c.x) + 0.35 * pow(1.0 - lids, 6.0); float m = smoothstep(edge + 0.03, edge - 0.03, abs(SCREEN_UV.y - 0.5)); col = mix(col, vec3(0.018, 0.005, 0.004) * m, 1.0 - m); }
	COLOR = vec4(col, 1.0);
}
