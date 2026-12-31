extends Node
## Every place behind the door from where the player stands, without playing an ending.
## godot --path game res://view/sets/look.tscn -- --fresh out=ABS_DIR [q=2] [size=1280x720] [at=1.6,4.2] [torch=0] [speed=2.5] [free=x,y,z,tx,ty,tz] kind kind ...
## kind is a place, or kind@view with a view from VIEWS. Prints how long it took to build, triangles, lights and the time on the graphics card.
var m: Node
const STAND := [Vector3(0, 1.55, 1.02), Vector3(0, 1.32, 5.4)]
const VIEWS := { # where stage.gd puts the camera
	stand = STAND, stars = [Vector3(0, 1.55, 1.02), Vector3(0, 1.9, 5.4)], enter = [Vector3(0, 1.5, 3.2), Vector3(0, 1.4, 6.8)], half = [Vector3(0, 1.53, 2.0), Vector3(0, 1.36, 6.0)], inside = [Vector3(0, 1.6, 3.9), Vector3(0, 1.62, 2.1)], inside0 = [Vector3(0.1, 1.55, 4.9), Vector3(0, 1.6, 2)], flap = [Vector3(0.4, 0.8, 3.4), Vector3(-0.5, 5.2, 11.0)],
	locker = [Vector3(-1.62, 1.52, 1.45), Vector3(0.0, 1.2, 1.75)], fall = [Vector3(0, 1.62, 0.2), Vector3(0, 1.3, 5)], crack = [Vector3(-0.42, 1.5, 1.35), Vector3(-0.62, 1.48, 2.6)], slam = [Vector3(0, 1.6, 0.9), Vector3(0, 1.42, 2.0)], left = [Vector3(0.45, 1.55, 1.5), Vector3(-1.6, 1.3, 5.4)], right = [Vector3(-0.45, 1.55, 1.5), Vector3(1.6, 1.3, 5.4)], vent = [Vector3(1.75, 2.44, 6.2), Vector3(-0.3, 0.7, 4.3)]}
const USUAL := {stars = "stars", flicker = "stars", outside = "half", colours = "half", final = "half", inside = "inside", bluegiant = "flap", hallwayman = "locker", dot = "crack", slam = "slam", pinkroom = "vent"}
func _ready() -> void:
	Store.ephemeral = true; var out := "user://places"; var q := 2; var ws := Vector2i(1280, 720); var at := PackedFloat64Array([2.2, 4.6]); var torch := true; var speed := 2.5; var free := []; var kinds := []
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--"): continue
		elif a.begins_with("out="): out = a.substr(4)
		elif a.begins_with("q="): q = v.to_int()
		elif a.begins_with("size="): ws = Vector2i(v.get_slice("x", 0).to_int(), v.get_slice("x", 1).to_int())
		elif a.begins_with("at="): at = v.split_floats(",")
		elif a.begins_with("torch="): torch = v == "1"
		elif a.begins_with("speed="): speed = v.to_float()
		elif a.begins_with("free="): var f := v.split_floats(","); free = [Vector3(f[0], f[1], f[2]), Vector3(f[3], f[4], f[5])]
		else: kinds.append(a)
	get_window().mode = Window.MODE_WINDOWED; get_window().size = ws
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(q); AudioServer.set_bus_mute(0, true); await get_tree().create_timer(0.3).timeout; m.title.leave(); m.begin(); await get_tree().create_timer(0.4).timeout
	Engine.time_scale = speed; var id := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); var st: Stage = m.stage
	if kinds == ["all"]: kinds = Chamber.kinds()
	for k: String in kinds:
		var kind := k.get_slice("@", 0); var view: String = k.get_slice("@", 1) if k.contains("@") else USUAL.get(kind, "stand"); var xf: Array = free if free else VIEWS[view]
		m.mode = m.SCENE; m.you.enabled = false; st.stop(); st.active = true; st.done = true; st.T = 0.0; st.id = "look"; st.D = Chamber.new(); st.D.room = m.room; st.add_child(st.D)
		var t0 := Time.get_ticks_usec(); st.load_set(kind); var ms := (Time.get_ticks_usec() - t0) / 1000.0; st.spot_k = 1.0; m.room.door_angle = 1.95; st.base = Stage.look(xf[0], xf[1])
		if view in ["inside", "inside0", "flap"]: m.room.n.door_leaf.visible = false; st.spot_k = 0.0; st.hide_hands = true
		if view in ["crack", "slam"]: m.room.door_angle = 0.13 if view == "crack" else 0.10
		if view == "fall": m.room.n.door_leaf.visible = false
		if not torch or free or view == "vent": st.hide_hands = true
		if view == "vent": m.ui.set_fx("grille", 0.0)
		m.you.torch.on = torch; await RenderingServer.frame_post_draw; var first := (Time.get_ticks_usec() - t0) / 1000.0
		for i in at.size():
			while st.T < at[i]: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s%s_%d.png" % [out, kind, "" if view == USUAL.get(kind, "stand") else "-" + view, i])
		var gpu := 0.0; for i in 30: await get_tree().process_frame; gpu += RenderingServer.viewport_get_measured_render_time_gpu(id) / 30.0
		var n: Array = load("res://view/sets/check.gd").cost(st.ch)
		print("@ %-12s build %4d ms  first picture %4d ms  %6d tris  %d lights  %4d meshes  gpu %.1f ms" % [k, ms, first, n[0], n[1], n[3], gpu])
		m.room.n.door_leaf.visible = true
	print("@ finished"); get_tree().quit()
