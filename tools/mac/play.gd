extends Node
## Plays the finished game on a Mac and writes down and photographs what it sees. tools/mac/try.sh starts it from the disk; it is never part of the game.
## OUT: folder for the pictures.  LEVELS: 0,1,2  ENDS: ids
var m: Node; var out := OS.get_environment("OUT"); var bad := 0
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func say(what: String, ok: bool) -> void: print("GOOD  " if ok else "BAD   ", what); bad += int(not ok)
func shot(n: String) -> void: await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(960, 600, Image.INTERPOLATE_BILINEAR); im.save_jpg("%s/%s.jpg" % [out, n], 0.85)
func key(c: int, cmd := false, down := true) -> void: var e := InputEventKey.new(); e.physical_keycode = c as Key; e.keycode = c as Key; e.pressed = down; e.meta_pressed = cmd; e.set_meta("test", 1); m._input(e)
func pan(d: float, n := 8) -> void: for i in n: var e := InputEventPanGesture.new(); e.delta = Vector2(0, d / n); e.set_meta("test", 1); m._input(e); await get_tree().process_frame
func _ready() -> void:
	if OS.has_environment("FAKEMAC"): Keys.mac = true; Keys.now = Keys.standard() # to try this script elsewhere
	Store.ephemeral = true; var RS := RenderingServer; var t0 := Time.get_ticks_msec(); m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	print("ready after ", (Time.get_ticks_msec() - t0) / 1000.0, " s on ", RS.get_video_adapter_name(), ", ", RS.get_current_rendering_driver_name(), " ", RS.get_video_adapter_api_version(), ", kind ", RS.get_video_adapter_type(), ", first level ", m._level(), ", s3tc ", OS.has_feature("s3tc"), ", arm64 ", OS.has_feature("arm64"), ", window ", DisplayServer.window_get_size(), ", sound ", AudioServer.get_output_device(), ", data ", OS.get_user_data_dir())
	m.tuning = false; await sec(3.0); await shot("menu"); print("the card says ", m.pace.cost(), " ms")
	m.title.leave(); m.begin(); m.intro = 0.0; await sec(2.0)
	for q: String in OS.get_environment("LEVELS").split(",", false):
		m._quality(int(q)); await sec(4.0); var n := 0; var a := Time.get_ticks_msec()
		for v: Array in [[Vector3(0.0, 0, 0.6), 0.0, -0.12], [Vector3(0.9, 0, 1.2), 0.6, -0.1], [Vector3(-0.9, 0, -0.5), -2.6, -0.1]]: m.you.place(v[0], v[1], v[2]); await sec(1.2); await shot("level%s_%d" % [q, n]); n += 1
		print("level ", q, ": card ", snappedf(m.pace.cost(), 0.1), " ms, ", Performance.get_monitor(Performance.TIME_FPS), " pictures a second, card MB ", RS.get_rendering_info(RS.RENDERING_INFO_VIDEO_MEM_USED) >> 20, ", free MB ", int(OS.get_memory_info().get("available", 0)) >> 20, ", ", Time.get_ticks_msec() - a, " ms")
	m._quality(0); await sec(1.0)
	# what is different on a Mac
	say("Ctrl does not crouch", Keys.of(KEY_CTRL) == "" and Keys.of(KEY_C) == "crouch"); say("graphics read the PC's pictures", OS.has_feature("s3tc") or DisplayServer.get_name() == "headless")
	m.g.state.inv = ["mug", "axe", "key"]; m.g.state.held = null; await sec(0.5); await pan(1.6); var one = m.g.state.held; await sec(0.5); await pan(1.6); say("two fingers go through the pockets: %s, %s" % [one, m.g.state.held], one != null and m.g.state.held != one)
	await sec(0.5); var was: float = m.room.k.get("dial_to", 0.0); m.you.focus_id = "safe"; await pan(6.0, 30); say("two fingers turn the dial: %s to %s" % [was, m.room.k.get("dial_to", 0.0)], m.room.k.get("dial_to", 0.0) != was); m.you.focus_id = ""
	m.g.state.inv = []; m.g.state.held = null; await sec(0.3); key(KEY_J, true); await sec(0.3); say("Cmd+J opens nothing", m.mode == m.PLAY); key(KEY_J); await sec(1.2); say("J opens the journal", m.mode == m.PAUSE); await shot("journal"); key(KEY_J); key(KEY_J, false, false); await sec(0.8)
	if m.mode == m.PAUSE: key(KEY_ESCAPE); await sec(0.6)
	var mode := DisplayServer.window_get_mode(); m.testing = false; key(KEY_F, true); m.testing = true; await sec(4.0); say("Cmd+F changes the window: %d to %d, %s" % [mode, DisplayServer.window_get_mode(), DisplayServer.window_get_size()], DisplayServer.window_get_mode() != mode); await shot("window"); m.testing = false; key(KEY_F, true); m.testing = true; await sec(3.0)
	for id: String in OS.get_environment("ENDS").split(",", false):
		m.g.save = {}; m.g.reset(); m.begin(); await get_tree().process_frame; m.g.tick(Walkthroughs.lead_in(id)); var no := ""
		for step in Walkthroughs.compile(id, m.g):
			if m.g.state.over and step.verb != "start": break
			no = step.run.call()
			if no: break
		var a := Time.get_ticks_msec(); var k := 0
		while m.mode == m.SCENE and Time.get_ticks_msec() - a < 60000:
			if m.stage.T > 1.5 + k * 2.5 and k < 4: await shot("end_%s_%d" % [id, k]); k += 1
			await get_tree().process_frame
		say("ending %s %s" % [id, no], m.mode == m.CARD); await sec(1.0); await shot("end_%s_report" % id)
	print("PLAY finished, ", bad, " bad"); m._out()
