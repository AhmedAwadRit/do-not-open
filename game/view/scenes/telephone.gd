extends RefCounted
## The Telephone: ten numbers, and who comes when you have rung them.
var st: Stage
const K := preload("res://view/scenes/shift.gd") ## the helpers are there
const EARLY := Vector3(1.42, 1.52, -0.86) ## where you stand when you telephone

## You wait. The calendar loses its sheets, the plant grows, the light changes over the years.
func hold() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; var R: Dictionary = K._receiver(st); var eye := Vector3(0.78, 1.16, -0.62); var at := Vector3(1.74, 1.44, -1.96); var cal := Vector3(2.002, 1.758, -1.955)
	var pad := st.D.box(Mats.flat(Color(0.88, 0.86, 0.80), 0.9), Vector3(0.150, 0.150, 0.022), cal - Vector3(0, 0.012, 0)); var y := st.D.write("1987", cal + Vector3(0, -0.012, 0.013), 0.052, Color(0.55, 0.08, 0.06), 0, 1.0, null, "archivo")
	var base := st.pos("at_p_pen") + Vector3(-0.60, 0.0, 0.02); var pot := st.D.part("plant", base); var leaf := st.D.part("plantleaf", base + (st.pos("plantleaf") - st.pos("plant"))); st.room.n.plant.visible = false; st.room.n.plantleaf.visible = false; st.undo.append(func() -> void: st.room.n.plant.visible = true; st.room.n.plantleaf.visible = true); var gone := [0]; var dust := [0.0]; K._dusty(R.o, dust, st, Color(0.40, 0.385, 0.35)); var years := [0.0]
	st.move(eye, at, 1.7); var tune := K._loop(st, "lp_hold", -8, 1.0); await st.wait(1.5); st.mark("reveal"); await st.wait(1.0)
	var paper := Mats.flat(Color(0.90, 0.88, 0.82), 0.95); paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.every(func(_t: float, _d: float) -> void:
		var k: float = years[0]; leaf.scale = Vector3.ONE * (0.5 + 1.15 * k); leaf.rotation.y = 2.3 + 0.9 * k; dust[0] = smoothstep(0.15, 1.0, k); y.text = str(1987 + int(11.0 * k)); pad.scale.z = 1.0 - 0.8 * k
		var day := 0.5 + 0.5 * sin(k * TAU * 11.0 - 1.5); var tone := Color(1.0, 0.86, 0.62).lerp(Color(0.72, 0.86, 1.0), smoothstep(0.35, 0.65, k)); st.light(0, tone, (0.35 + 1.5 * day) if k < 1.0 else 1.5, Vector3(0.7 + 0.9 * sin(k * TAU * 11.0), 2.2, -0.8)); st.room.dim = (0.35 + 0.65 * day) if k < 1.0 else 0.8
		while gone[0] < int(66.0 * k):
			gone[0] += 1; var o := st.D.box(paper, Vector3(0.146, 0.146, 0.0008), cal); var v := Vector3(randf_range(-0.35, 0.05), 0, randf_range(0.25, 0.7)); var spin := Vector3(randf_range(-4, 4), randf_range(-3, 3), randf_range(-3, 3)); var low := 0.004 + randf() * 0.02 if cal.z + v.z > -1.4 else 0.80;
			var from := cal + Vector3(0, -0.02, 0.02); st.tw(1.3, func(q: float) -> void: o.position = Vector3(from.x + v.x * q + 0.05 * sin(q * 9.0), lerpf(from.y, low, q * q), from.z + v.z * q); o.rotation = spin * (1.0 - q) * q + Vector3(-PI / 2 * q, spin.y * 0.3 * q, 0), Stage.LIN))
	st.later(1.2, func() -> void: st.mark("key"); K._fade(st, tune, 0.3)); await st.tw(7.4, func(k: float) -> void: years[0] = k, Stage.IO); st.light(1, Color(1.0, 0.90, 0.74), 0.0, eye + Vector3(-0.25, 0.40, 0.05)); st.tw(1.6, func(k: float) -> void: st.room.light_fx[1].light_energy = 0.55 * k; R.at = Vector3(-0.17, -0.10, -0.33).lerp(Vector3(-0.075, -0.070, -0.30), k); R.rot = Vector3(0.25, 0.5, 1.15).lerp(Vector3(0.30, 0.45, 0.95), k)); K._focus(st, 0.30, 1.2, 0.0, 0.07); await st.wait(1.5); st.mark("peak"); await st.wait(1.5)

