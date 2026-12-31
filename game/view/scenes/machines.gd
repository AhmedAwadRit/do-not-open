extends RefCounted
## The Machines: the terminal, the monitor and the radio, and what they do when they are asked nicely.
const K := preload("res://view/scenes/buttons.gd") ## its helpers
var st: Stage
const TERM := Vector3(1.626, 0.985, -1.644)

# ------------------------------------------------------------------ helpers
## The terminal's own words are put away; this one says what the scene wants.
static func _term(s: Stage, text := "") -> Label3D:
	var was: Label3D = s.room.labels.term; var l: Label3D = was.duplicate(); was.get_parent().add_child(l); was.visible = false; l.visible = true; l.text = text
	s.undo.append(func() -> void: was.visible = true; if is_instance_valid(l): l.queue_free())
	return l
## The monitor shows this camera. Your own label in the corner of the picture.
static func _tube(s: Stage, at: Transform3D, label := "") -> void:
	K._state(s, "screen", true); K._power(s, "console", true); K._state(s, "ch", 1); K._state(s, "camera_blind", false); s.room.k.cctv_at = at; s.undo.append(func() -> void: s.room.k.erase("cctv_at"); s.room.k.erase("mon_note"); s.room.snow = 0.0)
	if label:
		var a: Label = s.room.mon_label; var b := a.duplicate() as Label; a.get_parent().add_child(b); a.visible = false; b.visible = true; b.text = label; s.undo.append(func() -> void: a.visible = true; if is_instance_valid(b): b.queue_free())
## A burst of snow between two pictures, with a click
static func _cut_tube(s: Stage, f: Callable) -> void: s.room.snow = 1.0; K._snd(s, "channel", -6, 1.0, Vector3(-0.05, 1.5, -1.76)); f.call(); s.later(0.16, func() -> void: s.room.snow = 0.0)
## Somebody who is only a shadow
static func _shade(p: Node3D) -> void: for mi: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
static func _clear(o: Node3D, a: float) -> void: for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false): mi.transparency = a

# ------------------------------------------------------------------ the endings
## One letter at a time. Each one switches on a row of cabinets behind the door.
func sudo() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; var head := "> OPEN DOOR\n> SUDO OPEN DOOR\n\nACCESS GRANTED.\n"; var say := "WHY DIDN'T YOU JUST SAY"; var t := _term(st, head); var n := {i = 0, rows = 0}; var c := st.load_set("server"); var lamps := []; var rows := []; var bright := []
	for x in c.find_children("*", "Light3D", true, false): bright.append([x, x.light_energy]); x.light_energy = 0.0
	for i in 9:
		var row := []; for x in c.get_children(): if x is Node3D and absf(absf(x.position.x) - 1.12) < 0.02 and absf(x.position.z + 0.95 + i * 0.70) < 0.05: row.append(x); x.visible = false
		rows.append(row); lamps.append(c.lamp(Color(0.55, 0.80, 1.0), 0.0, Vector3(0, 2.0, -0.95 - i * 0.70), 1.9))
	var far: Label3D = null; for x in c.find_children("*", "Label3D", true, false): if x.position.distance_to(Vector3(0, 1.86, -7.935)) < 0.05: far = x
	var px := far.pixel_size if far else 0.0
	var sb: Node3D = c.find_child("sb", true, false); if sb: sb.visible = false
	for x in c.find_children("*", "MeshInstance3D", true, false): if x.position.y > 2.75 and x.position.y < 2.79: x.visible = false; bright.append([x, -1.0])
	st.every(func(tm: float, _d: float) -> void:
		var cur := "_" if fmod(tm, 0.7) < 0.40 else " "; t.text = head + say.substr(0, n.i) + cur; st.room.light_term.light_energy = 0.16 if cur == "_" else 0.08
		if far: far.pixel_size = px * 1.75; far.text = (say.substr(0, n.i).replace("YOU JUST", "YOU\nJUST") + cur) if n.rows >= 9 else "")
	st.room.light_term.light_energy = 0.12; await st.move(Vector3(1.50, 1.11, -1.27), TERM + Vector3(-0.01, 0.02, 0), 0.9); await st.wait(0.35)
	while n.i < 11:
		n.i += 1; await st.wait(0.105)
		if say[n.i - 1] != " ": st.sfx("relay")
	st.mark("reveal"); st.sfx("creak"); st.swing(1.95, 2.2); await st.move(Vector3(0.12, 1.58, 1.05), Vector3(0.0, 1.46, 4.0), 1.6); st.move(Vector3(0.04, 1.60, 1.70), Vector3(0.0, 1.52, 5.0), 1.95, Stage.LIN)
	while n.i < say.length():
		n.i += 1
		if say[n.i - 1] == " ": await st.wait(0.10); continue
		st.sfx("relay")
		if n.rows < 9:
			var r: int = n.rows; n.rows += 1; var l: OmniLight3D = lamps[r];
			for x: Node3D in rows[r]: x.visible = true
			st.tw(0.22, func(k: float) -> void: l.light_energy = 1.25 * (k if fmod(k * 7.0, 1.0) > 0.3 else 0.1), Stage.LIN)
			if r == 4: st.mark("key")
		await st.wait(0.155)
	if sb: sb.visible = true
	for q in bright:
		var l: Node3D = q[0]; if q[1] < 0.0: continue
		if absf(l.position.z + 7.88) < 0.02: st.tw(0.5, func(k: float) -> void: l.light_energy = q[1] * k)
	await st.wait(0.25); st.mark("peak"); await st.move(Vector3(0.0, 1.66, 7.1), Vector3(0, 1.80, 10.0), 2.7); st.mark("resolve"); await st.wait(1.3)

