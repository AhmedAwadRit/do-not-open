class_name Desk
extends RefCounted
## The moving metal of the desk: ten covers, the isolator, the lever that lies down, the slats, the laths over the eye, the year's split flaps, the reels.
## The rules (core/panels.gd) say how far open a cover is: 0, AJAR, 1. This says how it gets there: the catch, the start, the way, the stop, the last tremble.
##
## Room calls three things:  desk.build(self) once after _spots();  desk.update(dt) at the end of sync();  nothing else.
## Everything that makes a noise is told by moment(id, what, at):  catch, start, tick, stop, settle  (tick: one slat, one screw, one key).

signal moment(id: String, what: String, at: Vector3)

const IDS := ["shape", "array", "colour", "keys", "year", "lid", "eye", "reset", "logger", "line"]
## sec: the way from shut to open. ajar: how much of the way "the catch has let go" looks like. bounce: how far it comes back from its stop.
## lag: time between the catch and the first movement. ease: how the hand or the spring moves it.
const MOVE := {
	shape = {sec = 1.4, ajar = 0.10, bounce = 0.006, lag = 0.10, ease = "push"},
	array = {sec = 0.8, ajar = 0.036, bounce = 0.020, lag = 0.09, ease = "lift"},
	colour = {sec = 1.6, ajar = 0.040, bounce = 0.012, lag = 0.12, ease = "motor"},
	keys = {sec = 0.7, ajar = 0.12, bounce = 0.05, lag = 0.05, ease = "spring"},
	year = {sec = 0.9, ajar = 0.11, bounce = 0.012, lag = 0.10, ease = "push"},
	lid = {sec = 0.6, ajar = 0.045, bounce = 0.030, lag = 0.08, ease = "lift"},
	eye = {sec = 1.1, ajar = 0.027, bounce = 0.006, lag = 0.14, ease = "push"},
	reset = {sec = 0.25, ajar = 0.114, bounce = 0.10, lag = 0.03, ease = "spring"},
	logger = {sec = 0.5, ajar = 0.060, bounce = 0.0, lag = 0.07, ease = "damped"},
	line = {sec = 0.8, ajar = 0.12, bounce = 0.0, lag = 0.08, ease = "motor"},
}
const SCREW_TIME := 0.3
const ARRAY_DEG := 110.0
const LID_DEG := 105.0
const RESET_DEG := 105.0 ## 150 in the first plan, but then it lies on the round plate marked LINE
const LOGGER_DEG := 75.0
const LEVER_DOWN := 1.5
const FLAP_MAX := 1.50 ## the lid that says DON'T stops before it reaches the plate that leans behind it

var room: Room
var g: GameRules
var pose := {} ## id -> how far open it is drawn, 0..1
var jobs := {} ## id -> {from, to, t, T, lag, said}
var screws := 0.0 ## 0 tight, 1 a quarter turned
var t := 0.0
var digits := []
var glyphs := []
var lever_home := Transform3D.IDENTITY
var only: Array[Dictionary] = [] ## touch areas: {area, id, open}
var ticks := {}
var rec: MeshInstance3D
var needle: Node3D


# ------------------------------------------------------------------ once
func build(r: Room) -> void:
	room = r; g = r.g
	lever_home = room.home("reset")
	for id: String in IDS: pose[id] = 0.0
	_flaps(); _needle(); _touch(); _legends()
	for o: Node in [r.placed.gold, rec, needle, r.n.disp_year]: # what glows or moves here must not be kept in the bounced light (tests/voxels.tscn)
		for mi: Node in [o] + o.find_children("*", "MeshInstance3D", true, false):
			if mi is GeometryInstance3D: mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	g.panel.connect(move)
	g.reset_done.connect(snap)
	snap()


## The desk as the rules have it, without any movement: a new night, a loaded save, covers switched off.
func snap() -> void:
	jobs.clear(); ticks.clear()
	for id: String in IDS: pose[id] = _shown(id, _wanted(id))
	screws = 1.0 if pose.lid > 0.0 else 0.0
	for d: Dictionary in digits: d.t = 1.0
	_draw_all()


