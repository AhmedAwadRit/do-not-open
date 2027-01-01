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
	var c := st.load_set("dark"); var m := Mouth.new(); c.add_child(m); m.position = Vector3(0.0, 0.855, -4.3); m.build(15.0); m.scale.x = 1.13; m.pace = 0.75; m.breath = 1.6 # it is as wide as the passage: walls, floor and ceiling cut it off
	var l := c.lamp(Color(0.86, 1.0, 0.80), 0.0, Vector3(-0.30, 1.90, -0.25), 6.5, true); var low := c.lamp(Color(0.45, 1.0, 0.55), 0.0, Vector3(0.35, 0.30, -0.30), 5.0)
	st.sfx("creak"); st.swing(1.95, 2.6); await st.wait(0.5); await st.move(Vector3(0.02, 1.52, 0.35), st.DOOR + Vector3(0, 0.02, 0), 1.7)
	var see := func() -> void: # one eye has found you, the other is still trying
		if m.eyes.size() < 2: return
		var at := st.you.cam.global_position; var k := st.T; m.eyes[0].look(at + Vector3(0.02, 0.0, 0)); m.eyes[1].look(at + Vector3(0.9 * sin(k * 0.7), 0.75 + 0.3 * sin(k * 1.9), 0.0))
	st.every(func(_t: float, _d: float) -> void: see.call())
	l.light_specular = 0.0; low.light_specular = 0.0; _clear_air(0.25)
	await st.tw(1.2, func(k: float) -> void: l.light_energy = 1.5 * k; low.light_energy = 0.5 * k); m.smile(0.42); await st.wait(1.1); st.sfx("creak"); m.smile(1.0); st.mark("key"); await st.wait(1.7)
	m.pace = 0.55; m.smile(2.0); m.open(0.10); st.snd.one("breath", 2, 0.6); await st.tw(2.4, func(k: float) -> void: m.position.z = -4.3 + 2.5 * k; low.light_energy = 0.5 + 0.4 * k); st.mark("peak"); await st.wait(1.0)
	# the torch gives up. The teeth do not.
	for on: bool in [false, true, false]: st.g.state.flash = on; st.sfx("click"); await st.wait(0.10 if on else 0.16)
	st.undo.append(func() -> void: st.g.state.flash = true); m.open(0.34); st.snd.one("breath", 4, 0.5); await st.tw(1.5, func(k: float) -> void: l.light_energy = 1.5 * (1.0 - k); low.light_energy = 0.9 - 0.55 * k; m.position.z = -1.8 + 0.95 * k); st.mark("resolve"); await st.wait(0.9)

## A row of white things along the floor lifts to let you by.
func breathesin() -> void:
	var c := st.load_set("dark"); var S := 34.0; var m := Mouth.new(); c.add_child(m); m.build(S, false); m.own_time = false; m.smile(1.0); m.open(0.0); m.pace = 9.0; for i in 40: m.breathe(0.05)
	m.pace = 1.2; var foot := Vector3(0, -0.47, -0.42) # where the edge of the lower front teeth is to be
	var lay := func() -> void: # the lower jaw lies in the floor; it is the head that opens
		var a: float = -m.jaw.rotation.x; m.basis = Basis(Vector3.RIGHT, a); m.position = foot - Vector3(0, -0.0030, -0.0062) * S; var j := Mouth.JAW * S; m.position += j - m.basis * j; m.position.z -= 1.15 * (1.0 - smoothstep(0.30, 1.70, st.room.door_angle)) # it comes up to the door as the door gives way
	_uvula(m); lay.call(); var heat := c.lamp(Color(1.0, 0.30, 0.20), 0.0, Vector3(0, 0.55, -2.3), 5.0, true); var edge := c.lamp(Color(1.0, 0.86, 0.72), 0.5, Vector3(0.35, 1.5, 0.15), 2.6)
	st.every(func(t: float, d: float) -> void: m.breathe(d); lay.call(); heat.light_energy = (0.25 + 2.4 * m.now.open) * (1.0 + 0.16 * sin(t * 1.35)))
	st.move(Vector3(-0.12, 1.50, 0.42), Vector3(0, 0.35, 2.3), 1.5); await st.wait(1.0); st.sfx("creak"); st.swing(1.95, 2.2); await st.wait(2.1); st.mark("reveal"); st.snd.one("breath", 3, 0.5); await st.wait(0.45)
	m.open(0.9); st.shake = 0.12; st.mark("key"); await st.move(Vector3(0, 0.74, 1.38), Vector3(0, 0.52, 3.9), 2.6); st.mark("peak"); await st.move(Vector3(0, 0.44, 2.35), Vector3(0, 0.05, 4.9), 2.6); st.snd.one("breath", 3, 0.42)
	st.mark("resolve"); await st.wash(Color(0.05, 0.005, 0.005), 1.0, 0.8)

