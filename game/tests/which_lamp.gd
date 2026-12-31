extends Node
## Which lamp lights a spot? Puts you somewhere, switches every lamp off in turn and says how much darker the spot in the picture gets.
## bash tools/gd.sh --windowed --resolution 1600x935 res://tests/which_lamp.tscn -- --fresh place=x,z,yaw,pitch spot=x,y,w,h
func _ready() -> void:
	Store.ephemeral = true; var pl := [0.0, 1.0, 0.0, 0.0]; var r := Rect2i(700, 400, 100, 100); var q := 2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("place="): pl = Array(a.substr(6).split_floats(","))
		elif a.begins_with("spot="): var f := a.substr(5).split_floats(","); r = Rect2i(int(f[0]), int(f[1]), int(f[2]), int(f[3]))
		elif a.begins_with("q="): q = a.substr(2).to_int()
	get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1600, 935); var m: Node = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(q); m.title.leave(); m.begin(); await sec(3.0); m.you.place(Vector3(pl[0], 0, pl[1]), pl[2], pl[3]); await sec(2.0); m.mode = m.PAUSE; m.set_process(false); m.room.set_process(false)
	var base := await light(r); print("LAMP all on: ", base)
	for l: Node3D in m.find_children("*", "Light3D", true, false) + m.find_children("*", "VoxelGI", true, false):
		if not l.is_visible_in_tree(): continue
		l.visible = false; var v := await light(r); l.visible = true
		if absf(v - base) > 0.01: print("LAMP without %s %s at %s: %.3f" % [l.get_class(), l.name, l.global_position, v])
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): # the light in the voxels, and what they hold
		for d: Array in [["plain", 0], ["albedo", Viewport.DEBUG_DRAW_VOXEL_GI_ALBEDO], ["lighting", Viewport.DEBUG_DRAW_VOXEL_GI_LIGHTING], ["emission", Viewport.DEBUG_DRAW_VOXEL_GI_EMISSION], ["buffer", Viewport.DEBUG_DRAW_GI_BUFFER]]: get_viewport().debug_draw = d[1]; await light(r); get_viewport().get_texture().get_image().save_png(a.substr(4) + "/" + d[0] + ".png")
		get_viewport().debug_draw = Viewport.DEBUG_DRAW_DISABLED
	for a in OS.get_cmdline_user_args(): if a.begins_with("try="): # try=indirect:bias:normal_bias:energy,...  one picture for each
		var n := 0
		for t: String in a.substr(4).split(","):
			var f := t.split_floats(":"); m.you.torch.hot.light_indirect_energy = f[0]; var d: VoxelGIData = m.room.gi.data; d.bias = f[1]; d.normal_bias = f[2]; d.energy = f[3]; await sec(0.3); print("LAMP ", t, " spot ", await light(r), " whole ", await light(Rect2i(0, 0, 1600, 935)))
			for o in OS.get_cmdline_user_args(): if o.begins_with("out="): get_viewport().get_texture().get_image().save_png(o.substr(4) + "/try%d.png" % n)
			n += 1
	m.room.env.glow_enabled = false; print("LAMP without glow: ", await light(r)); print("LAMP finished"); get_tree().quit()
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func light(r: Rect2i) -> float:
	for i in 8: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image().get_region(r); im.resize(1, 1, Image.INTERPOLATE_LANCZOS); im = im.duplicate(); return im.get_pixel(0, 0).get_luminance()
