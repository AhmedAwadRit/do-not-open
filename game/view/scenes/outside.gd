extends RefCounted
## Outside the Room: endings that know there is somebody on this side of the glass.
var st: Stage
const K := preload("res://view/scenes/shift.gd") ## the helpers are there

## The guard you have been looking at gets up, takes the coat and goes home.
func instincts() -> void:
	K._drop(st); K._no_torch(st); K._lift(st, 0.0); st.hide_hands = true; var c: Vector2 = st.room.k.chair; var p := K._who(st, "guard", Vector3(c.x, 0, c.y - 0.44), PI); p.sit(true, true); var eye := Vector3(1.05, 1.62, 1.25); st.light(0, Color(1.0, 0.88, 0.70), 1.1, Vector3(0.2, 2.2, 0.2))
	st.cut(eye, Vector3(-0.35, 0.98, -0.75)); await st.wait(1.0); st.mark("reveal"); p.look_at_point(st.LIFT); await st.wait(0.7); p.sit(false); st.sfx("chair"); st.room.chair_vel = Vector2(0.45, 1.05); st.tw(1.2, func(k: float) -> void: p.position.z = c.y - 0.44 + 0.27 * k); await st.wait(1.6) # the chair rolls back and they with it, or they would stand up into the desk
	var hook := st.pos("coat"); p.walk_along([Vector3(-0.60, 0, -0.62), Vector3(-1.34, 0, -0.70), Vector3(-1.62, 0, -1.02)], 1.25, -PI / 2); st.move(eye + Vector3(-0.05, 0, 0), Vector3(-1.1, 1.05, -0.5), 2.4); await st.wait(2.4); var d := p.act("reach_wall", hook + Vector3(0.05, -0.05, 0.05)); await st.wait(d); st.room.k.coat_off = true; st.undo.append(func() -> void: st.room.k.coat_off = false); st.sfx("coat"); var co := st.D.part("coat", Vector3.ZERO); st.every(func(_t: float, _d: float) -> void: var fw := Vector3(sin(p.rotation.y), 0, cos(p.rotation.y)); var ri := Vector3(-fw.z, 0, fw.x); p.hand_to("r", p.position + fw * 0.34 + ri * 0.20 + Vector3(0, 1.22, 0)); co.visible = p.visible; co.transform = Transform3D(Basis(Vector3.UP, p.rotation.y + PI / 2) * Basis(Vector3.RIGHT, 0.05 * sin(st.T * 5.0)), p.bone_at("grip_r") + Vector3(0, 0.02, 0))); await st.wait(0.5)
	st.room.lift_force = 1.0; st.sfx("ding"); p.pose(""); p.look_at_point(Vector3.INF); p.walk_along([Vector3(-1.35, 0, 0.1), Vector3(-1.75, 0, 0.72), Vector3(-2.95, 0, 0.8)], 1.3, PI / 2); await st.wait(2.7); st.mark("key"); st.room.lift_force = 0.0; await st.wait(0.9); p.visible = false; await st.move(eye + Vector3(-0.35, -0.12, -0.35), Vector3(st.room.k.chair.x, 0.62, st.room.k.chair.y), 2.2); st.mark("peak"); await st.wait(1.5)

