shader_type spatial;
// An eyeball. It looks where `look` points (in the ball's own space). Works on the modelled eye and on any plain ball.
// The line of sight is bent at the cornea and followed down to the iris, which has relief, and through the pupil, which has a depth.
render_mode specular_disabled;
#include "res://shaders/flesh.gdshaderinc"
uniform vec3 look = vec3(0.0, 1.0, 0.0);
uniform vec3 up_hint = vec3(0.0, 0.0, -1.0);
uniform float pupil : hint_range(0.1, 0.85) = 0.34;
uniform vec3 iris_a : source_color = vec3(1.0);
uniform vec3 iris_b : source_color = vec3(0.10, 0.15, 0.07);
uniform float red : hint_range(0.0, 2.0) = 1.3; // how tired it is
uniform float film = 1.0; // 1 = this surface carries the wet light itself (no separate tear film over it)
uniform float hollow = 0.0; // 1 = leave the cornea out, the modelled iris shows
uniform float lids = 0.0; // 1 = shade under the lids
uniform mat3 turned = mat3(1.0);
uniform vec2 shut = vec2(0.0);
uniform sampler2D white_map : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D iris_map : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 o;
varying vec3 eye_v; // from the camera to the surface, in the ball's space
varying vec3 v_axis; varying vec3 v_out; varying vec3 v_round; varying vec4 v_k;

