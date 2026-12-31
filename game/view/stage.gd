class_name Stage
extends Node3D
## Plays each ending as a short scene in the live room, then hands over to the report.

const DOOR := Vector3(0, 1.42, 2.0)
const LIFT := Vector3(-2.2, 1.4, 0.8)
const FAR := Vector3(0, 0, 40) ## where scenes outside the room are built
var room: Room
var you: Player
var ui: UI
var snd: Audio
var env: Environment
var g: GameRules
var active := false
var done := false
var id := ""
var T := 0.0
var base := Transform3D()
var shake := 0.0
var bob := 0.0 ## a floor that hums
var fov := 0.0
var grain := 0.022 ## what the settings ask for
var D: Chamber ## what is put into the room for this ending
var ch: Chamber ## what is behind the door
var jobs := []
var ticks: Array[Callable] = []
var token := 0
var on_card := Callable()
var spot_max := 0.0
var spot_k := 0.0
var hide_hands := false
var undo: Array[Callable] = []

## Endings with a scene of their own: one file per drawer in view/scenes/, one function per ending, named like the ending.
## It gets this stage as `st` and is free to do anything with it. An ending without one is played from its table (cam, fx, door, fade).
const SCENES := "res://view/scenes/"
static var directors := {} ## ending -> script
var director: RefCounted
signal moment(what: String) ## "reveal", "key", "peak", "resolve": where the review pictures are taken
func mark(what: String) -> void: moment.emit(what)
static func find_directors() -> void:
	if directors.size(): return
	directors["-"] = null
	for f in ResourceLoader.list_directory(SCENES):
		if not f.ends_with(".gd"): continue
		var sc: GDScript = load(SCENES + f) if ResourceLoader.exists(SCENES + f) else null
		if sc == null or not sc.can_instantiate(): push_warning("scenes: " + f + " is missing or broken"); continue # its endings play the plain version, all others go on
		for m in sc.get_script_method_list(): if not String(m.name).begins_with("_"): directors[String(m.name).trim_suffix("_")] = sc # signal_: "signal" itself is a word of the language

class Job extends RefCounted:
	signal over
	var t := 0.0
	var dur := 1.0
	var f := Callable()
	var ease := 0

func build(room_: Room, you_: Player, ui_: UI, snd_: Audio) -> void: find_directors(); room = room_; you = you_; ui = ui_; snd = snd_; g = room.g; env = room.env

# ------------------------------------------------------------------ small tools
enum {IO, OUT, IN, LIN}
static func curve(k: float, e: int) -> float:
	match e:
		IO: return 4.0 * k * k * k if k < 0.5 else 1.0 - pow(-2.0 * k + 2.0, 3.0) / 2.0
		OUT: return 1.0 - pow(1.0 - k, 3.0)
		IN: return k * k * k
	return k
func tw(dur: float, f: Callable, e := IO) -> Signal: var j := Job.new(); j.dur = maxf(0.001, dur); j.f = f; j.ease = e; jobs.append(j); return j.over
func wait(d: float) -> Signal: return tw(d, Callable(), LIN)
func later(d: float, f: Callable) -> void: tw(d, func(k): if k >= 1.0: f.call(), LIN)
func every(f: Callable) -> void: ticks.append(f)
static func look(from: Vector3, to: Vector3, roll := 0.0) -> Transform3D: var d := (to - from).normalized(); return Transform3D(Basis.looking_at(d, Vector3.FORWARD if absf(d.y) > 0.99 else Vector3.UP) * Basis(Vector3.BACK, roll), from)
func move(pos: Vector3, to: Vector3, dur := 1.4, e := IO, roll := 0.0) -> Signal:
	var a := base; var b := look(pos, to, roll); return tw(dur, func(k): base = a.interpolate_with(b, k), e)
func cut(pos: Vector3, to: Vector3) -> void: base = look(pos, to)
func wash(c: Color, to: float, dur: float, e := LIN) -> Signal: var a: float = washed.a; return tw(dur, func(k): washed = Color(c, a + (to - a) * k), e)
var washed := Color(0, 0, 0, 0)
var flashed := -9.0
## A flash over the whole picture. Never more than three bright ones a second, whoever asks for them, and soft ones for players who want less (setting "calm").
func flash(c := Color.WHITE, a := 0.9, d := 0.5) -> void:
	if you.calm: a *= 0.3; d = maxf(d, 0.5)
	elif c.get_luminance() * a > 0.2 and T >= flashed and T - flashed < 0.34: a *= 0.25
	else: flashed = T
	washed = Color(c, a); wash(c, 0.0, d, OUT)
func light(i: int, c: Color, e: float, at: Vector3) -> OmniLight3D: var l := room.light_fx[i]; l.light_color = c; l.light_energy = e; l.position = at; return l
func sfx(n: String, a = null) -> void: snd.play(n, a)
func dim(to: float, d := 0.5) -> Signal: var a := room.dim; return tw(d, func(k): room.dim = a + (to - a) * k, LIN)
func fx(k: String, v) -> void: ui.set_fx(k, v)
func ahead(d: float, up := 0.0, side := 0.0) -> Vector3: return base * Vector3(side, up, -d)
func pos(n: String) -> Vector3: return room.n[n].global_position
## Someone comes out of the lift, looks at you, walks up, stops and turns to you. The signal comes when they stand. A thing without legs rolls.
func visitor(o: Node3D, stop := Vector3(-0.9, 0, 0.75), from := Vector3(-2.9, 0, 0.8)) -> Signal:
	room.lift_force = 1.0; sfx("ding"); o.position = from; o.rotation.y = atan2(stop.x - from.x, stop.z - from.z)
	if o is Person: heard(o); o.look_at_point(base.origin); return o.walk_to(stop, 1.1, atan2(base.origin.x - stop.x, base.origin.z - stop.z))
	return tw(2.0, func(k): o.position = from.lerp(stop, k), IO)
## Their steps are heard.
func heard(p: Person) -> void: if not p.step.is_connected(_step): p.step.connect(_step)
func _step(at: Vector3) -> void: snd.one("step%d" % (randi() % 5), -6, randf_range(0.85, 1.0), at)
## Something you carry in front of you.
func carry(o: Node3D, at: Vector3, rot: Vector3, sc := 1.0) -> void: every(func(t, _d): o.transform = base * Transform3D(Basis.from_euler(rot).scaled(Vector3.ONE * sc), at + Vector3(0, sin(t * 2.0) * 0.002, 0)))
func snow(n: int, make: Callable, fall: float, spin := 3.0) -> void:
	var ps := []
	for i in n: var o: Node3D = make.call(); o.position = Vector3(randf_range(-2.0, 2.0), randf_range(2.6, 6.0), randf_range(-1.7, 1.8)); ps.append([o, Vector3(randf(), randf(), randf()) * spin, randf_range(0.7, 1.3) * fall])
	every(func(t, d):
		for i in ps.size():
			var o: Node3D = ps[i][0]; o.visible = o.position.y < 2.58
			if o.position.y > 0.012: o.position.y -= ps[i][2] * d; o.position.x += sin(t * 2.0 + i) * d * 0.2; o.rotation += ps[i][1] * d
			else: o.rotation = Vector3(-PI / 2, o.rotation.y, 0))
func ghost(o: Node3D, a: float) -> void: for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false): mi.transparency = a; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func note(text: String, w: float, h: float, at: Vector3, yaw: float, size := 0.05, bg := Color(0.92, 0.9, 0.8), fg := Color(0.1, 0.1, 0.13), font := "reenie-beanie", pitch := 0.0) -> Node3D:
	var o := D.node(at, yaw); o.rotation.x = pitch; D.box(Mats.flat(bg, 0.9), Vector3(w, h, 0.004), Vector3.ZERO, Vector3.ZERO, o); D.write(text, Vector3(0, 0, 0.004), size, fg, 0, 1.0, o, font); return o

# ------------------------------------------------------------------ behind the door
func load_set(kind: String, slowly := false) -> Chamber:
	if is_instance_valid(gone): gone.queue_free()
	gone = ch; var c := Chamber.new(); ch = c; add_child(c); c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10))
	if slowly: c.build_slowly(kind, room)
	else: c.build(kind, room)
	if gone and c.made: gone.queue_free()
	elif gone: c.visible = false; c.built.connect(func(): c.visible = true; if is_instance_valid(gone): gone.queue_free())
	return c
var gone: Chamber ## the last place, shown until the next one is ready
func settled() -> void: if ch and not ch.made: await ch.built ## a place is built a little in every picture while its door is shut
func swing(to: float, dur: float, e := IO) -> Signal:
	var a := room.door_angle; var s0 := spot_k; var lead := 0.0 # first the bolts, then the leaf
	if to > a + 0.01 and room.bolts < 0.99 and dur > 0.6: lead = minf(0.3, 0.7 / dur); room.unbolt(dur * lead); sfx("bolt")
	return tw(dur, func(q): var k := curve(clampf((q - lead) / (1.0 - lead), 0.0, 1.0), e); room.door_angle = a + (to - a) * k; spot_k = s0 + ((1.0 if to > 0.01 else 0.0) - s0) * minf(1.0, k * 1.6), LIN)

func open_door(sc: Dictionary) -> void:
	var kind: String = sc.door
	if kind == "inside":
		await move(Vector3(0, 1.6, 1.2), DOOR, 1.1); await wash(Color.BLACK, 1.0, 0.25)
		load_set("inside", true); await settled(); room.n.door_leaf.visible = false; spot_k = 0.0; cut(Vector3(0.1, 1.55, 4.9), Vector3(0, 1.6, 2)); await wash(Color.BLACK, 0.0, 0.9); await move(Vector3(0, 1.6, 3.9), Vector3(0, 1.62, 2.1), 4.0, OUT); return
	if kind == "slam":
		load_set("slam", true); await move(Vector3(0, 1.6, 0.9), DOOR, 1.0); await settled(); sfx("creak"); await swing(0.10, 1.3); await wait(0.9); await swing(0.0, 0.09, IN); sfx("slam"); shake = 1.0; room.door_shake = 1.6; await move(Vector3(0, 0.75, 0.1), Vector3(0, 1.2, 2), 0.5, OUT); return
	load_set("stars" if kind == "flicker" else kind, true)
	var falling: bool = sc.get("fx", "") == "doorfall"
	await move(Vector3(0, 1.6, -0.45) if falling else Vector3(-0.22, 1.58, 0.28), DOOR + Vector3(0, -0.02, 0), 1.15); await settled()
	if falling:
		var leaf: Node3D = room.n.door_leaf; var h := room.home("door_leaf"); var fall := func(a: float): leaf.set_meta("held", true); leaf.global_transform = Transform3D(Basis(Vector3.RIGHT, -a), Vector3(0, 0, h.origin.z)) * Transform3D(h.basis, Vector3(h.origin.x, 0, 0))
		sfx("groan"); await tw(1.5, func(k): fall.call(k * 0.16)); spot_k = 1.0; await tw(0.55, func(k): fall.call(0.16 + (PI / 2 - 0.2) * k), IN); sfx("smash"); shake = 1.4; await wait(0.4); await move(Vector3(0, 1.62, 0.2), Vector3(0, 1.3, 5), 3.5, OUT); return
	if ch.crack: sfx("creak"); await swing(0.13, 1.8); await move(Vector3(-0.42, 1.5, 1.35), Vector3(-0.62, 1.48, 2.6), 1.6); return
	sfx("creak"); shake = 0.25; var slow: bool = sc.get("slow", false); var enter: bool = sc.get("enter", false)
	var sw := swing(1.95, 4.0 if slow else 2.6)
	if slow: await wait(1.6)
	if id == "delegation":
		var i := D.guard(Vector3(0.1, 0, 0.75), 0.0, Color(0.55, 0.6, 0.95)); await wait(1.2); await tw(2.2, func(k): i.position = Vector3(0.1 * (1.0 - k), 0, 0.75 + k * 2.6)); await swing(0.0, 1.6); sfx("clunk"); return
	await wait(1.0 if slow else 1.2)
	var go := move(Vector3(0, 1.55, 1.12 if enter else 1.02), Vector3(0, 1.9 if kind == "stars" else 1.32, 5.4), 2.0 if enter else 2.6, OUT)
	if kind == "flicker":
		for k in ["water", "hell", "party", "cats", "bedroom", "mouth", "stars", "light"]: await wait(0.30); load_set(k, true); await settled(); sfx("channel")
	if kind != "flicker": await go
	if enter:
		if ch.bright: wash(Color(1.0, 0.96, 0.89), 0.94, 2.4)
		await move(Vector3(0, 1.5, 3.2), Vector3(0, 1.4, 6.8), 2.6)
	elif ch.bright: wash(Color(1.0, 0.96, 0.89), 0.35, 2.0)
	if kind == "dark": await wait(0.8)
	if kind in ["mops", "mouth", "server", "grin", "dark"]: await wait(1.6)

