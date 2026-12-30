shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
// Everything solid in the room. Two layers: the baked sheet of the object (colour, wear, dirt, shape)
// and, laid over it at real size, what the material does up close: grain, weave, scratches, brush marks.
// Vertex colour: r = which material (0-15), g = how much of it, b = how many repeats per metre / 16.
uniform sampler2D col_map : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_map : filter_linear_mipmap_anisotropic, hint_default_white;
uniform sampler2D nrm_map : filter_linear_mipmap_anisotropic, hint_normal;
uniform sampler2DArray detail_a : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray detail_b : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float wet = 0.0;
uniform float shine = 0.45;
uniform float rough_add = 0.0;
global uniform float detail_amount;
varying vec3 lp;
varying vec3 ln;
varying flat vec3 kind;
void vertex() { lp = VERTEX; ln = NORMAL; kind = COLOR.r > 0.99 ? vec3(0.0) : COLOR.rgb; }
void fragment() {
	vec4 base = texture(col_map, UV); vec3 orm = texture(orm_map, UV).rgb;
	vec3 nm = texture(nrm_map, UV).xyz * 2.0 - 1.0; nm.z = sqrt(max(0.0, 1.0 - dot(nm.xy, nm.xy)));
	vec3 n = normalize(mat3(normalize(TANGENT), normalize(BINORMAL), normalize(NORMAL)) * nm);
	vec3 col = base.rgb; float rough = orm.g;
	float amount = kind.g * detail_amount;
	if (amount > 0.01) {
		float layer = floor(kind.r * 16.0); float rep = kind.b * 16.0;
		vec3 a = abs(normalize(ln)); vec3 p = lp * rep; vec3 dx = dFdx(p), dy = dFdy(p);
		// the two sides that face the most (biplanar): half the price of three
		ivec3 ma = (a.x > a.y && a.x > a.z) ? ivec3(0, 1, 2) : (a.y > a.z) ? ivec3(1, 2, 0) : ivec3(2, 0, 1);
		ivec3 mi = (a.x < a.y && a.x < a.z) ? ivec3(0, 1, 2) : (a.y < a.z) ? ivec3(1, 2, 0) : ivec3(2, 0, 1);
		ivec3 me = ivec3(3) - mi - ma;
		vec2 w = vec2(a[ma.x], a[me.x]); w = clamp((w - 0.5773) / (1.0 - 0.5773), 0.0, 1.0); w = pow(w, vec2(3.0)); w /= max(0.0001, w.x + w.y);
		vec2 u1 = vec2(p[ma.y], p[ma.z]), u2 = vec2(p[me.y], p[me.z]);
		vec4 d1 = textureGrad(detail_a, vec3(u1, layer), vec2(dx[ma.y], dx[ma.z]), vec2(dy[ma.y], dy[ma.z]));
		vec4 d2 = textureGrad(detail_a, vec3(u2, layer), vec2(dx[me.y], dx[me.z]), vec2(dy[me.y], dy[me.z]));
		vec4 d = d1 * w.x + d2 * w.y;
		vec2 t1 = textureGrad(detail_b, vec3(u1, layer), vec2(dx[ma.y], dx[ma.z]), vec2(dy[ma.y], dy[ma.z])).rg * 2.0 - 1.0;
		vec2 t2 = textureGrad(detail_b, vec3(u2, layer), vec2(dx[me.y], dx[me.z]), vec2(dy[me.y], dy[me.z])).rg * 2.0 - 1.0;
		vec3 tilt = vec3(0.0); tilt[ma.y] += t1.x * w.x; tilt[ma.z] += t1.y * w.x; tilt[me.y] += t2.x * w.y; tilt[me.z] += t2.y * w.y;
		float far = clamp(1.0 - length(dx + dy) * 1.2, 0.0, 1.0);
		n = normalize(n + (mat3(VIEW_MATRIX) * (MODEL_NORMAL_MATRIX * tilt)) * amount * far);
		col *= mix(vec3(1.0), d.rgb * 2.0, amount);
		rough += (d.a - 0.5) * 1.4 * amount;
	}
	rough = clamp(rough + rough_add, 0.045, 1.0);
	// a bump smaller than a pixel still scatters light: keeps edges from sparkling
	vec3 ddn = fwidth(n); rough = sqrt(clamp(rough * rough + min(0.18, dot(ddn, ddn) * 0.35), 0.0, 1.0));
	ALBEDO = col * tint.rgb * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(rough, 0.08, wet); METALLIC = orm.b; SPECULAR = shine; AO = orm.r; AO_LIGHT_AFFECT = 0.25; NORMAL = n;
}