## What hangs at the back of it, as it hangs when the head lies like this: it grows out of the palate, has a waist and a drop at its end. The small one of the model is folded away.
func _uvula(m: Mouth) -> void:
	var old: MeshInstance3D = m.find_children("m_throat", "", true, false)[0]; var a := old.mesh.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in v.size(): if absf(v[i].x) < 0.0053 and v[i].y > 0.0007 and v[i].y < 0.0167 and v[i].z > -0.0726 and v[i].z < -0.0523: v[i] = Vector3(0, 0.0170, -0.0700)
	a[Mesh.ARRAY_VERTEX] = v; const C0 := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT; var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, old.mesh.surface_get_format(0) & (7 << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)); old.mesh = mesh
	var root := Vector3(0, 0.0142, -0.0606); var down := Vector3(0, -0.951, -0.309); var fore := down.cross(Vector3.RIGHT); const L := 0.0100; const R := 30; const S := 24; var r := [0.0056, 0.0045, 0.0037, 0.0032, 0.0029, 0.0029, 0.0031, 0.0033, 0.0031, 0.0024, 0.0]; var pal := func(x: float, z: float) -> float: # the underside of the palate, as it is in the model
		var h := [0.0195, 0.0177, 0.0143, 0.0111, 0.0097]; var q := clampf((-0.052 - z) / 0.004, 0.0, 3.999); return lerpf(h[int(q)], h[int(q) + 1], q - int(q)) - 0.0135 * pow(absf(x) / 0.0225, 2.6)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var K := PackedFloat32Array(); var I := PackedInt32Array()
	for i in R + 1:
		var x := sin(float(i) / R * PI / 2) * 10.0; var j := mini(int(x), 9); var t := x - j; var q: float = lerpf(r[j], r[j + 1], t) if j < 9 else 0.0024 * sqrt(maxf(0.0, 1.0 - t * t)); var y := x / 10.0 * L
		for k in S + 1: var f := TAU * k / S; var at := root + down * y + (Vector3.RIGHT * cos(f) + fore * sin(f) * 0.86) * q; at.z = maxf(at.z, lerpf(-0.0610, -0.0720, smoothstep(1.0, 4.0, x))); V.append(Vector3(at.x, pal.call(at.x, at.z) + 0.0006, at.z).lerp(at, smoothstep(0.0, 0.30, x / 10.0))); U.append(Vector2(at.x, at.z - y) / 0.012); K.append_array([0.0, lerpf(clampf(0.65 + (-0.0532 - at.z) * 21.0, 0.6, 0.96), 0.56, smoothstep(0.0, 0.4, x / 10.0)), 0.0, 0.0]); if i < R and k < S: var o := i * (S + 1) + k; I.append_array([o, o + S + 1, o + 1, o + 1, o + S + 1, o + S + 2])
	for i in R + 1: for k in S + 1: var u := V[i * (S + 1) + (k + 1) % S] - V[i * (S + 1) + (k + S - 1) % S]; var w := V[mini(i + 1, R) * (S + 1) + k] - V[maxi(i - 1, 0) * (S + 1) + k]; var n := u.cross(w).normalized(); var c := V[i * (S + 1) + k] - root - down * (V[i * (S + 1) + k] - root).dot(down); N.append(down if n.length() < 0.5 else n if n.dot(c) >= 0.0 else -n)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_CUSTOM0] = K; A[Mesh.ARRAY_INDEX] = I; var t_ := ArrayMesh.new(); t_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, C0); var o_ := MeshInstance3D.new(); o_.mesh = t_; o_.material_override = old.material_override; old.get_parent().add_child(o_)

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
	await i.walk_to(Vector3(0.12, 0, 3.6), 1.3, 0.0, "", 2.4); st.move(Vector3(-0.60, 1.50, 0.80), Vector3(-0.44, 1.28, 2.0), 1.8); await st.swing(0.42, 1.5); i.visible = false
	var h := GapHand.on_leaf(st.room.n.door_leaf, 1.24); st.undo.append(func() -> void: if is_instance_valid(h): h.queue_free()); h.process_priority = -1 # it moves first, then its arm is led through the gap
	h.along = 0.10; h.reach_through(1.0); st.every(func(_t: float, d: float) -> void: if is_instance_valid(h): h.search(d); _through(h, Vector3(-0.24, 0.98, 2.25))); await st.wait(2.0); st.mark("key"); h.grip(h.to_global(Vector3(0, 0.02, 0))); st.snd.one("knock", -10, 0.7); await st.wait(1.3); st.mark("peak")
	h.let_go(); h.reach_through(0.0); st.later(0.25, func() -> void: st.swing(0.16, 0.75)); await st.wait(1.0); await st.swing(0.0, 0.5, Stage.IN); st.sfx("clunk"); st.shake = 0.25; await st.wait(0.8)