func _wanted(id: String) -> float:
	return float(g.state.panels.get(id, 0.0)) if g.panels else 1.0


## 0, AJAR, 1 in the rules is 0, "a finger open", 1 on the desk.
func _shown(id: String, v: float) -> float:
	var a: float = MOVE[id].ajar
	return v / Panels.AJAR * a if v <= Panels.AJAR else a + (1.0 - a) * (v - Panels.AJAR) / (1.0 - Panels.AJAR)


# ------------------------------------------------------------------ a cover moves
func move(id: String, to: float, how := "hand") -> void:
	var m: Dictionary = MOVE[id]; var from: float = pose[id]; var target := _shown(id, to); var way := absf(target - from)
	if way < 0.0005: return
	var lag: float = m.lag
	if id == "lid" and to > 0.0 and screws < 1.0: lag += SCREW_TIME # the screws come first
	if how == "drill" or how == "hold": lag += 0.05
	var sec: float = m.sec * maxf(0.22, sqrt(way)) * (0.85 if to < from else 1.0)
	jobs[id] = {from = from, to = target, t = 0.0, T = sec, lag = lag, said = 0, how = how}
	ticks[id] = _count(id, from)


## Where the hand, the spring or the motor has got to, for 0..1 of the time.
func _curve(kind: String, x: float) -> float:
	match kind:
		"push": return x * x * (3.0 - 2.0 * x) # taken along, let go
		"lift": return 1.0 - pow(1.0 - x, 2.2) if x > 0.12 else x * x * 17.06 # heavy at first, then it goes over
		"motor": return clampf((x - 0.5 * (1.0 - cos(x * TAU)) * 0.04) * 1.0, 0.0, 1.0) # even
		"spring": return 1.0 - pow(1.0 - x, 3.0)
		"damped": return 1.0 - exp(-4.2 * x) * (1.0 - x)
	return x


## The noises on the way: how many slats, keys or half turns have gone by.
func _count(id: String, x: float) -> int:
	match id:
		"shape": return int(minf(x, 0.99) * 10.0) # the last tremble at the stop is not a slat
		"keys": return int(_key(0, x) > 0.5) + int(_key(1, x) > 0.5) + int(_key(2, x) > 0.5)
		"line": return int(x > 0.42) + int(x > 0.62)
	return 0


func _step(id: String, dt: float) -> void:
	var j: Dictionary = jobs[id]; var m: Dictionary = MOVE[id]; j.t += dt
	var u: float = j.t - j.lag; var way: float = j.to - j.from
	if j.said == 0: _say(id, "catch"); j.said = 1
	if id == "lid" and way > 0.0 and screws < 1.0:
		var before := screws; screws = minf(1.0, screws + dt / SCREW_TIME)
		if before == 0.0: _say(id, "tick")
	if u < 0.0: # the catch lets go: the metal jumps a hair and hangs
		pose[id] = j.from + signf(way) * minf(absf(way), 0.004) * sin(clampf(j.t / j.lag, 0.0, 1.0) * PI) * 0.5; return
	if j.said == 1: _say(id, "start"); j.said = 2
	if u < j.T:
		pose[id] = j.from + way * _curve(m.ease, u / j.T)
	else: # it is there. It comes back a little and trembles
		if j.said == 2: _say(id, "stop"); j.said = 3
		var v: float = u - j.T; var b: float = m.bounce * minf(1.0, absf(way) * 2.0) * exp(-v * 14.0) * absf(sin(v * 26.0))
		pose[id] = j.to - signf(way) * b
		if v > 0.45: pose[id] = j.to; _say(id, "settle"); jobs.erase(id)
	var c := _count(id, pose[id])
	if c != ticks.get(id, c): _say(id, "tick")
	ticks[id] = c


func _say(id: String, what: String) -> void: moment.emit(id, what, where(id))


## The middle of a cover's well, in the room.
static func where(id: String) -> Vector3:
	var w: Array = Panels.LIST[id].well
	return Room.desk_at((w[0] + w[2]) * 0.5, (w[1] + w[3]) * 0.5, 0.0).origin