# ------------------------------------------------------------------ camera moves
func _elsewhere(kind: String) -> Chamber: ## a place that is not behind the door
	room.visible = false; hide_hands = true
	var c := Chamber.new(); add_child(c); c.position = FAR; c.build(kind, room); undo.append(func(): c.queue_free()); ticks.append(func(_t, d): c.update(d)); return c

func cam_lift() -> void:
	if room.relief: var r: Person = room.relief; heard(r); r.position = Vector3(-2.75, 0, 1.02); r.look_at_point(Vector3(-1.2, 1.6, 0.6)); later(0.9, func(): r.look_at_point(Vector3.INF)); r.walk_along([Vector3(-1.55, 0, 1.30), Vector3(0.05, 0, 1.05)], 1.25, -PI / 2 - 0.1)
	room.lift_force = 1.0; await move(Vector3(-1.15, 1.6, 0.62), Vector3(-3.0, 1.5, 0.82), 1.3); await move(Vector3(-2.74, 1.6, 0.72), Vector3(-4, 1.5, 0.8), 1.1); await move(Vector3(-2.78, 1.6, 0.66), Vector3(0.15, 1.30, 1.55), 1.1); await wait(1.4); room.lift_force = 0.0; sfx("ding"); await wait(1.2); sfx("liftmove"); bob = 1.0; shake = 0.12
	for x in ["B-9", "B-7", "B-5", "B-3", "B-1", "G"]: room.lift_text = x; await wait(0.15)
func cam_sit() -> void: await move(Vector3(0.12, 1.12, -0.42), Vector3(-0.05, 1.32, -2), 1.5); move(Vector3(0.08, 1.14, -0.52), Vector3(-0.05, 1.40, -2), 8.0, LIN); await wait(2.2)
func cam_fall() -> void: shake = 0.8; var p := base.origin; await move(Vector3(clampf(p.x, -1.2, 1.2), 0.14, clampf(p.z + 0.2, -0.7, 1.4)), Vector3(p.x + 0.6, 0.5, p.z - 2.5), 0.55, IN, 1.35); sfx("knock"); shake = 0.6; await wait(2.0)
func cam_step() -> void: var d := -base.basis.z; d.y = 0; d = d.normalized(); var p := base.origin; await move(Vector3(clampf(p.x - d.x * 0.4, -1.8, 1.8), maxf(1.3, p.y), clampf(p.z - d.z * 0.4, -0.7, 1.6)), p + d * 2.0, 2.6, OUT); await wait(0.6)
func cam_pedestal() -> void: await move(Vector3(-0.10, 1.40, -0.98), pos("redbutton"), 1.2); await wait(2.2)
func cam_console() -> void: await move(Vector3(-0.05, 1.62, -0.80), Vector3(-0.05, 0.92, -1.42), 1.3); await wait(2.6)
func cam_museum() -> void: await move(Vector3(1.05, 1.72, 0.95), Vector3(-0.15, 0.95, -1.4), 1.7); await wait(2.8)
func cam_statue() -> void: await wash(Color(0.79, 0.77, 0.71), 1.0, 0.8); cut(Vector3(-0.95, 1.5, -0.95), Vector3(0, 1.05, 0.35)); await wash(Color(0.79, 0.77, 0.71), 0.0, 1.2); await move(Vector3(0.75, 1.35, -0.85), Vector3(0, 1.05, 0.35), 3.8)
func cam_turn() -> void: await move(Vector3(0.75, 1.6, 0.45), LIFT, 1.2); await wait(2.6)
func cam_descend() -> void:
	await move(Vector3(0.2, 1.6, 0.9), Vector3(-0.05, 1.3, -2), 1.0); sfx("rumble"); var n := [0.0]; bob = 2.0
	every(func(_t, d): n[0] += d; shake = maxf(shake, 0.3); room.dim = 1.0 if sin(n[0] * (3.0 + n[0] * 1.6)) > 0.0 else 0.06; room.lift_text = "-%d" % (11 + int(n[0] * n[0] * 4.0))); await wait(1.2); move(LIFT + Vector3(2.4, 0.2, 0.1), LIFT + Vector3(0, 0.5, 0), 1.2); await wait(2.6)
func cam_doorstare() -> void:
	if id in ["lunchbreak", "duet", "habit", "signal"]: await move(Vector3(0, 1.35, 0.35), Vector3(0, 0.42, 1.95), 1.5); move(Vector3(0, 1.08, 0.70), Vector3(0, 0.34, 1.95), 7.0, LIN); await wait(3.4); return
	await move(Vector3(0, 1.6, 0.25), DOOR, 1.5); move(Vector3(0, 1.58, 0.78), DOOR, 7.0, LIN); await wait(2.8)
func cam_fadeaway() -> void:
	hide_hands = true; var p := D.guard(Vector3(-0.1, 0, 0.75), 0.0); p.rotation.y = atan2(0.95 + 0.1, -1.45 - 0.75); move(Vector3(0.93, 2.28, -1.36), Vector3(-0.15, 0.7, 1.0), 2.5); fx("mono", 0.6); every(func(_t, _d): ghost(p, clampf((T - 1.8) / 2.8, 0, 1))); await wait(5.0)
func cam_cctv() -> void: await move(Vector3(-0.05, 1.53, -0.92), Vector3(-0.05, 1.52, -2), 1.3); await wait(3.4)
func cam_spin() -> void: await move(Vector3(0.1, 1.62, 0.25), Vector3(0, 1.5, 2), 1.0); var a := base; tw(9.0, func(k): base = Transform3D(Basis(Vector3.UP, k * TAU) * a.basis, a.origin), LIN); await wait(5.0)
func cam_spinfast() -> void: await move(Vector3(0.12, 1.14, -0.2), Vector3(0, 1.3, -2), 0.6); sfx("spin"); var a := base; tw(4.4, func(k): base = Transform3D(Basis(Vector3.UP, k * PI * 9.1) * a.basis, a.origin); fx("warp", sin(k * PI) * 1.6), OUT); await wait(4.6)
func cam_letterbox() -> void: room.letter_open = 0.4; await move(Vector3(0, 0.90, 1.30), pos("letterbox"), 1.4); room.letter_open = 3.0; sfx("flap"); await wait(2.6)
func cam_peep() -> void:
	await move(Vector3(0, 1.415, 1.62), Vector3(0, 1.415, 2), 1.0); fx("peep", 1.0); hide_hands = true; _elsewhere("dark"); var e := D.node(FAR + Vector3(0, 1.4, -0.52)); var b := D.ball(Mats.get_mat("m_eye").duplicate(), 0.24, Vector3.ZERO, Vector3.ONE, e); b.rotation.x = PI / 2; (b.material_override as ShaderMaterial).set_shader_parameter("look", Vector3.UP)
	var lid := Mats.flat(Color(0.20, 0.07, 0.06), 0.25); var up := D.ball(lid, 0.262, Vector3.ZERO, Vector3.ONE, e); var dn := D.ball(lid, 0.262, Vector3.ZERO, Vector3.ONE, e); D.lamp(Color(0.9, 1.0, 0.9), 0.8, FAR + Vector3(0.12, 1.52, 0.0), 2.0); cut(FAR + Vector3(0, 1.4, 0.0), FAR + Vector3(0, 1.4, -1)); var open := [1.0]
	every(func(t, _d): up.position = Vector3(0, 0.31 * open[0] - 0.02, 0.012); dn.position = Vector3(0, -0.36 * open[0] + 0.02, 0.010); b.rotation = Vector3(PI / 2 + 0.05 * sin(t * 0.9), 0.06 * sin(t * 1.7), 0)); await wait(2.8)
	await tw(0.12, func(k): open[0] = 1.0 - k, LIN); sfx("splash"); shake = 0.8; await wait(0.25); await tw(0.3, func(k): open[0] = k, LIN); await wait(1.0)
func cam_flap() -> void: await move(Vector3(0, 0.44, 0.95), pos("cat_flap"), 1.4); room.flap_open = 1.0; sfx("flap"); await wait(2.2)
func cam_hollow() -> void:
	await move(Vector3(-1.1, 1.0, 0.05), pos("hollow"), 1.0); await wait(0.5); await move(Vector3(-2.0, 0.75, 0.05), Vector3(-3, 0.72, 0.05), 1.6, IN); await wash(Color(0.05, 0.03, 0.02), 1.0, 0.3); var c := _elsewhere("dark"); for x in c.get_children(): x.queue_free()
	c.box(Chamber.tile("dirt", Color(0.36, 0.24, 0.15)), Vector3(18, 0.2, 18), Vector3(0, -0.1, 0)); c.box(Chamber.tile("dirt", Color(0.20, 0.13, 0.08)), Vector3(18, 0.2, 18), Vector3(0, 3.3, 0)); c.door(Vector3.ZERO, 1.0, 0.0); var gm := Chamber.glows(Color(1.0, 0.85, 0.5), 5); c.box(gm, Vector3(1.0, 0.02, 0.10), Vector3(0, 0.012, 0)); c.lamp(Color(1.0, 0.8, 0.45), 1.6, Vector3(0, 0.25, 0.55), 3.4, true); c.lamp(Color(1.0, 0.8, 0.45), 0.8, Vector3(0, 0.25, -0.5), 3.0); c.lamp(Color(0.5, 0.6, 1.0), 0.5, Vector3(2.2, 2.6, 2.4), 7)
	for i in 46: c.cyl(Chamber.tile("planks", Color(0.4, 0.27, 0.17)), 0.004, randf_range(0.5, 2.2), Vector3(randf_range(-4, 4), 3.0, randf_range(-4, 4)), Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4)), 0.035)
	var a := [0.6]; every(func(_t, d): a[0] += d * 0.24; cut(FAR + Vector3(sin(a[0]) * 2.9, 1.5, cos(a[0]) * 2.9), FAR + Vector3(0, 1.05, 0))); await wash(Color(0.05, 0.03, 0.02), 0.0, 0.9); await wait(4.6)
func cam_float() -> void:
	var w := Mats.flat(Color(0.16, 0.42, 0.48, 0.55), 0.04); w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; w.cull_mode = BaseMaterial3D.CULL_DISABLED; var nm := NoiseTexture2D.new(); nm.width = 128; nm.height = 128; nm.seamless = true; nm.as_normal_map = true; nm.bump_strength = 5.0; nm.noise = FastNoiseLite.new(); w.normal_enabled = true; w.normal_texture = nm; w.uv1_scale = Vector3(3, 3, 1); var p := D.box(w, Vector3(4.38, 0.01, 3.98), Vector3(0, 0.3, 0)); var f: Node3D = room.n.fish.duplicate(); D.add_child(f); f.scale = Vector3.ONE * 3.0; room.k.fish_show = false; var duck := D.item("duck", Vector3(0.6, 0.4, 0.2), 0, 1.6); var hb := D.item("handbookc", Vector3(-0.5, 0.4, 0.6), 0.6)
	every(func(t, d): var y := minf(2.05, 0.45 + T * 0.32); p.position.y = y; w.uv1_offset += Vector3(0.03, 0.05, 0) * d; base.origin.y = maxf(base.origin.y, y + 0.17) + sin(t * 1.4) * 0.001; duck.position.y = y + 0.01 + sin(t * 1.9) * 0.01; duck.rotation.y += d * 0.4; hb.position.y = y; var a := T * 0.55; f.position = Vector3(sin(a) * 1.3, y - 0.13 + sin(t * 2.0) * 0.02, -0.1 + cos(a) * 1.0); f.rotation.y = a + PI * 0.5; room.n.chair.position.y = maxf(0.0, y - 1.0)); undo.append(func(): room.n.chair.position.y = 0.0); await move(Vector3(0.2, 1.9, -0.6), Vector3(0, 1.4, 2), 5.6, LIN)
func cam_sleep() -> void:
	await move(Vector3(0.12, 1.06, 0.2), Vector3(-0.1, 0.95, 2), 1.4); var l := [0.0]
	for s in [[0.7, 0.8], [0.2, 0.5], [0.85, 0.9], [0.45, 0.5], [1.0, 1.2]]: var a: float = l[0]; await tw(s[1], func(k): l[0] = a + (s[0] - a) * k; fx("lids", l[0]))
	load_set("light"); room.door_angle = 0.34; spot_k = 0.6; await wait(0.7); await tw(1.8, func(k): fx("lids", 1.0 - k * 0.65); room.door_angle = 0.34 * (1.0 - k); spot_k = 0.6 * (1.0 - k)); sfx("clunk"); await wait(0.8)
