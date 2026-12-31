extends RefCounted
## Endings in which something living comes close: the smile, the mouth, the eye, the hands.
const Around := preload("res://view/scenes/around.gd")
var st: Stage
## The torch lights things and hardly any of the dust before them: close up it would hang in front of everything like milk.
func _clear_air(e: float) -> void:
	var h := st.you.torch.hot; var was := h.light_volumetric_fog_energy; h.light_volumetric_fog_energy = e; st.undo.append(func() -> void: h.light_volumetric_fog_energy = was)

## Something large in the dark behind the door tries out the shape you made on the lamps. It has not got the eyes right yet.
func smile() -> void:
	st.fx_matrix(); await st.move(Vector3(-0.05, 1.46, -0.92), st.pos("mx_24"), 0.9); await st.wait(0.7); st.mark("reveal")
	var c := st.load_set("dark"); var m := Mouth.new(); c.add_child(m); m.position = Vector3(0.02, 1.20, -3.1); m.build(11.0); m.pace = 0.75; m.breath = 1.6
	var l := c.lamp(Color(0.86, 1.0, 0.80), 0.0, Vector3(-0.75, 2.05, -0.75), 6.0, true); var low := c.lamp(Color(0.45, 1.0, 0.55), 0.0, Vector3(0.55, 0.25, -0.9), 5.0)
	st.sfx("creak"); st.swing(1.95, 2.6); await st.wait(0.5); await st.move(Vector3(0.02, 1.52, 0.35), st.DOOR + Vector3(0, 0.02, 0), 1.7)
	var see := func() -> void: # one eye has found you, the other is still trying
		if m.eyes.size() < 2: return
		var at := st.you.cam.global_position; var k := st.T; m.eyes[0].look(at + Vector3(0.02, 0.0, 0)); m.eyes[1].look(at + Vector3(0.9 * sin(k * 0.7), 0.75 + 0.3 * sin(k * 1.9), 0.0))
	st.every(func(_t: float, _d: float) -> void: see.call())
	l.light_specular = 0.0; low.light_specular = 0.0; low.position = Vector3(0.75, 0.95, -1.30); _clear_air(0.25)
	var cloth := Mats.flat(Color(0.006, 0.007, 0.008), 1.0) # what the head sits on: something in black, too wide for the passage
	var body := Node3D.new(); m.add_child(body); for q: Array in [[Vector3(0, -1.06, -0.22), Vector3(1.05, 0.62, 0.62)], [Vector3(-0.62, -1.30, -0.26), Vector3(0.62, 0.52, 0.55)], [Vector3(0.62, -1.30, -0.26), Vector3(0.62, 0.52, 0.55)], [Vector3(0, -1.75, -0.28), Vector3(1.9, 1.2, 0.8)]]:
		var o := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.5; sm.height = 1.0; sm.radial_segments = 40; sm.rings = 20; o.mesh = sm; o.material_override = cloth; body.add_child(o); o.position = q[0]; o.scale = q[1]
	await st.tw(1.2, func(k: float) -> void: l.light_energy = 1.5 * k; low.light_energy = 0.5 * k); m.smile(0.42); await st.wait(1.1); st.sfx("creak"); m.smile(1.0); st.mark("key"); await st.wait(1.7)
	m.pace = 0.55; m.smile(2.0); m.open(0.10); st.snd.one("breath", 2, 0.6); await st.tw(2.4, func(k: float) -> void: m.position.z = -3.1 + 1.15 * k; m.position.y = 1.20 + 0.10 * k; low.light_energy = 0.5 + 0.4 * k); st.mark("peak"); await st.wait(1.0)
	# the torch gives up. The teeth do not.
	for on: bool in [false, true, false]: st.g.state.flash = on; st.sfx("click"); await st.wait(0.10 if on else 0.16)
	st.undo.append(func() -> void: st.g.state.flash = true); m.open(0.34); st.snd.one("breath", 4, 0.5); await st.tw(1.5, func(k: float) -> void: l.light_energy = 1.5 * (1.0 - k); low.light_energy = 0.9 - 0.55 * k; m.position.z = -1.95 + 0.62 * k; m.position.y = 1.30 - 0.06 * k); st.mark("resolve"); await st.wait(0.9)

