extends RefCounted
## Endings in which something living comes close: the smile, the mouth, the eye, the hands.
var st: Stage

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
	await st.tw(1.2, func(k: float) -> void: l.light_energy = 1.5 * k; low.light_energy = 0.5 * k); m.smile(0.42); await st.wait(1.1); st.sfx("creak"); m.smile(1.0); st.mark("key"); await st.wait(1.7)
	m.pace = 0.55; m.smile(2.0); m.open(0.10); st.snd.one("breath", 2, 0.6); await st.tw(2.4, func(k: float) -> void: m.position.z = -3.1 + 1.15 * k; m.position.y = 1.20 + 0.10 * k; low.light_energy = 0.5 + 0.4 * k); st.mark("peak"); await st.wait(1.0)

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
	st.load_set("light"); await st.move(Vector3(-0.22, 1.58, 0.28), st.DOOR, 1.15); st.sfx("creak"); st.swing(1.95, 3.4); await st.wait(1.4); st.mark("reveal")
	var i := st.D.guard(Vector3(0.1, 0, 0.75), 0.0, Color(0.55, 0.6, 0.95)); await st.wait(1.0); await st.tw(2.2, func(k: float) -> void: i.position = Vector3(0.1 * (1.0 - k), absf(sin(k * 16.0)) * 0.02, 0.75 + k * 2.6)); st.move(Vector3(-0.50, 1.50, 0.72), Vector3(-0.42, 1.30, 2.0), 1.8); await st.swing(0.17, 1.5); i.visible = false
	var h := GapHand.on_leaf(st.room.n.door_leaf, 1.24); st.undo.append(func() -> void: if is_instance_valid(h): h.queue_free())
	h.along = 0.10; h.reach_through(1.0); st.every(func(_t: float, d: float) -> void: if is_instance_valid(h): h.search(d)); await st.wait(2.0); st.mark("key"); h.grip(h.to_global(Vector3(0, 0.02, 0))); st.snd.one("knock", -10, 0.7); await st.wait(1.3); st.mark("peak")
	await st.swing(0.075, 0.8, Stage.IN); h.let_go(); h.reach_through(0.0); await st.wait(0.5); await st.swing(0.0, 0.2, Stage.IN); st.sfx("clunk"); st.shake = 0.25; await st.wait(0.8)

## Your arm, on the button, for good.
func deadman() -> void:
	st.room.red_down = true; st.undo.append(func() -> void: st.room.red_down = false); st.hide_hands = true; var b := st.pos("redbutton"); st.D.item("mug_tea", b + Vector3(0.24, 0.01, 0.10), 0.3)
	var a := Arm.new(); st.D.add_child(a); a.build(false); a.set_pose(Hands.shape("flat")); var w := Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, Vector3(-0.30, -0.10, -1.0), Vector3(0.10, 1.0, -0.12)), Vector3.ZERO); w.origin = b + Vector3(0, 0.012, 0) - w.basis * Vector3(0, -0.030, -0.085)
	st.every(func(t: float, _d: float) -> void: var x := w; x.origin.y += sin(t * 1.3) * 0.0006 + sin(t * 23.0) * 0.0002; a.put(x, b + Vector3(0.30, 0.34, 0.62), Vector3(0.8, -0.6, 0.2)))
	await st.move(Vector3(-0.22, 1.36, -0.86), b + Vector3(0.03, 0.02, 0.05), 1.3); st.mark("reveal"); await st.wait(1.2)
	var s := st.D.item("sandwich", b + Vector3(-0.60, 0.0, 0.16), 0.3); await st.tw(1.3, func(k: float) -> void: s.position = b + Vector3(-0.60 + 0.38 * k, 0.0, 0.16)); st.snd.one("clink", -8); st.mark("peak"); await st.move(Vector3(-0.06, 1.24, -1.02), b + Vector3(0.02, 0.02, 0.03), 2.4); await st.wash(Color("#e9a0ad"), 0.82, 1.1)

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