# ------------------------------------------------------------------ every frame, after the room has put its own things in place
func update(dt: float) -> void:
	t += dt
	for id: String in jobs.keys(): _step(id, dt)
	_draw_all(); _small(dt); _gate()


func _turn(id: String, axis: Vector3, a: float) -> void: room.n[id].transform = room.home(id) * Transform3D(Basis(axis, a), Vector3.ZERO)
func _shift(id: String, d: Vector3) -> void: room.n[id].transform = room.home(id).translated_local(d)
static func _smooth(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)


func _draw_all() -> void:
	_slats(pose.shape); _lid_array(pose.array)
	_turn("pn_colour", Vector3.RIGHT, PI * pose.colour)
	for i in 3: _shift("pn_keys_%d" % (i + 1), Vector3(0, 0.030 * _key(i, pose.keys), 0))
	_shift("pn_year", Vector3(0, 0, 0.21 * pose.year))
	_turn("pn_lid", Vector3.RIGHT, -deg_to_rad(LID_DEG) * pose.lid)
	for i in 2: _turn("pn_lid_s%d" % (i + 1), Vector3.UP, -PI / 2 * _smooth(0.0, 1.0, clampf(screws * 1.35 - i * 0.35, 0.0, 1.0)))
	_leaves(pose.eye)
	_turn("pn_reset", Vector3.BACK, deg_to_rad(RESET_DEG) * pose.reset)
	room.n.reset.set_meta("home", lever_home * Transform3D(Basis(Vector3.RIGHT, LEVER_DOWN * (1.0 - _smooth(0.25, 0.85, pose.reset))), Vector3.ZERO))
	if not room.pressed.has("reset"): room.n.reset.transform = room.home("reset")
	_turn("pn_logger", Vector3.RIGHT, -deg_to_rad(LOGGER_DEG) * pose.logger)
	var x: float = pose.line; var away := _smooth(0.60, 1.0, x) # turns, sinks, and goes under the counter
	room.n.pn_line.transform = room.home("pn_line").translated_local(Vector3(0, -0.0185 * _smooth(0.40, 0.60, x), -0.126 * away)) * Transform3D(Basis(Vector3.UP, -PI / 2 * _smooth(0.0, 0.45, x)), Vector3.ZERO)


## One after the other, .15 s apart; at AJAR all three stand a little proud.
func _key(i: int, x: float) -> float:
	var a: float = MOVE.keys.ajar
	if x <= a: return x
	var lag := 0.21; return a + (1.0 - a) * clampf((x - a) / (1.0 - a) * (1.0 + 2.0 * lag) - i * lag, 0.0, 1.0 if x <= 1.0 else x)


## A place on the way of a band: flat for `flat` metres, round a corner of radius r, then straight down. Returns how far along and how deep.
static func _band(q: float, flat: float, r: float) -> Vector2:
	if q <= flat: return Vector2(q, 0.0)
	var a := (q - flat) / r
	if a < PI / 2: return Vector2(flat + sin(a) * r, -(1.0 - cos(a)) * r)
	return Vector2(flat + r, -r - (q - flat - r * PI / 2))


## Ten slats on two bands. Each is stiff; both its long edges stay on the way.
func _slats(x: float) -> void:
	var s := x * 0.2835; var h := 0.0143
	for i in 10:
		var c := 0.0145 + i * 0.029 + s; var a := _band(c - h, 0.2885, 0.0165); var b := _band(c + h, 0.2885, 0.0165); var m := (a + b) * 0.5
		room.n["sl_%d" % i].transform = Transform3D(Basis(Vector3.RIGHT, atan2(b.y - a.y, b.x - a.x)), Vector3(0, m.y, 0.145 - m.x))