func cam_window() -> void: await move(Vector3(1.25, 1.62, 0.75), pos("window") + Vector3(0, 0.03, 0), 1.0); await wait(0.6); await move(Vector3(1.55, 1.70, 1.45), pos("window") + Vector3(0, 0.05, 1), 2.4)
func cam_camera() -> void: hide_hands = true; await move(Vector3(0.93, 2.28, -1.36), Vector3(-0.15, 0.8, 1.1), 1.6); fx("mono", 0.85); await wait(3.4)
func cam_ascend() -> void: await move(Vector3(0.9, 1.1, 0.95), Vector3(1.8, 1.2, 1.62), 1.3); await move(Vector3(1.25, 1.8, 1.2), Vector3(1.8, 2.7, 1.62), 1.8); await move(Vector3(1.55, 2.35, 1.4), Vector3(1.79, 4, 1.61), 1.4)
func cam_tank() -> void: await move(pos("tank") + Vector3(0.16, 0.20, 0.52), pos("tank") + Vector3(0, 0.15, 0), 1.3); await wait(3.4)
func cam_hatch() -> void: await move(Vector3(0.75, 1.75, -0.35), Vector3(0, 0.1, 0.6), 1.2); await wait(4.0)
func cam_mirror() -> void: await move(pos("mirror") + Vector3(0.72, 0.03, 0.10), pos("mirror"), 1.2); await wait(3.4)
func cam_vend() -> void: await move(Vector3(0.05, 1.5, 0.35), Vector3(1.6, 1.1, 0.6), 1.1); await wait(3.4)
func cam_vent() -> void:
	await move(Vector3(-1.5, 0.36, -0.5), pos("vent"), 1.2); await wash(Color.BLACK, 1.0, 0.7); await wait(0.6); var c := _elsewhere("pinkroom"); var p := c.guard(Vector3(0.2, 0, -2.9), PI, Color(1.0, 0.86, 0.86)); p.name = "sitter"
	cut(FAR + Vector3(-1.75, 2.44, -4.1), FAR + Vector3(0.3, 0.7, -2.2)); fx("grille", 1.0); await wash(Color.BLACK, 0.0, 1.0); every(func(_t, _d): if T > 6.2: p.rotation.y = lerp_angle(p.rotation.y, -PI * 0.75, 0.06)); await wait(3.6)
func cam_mouse() -> void:
	await move(Vector3(1.55, 0.09, -1.2), pos("mousehole"), 1.4); await wash(Color.BLACK, 1.0, 0.5); var c := _elsewhere("dark"); for x in c.get_children(): x.queue_free()
	c._twin(); var fur := Mats.flat(Color(0.34, 0.31, 0.30), 0.95); var pk := Mats.flat(Color(0.75, 0.42, 0.44), 0.7); var m := c.node(Vector3(0.15, 0, -2.15)); c.ball(fur, 0.40, Vector3(0, 0.42, 0), Vector3(0.85, 1.05, 0.8), m); c.ball(fur, 0.27, Vector3(0, 1.0, 0.05), Vector3.ONE, m); c.ball(fur, 0.14, Vector3(0, 0.94, 0.26), Vector3(0.8, 0.7, 1), m); c.ball(pk, 0.045, Vector3(0, 0.97, 0.40), Vector3.ONE, m); c.cyl(Mats.flat(Color(0.02, 0.06, 0.05), 0.8), 0.19, 0.12, Vector3(0, 1.27, 0.04), Vector3.ZERO, 0.21, m); c.box(Mats.flat(Color(0.01, 0.01, 0.01), 0.2), Vector3(0.26, 0.02, 0.17), Vector3(0, 1.22, 0.22), Vector3(0.1, 0, 0), m); c.cyl(pk, 0.02, 0.9, Vector3(0.35, 0.12, -0.35), Vector3(1.1, 0, 0.7), 0.005, m)
	for s in [-1, 1]: c.ball(fur, 0.17, Vector3(s * 0.25, 1.22, 0), Vector3(1, 1, 0.3), m); c.ball(pk, 0.12, Vector3(s * 0.25, 1.22, 0.03), Vector3(1, 1, 0.25), m); c.ball(Mats.flat(Color(0.01, 0.01, 0.01), 0.05), 0.034, Vector3(s * 0.11, 1.07, 0.25), Vector3.ONE, m)
	var arm := c.cyl(fur, 0.05, 0.5, Vector3(-0.36, 0.62, 0.2), Vector3(0, 0, 1.2), 0.035, m); c.lamp(Color(0.45, 1.0, 0.7), 1.3, Vector3(0, 1.5, -3.4), 4, true); c.lamp(Color(1.0, 0.85, 0.65), 0.9, Vector3(0.3, 1.8, -0.4), 4); c.door(Vector3(0, 0, 0.02), 1.0, PI)
	cut(FAR + Vector3(-0.75, 1.25, -0.55), FAR + Vector3(0.15, 0.9, -2.2)); m.rotation.y = PI; await wash(Color.BLACK, 0.0, 1.0); await wait(0.6); await tw(0.7, func(k): m.rotation.y = PI * (1.0 - k) - 0.35 * k); await tw(0.5, func(k): arm.rotation.z = 1.2 + 0.7 * k; arm.position.y = 0.62 + 0.2 * k); await wait(1.8)
func cam_stomp() -> void:
	hide_hands = true; await move(Vector3(-0.2, 0.09, 0.2), Vector3(-1.4, 0.9, 0.7), 0.8); var i := D.person("inspector", Vector3(-2.9, 0, 0.8), PI / 2); await visitor(i, Vector3(-0.95, 0, 0.55)); await wait(0.5); var bk := Mats.flat(Color(0.012, 0.012, 0.014), 0.35); var sh := D.node(Vector3(-0.2, 1.4, 0.2), 0.3); D.ball(bk, 0.075, Vector3(0, 0.05, 0.10), Vector3(0.75, 0.6, 1.3), sh); D.ball(bk, 0.065, Vector3(0, 0.06, -0.06), Vector3(0.75, 0.8, 1.1), sh); D.box(Mats.flat(Color(0.03, 0.02, 0.02), 0.9), Vector3(0.105, 0.018, 0.30), Vector3(0, 0.012, 0.02), Vector3.ZERO, sh); D.cyl(Mats.flat(Color(0.02, 0.025, 0.05), 0.9), 0.075, 1.2, Vector3(0, 0.68, -0.07), Vector3.ZERO, 0.09, sh)
	move(Vector3(-0.2, 0.06, 0.2), Vector3(-0.2, 1.4, 0.19), 0.6); await wait(0.5); await tw(0.9, func(k): sh.position.y = 1.4 - 1.36 * k, IN); sfx("smash"); shake = 1.0; await wash(Color(0.02, 0.02, 0.02), 1.0, 0.10); await wait(0.9)

# ------------------------------------------------------------------ looking through the peephole during a shift
var hole: Node3D ## an eye, right up against the glass
var hole_ball: Node3D
func peephole(on: bool) -> void:
	fx("peep", 1.0 if on else 0.0); you.free = on; you.rig.visible = not on
	if not on:
		if hole: hole.queue_free(); hole = null
		return
	if hole: return
	hole = Node3D.new(); add_child(hole); hole.position = FAR; var ball := SphereMesh.new(); ball.radius = 0.24; ball.height = 0.48; ball.radial_segments = 48; ball.rings = 24; var mi := MeshInstance3D.new(); mi.mesh = ball; mi.material_override = Mats.get_mat("m_eye").duplicate(); hole.add_child(mi); mi.rotation.x = PI / 2; hole_ball = mi; (mi.material_override as ShaderMaterial).set_shader_parameter("look", Vector3.UP)
	var l := OmniLight3D.new(); l.omni_range = 1.5; l.light_energy = 0.5; l.light_color = Color(0.85, 1.0, 0.9); hole.add_child(l); l.position = Vector3(0.10, 0.12, 0.42)
func _hole(t: float) -> void: ## at first you only see black. Then it leans back to get a better look at you.
	var p: float = g.state.peeping; var back := smoothstep(5.5, 7.5, p) * 0.22 + smoothstep(11.0, 14.0, p) * 0.06; var a: Vector2 = Vector2(0.5, 0.5) - you.aim
	hole_ball.rotation = Vector3(PI / 2 + 0.03 * sin(t * 0.9) + a.y * 0.24, 0.03 * sin(t * 1.3) - a.x * 0.30, 0); you.cam.global_transform = Transform3D(Basis(), FAR + Vector3(0, 0, 0.30 + back)); you.cam.fov = 58.0

# ------------------------------------------------------------------ effects
func fx_alarm() -> void: room.alarm_force = true
func fx_thud() -> void: sfx("smash"); shake = 0.9; room.door_shake = 1.0
func fx_snap() -> void: sfx("snap"); shake = 0.2
func fx_eggs() -> void:
	sfx("ding"); room.count_text = "000"; for s in [-1, 1]:
		var at := pos("redbutton") + Vector3(s * 0.045, 0.0, 0.10); var e := D.ball(Mats.flat(Color(0.86, 0.66, 0.48), 0.45), 0.023, at, Vector3(1, 1.3, 1)); var c := D.cyl(Mats.flat(Color(0.9, 0.9, 0.88), 0.2), 0.013, 0.028, at, Vector3.ZERO, 0.023); tw(1.6, func(k): e.position.y = at.y - 0.05 + k * 0.085; c.position.y = at.y - 0.05 + k * 0.060)
func fx_confetti() -> void:
	var cs := [Color(0.9, 0.3, 0.5), Color(0.1, 0.3, 0.9), Color(1, 0.8, 0.2), Color.WHITE, Color(0.2, 0.7, 0.4), Color(0.8, 0.1, 0.1)]; snow(190, func(): return D.box(Mats.flat(cs[randi() % 6], 0.6), Vector3(0.024, 0.0015, 0.036), Vector3.ZERO), 1.1, 7.0); sfx("applause"); light(2, Color(1.0, 0.85, 0.6), 1.2, Vector3(0, 2.2, 0.2)); for i in 3: later(0.12 * i + 0.01, func(): sfx("note", [1, 3, 5][i]))
func fx_blackout() -> void: sfx("clockstop"); dim(0.0, 0.25); g.state.flash = id not in ["sideb", "bedrock"]
func fx_notes() -> void: for i in range(1, 9): later(i * 0.19, func(): sfx("note", i))
func fx_smash() -> void:
	sfx("smash"); shake = 0.9
	for i in 30: var o := D.box(Mats.get_mat("glass"), Vector3(randf_range(0.02, 0.06), 0.002, randf_range(0.02, 0.05)), ahead(0.8, -0.3)); var v := [Vector3(randf_range(-1.6, 1.6), randf_range(0.5, 2.6), randf_range(-1.6, 1.6))]; every(func(_t, d): v[0].y -= 9.0 * d; o.position += v[0] * d; o.rotation += v[0] * d * 3.0; if o.position.y < 0.01: o.position.y = 0.01; v[0] = Vector3.ZERO; o.rotation = Vector3.ZERO)
func fx_bell() -> void: sfx("screw"); later(0.9, func(): sfx("chime"))
func fx_visitor() -> void:
	match id:
		"delegation", "underfoot": pass
		"camerashy": var p := D.person("cleaner", Vector3.ZERO, 0.0, "", 1.0, 2); await visitor(p, Vector3(-0.2, 0, 0.6)); p.look_at_point(Vector3(0.95, 2.3, -1.6)); await p.walk_to(Vector3(0.62, 0, -0.62), 0.9, PI * 0.82); p.express("squint", 0.7); p.express("angry", 0.4); await tw(1.0, func(k): p.position.y = 0.42 * k); fx("frost", 0.0)
		"response": var p := D.person("keith", Vector3.ZERO, 0.0, "", 1.0, 2); hat(p); await visitor(p); p.loop("breathless"); await wait(2.6); p.loop("")
		_: visitor(D.person("inspector" if id == "audit" else "relief", Vector3.ZERO, 0.0, "", 1.0, 2))