## You are taken off the list in the right order: shadow, hand, picture.
func deleted() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.10, 0.6); st.sfx("relay"); st.snd.hush(12.0); var me := st.D.person("guard", Vector3(0.42, 0, 0.42), 0.0, "", 1.0, 1); _shade(me); var L := SpotLight3D.new(); st.D.add_child(L); L.light_color = Color(1.0, 0.90, 0.74); L.light_energy = 0.0; L.spot_range = 7.0; L.spot_angle = 40.0; L.shadow_enabled = true; L.light_size = 0.02; L.shadow_bias = 0.02; L.position = Vector3(1.30, 1.75, -1.55); L.basis = Basis.looking_at(Vector3(-0.35, 1.15, 1.95) - L.position)
	st.tw(0.6, func(k: float) -> void: L.light_energy = 7.0 * k); await st.move(Vector3(0.62, 1.60, 0.10), Vector3(-0.30, 1.20, 1.95), 1.1); me.act("wave"); await st.wait(0.9); st.mark("reveal"); await st.wait(0.3); K._snd(st, "relay", -6, 0.8); await st.tw(1.3, func(k: float) -> void: L.shadow_opacity = 1.0 - k); await st.wait(0.15)
	# the hand against the lamp
	st.dim(1.0, 0.5); st.tw(0.5, func(k: float) -> void: L.light_energy = 7.0 - 5.6 * k); var a := K._arm(st, true); var q := {up = 0.0, gone = 0.0}; var open := Hands.shape("open"); a.set_pose(open); var bulb: Vector3 = st.room.n.bulb.global_position + Vector3(0, -0.06, 0)
	st.every(func(t: float, _d: float) -> void: var k: float = q.up; var to := (bulb - st.base.origin).normalized(); var at := st.base.origin + to * 0.36 + st.base.basis * Vector3(-0.02, -0.095 - 0.35 * (1.0 - k), 0.0); a.put(K._w(at, st.base.basis * Vector3(0.10 + 0.05 * sin(t * 1.3), 1.0, 0.10), st.base.basis * Vector3(-0.1, -0.1, 1.0)), st.base * Vector3(-0.30, -0.50, 0.0), st.base.basis * Vector3(-1, -0.6, 0)); a.visible = q.gone < 0.99; _clear(a, clampf(q.gone, 0.0, 1.0)))
	st.move(Vector3(0.30, 1.52, 0.70), bulb + Vector3(0, -0.05, 0), 1.0); await st.wait(0.35); await K._to(st, q, "up", 1.0, 0.8); st.mark("key"); await st.wait(0.5); await K._to(st, q, "gone", 1.0, 2.6, Stage.LIN); await st.wait(0.1)
	# the camera that no longer has anything to look at
	var eye := Vector3(0.905, 2.415, -1.385); var red := Mats.flat(Color(0.35, 0.02, 0.02), 0.3, 0, 7.0, Color(1.0, 0.08, 0.04)); st.D.ball(red, 0.0085, eye, Vector3.ONE); var rl := st.D.lamp(Color(1.0, 0.10, 0.05), 0.35, eye + Vector3(-0.02, -0.02, 0.05), 0.6); st.tw(1.5, func(k: float) -> void: st.fov = -30.0 * k); await st.move(Vector3(0.50, 1.62, -0.10), Vector3(0.94, 2.42, -1.48), 1.35); st.mark("peak"); await st.wait(0.55); red.emission_energy_multiplier = 0.0; rl.light_energy = 0.0; K._snd(st, "relay", -8, 1.2, eye); await st.wait(0.4)
	# and the one that comes after you: the terminal has a card for them already
	var t := _term(st, "> DELETE 0417\nRECORD NOT FOUND.\n\nNEXT GUARD: 0418\nPRINTING CARD"); var front := st.D.node(TERM + Vector3(0.0, -0.121, 0.0155), 0.05); st.D.box(Mats.flat(Color(0.012, 0.012, 0.012), 0.8), Vector3(0.134, 0.0045, 0.0030), Vector3(0.004, 0, 0.0010), Vector3.ZERO, front); var lip := st.D.node(); lip.reparent(front, false); lip.position = Vector3(0.004, 0, 0)
	var card := st.D.node(); card.reparent(lip, false); st.D.box(Mats.flat(Color(0.80, 0.76, 0.64), 0.92), Vector3(0.122, 0.0007, 0.082), Vector3.ZERO, Vector3.ZERO, card); var inks := []; var ink := Color(0.05, 0.05, 0.09)
	for w: Array in [["DOOR CO.  PERSONNEL", -0.031, 0.0085], ["GUARD 0418", -0.010, 0.0182], ["SHIFT 00:00 - 06:00   ROOM 0", 0.011, 0.0072], ["DO NOT OPEN THE DOOR", 0.025, 0.0085]]: var l := st.D.write(w[0], Vector3(0, 0.0008, w[1]), w[2], ink, 0, 1.0, card, "plex"); l.rotation.x = -PI / 2; inks.append(l)
	var out := [0.0]; st.every(func(_t: float, _d: float) -> void: card.position = Vector3(0, 0, -0.043 + 0.082 * out[0]); lip.rotation.x = 0.30 * out[0])
	var lamp := st.light(2, Color(1.0, 0.90, 0.72), 0.0, Vector3(1.38, 1.38, -1.18)); var shine := lamp.light_specular; lamp.light_specular = 0.0; st.undo.append(func() -> void: lamp.light_specular = shine); st.tw(0.9, func(k: float) -> void: lamp.light_energy = 0.42 * k; st.fov = -30.0 + 7.0 * k); st.move(Vector3(1.605, 1.115, -1.285), Vector3(1.622, 0.900, -1.60), 1.15); await st.wait(0.55)
	for i in 12: K._snd(st, "counter", -12, 1.5, TERM); st.tw(0.07, func(k: float) -> void: out[0] = (i + k) / 12.0); await st.wait(0.115)
	t.text = "> DELETE 0417\nRECORD NOT FOUND.\n\nNEXT GUARD: 0418\nWELCOME."; K._snd(st, "paper", -8, 1.2, TERM); st.mark("resolve"); await st.wait(1.3)

