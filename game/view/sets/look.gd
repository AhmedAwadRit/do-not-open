extends Node
## Every place behind the door from where the player stands, without playing an ending.
## godot --path game res://view/sets/look.tscn -- --fresh out=ABS_DIR [q=2] [size=1280x720] [at=1.6,4.2] [torch=0] [speed=2.5] [free=x,y,z,tx,ty,tz] kind kind ...
## slow=1 [pics=kind,kind]: builds each place behind the shut door as the game does, opens the door and prints the longest picture of both.
## mem=1: no pictures; what every place adds to the memory of the graphics card when nothing of it was there before, and what the read-ahead keeps there for all of them.
## kind is a place, or kind@view with a view from VIEWS. Prints how long it took to build, triangles, lights and the time on the graphics card.
const R := preload("res://view/sets/rehearse.gd")
const P := preload("res://view/person.gd")
var m: Node
const STAND := [Vector3(0, 1.55, 1.02), Vector3(0, 1.32, 5.4)]
const VIEWS := { # where stage.gd puts the camera
	stand = STAND, stars = [Vector3(0, 1.55, 1.02), Vector3(0, 1.9, 5.4)], enter = [Vector3(0, 1.5, 3.2), Vector3(0, 1.4, 6.8)], half = [Vector3(0, 1.53, 2.0), Vector3(0, 1.36, 6.0)], inside = [Vector3(0, 1.6, 3.9), Vector3(0, 1.62, 2.1)], inside0 = [Vector3(0.1, 1.55, 4.9), Vector3(0, 1.6, 2)], flap = [Vector3(0.4, 0.8, 3.4), Vector3(-0.5, 5.2, 11.0)],
	locker = [Vector3(-1.62, 1.52, 1.45), Vector3(0.0, 1.2, 1.75)], fall = [Vector3(0, 1.62, 0.2), Vector3(0, 1.3, 5)], crack = [Vector3(-0.42, 1.5, 1.35), Vector3(-0.62, 1.48, 2.6)], slam = [Vector3(0, 1.6, 0.9), Vector3(0, 1.42, 2.0)], left = [Vector3(0.45, 1.55, 1.5), Vector3(-1.6, 1.3, 5.4)], right = [Vector3(-0.45, 1.55, 1.5), Vector3(1.6, 1.3, 5.4)], vent = [Vector3(1.45, 2.30, 2.85), Vector3(0, 1.0, 4.10)]}
const USUAL := {stars = "stars", flicker = "stars", outside = "half", colours = "half", final = "half", inside = "inside", bluegiant = "flap", hallwayman = "locker", dot = "crack", slam = "slam", pinkroom = "vent"}
func _ready() -> void:
	Store.ephemeral = true; var out := "user://places"; var q := 2; var ws := Vector2i(1280, 720); var at := PackedFloat64Array([2.2, 4.6]); var torch := true; var speed := 2.5; var free := []; var kinds := []; var slow := false; var mem := false; var pics := []
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--"): continue
		elif a.begins_with("out="): out = a.substr(4)
		elif a.begins_with("q="): q = v.to_int()
		elif a.begins_with("size="): ws = Vector2i(v.get_slice("x", 0).to_int(), v.get_slice("x", 1).to_int())
		elif a.begins_with("at="): at = v.split_floats(",")
		elif a.begins_with("torch="): torch = v == "1"
		elif a.begins_with("speed="): speed = v.to_float()
		elif a.begins_with("slow="): slow = v == "1"
		elif a == "mem=1": mem = true
		elif a == "rehearse=1": Chamber.rehearsing = true
		elif a.begins_with("pics="): pics = Array(v.split(","))
		elif a.begins_with("free="): var f := v.split_floats(","); free = [Vector3(f[0], f[1], f[2]), Vector3(f[3], f[4], f[5])]
		else: kinds.append(a)
	get_window().mode = Window.MODE_WINDOWED; get_window().size = ws
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(q); AudioServer.set_bus_mute(0, true); await get_tree().create_timer(0.3).timeout; m.title.leave(); m.begin(); await get_tree().create_timer(0.4).timeout
	Engine.time_scale = speed; var id := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); var st: Stage = m.stage
	if kinds == ["all"]: kinds = Chamber.kinds()
	if mem: await memory(kinds); get_tree().quit(); return
	if slow: await slowly(kinds); kinds = pics; Engine.time_scale = speed; Engine.max_fps = 0; m.room.door_angle = 0.0; st.ch.free(); st.ch = null
	if kinds.is_empty(): get_tree().quit(); return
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
## The longest pictures while a place is built behind the shut door, and while the door opens on it.
func slowly(kinds: Array) -> void: # before each place the same time with nothing happening: what the PC does by itself does not count against it
	if kinds.is_empty(): kinds = Chamber.kinds()
	var idle := []
	var st: Stage = m.stage; Engine.time_scale = 1.0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 60; var over := 0; var base := 0.0
	m.mode = m.SCENE; m.you.enabled = false; st.stop(); st.active = true; st.done = true; st.id = "look"; st.D = Chamber.new(); st.D.room = m.room; st.add_child(st.D); st.base = Stage.look(STAND[0], STAND[1]); m.room.door_angle = 0.0
	var wait := func(sec: float) -> float: # the longest picture in that time, in ms
		var worst := 0; var t0 := Time.get_ticks_usec(); var last := t0
		while last - t0 < sec * 1e6: await get_tree().process_frame; var now := Time.get_ticks_usec(); worst = maxi(worst, now - last); last = now
		return worst / 1000.0
	while get_node_or_null("/root") and m.find_children("*", "", false, false).any(func(q: Node) -> bool: return q.get_script() and q.get_script().resource_path.ends_with("warm.gd")): await get_tree().process_frame
	base = await wait.call(2.0); print("@ rehearsal while loading: %s; the shut door alone: longest picture %.1f ms, pictures in memory %d MB" % [Chamber.mats.get("rehearsal", "none"), base, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576])
	for kind: String in kinds:
		if st.ch: st.ch.free(); st.ch = null
		var still: float = await wait.call(1.2); idle.append(still); var c := Chamber.new()
		st.ch = c; st.add_child(c); c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10)); st.T = 0.0; var t0 := Time.get_ticks_usec(); var last := t0; var build := 0; var n := 0
		c.build_slowly(kind, m.room)
		while not c.made: await get_tree().process_frame; var now := Time.get_ticks_usec(); build = maxi(build, now - last); n += 1; news(c, (now - last) / 1000.0, "building"); last = now
		var all := (Time.get_ticks_usec() - t0) / 1000.0; news(c, 0.0, ""); var shut: float = await wait.call(0.3); news(c, shut, "first seen"); st.spot_k = 1.0; create_tween().tween_property(m.room, "door_angle", 1.95, 0.9); var opened: float = await wait.call(1.5); m.room.door_angle = 0.0
		var top := maxf(shut, maxf(opened, build / 1000.0)); var bad := top > 60.0 and top > still * 1.5; over += int(bad); print("@ %-12s built in %5.0f ms over %3d pictures  longest: building %5.1f  first seen %5.1f  opening %5.1f  nothing happening %5.1f ms%s" % [kind, all, n, build / 1000.0, shut, opened, still, "  LONG" if bad else ""])
	print("SLOW ", "PASS" if over == 0 else "FAIL", "  %d of %d places have a picture longer than 60 ms and longer than one and a half times what this PC needs just now with the door shut (median %.0f, most %.0f ms)" % [over, kinds.size(), (func() -> float: idle.sort(); return idle[idle.size() / 2]).call(), idle.max()])