## A row of white things along the floor lifts to let you by.
func breathesin() -> void:
	var c := st.load_set("dark"); var S := 34.0; var m := Mouth.new(); c.add_child(m); m.build(S, false); m.own_time = false; m.smile(1.0); m.open(0.0); m.pace = 9.0; for i in 40: m.breathe(0.05)
	m.pace = 1.2; var foot := Vector3(0, -0.47, -0.42) # where the edge of the lower front teeth is to be
	var lay := func() -> void: # the lower jaw lies in the floor; it is the head that opens
		var a: float = -m.jaw.rotation.x; m.basis = Basis(Vector3.RIGHT, a); m.position = foot - Vector3(0, -0.0030, -0.0062) * S; var j := Mouth.JAW * S; m.position += j - m.basis * j
	lay.call(); var heat := c.lamp(Color(1.0, 0.30, 0.20), 0.0, Vector3(0, 0.55, -2.3), 5.0, true); var edge := c.lamp(Color(1.0, 0.86, 0.72), 0.5, Vector3(0.35, 1.5, 0.15), 2.6)
	st.every(func(t: float, d: float) -> void: m.breathe(d); lay.call(); heat.light_energy = (0.25 + 2.4 * m.now.open) * (1.0 + 0.16 * sin(t * 1.35)))
	st.move(Vector3(-0.12, 1.50, 0.42), Vector3(0, 0.35, 2.3), 1.5); await st.wait(1.0); st.sfx("creak"); st.swing(1.95, 2.4); await st.wait(2.0); st.mark("reveal"); st.snd.one("breath", 3, 0.5); await st.wait(1.0)
	m.open(1.0); st.shake = 0.12; st.mark("key"); await st.move(Vector3(0, 0.98, 1.45), Vector3(0, 0.35, 3.9), 2.6); st.mark("peak"); await st.move(Vector3(0, 0.62, 2.35), Vector3(0, -0.15, 4.9), 2.6); st.snd.one("breath", 3, 0.42)
	await st.wash(Color(0.05, 0.005, 0.005), 1.0, 0.8)

## You look at the dark in the peephole until it blinks.
func staring() -> void:
	await st.move(Vector3(0, 1.415, 1.60), Vector3(0, 1.415, 2), 1.0); st.fx("peep", 1.0); st.hide_hands = true; st.load_set("dark"); var at := st.FAR + Vector3(0, 1.4, 0); var e := Eye.behind_door(st.D, at); e.look(at + Vector3(0, 0, 2)); e.light(0.12)
	var d := [0.29]; st.every(func(t: float, _d: float) -> void: st.cut(at + Vector3(0.0016 * sin(t * 1.1), 0.0012 * cos(t * 0.9), d[0]), at); st.fov = -8.0); st.mark("reveal")
	await st.wait(1.1); await st.tw(2.4, func(k: float) -> void: d[0] = 0.29 + 0.27 * k; e.light(0.12 + 0.25 * k)); e.look(at + Vector3(0, 0, d[0])); st.mark("key"); await st.wait(0.7); e.recognise(); await st.wait(2.0); st.mark("peak"); st.tw(1.1, func(k: float) -> void: st.fx("frost", 0.22 * k)); await st.wait(1.1)
	e.blink(); st.snd.one("splash", 2, 0.7); st.shake = 0.8; st.fx("frost", 0.0); await st.wait(1.5); st.fov = 0.0
	st.fx("peep", 0.0); st.ticks.clear(); st.cut(Vector3(-0.1, 1.58, 0.55), st.DOOR); await st.tw(0.09, func(k: float) -> void: st.fx("lids", k)); st.sfx("clunk"); await st.tw(0.34, func(k: float) -> void: st.fx("lids", 1.0 - k)); st.mark("resolve"); await st.wait(1.1)

