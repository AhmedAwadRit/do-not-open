shader_type spatial;
render_mode diffuse_lambert_wrap;
// Foam out of the extinguisher: soft heaps that run into each other, made of bubbles. Light goes a long way into it, so its shadows are never black.
uniform vec3 tint : source_color = vec3(0.80, 0.82, 0.84);
uniform float bubble = 260.0; // bubbles in a metre
uniform float lump = 0.22;    // how far the heaps are from round balls, as a part of their size
varying vec3 at;
vec3 hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
float soft(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f); float s = 0.0;
	for (int k = 0; k < 8; k++) { vec3 o = vec3(float(k & 1), float((k >> 1) & 1), float((k >> 2) & 1)); vec3 w = mix(1.0 - f, f, o); s += hash(i + o).x * w.x * w.y * w.z; }
	return s; }
float cells(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); float d = 9.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) { vec3 o = vec3(float(x), float(y), float(z)); vec3 q = o + hash(i + o) - f; d = min(d, dot(q, q)); }
	return sqrt(d); }
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float r = length(VERTEX);
	VERTEX += NORMAL * r * lump * ((soft(w * 34.0) - 0.5) * 1.5 + (soft(w * 90.0) - 0.5) * 1.3 + (soft(w * 210.0) - 0.5) * 0.7);
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float far = clamp(length(VERTEX) * 0.5, 0.0, 1.0); float big = cells(at * bubble * 0.32); float small = cells(at * bubble);
	float h = -(big * 0.0020 + small * 0.00085) * (1.0 - far);
	vec3 n = NORMAL; vec3 sx = dFdx(VERTEX); vec3 sy = dFdy(VERTEX); vec3 r1 = cross(sy, n); vec3 r2 = cross(n, sx); float det = dot(sx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2); NORMAL = normalize(abs(det) * n - g * 0.8);
	float pit = smoothstep(0.30, 0.95, big) * 0.30 + smoothstep(0.45, 1.0, small) * 0.16;
	float turned = 1.0 - clamp(dot(n, VIEW), 0.0, 1.0); // where one heap sinks into the next it is turned away from you: less light gets in there
	ALBEDO = tint * (1.0 - pit) * mix(1.0, 0.34, turned * turned) * mix(vec3(1.0), vec3(0.93, 0.97, 1.0), turned); ROUGHNESS = 0.85; SPECULAR = 0.35;
	BACKLIGHT = tint * 0.35;
}
