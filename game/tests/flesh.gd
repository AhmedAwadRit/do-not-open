extends Node3D
## Looks at everything that is alive, one picture per view.
## bash tools/gd.sh --resolution 1280x960 --windowed res://tests/flesh.tscn -- out=ABS_DIR only=eye,lids   (orbit = the camera goes round everything)
var out := ""; var only: PackedStringArray = []; var cam: Camera3D; var key: Light3D; var rim: OmniLight3D; var env: Environment; var subject: Node3D; var t := 0.0
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("only="): only = a.substr(5).split(",")
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.004, 0.005, 0.006); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.45, 0.6, 0.7); env.ambient_light_energy = 0.06; env.tonemap_mode = Environment.TONE_MAPPER_AGX
	var we := WorldEnvironment.new(); we.environment = env; add_child(we); cam = Camera3D.new(); cam.near = 0.005; add_child(cam); cam.make_current()
	if "wire" in only: RenderingServer.set_debug_generate_wireframes(true)
	for n in only: await call("t_" + n)
	print("FLESH done ", snappedf(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), 1)); get_tree().quit()
func clear() -> void:
	for c in get_children(): if c != cam and not c is WorldEnvironment: remove_child(c); c.free()
	key = null; env.ambient_light_energy = 0.06; get_viewport().debug_draw = Viewport.DEBUG_DRAW_DISABLED
func frames(n: int) -> void: for i in n: await get_tree().process_frame
func shot(n: String) -> void: await frames(3); await RenderingServer.frame_post_draw; keep(n)
func keep(n: String) -> void: var i := get_viewport().get_texture().get_image(); i.resize(1600, int(1600.0 * i.get_height() / i.get_width()), Image.INTERPOLATE_LANCZOS); i.save_jpg(out + "/" + n + ".jpg", 0.93)
func see(from: Vector3, at: Vector3, fov := 40.0) -> void: cam.fov = fov; cam.look_at_from_position(from, at)
func omni(at: Vector3, e: float, c := Color.WHITE, r := 3.0, sh := true) -> OmniLight3D: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = e; l.light_color = c; l.shadow_enabled = sh; l.shadow_bias = 0.01; l.shadow_normal_bias = 0.2; add_child(l); l.position = at; return l
func spot(at: Vector3, to: Vector3, e: float, ang := 27.0, c := Color(1.0, 0.93, 0.80)) -> SpotLight3D: var l := SpotLight3D.new(); l.spot_range = 9; l.spot_angle = ang; l.light_energy = e; l.light_color = c; l.shadow_enabled = true; l.light_size = 0.01; l.shadow_bias = 0.01; l.shadow_normal_bias = 0.2; add_child(l); l.look_at_from_position(at, to); return l
func clay(root: Node) -> void: ## one grey for everything, the wet shells away
	var grey := StandardMaterial3D.new(); grey.albedo_color = Color(0.62, 0.58, 0.54); grey.roughness = 0.75; grey.cull_mode = BaseMaterial3D.CULL_DISABLED
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override is ShaderMaterial and "film" in (mi.material_override as ShaderMaterial).shader.resource_path: mi.visible = false
		mi.material_override = grey
## The camera goes round each of them, first as it is, then in clay
func t_orbit() -> void:
	for what: String in ["eye", "mouth", "hand", "gap"]:
		clear(); env.ambient_light_energy = 0.12; var at := Vector3.ZERO; var r := 1.0; var fov := 36.0; var n: Node3D; var up := 0.12
		match what:
			"eye": n = eye(); r = 1.05
			"mouth": var m := Mouth.new(); add_child(m); m.build(10.0); m.own_time = false; m.smile(1.4); for i in 300: m.breathe(0.03)
			"hand": var a := Arm.new(); add_child(a); a.build(false); a.set_pose(Hands.shape("pinch")); a.put(Transform3D(), Vector3(0.10, -0.20, 0.55), Vector3(0.5, -0.8, 0)); n = a; r = 0.42; at = Vector3(0, -0.01, -0.06)
			"gap": var h := GapHand.new(); add_child(h); h.build(0.045); h.set_process(false); h.reach_through(1.0); for i in 150: h.search(0.02); h._process(0.02)
		if what == "mouth": n = get_child(get_child_count() - 1); r = 3.0; at = Vector3(0, 0.15, -0.2)
		if what == "gap": n = get_child(get_child_count() - 1); r = 0.62
		omni(at + Vector3(-0.5, 0.7, 0.9) * r, 1.1 * r * r, Color(1.0, 0.98, 0.92), 6.0 * r); omni(at + Vector3(0.8, 0.0, 0.5) * r, 0.18 * r * r, Color(0.7, 0.85, 1.0), 6.0 * r, false)
		for skin in ["", "clay_"]:
			if skin: clay(n)
			for k in 6: var a := lerpf(-1.25, 1.25, k / 5.0) if what != "hand" else k * TAU / 6.0; see(at + Vector3(sin(a), up, cos(a)) * r, at, fov); await shot("orbit_%s%s_%d" % [skin, what, k])