## A visitor comes out of the lift, turns round, and there you are.
func statue() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); st.hide_hands = true; var at := Vector3(0.05, 0, 0.42); var yaw := -PI / 2 - 0.12; var eye := Vector3(0.05, 1.62, 0.42) # one blink, and then exactly nothing: a rest of 1e-16 keeps the black corners of the lids in the picture
	await st.move(eye, Vector3(-2.2, 1.42, 0.78), 1.0); st.mark("reveal"); st.tw(0.36, func(k: float) -> void: st.fx("lids", sin(k * PI) if k < 1.0 else 0.0), Stage.LIN); await st.wait(0.35)
	var p := K._who(st, "guard", at, yaw); p.pose("offer_l"); p.tick(0.6); p.tick(0.6); p.hand_to("l", at + Vector3(-0.17, 1.22, 0.60)); var dust := [0.46]; K._dusty(p, dust, st, Color(0.40, 0.38, 0.34)); p.visible = false; var co := st.D.node(); var cl := st.D.part("coat", Vector3.ZERO); cl.reparent(co, false); cl.transform = Transform3D(); co.visible = false;
	# spring comes through the boards
	var sun := SpotLight3D.new(); sun.light_color = Color(1.0, 0.93, 0.70); sun.spot_range = 7.0; sun.spot_angle = 24.0; sun.light_energy = 0.0; sun.shadow_enabled = true; sun.light_volumetric_fog_energy = 2.5; st.D.add_child(sun); sun.position = Vector3(1.25, 2.45, 1.70); sun.look_at(Vector3(-0.15, 0.95, 0.38)); var fill := st.D.lamp(Color(0.86, 0.95, 0.80), 0.0, Vector3(-1.2, 1.9, -0.4), 4.5)
	st.move(Vector3(-1.62, 1.56, 0.70), Vector3(-3.2, 1.45, 0.80), 1.3); await st.wait(0.85); p.visible = true; p.freeze(); st.room.dim = 0.5; st.tw(0.7, func(k: float) -> void: sun.light_energy = 13.0 * k; fill.light_energy = 1.0 * k);
	var arm := p.bone_at("hand_l"); co.visible = true; co.position = arm + Vector3(0, 0.0, 0); co.rotation.y = -PI / 2; await st.wait(0.35)
	var brass := Mats.flat(Color(0.74, 0.55, 0.22), 0.45, 0.8); var S := st.D.node(Vector3(-0.80, 0.42, 0.66), yaw - 0.15); S.rotation.x = -0.5; st.D.box(brass, Vector3(0.40, 0.155, 0.008), Vector3.ZERO, Vector3.ZERO, S); st.D.write("GUARD, 1987", Vector3(0, 0.028, 0.0055), 0.042, Color(0.10, 0.07, 0.02), 0, 1.0, S, "archivo"); st.D.write("MIXED MEDIA", Vector3(0, -0.030, 0.0055), 0.026, Color(0.10, 0.07, 0.02), 0, 1.0, S, "archivo"); var post := Mats.flat(Color(0.05, 0.045, 0.04), 0.7); st.D.cyl(post, 0.010, 0.40, Vector3(-0.79, 0.20, 0.66)); st.D.cyl(post, 0.10, 0.014, Vector3(-0.79, 0.007, 0.66))
	await st.move(Vector3(-1.72, 1.52, 0.30), Vector3(0.0, 1.18, 0.42), 1.9); st.mark("key"); await st.wait(1.3); await st.move(Vector3(-1.36, 0.86, 0.50), Vector3(-0.72, 0.46, 0.63), 2.4); st.mark("peak"); await st.wait(1.5)

## It has gone past your chair. It has reached the glass.
func lookedaway() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; var c := st.load_set("dark"); st.washed = Color.BLACK; st.room.dim = 0.0; st.room.door_angle = 1.5; st.room.bolts = 1.0; st.spot_k = 1.0; st.cut(Vector3(-0.10, 1.34, -1.12), Vector3(0.02, 0.70, 1.6)); var L := SpotLight3D.new(); L.light_color = Color(0.55, 0.78, 0.95); L.light_energy = 14.0; L.spot_range = 9.0; L.spot_angle = 26.0; L.shadow_enabled = true; st.D.add_child(L); L.position = Vector3(0.15, 2.0, 4.6); L.look_at(Vector3(0.0, 0.0, 0.2)); st.light(1, Color(0.40, 0.55, 0.70), 0.25, Vector3(0.0, 2.2, -0.6))
	var wet := Mats.flat(Color(0.16, 0.22, 0.26, 0.80), 0.03); wet.emission_enabled = true; wet.emission = Color(0.20, 0.36, 0.46); wet.emission_energy_multiplier = 0.55; wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; wet.metallic_specular = 1.0; var steps := []
	for i in 9: var z := 1.40 - i * 0.24; steps.append(_foot(wet, Vector3((0.11 if i % 2 else -0.11) - 0.05 - 0.40 * smoothstep(1.3, 0.1, z), 0.026 if z > 0.0 and z < 1.12 else 0.014, z), i % 2 == 1)); steps[i].visible = i < 2
	st.wash(Color.BLACK, 0.0, 0.8); await st.wait(0.7); st.mark("reveal"); await st.wait(1.0) # you look round again
	for i in range(2, 9): steps[i].visible = true; st.snd.one("step_wet", -2, 0.85 + 0.03 * (i % 3), steps[i].position); st.move(Vector3(-0.10, 1.34, -1.12), steps[i].position + Vector3(0, 0.25, 0.25), 0.55, Stage.OUT); await st.wait(0.62 if i < 7 else 0.8)
	var glass := [_print("foot"), _print("hand")]; var on := []; st.mark("key"); await st.move(Vector3(-0.10, 1.30, -1.14), Vector3(-0.04, 0.95, 0.4), 0.9)
	for i in 3:
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = glass[1 if i == 2 else 0]; m.albedo_color = Color(0.62, 0.76, 0.84, 0.0); m.no_depth_test = true; m.render_priority = 5; m.cull_mode = BaseMaterial3D.CULL_DISABLED; var q := K._quad(st, m, Vector2(0.088, 0.088) if i < 2 else Vector2(0.150, 0.150), Vector3.ZERO);
		if i == 0: m.uv1_scale.x = -1.0; m.uv1_offset.x = 1.0
		on.append([q, m, [Vector3(-0.150, -0.060, -0.20), Vector3(-0.065, -0.035, -0.20), Vector3(0.062, 0.006, -0.17)][i], [0.12, -0.06, -0.12][i]])
	st.every(func(_t: float, _d: float) -> void: for o: Array in on: o[0].global_transform = st.base * Transform3D(Basis(Vector3.BACK, o[3]), o[2]); o[1].albedo_color.a = move_toward(o[1].albedo_color.a, 0.05, _d * 0.45) if st.done else o[1].albedo_color.a)
	for i in 3:
		await st.wait([0.4, 0.9, 1.2][i]); on[i][1].albedo_color.a = 0.34 if i < 2 else 0.52
		if i == 2: st.shake = 0.5
	st.mark("peak"); await st.wait(2.0)