## The hand comes through the gap: its shoulder is where there is air between the leaf and the frame, not where there is steel
func _through(h: GapHand, shoulder: Vector3) -> void:
	var a := h.arm; var g := a.sk.get_bone_global_pose(a.ix.wrist); var w := Transform3D(g.basis * a.rest[a.ix.wrist].basis.inverse(), g.origin); a.put(Arm.mirror(w) if a.flip else w, a.to_local(shoulder), a.global_basis.inverse() * Vector3(0.3, -1.0, 0.2))

## Your arm, on the button, for good.
func deadman() -> void:
	st.room.red_down = true; st.undo.append(func() -> void: st.room.red_down = false); st.hide_hands = true; var b := st.pos("redbutton"); _on_desk(b, "mug_tea", -0.205, 0.155, 0.9)
	var a := Arm.new(); st.D.add_child(a); a.build(false); a.layer(Player.HANDS | Player.IN_HAND); a.set_pose(Hands.shape("flat")); var w := Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, Vector3(-0.30, -0.10, -1.0), Vector3(0.10, 1.0, -0.12)), Vector3.ZERO); w.origin = b + Vector3(0, 0.012, 0) - w.basis * Vector3(0, -0.030, -0.085)
	st.every(func(t: float, _d: float) -> void: var x := w; x.origin.y += sin(t * 1.3) * 0.0006 + sin(t * 23.0) * 0.0002; a.put(x, b + Vector3(0.50, 0.26, 0.36), Vector3(0.5, -0.8, 0.3))) # it leaves the picture on the right, where you are
	st.g.state.flash = false; st.undo.append(func() -> void: st.g.state.flash = true); var lamp := st.D.lamp(Color(0.80, 0.95, 1.0), 0.55, Vector3(-0.35, 2.05, -0.55), 3.2, true)
	st.tw(1.3, func(k: float) -> void: st.fov = -14.0 * k); await st.move(b + Vector3(-0.13, 0.38, 0.40), b + Vector3(-0.08, 0.0, 0.03), 1.3); st.mark("reveal"); await st.wait(1.1)
	# hours, then days: each time you look up there is more on the desk, and the light is another one
	var meals := [[["sandwich", -0.325, 0.150, 0.5]], [["cola", -0.385, 0.225, -0.4], ["crisps", -0.235, 0.265, 0.35]], [["mug_tea", -0.105, 0.225, 2.6], ["smallcan", -0.425, 0.140, 0.9], ["sandwich", -0.375, 0.320, -0.5], ["chocolate", -0.110, 0.305, -0.3]]]
	var hues := [Color(1.0, 0.86, 0.66), Color(0.62, 0.78, 1.0), Color(1.0, 0.80, 0.62)]; var eyes := [Vector3(-0.18, 0.46, 0.40), Vector3(-0.15, 0.49, 0.41), Vector3(-0.19, 0.54, 0.43)]
	for n in meals.size():
		await st.wash(Color.BLACK, 1.0, 0.16); await st.wait(0.14); st.fov = -21.0
		for q: Array in meals[n]: _on_desk(b, q[0], q[1], q[2], q[3])
		lamp.light_color = hues[n]; lamp.light_energy = [0.75, 0.5, 0.9][n]; lamp.position.x = [-0.35, 0.45, -0.60][n]; st.cut(b + eyes[n], b + Vector3(-0.175, -0.05, 0.075)); st.snd.one("clink", -6, 0.9 + 0.1 * n); await st.wash(Color.BLACK, 0.0, 0.24)
		st.move(b + eyes[n] + Vector3(0, -0.03, -0.03), b + Vector3(-0.17, -0.05, 0.07), 1.0); if n == 0: st.mark("key")
		await st.wait(0.95)
	st.mark("peak"); await st.wait(0.5); st.sfx("camera"); st.flash(Color.WHITE, 0.85, 0.7); await st.wait(1.5) # for the brochure