# ------------------------------------------------------------------ the eye
func eye(r := 0.24) -> Eye: var e := Eye.new(); add_child(e); e.build(r); e.alive = false; e.rng.seed = 5; return e
func t_eye() -> void:
	clear(); var e := eye(); omni(Vector3(0.16, 0.24, 0.62), 0.9, Color(0.90, 1.0, 0.94), 2.0); e.glint(Vector3(0.0, 0.0, 0.9), 0.10, 1.0, Color(1.0, 0.85, 0.6)); await frames(6)
	see(Vector3(0, 0.0, 1.05), Vector3(0.0, 0, 0)); await shot("eye_front"); see(Vector3(0, 0, 0.62), Vector3(0, 0, 0.2), 38); await shot("eye_near"); see(Vector3(0.45, 0.05, 0.62), Vector3(0.10, -0.01, 0.16), 30); await shot("eye_inner"); see(Vector3(-0.55, -0.08, 0.45), Vector3(-0.02, -0.02, 0.2), 32); await shot("eye_side")
	see(Vector3(0, 0.0, 0.52), Vector3(0.0, 0, 0.2), 22); e.pupil = 0.24; e._apply(); await shot("iris_small"); e.pupil = 0.70; e._apply(); await shot("iris_wide")
	e.pupil = 0.36
func t_lids() -> void:
	clear(); var e := eye(); omni(Vector3(0.2, 0.3, 0.7), 1.1, Color(0.95, 1.0, 0.95), 2.0); see(Vector3(0, 0.02, 1.0), Vector3(0, 0, 0))
	for s in [[-0.25, 0.0], [0.45, 0.0], [0.8, 0.0], [1.0, 0.0]]: e.open = 1.0 - s[0]; e.update(0.0); await frames(2); await shot("lids_%d" % int(100 + s[0] * 100))
	e.open = 1.0; var i := 0
	for g in [Vector2(0.55, 0.0), Vector2(-0.55, 0.1), Vector2(0.0, 0.42), Vector2(0.1, -0.5)]: e.want = g; e.update(0.0); await shot("gaze_%d" % i); i += 1
func t_eyetorch() -> void:
	clear(); var e := eye(); env.ambient_light_energy = 0.02; spot(Vector3(-0.35, -0.30, 1.6), Vector3(0, 0, 0.1), 2.5, 20); see(Vector3(0, 0, 0.95), Vector3.ZERO); e.want = Vector2(-0.12, -0.05); e.update(0.0); await shot("eye_torch"); see(Vector3(0.12, 0.02, 0.50), Vector3(0.03, 0, 0.2), 34); await shot("eye_torch_near")
func t_wire() -> void: clear(); eye(); see(Vector3(0.2, 0.05, 0.95), Vector3.ZERO); get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME; await shot("eye_wire")
## The real game, through the door viewer, with the new eye in place of the old one
func t_peephole() -> void:
	clear(); Store.ephemeral = true; var m: Node = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(2); await get_tree().create_timer(0.5).timeout; m.title.leave(); m.begin(); await get_tree().create_timer(1.0).timeout; m.g.act("peephole"); await frames(2)
	if m.stage.hole is Eye: hole = m.stage.hole
	else: m.stage.hole.visible = false; hole = Eye.behind_door(m, m.stage.FAR)
	game = m; process_priority = 100; var prev := 0.0
	for s: float in [0.6, 1.7, 3.2, 5.0, 7.6, 8.9, 12.5]:
		while m.g.state.peeping < s and m.g.state.peeping > 0.0: await get_tree().process_frame
		await RenderingServer.frame_post_draw; keep("peep_%03d" % int(s * 10)); prev = s
	game = null; m.queue_free(); await frames(3)
var hole: Eye; var game: Node
func _process(_dt: float) -> void: if game and hole and not game.stage.hole is Eye and game.g.state.peeping > 0.0: hole.door(game.g.state.peeping, game.you.aim, game.you.cam)