func _foot(m: Material, at: Vector3, right: bool) -> Node3D:
	var f := st.D.node(at, PI); var k := 1.0 if right else -1.0; f.rotation.y = PI - k * 0.10; k = -k
	for q: Array in [[0.0, -0.085, 0.040, 0.050], [0.006 * k, 0.045, 0.050, 0.062], [0.016 * k, -0.02, 0.026, 0.07]]: st.D.ball(m, 1.0, Vector3(q[0], 0, -q[1]), Vector3(q[2], 0.004, q[3]), f)
	for j in 5: st.D.ball(m, 1.0, Vector3((-0.040 + j * 0.020) * k, 0, -0.128 + 0.010 * absf(j - 1.0)), Vector3(0.013 - 0.0015 * j, 0.004, 0.015 - 0.0015 * j), f)
	return f
## A wet print of a hand or a foot, as it looks from the other side of the glass
func _print(what: String) -> ImageTexture:
	const S := 256; var im := Image.create(S, S, false, Image.FORMAT_RGBA8); var n := FastNoiseLite.new(); n.seed = what.hash(); n.frequency = 0.035; var fine := FastNoiseLite.new(); fine.frequency = 0.16; var caps := [] # from, to, radius
	if what == "hand": caps = [[Vector2(-0.06, 0.20), Vector2(0.08, 0.20), 0.150], [Vector2(-0.10, 0.08), Vector2(0.12, 0.08), 0.095], [Vector2(-0.13, -0.10), Vector2(-0.17, -0.27), 0.045], [Vector2(-0.045, -0.14), Vector2(-0.055, -0.38), 0.047], [Vector2(0.045, -0.13), Vector2(0.06, -0.35), 0.046], [Vector2(0.125, -0.08), Vector2(0.165, -0.25), 0.040], [Vector2(-0.20, 0.14), Vector2(-0.36, -0.02), 0.050]]
	else: caps = [[Vector2(0, 0.30), Vector2(0, 0.31), 0.105], [Vector2(0.055, 0.05), Vector2(0.05, 0.25), 0.055], [Vector2(-0.03, -0.10), Vector2(0.06, -0.08), 0.110], [Vector2(-0.12, -0.27), Vector2(-0.12, -0.29), 0.050], [Vector2(-0.04, -0.31), Vector2(-0.04, -0.32), 0.034], [Vector2(0.03, -0.30), Vector2(0.03, -0.31), 0.031], [Vector2(0.09, -0.27), Vector2(0.09, -0.28), 0.028], [Vector2(0.14, -0.22), Vector2(0.14, -0.23), 0.025]]
	for y in S: for x in S:
		var p := Vector2(x + 0.5, y + 0.5) / S - Vector2(0.5, 0.5); p += Vector2(n.get_noise_2d(x, y), n.get_noise_2d(x + 500, y)) * 0.018; var d := 9.0
		for c: Array in caps: var ab: Vector2 = c[1] - c[0]; var h := clampf((p - c[0]).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0); d = minf(d, (p - c[0] - ab * h).length() - float(c[2]))
		if what == "hand": for r: Array in [[-0.07, 0.36, 0.30], [0.09, 0.34, 0.22]]: if p.y > r[1] - 0.05: d = minf(d, maxf(absf(p.x - r[0] - 0.01 * n.get_noise_2d(y * 2.0, 0)) - 0.009, p.y - 0.48))
		var a := smoothstep(0.010, -0.006, d); var rim := smoothstep(-0.030, -0.004, d); var g := 0.50 + 0.32 * rim + 0.30 * fine.get_noise_2d(x, y) + 0.45 * n.get_noise_2d(x * 0.7 + 90, y * 0.7); im.set_pixel(x, y, Color(1, 1, 1, clampf(a * g, 0.0, 1.0)))
	return ImageTexture.create_from_image(im)

