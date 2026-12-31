extends Node
## What each line of the settings form costs: every one alone is put one step lower than its level.
## bash tools/alone.sh GODOT --path game res://tests/options.tscn -- --fresh q=3
func _ready() -> void:
	Store.ephemeral = true; var q := 3
	for a in OS.get_cmdline_user_args(): if a.begins_with("q="): q = a.substr(2).to_int()
	get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1920, 1080)
	var m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m.title.leave(); m.begin(); m._quality(q); m.you.place(Vector3(0.75, 0, 1.45), 0.25, -0.12); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); await get_tree().create_timer(4.0).timeout
	var id := get_viewport().get_viewport_rid(); var ci: RID = m.room.cctv.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); RenderingServer.viewport_set_measure_render_time(ci, true)
	var base: Array = await say("level %d as it is" % q, id, ci)
	for k in ["shadows", "torch", "light", "ao", "reflections", "fog", "fx", "textures", "aa"]:
		m.sett[k] = q - 1; m._quality(q); await get_tree().create_timer(1.0).timeout; var a: Array = await say(k + " lower", id, ci); print("%46s saves %.1f ms" % ["", base[0] - a[0]]); m.sett[k] = -1
	m._quality(q); await get_tree().create_timer(1.0).timeout; await say("again as it is", id, ci)
	if q > 0: m._quality(q - 1); await get_tree().create_timer(2.0).timeout; await say("level %d" % (q - 1), id, ci)
	print("OPTIONS finished"); get_tree().quit()
func say(what: String, id: RID, ci: RID) -> Array:
	var g := []; var w := []; var last := Time.get_ticks_usec(); var t := 0
	while g.size() < 20 or t < 1500000 and g.size() < 90: await get_tree().process_frame; var now := Time.get_ticks_usec(); w.append((now - last) / 1000.0); t += now - last; last = now; g.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
	g.sort(); w.sort(); print("%-20s a picture every %5.1f ms, card %5.1f ms, camera %4.1f ms, memory %d MB" % [what, w[w.size() / 2], g[g.size() / 2], RenderingServer.viewport_get_measured_render_time_gpu(ci), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576]); return [g[g.size() / 2]]