# ------------------------------------------------------------------ hands, in the real room
var ids := ["keycard", "pen", "mug", "mug_tea", "mug_fish", "resign", "fishfood", "brasskey", "ironkey", "matkey", "coin", "tape", "handbookc", "torch", "torch_dead", "battery", "axe", "extinguisher", "screwdriver", "crisps", "chocolate", "sandwich", "cola", "smallcan", "pizza", "redcard", "signhalf", "duck", "cat", "card"]
func start() -> Node:
	clear(); Store.ephemeral = true; var m: Node = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(2); await get_tree().create_timer(0.5).timeout; m.title.leave(); m.begin(); await get_tree().create_timer(1.0).timeout; m.g.state.flash = true; return m
func t_hold() -> void:
	var m := await start(); m.you.yaw = 2.2; m.you.pitch = -0.25; await frames(20); keep("hold_all_none")
	var list: Array = ids; for a in OS.get_cmdline_user_args(): if a.begins_with("ids="): list = a.substr(4).split(",")
	for i: String in list:
		m.g.state.held = i; await get_tree().create_timer(0.6).timeout; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); var s := im.get_size(); im = im.get_region(Rect2i(0, int(s.y * 0.38), int(s.x * 0.56), int(s.y * 0.62))); im.resize(900, int(900.0 * im.get_height() / im.get_width()), Image.INTERPOLATE_LANCZOS); im.save_jpg(out + "/hold_" + i + ".jpg", 0.9); print("AT ", i, "  grip worked out in ", snappedf(m.you.both.cost, 0.1), " ms")
	m.queue_free(); await frames(3)
## The eye in the desk, and the two hands as they are when nothing happens
func t_desk() -> void:
	var m := await start(); var e: Vector3 = m.room.n.desk_eye.global_position; m.g.state.shutter = true; m.you.set_process(false); m.set_process(false); m.room.k.shutter = 1.0
	var c := Camera3D.new(); add_child(c); c.make_current(); c.near = 0.01; c.fov = 34.0; c.look_at_from_position(e + Vector3(0.04, 0.30, 0.22), e); for i in 40: m.room.sync(0.03, c); await get_tree().process_frame
	await RenderingServer.frame_post_draw; keep("desk_eye"); c.free(); m.queue_free(); await frames(3)
func t_use() -> void:
	var m := await start(); var h: Hands = m.you.both
	for u in [["keypad", "press"], ["redbutton", "flat"], ["cctv", "dial"], ["door", "knock"], ["wheel", "dial"], ["fusebox", "thumb"], ["drawer1", "drawer"], ["vent", "lever"], ["keyhole", "key"], ["p_mug", "pick"], ["mirror", "flat"]]:
		var a: Area3D = m.room.spot_areas[u[0]][0]; var p: Vector3 = a.global_position if u[0] != "keypad" else m.room.spot_areas.keypad[5].global_position; var out_ := (Vector3(0, p.y, 0) - p); out_.y = 0.0; out_ = out_.normalized() if absf(p.y - 0.9) > 0.3 or p.length() > 1.5 else Vector3(0, 0, 1)
		var at := p + out_ * 0.62; at.x = clampf(at.x, -1.6, 1.6); at.z = clampf(at.z, -0.95, 1.5); m.you.place(Vector3(at.x, 0, at.z), 0.0); var d: Vector3 = p - Vector3(at.x, 1.6, at.z); m.you.yaw = atan2(-d.x, -d.z); m.you.pitch = atan2(d.y, Vector2(d.x, d.z).length()); await get_tree().create_timer(0.5).timeout
		var s: Dictionary = m.you.pick(); if s.is_empty(): print("nothing under the pointer: ", u); continue
		h.use(u[1], s.point, s.normal); var T: float = Hands.USE[u[1]][5]
		while h.kind != "" and h._t < T * 0.36: await get_tree().process_frame
		await RenderingServer.frame_post_draw; keep("use_%s_%s" % [u[0], u[1]]); await get_tree().create_timer(0.6).timeout
	m.queue_free(); await frames(3)