## Human Resources. The chair goes, and then there is the matter of the lanyard.
func donotquit() -> void:
	K._drop(st); K._no_torch(st); K._lift(st); st.hide_hands = true; st.light(0, Color(1.0, 0.94, 0.84), 1.6, Vector3(0.2, 2.2, -0.1)); st.light(1, Color(1.0, 0.92, 0.82), 0.5, Vector3(0.95, 1.95, -0.65)); st.room.n.chair.visible = false; st.undo.append(func() -> void: st.room.n.chair.visible = true); var eye := Vector3(0.72, 1.56, -0.72)
	var path := [Vector3(0.80, 0, 0.72), Vector3(0.05, 0, 0.62), Vector3(-1.0, 0, 0.72), Vector3(-2.75, 0, 0.80)]; var ch := st.D.part("chair", path[0], PI / 2); ch.visible = true; var p := K._who(st, "auditor", Vector3(1.38, 0, 0.80), -PI / 2); p.pose("push"); var h := K._who(st, "inspector", Vector3(-0.42, 0, 1.42), PI); h.look_at_point(eye)
	var cu := Curve3D.new(); for i in 4: var t: Vector3 = (path[mini(i + 1, 3)] - path[maxi(i - 1, 0)]) * 0.22; cu.add_point(path[i], -t, t)
	var q := [0.0]; st.every(func(_t: float, _d: float) -> void: var L := cu.get_baked_length(); var s: float = q[0] * (L + 0.1); var a := cu.sample_baked(s); var b := cu.sample_baked(minf(s + 0.12, L)); var w := cu.sample_baked(maxf(0.0, s - 0.62)); var dir := (b - a) if (b - a).length() > 0.02 else Vector3(-1, 0, 0.2); dir = dir.normalized(); ch.position = a; ch.rotation.y = lerp_angle(ch.rotation.y, atan2(dir.x, dir.z) + PI, 0.08); var back := a - dir * 0.60 if s < 0.62 else w; p.position = p.position.lerp(back, 0.25); p.rotation.y = lerp_angle(p.rotation.y, atan2(a.x - p.position.x, a.z - p.position.z), 0.2))
	await st.move(eye, Vector3(0.62, 0.95, 0.95), 1.2); st.mark("reveal"); await st.wait(0.35); st.mark("key"); st.tw(3.4, func(k: float) -> void: q[0] = k, Stage.IO); await st.wait(0.5); st.move(eye + Vector3(-0.02, 0, 0), Vector3(-1.5, 0.95, 0.85), 2.3); await st.wait(2.7)
	st.room.lift_force = 0.0; h.walk_to(Vector3(0.12, 0, 0.18), 1.2, atan2(eye.x - 0.12, eye.z - 0.18), "", 1.5); await st.move(eye + Vector3(0.02, 0.02, 0), Vector3(0.12, 1.44, 0.20), 1.4); p.visible = false; ch.visible = false; await st.wait(0.3)
	h.act("offer"); await st.wait(0.8); h.express("purse", 0.6); var hand := h.bone_at("grip_r"); K._zoom(st, -14.0, 1.5); await st.move(eye + Vector3(0.0, -0.10, -0.02), hand.lerp(Vector3(0.12, 1.36, 0.18), 0.40), 1.5); st.mark("peak"); await st.wait(1.6)

