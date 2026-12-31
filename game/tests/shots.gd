extends Node
## Drives the real game from the command line and saves pictures.
## godot --path game res://tests/shots.tscn -- --fresh out=DIR start wait=1 act=lightswitch shot=bulb
var m: Node
func _ready() -> void:
	Store.ephemeral = true
	var ws := Vector2i(1600, 900) # the project opens maximised; pictures need a fixed, cheap size: size=1920x1080 changes it
	for a in OS.get_cmdline_user_args(): if a.begins_with("size="): ws = Vector2i(a.substr(5).get_slice("x", 0).to_int(), a.get_slice("x", 1).to_int())
	get_window().mode = Window.MODE_WINDOWED; get_window().size = ws
	m = load("res://main.tscn").instantiate()
	if not "mode" in m: printerr("SCRIPT ERROR: main.gd does not compile, see above"); get_tree().quit(1); return
	m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(2); await get_tree().create_timer(0.5).timeout
	var out := "user://shots"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"): continue
		var k := a.get_slice("=", 0); var v := a.substr(k.length() + 1) if a.contains("=") else ""
		match k:
			"out": out = v
			"start": m.title.leave(); m.begin(); await get_tree().create_timer(0.8).timeout
			"wait": await get_tree().create_timer(v.to_float()).timeout
			"place": var f := v.split_floats(","); m.you.place(Vector3(f[0], 0, f[1]), f[2], f[3])
			"aim": var f := v.split_floats(","); m.aim = Vector2(f[0], f[1])
			"eye": var f := v.split_floats(","); m.stage.active = false; m.you.free = true; m.you.cam.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(f[3])) * Basis(Vector3.RIGHT, deg_to_rad(f[4])), Vector3(f[0], f[1], f[2])); m.you.cam.fov = f[5] if f.size() > 5 else 70.0 # an eye anywhere: x,y,z, degrees round (0 north, 90 west), degrees up
			"afoot": m.you.free = false
			"lift": m.room.lift_force = v.to_float(); m.room.k.lift = v.to_float()
			"mon": var p := v.split(","); var mo: Dictionary = m.g.state.mon; mo.card = p[0]; mo.prog = p[1]; mo.view = "prog" if p[1] else "cam"; mo.k = [int(p[2]), int(p[3]), int(p[4])]
			"subs": m.ui.pad.visible = v == "1"; m.ui.cap.visible = v == "1"
			"buy": m.g.state.vend.credit += 1; m.g.act("vending", v[0]); m.g.act("vending", v[1])
			"effect": m.g.effect(v.get_slice(":", 0), v.get_slice(":", 1).to_int())
			"once": m.g.state.once[v.get_slice(":", 0)] = v.get_slice(":", 1).to_int()
			"tag": m.g.state.tags[v] = true
			"lockeropen": m.g.state.locker.open = v == "1"
			"open": m.g.state.safe.open = true; m.g.state.painting = true
			"crouch": m.low = v == "1"; m.you.crouch(m.low); await get_tree().create_timer(0.6).timeout
			"bright": m.room.env.ambient_light_energy = v.to_float(); m.room.env.ambient_light_color = Color.WHITE # to look at shapes, not at the mood
			"look": print("@LOOK ", v, " ", m.you.pick().get("id", "-"), " eye %.2f" % m.you.cam.global_position.y)
			"act": var p := v.split(":"); m.g.act(p[0], null if p.size() < 2 else (p[1].to_float() if p[1].is_valid_float() else p[1])) 
			"walk": # steps in the language of core/walkthroughs.gd: "walk=do p_pc_cal; knobs 2,7,4"; "@CAL" stands for its snippets
				var w := load("res://core/walkthroughs.gd"); var c: Dictionary = w.get_script_constant_map()
				if v.begins_with("@"): v = c["_" + v.substr(1).get_slice(";", 0)] + v.substr(v.find(";") if v.contains(";") else v.length())
				for label in w.expand(v, m.g): var verb: String = label.get_slice(" ", 0); var bad: String = w._run(m.g, verb, label.substr(verb.length() + 1)); if bad != "": print("ERROR walk ", label, ": ", bad); break
			"monpng": await RenderingServer.frame_post_draw; m.room.mon.get_texture().get_image().save_png(out + "/" + v + ".png")
			"give": m.g.give(v); m.g.state.held = v
			"focus": m.you.focus(v)
			"end": m.g.start(); m.mode = m.PLAY; m.g.end(v, true)
			"skip": m.stage.skip()
			"paperpng": m.paper.vp.get_texture().get_image().save_png(out + "/paper.png"); for mi: MeshInstance3D in m.paper.find_children("*", "MeshInstance3D", true, false): print(mi.name, " ", mi.get_surface_override_material(0), " ", mi.mesh.surface_get_material(0).resource_name, " mine ", m.paper.mat, " uv ", mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].slice(0, 6) if mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV] else "none")
			"fx": m.ui.set_fx(v.get_slice(":", 0), v.get_slice(":", 1).to_float())
			"bench":
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var id := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true)
				for i in 40: await get_tree().process_frame
				var t0 := Time.get_ticks_usec(); var gpu := 0.0
				for i in 120: await get_tree().process_frame; gpu += RenderingServer.viewport_get_measured_render_time_gpu(id)
				print("BENCH %s  frame %.1f ms  gpu %.1f ms  size %s x %.2f" % [v, (Time.get_ticks_usec() - t0) / 120000.0, gpu / 120.0, get_viewport().size, get_viewport().scaling_3d_scale], "  script %.1f ms  physics %.1f ms  render cpu %.1f + setup %.1f ms  draws %d" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, RenderingServer.viewport_get_measured_render_time_cpu(id), RenderingServer.get_frame_setup_time_cpu(), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
			"still": m.title.still = v.to_float()
			"flash": m.g.state.flash = v == "1"
			"freeze": m.mode = m.PAUSE
			"read":
				for e in m.you.ink.list:
					if e.id == v: var o: Node3D = e.node; m.stage.active = false; m.you.free = true; var n: Vector3 = o.global_basis.z.normalized(); var c: Vector3 = o.global_position; m.you.cam.global_transform = Transform3D(Basis(), c + n * 0.55 + Vector3(0, 0.05, 0)).looking_at(c, Vector3.UP if absf(n.y) < 0.9 else Vector3.FORWARD); m.you.cam.fov = 62; break
			"where": var o: Node3D = m.room.n[v]; print("AT ", v, " ", o.global_position, " z ", o.global_basis.z, " x ", o.global_basis.x, " box ", m.room._aabb(o))
			"hud": m.ui.pad.visible = v == "1"
			"hands": m.you.rig.visible = v == "1"
			"ink": m.you.ink.all = v.to_float()
			"lock": m.g.state.locker.open = true
			"set": var p := v.split(":"); m.g.state[p[0]] = str_to_var(p[1])
			"press": m.primary(); m.release()
			"call": m.call(v)
			"q": m._quality(v.to_int())
			"shot": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/" + v + ".png"); print("shot ", v)
	print("done"); get_tree().quit()
