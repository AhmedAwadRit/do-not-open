extends Node
## Plays every ending through its own walkthrough in the real room and keeps three pictures of each.
## godot --path game --resolution 640x360 res://tests/endings.tscn -- --fresh out=DIR [from=0] [to=156] [only=a,b,c] [level=1]
func _ready() -> void:
	Store.ephemeral = true; var out := "user://endings"; var a := 0; var b := 999; var only := PackedStringArray(); var speed := 3.0; var level := 1
	for x in OS.get_cmdline_user_args():
		var v := x.get_slice("=", 1)
		if x.begins_with("out="): out = v
		elif x.begins_with("from="): a = v.to_int()
		elif x.begins_with("to="): b = v.to_int()
		elif x.begins_with("only="): only = v.split(",")
		elif x.begins_with("speed="): speed = v.to_float()
		elif x.begins_with("level="): level = v.to_int()
	var m: Node = load("res://main.tscn").instantiate()
	if not "mode" in m: printerr("!! main.gd does not compile, see the errors above"); get_tree().quit(1); return
	m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(level); AudioServer.set_bus_mute(0, true); await get_tree().create_timer(0.3).timeout; m.title.leave(); Engine.time_scale = speed
	var list: Array = GameRules._Endings.LIST
	for i in list.size():
		var id: String = list[i].id
		if (only.size() and id not in only) or (only.is_empty() and (i < a or i >= b)): continue
		printerr("@@ ", id); m.g.save = {}; m.g.reset(); m.begin(); await get_tree().process_frame
		var bad := ""
		m.g.tick(Walkthroughs.lead_in(id))
		for step in Walkthroughs.compile(id, m.g):
			if m.g.state.over and step.verb != "start": break
			bad = step.run.call()
			if bad: printerr("  !! ", id, " at ", step.label, ": ", bad); break
		if not m.g.state.over or m.ending.get("id") != id: printerr("  !! ", id, " did not end, got ", m.ending.get("id")); continue
		var shots := []; var next := 0.0; var wall := Time.get_ticks_msec()
		while m.mode == m.SCENE and Time.get_ticks_msec() - wall < 30000:
			await RenderingServer.frame_post_draw
			if m.stage.T >= next: next = m.stage.T + 0.45; var im := get_viewport().get_texture().get_image(); im.resize(480, 270, Image.INTERPOLATE_BILINEAR); shots.append(im)
		if m.mode == m.SCENE: printerr("  !! ", id, " never reached its report"); m.stage.skip()
		printerr("  T ", snappedf(m.stage.T, 0.1), " frames ", shots.size())
		if shots.is_empty(): await get_tree().create_timer(3.0).timeout; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(480, 270); shots.append(im)
		for k in 3: shots[int(roundf((shots.size() - 1) * [0.38, 0.72, 1.0][k]))].save_png("%s/%s_%d.png" % [out, id, k])
	printerr("@@ finished"); get_tree().quit()