## A person at a screen, playing a game about a guard. You see their back. They see yours.
func nestedgame() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; var t := _term(st, "> OPEN DOOR\n\n      +------+\n      |      |\n      |    o |\n      |      |\n      +------+"); var c := Chamber.new(); st.add_child(c); c.position = Stage.FAR; c.build("screenroom", st.room); st.undo.append(func() -> void: c.queue_free()); var clock := {t = 0.0}
	st.every(func(_t: float, d: float) -> void: clock.t += d; if clock.t < 3.6: c.update(d)) # then nobody in there moves
	var p: Person = null; for x in c.get_children(): if x is Person: p = x
	if p: p.place(Stage.FAR + Vector3(-0.06, 0, -3.19), PI) # people sit down behind their feet: this far forward they are on the seat and not in its back
	var X := Stage.look(Stage.FAR + Vector3(0.22, 1.62, -0.55), Stage.FAR + Vector3(-0.06, 1.02, -3.6)); var v := K._view(st, Vector2i(560, 400), X, 60.0, 0.08); var gm := K._glass(v, Color(2.0, 1.25, 0.45)); var pic := K._quad(st, gm, Vector2(0.216, 0.154), Vector3(0, 0, 0.0065), Vector3.ZERO, st.room.n.terminal); st.undo.append(func() -> void: if is_instance_valid(pic): pic.queue_free())
	pic.visible = false; await st.move(Vector3(1.40, 1.17, -1.14), TERM, 1.0); K._snd(st, "key_dn", 0, 1.0, TERM); await st.wait(0.45); K._snd(st, "creak", -14, 1.8, TERM); pic.visible = true; pic.scale = Vector3(0.02, 0.6, 1); await st.tw(0.55, func(k: float) -> void: pic.scale = Vector3(maxf(0.02, k), 0.6 + 0.4 * k, 1.0)); t.visible = false; st.mark("reveal")
	# you, from behind, for the screen in there
	var me := st.D.person("guard", Vector3(1.50, 0, -0.98), PI, "", 1.0, 1); me.act("press_desk", Vector3(1.60, 0.82, -1.52), true); me.look_at_point(TERM); var over := K._view(st, Vector2i(640, 380), Stage.look(Vector3(0.72, 1.95, 0.75), Vector3(1.50, 1.12, -1.45)), 52.0, 0.10); var scr := K._quad(st, K._glass(over, Color(1.9, 2.1, 2.3)), Vector2(0.76, 0.45), Stage.FAR + Vector3(-0.08, 1.105, -3.853)); var T0: Transform3D = st.room.n.terminal.global_transform
	await st.move(T0 * Vector3(0, 0, 0.115), T0.origin, 1.0, Stage.IN); st.base = X; st.fov = -6.0; me.visible = true; st.dim(1.0, 0.1); st.mark("key"); if p: p.act("press_desk", Stage.FAR + Vector3(0.05, 0.80, -3.60), true)
	st.move(Stage.FAR + Vector3(0.36, 1.46, -2.02), Stage.FAR + Vector3(-0.02, 1.02, -3.8), 3.0); await st.wait(1.6)
	if p: p.hand_to("r", Stage.FAR + Vector3(0.02, 0.845, -3.60))
	K._snd(st, "gasp_me", -12, 0.9, Stage.FAR + Vector3(0, 1.2, -3)); st.snd.hush(4.0); await st.wait(1.4); st.mark("peak"); var l := st.light(0, Color(0.70, 0.85, 1.0), 0.0, Vector3(1.0, 1.7, 1.2)); st.tw(0.5, func(k: float) -> void: l.light_energy = 2.4 * k)
	if p: p.look_at_point(Stage.FAR + Vector3(-0.08, 1.12, -3.85)); p.express("fear", 0.7)
	st.tw(1.5, func(k: float) -> void: st.fov = -6.0 - 10.0 * k); await st.move(Stage.FAR + Vector3(0.38, 1.46, -2.12), Stage.FAR + Vector3(-0.06, 1.02, -3.8), 1.5); st.mark("resolve"); await st.wait(1.3)

## Please remove me from this list. Forty thousand sheets, and then nobody says anything.
func replyall() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; var t := _term(st, "> REPLYALL\n\nSENT TO 40,112 PEOPLE:\nIS IT OK IF I OPEN\nTHE DOOR?"); var n := {said = 0}; st.light(0, Color(1.0, 0.92, 0.78), 0.0, Vector3(-0.2, 2.25, 0.2)); st.tw(1.0, func(k: float) -> void: st.room.light_fx[0].light_energy = 0.9 * k)
	await st.move(Vector3(1.32, 1.24, -1.02), TERM + Vector3(-0.02, 0, 0), 0.9); await st.wait(0.45); K._snd(st, "ding", -4, 1.7, TERM); t.text = "RE: IS IT OK IF I OPEN\nTHE DOOR\n\nPLEASE REMOVE ME FROM\nTHIS LIST."; st.mark("reveal"); await st.wait(0.8)
	var N := 900; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var b := BoxMesh.new(); b.size = Vector3(0.21, 0.0012, 0.297); mm.mesh = b; mm.instance_count = N; var m := Mats.flat(Color.WHITE, 0.95); m.vertex_color_use_as_albedo = true; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; st.D.add_child(o); var ps := []; var mouth := Vector3(1.42, 0.90, -1.42)
	for i in N:
		var k := float(i) / N; var z := randf_range(-1.35, 1.85); var x := randf_range(-2.0, 1.85); var near := clampf(1.0 - Vector2(x - 1.0, z + 0.9).length() / 3.2, 0.0, 1.0); var y := 0.006 + k * (0.24 + 0.34 * near) + 0.02 * randf(); if z < -0.92 and x > -1.1 and x < 1.1: z = randf_range(-0.9, 1.8)
		if i % 17 == 0: x = randf_range(-1.0, 0.95); var v := randf_range(-0.30, 0.10); var d := Room.desk_at(x + 0.05, v, 0.012 + 0.012 * k); ps.append([d.origin, d.basis * Basis(Vector3.UP, randf() * TAU), pow(k, 0.62) * 4.6, randf() * TAU, randf_range(0.5, 0.9)]); mm.set_instance_color(i, Color(0.80, 0.79, 0.72)); continue
		ps.append([Vector3(x, y, z), Basis.from_euler(Vector3(randf_range(-0.22, 0.22), randf() * TAU, randf_range(-0.22, 0.22))), pow(k, 0.62) * 4.6, randf() * TAU, randf_range(0.5, 0.9)]); mm.set_instance_color(i, Color(0.62, 0.68, 0.78).lerp(Color(0.86, 0.84, 0.76), randf()) if i % 5 == 0 else Color(0.82, 0.81, 0.75) * randf_range(0.80, 1.0))
	var t0 := st.T; st.every(func(_t: float, _d: float) -> void:
		var e := st.T - t0
		for i in N:
			var q: Array = ps[i]; var k := clampf((e - q[2]) / q[4], 0.0, 1.0)
			if k <= 0.0: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), mouth)); continue
			if k >= 1.0 and i < n.said: continue
			var s := 1.0 - k; mm.set_instance_transform(i, Transform3D((q[1] as Basis) * Basis.from_euler(Vector3(6.0 * s, 3.0 * s, 4.0 * s * sin(q[3]))), mouth.lerp(q[0], 1.0 - s * s) + Vector3(0, (0.55 + 0.45 * sin(q[3])) * sin(k * PI), 0))))
	st.later(1.1, func() -> void: st.mark("key"))
	await st.move(Vector3(-1.30, 1.62, -0.55), Vector3(1.05, 0.72, -0.55), 1.6); await st.wait(0.9); st.load_set("light"); var lc: SpotLight3D = st.room.light_chamber; var fog := lc.light_volumetric_fog_energy; lc.light_volumetric_fog_energy = 0.30; st.undo.append(func() -> void: lc.light_volumetric_fog_energy = fog)
	st.move(Vector3(-1.22, 1.52, -0.02), Vector3(-0.16, 1.02, 1.95), 1.9); await st.wait(2.4); st.snd.hush(3.0); await st.wait(0.3); st.mark("peak"); st.sfx("creak"); await st.swing(0.37, 1.5)
	var slow := st.D.box(Mats.flat(Color(0.85, 0.84, 0.78), 0.95), Vector3(0.21, 0.0012, 0.297), Vector3(-0.64, 2.0, 1.32)); st.tw(1.8, func(k: float) -> void: slow.position = Vector3(-0.64 - 0.08 * sin(k * 7.0), 2.0 - 1.68 * k, 1.32); slow.rotation = Vector3(0.35 * sin(k * 7.0), 2.0 * k, 0.4 * cos(k * 7.0) * (1.0 - k)), Stage.LIN); await st.wait(1.7); st.mark("resolve"); await st.wait(1.2)