## A yellow hard hat.
func hat(p: Person, col := Color(0.95, 0.74, 0.05)) -> void: var o := D.node(); var m := Mats.flat(col, 0.35); var dome := SphereMesh.new(); dome.radius = 0.115; dome.height = 0.115; dome.is_hemisphere = true; D._mesh(dome, m, Vector3.ZERO, Vector3.ZERO, o).scale = Vector3(0.90, 0.86, 1.08); D.cyl(m, 0.132, 0.007, Vector3(0, 0.002, 0.016), Vector3.ZERO, -1.0, o).scale = Vector3(0.88, 1, 1.12); p.put_on(o, 0.072)
func fx_police() -> void:
	var a := D.person("officer", Vector3.ZERO); var b := D.person("officer_2", Vector3(-3.0, 0, 0.55), PI / 2); visitor(a, Vector3(-0.95, 0, 0.95)); heard(b); later(0.5, func(): b.walk_to(Vector3(-1.15, 0, 0.35), 1.0, 1.9)); every(func(t, _d): var q := sin(t * 9.0) > 0.0; light(0, Color(0.15, 0.35, 1.0), 5.0 if q else 0.0, Vector3(-1.9, 2.1, 0.4)); light(1, Color(1.0, 0.12, 0.10), 0.0 if q else 5.0, Vector3(-1.9, 2.1, 1.2)))
func fx_flashes() -> void: var n := [0.0]; every(func(_t, d): n[0] -= d; if n[0] < 0.0: n[0] = randf_range(0.36, 0.7); flash(Color.WHITE, randf_range(0.35, 0.8), 0.2); sfx("click"))
func fx_trolley() -> void:
	var o := D.node(Vector3.ZERO); D.prop("trolley", Vector3.ZERO, 0, 1.0, o); var d := D.door(Vector3(0, 0.16, 0), 0.72); d.reparent(o, false); d.position = Vector3(0, 0.16, 0.0)
	if id == "grievance": note("HELLO\nmy notes ->", 0.26, 0.16, Vector3.ZERO, 0, 0.045).reparent(o, false); o.get_child(-1).position = Vector3(0.12, 0.95, 0.10)
	else: for x in [[-0.62, 0.0], [0.62, 0.0]]: var p := D.person("workman" if x[0] < 0.0 else "workman_2", Vector3.ZERO); p.reparent(o, false); p.position = Vector3(x[0], 0, x[1]); heard(p)
	if id == "grievance": visitor(o, Vector3(-0.95, 0, 0.8))
	else: room.lift_force = 1.0; o.position = Vector3(-1.9, 0, 0.7); o.rotation.y = 1.2; tw(4.0, func(k): o.position = Vector3(-1.9, 0, 0.7).lerp(Vector3(-0.75, 0, 1.0), k))
func fx_mail() -> void: sfx("mail"); snow(130, func(): return D.box(Mats.flat(Color(0.88, 0.86, 0.78), 0.9), Vector3(0.15, 0.002, 0.10), Vector3.ZERO), 1.0, 2.0); var n := [0.0, 0.22]; every(func(_t, d): n[0] -= d; if n[0] < 0.0 and T < 6.0: n[0] = n[1]; n[1] = maxf(0.06, n[1] * 0.93); sfx("mail"))
func fx_static() -> void: sfx("channel"); tw(2.0, func(k): fx("grain", grain + 0.15 * k); room.snow = 0.5 * k)
func fx_disco() -> void:
	snd.disco = true; dim(0.10); var n := [0.0]; g.state.flash = false; var ball_ := D.ball(Mats.flat(Color(0.8, 0.85, 0.9), 0.05, 1.0), 0.16, Vector3(-0.1, 2.0, 0.12))
	every(func(t, d): ball_.rotation.y += d; var h := int(t * 4.2); var c := [Color(1, 0.1, 0.5), Color(0.1, 1, 0.8), Color(1, 0.8, 0.1), Color(0.35, 0.25, 1)]; light(0, c[h % 4], 3.2, Vector3(sin(t * 2.2) * 1.4, 2.1, 0.2 + cos(t * 1.9) * 1.0)); light(1, c[(h + 2) % 4], 3.2, Vector3(-sin(t * 2.2) * 1.4, 2.1, 0.2 - cos(t * 1.9) * 1.0)); n[0] -= d; if n[0] < 0.0: n[0] = 0.48; room.door_shake = 0.5)
func fx_uvdoor() -> void:
	dim(0.0, 0.8); g.state.flash = false; var m := Mats.flat(Color(0.05, 0.02, 0.12), 0.5, 0, 0.0, Color(0.45, 0.22, 1.0)); for b in [[Vector3(0.012, 2.0, 0.01), Vector3(-0.54, 1.03, 1.90)], [Vector3(0.012, 2.0, 0.01), Vector3(0.54, 1.03, 1.90)], [Vector3(1.08, 0.012, 0.01), Vector3(0, 2.045, 1.90)], [Vector3(1.08, 0.014, 0.01), Vector3(0, 0.012, 1.90)]]: D.box(m, b[0], b[1])
	var hs := []; for s in [-1, 1]: var l := D.write("H E L L O", Vector3(s * 0.64, 1.1, 1.88), 0.12, Color(0.45, 1.0, 0.65), PI, 2.4, null, "covered"); l.rotation.z = s * PI / 2; hs.append(l)
	tw(3.0, func(k): m.emission_energy_multiplier = 7.0 * k; for l in hs: l.modulate.a = maxf(0.0, k * 2.0 - 1.0); light(0, Color(0.40, 0.18, 1.0), 2.4 * k, Vector3(0, 1.3, 1.5)); you.ink.all = k)
func fx_locker() -> void: fx("slats", 1.0); hide_hands = true; cut(Vector3(-1.62, 1.52, 1.45), Vector3(0.35, 1.25, 1.2)) if id == "hideseek" else cut(Vector3(-1.62, 1.52, 1.45), Vector3(0.0, 1.2, 1.75))
func fx_knocks() -> void: room.dim = 0.7; for d in [2.1, 2.7]: later(d, func(): sfx("slam"); room.door_shake = 2.0; shake = 1.0)
func fx_eye() -> void:
	if id == "blinkfirst": var o := pos("desk_eye"); move(o + Vector3(0.10, 0.30, 0.20), o, 1.0); later(2.2, func(): sfx("splash"); room.k.shutter = 0.0; g.state.shutter = false; shake = 0.2); later(2.7, func(): g.state.shutter = true); later(3.4, func(): sfx("doorknock")); later(3.65, func(): sfx("doorknock"))
func fx_hole() -> void: sfx("axewall"); shake = 0.6; var h := pos("hollow"); D.ball(Mats.flat(Color(0.006, 0.004, 0.003), 1.0), 0.34, h + Vector3(0.015, 0.02, 0), Vector3(0.06, 1.25, 1.0)); for i in 12: D.box(Chamber.tile("plaster", Color(0.6, 0.62, 0.7)), Vector3(0.03, randf_range(0.04, 0.12), randf_range(0.04, 0.12)), Vector3(-2.0 + randf() * 0.35, 0.02, h.z + randf_range(-0.4, 0.4)), Vector3(randf() * 3, randf() * 3, 0))
func fx_flood() -> void: sfx("pour"); room.alarm_force = true
func fx_off() -> void: hide_hands = false; await wait(0.6 if id == "unlabelled" else 1.9); sfx("clockstop"); await tw(1.1, func(k): fx("off", k), LIN)
func fx_darkguards() -> void:
	g.state.flash = false; dim(0.0, 0.3); var ps := []
	for i in 22: var a := i / 22.0 * TAU; var r := 1.25 if i % 2 else 1.75; var p := Vector3(0.1 + sin(a) * r, 0, 0.25 + cos(a) * r); if absf(p.x) < 1.95 and p.z > -0.75 and p.z < 1.8: var o := D.person(["guard_1974", "relief", "guard_1961", "starter", "guard_1974", "guard_1961", "other"][i % 7], p, atan2(0.1 - p.x, 0.25 - p.z), "", 1.0, 1 if r < 1.5 else 0); o.look_at_point(base.origin); ps.append(o)
	light(0, Color(0.45, 0.55, 1.0), 0.0, Vector3(0.1, 2.4, 0.25)); tw(4.0, func(k): room.light_fx[0].light_energy = k * 0.9)
func fx_melt() -> void:
	sfx("pour"); light(2, Color(1.0, 0.75, 0.6), 1.3, Vector3(0, 2.2, 0.2)); for n in ["papers_E", "papers_N", "papers_S", "papers_W"]: var o: Node3D = room.n[n]; var h := o.transform; undo.append(func(): o.transform = h; o.visible = true)
	fx("warp", 0.35); var sheets := []; for i in 110: var side := i % 4; var p: Vector3 = [Vector3(randf_range(-2, 2), 0, -1.95), Vector3(randf_range(-2, 2), 0, 1.95), Vector3(-2.15, 0, randf_range(-1.8, 1.8)), Vector3(2.15, 0, randf_range(-1.8, 1.8))][side]; p.y = randf_range(0.3, 2.5); var s := D.box(Mats.flat(Color(0.7, 0.75, 0.85).lerp(Color(0.85, 0.8, 0.65), randf()), 0.95), Vector3(0.21, 0.297, 0.002), p, Vector3(0, [0.0, PI, PI / 2, -PI / 2][side], 0)); sheets.append([s, randf_range(0.4, 4.5), randf_range(0.5, 1.1), [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)][side]])
	every(func(_t, d): for q in sheets: if T > q[1] and q[0].position.y > 0.01: q[0].position += (Vector3(0, -q[2], 0) + q[3] * 0.35) * d; q[0].rotation.x -= d * 1.1)
	tw(6.0, func(k): fov = 18.0 * k)
func fx_click() -> void: sfx("breaker"); room.count_text = "031"
func fx_blue() -> void: light(0, Color(1.0, 0.45, 0.55), 0.0, Vector3(0, 2.3, 0.6)); light(1, Color(1.0, 0.45, 0.55), 0.0, Vector3(0, 2.0, -0.9)); tw(3.6, func(k): room.light_fx[0].light_energy = 3.2 * k; room.light_fx[1].light_energy = 2.4 * k); dim(0.25, 3.0)
func fx_frost() -> void: tw(2.2, func(k): fx("frost", 0.85 * k); fx("tint", Vector3(1.0 - 0.2 * k, 1.0 - 0.05 * k, 1.0 + 0.12 * k)))
func fx_daylight() -> void:
	sfx("glassbreak"); sfx("axewall"); for i in 6: var b: Node3D = room.n["board_%d" % i]; var h := b.transform; undo.append(func(): b.transform = h); tw(0.9 + i * 0.12, func(k): b.position = h.origin + Vector3(randf_range(-0.01, 0.01) + (i % 3 - 1) * 0.3 * k, -1.5 * k * k - h.origin.y * 0.0, -0.35 * k); b.rotation.z = (i - 2.5) * 0.5 * k, LIN)
	var c := Chamber.new(); add_child(c); undo.append(func(): c.queue_free()); c.room = room; if Chamber.props == null: Chamber.props = load("res://assets/models/setprops.glb").instantiate(); Mats.dress(Chamber.props)
	c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(1.6, 0.35, 2.25)); c._meadow(false); _cow(c, Vector3(-0.35, 0, -2.6), 0.6); room.n.window.visible = false; undo.append(func(): room.n.window.visible = true); var l := light(0, Color(1.0, 0.93, 0.74), 0.0, Vector3(1.6, 1.75, 1.6)); tw(3.4, func(k): l.light_energy = 7.0 * k, IN); c.lamp(Color(1, 0.95, 0.8), 5, Vector3(0.5, 4, -2), 14); _open_wall(Vector3(1.62, 1.74, 2.0), Vector2(0.82, 0.86))
func _cow(c: Chamber, at: Vector3, yaw: float) -> Node3D:
	var o := c.node(at, yaw); var wh := Mats.flat(Color(0.82, 0.78, 0.70), 0.9); var bl := Mats.flat(Color(0.05, 0.04, 0.04), 0.9); var pk := Mats.flat(Color(0.75, 0.45, 0.42), 0.6); c.ball(wh, 0.36, Vector3(0, 0.95, -0.35), Vector3(0.85, 0.95, 1.75), o); for q in [[0.24, 1.08, -0.2, 0.17], [-0.23, 0.95, -0.55, 0.2], [0.15, 1.18, -0.75, 0.15]]: c.ball(bl, q[3], Vector3(q[0], q[1], q[2]), Vector3(0.6, 1, 1.2), o)
	for x in [-0.18, 0.18]: for z in [0.08, -0.8]: c.cyl(wh, 0.05, 0.7, Vector3(x, 0.35, z), Vector3.ZERO, 0.07, o); c.cyl(bl, 0.055, 0.08, Vector3(x, 0.04, z), Vector3.ZERO, -1, o)
	c.ball(wh, 0.17, Vector3(0, 1.32, 0.42), Vector3(0.85, 1, 1.25), o); c.ball(bl, 0.15, Vector3(0.05, 1.38, 0.38), Vector3(0.7, 0.9, 1.0), o); c.ball(pk, 0.12, Vector3(0, 1.24, 0.60), Vector3(1.0, 0.75, 0.8), o); for s in [-1, 1]: c.ball(bl, 0.028, Vector3(s * 0.125, 1.37, 0.50), Vector3.ONE, o); c.ball(wh, 0.09, Vector3(s * 0.21, 1.40, 0.34), Vector3(1.2, 0.5, 0.4), o); c.cyl(Mats.flat(Color(0.7, 0.62, 0.45), 0.4), 0.022, 0.12, Vector3(s * 0.10, 1.52, 0.36), Vector3(0, 0, -s * 0.4), 0.004, o)
	var bell_ := c.cyl(Mats.flat(Color(0.7, 0.5, 0.15), 0.3, 1.0), 0.05, 0.08, Vector3(0, 1.10, 0.34), Vector3.ZERO, 0.03, o); every(func(t, _d): bell_.rotation.z = sin(t * 3.0) * 0.2; o.rotation.z = sin(t * 0.9) * 0.01); return o