## Blue light through the bars of the lift. Two officers bring in a door and sit it down.
func emergency() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); var gate: Array = K._gate(st, -2.30); gate[1][0] = 1.0; var blue := []; for i in 2: var b := SpotLight3D.new(); b.light_color = Color(0.20, 0.42, 1.0); b.spot_range = 7.0; b.spot_angle = 30.0; b.light_energy = 9.0; b.shadow_enabled = i == 0; b.position = Vector3(-3.05, 1.75, 0.8); st.D.add_child(b); blue.append(b)
	var power := [1.0]; var turn := [5.2, 0.0]; st.every(func(_t: float, d: float) -> void: turn[1] += turn[0] * d; for i in 2: blue[i].rotation = Vector3(-0.12, turn[1] + PI * i, 0); blue[i].light_energy = 9.0 * power[0])
	st.room.dim = 0.55; st.light(1, Color(1.0, 0.92, 0.80), 0.0, Vector3(-0.3, 2.2, -0.2)); var eye := Vector3(0.62, 1.48, -0.34)
	var chair := Vector3(-0.42, 0, 0.62); var yaw := atan2(eye.x - chair.x, eye.z - chair.z); st.room.n.chair.visible = false; st.undo.append(func() -> void: st.room.n.chair.visible = true); st.D.part("chair", chair, yaw + PI).visible = true
	var siren: Node = st.snd.one("x_emergency"); if siren: siren.call("seek", 1.4) # it is round the corner already
	st.mark("reveal"); st.tw(2.2, func(k: float) -> void: turn[0] = 5.2 - 3.4 * k); await st.move(eye, Vector3(-2.3, 1.25, 0.78), 1.3); await st.wait(0.7)
	st.sfx("ding"); st.sfx("chains"); K._to(st, gate[1], 0.0, 0.9); var W := K._door(st, Vector3(-2.75, 0, 0.8), PI / 2, 0.72); var steel := Mats.flat(Color(0.75, 0.76, 0.78), 0.22, 1.0); var ch := Vector3(0, 0.75, 0.105)
	for x: float in [-1.0, 1.0]: var r := TorusMesh.new(); r.inner_radius = 0.050; r.outer_radius = 0.064; r.rings = 28; r.ring_segments = 8; st.D._mesh(r, steel, ch + Vector3(x * 0.105, -0.15, 0.03), Vector3(PI / 2, 0.35 * x, 0), W)
	for i in 5: var r := TorusMesh.new(); r.inner_radius = 0.008; r.outer_radius = 0.014; st.D._mesh(r, steel, ch + Vector3(-0.036 + i * 0.018, -0.155 - 0.004 * (2 - absi(i - 2)), 0.034), Vector3(PI / 2 * (i % 2), 0, 0.3), W)
	var a := K._who(st, "officer", Vector3(-2.55, 0, 0.55), PI / 2); var b := K._who(st, "officer_2", Vector3(-3.25, 0, 0.95), PI / 2); a.pose("escort_l"); b.pose("escort_r"); st.tw(2.5, func(k: float) -> void: st.room.dim = 0.55 + 0.45 * k; st.room.light_fx[1].light_energy = 1.5 * k; power[0] = 1.0 - 0.85 * k)
	st.move(eye + Vector3(0.05, -0.02, -0.02), chair + Vector3(-0.35, 1.15, 0.05), 2.6); a.walk_to(chair + Vector3(0.22, 0, 0.78), 1.1, yaw, "", 2.6); b.walk_to(chair + Vector3(-0.72, 0, -0.36), 1.1, yaw, "", 3.1); var fwd := Vector3(sin(yaw), 0, cos(yaw)); var stand := chair + fwd * 0.42
	await st.wait(0.35); await st.tw(2.3, func(k: float) -> void: W.position = Vector3(-2.75, 0, 0.8).lerp(stand, k) + Vector3(0, 0.018 * absf(sin(k * 15.0)), 0); W.rotation = Vector3(0, lerp_angle(PI / 2, yaw, smoothstep(0.5, 1.0, k)), 0.055 * sin(k * 15.0)), Stage.LIN); st.mark("key"); st.snd.one("knock", -8, 0.6, stand); await st.wait(0.5)
	a.look_at_point(st.base.origin); b.look_at_point(chair + Vector3(0, 1.5, 0)); await st.tw(0.8, func(k: float) -> void: W.position = stand.lerp(chair - fwd * 0.02 + Vector3(0, 0.475, 0), k) + Vector3(0, 0.12 * sin(k * PI), 0); W.rotation = Vector3(-0.13 * k, yaw, 0)); st.snd.one("chair", 0, 0.8, chair); st.snd.one("clink", -4); st.shake = 0.1; await st.wait(0.6)
	st.move(Vector3(0.52, 1.22, -0.36), chair + Vector3(0.04, 0.98, 0.02), 2.4); await st.tw(1.5, func(k: float) -> void: W.rotation.x = -0.13 + 0.47 * k; W.position = chair - fwd * (0.02 + 0.10 * k) + Vector3(0, 0.475, 0)); st.snd.one("creak", -8, 0.7, chair); st.mark("peak"); await st.wait(1.6)

## A coiled cord that lies in loops as long as nobody pulls. q.loose: how much; q.sag, q.hum as in K._cord
static func _slack(s: Stage, from: Callable, to: Callable, q: Dictionary, n := 560) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var t := TorusMesh.new(); t.inner_radius = 0.0042; t.outer_radius = 0.0086; t.rings = 9; t.ring_segments = 5; mm.mesh = t; mm.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Mats.flat(q.col, 0.42); o.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6)); s.D.add_child(o)
	s.every(func(_t: float, _d: float) -> void:
		var a: Vector3 = from.call(); var b: Vector3 = to.call(); var side := (b - a).cross(Vector3.UP).normalized(); var on := Vector3(b.x - a.x, 0, b.z - a.z).normalized(); var ps := PackedVector3Array(); ps.resize(n + 1)
		for i in n + 1:
			var k := i / float(n); var p := a.lerp(b, k); var w: float = sin(k * PI) * q.loose; p.y = maxf(p.y - q.sag * 4.0 * k * (1.0 - k) + q.hum * sin(k * PI) * sin(s.T * 47.0) * 0.012, 0.010); p += side * w * (0.20 * sin(k * 17.0 + 0.7) + 0.05 * sin(k * 41.0)) + on * w * 0.13 * cos(k * 17.0 + 0.7); ps[i] = p
		for i in n: var y := (ps[i + 1] - ps[i]).normalized(); var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.98 else Vector3.RIGHT; mm.set_instance_transform(i, Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.RIGHT, 0.42), ps[i])))
