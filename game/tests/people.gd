extends Node3D
## Pictures and numbers of the people.   bash tools/gd.sh res://tests/people.tscn -- <folder> turn=guard walk=guard acts=guard square=guard cast poses=guard back=guard
var out := ""
var cam := Camera3D.new()
var p: Person
var tile := Vector2i(480, 640)
var key: DirectionalLight3D
var clay := false

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; DirAccess.make_dir_recursive_absolute(out); get_window().size = tile; get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("#5b626b"); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("#aab4c4"); e.environment.ambient_light_energy = 0.42; e.environment.tonemap_mode = Environment.TONE_MAPPER_AGX if a.has("agx") else Environment.TONE_MAPPER_FILMIC; e.environment.ssao_enabled = true; e.environment.ssao_radius = 0.25; e.environment.ssao_intensity = 1.6; add_child(e)
	key = _light(Vector3(-38, 35, 0), Color("#fff1df"), 1.5, true); _light(Vector3(-12, -110, 0), Color("#9db4d8"), 0.45, false); _light(Vector3(-25, 170, 0), Color("#c8d6f0"), 0.7, false)
	var f := MeshInstance3D.new(); f.mesh = PlaneMesh.new(); f.mesh.size = Vector2(14, 14); var m := StandardMaterial3D.new(); m.albedo_color = Color("#6e6a63"); m.roughness = 0.9; f.material_override = m; add_child(f); add_child(cam); cam.current = true; cam.near = 0.03
	for i in range(1, a.size()):
		var w := a[i].split("="); clay = false
		if has_method("do_" + w[0]): await call("do_" + w[0], w[1] if w.size() > 1 else "guard")
	print("people done"); get_tree().quit()
func _light(r: Vector3, c: Color, e: float, sh: bool) -> DirectionalLight3D: var l := DirectionalLight3D.new(); l.rotation_degrees = r; l.light_color = c; l.light_energy = e; l.shadow_enabled = sh; l.directional_shadow_max_distance = 9.0; add_child(l); return l
func fresh(k: String, d := 2) -> void:
	if p: p.queue_free()
	p = Person.new(); add_child(p); p.build(k, d); p.place(Vector3.ZERO, 0.0); await run(0.4)
func run(t: float, v := Vector3.ZERO, yaw := 0.0) -> void:
	var n := maxi(1, roundi(t * 60)); for i in n: p.position += v / 60.0; p.drive(v, yaw, 0.0, 1.0 / 60.0); await get_tree().process_frame
func see(from: Vector3, at: Vector3, fov := 30.0) -> void: cam.fov = fov; cam.look_at_from_position(from, at)
func snap() -> Image: await RenderingServer.frame_post_draw; var i := get_viewport().get_texture().get_image(); i.convert(Image.FORMAT_RGB8); return i
func sheet(L: Array, n: String, cols := 0) -> void:
	var c := cols if cols else L.size(); var s: Vector2i = L[0].get_size(); var o := Image.create(s.x * c, s.y * ceili(L.size() / float(c)), false, Image.FORMAT_RGB8)
	for i in L.size(): o.blit_rect(L[i], Rect2i(Vector2i.ZERO, s), Vector2i(i % c * s.x, i / c * s.y))
	o.save_jpg(out + "/" + n + ".jpg", 0.9); print("picture ", n)
func size(x: int, y: int) -> void: get_window().size = Vector2i(x, y); await get_tree().process_frame; await get_tree().process_frame

## front, three quarters, side, back; then the face, the back of the head as in the lift, the hands
func do_turn(k: String) -> void:
	await size(480, 860); await fresh(k); var h: float = p.model.scale.y * p.sk.motion_scale; var L := []
	for a: float in [0.0, 0.7, 1.571, 2.5, 3.1416]: see(Vector3(sin(a) * 4.2, 1.15 * h, cos(a) * 4.2), Vector3(0, 0.87 * h, 0), 26.0 * h); await run(0.05); L.append(await snap())
	sheet(L, "turn_" + k); await do_face(k, false); await do_back(k, false)
func do_face(k: String, new := true) -> void:
	await size(560, 700)
	if new: await fresh(k)
	var c := p.bone_at("head") + Vector3(0, 0.04, 0.03); var L := []
	for a: float in [0.0, 0.65, 1.571]: see(c + Vector3(sin(a), 0.03, cos(a)) * 0.95, c, 22.0); await run(0.05); L.append(await snap())
	see(c + Vector3(0.10, 0.0, 0.40), c + Vector3(0.0, 0.01, 0.05), 24.0); await run(0.05); L.append(await snap()); sheet(L, "face_" + k)