## The big plate, and the stay whose foot runs along the rail.
func _lid_array(x: float) -> void:
	var a := deg_to_rad(ARRAY_DEG) * x; _turn("pn_array", Vector3.BACK, a)
	var pu := -1.0385 + 0.170 * cos(a) - 0.0016 * sin(a); var pw := 0.0012 + 0.170 * sin(a) + 0.0016 * cos(a); var fall := pw - 0.0028; var run := sqrt(maxf(0.0, 0.210 * 0.210 - fall * fall))
	room.n.pn_array_stay.transform = Room.desk_at(pu, 0.0250, pw) * Transform3D(Basis(Vector3.BACK, atan2(-fall, run)), Vector3.ZERO)


## Two leaves, each in two halves: the inner one goes under the outer one and then takes it along.
func _leaves(x: float) -> void:
	var d := 0.1475 * x; var e := maxf(0.0, d - 0.0725)
	for q in [["l", -1.0], ["r", 1.0]]: _shift("ev_%s1" % q[0], Vector3(q[1] * d, 0, 0)); _shift("ev_%s2" % q[0], Vector3(q[1] * e, 0, 0))


## The room draws the shutter by squeezing it. These are laths on a band: they bend down at the side of the well.
func _laths() -> void:
	var sh: float = room.k.get("shutter", 0.0) * 0.1450; var h := 0.0148
	for q in [["l", -1.0], ["r", 1.0]]:
		room.n["shutter_" + q[0]].transform = room.home("shutter_" + q[0])
		for k in 5:
			var c := 0.015 + k * 0.030 + sh; var a := _band(c - h, 0.1545, 0.0085); var b := _band(c + h, 0.1545, 0.0085); var m := (a + b) * 0.5
			room.n["lath_%s%d" % [q[0], k]].transform = Transform3D(Basis(Vector3.BACK, atan2(b.y - a.y, b.x - a.x) * q[1]), Vector3(q[1] * m.x, m.y - 0.0025, 0))


# ------------------------------------------------------------------ what is not a cover
func _small(dt: float) -> void:
	var s := g.state; var power: bool = s.power.console
	_laths()
	_turn("flap", Vector3.RIGHT, -minf(FLAP_MAX, room.k.get("flap", 0.0) / 1.9 * FLAP_MAX))
	_turn("mains", Vector3.UP, -PI / 2 * room.glide("mains", 0.0 if power else 1.0, 16, dt))
	_turn("cctv_knob", Vector3.UP, room.k.get("knob", 0.0))
	room.n.knob_stop.visible = not s.tags.get("ch5", false)
	_turn("linebox", Vector3.UP, room.glide("linebox", {OUT = PI / 2, WORKS = 0.0, THRU = -PI / 2}.get(s.get("line"), PI / 2), 15, dt))
	var lit: Material = Mats.get_mat("g_amber"); var off: Material = Mats.get_mat("m_roman")
	for i in 3: room._paint("rm_%d" % (i + 1), lit if power and _key(i, pose.keys) > 0.95 else off)
	if power:
		for i in 2: room.n["reel_%d" % i].rotate_object_local(Vector3.UP, -dt * (2.1 if i == 0 else 1.5))
	needle.rotation.y = lerpf(needle.rotation.y, (0.42 + 0.35 * sin(t * 1.7) * sin(t * 0.63) + 0.10 * sin(t * 9.1)) if power else 0.80, 1.0 - exp(-dt * 9.0))
	rec.visible = power and fmod(t, 2.0) < 1.9
	room.labels.year.visible = false
	_shift("gold_plug", Vector3(0, -0.052 * _smooth(0.0, 0.35, room.k.get("gold", 0.0)), 0))
	_count_years(dt)


# ------------------------------------------------------------------ the year: four split flaps
## Cards from the drawn sheet S_desk, halves of 36 x 54 mm. A leaf falls; its front shows the old figure's top, its back the new one's bottom.
func _flaps() -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/S_desk.json")); var zero: Dictionary = map.d0
	for i in 10:
		var r: Dictionary = map["d%d" % i]; var m: StandardMaterial3D = Mats.get_mat("S_desk").duplicate()
		m.uv1_offset = Vector3(r.u0 - zero.u0, -(r.v0 - zero.v0), 0); glyphs.append(m)
	var top := _card(zero, true, false); var bottom := _card(zero, false, false); var back := _card(zero, false, true)
	for i in 4:
		var at := Node3D.new(); room.n.disp_year.add_child(at); at.position = Vector3((i - 1.5) * 0.040, 0.0022, 0)
		var d := {now = -1, to = -1, t = 1.0, top = _show(at, top), bottom = _show(at, bottom), leaf = Node3D.new(), front = null, back = null}
		at.add_child(d.leaf); d.leaf.position.y = 0.0010; d.front = _show(d.leaf, top); d.back = _show(d.leaf, back); digits.append(d)