## The wall behind a window is solid. Paint the hole over it with whatever is outside, by hiding the papers there and showing the place in front of the plaster.
func _open_wall(at: Vector3, size: Vector2) -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(int(size.x * 420), int(size.y * 420)); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Chamber.msaa; D.add_child(vp); var cam := Camera3D.new(); vp.add_child(cam); cam.cull_mask = 1 << 9; cam.current = true; var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.6, 0.8, 1.0); e.tonemap_mode = Environment.TONE_MAPPER_AGX; cam.environment = e
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = vp.get_texture(); m.albedo_color = Color(1.7, 1.7, 1.6); var q := QuadMesh.new(); q.size = size; var o := D._mesh(q, m, at + Vector3(0, 0, -0.085), Vector3(0, PI, 0), null); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in get_children(): if c is Chamber and c != D and c != ch: for mi: VisualInstance3D in c.find_children("*", "VisualInstance3D", true, false): Mats.relayer(mi, 1 << 9)
	every(func(_t, _d): # a true view through the hole, whatever side you stand on
		var eye := you.cam.global_position; var d := maxf(0.05, at.z - eye.z); cam.global_transform = Transform3D(Basis(Vector3.UP, PI), eye); cam.set_frustum(size.y, Vector2(-(at.x - eye.x), at.y - eye.y), d, 60.0))
func fx_spark() -> void: sfx("spark"); shake = 1.0; flash(Color(0.9, 0.96, 1.0), 1.0, 0.3); every(func(_t, d): room.dim = 1.6 if T < 1.6 and int(T * 6.0) % 2 == 0 else 0.0; if T < 1.4 and randf() < d * 8.0: flash(Color(0.85, 0.93, 1.0), 0.6, 0.12))
func fx_plant() -> void: sfx("strain")
func fx_fish() -> void: room.k.fish_show = false; var f: Node3D = room.n.fish.duplicate(); D.add_child(f); f.visible = true; var c := pos("tank"); every(func(t, _d): f.position = f.position.lerp(c + Vector3(0.02, 0.15 + sin(t * 1.4) * 0.006, 0.09), 0.05); f.rotation.y = lerp_angle(f.rotation.y, 0.35 if T < 3.2 else PI - 0.35, 0.06); f.scale = Vector3.ONE * (1.7 + 0.7 * minf(1.0, T / 2.0))); f.position = c + Vector3(0, 0.15, 0); later(2.2, func(): sfx("mail"))
func fx_hatch() -> void:
	sfx("creak"); g.state.rug = true; room.k.rug = 1.0; var h := pos("hatch"); room.n.hatch.visible = true; var lid: Node3D = room.n.hatch; var ho := lid.transform; undo.append(func(): lid.transform = ho); D.box(Mats.flat(Color(1.0, 0.8, 0.45), 1, 0, 3.0, Color(1.0, 0.78, 0.4)), Vector3(0.52, 0.006, 0.52), h + Vector3(0, 0.006, 0)); tw(1.4, func(k): lid.transform = ho * Transform3D(Basis(Vector3.BACK, 1.6 * k), Vector3(-0.30 * k, 0.02, 0)))
	light(0, Color(1.0, 0.78, 0.42), 0.0, h + Vector3(0, 0.22, 0)); tw(1.6, func(k): room.light_fx[0].light_energy = k * 3.4); var ps := []; for i in 6: ps.append([D.person(["guard_1961", "guard_1974", "relief", "guard_1961", "starter", "guard_1974"][i], h + Vector3(0, -2.4, 0), i * 2.2), 0.8 + i * 0.85]); ps[-1][0].loop("climb", 2.3); heard(ps[-1][0])
	every(func(_t, _d): for i in ps.size(): var k: float = maxf(0.0, T - ps[i][1]); var p: Node3D = ps[i][0]; p.visible = k > 0.0; if p.position.y < h.y - 0.001: p.position.y = minf(h.y, h.y - 1.80 + k * 0.80); if p.position.y >= h.y - 0.001: p.loop(""); var a := i * 2.2; p.walk_to(Vector3(clampf(h.x + sin(a) * 1.5, -1.9, 1.8), h.y, clampf(h.z + cos(a) * 1.2, -0.7, 1.7)), 1.2, INF))
func fx_mirror() -> void: room.k.mirror_own = true; var y := room.body; every(func(_t, _d): var k := maxf(0.0, T - 2.4); room.k.mirror_shift = minf(0.55, k * 0.35); if k > 1.5: room.dim = maxf(0.12, 1.0 - (k - 1.5) * 1.2)); undo.append(func(): room.k.erase("mirror_own"); room.k.mirror_shift = 0.0; y.visible = true)
func fx_vendslide() -> void:
	sfx("vendslide"); shake = 0.3; var d := D.node(Vector3(2.175, 0, 0.60), -PI / 2); D.box(Chamber.tile("planks", Color(0.80, 0.74, 0.58)), Vector3(0.78, 1.95, 0.05), Vector3(0, 0.98, 0), Vector3.ZERO, d); for q in [[0, 1.45], [0, 0.55]]: D.box(Chamber.tile("planks", Color(0.66, 0.60, 0.46)), Vector3(0.52, 0.62, 0.02), Vector3(q[0], q[1], 0.02), Vector3.ZERO, d)
	D.box(Mats.flat(Color(0.05, 0.30, 0.12), 0.5), Vector3(0.36, 0.13, 0.012), Vector3(0, 1.52, 0.036), Vector3.ZERO, d); D.write("OPEN", Vector3(0, 1.52, 0.044), 0.10, Color(0.95, 0.95, 0.9), 0, 1.0, d); D.ball(Mats.flat(Color(0.8, 0.6, 0.2), 0.2, 1.0), 0.028, Vector3(0.31, 0.95, 0.06), Vector3.ONE, d); var bl := D.ball(Mats.flat(Color(0.8, 0.6, 0.2), 0.2, 1.0), 0.045, Vector3(0.18, 1.90, 0.07), Vector3.ONE, d); light(1, Color(1.0, 0.85, 0.6), 0.0, Vector3(1.6, 1.8, 0.6))
	var ns := []; for k: String in room.n: if (k.begins_with("vend") or k.begins_with("vk_") or k in ["disp_vend", "at_coin", "at_vend", "hb4"]) and String(room.n[k].get_parent().name) == "A_vending": ns.append([room.n[k], room.n[k].position])
	for q in ns: undo.append(func(): q[0].position = q[1])
	every(func(_t, _dt): var k := curve(clampf((T - 0.7) / 2.2, 0, 1), IO); for q in ns: q[0].position = q[1] + Vector3(0, 0, -0.98 * k); room.light_fx[1].light_energy = 1.3 * k); later(3.0, func(): sfx("chime")); every(func(t, _d): bl.rotation.z = sin(t * 30.0) * 0.3 if T > 3.0 and T < 3.6 else 0.0)
func fx_shake() -> void: tw(1.5, func(k): fx("warp", k * 1.4)); shake = 0.5
func fx_coin() -> void:
	var p := ahead(1.0); p.y = 0.0; p.x = clampf(p.x, -1.2, 1.2); p.z = clampf(p.z, -0.5, 1.5); var c := D.item("coin", p, 0, 1.0); var h := D.node(p + Vector3(0, 0.022, 0)); c.reparent(h, false); c.position = Vector3.ZERO; c.scale = Vector3.ONE * 1.6; c.rotation = Vector3(PI / 2, 0, 0); every(func(_t, _d): h.rotation.y = 40.0 * (1.0 - exp(-T * 0.9))); await wait(0.3); await move(p + Vector3(0.12, 0.30, 0.46), p + Vector3(0, 0.03, 0), 1.6)
func fx_footprints() -> void:
	var m := Mats.flat(Color(0.01, 0.02, 0.025, 0.85), 0.02); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in 12: var o := D.ball(m, 0.045, Vector3((0.09 if i % 2 else -0.09) - 0.05 * i * 0.1, 0.004, 1.75 - i * 0.24), Vector3(0.9, 0.03, 2.1)); var t0 := 2.2 + i * 0.30; every(func(_t, _d): o.visible = T > t0; if T > t0 and not o.has_meta("s"): o.set_meta("s", 1); snd.one("step%d" % (i % 5), -4, 0.7))
func fx_matrix() -> void: sfx("tune"); every(func(t, _d): light(0, Color(0.35, 1.0, 0.5), 0.7 + 0.1 * sin(t * 5.0), pos("mx_24") + Vector3(0, 0.25, 0.1)))
func fx_xmark() -> void:
	var m := Mats.flat(Color(0.1, 0.4, 0.2), 0.6, 0, 3.4, Color(0.4, 1.0, 0.55)); for s in [-1, 1]: D.box(m, Vector3(0.10, 0.006, 3.3), Vector3(0, 0.008, 0.45), Vector3(0, s * 0.80, 0))
	light(0, Color(0.4, 1.0, 0.55), 1.3, Vector3(0, 0.3, 0.4)); every(func(_t, _d): room.light_beacon.visible = false); later(3.2, func(): snd.one("groan", -4, 0.6); shake = 0.2)
func fx_puppet() -> void:
	sfx("note", 1); for s in [-1, 1]:
		var h: Node3D = load("res://assets/models/hand.glb").instantiate(); Mats.dress(h); D.add_child(h); for c in h.get_children(): if c is Node3D: c.position = Vector3.ZERO
		var st := []; for i in 4: st.append(D.cyl(Mats.flat(Color(0.75, 0.75, 0.7), 0.8), 0.0011, 3.0, Vector3.ZERO))
		var t0 := 1.0 if s < 0 else 2.2; every(func(t, _d): var k := clampf((T - t0) * 1.6, 0, 1); k = k * k * (3 - 2 * k); var j := sin(t * 5.0 + s) * 0.02 * k; h.transform = base * Transform3D(Basis(Vector3.RIGHT, 0.5 + 0.9 * k + j * 3.0) * Basis(Vector3.BACK, s * 0.3), Vector3(s * 0.23, -0.42 + 0.40 * k + j, -0.48)).scaled_local(Vector3(-s, 1, 1)); for i in 4: st[i].global_position = h.global_position + base.basis * Vector3((i - 1.5) * 0.03, 0, 0) + Vector3(0, 1.5, 0))
	hide_hands = true
func fx_liftoff() -> void:
	sfx("rumble"); snd.one("groan"); bob = 3.0; for i in 6: var b: Node3D = room.n["board_%d" % i]; var h := b.transform; undo.append(func(): b.transform = h); later(1.2 + i * 0.12, func(): tw(0.8, func(k): b.position = h.origin + Vector3((i % 3 - 1) * 0.15 * k, -h.origin.y * k * k * 0.95, -0.25 * k), LIN); sfx("woodcrack"))
	room.n.window.visible = false; undo.append(func(): room.n.window.visible = true); var c := Chamber.new(); add_child(c); undo.append(func(): c.queue_free()); c.room = room; c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(1.62, 1.6, 2.2)); c.stars(500, 14, 30); var city := c.node(Vector3(0, -6, -14)); for i in 260: c.box(Chamber.glows([Color(1, 0.75, 0.35), Color(1, 0.9, 0.7), Color(0.7, 0.85, 1)][i % 3], 3), Vector3.ONE * randf_range(0.03, 0.10), Vector3(randfn(0, 6), randf_range(-0.3, 0.3), randfn(0, 4)), Vector3.ZERO, city)
	_open_wall(Vector3(1.62, 1.74, 2.0), Vector2(0.82, 0.86))
	every(func(_t, d): shake = maxf(shake, 0.35 if T < 5.0 else 0.1); city.position.y -= d * maxf(0.0, T - 1.0) * 1.4; city.scale = Vector3.ONE * maxf(0.15, 1.0 - T * 0.08)); wash(Color(1.0, 0.7, 0.4), 0.0, 0.1); light(1, Color(1.0, 0.55, 0.2), 1.6, Vector3(1.6, 0.4, 1.5))