func do_back(k: String, new := true) -> void:
	await size(560, 620)
	if new: await fresh(k)
	var c := p.bone_at("head"); var L := []
	for a: Array in [[3.1416, 0.52, 0.05], [2.75, 0.50, 0.03], [2.2, 0.50, 0.02], [3.6, 0.5, 0.12]]: see(c + Vector3(sin(a[0]) * a[1], a[2], cos(a[0]) * a[1]), c + Vector3(0, -0.03, 0), 48.0); await run(0.05); L.append(await snap())
	sheet(L, "back_" + k)
## both hands from flat to a fist, from the side of the thumb and from the palm
func do_curl(k: String) -> void:
	await size(420, 420); await fresh(k); var L := []
	for h: String in ["r", "l"]:
		var e := 1.0 if h == "l" else -1.0
		for side in 2:
			for c: float in [0.0, 0.35, 0.6, 1.0]:
				p.curl(h, c); p.hand_to(h, Vector3(e * 0.22, 1.15, 0.42), Vector3(0, 0.1, 1), Vector3(0, 1, 0)); await run(0.9); var g := p.bone_at("middle_01_" + h)
				if side == 0: see(g + Vector3(-e * 0.38, 0.14, 0.12), g, 32.0)
				else: see(g + Vector3(-e * 0.10, -0.34, 0.20), g, 34.0)
				await run(0.05); L.append(await snap())
		p.hand_to(h, Vector3.INF); p.curl(h, -1.0)
	sheet(L, "curl_" + k, 8)
## pointing at something: from the side, half from the front, from where the finger points, and the hand
func do_point(k: String) -> void:
	await size(420, 520); var L := []
	for t: Vector3 in [Vector3(0.0, 1.35, 1.2), Vector3(-0.9, 0.9, 1.4), Vector3(0.5, 1.9, 1.5)]:
		await fresh(k); var g: Vector3 = t * p.model.scale.y; p.act("point", g); await run(1.15)
		see(Vector3(-3.0, 1.3, 1.2), Vector3(0, 0.95, 0.2), 30.0); await run(0.05); L.append(await snap())
		see(Vector3(-1.4, 1.5, 2.4), Vector3(0, 1.05, 0.2), 30.0); await run(0.05); L.append(await snap())
		see(g, p.bone_at("head"), 60.0); await run(0.02); L.append(await snap())
		var h := p.bone_at("middle_01_r"); see(h + Vector3(-0.45, 0.12, 0.16), h, 34.0); await run(0.02); L.append(await snap())
	sheet(L, "point_" + k, 4)
func do_clay(k: String) -> void:
	await size(480, 860); await fresh(k); var m := StandardMaterial3D.new(); m.albedo_color = Color("#b9b2a8"); m.roughness = 0.75
	for x in p.meshes:
		if x.name in ["Lashes", "Cornea"]: x.visible = false
		if x.name != "Hair": x.material_override = m
	var L := []; for a: float in [0.0, 0.7, 2.6]: see(Vector3(sin(a) * 4.2, 1.15, cos(a) * 4.2), Vector3(0, 0.87, 0), 26.0); await run(0.05); L.append(await snap())
	see(Vector3(0.6, 1.5, 1.1), Vector3(0, 1.38, 0), 32.0); await run(0.05); L.append(await snap()); get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME; await run(0.05); L.append(await snap()); see(Vector3(1.6, 1.15, 3.8), Vector3(0, 0.87, 0), 26.0); await run(0.05); L.append(await snap()); get_viewport().debug_draw = Viewport.DEBUG_DRAW_DISABLED; sheet(L, "clay_" + k)
## twelve moments of one walking cycle, from the side, and from the front
func do_walk(k: String) -> void:
	await size(300, 560); await fresh(k); var L := []; await run(2.0, Vector3(0, 0, 1.25))
	for side in 2:
		for i in 12: await run(0.1, Vector3(0, 0, 1.25)); var c := p.position; see(c + (Vector3(3.6, 1.1, 0) if side == 0 else Vector3(0.8, 1.2, 3.6)), c + Vector3(0, 0.86, 0), 29.0); L.append(await snap())
	sheet(L, "walk_" + k, 12)