## It rings behind the door. Then it is picked up, and your cord goes tight.
func longdistance() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; var R: Dictionary = K._receiver(st, Vector3(-0.19, -0.11, -0.36), Vector3(0.10, 0.75, 1.25)); var q := {"sag": 1.25, "hum": 0.0, "loose": 1.0, "col": Color(0.62, 0.58, 0.49)}; var slot := Vector3(0.0, 0.742, 1.93); _slack(st, func() -> Vector3: return R.o.global_transform * Vector3(-0.118, -0.012, 0.0), func() -> Vector3: return slot, q); var lid := [0.35]
	st.room.n.phone_cord.visible = false; st.undo.append(func() -> void: st.room.n.phone_cord.visible = true); st.every(func(_t: float, _d: float) -> void: st.room.letter_open = lid[0]); st.room.dim = 0.4; st.light(0, Color(1.0, 0.88, 0.74), 2.0, Vector3(0.75, 2.1, 0.9)); st.light(1, Color(1.0, 0.80, 0.68), 0.75, Vector3(0.55, 1.95, -0.35)); var eye := Vector3(0.80, 1.50, -0.02)
	var dust := Mats.flat(Color(0.75, 0.72, 0.64), 1.0); var ps := []; st.every(func(_t: float, d: float) -> void: for p: Array in ps: p[1] = minf(p[1] + 1.6 * d, 0.9); if p[0].position.y > 0.01: p[0].position += Vector3(p[2] * d, -p[1] * d, -0.05 * d))
	st.move(eye, Vector3(0.04, 0.86, 1.95), 1.5); await st.wait(1.0); st.mark("reveal")
	for i in 2:
		st.snd.one("doorphone", 0, 0.92, st.DOOR); st.room.door_shake = 0.55
		for j in 150: var o := st.D.ball(dust, randf_range(0.003, 0.009), Vector3(randf_range(-0.52, 0.52), randf_range(1.2, 2.06), 1.835 - randf() * 0.03)); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ps.append([o, randf() * 0.2, randf_range(-0.03, 0.03)])
		await st.wait(1.0)
	st.snd.one("pickupphone", 0, 0.75, st.DOOR); st.tw(0.2, func(k: float) -> void: lid[0] = 0.35 + 0.65 * k); await st.wait(0.35)
	# somebody in there takes up the slack: the loops run out, the cord comes off the floor
	st.snd.one("cord", 0, 0.8); await st.tw(0.70, func(k: float) -> void: q.loose = 1.0 - minf(1.0, k * 1.25); q.sag = 1.25 - 1.21 * k * k, Stage.LIN); st.snd.one("snap", -4, 0.6); q.hum = 1.0; st.shake = 0.18; st.tw(1.1, func(k: float) -> void: q.hum = 1.0 - k)
	var at0: Vector3 = R.at; st.tw(0.16, func(k: float) -> void: R.at = at0 + Vector3(0.03, 0.01, -0.09) * k, Stage.OUT); await st.wait(0.35); st.mark("key"); var t0 := st.T
	# it talks: the flap goes with the words, and the cord with the flap
	st.every(func(_t: float, _d: float) -> void: var u := st.T - t0; var word := maxf(0.0, sin(u * 9.0) * 0.6 + sin(u * 14.3) * 0.4) * (1.0 if fmod(u, 1.9) < 1.35 else 0.0); lid[0] = 0.22 + 0.55 * word; q.sag = 0.045 + 0.02 * word; q.hum = maxf(q.hum, 0.35 * word))
	await st.move(eye + Vector3(-0.16, -0.16, 0.22), Vector3(0.07, 0.86, 2.0), 1.7); st.mark("peak"); await st.wait(1.5)

## A patch of damp: white, thick in the middle, its edge soft and uneven
static func _damp() -> ImageTexture:
	const S := 160; var im := Image.create(S, S, false, Image.FORMAT_RGBA8); var n := FastNoiseLite.new(); n.seed = 7; n.frequency = 0.022; var f := FastNoiseLite.new(); f.seed = 3; f.frequency = 0.09
	for y in S: for x in S:
		var r := Vector2(x + 0.5 - S * 0.5, y + 0.5 - S * 0.5).length() / (S * 0.5) + 0.30 * n.get_noise_2d(x, y) + 0.09 * f.get_noise_2d(x, y); var e := Vector2(x + 0.5 - S * 0.5, y + 0.5 - S * 0.5).length() / (S * 0.5)
		im.set_pixel(x, y, Color(1, 1, 1, (1.0 - smoothstep(0.50, 0.80, r)) * (1.0 - smoothstep(0.84, 0.96, e))))
	im.generate_mipmaps(); return ImageTexture.create_from_image(im)
## The walls change colour while you listen, before the voice has asked.
func foryou() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; var R: Dictionary = K._receiver(st, Vector3(-0.20, -0.10, -0.34), Vector3(0.1, 0.9, 1.2)); st.light(0, Color(1.0, 0.95, 0.88), 1.0, Vector3(1.15, 2.1, -0.5)); var damp := _damp(); var spots := []
	for i in 9: # it comes through like damp: from several places at once
		var d := Decal.new(); d.texture_albedo = damp; d.modulate = Color(0.94, 0.42, 0.56); d.albedo_mix = 0.93; d.upper_fade = 0.02; d.lower_fade = 0.02; st.D.add_child(d); d.position = Vector3(2.20, [1.35, 1.75, 0.95, 1.9, 1.2, 0.5, 2.3, 1.5, 0.8][i], [-1.18, -1.35, -1.0, -0.75, -1.75, -1.4, -1.1, -0.5, -0.4][i]); d.basis = Basis(Vector3.BACK, PI / 2) * Basis(Vector3.UP, 2.4 * i); d.size = Vector3(0.01, 0.05, 0.01); spots.append(d)
	st.move(Vector3(1.50, 1.50, -0.98), Vector3(2.2, 1.34, -1.16), 1.5); var line := K._loop(st, "lp_line", -14); await st.wait(1.3); st.mark("reveal"); await st.wait(0.7)
	for i in 9: st.later(0.35 * i, func() -> void: var w := 0.9 + 0.25 * (i % 3); st.tw(3.4, func(k: float) -> void: spots[i].size = Vector3(0.02 + 2.0 * w * k, 0.05, 0.02 + 2.0 * w * k), Stage.OUT))
	st.move(Vector3(1.36, 1.50, -0.92), Vector3(2.2, 1.40, -1.10), 5.0, Stage.LIN); await st.wait(3.3); st.mark("key"); K._fade(st, line, 0.4); await st.wait(0.4); st.tw(0.8, func(k: float) -> void: R.at = Vector3(-0.20, -0.10, -0.34).lerp(Vector3(-0.13, -0.13, -0.42), k)); await st.wait(1.3); st.mark("peak"); await st.wait(1.6)