## What has come into the place since the last call. Told when that picture took long: this finds what the graphics card had to prepare.
var known := {}
var parts := {}
func news(c: Node, ms: float, when: String) -> void:
	var out := []
	for v: Node in c.find_children("*", "", true, false):
		if parts.has(v.get_instance_id()): continue
		parts[v.get_instance_id()] = true; var k := v.get_class()
		if v is GeometryInstance3D and not v is Label3D:
			var mesh: Mesh = v.mesh if v is MeshInstance3D else (v.multimesh.mesh if v is MultiMeshInstance3D and v.multimesh else null)
			if mesh: for i in mesh.get_surface_count(): var m: Material = v.get_active_material(i) if v is MeshInstance3D else (v.material_override if v.material_override else mesh.surface_get_material(i)); if m: k = R.key(m).get_file().left(150) + (" fmt %d" % mesh.surface_get_format(i) if mesh is ArrayMesh else ""); if not known.has(k): known[k] = true; out.append(k)
		if v is Light3D: k += " shadow %d picture %d size %d" % [int(v.shadow_enabled), int(v.light_projector != null), int(v.light_size > 0.0)]
		if not known.has(k): known[k] = true; out.append(k)
	if ms > 90.0: print("    %s %.0f ms, new: %s" % [when, ms, "  +  ".join(out) if out else "nothing"])
func used() -> Vector3: return Vector3(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)) / 1048576.0
func forget() -> void:
	Chamber.mats.clear(); Chamber.where.clear(); if Chamber.props: Chamber.props.free(); Chamber.props = null
	P.mats.clear()
	for i in 6: await get_tree().process_frame
func memory(kinds: Array) -> void:
	if kinds.is_empty(): kinds = Chamber.kinds()
	var st: Stage = m.stage; m.mode = m.SCENE; m.you.enabled = false; st.stop(); st.active = true; st.done = true; st.id = "look"; st.D = Chamber.new(); st.D.room = m.room; st.add_child(st.D); st.base = Stage.look(STAND[0], STAND[1])
	while m.find_children("*", "", false, false).any(func(q: Node) -> bool: return q.get_script() and q.get_script().resource_path.ends_with("warm.gd")): await get_tree().process_frame
	var ahead := used(); await forget(); var base := used(); print("@ level %d: with everything read ahead %.0f MB (pictures %.0f, shapes %.0f); without the places %.0f MB (pictures %.0f, shapes %.0f): all places together keep %.0f MB" % [Chamber.quality, ahead.x, ahead.y, ahead.z, base.x, base.y, base.z, ahead.x - base.x])
	var most := 0.0; var over := 0
	for kind: String in kinds:
		await forget(); var b := used(); var c := Chamber.new(); st.ch = c; st.add_child(c); c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10)); c.build(kind, m.room); m.room.door_angle = 1.95
		for i in 12: await get_tree().process_frame
		var a := used() - b; most = maxf(most, a.x); over += int(a.x > 250.0); print("@ %-12s adds %4.0f MB  pictures %4.0f  shapes %4.0f%s" % [kind, a.x, a.y, a.z, "  TOO MUCH" if a.x > 250.0 else ""]); m.room.door_angle = 0.0; st.ch = null; c.free()
	print("MEMORY ", "PASS" if over == 0 else "FAIL", "  level %d, %d places, the largest adds %.0f MB, %d add more than 250 MB" % [Chamber.quality, kinds.size(), most, over])