## The surfaces go off, one kind after another.
func cheater() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; var was := []; for mi: MeshInstance3D in st.room.find_children("*", "MeshInstance3D", true, false): was.append([mi, mi.material_override, mi.visible])
	st.undo.append(func() -> void: for w: Array in was: if is_instance_valid(w[0]): w[0].material_override = w[1]; w[0].visible = w[2])
	var grid := StandardMaterial3D.new(); grid.albedo_texture = load(Mats.TEX + "p_grid.webp"); grid.albedo_color = Color(1.0, 1.0, 1.0); grid.uv1_triplanar = true; grid.uv1_world_triplanar = true; grid.uv1_scale = Vector3.ONE * 2.0; grid.roughness = 0.9; grid.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; var flat: StandardMaterial3D = grid.duplicate(); flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; flat.albedo_color = Color(0.95, 0.98, 1.0)
	st.move(Vector3(0.55, 1.58, -0.55), Vector3(-0.10, 1.20, 2.0), 1.3); await st.wait(1.1); st.mark("reveal"); await st.wait(0.3); st.mark("key"); await st.wait(1.0)
	st.fx("mono", 1.0); await st.wait(1.0); for w: Array in was: w[0].material_override = grid
	st.room.dim = 1.0; st.light(0, Color.WHITE, 7.0, Vector3(0.7, 2.2, -0.4)); st.light(1, Color(0.8, 0.9, 1.0), 3.0, Vector3(-1.4, 1.6, -0.6)); await st.wait(1.0); st.fx("mono", 0.0); for w: Array in was: w[0].material_override = flat
	await st.wait(1.0); st.room.light_fx[0].light_energy = 9.0; st.room.light_fx[1].light_energy = 5.0; var front := st.D.lamp(Color(1.0, 0.98, 0.94), 1.8, Vector3(0.45, 2.0, 0.35), 3.2); for n: String in ["shell", "papers", "south", "west", "east", "bulb", "north", "cabinet", "vending"]: var a: Node3D = st.room.get_node_or_null("A_" + n); if a: a.visible = false; st.undo.append(func() -> void: a.visible = true)
	var boxy := StandardMaterial3D.new(); boxy.albedo_texture = grid.albedo_texture; boxy.uv1_triplanar = true; boxy.uv1_world_triplanar = true; boxy.uv1_scale = Vector3.ONE * 2.0; boxy.albedo_color = Color(1.0, 1.0, 1.0); for q: Array in [[Vector3(1.15, 2.1, 0.30), Vector3(0, 1.05, 2.0)], [Vector3(0.6, 1.9, 0.45), Vector3(-1.68, 0.95, 1.72)], [Vector3(0.7, 1.8, 1.0), Vector3(1.85, 0.9, 0.55)], [Vector3(0.9, 1.7, 0.4), Vector3(-1.75, 0.85, -1.75)], [Vector3(0.36, 0.5, 0.36), Vector3(1.8, 0.25, 1.62)]]: st.D.box(boxy, q[0], q[1])
	st.room.get_node("A_door").visible = false; var dr: Node3D = st.room.get_node("A_door"); st.undo.append(func() -> void: dr.visible = true); for i in 6: for j in 5: if not ((i == 0 and j > 2) or (i == 5 and j < 2) or (i == 4 and j == 4)): st.D.box(boxy, Vector3(0.98, 0.08, 0.98), Vector3(-2.5 + i, -0.045, -2.0 + j))
	# it was behind the door all the time: it is there in the same picture in which the door is not
	var note := st.note("You weren't supposed\nto come round the back.\nHello, though.", 0.46, 0.25, Vector3(0.04, 1.36, 1.846), PI, 0.046, Color(0.50, 0.43, 0.14), Color(0.02, 0.05, 0.18), "covered"); note.rotation.z = 0.05
	await st.wait(0.8); await st.move(Vector3(0.0, 1.41, 1.22), Vector3(0.037, 1.36, 1.85), 2.4); st.mark("peak"); await st.wait(1.7)

## The chair behind the door still turns. The time you needed hangs on it.
const LABEL := Transform3D(Vector3(0.999, -0.040, 0), Vector3(0.040, 0.999, 0), Vector3(0, 0, 1), Vector3(0.031, 0.866, 0.3245)) ## where the maker's label is on the back of the chair
func coat() -> void:
	K._drop(st); K._no_torch(st); var c := st.load_set("record"); var ch: Node3D = null; for o in c.get_children(): if o is Node3D and o.position.distance_to(Vector3(0.55, 0, -3.35)) < 0.02 and o.get_child_count() > 0: ch = o; break
	for o in c.get_children(): if o is Node3D and o != ch and Vector2(o.position.x - 0.55, o.position.z + 3.35).length() < 0.05: o.visible = false
	var at := Vector3(-0.55, 0, 5.45); var spin := [9.0]; var steel := Mats.flat(Color(0.80, 0.80, 0.78), 0.18, 1.0); var W := st.D.node(); st.D.cyl(steel, 0.058, 0.018, Vector3.ZERO, Vector3(PI / 2, 0, 0), -1.0, W); st.D.cyl(Mats.flat(Color(0.95, 0.94, 0.90), 0.3), 0.050, 0.0195, Vector3(0, 0, 0.0004), Vector3(PI / 2, 0, 0), -1.0, W); st.D.cyl(steel, 0.008, 0.022, Vector3(0, 0.068, 0), Vector3.ZERO, -1.0, W); var ring := TorusMesh.new(); ring.inner_radius = 0.012; ring.outer_radius = 0.016; st.D._mesh(ring, steel, Vector3(0, 0.090, 0), Vector3(PI / 2, 0, 0), W)
	st.D.cyl(Mats.flat(Color(0.65, 0.05, 0.05), 0.8), 0.0035, 0.20, Vector3(0, 0.200, -0.004), Vector3.ZERO, -1.0, W); for i in 12: var a := i * TAU / 12.0; st.D.box(Mats.flat(Color(0.05, 0.05, 0.05), 0.6), Vector3(0.0022, 0.008, 0.0004), Vector3(sin(a) * 0.043, cos(a) * 0.043, 0.0104), Vector3(0, 0, -a), W)
	var sec := clampi(int(st.g.state.real), 1, 59); st.D.write("0:%02d" % sec, Vector3(0, -0.016, 0.0106), 0.024, Color(0.70, 0.05, 0.05), 0, 1.0, W, "archivo"); var hd := st.D.box(Mats.flat(Color(0.06, 0.06, 0.06), 0.5), Vector3(0.0025, 0.036, 0.0006), Vector3(0, 0.016, 0.0110), Vector3.ZERO, W); hd.rotation.z = -TAU * sec / 60.0; hd.position = Vector3(sin(TAU * sec / 60.0) * 0.016, cos(TAU * sec / 60.0) * 0.016, 0.0112)
	if ch: var lb := st.D.node(); lb.reparent(ch, false); lb.transform = LABEL; st.D.box(Mats.flat(Color(0.74, 0.68, 0.52), 0.8), Vector3(0.132, 0.056, 0.0012), Vector3.ZERO, Vector3.ZERO, lb); st.D.write("PROPERTY OF THE COMPANY", Vector3(0, 0.0145, 0.0009), 0.0088, Color(0.08, 0.07, 0.06), 0, 1.0, lb, "gothicb"); st.D.write("CHAIR, GUARD'S, ONE.\nDO NOT SPIN.", Vector3(0, -0.0075, 0.0009), 0.0105, Color(0.08, 0.07, 0.06), 0, 1.0, lb, "typed")
	st.every(func(_t: float, d: float) -> void:
		spin[0] = maxf(0.0, spin[0] - d * 1.25); if ch: ch.rotation.y += spin[0] * d; var b := Basis(Vector3.UP, (ch.rotation.y if ch else 0.0) + PI); W.global_transform = Transform3D(b * Basis(Vector3.RIGHT, 0.10 * spin[0] / 9.0), at + b * Vector3(0.0, 0.70, 0.335)))
	st.move(Vector3(-0.15, 1.58, 0.30), st.DOOR, 1.0); st.sfx("creak"); st.swing(1.95, 1.9); await st.wait(1.5); st.mark("reveal"); await st.wait(0.6); st.mark("key"); await st.move(Vector3(0.05, 1.50, 2.7), at + Vector3(0, 0.75, 0), 2.1); await st.move(Vector3(-0.22, 1.32, 4.15), at + Vector3(0, 0.72, 0), 1.5)
	await st.wait(1.0); while spin[0] > 0.02: await st.wait(0.1)
	var b := W.global_basis; await st.move(W.global_position + b.z * 0.36 + Vector3(0, 0.07, 0), W.global_position + Vector3(0, 0.01, 0), 1.6); st.mark("peak"); await st.wait(1.4)