## You turn the chair away from the door, for the first time.
func mother() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; var R: Dictionary = K._receiver(st, Vector3(-0.21, -0.10, -0.35), Vector3(0.1, 0.9, 1.2)); var eye := Vector3(0.62, 1.15, -0.55); var pic := Vector3(1.245, 1.36, -1.93); var paper := Mats.flat(Color(0.93, 0.90, 0.82), 0.95)
	var o := st.D.node(pic, 0.03); o.rotation.z = -0.05; st.D.box(paper, Vector3(0.34, 0.25, 0.002), Vector3.ZERO, Vector3.ZERO, o); K._quad(st, Chamber.pic(6), Vector2(0.32, 0.23), Vector3(0, 0, 0.0018), Vector3.ZERO, o); for x: float in [-0.15, 0.15]: st.D.ball(Mats.flat(Color(0.75, 0.10, 0.08), 0.3), 0.007, Vector3(x, 0.112, 0.006), Vector3.ONE, o)
	var la := st.D.prop("lamp", st.pos("at_p_pen") + Vector3(-0.60, 0.0, 0.02), 0.3, 0.8); var glow := st.D.lamp(Color(1.0, 0.70, 0.38), 0.0, la.position + Vector3(0, 0.27, 0.0), 3.2, true); var fill := st.D.lamp(Color(1.0, 0.72, 0.42), 0.0, la.position + Vector3(-0.18, 0.40, 0.42), 1.8)
	await st.move(eye, Vector3(0.0, 1.32, 2.0), 1.4); st.mark("reveal"); await st.wait(1.1); st.snd.one("chair", 0, 0.9); st.snd.one("creak", -10, 1.3); st.dim(0.35, 2.4)
	await st.move(eye + Vector3(0.02, 0, 0), Vector3(1.62, 1.20, -1.75), 2.3); st.sfx("switch"); await st.tw(0.25, func(k: float) -> void: glow.light_energy = 2.0 * k; fill.light_energy = 0.7 * k); st.mark("key"); await st.wait(0.8)
	await st.move(Vector3(0.98, 1.24, -1.12), pic, 2.6); st.mark("peak"); await st.wait(1.6)

## Flash after flash. The microphones grow into the picture. Then you look at them, and see what they see.
func press() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); st.hide_hands = true; st.room.dim = 0.7; var mics := []; var grey := Mats.flat(Color(0.05, 0.05, 0.055), 0.6); var cols := [Color(0.65, 0.08, 0.06), Color(0.10, 0.22, 0.55), Color(0.05, 0.05, 0.05), Color(0.75, 0.55, 0.10), Color(0.08, 0.40, 0.20)]
	for i in 11:
		var o := st.D.node(); var foam := Chamber.tile("foam", cols[i % 5].lightened(0.1), 1.0, 2.0); st.D.ball(foam, 0.040, Vector3.ZERO, Vector3(1, 1, 1.35), o); st.D.cyl(grey, 0.016, 0.16, Vector3(0, 0, 0.12), Vector3(PI / 2, 0, 0), 0.013, o); st.D.cyl(Mats.flat(Color(0.3, 0.3, 0.31), 0.3, 0.8), 0.009, 1.6, Vector3(0, 0, 0.98), Vector3(PI / 2, 0, 0), 0.009, o); st.D.box(Mats.flat(cols[(i * 2 + 1) % 5], 0.5), Vector3(0.066, 0.050, 0.05), Vector3(0, 0, 0.085), Vector3.ZERO, o)
		var side := -1.0 if i % 2 else 1.0; var end := Vector3(side * (0.36 + 0.05 * (i % 3)), 0.72 + 0.135 * i, 1.42 - 0.06 * (i % 4)); var from := Vector3(side * 1.7, 0.9 + 0.12 * i, 0.15); mics.append([o, end + (from - end).normalized() * 1.8, end, 0.9 + 0.24 * i]); o.position = Vector3(0, -5, 0)
	st.every(func(t: float, _d: float) -> void: for m: Array in mics: var k := Stage.curve(clampf((st.T - m[3]) / 0.7, 0.0, 1.0), Stage.OUT); m[0].position = m[1].lerp(m[2], k) + Vector3(0, 0.006 * sin(t * 3.0 + m[3] * 9.0), 0); m[0].basis = Basis.looking_at(Vector3(0, 1.30, 1.95) - m[2]))
	var lit := [0.0]; var nxt := [0.3]; st.every(func(_t: float, d: float) -> void:
		nxt[0] -= d; lit[0] = maxf(0.0, lit[0] - d * 7.0)
		if nxt[0] < 0.0: nxt[0] = randf_range(0.10, 0.34); lit[0] = 1.0; st.light(0, Color(0.92, 0.96, 1.0), 0.0, Vector3(randf_range(-1.5, 1.2), randf_range(1.3, 2.0), randf_range(-0.3, 0.3)))
		st.room.light_fx[0].light_energy = 5.5 * lit[0])
	# what every lens sees
	var v: SubViewport = K._view(st, Vector2i(256, 256), Stage.look(Vector3(-0.45, 1.35, -0.2), Vector3(0, 1.15, 2.0)), 58.0, 0.5); var glass := K._glass(v, Color(1.5, 1.55, 1.6)); var disc := _disc(0.036); var wall := st.D.node(); wall.visible = false; var body := [Mats.flat(Color(0.04, 0.04, 0.045), 0.55), Mats.flat(Color(0.16, 0.16, 0.17), 0.4, 0.4)]; var chrome := Mats.flat(Color(0.55, 0.55, 0.56), 0.25, 0.9)
	for i in 40:
		var c := i % 8; var r := i / 8; var at := Vector3(-0.99 + c * 0.262 + 0.13 * (r % 2) + randf_range(-0.01, 0.01), 0.90 + r * 0.186 + randf_range(-0.01, 0.01), -0.60 - 0.035 * ((i * 3) % 4)); var o := st.D.node(); o.reparent(wall, false); o.position = at; o.basis = Basis.looking_at(at - Vector3(0.0, 1.38, 0.62)); var big := randf_range(1.66, 1.86); o.scale = Vector3.ONE * big
		st.D.box(body[i % 2], Vector3(0.150, 0.098, 0.05), Vector3(0, 0, -0.04), Vector3.ZERO, o); st.D.box(body[0], Vector3(0.055, 0.03, 0.045), Vector3(0, 0.062, -0.04), Vector3.ZERO, o); st.D.cyl(grey, 0.047, 0.075, Vector3(0, -0.004, 0.010), Vector3(PI / 2, 0, 0), 0.044, o); st.D.cyl(chrome, 0.0455, 0.006, Vector3(0, -0.004, 0.046), Vector3(PI / 2, 0, 0), 0.044, o); var g := st.D._mesh(disc, glass, Vector3(0, -0.004, 0.0505), Vector3.ZERO, o); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i % 3 == 0: st.D.ball(Mats.flat(Color(0.65, 0.50, 0.42), 0.7), 0.020, Vector3(0.082, -0.01, -0.03), Vector3(0.8, 2.0, 1.2), o)
	var crowd := []; for i in 6: var p := K._who(st, Person.one_of([7, 3, 5, 6, 10, 2][i]), Vector3(-0.95 + i * 0.40, 0, -1.02 + 0.12 * (i % 2)), 0.0, 0); p.pose("hold_up"); p.visible = false; crowd.append(p)
	st.move(Vector3(0.02, 1.50, 0.02), Vector3(0, 1.22, 2.0), 1.3); await st.wait(0.8); st.mark("reveal"); await st.wait(3.3); st.mark("key"); await st.wait(0.4); wall.visible = true; for p: Person in crowd: p.visible = true
	await st.move(Vector3(0.0, 1.36, 0.50), Vector3(-0.02, 1.27, -0.7), 1.5); st.move(Vector3(-0.02, 1.31, 0.12), Vector3(-0.03, 1.27, -0.7), 3.0, Stage.LIN); await st.wait(1.5); st.mark("peak"); await st.wait(1.5)
