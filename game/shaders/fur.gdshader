shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_schlick_ggx;
// Hair as a stack of skins. Each skin shows the hairs cut at its own height: thick at the root, thin at the tip.
// The colour and the length (alpha, 1 = 20 mm) ride on the points of the model.
instance uniform float layer = 0.0; // 0: the hide itself, 1: the tips
uniform float per_metre = 1150.0;
varying vec3 root;
varying vec3 up;
varying vec4 hair;

void vertex() {
	hair = COLOR; root = VERTEX; up = normalize(NORMAL);
	vec3 comb = normalize(vec3(0.0, -0.75, -0.55)); // back and down; the nose points to +z
	comb = comb - up * dot(comb, up);
	vec3 stray = sin(root.yzx * 310.0) * 0.16 + sin(root.zxy * 97.0) * 0.18;
	VERTEX += (up * layer * 0.62 + (comb * 0.85 + stray) * layer * layer) * hair.a * 0.020;
}

vec3 hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }

void fragment() {
	float shade = 1.0;
	if (layer > 0.0) {
		if (hair.a < 0.03) discard;
		vec3 q = root * per_metre, c = floor(q), f = q - c, n = normalize(up); float best = 9.0; vec3 mine = vec3(0.0);
		for (int i = 0; i < 8; i++) {
			vec3 o = vec3(float(i & 1), float((i >> 1) & 1), float((i >> 2) & 1)) + step(0.5, f) - 1.0; vec3 h = hash(c + o);
			vec3 d = o + 0.15 + 0.7 * h - f; float along = dot(d, n); if (abs(along) > 0.55) continue;
			float l = length(d - n * along); if (l < best) { best = l; mine = h; }
		}
		// hairs finer than a pixel would flicker: from there on every skin is whole or gone, and the coat ends where the average hair ends
		float fine = smoothstep(0.35, 1.0, length(fwidth(q))); best = mix(best, 0.26, fine); mine = mix(mine, vec3(0.5), fine);
		float tall = 0.55 + 0.45 * mine.x; float thick = 0.52 * (1.0 - pow(layer / tall, 1.6));
		if (best > thick) discard;
		shade = (0.82 + 0.36 * mine.y);
	}
	float deep = mix(1.0, mix(0.42, 1.12, layer), smoothstep(0.03, 0.15, hair.a));
	ALBEDO = hair.rgb * deep * shade; ROUGHNESS = mix(0.38, 0.72, smoothstep(0.0, 0.1, hair.a)); SPECULAR = 0.25; AO = mix(0.6, 1.0, layer); AO_LIGHT_AFFECT = 0.4;
	BACKLIGHT = hair.rgb * 0.18 * layer;
}