# ------------------------------------------------------------------ hands by themselves
func t_arms() -> void: ## every pose, from the back and from the palm; then the skin close to
	clear(); omni(Vector3(-0.35, 0.45, 0.35), 0.7, Color(1.0, 0.97, 0.90), 2.0); omni(Vector3(0.5, 0.1, 0.4), 0.12, Color(0.7, 0.85, 1.0), 2.0, false); var a := Arm.new(); add_child(a); a.build(false)
	for n: String in Hands.POSE: a.set_pose(Hands.shape(n)); a.put(Transform3D(), Vector3(0.10, -0.20, 0.55), Vector3(0.5, -0.8, 0)); see(Vector3(-0.22, 0.26, -0.22), Vector3(0, -0.02, -0.06), 40); await shot("pose_" + n)
	a.set_pose(Hands.shape("rest")); see(Vector3(-0.05, 0.20, -0.09), Vector3(0.005, 0, -0.07), 34); await shot("skin_back"); see(Vector3(-0.03, 0.10, -0.18), Vector3(-0.012, -0.02, -0.135), 34); await shot("skin_nail"); a.set_pose(Hands.shape("flat")); see(Vector3(0.0, -0.25, -0.08), Vector3(0, 0, -0.08), 40); (get_child(2) as Node3D).position = Vector3(-0.2, -0.45, 0.1); await shot("skin_palm"); see(Vector3(-0.16, 0.10, 0.02), Vector3(0, 0, 0.07), 40); (get_child(2) as Node3D).position = Vector3(-0.35, 0.45, 0.35); await shot("skin_cuff")
	see(Vector3(-0.22, 0.26, -0.22), Vector3(0, -0.02, -0.02), 44); get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME; await shot("wire_arm")
func t_mouth() -> void:
	clear(); env.ambient_light_energy = 0.02; var m := Mouth.new(); add_child(m); m.build(10.0); m.own_time = false; omni(Vector3(-1.3, 1.6, 2.6), 3.2, Color(0.95, 1.0, 0.94), 7.0); m.look(Vector3(0.1, 0.1, 3))
	for q in [["closed", 0.0, 0.0], ["smile04", 0.45, 0.0], ["smile1", 1.0, 0.0], ["smile2", 2.0, 0.0], ["open", 0.0, 1.0], ["smileopen", 1.6, 0.6]]:
		m.smile(q[1]); m.open(q[2]); for i in 400: m.breathe(0.02)
		see(Vector3(0.15, 0.15, 3.1), Vector3(0, 0.12, 0), 44); await shot("mouth_" + q[0]); if q[0] in ["smile1", "smile2", "open", "smileopen"]: see(Vector3(0.25, 0.02, 1.25), Vector3(0.02, 0, -0.05), 40); await shot("mouth_%s_near" % q[0])
	m.smile(1.0); m.open(0.0); for i in 400: m.breathe(0.02)
	clear_lights(); spot(Vector3(0.25, -0.35, 3.0), Vector3(0, 0, 0), 3.0, 16); see(Vector3(0, 0, 3.0), Vector3(0, 0.1, 0), 44); await shot("mouth_torch"); see(Vector3(-0.5, 0.0, 0.9), Vector3(-0.08, 0.0, -0.1), 34); await shot("mouth_torch_near"); get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME; see(Vector3(0.15, 0.15, 2.4), Vector3(0, 0.12, 0), 44); await shot("wire_mouth")
func clear_lights() -> void: for c in get_children(): if c is Light3D: remove_child(c); c.free()
func t_gap() -> void: ## a door leaf on the left, a dark gap on the right
	clear(); env.ambient_light_energy = 0.04; var d := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.9, 2.0, 0.045); d.mesh = b; d.position = Vector3(-0.45, 0, -0.0225); d.material_override = Mats.flat(Color(0.30, 0.36, 0.33), 0.5); add_child(d); omni(Vector3(-0.4, 0.5, 0.9), 0.8, Color(1.0, 0.95, 0.85), 3.0); var h := GapHand.new(); add_child(h); h.build(0.045); h.set_process(false)
	var step := func(s: float): for i in int(s / 0.02): h.search(0.02); h._process(0.02)
	h.reach_through(1.0); for q in [0.5, 0.5, 0.5, 0.7, 0.8]: step.call(q); see(Vector3(0.22, 0.10, 0.62), Vector3(0, 0, 0), 40); await shot("gap_%d" % int(h._t * 10))
	h.grip(Vector3(0, 0.05, 0)); step.call(1.4); see(Vector3(0.22, 0.12, 0.62), Vector3(0, 0.02, 0), 40); await shot("gap_grip"); see(Vector3(-0.16, 0.10, 0.34), Vector3(-0.02, 0.03, 0), 36); await shot("gap_grip_near"); see(Vector3(0.36, 0.02, 0.18), Vector3(0.0, 0.03, -0.03), 40); await shot("gap_side")