## A round glass, a little domed, with a picture on it
func _disc(r: float) -> ArrayMesh:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); const N := 28; const R := 5
	for j in R + 1: for i in N: var a := i * TAU / N; var k := j / float(R); var b := k * (0.72 + 0.28 * k * k); t.set_normal(Vector3(cos(a) * k * 0.6, sin(a) * k * 0.6, 1.0).normalized()); t.set_uv(Vector2(0.5 + 0.5 * cos(a) * b, 0.5 - 0.5 * sin(a) * b)); t.add_vertex(Vector3(cos(a) * r * k, sin(a) * r * k, 0.010 * (1.0 - k * k)))
	for j in R: for i in N: var a := j * N + i; var b := j * N + (i + 1) % N; for q: int in [a, b, a + N, b, b + N, a + N]: t.add_index(q)
	return t.commit()

## The door comes by lift, on a trolley. It has brought notes. Yours is standing behind you.
func grievance() -> void:
	K._drop(st); K._no_torch(st); K._lift(st, 0.0); var eye := Vector3(0.42, 1.52, -0.10); st.light(0, Color(1.0, 0.94, 0.84), 1.9, Vector3(-0.5, 2.2, -0.2)); var cart := st.D.node(Vector3(-2.80, 0, 0.80), PI / 2); var grey := Mats.flat(Color(0.22, 0.30, 0.42), 0.45, 0.5); var rub := Mats.flat(Color(0.04, 0.04, 0.04), 0.8); st.D.box(grey, Vector3(0.80, 0.035, 0.56), Vector3(0, 0.17, 0), Vector3.ZERO, cart); var wheels := []
	for x: float in [-0.33, 0.33]:
		st.D.cyl(grey, 0.013, 0.95, Vector3(x, 0.63, -0.25), Vector3(-0.12, 0, 0), -1.0, cart); for z: float in [-0.21, 0.21]: var w := st.D.node(); w.reparent(cart, false); w.position = Vector3(x, 0.066, z); st.D.cyl(rub, 0.062, 0.032, Vector3.ZERO, Vector3(0, 0, PI / 2), -1.0, w); st.D.box(grey, Vector3(0.05, 0.10, 0.02), Vector3(0, 0.055, 0), Vector3.ZERO, w); wheels.append(w)
	st.D.cyl(grey, 0.013, 0.68, Vector3(0, 1.10, -0.305), Vector3(0, 0, PI / 2), -1.0, cart); var W := K._door(st, Vector3.ZERO, 0.0, 0.76); W.reparent(cart, false); W.position = Vector3(0, 0.188, 0.02); W.rotation = Vector3(-0.09, 0, 0)
	var strap := Mats.flat(Color(0.75, 0.50, 0.08), 0.8)
	for y: float in [0.62, 1.22]: # round the leaf, not past it
		st.D.box(strap, Vector3(0.745, 0.032, 0.004), Vector3(-0.02, y, 0.128 - y * 0.09), Vector3(-0.09, 0, 0), cart)
		for x: float in [-0.392, 0.352]: st.D.box(strap, Vector3(0.004, 0.032, 0.17), Vector3(x, y, 0.044 - y * 0.09), Vector3(-0.09, 0, 0), cart)
	var F := st.D.node(); F.reparent(cart, false); F.position = Vector3(0.0, 0.90, 0.155); F.rotation = Vector3(-0.09, 0, 0.05); st.D.box(Mats.flat(Color(0.78, 0.62, 0.36), 0.9), Vector3(0.235, 0.315, 0.034), Vector3.ZERO, Vector3.ZERO, F); st.D.box(Mats.flat(Color(0.93, 0.91, 0.86), 0.9), Vector3(0.225, 0.300, 0.028), Vector3(0.006, 0.003, 0), Vector3.ZERO, F); var tabs := ["KNOCKING", "THE SIGN", "3 AM", "FEELINGS", "YOU"]; var tc := [Color("#c8553d"), Color("#d9a441"), Color("#5b8e7d"), Color("#4f6d9a"), Color("#8d5a8a")]
	for i in 5: st.D.box(Mats.flat(tc[i], 0.8), Vector3(0.062, 0.046, 0.003), Vector3(0.142, 0.118 - i * 0.058, 0.012 - i * 0.005), Vector3.ZERO, F); st.D.write(tabs[i], Vector3(0.144, 0.118 - i * 0.058, 0.0142 - i * 0.005), 0.0125, Color(0.97, 0.95, 0.90), 0, 1.0, F, "archivo")
	st.D.box(Mats.flat(Color(0.95, 0.94, 0.90), 0.9), Vector3(0.150, 0.075, 0.002), Vector3(-0.012, 0.055, 0.0185), Vector3.ZERO, F); st.D.write("GRIEVANCE", Vector3(-0.012, 0.064, 0.0202), 0.023, Color(0.10, 0.10, 0.12), 0, 1.0, F, "archivo"); st.D.write("door v. guard", Vector3(-0.012, 0.038, 0.0202), 0.024, Color(0.10, 0.15, 0.45), 0, 1.0, F, "reenie-beanie")
	var p := K._who(st, "auditor", Vector3(-3.32, 0, 0.80), PI / 2); p.pose("push"); await st.move(eye, Vector3(-2.2, 1.20, 0.80), 1.2); st.sfx("ding"); st.room.lift_force = 1.0; await st.wait(0.7)
	var end := Vector3(-0.98, 0, 0.52); var yaw := atan2(eye.x - end.x, eye.z - end.z); st.every(func(_t: float, _d: float) -> void: p.place(cart.position - Vector3(sin(cart.rotation.y), 0, cos(cart.rotation.y)) * 0.66, cart.rotation.y) if false else p.set_position(cart.position - Vector3(sin(cart.rotation.y), 0, cos(cart.rotation.y)) * 0.68); p.rotation.y = cart.rotation.y; wheels[3].rotation.y = 0.9 * sin(st.T * 9.0) * minf(1.0, cart.position.distance_to(end) * 4.0))
	st.mark("reveal"); await st.tw(2.6, func(k: float) -> void: cart.position = Vector3(-2.80, 0, 0.80).lerp(end, k); cart.rotation.y = lerp_angle(PI / 2, yaw, smoothstep(0.35, 1.0, k))); await st.wait(0.5)
	await st.move(eye + Vector3(-0.05, 0.02, -0.12), Vector3(0.02, 1.35, 2.0), 1.0); st.mark("key"); await st.wait(0.9); var f := F.global_position; var n := F.global_basis.z.normalized(); await st.move(f + n * 0.62 + Vector3(0.10, 0.08, 0), f + Vector3(0.03, 0.0, 0.0), 1.5); st.mark("peak"); await st.wait(1.4)

