extends Node
## Drives the real game from the command line and saves pictures.
## godot --path game res://tests/shots.tscn -- --fresh out=DIR start wait=1 act=lightswitch shot=bulb
var m: Node
func _ready() -> void:
	Store.ephemeral = true
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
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
			"act": var p := v.split(":"); m.g.act(p[0], null if p.size() < 2 else (p[1].to_float() if p[1].is_valid_float() else p[1])) 
			"give": m.g.give(v); m.g.state.held = v
			"focus": m.you.focus(v)
			"end": m.g.start(); m.mode = m.PLAY; m.g.end(v)
			"skip": m.stage.skip()
			"paperpng": m.paper.vp.get_texture().get_image().save_png(out + "/paper.png"); for mi: MeshInstance3D in m.paper.find_children("*", "MeshInstance3D", true, false): print(mi.name, " ", mi.get_surface_override_material(0), " ", mi.mesh.surface_get_material(0).resource_name, " mine ", m.paper.mat, " uv ", mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].slice(0, 6) if mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV] else "none")
			"fx": m.ui.set_fx(v.get_slice(":", 0), v.get_slice(":", 1).to_float())
			"lock": m.g.state.locker.open = true
			"set": var p := v.split(":"); m.g.state[p[0]] = str_to_var(p[1])
			"press": m.primary(); m.release()
			"call": m.call(v)
			"q": m._quality(v.to_int())
			"shot": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/" + v + ".png"); print("shot ", v)
	print("done"); get_tree().quit()