## It is ajar already. It has put out your cup.
func habit() -> void:
	K._drop(st); K._no_torch(st); st.hide_hands = true; st.load_set("light"); st.room.bolts = 1.0; st.room.door_angle = 0.16; st.spot_k = 0.5; st.light(0, Color(1.0, 0.92, 0.82), 0.7, Vector3(0.6, 2.0, 0.2)); var at := Vector3(-0.50, 0.004, 1.30); var from := Vector3(-0.40, 0.004, 1.78); var C := st.D.node(from)
	var sa := st.D.prop("saucer", from, 0.0, 1.15); sa.reparent(C); var cup := st.D.item("mug_tea", from + Vector3(0, 0.018, 0), 0.0, 1.15); cup.reparent(C); var tag := st.D.node(from + Vector3(-0.022, 0.070, -0.050), PI + 0.42); st.D.box(Mats.flat(Color(0.95, 0.93, 0.86), 0.9), Vector3(0.062, 0.030, 0.001), Vector3.ZERO, Vector3.ZERO, tag); st.D.write("YOU", Vector3(0, 0, 0.0008), 0.022, Color(0.60, 0.06, 0.12), 0, 1.0, tag, "reenie-beanie"); tag.reparent(C)
	await st.move(Vector3(-0.95, 1.50, 0.42), Vector3(-0.38, 0.75, 2.0), 1.3); st.mark("reveal"); st.move(Vector3(-0.92, 0.82, 0.50), Vector3(-0.44, 0.25, 1.75), 2.2); await st.wait(1.2)
	st.tw(0.8, func(k: float) -> void: st.room.door_angle = 0.16 + 0.10 * k; st.spot_k = 0.5 + 0.3 * k); await st.tw(0.75, func(k: float) -> void: C.position = from.lerp(at, k); cup.rotation.z = 0.05 * sin(k * PI * 3.0) * (1.0 - k), Stage.OUT); Place.new(st.D).steam(at + Vector3(0, 0.12, 0), 1.3)
	st.mark("key"); await st.wait(1.7); await st.move(Vector3(-0.74, 0.26, 0.84), at + Vector3(0.05, 0.12, 0), 2.0); st.mark("peak"); await st.wait(1.6)

