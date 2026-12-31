shader_type spatial;
render_mode specular_schlick_ggx;
// An eye that gives the light back. The ball is its own size; +z is where it looks.
uniform float pupil = 0.45; // 0: a slit, 1: all black
varying vec3 p;

void vertex() { p = normalize(VERTEX); }

void fragment() {
	vec3 v = normalize((inverse(MODEL_NORMAL_MATRIX) * (inverse(mat3(VIEW_MATRIX)) * VIEW)));
	vec2 a = p.xy - v.xy * 0.10 * (1.0 - length(p.xy)); // the iris lies behind the glass
	float r = length(a); float ring = atan(a.y, a.x);
	float slit = length(vec2(a.x / mix(0.10, 0.62, pupil), a.y / 0.70)); float hole = 1.0 - smoothstep(0.92, 1.05, slit);
	float ray = 0.5 + 0.5 * sin(ring * 46.0 + sin(ring * 13.0) * 2.0);
	vec3 iris = mix(vec3(0.40, 0.42, 0.06), vec3(0.62, 0.36, 0.05), smoothstep(0.75, 0.30, r)) * (0.65 + 0.45 * ray) * (1.0 - 0.75 * smoothstep(0.80, 0.93, r));
	ALBEDO = mix(iris, vec3(0.004), hole) * step(0.0, p.z);
	ROUGHNESS = 0.05; SPECULAR = 0.7;
	BACKLIGHT = vec3(hole, 0.0, 0.0);
}

void light() {
	float back = pow(clamp(dot(normalize(LIGHT), VIEW), 0.0, 1.0), 90.0); // the lamp is where you are
	vec3 lc = LIGHT_COLOR * ATTENUATION; float d = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += lc * d / PI;
	SPECULAR_LIGHT += lc * back * d * BACKLIGHT.r * vec3(0.35, 0.95, 0.42) * 1.3;
	vec3 h = normalize(LIGHT + VIEW); SPECULAR_LIGHT += lc * pow(clamp(dot(NORMAL, h), 0.0, 1.0), 900.0) * 6.0 * d;
}