## The inspector goes in to have a look. Somebody shuts the door after them.
func delegation() -> void:
	_clear_air(0.12); st.load_set("light"); var i := Person.new(); st.D.add_child(i); i.build("inspector"); i.place(Vector3(0.30, 0, 0.62), 0.25); i.tick(0.0)
	await st.move(Vector3(-0.46, 1.60, -0.30), st.DOOR + Vector3(0.05, 0.1, 0), 1.15); i.look_at_point(Vector3(-0.46, 1.60, -0.30)); st.snd.speak("inspector", "Hm."); await st.wait(0.9); i.look_at_point(Vector3.INF); st.sfx("creak"); st.swing(1.35, 2.2); await st.wait(1.3); st.mark("reveal")
	await i.walk_to(Vector3(0.12, 0, 3.6), 1.3, 0.0, "", 2.4); st.move(Vector3(-0.50, 1.50, 0.72), Vector3(-0.42, 1.30, 2.0), 1.8); await st.swing(0.17, 1.5); i.visible = false
	var h := GapHand.on_leaf(st.room.n.door_leaf, 1.24); st.undo.append(func() -> void: if is_instance_valid(h): h.queue_free())
	h.along = 0.10; h.reach_through(1.0); st.every(func(_t: float, d: float) -> void: if is_instance_valid(h): h.search(d)); await st.wait(2.0); st.mark("key"); h.grip(h.to_global(Vector3(0, 0.02, 0))); st.snd.one("knock", -10, 0.7); await st.wait(1.3); st.mark("peak")
	await st.swing(0.075, 0.8, Stage.IN); h.let_go(); h.reach_through(0.0); await st.wait(0.5); await st.swing(0.0, 0.2, Stage.IN); st.sfx("clunk"); st.shake = 0.25; await st.wait(0.8)

## Your arm, on the button, for good.
func deadman() -> void:
	st.room.red_down = true; st.undo.append(func() -> void: st.room.red_down = false); st.hide_hands = true; var b := st.pos("redbutton"); st.D.item("mug_tea", b + Vector3(0.24, 0.01, 0.10), 0.3)
	var a := Arm.new(); st.D.add_child(a); a.build(false); a.set_pose(Hands.shape("flat")); var w := Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, Vector3(-0.30, -0.10, -1.0), Vector3(0.10, 1.0, -0.12)), Vector3.ZERO); w.origin = b + Vector3(0, 0.012, 0) - w.basis * Vector3(0, -0.030, -0.085)
	st.every(func(t: float, _d: float) -> void: var x := w; x.origin.y += sin(t * 1.3) * 0.0006 + sin(t * 23.0) * 0.0002; a.put(x, b + Vector3(0.30, 0.34, 0.62), Vector3(0.8, -0.6, 0.2)))
	st.g.state.flash = false; st.undo.append(func() -> void: st.g.state.flash = true); var lamp := st.D.lamp(Color(0.80, 0.95, 1.0), 0.55, Vector3(-0.35, 2.05, -0.55), 3.2, true)
	await st.move(Vector3(-0.20, 1.34, -0.90), b + Vector3(0.03, 0.02, 0.05), 1.3); st.mark("reveal"); await st.wait(1.1)
	# hours, then days: each time you look up there is more on the desk, and the light is another one
	var meals := [[["sandwich", Vector3(-0.26, 0, 0.13), 0.35]], [["cola", Vector3(-0.33, 0, 0.00), -0.4], ["crisps", Vector3(-0.17, 0, 0.21), 0.5]], [["mug_tea", Vector3(0.16, 0, 0.19), 2.2], ["smallcan", Vector3(-0.40, 0, 0.10), 0.9], ["sandwich", Vector3(-0.36, 0, 0.24), -0.5], ["chocolate", Vector3(0.02, 0, 0.27), 0.2]]]
	var hues := [Color(1.0, 0.86, 0.66), Color(0.62, 0.78, 1.0), Color(1.0, 0.80, 0.62)]; var eyes := [Vector3(-0.24, 1.36, -0.84), Vector3(-0.12, 1.40, -0.86), Vector3(-0.20, 1.48, -0.78)]
	for n in meals.size():
		await st.wash(Color.BLACK, 1.0, 0.16); await st.wait(0.14)
		for q: Array in meals[n]: var at: Vector3 = b + q[1]; at.y = Around._ground(st.room.n.console, at); st.D.item(q[0], at, q[2])
		lamp.light_color = hues[n]; lamp.light_energy = [0.75, 0.5, 0.9][n]; lamp.position.x = [-0.35, 0.45, -0.60][n]; st.cut(eyes[n], b + Vector3(-0.04, 0.02, 0.07)); st.snd.one("clink", -6, 0.9 + 0.1 * n); await st.wash(Color.BLACK, 0.0, 0.24)
		st.move(eyes[n] + Vector3(0, -0.03, -0.03), b + Vector3(-0.03, 0.02, 0.06), 1.0); if n == 0: st.mark("key")
		await st.wait(0.95)
	st.mark("peak"); await st.wait(0.5); st.sfx("camera"); st.flash(Color.WHITE, 0.85, 0.7); await st.wait(1.5) # for the brochure