## nobody drives: the node is only pushed about, as the scenes behind the door do it
func do_pushed(k: String) -> void:
	await size(300, 480); await fresh(k); p.auto = true; p.position = Vector3(-2.2, 0, 0); p.rotation.y = PI / 2; await get_tree().process_frame; var L := []; var t := 0.0
	while t < 3.6: var d := get_process_delta_time(); t += d; p.position.x = lerpf(-2.2, 0.6, smoothstep(0.2, 2.6, t)); p.rotation.y = lerp_angle(PI / 2, 0.0, smoothstep(2.4, 3.2, t)); await get_tree().process_frame; if t > L.size() * 0.3: see(Vector3(-0.6, 1.4, 4.6), Vector3(-0.8, 0.85, 0), 34.0); L.append(await snap())
	sheet(L, "pushed_" + k, 12)
## round a square, with the ground speed of the standing foot measured on the finished skeleton
func do_square(k: String) -> void:
	await size(300, 480); await fresh(k); var L := []; var s := []; var last := {}; var worst := {}
	var legs := [[Vector3(0, 0, 1.3), 0.0, 1.6, "walk"], [Vector3(1.3, 0, 0), PI / 2, 1.6, "turn and walk"], [Vector3(0, 0, -1.3), PI, 1.6, "turn and walk"], [Vector3.ZERO, PI, 1.0, "stop"], [Vector3.ZERO, PI / 2, 1.8, "turn on the spot"], [Vector3(-0.7, 0, 0), PI / 2, 1.5, "backwards"], [Vector3(0, 0, 0.55), PI / 2, 1.5, "sideways"], [Vector3(0.45, 0, 0), PI / 2, 1.6, "slowly"], [Vector3(2.4, 0, 0), PI / 2, 1.2, "hurry"], [Vector3.ZERO, PI / 2, 1.0, "stop"]]
	for q: Array in legs:
		s.clear(); var n := roundi(q[2] * 60)
		for i in n:
			p.position += q[0] / 60.0; p.drive(q[0], q[1], 0.0, 1.0 / 60.0); await get_tree().process_frame
			var slow := INF
			for h: String in ["l", "r"]:
				var low := INF; var sp := INF
				for b: String in ["foot_", "ball_"]:
					var w := p.bone_at(b + h); var y := w.y - (0.07 if b == "foot_" else 0.028); var kk := b + h
					if last.has(kk) and y < 0.03: sp = minf(sp, Vector2(w.x - last[kk].x, w.z - last[kk].z).length() * 60.0)
					last[kk] = w; low = minf(low, y)
				if low < 0.02: slow = minf(slow, sp)
			if slow < INF: s.append(slow) # one foot carries: the slower one. The other swings, often less than a centimetre above the floor
			if i % 20 == 10: var c := p.position; see(c + Vector3(2.4, 1.5, 3.0), c + Vector3(0, 0.85, 0), 29.0); L.append(await snap())
		s.sort(); if s.size(): print("feet  %-18s standing foot: mean %.3f  95%% %.3f  worst %.3f m/s  (%d samples)" % [q[3], s.reduce(func(a, b): return a + b) / s.size(), s[int(s.size() * 0.95)], s[-1], s.size()])
	sheet(L, "square_" + k, 12)
## every clip, eight moments each: thirteen people side by side, each doing another thing. acts=all, or the names with commas
func do_acts(k: String) -> void:
	await size(1300, 210); if p: p.queue_free(); p = null
	var skip := ["walk", "walk_back", "strafe_l", "strafe_r", "hurry", "crouch_walk", "crouch_back", "still"]; var names: Array = Array(k.split(",")) if k != "all" and k != "guard" else Person.info.keys().filter(func(x): return not x in skip) if Person.info else []
	if names.is_empty(): var w := Person.new(); add_child(w); w.build("guard"); w.free(); names = Person.info.keys().filter(func(x): return not x in skip)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.1; cam.look_at_from_position(Vector3(0, 2.2, 6), Vector3(0, 0.93, 0))
	for part in ceili(names.size() / 13.0):
		var L := []; var all: Array[Person] = []; var m: Array = names.slice(part * 13, part * 13 + 13)
		for i in m.size(): var q := Person.new(); add_child(q); q.build("guard_1974" if String(m[i]).begins_with("cap") else "relief" if i % 2 else "guard", 2); q.place(Vector3((i - 6) * 1.0, 0, 0), 0.65); all.append(q)
		await some(all, 0.4)
		for i in m.size():
			var q := all[i]; var n := String(m[i])
			if n in ["sit_down", "sit"]: q.sit(true, n == "sit")
			elif n == "stand_up": q.sit(true, true)
			elif n == "crouch": q.crouch(true)
			elif n == "torch": q.torch(true)
			else: q.act(n)
		for j in 8:
			await some(all, 0.05 if j == 0 else 0.33); L.append(await snap())
			if j == 0 and m.has("stand_up"): all[m.find("stand_up")].sit(false)
		sheet(L, "acts_%d" % part, 1); print("acts ", part, ": ", m)
		for q in all: q.free()
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
func some(all: Array[Person], t: float) -> void:
	for i in maxi(1, roundi(t * 30)):
		for q in all: q.drive(Vector3.ZERO, q.facing, 0.0, 1 / 30.0)
		await get_tree().process_frame