func _show(p: Node3D, m: Mesh) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(i); return i


## Half a card lying on the desk. under: the back of the leaf, which is read once it has fallen over.
func _card(r: Dictionary, upper: bool, under: bool) -> ArrayMesh:
	var w := 0.0170; var h := 0.0255; var gap := 0.0005; var mid: float = 1.0 - (r.v0 + r.v1) * 0.5; var v0: float = 1.0 - r.v1 if upper else mid; var v1: float = mid if upper else 1.0 - r.v0
	var z0 := -h if upper else gap; var z1 := -gap if upper else h; var y := 0.0; var up := Vector3.UP
	var p := [Vector3(-w, y, z0), Vector3(w, y, z0), Vector3(w, y, z1), Vector3(-w, y, z1)]
	if under: p = p.map(func(q: Vector3) -> Vector3: return Vector3(q.x, -q.y - 0.0004, -q.z)); up = Vector3.DOWN
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array(p); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([up, up, up, up]); a[Mesh.ARRAY_TANGENT] = PackedFloat32Array([1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(r.u0, v0), Vector2(r.u1, v0), Vector2(r.u1, v1), Vector2(r.u0, v1)]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m


func _count_years(dt: float) -> void:
	var text := "%04d" % int(g.state.year)
	for i in 4:
		var d: Dictionary = digits[i]; var want := text.unicode_at(i) - 48
		if d.now < 0: d.now = want; d.to = want; d.t = 1.0; _faces(d)
		if d.t >= 1.0 and d.now != want: d.to = want; d.t = 0.0; _faces(d); moment.emit("year", "flap", d.leaf.global_position)
		if d.t < 1.0:
			d.t += dt / 0.13
			if d.t >= 1.0: d.t = 1.0; d.now = d.to; _faces(d)
		d.leaf.rotation.x = PI * minf(1.0, d.t * d.t) if d.t < 1.0 else 0.0


func _faces(d: Dictionary) -> void:
	d.top.set_surface_override_material(0, glyphs[d.to]); d.bottom.set_surface_override_material(0, glyphs[d.now]); d.front.set_surface_override_material(0, glyphs[d.now]); d.back.set_surface_override_material(0, glyphs[d.to]); d.leaf.visible = d.now != d.to


## The figures on the keys are thin and the torch is bright: the same ink, but more of it.
func _legends() -> void:
	var ink: BaseMaterial3D = Mats.get_mat("pr_ink").duplicate(); ink.albedo_color = Color(0.34, 0.34, 0.34)
	for id: String in ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "star"]:
		for o: Node in [room.n["key_" + id]] + room.n["key_" + id].find_children("*", "MeshInstance3D", true, false):
			var mi := o as MeshInstance3D
			if mi == null or mi.mesh == null: continue
			for i in mi.mesh.get_surface_count():
				var m := mi.get_active_material(i)
				if m == Mats.get_mat("pr_ink"): mi.set_surface_override_material(i, ink)


## The recorder's meter and its lamp.
func _needle() -> void:
	needle = Node3D.new(); room.add_child(needle); needle.transform = Room.desk_at(-0.394, -0.2405, -0.0264); var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.0007, 0.0004, 0.030); m.mesh = b; m.position.z = -0.019; m.material_override = Mats.flat(Color(0.02, 0.02, 0.02), 0.4); needle.add_child(m)
	rec = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.0028; s.height = 0.0050; s.radial_segments = 12; s.rings = 6; rec.mesh = s; rec.material_override = Mats.get_mat("g_red"); room.add_child(rec); rec.transform = Room.desk_at(-0.3455, -0.219, -0.0365)


