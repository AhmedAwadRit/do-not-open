class_name Eye
extends Node3D
## An eye that is alive. Its middle is this node's origin and it faces +z; the inner corner is at +x (mirror = true: at -x).
##   var e := Eye.new(); add_child(e); e.build(0.24)      radius of the ball in metres (a real one is 0.012)
##   e.look(point)     world point to look at: it jumps there after a moment, then follows
##   e.light(0..1)     how much light falls on it: the pupil answers late, closes fast and opens slowly
##   e.recognise()     it has understood who you are: it stops moving and the pupil opens
##   e.blink()   e.open = 0..1.3 (0 closed, 1 normal, more = staring)   e.glint(world point, radius, strength): what it mirrors

const LAG := 0.19 ## seconds between seeing something move and moving
var radius := 0.24
var open := 1.0
var red := 1.3
var alive := true ## moves on its own; false = only what you tell it
var blinks := true
var known := false ## recognised you
var gaze := Vector2.ZERO ## where it looks now: right, up (radians)
var want := Vector2.ZERO
var pupil := 0.36
var ball: Node3D
var mats: Array[ShaderMaterial] = []
var m_ball: ShaderMaterial
var m_iris: ShaderMaterial
var m_film: ShaderMaterial
var _target := Vector3.INF
var _bright := 0.35
var _seen := 0.35 ## the brightness the nerve knows about, a little late
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _sac := 1.0
var _sac_d := 0.03
var _due := 0.0
var _fix := 0.6
var _micro := 0.4
var _drift := Vector2.ZERO
var _blink := -1.0
var _next := 2.5
var _t := 0.0
var _know := 0.0
var _lid := Vector2.ZERO
var rng := RandomNumberGenerator.new()

static func _mat(shader: String, maps := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % shader)
	for k in maps: m.set_shader_parameter(k, Mats.tex(maps[k]) if maps[k] is String else maps[k])
	return m

func build(radius_ := 0.24, mirror := false) -> Eye:
	radius = radius_; rng.randomize(); var root: Node3D = load("res://assets/models/eye.glb").instantiate(); add_child(root); root.scale = Vector3(-radius if mirror else radius, radius, radius); ball = Node3D.new(); root.add_child(ball)
	m_ball = _mat("eye", {white_map = "eye_white", iris_map = "eye_iris", look = Vector3(0, 0, 1), up_hint = Vector3.UP, film = 0.0, lids = 1.0}); m_film = _mat("film"); m_iris = _mat("iris", {iris_map = "eye_iris"})
	var lids := _mat("lids", {col_map = "eye_lids_col", nrm_map = "eye_lids_nrm", pore_map = "skin_nrm"}); var lash := _mat("lids", {hair = 1.0}); var wet := _mat("lids", {col_map = "eye_lids_col", nrm_map = "eye_lids_nrm", pore_map = "skin_nrm", white_map = "eye_white", raw = 1.0}); var tears := _mat("film", {lids = 1.0, rough = 0.10, uneven = 0.006})
	mats = [m_ball, m_film, m_iris, lids, lash, wet, tears]; var by := {eye_ball = m_ball, eye_film = m_film, eye_iris = m_iris, eye_lids = lids, eye_lashes = lash, eye_caruncle = wet, eye_tears = tears}
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = by[String(mi.name)]
		if mi.name in ["eye_ball", "eye_film", "eye_iris"]: mi.reparent(ball, false)
		if mi.name in ["eye_film", "eye_tears"]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.name == "eye_iris": mi.visible = false
	_apply(); return self

## Only the ball with its lids shut out of sight, for eyes without a face.
func bare() -> Eye:
	for mi: MeshInstance3D in find_children("eye_*", "MeshInstance3D", true, false): if mi.name in ["eye_lids", "eye_lashes", "eye_caruncle", "eye_tears"]: mi.visible = false
	m_ball.set_shader_parameter("lids", 0.0); return self

## 0 = Low: the iris is a plain funnel seen through a clear cornea. Above that the light is bent for real.
func set_quality(q: int) -> void: for mi: MeshInstance3D in find_children("eye_iris", "MeshInstance3D", true, false): mi.visible = q == 0; m_ball.set_shader_parameter("hollow", 1.0 if q == 0 else 0.0)

func look(point: Vector3) -> void: _target = point
func light(amount: float) -> void: _bright = clampf(amount, 0.0, 1.0)
func recognise() -> void:
	if known: return
	known = true; _know = 0.0
func forget() -> void: known = false
func blink() -> void: if _blink < 0.0: _blink = 0.0
func glint(at: Vector3, size: float, strength: float, color := Color.WHITE) -> void: m_film.set_shader_parameter("catch_at", at); m_film.set_shader_parameter("catch_r", size); m_film.set_shader_parameter("catch_e", strength); m_film.set_shader_parameter("catch_c", color)

## Behind the door viewer. `at` is where the glass is; call door() every frame with how long you have been looking and where the pointer is (0..1).
static func behind_door(into: Node3D, at: Vector3) -> Eye:
	var e := Eye.new(); into.add_child(e); e.position = at; e.build(0.24); e.blinks = false; e.rng.seed = 11
	var l := OmniLight3D.new(); l.omni_range = 2.2; l.light_energy = 0.55; l.light_color = Color(0.86, 1.0, 0.92); l.light_size = 0.05; l.shadow_enabled = true; l.shadow_blur = 1.6; l.shadow_bias = 0.01; l.shadow_normal_bias = 0.3; e.add_child(l); l.position = Vector3(0.17, 0.26, 0.74)
	e.glint(at + Vector3(-0.10, 0.10, 0.80), 0.070, 0.30, Color(1.0, 0.86, 0.62)); return e