## The relief is here, asleep on their feet. And it is January again, for everybody.
func roster() -> void:
	K._drop(st); st.hide_hands = true; var p := st.D.person("pyjamas", Vector3(-2.72, 0, 0.86), PI / 2, "", 1.0, 2); st.heard(p); p.express("squint", 0.8); p.express("blink", 0.7); st.light(0, Color(1.0, 0.92, 0.78), 0.8, Vector3(-0.6, 2.2, 0.2)); st.light(1, Color(1.0, 0.92, 0.80), 0.45, Vector3(-2.7, 2.05, 0.8))
	# the calendar on the board, in twelve leaves
	var cal := st.D.node(Vector3(2.004, 1.752, -1.966)); cal.rotation.z = -0.030; var names := ["DECEMBER", "NOVEMBER", "OCTOBER", "SEPTEMBER", "AUGUST", "JULY", "JUNE", "MAY", "APRIL", "MARCH", "FEBRUARY", "JANUARY"]; var first := [1, 6, 3, 1, 5, 2, 0, 4, 2, 6, 6, 3]; var days := [31, 30, 31, 30, 31, 31, 30, 31, 30, 31, 28, 31]; var leaves := []; var ring := []
	for i in 12:
		var hinge := st.D.node(); hinge.reparent(cal, false); hinge.position = Vector3(0, 0.100, 0.0008 * (i + 1)); st.D.box(Mats.flat(Color(0.86, 0.84, 0.78), 0.92), Vector3(0.142, 0.204, 0.0005), Vector3(0, -0.102, 0), Vector3.ZERO, hinge); var no: int = [2, 6, 1, 9, 2, 7, 1, 6, 2, 1, 7, 9][i]; var pm: StandardMaterial3D = Chamber.pic(no).duplicate(); pm.uv1_scale.y *= 0.454; pm.uv1_offset.y += {1: 0.32, 2: 0.24, 6: 0.26, 7: 0.16, 9: 0.17}[no] / 3.0; var pq := QuadMesh.new(); pq.size = Vector2(0.126, 0.080); st.D._mesh(pq, pm, Vector3(0, -0.050, 0.0006), Vector3.ZERO, hinge)
		for w in 7: # one column for each day of the week
			var low: bool = w < first[i]; var s := ""; for d in range(w - first[i] + (8 if low else 1), days[i] + 1, 7): s += "%d\n" % d
			var dark := Color(0.08, 0.08, 0.10); var x := -0.0525 + 0.0175 * w; st.D.write("MTWTFSS"[w], Vector3(x, -0.1230, 0.0008), 0.0088, dark, 0, 1.0, hinge, "plex"); var g := st.D.write(s.strip_edges(), Vector3(x, -0.1292 - (0.0115 if low else 0.0), 0.0008), 0.0088, dark, 0, 1.0, hinge, "plex"); g.vertical_alignment = VERTICAL_ALIGNMENT_TOP; g.line_spacing = 0.0115 / g.pixel_size - g.font.get_height(72)
		var red := Color(0.70, 0.06, 0.05); st.D.write(names[i] + "  1987", Vector3(0, -0.106, 0.0008), 0.0150, red, 0, 1.0, hinge, "helvb")
		if i == 11: for j in 30: var a := -1.9 - TAU * 1.06 * j / 29.0; var r := 0.0070 + 0.0009 * sin(a * 2.0 + 0.6) - 0.0007 * j / 29.0; var dash := st.D.box(Mats.flat(red, 0.8), Vector3(0.0018, 0.0011, 0.0002), Vector3(cos(a) * r, -0.1350 + sin(a) * r * 0.9, 0.0010), Vector3(0, 0, a + PI / 2), hinge); dash.visible = false; ring.append(dash)
		hinge.visible = i == 0; leaves.append(hinge)
	await st.move(Vector3(0.15, 1.58, -0.15), Vector3(-2.3, 1.30, 0.82), 1.0); st.sfx("ding"); K._lift(st, 1.0); await st.wait(0.75); st.mark("reveal"); p.act("yawn"); K._snd(st, "v_other", -8, 0.8, Vector3(-2.6, 1.5, 0.8)); await st.wait(1.5); p.look_at_point(st.base.origin); p.walk_to(Vector3(-0.95, 0, 0.62), 0.75, PI / 2 + 0.5, "", 2.6); await st.wait(1.7); p.express("blink", 0.0); p.express("wide", 0.4); await st.wait(0.8); st.mark("key"); p.look_at_point(Vector3(-0.4, 2.6, 0.6)); await st.wait(0.65)
	# straight at it, and nothing beside it is lit
	var L := SpotLight3D.new(); st.D.add_child(L); L.light_color = Color(1.0, 0.93, 0.82); L.light_energy = 0.0; L.spot_range = 2.5; L.spot_angle = 8.6; L.spot_angle_attenuation = 0.5; L.shadow_enabled = true; L.light_size = 0.02; L.light_volumetric_fog_energy = 0.0; L.position = Vector3(1.62, 2.12, -1.10); L.look_at_from_position(L.position, Vector3(2.003, 1.750, -1.966))
	st.tw(1.0, func(k: float) -> void: L.light_energy = 1.15 * k; st.room.light_fx[0].light_energy = 0.8 - 0.72 * k; st.fov = -8.0 * k); st.dim(0.25, 1.0); st.move(Vector3(2.070, 1.785, -1.610), Vector3(1.998, 1.748, -1.966), 1.3); await st.wait(0.85)
	for i in range(1, 12):
		var h: Node3D = leaves[i]; h.visible = true; h.rotation.x = -2.7; st.tw(0.20, func(k: float) -> void: h.rotation.x = -2.7 * (1.0 - k), Stage.IN); await st.wait(0.27 if i < 3 else 0.12)
		if i == 5: st.mark("peak")
	await st.wait(0.25); st.tw(1.3, func(k: float) -> void: st.fov = -8.0 - 10.0 * k); st.shake = 0.10; st.snd.one("write", -4, 1.0, cal.position)
	await st.tw(0.6, func(k: float) -> void: for j in ring.size(): ring[j].visible = j < k * ring.size(), Stage.LIN); await st.wait(0.3); st.mark("resolve"); await st.wait(1.3)