## sitting, for the skirt of a long coat
func do_sat(k: String) -> void:
	await size(420, 480); await fresh(k); p.sit(true, true); await run(1.2); var L := []
	for a: float in [0.0, 0.8, 1.571, 2.6]: see(Vector3(sin(a) * 2.6, 1.0, cos(a) * 2.6), Vector3(0, 0.62, 0), 32.0); await run(0.05); L.append(await snap())
	sheet(L, "sat_" + k)
## walk_to(): three legs and a side step, seen from above and in front; the standing foot is measured
func do_stroll(k: String) -> void:
	await size(320, 420); await fresh(k); var L := []; var s := []; var last := {}; p.place(Vector3(-1.4, 0, -0.8), 0.0); await get_tree().process_frame; var t := 0.0;
	for q: Array in [[Vector3(0.6, 0, -0.8), 1.2, INF, "", 0.0], [Vector3(0.6, 0, 0.7), 1.0, 0.0, "", 0.0], [Vector3(0.25, 0, 0.7), 1.0, 0.0, "", 0.0], [Vector3(0.25, 0, -0.2), 0.8, 0.0, "back", 0.0], [Vector3(-1.2, 0, 0.6), 1.0, 0.5, "", 3.0]]:
		var from := t; var on := [true]; p.arrived.connect(func(): on[0] = false, CONNECT_ONE_SHOT); p.walk_to(q[0], q[1], q[2], q[3], q[4])
		while on[0] and t - from < 12.0:
			await get_tree().process_frame; var d := get_process_delta_time(); t += d
			var slow := INF
			for h: String in ["l", "r"]:
				var low := INF; var sp := INF
				for b: String in ["foot_", "ball_"]:
					var w := p.bone_at(b + h); var y := w.y - (0.07 if b == "foot_" else 0.028); var kk := b + h
					if last.has(kk) and y < 0.03: sp = minf(sp, Vector2(w.x - last[kk].x, w.z - last[kk].z).length() / d)
					last[kk] = w; low = minf(low, y)
				if low < 0.02: slow = minf(slow, sp)
			if slow < INF: s.append(slow) # one foot carries: the slower one. The other swings, often less than a centimetre above the floor
			if t > L.size() * 0.42: see(Vector3(-0.3, 1.9, 5.2), Vector3(-0.35, 0.72, 0), 36.0); L.append(await snap())
		print("stroll to ", q[0], " in ", snappedf(t - from, 0.01), " s, off by ", snappedf(p.position.distance_to(q[0]), 0.001), " m, yaw ", snappedf(p.rotation.y, 0.01), " asked ", q[2])
	s.sort(); if s.size(): print("feet  %-18s standing foot: mean %.3f  95%% %.3f  worst %.3f m/s  (%d samples)" % ["walk_to", s.reduce(func(x, y): return x + y) / s.size(), s[int(s.size() * 0.95)], s[-1], s.size()])
	sheet(L, "stroll_" + k, 12)