float lid_ao(vec3 p) {
	float t = clamp((p.x + 1.055) / 2.290, 0.01, 0.99); float y0 = mix(0.075, -0.115, t); float yu = y0 + 0.535 * pow(t, 0.66) * pow(1.0 - t, 0.80) * 2.747, yl = y0 - 0.445 * pow(t, 0.74) * pow(1.0 - t, 0.70) * 2.713; float yc = y0 - 0.285 * pow(4.0 * t * (1.0 - t), 0.85);
	float r2 = max(1.032 - p.x * p.x, 0.02); float fu = asin(clamp(yu / sqrt(r2), -1.0, 1.0)), fl = asin(clamp(yl / sqrt(r2), -1.0, 1.0)), fc = asin(clamp(yc / sqrt(r2), -1.0, 1.0)); float f = atan(p.y, max(p.z, 0.001));
	fu = mix(fu, fc, shut.x); fl = mix(fl, fc, shut.y); return mix(0.16, 1.0, smoothstep(-0.03, 0.42, fu - f)) * mix(0.40, 1.0, smoothstep(-0.03, 0.17, f - fl)) * mix(0.5, 1.0, smoothstep(1.0, 0.72, abs(p.x)));
}
void vertex() { o = VERTEX; eye_v = VERTEX - (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
void fragment() {
	vec3 d = normalize(look), s = normalize(cross(up_hint, d)), t = cross(d, s); mat3 eb = mat3(s, t, d); // eye space to ball space
	mat3 V = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * eb; V = mat3(normalize(V[0]), normalize(V[1]), normalize(V[2]));
	vec3 q = normalize(o) * eb, rd = normalize(eye_v) * eb; float th = acos(clamp(q.z, -1.0, 1.0)); vec2 az = q.xy / max(length(q.xy), 1e-5); vec3 P = q * cornea_of(th);
	float ragged = texture(white_map, vec2(0.5) + az * vec2(0.31, -0.31)).a - 0.4; float m = 1.0 - smoothstep(0.455, 0.560, th + ragged * 0.07);
	// ---- the white: vessels at two depths
	vec2 uv = vec2(0.5) + vec2(az.x, -az.y) * th / 3.5; vec3 r1 = refract(rd, q, 0.75); vec2 sh = r1.xy / max(-dot(r1, q), 0.25) * 0.022 / 3.5 * vec2(1, -1);
	vec4 w = texture(white_map, uv); float deep = texture(white_map, uv + sh).g, fat = w.b; float e = 0.9 / float(textureSize(white_map, 0).x) + 0.25 * fwidth(uv.x);
	float hx = texture(white_map, uv + vec2(e, 0)).a - texture(white_map, uv - vec2(e, 0)).a, hy = texture(white_map, uv - vec2(0, e)).a - texture(white_map, uv + vec2(0, e)).a;
	vec3 c = mix(vec3(0.50, 0.465, 0.425), vec3(0.52, 0.40, 0.25), clamp((fat - 0.25) * 0.95, 0.0, 0.8)); c = mix(c, vec3(0.30, 0.335, 0.37), 0.60 * smoothstep(0.74, 0.53, th)); // thinner near the iris: what is behind shows blue
	float dp0 = deep * red; c = mix(c, c * vec3(0.95, 0.66, 0.66), clamp(textureLod(white_map, uv, 5.5).g * 2.2 * red, 0.0, 0.7)); c = mix(c, vec3(0.36, 0.135, 0.165), clamp(dp0 * 0.62, 0.0, 0.8)); c = mix(c, vec3(0.34, 0.016, 0.012), clamp(w.r * 1.05 * sqrt(red), 0.0, 0.97)); c = mix(c, vec3(0.44, 0.16, 0.13), smoothstep(0.95, 1.75, th) * 0.80);
	vec3 n = normalize(q - (s * 0.0) - vec3(hx, hy, 0.0) * 0.16);
	if (hollow > 0.5 && m > 0.5) discard;
	// ---- through the cornea
	float ao = 1.0; vec3 out_dir = vec3(az, 0.0); float well = 0.0;
	if (m > 0.0) {
		vec3 nc = normalize(P - vec3(0, 0, ZC)); vec3 rr = refract(rd, nc, 0.748); if (rr.z > -0.05) rr = normalize(vec3(rr.xy, -0.05)); float z = 0.80, h = 0.5; vec3 hit; float r = 0.0, v = 0.0; float pw = pupil;
		vec2 pp = dFdx(P.xy), pq = dFdy(P.xy); float lod = max(0.0, log2(max(length(pp), length(pq)) * 1500.0));
		for (int i = 0; i < 6; i++) { hit = P + rr * ((z - P.z) / rr.z); r = length(hit.xy) / LIMB; v = (r - pw) / (1.0 - pw); h = v > 0.0 ? textureLod(iris_map, vec2(atan(hit.y, hit.x) / 6.2831853, clamp(v, 0.004, 0.992)), lod).a : 0.3; z = mix(z, 0.785 + 0.055 * h, 0.75); }
		vec2 iu = vec2(atan(hit.y, hit.x) / 6.2831853, clamp(v, 0.004, 0.992)); vec4 ic = textureLod(iris_map, iu, lod); vec2 px = vec2(1.0 / 2048.0, 1.0 / 512.0) * (1.0 + exp2(lod) * 0.5);
		float ha = textureLod(iris_map, iu + vec2(px.x, 0), lod).a - textureLod(iris_map, iu - vec2(px.x, 0), lod).a, hr = textureLod(iris_map, iu + vec2(0, px.y), lod).a - textureLod(iris_map, iu - vec2(0, px.y), lod).a;
		vec2 er = hit.xy / max(length(hit.xy), 1e-5), ea = vec2(-er.y, er.x); vec2 g = er * hr / (2.0 * px.y * (1.0 - pw) * LIMB) + ea * ha / (2.0 * px.x * 6.2831853 * max(r, 0.1) * LIMB); vec3 ni = normalize(vec3(-g * 0.042, 1.0));
		vec3 ci = mix(vec3(dot(ic.rgb, vec3(0.3, 0.55, 0.15))), ic.rgb, 0.78) * iris_a * 0.72; ci = ci * (0.35 + 1.5 * smoothstep(0.02, 0.45, dot(ci, vec3(0.4)))); float edge = fwidth(r) + 0.012; float in_ = 1.0 - smoothstep(pw - edge, pw + edge * 0.4, r);
		if (in_ > 0.0) { // the wall of the hole, then nothing
			vec3 h2 = P + rr * ((0.735 - P.z) / rr.z); float wall = smoothstep(pw * 0.985, pw * 1.03, length(h2.xy) / LIMB); float dp = clamp((pw - r) / 0.12, 0.0, 1.0); vec3 cw = vec3(0.045, 0.018, 0.008) * (1.0 - dp) * (0.6 + 0.8 * ic.a); ci = mix(ci, mix(vec3(0.0012, 0.0009, 0.0011), cw, wall), in_); ni = normalize(mix(ni, vec3(-er * 0.8, 0.6), in_)); well = in_;
		}
		ci *= mix(0.22, 1.0, smoothstep(1.03, 0.76, r)); c = mix(c, ci, m); n = normalize(mix(n, ni, smoothstep(0.0, 0.5, m))); out_dir = vec3(er, 0.0) * clamp(r, 0.0, 1.0); ao = 1.0 - 0.0 * m;
	}
	if (lids > 0.5) ao *= lid_ao(turned * (eb * P));
	ALBEDO = c * mix(vec3(1.0), vec3(0.75, 0.42, 0.36), clamp((1.0 - ao) * 0.35 * (1.0 - m), 0.0, 1.0)); AO = ao; AO_LIGHT_AFFECT = 0.0; NORMAL = normalize(V * n); ROUGHNESS = 0.5; SPECULAR = 0.0;
	v_axis = V[2]; v_out = V * out_dir; v_round = normalize(V * mix(q, normalize(P - vec3(0, 0, ZC)), m)); v_k = vec4(m, ao, film, well);
}
void light() {
	float m = v_k.x; vec3 lc = LIGHT_COLOR * ATTENUATION; vec3 lp = LIGHT - v_axis * dot(LIGHT, v_axis); float ob = length(lp), si = dot(v_out, lp / max(ob, 1e-4)); float facing = dot(v_round, LIGHT);
	vec3 white = soft_light(dot(NORMAL, LIGHT), facing, vec3(0.42, 0.24, 0.20));
	// the cornea is a lens: light from one side gathers on the far side of the iris, and the rim shades the near side
	vec3 li = normalize(LIGHT + v_axis * 0.55); float ir = clamp((dot(NORMAL, li) + 0.12) / 1.12, 0.0, 1.0) * smoothstep(-0.35, 0.15, facing + 0.2); ir *= 1.0 + 1.9 * ob * pow(clamp(-si, 0.0, 1.0), 1.6) - 0.55 * ob * clamp(si, 0.0, 1.0);
	DIFFUSE_LIGHT += mix(white, vec3(ir), smoothstep(0.1, 0.7, m)) * v_k.y * lc / PI;
	if (v_k.z > 0.0) SPECULAR_LIGHT += (gloss(v_round, VIEW, LIGHT, 0.09, 0.025) + 0.30 * gloss(v_round, VIEW, LIGHT, 0.26, 0.025)) * lc * SPECULAR_AMOUNT * v_k.z * v_k.y;
}