## You go in, sit down, look at the lift, and write it. One picture, from the threshold to the last letter.
func nothingleft() -> void:
	K._drop(st); K._no_torch(st); K._lift(st, 0.0); st.hide_hands = true; st.room.bolts = 1.0; st.room.door_angle = 0.14; st.spot_k = 0.3; var c := st.load_set("final"); var w := func(p: Vector3) -> Vector3: return c.global_transform * p
	var sg := Transform3D(Basis(Vector3.UP, 0.42), Vector3(-0.80, 1.30, -2.66)); var S: Transform3D = c.global_transform * sg; for o in c.get_children(): if o is Node3D and String(o.name).contains("brush"): o.visible = false
	var brush := st.D.prop("brush", Vector3.ZERO, 0.0, 1.0, null, Color("#c4181c")); var lie := Transform3D(Basis(Vector3.UP, 1.30), w.call(Vector3(-0.42, 0.250, -2.17))); brush.global_transform = lie; for o in c.get_children(): if o is Node3D and (o.position as Vector3).distance_to(Vector3(-0.42, 0.250, -2.15)) < 0.01: o.visible = false # its handle towards whoever sits there
	await st.move(Vector3(-0.05, 1.60, 0.35), Vector3(0.0, 1.30, 2.0), 1.2); st.sfx("creak"); st.swing(1.95, 2.4); await st.wait(1.0); st.mark("reveal"); await st.move(Vector3(0.0, 1.60, 2.10), Vector3(0.10, 1.25, 5.2), 2.0); for i in 3: st.snd.one("step_wood", -6, 1.0, Vector3(0, 0, 3), i * 0.6)
	st.room.k.mirror_shift = 30.0; st.undo.append(func() -> void: st.room.k.erase("mirror_shift")) # your body is only for the mirrors, and there is none in here: it would sit inside the chair
	await st.move(Vector3(-0.05, 1.60, 3.85), Vector3(0.35, 1.15, 5.4), 1.9); await st.move(Vector3(-0.08, 1.20, 4.36), Vector3(-1.9, 1.15, 0.9), 2.2); st.sfx("chair"); st.snd.one("creak", -12, 1.2); await st.wait(1.2) # there is the lift, and nobody in it yet
	var eye: Vector3 = S * Vector3(0.05, 0.02, 0.62); var P := _letters("DO NOT OPEN", 0.0545, 0.110); var pts: PackedVector3Array = P[0]
	var wet := ShaderMaterial.new(); wet.shader = load("res://shaders/scene_nothingleft.gdshader"); var o := MeshInstance3D.new(); o.mesh = _strokes(P); o.material_override = wet; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.D.add_child(o); o.global_transform = S * Transform3D(Basis(), Vector3(0, 0, 0.0066))
	var hand: Dictionary = K._fist(st, brush, Vector3(0, 0.006, -0.085), Vector3(0, 0, 1), Vector3(0.5, 0.8, -0.2), 0.011); hand.on = 0.0; st.later(0.75, func() -> void: st.tw(0.65, func(k: float) -> void: hand.on = k)); await st.move(Vector3(0.21, 0.78, 4.03), w.call(Vector3(-0.40, 0.25, -2.17)), 1.4); st.snd.one("cloth", -10); await st.wait(0.12) # an arm is half a metre long: you bend down to it
	var pose := func(p: Vector3, lift: float) -> Transform3D: var n := S.basis.z; var d := (-n * 0.80 + S.basis.x * -0.30 + Vector3(0, 0.45, 0)).normalized(); var b := Basis.looking_at(-d, Vector3.UP); return Transform3D(b, S * p + n * (0.012 + 0.035 * lift) - b * Vector3(0, 0, 0.078)) # the hairs are at +z of the brush
	var to: Transform3D = pose.call(pts[0], 1.0); var near_ := st.base.affine_inverse() * lie; var there := Stage.look(eye, S * Vector3(0.0, -0.01, 0)).affine_inverse() * to; st.move(eye, S * Vector3(0.0, -0.01, 0), 1.5); await st.tw(1.5, func(k: float) -> void: brush.global_transform = st.base * near_.interpolate_with(there, k)); st.mark("key") # it stays within reach of your eyes on the way
	var n := pts.size(); var ups: Array = P[1]
	var paint := func(k: float) -> void:
		var i := mini(int(k * n), n - 1); wet.set_shader_parameter("k", float(i) / n); var near := 99
		for u: int in ups: near = mini(near, absi(u - i))
		var t: Transform3D = pose.call(pts[i], clampf(1.0 - near / 5.0, 0.0, 1.0)); brush.global_transform = brush.global_transform.interpolate_with(t, 0.45)
	await st.tw(8.0, paint, Stage.LIN)
	wet.set_shader_parameter("k", 1.0); st.tw(3.4, func(k: float) -> void: wet.set_shader_parameter("run", k), Stage.OUT); var from := brush.global_transform; st.tw(1.0, func(k: float) -> void: brush.global_transform = from.interpolate_with(Transform3D(from.basis, from.origin + S.basis.z * 0.15 + Vector3(0, -0.35, 0)), k); hand.on = 1.0 - smoothstep(0.6, 1.0, k)); await st.move(S * Vector3(0.0, 0.01, 0.50), S * Vector3(0, 0, 0), 1.3); st.mark("peak"); await st.wait(1.6)