## On channel four somebody is watching a door. Then they turn round.
func channelfour() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.0, 0.5); st.snd.hush(14.0); var c := Chamber.new(); st.add_child(c); c.room = st.room; c.position = Stage.FAR; st.undo.append(func() -> void: c.queue_free()); var pl := Place.new(c); pl.room({w = 2.6, h = 2.7, d = 9.0, wall = Place.surf("plaster", Color("#7d8a82"), {damp = 0.5, grime = 0.5}), floor = Place.surf("concrete", Color("#6d746f"), {gloss = 0.2}), ceil = Place.surf("concrete", Color("#59605c"))}); pl.finish(); c.door(Vector3(0, 0, -8.2), 1.0, 0.0)
	var over := c.lamp(Color(0.95, 1.0, 0.95), 2.4, Vector3(0.2, 2.45, -6.6), 5.0, true); c.lamp(Color(0.9, 1.0, 0.95), 1.0, Vector3(0.1, 2.3, -2.2), 3.4); over.light_size = 0.05; var g := c.person("guard", Vector3(0.05, 0, -6.4), PI, "", 1.0, 2); var lens := Stage.FAR + Vector3(0, 1.62, 0.30); var see := Stage.look(lens, Stage.FAR + Vector3(0, 1.40, -4.0)); _tube(st, see, "CAM 4"); st.room.snow = 1.0
	await st.move(Vector3(-0.05, 1.50, -0.62), Vector3(-0.05, 1.52, -1.76), 1.0); st.move(Vector3(-0.05, 1.53, -1.06), Vector3(-0.05, 1.53, -1.76), 9.0, Stage.LIN); st.room.snow = 0.0; await st.wait(0.8); st.mark("reveal"); await st.wait(0.5)
	for z: float in [-5.2, -3.9]: _cut_tube(st, func() -> void: g.place(Stage.FAR + Vector3(0.05, 0, z), PI)); await st.wait(0.95)
	st.mark("key"); g.turn_to(0.0); await st.wait(1.35); g.look_at_point(lens); g.walk_to(Stage.FAR + Vector3(0.0, 0, -0.42), 1.0, 0.0, "", 3.0); await st.wait(3.0); st.mark("peak")
	for q: Array in [["purse", 0.7, 0.20], ["wide", 0.8, 0.22], ["purse", 0.3, 0.16], ["wide", 0.5, 0.20], ["purse", 0.8, 0.24], ["wide", 0.9, 0.26]]: g.express("purse", 0.0); g.express("wide", 0.0); g.express(q[0], q[1]); await st.wait(q[2])
	g.express("purse", 0.0); g.express("wide", 0.0); await st.wait(0.35); var at := Stage.FAR + Vector3(0, 1.5, -20.0); var e := Eye.new(); st.D.add_child(e); e.position = at; e.build(0.24); e.blinks = false; e.look(at + Vector3(0, 0, 1.0)); e.light(0.3); var l := st.D.lamp(Color(0.9, 1.0, 0.95), 0.9, at + Vector3(0.22, 0.30, 0.75), 2.4, true); l.light_size = 0.04
	_cut_tube(st, func() -> void: st.room.k.cctv_at = Stage.look(at + Vector3(0, 0, 0.56), at)); await st.wait(0.8); e.look(at + Vector3(0.10, -0.03, 0.56)); await st.wait(0.4); e.look(at + Vector3(0, 0, 0.56)); e.recognise(); await st.wait(0.5); st.mark("resolve"); await st.wait(1.3)

## You blink. The hinges are on the other side.
func nothinghappens() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; _term(st, "> XYZZY\n\nNOTHING HAPPENS."); st.tw(0.9, func(k: float) -> void: st.fov = -24.0 * k); await st.move(Vector3(1.535, 1.085, -1.29), TERM + Vector3(-0.02, 0.02, 0), 0.9); await st.wait(1.0); st.mark("reveal"); st.tw(0.8, func(k: float) -> void: st.fov = -24.0 * (1.0 - k)); await st.move(Vector3(0.30, 1.58, -0.20), Stage.DOOR + Vector3(0, 0.05, 0), 1.1); await st.wait(0.25)
	await st.tw(0.10, func(k: float) -> void: st.fx("lids", k)); st.load_set("inside"); st.room.n.door_leaf.visible = false; st.undo.append(func() -> void: st.room.n.door_leaf.visible = true); st.every(func(_t: float, _d: float) -> void:
		for x: Label3D in st.ch.find_children("*", "Label3D", true, false):
			if x.has_meta("mine"): continue
			if x.text == "DO NOT OPEN": x.pixel_size *= 0.80; x.set_meta("mine", 1)
			elif x.text.begins_with("they hate it"): x.position.y -= 0.075; x.pixel_size *= 0.92; x.set_meta("mine", 1))
	st.cut(Vector3(-0.30, 1.58, 4.35), Vector3(0, 1.47, 2.0)); await st.wait(0.09); await st.tw(0.24, func(k: float) -> void: st.fx("lids", 1.0 - k)); st.mark("key"); st.snd.hush(1.5); await st.wait(1.0)
	var a := K._arm(st); var q := {k = 0.0, press = 0.0}; var flat := Hands.shape("open"); a.set_pose(flat); var on := Vector3(0.36, 1.18, 2.318); st.every(func(_t: float, _d: float) -> void: var k: float = q.k; a.visible = k > 0.02; var at := (on + Vector3(0.02, -0.04, 0.045)).lerp(st.base * Vector3(0.30, -0.60, -0.15), 1.0 - k); a.put(K._w(at, Vector3(0.10, 1.0, -0.10), Vector3(0, 0.05, 1.0)), st.base * Vector3(0.26, -0.40, 0.12), st.base.basis * Vector3(1, -0.7, 0)))
	st.move(Vector3(0.0, 1.55, 3.00), Vector3(0.05, 1.42, 2.0), 1.9); await st.wait(1.2); await K._to(st, q, "k", 1.0, 0.8); st.mark("peak"); await st.wait(1.3); K._to(st, q, "k", 0.0, 0.7)
	await st.move(Vector3(0.02, 1.49, 2.66), Vector3(0.0, 1.45, 2.0), 1.9); st.mark("resolve"); await st.wait(1.5)