## hard cases for the joints
func do_poses(k: String) -> void:
	await size(420, 560); await fresh(k); var L := []
	for q: Array in [["press_wall", 0.5, Vector3(-0.15, 2.0, 0.25)], ["press_wall", 0.5, Vector3(-0.75, 1.42, 0.05)], ["press_wall", 0.5, Vector3(0.30, 1.35, 0.30)], ["press_wall", 0.5, Vector3(-0.1, 1.45, 0.62)], ["flinch", 0.2, Vector3.INF], ["look_behind", 1.2, Vector3.INF], ["floor_pick", 1.0, Vector3.INF], ["lean", 1.2, Vector3.INF]]:
		p.act(q[0], q[2]); await run(q[1]); for a: float in [0.6, 2.4]: see(Vector3(sin(a) * 2.6, 1.45, cos(a) * 2.6), Vector3(0, 1.05, 0), 38.0); await run(0.017); L.append(await snap())
		await run(2.0)
	p.sit(true); await run(2.4); see(Vector3(1.9, 1.1, 1.9), Vector3(0, 0.65, 0), 34.0); L.append(await snap()); see(Vector3(-1.6, 1.0, -1.9), Vector3(0, 0.65, -0.1), 34.0); await run(0.05); L.append(await snap()); sheet(L, "poses_" + k, 9)
func do_hands(k: String) -> void:
	await size(560, 560); await fresh(k); var L := []; var c := p.bone_at("grip_l"); see(c + Vector3(0.42, 0.06, 0.10), c, 32.0); await run(0.05); L.append(await snap()); see(c + Vector3(0.12, 0.05, 0.42), c, 32.0); await run(0.05); L.append(await snap()); p.pose("read"); await run(1.0); c = (p.bone_at("grip_l") + p.bone_at("grip_r")) / 2; see(c + Vector3(0, 0.30, 0.42), c, 40.0); L.append(await snap()); p.pose(""); p.torch(true); await run(1.0); c = p.bone_at("grip_r"); see(c + Vector3(-0.25, 0.15, 0.32), c, 34.0); await run(0.05); L.append(await snap()); sheet(L, "hands_" + k)
func do_moods(k: String) -> void:
	await size(380, 460); await fresh(k); var L := []
	for m: String in ["", "blink", "smile", "sad", "fear", "angry", "purse", "wide", "squint"]:
		if m: p.express(m, 1.0)
		var c := p.bone_at("head") + Vector3(0, 0.03, 0.05); see(c + Vector3(0.15, 0.02, 0.72), c, 24.0); await run(0.05); L.append(await snap())
		if m: p.express(m, 0.0)
	sheet(L, "moods_" + k)
func do_cast(_k: String) -> void:
	await size(1920, 900); if p: p.queue_free(); p = null
	var i := 0; var all := []; var n := Person.CAST.size()
	for k: String in Person.CAST:
		if not ResourceLoader.exists(Person.DIR + "head_%s.glb" % Person.CAST[k].head) or not ResourceLoader.exists(Person.DIR + "wear_%s.glb" % Person.CAST[k].wear): print("missing ", k); continue
		var q := Person.new(); add_child(q); q.build(k, 1); q.place(Vector3((i - (n - 1) / 2.0) * 0.72, 0, 0 if i % 2 else 0.35), 0.0); all.append(q); i += 1
	see(Vector3(0, 1.5, 8.6), Vector3(0, 0.95, 0), 33.0)
	for j in 40:
		for q: Person in all: q.drive(Vector3.ZERO, 0.0, 0.0, 1 / 60.0)
		await get_tree().process_frame
	sheet([await snap()], "cast"); print("drawn: ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " triangles with shadows, ", all.size(), " people"); for q in all: q.queue_free()
## reach=guard: where a hand goes, how does the rest of them follow? Above without, below with the body
func do_reach(k: String) -> void:
	var T := [Vector3(-0.15, 1.22, 0.52), Vector3(-0.10, 1.15, 0.85), Vector3(-0.18, 0.12, 0.62), Vector3(-0.28, 1.98, 0.35), Vector3(-0.82, 1.15, 0.10), Vector3(0.42, 1.10, 0.40), Vector3(-0.2, 0.72, 0.62)]
	var L := []
	for f: float in [0.0, 1.0]:
		await fresh(k); p.bones.follow = f
		for t: Vector3 in T:
			p.hand_to("r", t); await run(1.4); see(Vector3(-2.3, 1.45, 2.9), Vector3(0, 0.92, 0.15), 34.0); L.append(await snap()); p.hand_to("r", Vector3.INF); await run(0.8)
		p.hand_to("r", Vector3(-0.16, 0.30, 0.60), Vector3(0.3, -0.2, 1), Vector3(-0.6, 0.5, 0)); p.hand_to("l", Vector3(0.16, 0.30, 0.60), Vector3(-0.3, -0.2, 1), Vector3(0.6, 0.5, 0)); p.curl("r", 0.35); p.curl("l", 0.35); await run(1.5); L.append(await snap())
	await sheet(L, "reach_" + k, 8)
