// Shared by everything that is alive: light on skin, wet light, normal maps without stored tangents, and the lids that slide over the eye.
float d_ggx(float nh, float a) { float a2 = a * a, d = nh * nh * (a2 - 1.0) + 1.0; return a2 / (3.14159265 * d * d); }
float v_ggx(float nl, float nv, float a) { float k = a * 0.5; return 0.25 / ((nl * (1.0 - k) + k) * (nv * (1.0 - k) + k)); }
float gloss(vec3 n, vec3 v, vec3 l, float rough, float f0) {
	vec3 h = normalize(v + l); float nl = max(dot(n, l), 0.0), nv = max(dot(n, v), 0.02), vh = max(dot(v, h), 0.0); float a = max(rough * rough, 0.0012);
	return d_ggx(max(dot(n, h), 0.0), a) * v_ggx(nl, nv, a) * (f0 + (1.0 - f0) * pow(1.0 - vh, 5.0)) * nl;
}
// light that has been under the surface: red gets further than green and blue
vec3 soft_light(float sharp, float round_, vec3 w) { vec3 n = mix(vec3(round_), vec3(sharp), vec3(0.45, 0.85, 0.95)); return clamp((n + w) / ((1.0 + w) * (1.0 + w)), 0.0, 1.0); }
mat3 frame_of(vec3 n, vec3 p, vec2 uv) {
	vec3 dx = dFdx(p), dy = dFdy(p); vec2 ux = dFdx(uv), uy = dFdy(uv); vec3 a = cross(dy, n), b = cross(n, dx); float s = dot(dx, a) < 0.0 ? -1.0 : 1.0;
	vec3 t = (a * ux.x + b * uy.x) * s, u = (a * ux.y + b * uy.y) * s; float m = inversesqrt(max(max(dot(t, t), dot(u, u)), 1e-20)); return mat3(t * m, -u * m, n);
}
vec3 bend(mat3 f, vec2 xy, float k) { xy = (xy * 2.0 - 1.0) * k; return normalize(f * vec3(xy, sqrt(max(0.05, 1.0 - dot(xy, xy))))); }
// distance of the eye's surface from its middle: ball, limbal groove, cornea
const float LIMB = 0.4875; const float RC = 0.65; const float ZC = 0.44319;
float cornea_of(float th) { float s = sin(th), c = ZC * cos(th) + sqrt(max(RC * RC - ZC * ZC * s * s, 0.0)); float h = clamp(0.5 + 0.5 * ((th < 1.3 ? c : 0.0) - 1.0) / 0.012, 0.0, 1.0); return mix(1.0, th < 1.3 ? c : 0.0, h) + 0.012 * h * (1.0 - h) - 0.010 * exp(-pow((th - 0.515) / 0.05, 2.0)); }
// lids: c = CUSTOM0, shut = how far the upper and lower lid have come (1 = closed, below 0 = wider than normal), gaze = where the ball looks
vec3 lid_move(vec3 v, vec3 n, vec4 c, vec2 shut, vec3 gaze) {
	v -= n * c.z * clamp(shut.x, -0.2, 1.0) * 0.9; float a = c.x * shut.x + c.y * shut.y; v = vec3(v.x, v.y * cos(a) + v.z * sin(a), v.z * cos(a) - v.y * sin(a));
	float r = length(v); float b = cornea_of(acos(clamp(dot(v / r, gaze), -1.0, 1.0))) - 1.0; return v + v / r * max(b, 0.0) * smoothstep(1.75, 1.15, r) * step(0.05, v.z);
}
vec3 lid_turn(vec3 n, vec4 c, vec2 shut) { float a = c.x * shut.x + c.y * shut.y; return vec3(n.x, n.y * cos(a) + n.z * sin(a), n.z * cos(a) - n.y * sin(a)); }