## They paper over the letterbox, and hang your photograph on it.
func employee() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); st.light(0, Color(1.0, 0.86, 0.62), 1.6, Vector3(0.2, 2.15, 0.7)); var z := 1.932; var A := K._who(st, "auditor", Vector3(0.10, 0, 1.44), 0.0); var you := K._who(st, "guard", Vector3(1.0, -6.0, 0), 0.0, 2)
	# the photograph is taken now, below the floor
	var lampy := st.D.lamp(Color(1.0, 0.96, 0.90), 1.6, Vector3(0.6, -4.2, 1.1), 4.0); lampy.shadow_enabled = false; you.express("smile", 0.75); you.look_at_point(Vector3(1.0, -4.42, 1.2)); st.D.box(Mats.flat(Color(0.30, 0.42, 0.50), 0.9), Vector3(3, 3, 0.05), Vector3(1.0, -5, -0.6)); var v: SubViewport = K._view(st, Vector2i(420, 520), Stage.look(Vector3(1.0, -4.42, 0.95), Vector3(1.0, -4.44, 0)), 38.0, 0.5); st.later(1.2, func() -> void: v.render_target_update_mode = SubViewport.UPDATE_DISABLED)
	var F := st.D.node(Vector3.ZERO); F.scale = Vector3.ONE * 0.74; var gold := Mats.flat(Color(0.72, 0.52, 0.18), 0.28, 0.9); st.D.box(Mats.flat(Color(0.90, 0.87, 0.78), 0.9), Vector3(0.30, 0.40, 0.008), Vector3(0, 0, 0.004), Vector3.ZERO, F); for q: Array in [[Vector3(0.335, 0.026, 0.024), Vector3(0, 0.205, 0.012)], [Vector3(0.335, 0.026, 0.024), Vector3(0, -0.205, 0.012)], [Vector3(0.026, 0.41, 0.024), Vector3(0.155, 0, 0.012)], [Vector3(0.026, 0.41, 0.024), Vector3(-0.155, 0, 0.012)]]: st.D.box(gold, q[0], q[1], Vector3.ZERO, F)
	K._quad(st, K._glass(v, Color(0.95, 0.92, 0.86)), Vector2(0.232, 0.287), Vector3(0, 0.038, 0.0085), Vector3.ZERO, F); st.D.write("EMPLOYEE\nOF THE MONTH", Vector3(0, -0.150, 0.0090), 0.026, Color(0.14, 0.10, 0.05), 0, 1.0, F, "archivo")
	var sheet := Mats.flat(Color(0.62, 0.52, 0.42), 0.95); var pa := st.D.box(Chamber.tile("paper", Color(0.70, 0.62, 0.50)), Vector3(0.46, 0.26, 0.002), Vector3(0.0, 0.752, z)); pa.visible = false; for q: Array in [[-0.21, 0.11, 0.7], [0.21, 0.11, -0.7], [-0.21, -0.11, -0.7], [0.21, -0.11, 0.7]]: var tp := st.D.box(Mats.flat(Color(0.86, 0.80, 0.60), 0.6), Vector3(0.09, 0.028, 0.001), Vector3(q[0], q[1], -0.002), Vector3(0, 0, q[2]), pa)
	A.crouch(true); F.visible = false; st.move(Vector3(-0.55, 1.42, 0.30), Vector3(0.05, 0.84, 1.9), 1.5); await st.wait(1.0); st.mark("reveal"); var d := A.act("reach_wall", Vector3(0.10, 0.78, z)); await st.wait(d); st.snd.one("paper", 0, 0.9, Vector3(0, 0.74, 1.9)); pa.visible = true; pa.scale = Vector3(0.1, 1, 1); pa.position.x = -0.2; await st.tw(0.6, func(k: float) -> void: pa.scale.x = 0.1 + 0.9 * k; pa.position.x = -0.2 * (1.0 - k)); st.snd.one("tape", -2); await st.wait(0.6)
	F.visible = true; F.position = Vector3(0.30, 0.95, 1.55); F.rotation = Vector3(0.2, PI - 0.5, 0.25); F.scale = Vector3.ONE * 0.74; d = A.act("reach_wall", Vector3(0.12, 0.86, z)); await st.tw(maxf(d, 0.4), func(k: float) -> void: F.position = Vector3(0.30, 0.95, 1.55).lerp(Vector3(0.0, 0.715, z - 0.003), k); F.rotation = Vector3(0.2 * (1.0 - k), PI - 0.5 * (1.0 - k), 0.25 - 0.18 * k)); st.snd.one("knock", -6, 1.4, Vector3(0, 0.8, 1.9)); await st.wait(0.7)
	st.mark("key"); await st.wait(0.4); A.crouch(false); A.walk_to(Vector3(1.30, 0, 1.30), 1.1, PI, "", 1.6); await st.wait(0.8); await st.move(Vector3(-0.12, 0.98, 1.16), Vector3(0, 0.74, 1.9), 2.0); await st.tw(0.35, func(k: float) -> void: F.rotation.z = 0.07 * (1.0 - k)); st.mark("peak"); await st.wait(1.6)