## The desk plays you.
func simondidnt() -> void:
	st.hide_hands = true; st.sfx("note", 1); await st.move(Vector3(-0.05, 1.62, -0.72), Vector3(-0.05, 1.02, -1.42), 1.1); var th := Mats.flat(Color(0.75, 0.75, 0.7), 0.8)
	for sx: float in [-1.0, 1.0]:
		var a := Arm.new(); st.D.add_child(a); a.build(sx < 0.0); var s := []; var up := 1.0 if sx < 0.0 else 2.3
		for i in 5: s.append(st.D.cyl(th, 0.0006, 3.0, Vector3.ZERO))
		st.every(func(t: float, _d: float) -> void:
			var k := smoothstep(up, up + 0.55, st.T - 1.0); var j := sin(t * 5.0 + sx) * k; a.global_transform = st.base; var p := Hands.shape("rest")
			for f in 4: p[6 + f * 4] += 26.0 * k * (0.5 + 0.5 * sin(t * 6.3 + f * 1.9 + sx)) - 18.0 * k
			var w := Transform3D(Basis(Vector3.UP, -sx * 0.25) * Basis(Vector3.RIGHT, -0.5 + 1.15 * k + j * 0.10) * Basis(Vector3.BACK, sx * 0.25), Vector3(sx * (0.19 + 0.01 * j), -0.46 + 0.34 * k + 0.012 * j, -0.40)); a.set_pose(p); a.put(w, Vector3(sx * 0.21, -0.34, 0.04), Vector3(sx * 0.8, -0.7, 0.15))
			for f in 5: _string(s[f], st.base * (w * _tip(a, f + 1, p)), k))
	await st.wait(1.6); st.mark("reveal"); st.sfx("note", 3); await st.wait(1.4); st.mark("key"); st.sfx("note", 1); await st.wait(1.6); st.mark("peak"); st.sfx("note", 4); await st.wait(1.2)
func _tip(a: Arm, f: int, p: PackedFloat32Array) -> Vector3: var g := a.finger(f, p)[2]; var q := g.origin - g.basis.z.normalized() * 0.006; return Vector3(-q.x, q.y, q.z) if a.flip else q
func _string(o: MeshInstance3D, at: Vector3, k: float) -> void: o.global_transform = Transform3D(Basis(), at + Vector3(0, 1.5 + 0.6 * (1.0 - k), 0)); o.visible = k > 0.02