func fx_drill() -> void:
	room.lift_force = 1.0; for i in 5: later(i * 0.7 + 0.01, func(): sfx("ding"))
	var ps := []; for i in 7: var p := D.person(["guard_1974", "relief", "guard_1961", "starter", "guard_1961", "guard_1974", "other"][i], Vector3(9, 0, 9), -PI / 2); ghost(p, 0.80); ps.append(p)
	every(func(t, _d): for i in ps.size(): var k := (T - 0.8 - i * 0.7) / 3.2; ps[i].visible = k > 0.0 and k < 1.0; ps[i].position = Vector3(0.0, 0, 1.9).lerp(Vector3(-2.9, 0, 0.8), clampf(k, 0, 1)); ps[i].rotation.y = -1.95 if i != 5 or k < 0.35 or k > 0.6 else 1.7); var n := [0.0]; every(func(_t, d): n[0] -= d; if n[0] < 0.0 and T < 6.5: n[0] = randf_range(0.05, 0.16); snd.one("step%d" % (randi() % 5), -5, randf_range(0.8, 1.1), Vector3(randf_range(-2, 0), 0, 1.5)))
func fx_reader() -> void:
	sfx("channel"); room.snow = 1.0; later(1.3, func(): sfx("channel"); room.snow = 0.0); var c := Chamber.new(); add_child(c); undo.append(func(): c.queue_free()); c.position = FAR; c.build("dark", room); for x in c.get_children(): x.queue_free()
	c.box(Chamber.tile("plaster", Color(0.45, 0.45, 0.5)), Vector3(5, 3, 0.1), Vector3(0, 1.5, -1.8)); var p := c.person("guest_3", Vector3(0, 0, -0.60), 0.0, "sit"); p.look_at_point(FAR + Vector3(0.05, 1.02, 0.4)); later(2.6, func(): p.look_at_point(FAR + Vector3(0, 1.28, 0.55))); c.box(Chamber.tile("planks", Color(0.3, 0.3, 0.32)), Vector3(0.85, 2.0, 0.06), Vector3(0.95, 1.0, -1.72)); c.lamp(Color(0.8, 0.9, 1.0), 1.4, Vector3(0, 1.0, 0.25), 3); room.k.cctv_at = Transform3D(Basis(), FAR + Vector3(0, 1.28, 0.55)); undo.append(func(): room.k.erase("cctv_at")); every(func(_t, _d): room.k.mon_note = "HELLO"); undo.append(func(): room.k.erase("mon_note"))
func fx_reset() -> void: await wait(0.6); sfx("breaker"); await wash(Color.BLACK, 1.0, 0.15); await wait(0.5); sfx("ding"); washed.a = 0.0; var p := D.person("starter", Vector3(-2.7, 0, 0.8), PI / 2, "", 1.0, 2); await move(Vector3(0.4, 1.6, 0.5), LIFT, 0.4); visitor(p, Vector3(-1.2, 0, 0.75))
func fx_behind() -> void:
	room.k.figure_real = true; undo.append(func(): room.k.figure_real = false; room.k.erase("cctv_at")); room.k.cctv_at = Transform3D(Basis.looking_at((Vector3(0.0, 1.30, -0.5) - Vector3(0.62, 1.75, -1.55)).normalized()), Vector3(0.62, 1.75, -1.55)); var f := room.figure; f.visible = true; f.stoop(1.0)
	every(func(_t, _d): f.position = Vector3(base.origin.x + 0.06, 0, base.origin.z + 0.85 - 0.42 * smoothstep(1.0, 4.4, T)); f.rotation.y = PI); snd.one("heartbeat", -4); later(1.1, func(): snd.one("heartbeat", -2)); later(2.1, func(): snd.one("heartbeat", 0)); later(3.0, func(): snd.one("breath", 2)); g.state.ch = 1; g.state.screen = true
func fx_reflection() -> void:
	g.state.screen = false; hide_hands = true; room.k.figure_real = true; var f := D.thing(Vector3(0.35, 0, 0.9), PI, false); f.rotation.y = 0.0 + PI; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.disable_fog = true; m.albedo_color = Color(0.75, 0.85, 1.0, 0.0); m.uv1_scale = Vector3(-1, 1, 1); m.uv1_offset = Vector3(1, 0, 0); m.texture_repeat = true; undo.append(func(): room.k.figure_real = false)
	var vp := SubViewport.new(); vp.size = Vector2i(420, 260); vp.msaa_3d = Chamber.msaa; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; D.add_child(vp); var c := Camera3D.new(); vp.add_child(c); c.fov = 62; c.cull_mask = 1 | 2; c.current = true; c.global_transform = look(Vector3(-0.05, 1.5, -1.6), Vector3(0.05, 1.42, 1.5)); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.6, 0.7, 1.0); e.ambient_light_energy = 0.35; c.environment = e; m.albedo_texture = vp.get_texture()
	var q := QuadMesh.new(); q.size = Vector2(1.02, 0.63); D._mesh(q, m, pos("screen") + Vector3(0, 0, 0.055), Vector3.ZERO, null); every(func(_t, _d): m.albedo_color.a = 0.75 * smoothstep(0.8, 3.0, T); f.position.z = 0.9 - 0.9 * smoothstep(2.0, 5.0, T)); g.state.flash = false; light(0, Color(0.6, 0.7, 1.0), 0.35, Vector3(0.4, 2.2, 0.2))
func fx_signal() -> void:
	g.state.flash = false; dim(0.25, 0.4); var m := Mats.flat(Color(0.2, 0.18, 0.1), 0.6, 0, 0.0, Color(1.0, 0.92, 0.7)); D.box(m, Vector3(0.96, 0.028, 0.02), Vector3(0, 0.018, 1.93)); var times := []; var a := 0.7; for i in 9: times.append(a); a += 0.24
	times.append(a + 0.9); every(func(_t, _d): var on := times.any(func(x): return T > x and T < x + 0.12); m.emission_energy_multiplier = 9.0 if on else 0.0; light(0, Color(1.0, 0.92, 0.7), 1.5 if on else 0.0, Vector3(0, 0.12, 1.75))); for x in times: later(x, func(): sfx("click"))