# ------------------------------------------------------------------ what can be touched
## A cover that is shut is touched anywhere. Once it is open only its own metal or its edge is, so that it does not lie over what it has uncovered.
func _touch() -> void:
	for id: String in IDS:
		if id == "logger": continue
		var w: Array = Panels.LIST[id].well; _area(id, null, false, [w[0], w[1], w[2], w[3]], 0.006, 0.016)
	var L: Array = Panels.LIST.logger.well; var mu: float = (L[0] + L[2]) * 0.5; var mv: float = (L[1] + L[3]) * 0.5
	_area("logger", 1, false, [L[0], mv, mu, L[3]], 0.004, 0.012); _area("logger", 2, false, [mu, mv, L[2], L[3]], 0.004, 0.012); _area("logger", 3, false, [L[0], L[1], mu, mv], 0.004, 0.012); _area("logger", 4, false, [mu, L[1], L[2], mv], 0.004, 0.012)
	# open: the edge the slats went under, the plates that stand up, the labels beside what cannot be held any more
	_area("shape", null, true, [0.455, -0.022, 0.745, 0.012], 0.004, 0.016); _area("eye", null, true, [-0.560, 0.0575, -0.400, 0.0780], 0.004, 0.010); _area("keys", null, true, [-0.246, 0.334, -0.020, 0.352], 0.004, 0.010); _area("line", null, true, [-0.300, -0.203, -0.190, -0.180], 0.004, 0.010); _area("year", null, true, [0.050, -0.285, 0.390, -0.090], 0.026, 0.014)
	_area("colour", null, true, [0.480, 0.309, 0.735, 0.338], 0.004, 0.010)
	for q in [["array", "pn_array"], ["lid", "pn_lid"], ["reset", "pn_reset"], ["logger", "pn_logger"]]: _keep(room.spot("pn_" + q[0], q[1], null, 0.004), q[0], true)
	room.spot("mains", "mains", null, 0.012); room.spot("logger", "logger", null, 0.006); room.spot("yearslip", "slip", null, 0.003)
	for q in [["OUT", -0.0345, 0.0], ["WORKS", 0.0, 0.0330], ["THRU", 0.0345, 0.0]]:
		var o := _at(-0.245 + q[1], -0.265 + q[2], -0.040); room.spot("linebox", o, q[0], 0.0, Vector3(0.034 if q[2] == 0.0 else 0.050, 0.016, 0.052 if q[2] == 0.0 else 0.026), Vector3(0, 0, 0.0))
	room.spot("linebox", "linebox", null, 0.0)


func _at(u: float, v: float, w: float) -> Node3D: var o := Node3D.new(); room.add_child(o); o.transform = Room.desk_at(u, v, w); return o
func _area(id: String, arg, open: bool, w: Array, h: float, thick: float) -> void: _keep(room.spot("pn_" + id, _at((w[0] + w[2]) * 0.5, (w[1] + w[3]) * 0.5, h), arg, 0.0, Vector3(w[2] - w[0], thick, w[3] - w[1])), id, open)
func _keep(a: Area3D, id: String, open: bool) -> void: only.append({area = a, id = id, open = open})


## After Room.refresh_spots(): the rules say what exists, this says what a hand can reach while the metal is still moving.
func _gate() -> void:
	if not g.panels: return
	for o: Dictionary in only:
		if o.open != (_wanted(o.id) >= 1.0): o.area.collision_layer = 0
	for id: String in jobs:
		if pose[id] > 0.85: continue
		for spot: String in Panels.LIST[id].covers:
			for a: Area3D in room.spot_areas.get(spot, []): a.collision_layer = 0


# ------------------------------------------------------------------ for channel five
## What the eye in the desk sees: whoever leans over it, and the underside of the monitor's shelf. For a Camera3D, fov about 75.
static func eye_view() -> Transform3D:
	var at := Room.desk_at(-0.48, 0.20, -0.022).origin
	return Transform3D(Basis.looking_at(Vector3(0.16, 0.86, -0.36), Vector3(0, 0.38, 0.92)), at)