## The strokes of a line of capitals, as points for a brush. Returns [points, where a stroke begins]
func _letters(text: String, step: float, h: float) -> Array:
	const A := {"D": [[0, 0, 0, 1], [0, 1, 0.36, 0.96, 0.60, 0.72, 0.60, 0.28, 0.36, 0.04, 0, 0]], "O": [[0.31, 1, 0.07, 0.82, 0, 0.5, 0.07, 0.18, 0.31, 0, 0.55, 0.18, 0.62, 0.5, 0.55, 0.82, 0.31, 1]], "N": [[0, 0, 0, 1], [0, 1, 0.58, 0], [0.58, 0, 0.58, 1]], "T": [[0, 1, 0.64, 1], [0.32, 1, 0.32, 0]], "P": [[0, 0, 0, 1], [0, 1, 0.44, 0.98, 0.58, 0.76, 0.44, 0.52, 0, 0.50]], "E": [[0.54, 1, 0, 1], [0, 1, 0, 0], [0, 0, 0.56, 0], [0, 0.52, 0.44, 0.52]]}
	var out := PackedVector3Array(); var ups := []; var x := -text.length() * step * 0.5 + step * 0.12
	for ch in text:
		if A.has(ch): for s: Array in A[ch]:
			ups.append(out.size()); var q: Array[Vector3] = []; for i in range(0, s.size(), 2): q.append(Vector3(x + s[i] * step * 1.22, (s[i + 1] - 0.5) * h, 0) + Vector3(sin(ups.size() * 2.3), sin(ups.size() * 3.7), 0) * 0.0012)
			for i in q.size() - 1: # corners become curves where a stroke has more than two points
				var a := q[i]; var b := q[i + 1]; var shut := q[0].is_equal_approx(q[-1]); var a0 := q[i - 1] if i > 0 else (q[-2] if shut else a - (b - a)); var b0 := q[i + 2] if i + 2 < q.size() else (q[1] if shut else b + (b - a)); var n := maxi(1, int(a.distance_to(b) / 0.0035))
				for j in n + (1 if i == q.size() - 2 else 0): var v := a.cubic_interpolate(b, a0, b0, j / float(n)) if q.size() > 2 else a.lerp(b, j / float(n)); out.append(v + Vector3(0.0006 * sin(out.size() * 0.31), 0.0006 * cos(out.size() * 0.23), 0))
		x += step * (1.0 if ch != " " else 0.75)
	return [out, ups]
## The same strokes as flat ribbons for the paint, broad where the brush goes down and narrower where it goes across; and two places where there was too much on it
func _strokes(P: Array) -> ArrayMesh:
	var pts: PackedVector3Array = P[0]; var ups: Array = P[1]; var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var at := [0]
	var ribbon := func(line: PackedVector3Array, when: PackedFloat32Array, wide: Callable, own: float, runs: bool) -> void:
		var L := 0.0; for i in line.size() - 1: L += line[i].distance_to(line[i + 1])
		var y := 0.0; var a := line[0]; var n := line.size(); var first: int = at[0]
		for i in n:
			var d := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized(); var side := Vector3(-d.y, d.x, 0); var w: float = wide.call(d); y += line[i].distance_to(a); a = line[i]
			var over := 0.006 if not runs else 0.004; var p := line[i] + d * (-over if i == 0 else over if i == n - 1 else 0.0); var v := y + (-over if i == 0 else over if i == n - 1 else 0.0)
			for s: float in [-1.0, 1.0]: t.set_normal(Vector3.BACK); t.set_tangent(Plane(side, 1.0)); t.set_uv(Vector2(s, v)); t.set_uv2(Vector2(when[i], 0)); t.set_color(Color(L * 3.0, own, 1.0 if runs else 0.0)); t.add_vertex(p + side * w * s)
		for i in n - 1: var q := first + i * 2; for e: int in [q, q + 1, q + 2, q + 1, q + 3, q + 2]: t.add_index(e)
		at[0] += n * 2
	for k in ups.size():
		var a: int = ups[k]; var b: int = ups[k + 1] if k + 1 < ups.size() else pts.size(); var when := PackedFloat32Array(); for i in range(a, b): when.append(float(i) / pts.size())
		ribbon.call(pts.slice(a, b), when, func(d: Vector3) -> float: return lerpf(0.0078, 0.0098, absf(d.y)), fposmod(k * 0.377, 1.0), false)
	for r: Array in [[6, 0.031], [10, 0.018]]: # the O of NOT, the leg of the P
		var a: int = ups[r[0]]; var low := pts[a]; for i in range(a, int(ups[r[0] + 1])): if pts[i].y < low.y: low = pts[i]
		low += Vector3(0.002, 0.002, 0.0002); ribbon.call(PackedVector3Array([low, low + Vector3(0, -0.5 * r[1], 0), low + Vector3(0, -r[1], 0)]), PackedFloat32Array([0, 0, 0]), func(_d: Vector3) -> float: return 0.0030, 0.5, true)
	return t.commit()