# ------------------------------------------------------------------ what this ending leaves lying about, or brings along
func dress() -> void:
	var red := Mats.flat(Color(0.45, 0.02, 0.02), 0.3)
	match id:
		"abandoned": later(3.4, func(): load_set("dark"); swing(0.22, 1.8); sfx("creak"))
		"unpaid": tw(5.0, func(k): fx("mono", k))
		"letgo": for s in [-1, 1]: D.person("guard_1961" if s < 0 else "guard_1974", Vector3(-2.42, 0, 0.8 + s * 0.40), PI / 2, "escort_r" if s < 0 else "escort_l", 1.0, 2)
		"promotion": carry(D.item("redcard", Vector3.ZERO), Vector3(-0.12, -0.10, -0.36), Vector3(1.25, 0.15, 0.06), 1.5)
		"stolecat": carry(D.item("cat", Vector3.ZERO), Vector3(-0.14, -0.40, -0.46), Vector3(0.1, 0.5, 0), 1.0)
		"stolefish": carry(D.item("mug_fish", Vector3.ZERO), Vector3(-0.12, -0.20, -0.34), Vector3(0.45, 0.8, 0), 1.2)
		"exemplary":
			var o := D.node(); for i in 12: D.box(Mats.flat(Color(0.05, 0.12, 0.45), 0.5), Vector3(0.05, 0.03, 0.004), Vector3(cos(i * PI / 6) * 0.05, sin(i * PI / 6) * 0.05, 0), Vector3(0, 0, i * PI / 6), o)
			D.cyl(Mats.flat(Color(0.95, 0.95, 0.92), 0.5), 0.045, 0.01, Vector3(0, 0, 0.004), Vector3(PI / 2, 0, 0), -1, o); D.write("0", Vector3(0, 0, 0.011), 0.07, Color(0.05, 0.12, 0.45), 0, 1.0, o); for x in [-0.022, 0.022]: D.box(Mats.flat(Color(0.05, 0.12, 0.45), 0.5), Vector3(0.025, 0.12, 0.003), Vector3(x, -0.09, -0.003), Vector3.ZERO, o)
			carry(o, Vector3(-0.12, -0.10, -0.40), Vector3(-0.1, 0, 0.05))
		"fasthands": var p := D.person("relief", Vector3(-2.75, 0, 0.95), PI / 2, "", 1.0, 2); var toast := D.box(Mats.flat(Color(0.6, 0.35, 0.15), 0.9), Vector3(0.095, 0.014, 0.095), Vector3(0, 0, 0.105), Vector3(0.12, 0, 0), p); p.put_on(toast, 0.168); heard(p); p.act("watch", Vector3.INF, true); later(1.7, func(): p.release()); later(1.9, func(): p.look_at_point(Vector3(-2.75, 1.6, 0.7)); p.walk_to(Vector3(-1.35, 0, 1.35), 1.2, -PI / 2 - 0.3))
		"notmyproblem": g.state.cd = 31.0; var p := D.person("starter", Vector3(-2.75, 0, 1.10), PI / 2, "", 1.0, 2); heard(p); later(1.0, func(): p.walk_to(Vector3(-0.3, 0, 1.15), 0.95, PI))
		"roster": var p := D.person("pyjamas", Vector3(-2.75, 0, 1.0), PI / 2, "", 1.0, 2); heard(p); p.express("squint", 0.6); later(0.4, func(): p.act("yawn")); later(2.4, func(): p.walk_to(Vector3(-1.35, 0, 1.40), 0.7, 0.9))
		"donotquit": var p := D.person("relief", Vector3(-0.3, 0, 1.25), -PI / 2 - 0.3, "offer", 1.0, 2); room.chair_vel = Vector2(0.8, 0.9)
		"evacuation": var p := D.thing(Vector3(0.1, 0, 1.5), -PI / 2 - 0.2); every(func(t, _d): p.rotation.z = sin(t * 0.8) * 0.05)
		"pauline": var o := D.node(); D.ball(Chamber.tile("carpet", Color(0.42, 0.28, 0.14)), 0.07, Vector3.ZERO, Vector3(1.0, 1.0, 2.4), o); D.box(Mats.flat(Color(0.35, 0.02, 0.05), 0.3), Vector3(0.12, 0.08, 0.05), Vector3(0.02, -0.12, -0.12), Vector3.ZERO, o); D.cyl(Mats.flat(Color(0.8, 0.6, 0.2), 0.2, 1.0), 0.004, 0.12, Vector3(0.02, -0.075, -0.12), Vector3(0, 0, PI / 2), -1, o); carry(o, Vector3(-0.22, -0.20, -0.40), Vector3(0.2, 0.3, 0))
		"longdistance":
			var h := D.node(Vector3(0, 0.56, 1.86)); D.cyl(red, 0.014, 0.17, Vector3.ZERO, Vector3(0, 0, PI / 2), -1, h); for s in [-1, 1]: D.ball(red, 0.030, Vector3(s * 0.085, -0.014, 0), Vector3.ONE, h)
			for i in 16: D.ball(red, 0.007, Vector3(0.0 + sin(i * 1.7) * 0.008, 0.74 - i * 0.011, 1.90 - i * 0.002)); 
			every(func(t, _d): h.rotation.z = sin(t * 1.5) * 0.14)
		"employee": var o := D.node(Vector3(-0.36, 1.05, 1.90), PI); D.box(Mats.flat(Color(0.6, 0.42, 0.12), 0.25, 1.0), Vector3(0.34, 0.44, 0.02), Vector3.ZERO, Vector3.ZERO, o); D.box(Mats.flat(Color(0.75, 0.45, 0.45), 0.9), Vector3(0.29, 0.29, 0.022), Vector3(0, 0.04, 0), Vector3.ZERO, o); D.write("EMPLOYEE OF\nTHE MONTH", Vector3(0, -0.165, 0.014), 0.034, Color(0.1, 0.07, 0.03), 0, 1.0, o); var p := D.person("guard", Vector3.ZERO, 0.0, "", 0.155); p.express("smile", 0.6); p.reparent(o, false); p.position = Vector3(0, -0.150, 0.0); p.scale = Vector3(0.155, 0.155, 0.05); p.freeze(); o.rotation.z = -0.03; D.box(Mats.flat(Color(0.5, 0.55, 0.62), 0.95), Vector3(0.34, 0.14, 0.006), Vector3(0, 0.75, 1.925))
		"watchedpot": load_set("light"); every(func(_t, _d): var q := maxf(0.0, sin(T * 1.1)); room.door_angle = q * 0.018; spot_k = q * 0.4; room.door_shake = maxf(room.door_shake, 0.12))
		"ow": var o := D.node(Vector3(-0.12, 1.12, 1.885), PI); o.rotation.z = 0.5; D.box(Mats.flat(Color(0.72, 0.47, 0.30), 0.85), Vector3(0.66, 0.17, 0.010), Vector3.ZERO, Vector3.ZERO, o); D.box(Mats.flat(Color(0.88, 0.80, 0.66), 0.9), Vector3(0.20, 0.155, 0.014), Vector3.ZERO, Vector3.ZERO, o); for i in 22: D.cyl(Mats.flat(Color(0.4, 0.24, 0.14), 0.9), 0.005, 0.012, Vector3((-0.30 if i < 11 else 0.13) + (i % 11 % 4) * 0.053, -0.05 + floorf(i % 11 / 4.0) * 0.05, 0), Vector3(PI / 2, 0, 0), -1, o)
		"lunchbreak": for q in [["sandwich", -0.36, 1.45], ["crisps", 0.02, 1.40], ["chocolate", 0.36, 1.47]]: D.cyl(Mats.flat(Color(0.88, 0.88, 0.84), 0.15), 0.085, 0.014, Vector3(q[1], 0.008, q[2]), Vector3.ZERO, 0.12); D.item(q[0], Vector3(q[1], 0.018, q[2]), 0.5)
		"duet":
			var d := D.item("duck", Vector3(0, 0.004, 1.42), 0.0, 1.6); d.rotation.y = 0.0; for t0 in [0.8, 2.0, 3.2]: later(t0, func(): sfx("squeak"); if t0 == 2.0: room.door_shake = 0.8)
			every(func(_t, _d): d.scale.y = 1.6 * (1.0 - 0.25 * maxf(0.0, 1.0 - minf(absf(T - 0.9), absf(T - 3.3)) * 6.0)))
		"habit": D.item("mug_tea", Vector3(0.12, 0.004, 1.40), -0.7, 1.3); note("the usual?", 0.24, 0.12, Vector3(-0.14, 0.06, 1.44), PI + 0.15, 0.10, Color(0.92, 0.9, 0.82), Color(0.05, 0.12, 0.45), "reenie-beanie", 0.2)
		"handshake":
			var a := D.node(Vector3(0, 0.76, 1.95), PI); D.cyl(Mats.flat(Color(0.7, 0.3, 0.4), 0.9), 0.034, 0.40, Vector3(0, 0, -0.16), Vector3(PI / 2, 0, 0), 0.028, a); var sk := Mats.flat(Color(0.62, 0.40, 0.30), 0.6); D.ball(sk, 0.036, Vector3(0, 0, 0.065), Vector3(1.0, 0.7, 1.2), a); for i in 4: D.cyl(sk, 0.0085, 0.075, Vector3(-0.026 + i * 0.017, 0, 0.125), Vector3(PI / 2, 0, 0), 0.007, a)
			D.cyl(sk, 0.009, 0.05, Vector3(0.042, 0.012, 0.075), Vector3(PI / 2, 0.6, 0), 0.008, a); every(func(_t, _d): a.position.z = 2.06 - 0.24 * clampf((T - 1.2) * 1.6, 0, 1); a.position.y = 0.76 + (sin((T - 2.2) * 9.0) * 0.022 * maxf(0.0, 1.0 - (T - 2.2) / 1.8) if T > 2.2 else 0.0))
		"policy": _post(["what red\nbutton??", "WHAT\nRUG", "define\n\"feed\"", "ON\nSTRIKE", "rule 3 is\nabout ME"], Color(0.92, 0.88, 0.70))
		"penpals": _post(["merry\nxmas!", "the hip\nis fine", "they painted\nit pink again", "still here", "x"], Color(0.80, 0.86, 0.95))
		"extralarge": D.item("pizza", Vector3(0.40, 0.004, 1.30), 0.4, 0.9); var s := D.box(Mats.flat(Color(0.85, 0.55, 0.18), 0.8), Vector3(0.13, 0.010, 0.17), Vector3.ZERO); var cr := D.cyl(Mats.flat(Color(0.5, 0.28, 0.10), 0.9), 0.012, 0.13, Vector3.ZERO, Vector3(0, 0, PI / 2)); every(func(_t, _d): s.position = Vector3(0, 0.33, 1.55 + minf(0.6, maxf(0.0, T - 1.2) * 0.5)); s.visible = T < 2.2; cr.visible = T > 2.8; cr.position = Vector3(0, 0.31, 1.98 - minf(0.22, maxf(0.0, T - 2.8) * 0.5)))
		"compulsion": var b := D.node(pos("redbutton")); D.cyl(red, 0.030, 0.018, Vector3.ZERO, Vector3.ZERO, 0.027, b); room.n.redbutton.visible = false; undo.append(func(): room.n.redbutton.visible = true); var o := pos("redbutton"); every(func(_t, _d): var k := maxf(0.0, T - 1.3); b.position = o + Vector3(k * 0.06, maxf(-0.90, -0.02 * k - (maxf(0, k - 0.75) * maxf(0, k - 0.75)) * 3.0), k * 0.42); b.rotation.x = k * 8.0)
		"deadman": red_hand(); D.item("mug_tea", pos("redbutton") + Vector3(0.24, 0.01, 0.10), 0.3); D.item("sandwich", pos("redbutton") + Vector3(-0.22, 0.0, 0.16), 0.3); room.red_down = true; undo.append(func(): room.red_down = false)
		"overkill": var a := D.item("axe", pos("redbutton") + Vector3(0.02, 0.24, 0.05)); a.rotation = Vector3(0.25, 0.4, 2.6); room.count_text = " OW"
		"followwire": var at := pos("redbutton") + Vector3(0.20, 0.36, -0.05); var b := D.node(at); D.cyl(Mats.flat(Color(0.75, 0.55, 0.16), 0.2, 1.0), 0.055, 0.075, Vector3.ZERO, Vector3.ZERO, 0.02, b); D.ball(Mats.flat(Color(0.05, 0.05, 0.05), 0.4), 0.012, Vector3(0, -0.04, 0), Vector3.ONE, b); D.cyl(red, 0.0025, 1.6, at + Vector3(0, 0.83, 0)); every(func(_t, _d): b.rotation.z = sin(T * 13.0) * 0.4 * maxf(0.0, 1.0 - absf(T - 1.6)))
		"paused", "museumpiece": _museum()
		"gold":
			for i in 7: D.cyl(Mats.flat(Color(0.75, 0.55, 0.2), 0.25, 1.0), 0.016, 0.012, pos("redbutton") + Vector3(randf_range(-0.35, 0.35), -0.02, randf_range(0.05, 0.22)), Vector3(randf(), 0, randf()))
			room.k.gold = 1.0
		"showingoff":
			room.lift_force = 1.0; for s in [-1, 1]: var p := D.person("soldier", Vector3(-2.5, 0, 0.8 + s * 0.34), PI / 2, "" if s < 0 else "carry"); var shell := SphereMesh.new(); shell.radius = 0.138; shell.height = 0.138; shell.is_hemisphere = true; var he := D.node(); D._mesh(shell, Mats.flat(Color(0.12, 0.16, 0.08), 0.6), Vector3.ZERO, Vector3.ZERO, he).scale = Vector3(0.88, 0.95, 1.08); p.put_on(he, 0.088)
			D.prop("cake", Vector3(-2.25, 1.02, 0.8), PI / 2, 1.0); D.write("SORRY", Vector3(-2.10, 1.07, 0.8), 0.06, Color(0.7, 0.05, 0.05), PI / 2)
		"wrongkey":
			for q in [[0.7, 0.05], [1.2, -0.07], [1.72, 0.03]]: D.box(Chamber.tile("planks", Color(0.62, 0.44, 0.28)), Vector3(0.05, 0.16, 1.35), Vector3(-2.05, q[0], 0.8), Vector3(q[1], 0, 0))
			note("CERTIFICATE\nof permanent closure", 0.56, 0.34, Vector3(-2.0, 1.42, 0.8), PI / 2, 0.055, Color(0.9, 0.84, 0.66), Color(0.35, 0.22, 0.03), "archivo")
		"looting": for q in [["crisps", 0.5, 0.0], ["chocolate", 0.72, 0.25], ["sandwich", 0.25, 0.2], ["cola", 0.65, -0.3], ["crisps", 0.9, 0.05], ["smallcan", 0.38, -0.25]]: D.item(q[0], Vector3(q[1], 0.03, q[2]), randf() * 3.0)
		"mother": note("buy bread\nring mum again", 0.24, 0.15, Vector3(0.40, 0.99, -1.20), 0.2, 0.05, Color(0.95, 0.88, 0.45), Color(0.08, 0.12, 0.4), "reenie-beanie", -0.75)
		"statue": _statue()
		"beanstalk": _vine()
		"naturallight": pass
		"replyall": later(2.0, func(): load_set("light"); swing(0.12, 1.6); sfx("creak"))
		"review": note("OUTSTANDING", 0.22, 0.07, pos("tank") + Vector3(0.0, 0.36, 0.14), 0, 0.03, Color(0.92, 0.9, 0.8), Color(0.6, 0.05, 0.05), "archivo")
		"hideseek":
			for i in 5: later(1.2 + i * 0.9, func(): snd.one("step%d" % i, 0, 0.8, Vector3(-1 + i * 0.4, 0, 0.6)))
			var p := D.thing(Vector3(1.4, 0, 0.9), -1.8); every(func(_t, _d): p.position.x = 1.6 - T * 0.42)
		"underfoot": pass
		"foryou": g.state.phone.line = "x"
		"bedrock": later(1.6, func(): snd.one("rumble", 2, 0.7))
func red_hand() -> void: var h: Node3D = load("res://assets/models/hand.glb").instantiate(); Mats.dress(h); D.add_child(h); for c in h.get_children(): if c is Node3D: c.position = Vector3.ZERO
func _post(words: Array, bg: Color) -> void:
	for i in words.size(): var n := note(words[i], 0.20, 0.11, Vector3(0, 0.76, 2.1), PI, 0.045, bg, Color(0.08, 0.10, 0.35)); var t0 := 1.2 + i * 0.62; var to := Vector3(-0.24 + (i % 3) * 0.24, 0.60 - floorf(i / 3.0) * 0.15, 1.60 - i * 0.012); every(func(_t, _d): var k := clampf((T - t0) * 1.7, 0, 1); n.visible = k > 0.0; n.position = Vector3(0, 0.76, 2.02).lerp(to, curve(k, OUT)); n.rotation = Vector3(0.25 * k, PI, sin(i * 5.0) * 0.18 * k)); later(t0, func(): sfx("paper"))
func _museum() -> void:
	var br := Mats.flat(Color(0.75, 0.55, 0.18), 0.22, 1.0); var pts := [Vector3(-1.1, 0, -0.55), Vector3(0.0, 0, -0.45), Vector3(1.0, 0, -0.6)] if id == "paused" else [Vector3(-0.9, 0, 0.35), Vector3(0.05, 0, 0.45), Vector3(0.95, 0, 0.30)]
	for p in pts: D.cyl(br, 0.016, 0.9, p + Vector3(0, 0.45, 0)); D.cyl(br, 0.13, 0.025, p + Vector3(0, 0.012, 0)); D.ball(br, 0.03, p + Vector3(0, 0.92, 0))
	for i in 2: for j in 13: var k := j / 12.0; D.ball(Mats.flat(Color(0.40, 0.03, 0.06), 0.95), 0.018, (pts[i] as Vector3).lerp(pts[i + 1], k) + Vector3(0, 0.86 - 0.22 * sin(k * PI), 0), Vector3(2.2, 1, 1))
	light(0, Color(1.0, 0.9, 0.7), 1.8, Vector3(0, 2.3, -0.2)); if id == "paused": note("PLEASE DO NOT\nTOUCH THE NUMBER", 0.42, 0.20, Vector3(0.45, 0.80, -0.62), 0.3, 0.042, Color(0.03, 0.03, 0.035), Color(0.9, 0.8, 0.5), "archivo", -0.5)
	else: var was_: Vector2 = room.k.chair; room.k.chair = Vector2(-1.45, -0.15); undo.append(func(): room.k.chair = was_); D.person("guard", Vector3(-0.05, 0, -0.35), 0.1, "", 1.0, 2).freeze(); note("NIGHT GUARD, 1987\nSTILL WORKING", 0.42, 0.20, Vector3(0.55, 0.85, 0.15), 0.35, 0.040, Color(0.03, 0.03, 0.035), Color(0.9, 0.8, 0.5), "archivo", -0.5)
	for i in 4: var p := D.person("child_%d" % (i + 1), Vector3(-0.75 + i * 0.42, 0, 0.35 if id == "paused" else 1.05), PI + 0.2 - i * 0.12, "", 1.0, 2); hat(p, Color(1.0, 0.76, 0.05)); if i == 2: later(2.2, func(): p.act("point"))
