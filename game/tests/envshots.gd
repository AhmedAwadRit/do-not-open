extends Node
## Pictures of the room's own objects, from any side, in the real game and its real light.
## bash tools/gd.sh --windowed --resolution 1280x720 res://tests/envshots.tscn -- --fresh out=DIR eye=x,y,z,tx,ty,tz,fov shot=name ...
## Quality 2 on purpose: two pictures runs may share the card (see tools/gd.sh).
## eye: camera and target in metres. torch=0/1, bulb=0/1, bolts=0..1 (how far they are drawn), door=radians, set=key:value, wait=seconds, spin=NODE,distance,height,name (three sides of one object)
var m: Node
func _look(f: PackedFloat64Array) -> void:
	m.stage.active = false; m.you.free = true; m.you.cam.fov = f[6] if f.size() > 6 else 60.0
	m.you.cam.global_transform = Transform3D(Basis(), Vector3(f[0], f[1], f[2])).looking_at(Vector3(f[3], f[4], f[5]), Vector3.UP if absf(f[3] - f[0]) + absf(f[5] - f[2]) > 0.02 else Vector3.FORWARD)
func _save(path: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(path, 0.93); print("shot ", path.get_file())
## How the bolt work moves: k 0 = locked, 1 = drawn. The crank leads by its slack, then all three bars go together.
func _bolts(k: float) -> void:
	var n: Dictionary = m.room.n
	if not n.has("crank"): return
	var a := 1.89 * k; m.room._turn("crank", Vector3.BACK, a); m.room._turn("wheel", Vector3.BACK, a * 1.6)
	for i in range(1, 4): m.room._shift("bolt_%d" % i, Vector3(-0.045 * a, 0, 0))
func _ready() -> void:
	Store.ephemeral = true
	get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1280, 720)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(2); m.title.leave(); m.begin(); await get_tree().create_timer(0.8).timeout
	m.stage.skip(); m.ui.visible = false # pictures of things, without captions
	for q: Node in m.you.rig.find_children("*", "GeometryInstance3D", true, false): q.layers = 0; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # the hands go, the torch's light stays
	var out := "user://shots"; var bolts := -1.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"): continue
		var k := a.get_slice("=", 0); var v := a.substr(k.length() + 1) if a.contains("=") else ""
		match k:
			"out": out = v
			"q": m._quality(v.to_int())
			"wait": await get_tree().create_timer(v.to_float()).timeout
			"eye": _look(v.split_floats(",")); await get_tree().create_timer(0.35).timeout
			"torch": m.g.state.flash = v == "1"; await get_tree().create_timer(0.3).timeout
			"bulb":
				if (v == "1") != bool(m.g.state.light_switch): m.g.act("lightswitch", null); await get_tree().create_timer(0.8).timeout
			"door": m.room.door_angle = v.to_float()
			"bolts": bolts = v.to_float()
			"set": var p := v.split(":"); m.g.state[p[0]] = str_to_var(p[1]); await get_tree().create_timer(0.9).timeout
			"call": m.call(v)
			"spin":
				var p := v.split(","); var o: Node3D = m.room.n[p[0]]; var b: AABB = m.room._aabb(o); var c: Vector3 = o.global_transform * b.get_center(); var r := p[1].to_float(); var h := p[2].to_float(); var face := (Vector3(0, c.y, 0) - c).normalized()
				for i in 3:
					var d := face.rotated(Vector3.UP, [-0.9, 0.0, 0.9][i]) * r + Vector3(0, h, 0); _look(PackedFloat64Array([c.x + d.x, c.y + d.y, c.z + d.z, c.x, c.y, c.z, 50.0])); await get_tree().create_timer(0.3).timeout; await _save("%s/%s_%s.jpg" % [out, p[3], "abc"[i]])
			"shot":
				if bolts >= 0.0: _bolts(bolts)
				await _save(out + "/" + v + ".jpg")
	print("done"); get_tree().quit()