## A ball of little mirrors on a wire, and the spots it throws about
static func _mirrorball(s: Stage, at: Vector3, r: float) -> Node3D:
	var o := s.D.node(at); s.D.ball(Mats.flat(Color(0.02, 0.02, 0.025), 0.7), r * 0.97, Vector3.ZERO, Vector3.ONE, o); var up := 2.62 - at.y - r; s.D.cyl(Mats.flat(Color(0.1, 0.1, 0.1), 0.6), 0.004, up, at + Vector3(0, r + up / 2.0, 0)); s.D.cyl(Mats.flat(Color(0.4, 0.4, 0.42), 0.3, 1.0), 0.022, 0.03, Vector3(0, r, 0), Vector3.ZERO, -1, o)
	var xs: Array[Transform3D] = []; for row in 15:
		var la := -PI / 2 + PI * (row + 0.5) / 15.0; var n := maxi(3, int(30.0 * cos(la)))
		for i in n: var lo := TAU * i / n + row * 0.7; var nr := Vector3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo)); xs.append(Transform3D(Basis.looking_at((-nr + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.10).normalized()), nr * r))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var tile := BoxMesh.new(); tile.size = Vector3(r * 0.195, r * 0.195, 0.002); mm.mesh = tile; mm.instance_count = xs.size(); for i in xs.size(): mm.set_instance_transform(i, xs[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Mats.flat(Color(0.92, 0.94, 0.97), 0.07, 1.0); o.add_child(mi)
	var im := Image.create(256, 256, false, Image.FORMAT_RGB8); for i in 70: var a := randf() * TAU; var d := sqrt(randf()) * 118.0; var p := Vector2i(int(128 + cos(a) * d), int(128 + sin(a) * d)); im.fill_rect(Rect2i(p - Vector2i(3, 3), Vector2i(6, 6)), Color.WHITE)
	var spots := ImageTexture.create_from_image(im)
	for i in 3: var l := SpotLight3D.new(); l.light_projector = spots; l.spot_range = 6.0; l.spot_angle = 66.0; l.spot_attenuation = 0.4; l.light_energy = 9.0; l.light_specular = 0.0; l.light_volumetric_fog_energy = 0.0; l.rotation = Vector3(-0.12, i * TAU / 3.0, 0); o.add_child(l)
	return o
## Their bass, your treble. The desk joins in.
func disco() -> void:
	K._drop(st); K._torch(st, false); st.snd.disco = true; st.hide_hands = true; st.dim(0.06, 0.2); var c := [Color(1, 0.08, 0.45), Color(0.08, 1, 0.75), Color(1, 0.75, 0.08), Color(0.32, 0.22, 1)]; const BEAT := 0.48; var ball_ := _mirrorball(st, Vector3(-0.20, 2.02, 0.55), 0.15); var was: Array = st.g.state.matrix.duplicate(); st.undo.append(func() -> void: st.g.state.matrix = was)
	st.load_set("light"); st.ch.visible = false; var strip := Chamber.glows(Color.WHITE, 5.0); st.D.box(strip, Vector3(0.98, 0.020, 0.03), Vector3(0, 0.014, 1.955)); st.D.box(strip, Vector3(0.012, 2.0, 0.02), Vector3(0.528, 1.02, 1.965)); st.D.box(strip, Vector3(0.012, 2.0, 0.02), Vector3(-0.528, 1.02, 1.965)); K._power(st, "console", true); K._state(st, "screen", true); var b := {n = -1, amp = 0.0, door = 1.0}; var t0 := st.T
	st.every(func(_t: float, d: float) -> void:
		var e := (st.T - t0) / BEAT; var i := int(e); var ph := e - i; var hit := exp(-ph * 5.0); ball_.rotation.y += d * 1.2
		if i != b.n:
			b.n = i; st.room.door_shake = (0.55 + 0.55 * b.amp) * b.door; for l: SpotLight3D in ball_.find_children("*", "SpotLight3D", false, false): l.light_color = c[(i + 1) % 4].lerp(Color.WHITE, 0.55)
			st.shake = maxf(st.shake, 0.05 + 0.10 * b.amp)
			if b.amp > 0.5: st.room.press_part("reset"); st.room.press_part("roman_%d" % (1 + i % 3)); st.room.press_part("key_%d" % (1 + (i * 5) % 9)); st.room.col_lit[i % 4] = 0.34; st.room.col_lit[(i + 2) % 4] = 0.20
			var m := []; for r in 7: for x in 7: m.append((6 - r) < int(1.0 + 6.0 * absf(sin(i * 1.7 + x * 1.1)) * (0.6 + 0.4 * b.amp)))
			st.g.state.matrix = m
		var a: Color = c[i % 4]; var z: Color = c[(i + 2) % 4]; strip.emission = a; strip.emission_energy_multiplier = 2.0 + 7.0 * hit; st.light(0, a, 1.6 + 2.6 * hit, Vector3(sin(e * 0.7) * 1.3, 2.05, 0.3 + cos(e * 0.6) * 0.9)); st.light(1, z, 1.6 + 2.0 * (1.0 - hit), Vector3(-sin(e * 0.7) * 1.3, 2.05, 0.3 - cos(e * 0.6) * 0.9)); st.light(2, a, 2.6 * hit, Vector3(0, 0.16, 1.70)))
	await st.move(Vector3(0.18, 1.52, 0.10), Vector3(0, 1.10, 2.0), 1.0); await st.wait(BEAT * 2.0); st.mark("reveal"); await st.move(Vector3(0.35, 0.95, 0.75), Vector3(-0.05, 0.42, 1.98), BEAT * 3.0); st.mark("key"); await st.wait(BEAT); K._to(st, b, "amp", 1.0, 1.0)
	await st.move(Vector3(0.55, 1.60, 0.10), Vector3(0.0, 1.25, -1.2), BEAT * 2.5); st.mark("peak"); await st.move(Vector3(0.08, 1.42, -0.70), Vector3(-0.17, 0.90, -1.30), BEAT * 2.5); await st.wait(BEAT)
	# the whole room, and the door that moves in its frame
	K._to(st, b, "door", 3.4, 1.0); await st.move(Vector3(0.34, 1.38, -1.02), Vector3(-0.10, 1.40, 2.0), BEAT * 3.0); st.mark("resolve"); st.move(Vector3(0.30, 1.38, -0.80), Vector3(-0.10, 1.40, 2.0), BEAT * 5.0, Stage.LIN); await st.wait(BEAT * 5.0)

## So many places inside the letters of a text, evenly spread. h: size of the letters
static func _grains(text: String, n: int, h: float) -> PackedVector2Array:
	var tm := TextMesh.new(); tm.text = text; tm.font = Chamber.font("archivo"); tm.font_size = 64; tm.pixel_size = h / 64.0; tm.depth = 0.0; tm.line_spacing = -8.0; var f := tm.get_faces(); var sums := PackedFloat32Array(); var all := 0.0; var out := PackedVector2Array(); out.resize(n)
	for i in range(0, f.size(), 3): all += (f[i + 1] - f[i]).cross(f[i + 2] - f[i]).length(); sums.append(all)
	if sums.is_empty(): return out
	for i in n:
		var t := mini(sums.bsearch((i + randf()) / n * all), sums.size() - 1) * 3; var u := randf(); var v := randf(); if u + v > 1.0: u = 1.0 - u; v = 1.0 - v
		var p := f[t] + (f[t + 1] - f[t]) * u + (f[t + 2] - f[t]) * v; out[i] = Vector2(p.x, p.y)
	return out
## If you listen long enough, it starts to listen back. The dust writes down what it says.
func goodlistener() -> void:
	st.tw(0.9, func(k: float) -> void: st.room.k.mirror_shift = 0.52 * k); st.room.k.chair = Vector2(1.15, 0.15); st.undo.append(func() -> void: st.room.k.mirror_shift = 0.0; st.room.k.chair = Vector2(0.12, -0.55)); K._drop(st); K._torch(st, false); st.hide_hands = true; var r: Dictionary = st.g.state.radio; var f0: float = r.f; var on0: bool = r.on; r.on = true; st.undo.append(func() -> void: r.f = f0; r.on = on0); st.dim(0.35, 0.8); var dial := st.D.lamp(Color(1.0, 0.66, 0.30), 0.40, Vector3(-1.62, 1.86, -1.36), 0.9); dial.light_specular = 0.0
	K._snd(st, "tune", -8, 1.0, Vector3(-1.7, 1.7, -1.6)); st.tw(1.1, func(k: float) -> void: st.fov = -18.0 * k); await st.move(Vector3(-1.655, 1.755, -1.285), Vector3(-1.715, 1.690, -1.635), 1.1); await st.wait(0.15)
	for q: Array in [[105.6, 0.60], [98.2, 0.80], [99.4, 0.30], [98.8, 0.35]]: var a: float = r.f; await st.tw(q[1], func(k: float) -> void: r.f = a + (q[0] - a) * k); await st.wait(0.10)
	st.mark("reveal"); await st.wait(0.55)
	# the dust on the desk: first anywhere, then where the sound wants it, and in the end it has a question
	var N := 3400; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var s := BoxMesh.new(); s.size = Vector3(0.0017, 0.0010, 0.0017); mm.mesh = s; mm.instance_count = N; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Mats.flat(Color(0.80, 0.78, 0.70), 1.0); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.D.add_child(o); var P := Room.desk_at(0.220, -0.187, 0.0338); var ps := []; var q := {order = 0.0, live = 1.0, word = 0.0}; st.D.box(Mats.flat(Color(0.030, 0.034, 0.038), 0.95), Vector3(0.334, 0.0060, 0.172), Vector3.ZERO).transform = P * Transform3D(Basis(), Vector3(0, -0.0026, 0)); var say := _grains("HOW WAS\nYOUR DAY?", N, 0.056)
	var wave := func(x: float, t: float, live: float) -> float: var w := sin(x * 26.0 + t * 2.0 * live) * 0.6 + sin(x * 61.0 - t * 3.0 * live) * 0.4; return w * (0.25 + 0.75 * absf(sin(x * 9.5 + 0.7))) * (1.0 - pow(absf(x) / 0.165, 4.0))
	for i in N: ps.append([randf_range(-0.158, 0.158), randf_range(-0.080, 0.080), (i % 9 - 4) / 4.0, randfn(0.0, 0.0011), randf() * TAU, say[i], randf() * 0.45])
	st.every(func(t: float, _d: float) -> void:
		var ord: float = q.order
		for i in N: var p: Array = ps[i]; var x: float = p[0]; var h: float = wave.call(x, t, q.live); var y: float = lerpf(p[1], (p[2] as float) * 0.016 + h * (0.056 - 0.006 * absf(p[2])) + p[3], ord); var w := smoothstep(0.0, 1.0, clampf((q.word - p[6]) / 0.55, 0.0, 1.0)); x = lerpf(x, (p[5] as Vector2).x, w); y = lerpf(y, (p[5] as Vector2).y, w); var hop: float = absf(sin(t * 31.0 + p[4])) * 0.0018 * q.live * ord; mm.set_instance_transform(i, P * Transform3D(Basis(Vector3.UP, p[4]), Vector3(x, 0.0012 + hop, -y))))
	var low := st.D.lamp(Color(1.0, 0.80, 0.52), 0.0, P * Vector3(0.62, 0.20, 0.12), 1.6, true); low.light_specular = 0.05; st.tw(1.6, func(k: float) -> void: low.light_energy = 0.75 * k); st.tw(1.4, func(k: float) -> void: st.fov = -18.0 * (1.0 - k)); await st.move(Vector3(0.12, 1.24, -1.00), P * Vector3(0, 0, 0), 1.4); st.mark("key"); K._to(st, q, "order", 1.0, 0.9)
	st.move(Vector3(0.168, 1.125, -1.065), P * Vector3(0, 0, 0.002), 3.4); await st.wait(1.5); K._to(st, q, "word", 1.0, 1.5, Stage.LIN); await st.wait(1.2); st.mark("peak"); K._to(st, q, "live", 0.0, 0.7, Stage.OUT); await st.wait(0.9); st.mark("resolve"); await st.wait(1.5)

## The tape is four seconds ahead of you.
func sideb() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.42, 1.0); var spk := Vector3(-1.72, 1.6, -1.65); st.light(0, Color(1.0, 0.62, 0.28), 0.5, spk + Vector3(0.25, 0.15, 0.45)); K._snd(st, "tape", -2, 1.0, spk); st.snd.hush(3.0); await st.move(Vector3(-1.18, 1.56, -0.62), spk + Vector3(0.03, 0.10, 0), 1.0); await st.wait(0.1); st.mark("reveal"); await st.wait(0.25)
	# on the tape somebody walks: the eyes follow steps that nobody takes
	st.mark("key"); st.dim(0.26, 2.0); var from := st.base; var feet := [Vector3(-0.85, 0, -0.20), Vector3(-0.52, 0, 0.10), Vector3(-0.22, 0, 0.36), Vector3(0.04, 0, 0.62)]; var eye := Vector3(-1.10, 1.57, -0.50); var q := {up = 0.0}; st.light(1, Color(1.0, 0.72, 0.44), 0.45, Vector3(-0.35, 2.2, 0.15))
	await st.wait(0.25)
	for i in 4: await st.move(eye, feet[i], 0.40 if i else 0.60); await st.wait(0.22 if i else 0.02)
	await st.wait(0.35); await st.move(eye, Vector3(0.0, 1.35, 2.0), 0.60); await st.wait(4.0 - 0.25 - 0.62 - 1.86 - 0.35 - 0.60)
	# and now you do it
	for i in 4:
		st.bob = 0.5; var at: Vector3 = (feet[i] as Vector3) + Vector3(0.0, 1.55 + 0.02 * (i % 2), -0.18); st.move(at, Vector3(0.02, 1.36 - 0.03 * i, 2.0), 0.58); await st.wait(0.62)
	st.bob = 0.0; var a := K._arm(st); var pose := K._mix(Hands.shape("open"), Hands.shape("rest"), 0.45)
	st.every(func(t: float, _d: float) -> void: var k: float = q.up; a.visible = k > 0.01; a.set_pose(pose); a.put(K._w(st.base * (Vector3(0.30, -0.56, -0.34).lerp(Vector3(0.105, -0.205, -0.320), k) + Vector3(0.0012 * sin(t * 47.0), 0.001 * sin(t * 53.0), 0)), st.base.basis * Vector3(-0.62, 0.76, 0.10), st.base.basis * Vector3(0.05, 0.18, -1.0)), st.base * Vector3(0.32, -0.52, 0.06), st.base.basis * Vector3(1, -0.7, -0.1)))
	st.dim(0.12, 0.8); st.light(2, Color(1.0, 0.76, 0.50), 0.55, Vector3(-0.35, 1.95, 0.15)); st.move(Vector3(0.05, 1.555, 0.42), Vector3(0.0, 1.24, 2.0), 1.4); await K._to(st, q, "up", 0.55, 0.60); st.mark("peak"); await K._to(st, q, "up", 1.0, 0.60); await st.wait(0.30)
	# four seconds further on nobody is here. The tape is
	await st.wash(Color.BLACK, 1.0, 0.06); q.up = 0.0; var hub := []; var T := Vector3(-1.72, 1.603, -1.6335); K._hide(st, "radio_door"); var tape := st.D.node(T); var dark := Mats.flat(Color(0.035, 0.035, 0.038), 0.45); var white := Mats.flat(Color(0.84, 0.82, 0.76), 0.6)
	st.D.box(dark, Vector3(0.100, 0.0635, 0.010), Vector3.ZERO, Vector3.ZERO, tape); st.D.box(Mats.flat(Color(0.86, 0.80, 0.66), 0.9), Vector3(0.088, 0.042, 0.0006), Vector3(0, 0.0055, 0.0051), Vector3.ZERO, tape); st.D.box(Mats.flat(Color(0.70, 0.20, 0.13), 0.9), Vector3(0.088, 0.0045, 0.0006), Vector3(0, 0.0125, 0.0053), Vector3.ZERO, tape); st.D.box(dark, Vector3(0.062, 0.0150, 0.0008), Vector3(0, -0.0005, 0.0055), Vector3.ZERO, tape)
	st.D.write("this room", Vector3(0.006, 0.0205, 0.0056), 0.0125, Color(0.08, 0.09, 0.30), 0, 1.0, tape, "h_clerk"); st.D.write("B", Vector3(-0.0375, 0.0197, 0.0056), 0.0100, Color(0.05, 0.05, 0.06), 0, 1.0, tape, "helvb"); st.D.box(Mats.flat(Color(0.10, 0.045, 0.02), 0.35), Vector3(0.0225, 0.0095, 0.0003), Vector3(0, -0.0005, 0.0060), Vector3.ZERO, tape)
	for sx: float in [-1.0, 1.0]:
		var h := st.D.node(); h.reparent(tape, false); h.position = Vector3(sx * 0.0213, -0.0005, 0.0062); var ring := TorusMesh.new(); ring.inner_radius = 0.0040; ring.outer_radius = 0.0058; st.D._mesh(ring, white, Vector3.ZERO, Vector3(PI / 2, 0, 0), h).scale.y = 0.5
		for j in 6: st.D.box(white, Vector3(0.0011, 0.0016, 0.0010), Vector3(cos(j * TAU / 6), sin(j * TAU / 6), 0) * 0.0036, Vector3(0, 0, j * TAU / 6 + PI / 2), h)
		hub.append(h)
	st.every(func(_t: float, d: float) -> void: hub[0].rotation.z += 2.3 * d; hub[1].rotation.z += 3.4 * d)
	var lit := st.light(0, Color(1.0, 0.66, 0.34), 0.0, Vector3(-1.52, 1.78, -1.36)); var shiny := lit.light_specular; lit.light_specular = 0.08; st.undo.append(func() -> void: lit.light_specular = shiny); st.light(1, Color.BLACK, 0.0, Vector3.ZERO); st.light(2, Color.BLACK, 0.0, Vector3.ZERO); st.room.dim = 0.05; K._snd(st, "tape", -10, 0.9, T); st.fov = -14.0; st.cut(Vector3(-1.58, 1.665, -1.24), T + Vector3(0.0, 0.012, 0)); st.wash(Color.BLACK, 0.0, 0.35); var glow := st.room.light_fx[0]; glow.light_energy = 0.42; st.move(Vector3(-1.700, 1.625, -1.475), T + Vector3(0.0, 0.002, 0), 2.1); await st.wait(0.8); st.mark("resolve"); await st.wait(1.2)
	await st.tw(0.6, func(k: float) -> void: glow.light_energy = 0.42 * (1.0 - k); st.washed = Color(0, 0, 0, k * k)); await st.wait(0.15)