## At first you only see black: its pupil is on the glass. It draws back, looks about, draws back again, finds you, and comes closer.
func door(p: float, aim: Vector2, cam: Camera3D) -> void:
	var a := aim - Vector2(0.5, 0.5); var d := 0.285 + 0.215 * smoothstep(0.7, 2.6, p) + 0.25 * smoothstep(5.6, 7.0, p) - 0.17 * smoothstep(9.2, 14.0, p); var side := Vector3(a.x * 0.10, -a.y * 0.07, 0.0)
	cam.global_transform = Transform3D(Basis(Vector3.UP, a.x * 0.10) * Basis(Vector3.RIGHT, a.y * 0.07), global_position + Vector3(0, 0, d) + side + Vector3(sin(_t * 0.8), cos(_t * 1.1), 0) * 0.0016); cam.fov = 58.0; light(0.15 + 0.35 * smoothstep(0.7, 2.6, p))
	if p > 8.4: look(cam.global_position); recognise()
	elif p > 2.4: var i := int(p / 0.93); look(global_position + Vector3(sin(i * 2.4) * 0.30, cos(i * 3.7) * 0.13 - 0.02, 0.8) + side)
	else: look(global_position + Vector3(0, 0, 1))

func _angles(p: Vector3) -> Vector2: var v := (global_transform.orthonormalized().affine_inverse() * p); return Vector2(atan2(v.x, maxf(0.001, v.z)), atan2(v.y, Vector2(v.x, maxf(0.001, v.z)).length()))

## The peak speed grows with the distance, the time by about 2.2 ms per degree on top of 21 ms.
func _jump(to: Vector2) -> void: _from = gaze; _to = to; _sac = 0.0; _sac_d = 0.021 + 0.0022 * rad_to_deg(_from.distance_to(_to))

func _process(dt: float) -> void: update(dt)
func update(dt: float) -> void:
	if ball == null: return
	_t += dt; var still := smoothstep(0.05, 0.35, _know); _know = minf(3.0, _know + dt) if known else 0.0
	if _target != Vector3.INF: want = _angles(_target)
	want = Vector2(clampf(want.x, -0.72, 0.72), clampf(want.y, -0.62, 0.52))
	# jumps and following
	if _sac < 1.0:
		_sac = minf(1.0, _sac + dt / _sac_d); var k := _sac; k = 1.0 - pow(1.0 - k, 2.6) * (1.0 + 1.6 * k); gaze = _from.lerp(_to, k)
		if _sac >= 1.0: _due = 0.0; _fix = rng.randf_range(0.35, 1.3)
	elif alive:
		var err := want - gaze; var far := err.length()
		if far > 0.030: _due += dt
		else: _due = 0.0; gaze += err * (1.0 - exp(-dt * 7.0)) * (1.0 - 0.6 * still) # slow following
		if _due > LAG: _jump(gaze + err * rng.randf_range(0.90, 1.0)); _due = 0.0
		_fix -= dt; _micro -= dt
		if _micro < 0.0 and still < 0.5: _micro = rng.randf_range(0.35, 1.1); _jump(want + Vector2(rng.randfn(0.0, 0.0065), rng.randfn(0.0, 0.005)))
		if _fix < 0.0 and still < 0.5: _fix = rng.randf_range(0.9, 2.8); _jump(want + Vector2(rng.randfn(0.0, 0.055), rng.randfn(0.0, 0.035))) # looks you over
	else: gaze = want
	_drift = Vector2(sin(_t * 1.9) + sin(_t * 3.1 + 1.0), sin(_t * 2.3 + 2.0) + sin(_t * 1.3)) * 0.0011 * (1.0 - still)
	# the pupil hears about the light a fifth of a second late
	_seen += (_bright - _seen) * (1.0 - exp(-dt / 0.20)); var p := lerpf(0.58, 0.235, pow(_seen, 0.55)) + 0.010 * sin(_t * 1.1) + 0.007 * sin(_t * 2.7 + 1.0)
	if known: p = lerpf(p, 0.72, smoothstep(0.22, 0.9, _know))
	pupil += (p - pupil) * (1.0 - exp(-dt / (0.16 if p < pupil else (0.30 if known else 0.85))))
	# blinking: shut in 0.08 s, open again in 0.25
	if alive and blinks and not known: _next -= dt
	if _next < 0.0: _next = rng.randf_range(2.2, 6.5); blink()
	var b := 0.0
	if _blink >= 0.0:
		_blink += dt; b = smoothstep(0.0, 0.085, _blink) if _blink < 0.085 else (1.0 if _blink < 0.115 else exp(-(_blink - 0.115) / 0.062))
		if _blink > 0.55: _blink = -1.0; b = 0.0
	var w := clampf(1.0 - open, -0.4, 1.0) - 0.14 * still; var up := w - gaze.y * (0.95 if gaze.y < 0.0 else 0.55) + 0.02 * sin(_t * 0.9); var lo := maxf(w, w * 0.4) * 0.9 + gaze.y * 0.35
	_lid = Vector2(lerpf(minf(up, 1.0), 1.02, b), lerpf(minf(lo, 1.0), 1.02, b)); _apply(b)

func _apply(b := 0.0) -> void:
	var g := gaze + _drift + Vector2(0.02, -0.035) * b; var B := Basis(Vector3.UP, g.x) * Basis(Vector3.RIGHT, -g.y); ball.basis = B; ball.position.z = -0.03 * b
	m_ball.set_shader_parameter("pupil", pupil); m_iris.set_shader_parameter("pupil", pupil); m_ball.set_shader_parameter("turned", B); m_ball.set_shader_parameter("red", red)
	for m in mats: m.set_shader_parameter("shut", _lid); m.set_shader_parameter("gaze", B * Vector3(0, 0, 1))