## Another coat. A badge that is not yours. You know the tune.
func pauline() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); st.hide_hands = true; var me := Vector3(-2.95, 1.60, 0.80); st.undo.append(func() -> void: st.room.lift_text = "")
	# you, in her coat
	var p := K._who(st, {"head": "a", "wear": "lab", "suit": "#8f4f74", "legs": "#1d222d"}, Vector3(me.x - 0.16, 0, me.z), PI / 2); var face := p.meshes.filter(func(m: MeshInstance3D) -> bool: return ["Head", "Hair", "Eye", "Lash", "Cornea", "Teeth", "Mouth", "Tongue"].any(func(n: String) -> bool: return m.name.begins_with(n))); for m: MeshInstance3D in face: m.visible = false
	p.visible = false; var B := st.D.node(); st.D.box(Mats.flat(Color(0.95, 0.94, 0.88), 0.35), Vector3(0.100, 0.038, 0.004), Vector3.ZERO, Vector3.ZERO, B); st.D.box(Mats.flat(Color(0.70, 0.16, 0.30), 0.4), Vector3(0.100, 0.008, 0.0045), Vector3(0, 0.0150, 0.0002), Vector3.ZERO, B); st.D.write("PAULINE", Vector3(0, -0.005, 0.0026), 0.0220, Color(0.10, 0.08, 0.12), 0, 1.0, B, "archivo")
	var clip := st.D.box(Mats.flat(Color(0.62, 0.61, 0.58), 0.3, 0.9), Vector3(0.034, 0.012, 0.0025), Vector3(0.064, 0, -0.0010), Vector3.ZERO, B)
	# where the breast of the coat is, on the left, when they stand straight
	var on := Vector3(0.088, 1.27, 0.10); for m in p.meshes: if m.name.begins_with("Wear"): var vs: PackedVector3Array = m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]; for v in vs: if absf(v.x - on.x) < 0.03 and absf(v.y - on.y) < 0.03: on.z = maxf(on.z, v.z)
	var q := {pin = false, k = 0.0}; st.every(func(_t: float, _d: float) -> void:
		if q.pin: return
		var at := p.bone_at("grip_r") + Vector3(0.020, 0.036, -0.030); var b := Basis.looking_at((at - st.base.origin).normalized()); B.global_transform = Transform3D(b, at - b.x * 0.066); B.visible = p.visible)
	await st.move(Vector3(-1.95, 1.56, 0.70), Vector3(-3.2, 1.35, 0.80), 1.2); st.sfx("cloth"); await st.move(me, me + Vector3(0.50, -0.42, 0.04), 1.3); p.visible = true; st.bob = 0.4; var l := st.D.lamp(Color(1.0, 0.88, 0.70), 0.7, me + Vector3(0.55, 0.35, 0.20), 1.8, true); l.light_specular = 0.1
	# the badge in your hand, and then on her coat
	p.pose("inspect"); p.hand_to("r", me + Vector3(0.36, -0.30, 0.06)); await st.wait(0.9); st.mark("reveal"); await st.wait(1.1)
	for m: MeshInstance3D in face: m.visible = true
	q.pin = true; clip.visible = false; B.reparent(p, false); B.position = on + Vector3(0, 0, 0.004); B.rotation = Vector3(-0.16, 0.12, 0.03); p.pin_to(B, "spine_03"); st.fov = -16.0; p.hand_to("r", Vector3(me.x + 0.05, 1.235, 0.735)); st.cut(Vector3(me.x + 0.44, 1.31, 0.66), Vector3(me.x - 0.05, 1.275, 0.745)); st.move(Vector3(me.x + 0.41, 1.30, 0.66), Vector3(me.x - 0.05, 1.27, 0.742), 2.4); st.snd.one("clink", -6, 1.6); await st.wait(0.5); p.hand_to("r", Vector3(me.x + 0.10, 1.14, 0.80)); await st.wait(0.45); st.mark("key"); await st.wait(1.0); p.hand_to("r", Vector3.INF); p.pose("")
	# what they see, whoever they are
	for m: MeshInstance3D in face: m.visible = true
	st.fov = -20.0; st.cut(Vector3(-0.72, 1.46, 0.74), Vector3(-2.9, 1.28, 0.80)); p.look_at_point(st.base.origin); p.express("smile", 0.7); st.move(Vector3(-0.98, 1.46, 0.76), Vector3(-2.9, 1.28, 0.80), 3.6); await st.wait(1.0); st.sfx("liftmove"); st.room.lift_force = 0.46; await st.wait(1.0); st.mark("peak"); await st.wait(0.9); st.room.lift_force = 0.0; await st.wait(1.3); st.room.lift_text = "-10"; await st.wait(1.2)