func _statue() -> void:
	hide_hands = true; var p := D.person("guard", Vector3(0, 0.16, 0.35), PI, "", 1.0, 2); var st := Chamber.tile("concrete", Color(0.72, 0.72, 0.68)); p.carve(st, Color(0.42, 0.42, 0.40))
	D.box(st, Vector3(0.66, 0.16, 0.66), Vector3(0, 0.08, 0.35)); D.box(Mats.flat(Color(0.7, 0.5, 0.15), 0.3, 1.0), Vector3(0.40, 0.10, 0.01), Vector3(0, 0.08, 0.015)); D.write("GUARD, 1987\nMIXED MEDIA", Vector3(0, 0.08, 0.008), 0.034, Color(0.08, 0.05, 0.01), PI); light(0, Color(1.0, 0.9, 0.72), 2.2, Vector3(0.5, 2.3, -0.7)); D.part("coat", Vector3(-0.27, 1.62, 0.33), PI / 2 + PI); var b := D.node(Vector3(0.02, 0.16 + p.crown() + 0.030, 0.33), PI); D.ball(Mats.flat(Color(0.35, 0.38, 0.45), 0.8), 0.045, Vector3.ZERO, Vector3(0.8, 0.85, 1.4), b); var hd := D.ball(Mats.flat(Color(0.25, 0.30, 0.38), 0.8), 0.027, Vector3(0, 0.045, 0.045), Vector3.ONE, b); D.cyl(Mats.flat(Color(0.8, 0.6, 0.2), 0.5), 0.007, 0.03, Vector3(0, 0.042, 0.078), Vector3(PI / 2, 0, 0), 0.001, b); every(func(t, _d): hd.rotation.y = floorf(sin(t * 1.3) * 2.0) * 0.4)
func _vine() -> void:
	var gm := Mats.flat(Color(0.10, 0.24, 0.07), 0.7); var lf := Mats.flat(Color(0.16, 0.38, 0.10), 0.6); lf.cull_mode = BaseMaterial3D.CULL_DISABLED; var at := Vector3(1.80, 0.35, 1.62); var v := []
	for i in 60: var a := i * 0.40; var r := 0.09 + sin(i * 0.3) * 0.03; var y := at.y + i * 0.055; v.append(D.ball(gm, 0.034, Vector3(at.x + cos(a) * r, y, at.z + sin(a) * r), Vector3(1.4, 1.2, 1.4))); if i % 3 == 1: v.append(D.ball(lf, 0.09, Vector3(at.x + cos(a) * (r + 0.09), y, at.z + sin(a) * (r + 0.09)), Vector3(1, 0.08, 0.6)))
	var hole := D.cyl(Mats.flat(Color(0.5, 0.75, 1.0), 1, 0, 3.0, Color(0.55, 0.80, 1.0)), 0.30, 0.01, Vector3(at.x - 0.04, 2.592, at.z - 0.04)); every(func(_t, _d): var top := 0.35 + T * 0.72; for s in v: s.visible = s.position.y < top; hole.visible = top > 2.55; light(0, Color(0.7, 0.88, 1.0), 2.2 if top > 2.55 else 0.0, Vector3(1.6, 2.3, 1.4)))
func _tower() -> void: ## forty-nine windows, seen from the bus stop
	await wash(Color.BLACK, 1.0, 0.7); var c := _elsewhere("dark"); for x in c.get_children(): x.queue_free()
	c.box(Chamber.tile("brick", Color(0.20, 0.17, 0.17), 0.9, 0.3), Vector3(7.4, 13, 3), Vector3(0, 6.5, -11)); for r in 7: for k in 7: var p := Vector3((k - 3) * 0.95, 3.2 + r * 1.35, -9.48); var b := c.box(Chamber.glows(Color(0.35, 1.0, 0.55), 2.2), Vector3(0.52, 0.85, 0.02), p); b.visible = false; b.set_meta("at", (6 - r) * 7 + k); var o := c.person({"head": "abcefg"[k * 3 % 6], "wear": "uniform", "shirt": "#07100c", "legs": "#050807"}, p + Vector3(0, -0.42, 0.05), 0.0, "", 0.40, 0); o.scale.z = 0.05; o.freeze(); o.visible = false; every(func(_t, _d): var on: bool = T > 6.4 + b.get_meta("at") * 0.035; b.visible = on; o.visible = on)
	c.box(Chamber.tile("concrete", Color(0.12, 0.13, 0.15), 0.12), Vector3(30, 0.1, 24), Vector3(0, -0.05, -8)); c.cyl(Mats.flat(Color(0.05, 0.05, 0.06)), 0.04, 3.2, Vector3(1.9, 1.6, -3.4)); c.ball(Chamber.glows(Color(1.0, 0.7, 0.35), 5), 0.10, Vector3(1.9, 3.2, -3.4)); c.lamp(Color(1.0, 0.68, 0.34), 2.0, Vector3(1.9, 3.0, -3.2), 6); c.person("commuter", Vector3(1.45, 0, -3.5), PI + 0.4); c.lamp(Color(0.35, 1.0, 0.55), 1.4, Vector3(0, 6, -8), 9)
	var rain := []; for i in 160: rain.append(c.box(Mats.flat(Color(0.4, 0.5, 0.6), 0.3, 0, 0.4, Color(0.5, 0.6, 0.7)), Vector3(0.004, 0.22, 0.004), Vector3(randf_range(-4, 4), randf_range(0, 6), randf_range(-6, -1))))
	every(func(_t, d): for o in rain: o.position.y -= 8.0 * d; if o.position.y < 0.0: o.position.y += 6.0)
	cut(FAR + Vector3(0.4, 1.5, 0), FAR + Vector3(0.2, 4.6, -9)); snd.rain = true; wash(Color.BLACK, 0.0, 1.0); await move(FAR + Vector3(0.2, 1.5, -0.6), FAR + Vector3(0.2, 5.4, -9), 6.0, LIN)

# ------------------------------------------------------------------ running
func play(ending: Dictionary, card: Callable) -> void:
	stop(); token += 1; var my := token; active = true; done = false; T = 0.0; id = ending.id; on_card = card; base = you.cam.global_transform if you.cam.global_position.length() < 8.0 else you.walk_xf; you.free = true; hide_hands = false; fov = 0.0; seed(id.hash())
	D = Chamber.new(); D.room = room; add_child(D)
	if Chamber.props == null: Chamber.props = load("res://assets/models/setprops.glb").instantiate(); Mats.dress(Chamber.props)
	var sc: Dictionary = ending.scene
	find_directors()
	if sc.get("title", false) and not directors.get(id): skip(); return
	if room.visitor: room.visitor.queue_free(); room.visitor = null; room.lift_force = -1.0
	if directors.get(id): director = directors[id].new(); director.st = self; await director.call(id if director.has_method(id) else id + "_")
	else: dress(); await _run(sc)
	if my == token: skip()

func _run(sc: Dictionary) -> void:
	var f: String = sc.get("fx", ""); var c: String = sc.get("cam", "")
	if f and f != "doorfall" and has_method("fx_" + f):
		if f == "coin": await fx_coin()
		else: call("fx_" + f)
	if id == "dingdong": await wait(0.8)
	if c and not sc.has("door"):
		if f == "coin": await wait(3.0)
		else: await call("cam_" + c)
	if id == "allon": await _tower()
	if f == "off": await wait(1.3)
	if sc.has("door"):
		if c == "flap":
			await cam_flap(); await wash(Color.BLACK, 1.0, 0.2); load_set(sc.door, true); await settled(); room.n.door_leaf.visible = false; spot_k = 0.0; hide_hands = true; cut(Vector3(0.6, 1.0, 5.2), Vector3(-1.4, 5.8, 40)); base = look(Vector3(0.4, 0.8, 3.4), Vector3(-0.5, 5.2, 11.0)); await wash(Color.BLACK, 0.0, 0.6); await wait(3.4)
		elif id == "dingdong": load_set("hallwayman", true); await settled(); sfx("creak"); await swing(1.7, 2.2); await wait(3.2); await swing(0.0, 1.4); sfx("clunk"); await wait(0.5)
		else: await open_door(sc)
	if c == "" and not sc.has("door"): await wait(4.4 if f == "locker" else 2.6)
	if sc.has("fade"): await wash(Color(String(sc.fade)), 0.82, 1.1)

func skip() -> void:
	if active and not done: done = true; on_card.call()

## The report is on its way: let go of anything that would colour or hide the paper. Gives back how much its own lamp has to make up for.
func settle() -> float:
	var a := washed.a; var c := washed; var was := {}
	for k in ["off", "lids", "peep", "slats", "grille", "frost", "mono", "warp"]: was[k] = ui.get_fx(k)
	if was.off > 0.0: room.dim = 0.0; g.state.flash = false
	for o: Node in [D, ch]: if o: for l: Light3D in o.find_children("*", "Light3D", true, false): var on := l.visible; l.visible = false; l.light_cull_mask &= ~Paper.PAGE; l.visible = on # a report is read by its own lamp
	var at := base * Vector3(0, 0, -0.4); var fill := 0.0
	for l in room.light_fx: # the two lamps of the room that scenes move about: too near or too strong, they burn a hole into the page
		var d := maxf(l.global_position.distance_to(at), 0.02); var there := l.light_energy * pow(maxf(1.0 - pow(d / l.omni_range, 4.0), 0.0), 2.0) * pow(d, -l.omni_attenuation)
		if there > (0.5 if d < 0.7 else 2.0): var on := l.visible; l.visible = false; l.light_cull_mask &= ~Paper.PAGE; l.visible = on; fill = 0.16
	tw(0.7, func(k): washed = Color(c, lerpf(a, minf(a, 0.22), k)); for q in was: if was[q] > 0.0 and q != "mono": fx(q, was[q] * (1.0 - k)))
	return fill

func update(dt: float, t: float) -> void:
	if ch: ch.update(dt)
	if D: D.update(dt)
	shake = maxf(0.0, shake - dt * 1.3)
	if hole and not active: _hole(t)
	if not active: return
	T += dt
	for j: Job in jobs.duplicate():
		j.t += dt; var k := minf(1.0, j.t / j.dur)
		if j.f.is_valid(): j.f.call(curve(k, j.ease))
		if k >= 1.0: jobs.erase(j); j.over.emit()
	for f in ticks.duplicate(): f.call(t, dt)
	var xf := base; var s := 0.0 if you.calm else shake + bob * 0.03
	xf.origin += Vector3(sin(t * 71.0), sin(t * 57.0), sin(t * 63.0)) * 0.016 * s; xf.basis = xf.basis * Basis(Vector3.BACK, sin(t * 49.0) * 0.008 * s)
	you.cam.global_transform = xf; you.cam.fov = clampf(66.0 + fov, 30, 100); you.rig.visible = not hide_hands
	if hide_hands: you.torch.on = false
	fx("wash", washed)
	var l := room.light_chamber
	if ch: l.light_color = ch.glow; l.global_position = ch.global_transform * ch.glow_at; l.light_energy = ch.glow_e * spot_k; l.visible = l.light_energy > 0.02
	else: l.light_energy = 0.0; l.visible = false

func stop() -> void:
	if hole: peephole(false)
	token += 1; for u in undo: u.call()
	undo = []; jobs = []; ticks = []; active = false; spot_k = 0.0; shake = 0.0; bob = 0.0; fov = 0.0; washed = Color(0, 0, 0, 0)
	if ch: ch.queue_free(); ch = null
	if is_instance_valid(gone): gone.queue_free()
	if D: D.queue_free(); D = null
	room.visible = true; room.light_chamber.light_energy = 0.0; room.n.door_leaf.remove_meta("held"); you.rig.visible = true; you.free = false; you.ink.all = 0.0; snd.disco = false; snd.rain = false
	for l in room.light_fx: l.light_energy = 0.0; l.visible = false; l.light_cull_mask |= Paper.PAGE
	for k in ["mono", "warp", "off", "lids", "peep", "slats", "grille", "frost"]: fx(k, 0.0)
	fx("wash", Color(0, 0, 0, 0)); fx("tint", Vector3.ONE); fx("grain", grain)