## Something is put down on the free part of the desk, x to the right of the red button and z towards you. The desk slopes: what stands leans with it, bags and bars lie flat.
func _on_desk(b: Vector3, id: String, x: float, z: float, yaw: float) -> void:
	const SLOPE := 0.306; var up := Vector3(0, 1, SLOPE).normalized(); var o := st.D.item(id, Vector3.ZERO); var at := b + Vector3(x, -0.0195 - SLOPE * z, z); var to := Basis(up, yaw) * Hands.lay(Vector3.UP, Vector3.BACK, up, Vector3.BACK)
	if id in ["crisps", "chocolate"]: var box := st.D.box_of(o); to = to * Basis(Vector3.RIGHT, -PI / 2); at += up * box.z * 0.5 - to * Vector3(0, box.y * 0.5, 0)
	o.transform = Transform3D(to, at)

## The desk plays you.
func simondidnt() -> void:
	st.hide_hands = true; st.sfx("note", 1); var C := (st.pos("colour_0") + st.pos("colour_1") + st.pos("colour_2") + st.pos("colour_3")) / 4.0; var th := Mats.flat(Color(0.90, 0.88, 0.80), 0.7, 0, 0.55, Color(1.0, 0.95, 0.82)); var glow := st.light(1, Color.WHITE, 0.0, C + Vector3(0, 0.30, 0.10)); glow.light_specular = 0.1; st.undo.append(func() -> void: glow.light_specular = 0.5)
	st.light(0, Color(0.80, 0.92, 1.0), 0.55, C + Vector3(0.25, 0.95, 0.70)).light_specular = 0.15; var arms := []; var g := {on = 0.0, down = {}, play = 0.0, lit = 0.0}
	for sx: float in [-1.0, 1.0]:
		var a := Arm.new(); st.D.add_child(a); a.build(sx < 0.0); a.layer(Player.HANDS | Player.IN_HAND); var s := []; for i in 5: s.append(st.D.cyl(th, 0.0015, 3.0, Vector3.ZERO)); s[i].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var q := {k = 0.0, v = 0.0, to = 0.0}; arms.append(q)
		st.every(func(t: float, d: float) -> void: # hung up by the fingertips: it is pulled up with a jerk, swings a little and falls when it is let go
			var n := 4; for i in n: q.v += ((float(q.to) - float(q.k)) * 210.0 - float(q.v) * 13.0) * d / n; q.k += float(q.v) * d / n
			q.k = maxf(q.k, -0.03); var k: float = q.k; var play := float(g.play) * k; var p := Hands.shape("rest"); a.global_transform = st.base
			for f in 4: p[6 + f * 4] += -16.0 * k + 30.0 * play * (0.5 + 0.5 * sin(t * 8.5 + f * 1.7 + sx))
			var at := C + Vector3(0.07 + sx * (0.235 + 0.02 * k), 0.028 + 0.25 * k + 0.004 * sin(t * 2.0 + sx) * k, 0.235 - 0.02 * k); var w := st.base.affine_inverse() * Transform3D(Basis(Vector3.UP, -sx * (0.12 + 0.12 * k)) * Basis(Vector3.RIGHT, 0.24 + 0.86 * k + 0.02 * float(q.v)) * Basis(Vector3.BACK, sx * 0.14 * k), at); w = Transform3D(Basis(Vector3.RIGHT, -0.4), Vector3(sx * 0.26, -0.72, -0.24)).interpolate_with(w, smoothstep(0.75, 1.35, st.T)) # you lay them on the desk yourself; that is the last thing they do for you
			a.set_pose(p); a.put(w, Vector3(sx * 0.21, -0.38, 0.06), Vector3(sx * 0.8, -0.7, 0.15)); for f in 5: _string(s[f], st.base * (w * _tip(a, f + 1, p)), g.on))
	st.every(func(_t: float, d: float) -> void: # nobody touches them
		for c: int in g.down.keys(): g.down[c] -= d; st.room.press_part("colour_%d" % c); st.room.pressed["colour_%d" % c] = 0.5; st.room.col_lit[c] = 0.2; if g.down[c] <= 0.0: g.down.erase(c)
		g.lit = maxf(0.0, float(g.lit) - d * 2.2); glow.light_energy = 0.9 * float(g.lit))
	# green is the left arm and red the right one. Blue and yellow let go of them
	var press := func(cs: Array) -> void: for c: int in cs: g.down[c] = 0.34; g.lit = 1.0; glow.light_color = Room.COLS[c]; st.snd.one("tone%d" % c, 0, 1, st.pos("colour_%d" % c)); arms[c % 2 if c < 2 else c - 2].to = 1.0 if c < 2 else 0.0
	await st.move(C + Vector3(0.07, 0.66, 0.70), C + Vector3(0.07, 0.10, 0.02), 1.2); await st.tw(0.45, func(k: float) -> void: g.on = k, Stage.OUT); await st.wait(0.15)
	press.call([0]); await st.wait(0.25); st.mark("reveal"); await st.wait(0.75); press.call([1]); st.sfx("note", 3); await st.wait(0.25); st.mark("key"); await st.wait(0.65)
	for b: Array in [[[2], 0.42], [[0], 0.42], [[3], 0.36], [[1], 0.36], [[2, 3], 0.42]]: press.call(b[0]); await st.wait(b[1])
	press.call([0, 1]); st.sfx("note", 4); st.mark("peak"); st.tw(0.5, func(k: float) -> void: g.play = k); st.move(C + Vector3(0.07, 0.70, 0.76), C + Vector3(0.07, 0.17, 0.02), 1.5); await st.wait(1.5)
func _tip(a: Arm, f: int, p: PackedFloat32Array) -> Vector3: var g := a.finger(f, p)[2]; var q := g.origin - g.basis.z.normalized() * 0.006; return Vector3(-q.x, q.y, q.z) if a.flip else q
func _string(o: MeshInstance3D, at: Vector3, k: float) -> void: o.global_transform = Transform3D(Basis(), at + Vector3(0, 1.5 + 0.6 * (1.0 - k), 0)); o.visible = k > 0.02