## A man in a rubber suit writes down what you say. In his visor the door is shut.
func confession() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); st.light(0, Color(0.95, 0.97, 1.0), 1.5, Vector3(0.1, 2.2, -0.2)); var p := K._who(st, {"head": "f", "wear": "lab", "suit": "#d9b21c", "legs": "#c9a316", "size": 1.03}, Vector3(-2.7, 0, 0.8), PI / 2); var rub := Mats.flat(Color(0.80, 0.63, 0.08), 0.38); var hood := st.D.node(); hood.reparent(p, false); hood.position = Vector3(0, p.crown() - 0.10, 0.040); var cape := st.D.node(); cape.reparent(p, false); cape.position = hood.position
	st.D.ball(rub, 0.165, Vector3(0, -0.01, -0.012), Vector3(0.98, 1.22, 1.04), hood); st.D.cyl(rub, 0.20, 0.16, Vector3(0, -0.20, -0.03), Vector3.ZERO, 0.15, cape); st.D.cyl(Mats.flat(Color(0.06, 0.06, 0.06), 0.5), 0.034, 0.05, Vector3(0, -0.118, 0.176), Vector3(PI / 2, 0, 0), 0.030, hood)
	var v: SubViewport = K._view(st, Vector2i(512, 384), Stage.look(Vector3(-0.35, 1.55, 0.25), Vector3(0.05, 1.10, 2.0)), 66.0, 0.55); var sh: Shader = load("res://shaders/scene_confession.gdshader")
	var vm := ShaderMaterial.new(); vm.shader = sh; vm.set_shader_parameter("view", v.get_texture()); vm.set_shader_parameter("cloud", load(Mats.TEX + "w_noise.webp")); var vis := st.D._mesh(_visor(0.182, 1.9, 0.150), vm, Vector3(0, 0.005, -0.004), Vector3.ZERO, hood); vis.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y: float in [-0.080, 0.090]: var fr := st.D._mesh(_visor(0.185, 1.98, 0.014), Mats.flat(Color(0.05, 0.05, 0.05), 0.5), Vector3(0, y, -0.004), Vector3.ZERO, hood)
	p.pin_to(hood, "head"); p.pin_to(cape, "spine_03"); var board := st.D.prop("clipboard2", Vector3.ZERO, 0.0, 1.0); p.hold(board, "l"); board.rotation += Vector3(0, 0, 0); var eye := Vector3(0.10, 1.56, -0.06); var end := Vector3(-0.66, 0, 0.36); var yaw := atan2(eye.x - end.x, eye.z - end.z)
	await st.move(eye, Vector3(-2.3, 1.45, 0.8), 1.2); st.sfx("ding"); for i in 4: st.snd.one("step_heavy", -2, 0.8, Vector3(-1.6, 0, 0.6), 0.3 + i * 0.55)
	p.walk_to(end, 1.0, yaw, "", 2.5); p.look_at_point(eye); st.move(eye, Vector3(-0.66, 1.52, 0.36), 2.4); await st.wait(1.5); st.mark("reveal"); await st.wait(1.1); p.pose("write"); st.snd.one("write", -2, 1.0, end + Vector3(0, 1.2, 0)); st.snd.one("write", -2, 0.95, end + Vector3(0, 1.2, 0), 0.8); p.look_at_point(end + Vector3(0.75, 1.12, -0.42)); await st.wait(1.7)
	p.stay = false; p.pose("clasped"); p.look_at_point(eye); st.mark("key"); st.move(Vector3(-0.25, 1.58, 0.15), Vector3(-0.66, 1.60, 0.36), 4.6)
	var fog := func(from: float, to: float) -> Callable: return func(k: float) -> void: vm.set_shader_parameter("mist", lerpf(from, to, k))
	await st.wait(1.1); await st.tw(1.05, fog.call(0.0, 0.55)); await st.tw(1.1, fog.call(0.55, 0.38)); await st.tw(1.05, fog.call(0.38, 0.95)); await st.tw(1.1, fog.call(0.95, 0.86)); st.mark("peak"); await st.wait(1.7)
## A piece of a tube, its middle looking to +z: r metres round, a radians wide, h high
func _visor(r: float, a: float, h: float) -> ArrayMesh:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); const N := 26
	for j in 2: for i in N + 1: var k := i / float(N); var w := (k - 0.5) * a; t.set_normal(Vector3(sin(w), 0, cos(w))); t.set_uv(Vector2(k, 1.0 - j)); t.add_vertex(Vector3(sin(w) * r, (j - 0.5) * h, cos(w) * r))
	for i in N: for q: int in [i, i + N + 1, i + 1, i + 1, i + N + 1, i + N + 2]: t.add_index(q)
	return t.commit()
