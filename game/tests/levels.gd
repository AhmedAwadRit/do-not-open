extends Node
## Measures the four levels in the real game, from five places, and writes a table.
## bash tools/gd.sh res://tests/levels.tscn -- --fresh out=ABS.csv size=1920x1080 [q=0,1,2,3] [paced]      nothing else may run on the card meanwhile
## paced: with the pace keeper at work, as the player has it; each place gets five seconds to settle, and the table says how much smaller the picture is drawn then
const PLACES := [["desk", 0.0, -0.4, 0.0, -0.25], ["whole room", 0.75, 1.45, 0.25, -0.12], ["vending machine", 0.6, 0.6, -1.57, -0.05], ["lift and mirror", 0.2, 0.4, 1.45, -0.05], ["door", 0.0, 0.7, 3.14, -0.05]]
func _ready() -> void:
	Store.ephemeral = true; var size := Vector2i(1920, 1080); var out := ""; var qs := [0, 1, 2, 3]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("size="): size = Vector2i(a.get_slice("=", 1).get_slice("x", 0).to_int(), a.get_slice("x", 1).to_int())
		elif a.begins_with("out="): out = a.substr(4)
		elif a.begins_with("q="): qs = Array(a.substr(2).split(",")).map(func(x): return int(x))
	var paced := "paced" in OS.get_cmdline_user_args(); get_window().mode = Window.MODE_WINDOWED; get_window().borderless = true; get_window().position = Vector2i.ZERO; get_window().size = size
	var t0 := Time.get_ticks_msec(); var m: Node = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	var ready := (Time.get_ticks_msec() - t0) / 1000.0; m.tuning = false; m.title.leave(); m.begin(); await get_tree().create_timer(1.0).timeout; m.stage.skip()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var vp := get_viewport(); var id := vp.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true)
	var rows := PackedStringArray(["level;place;median ms;slowest of 100 ms;card ms;pictures a second;draws;video memory MB;drawn at"])
	print("ready after %.1f s, %s, window %s" % [ready, RenderingServer.get_video_adapter_name(), size])
	for q: int in qs:
		m._quality(q); m.pace.reset(); m.paced = paced; await get_tree().create_timer(1.5).timeout
		for p: Array in PLACES:
			m.you.place(Vector3(p[1], 0, p[2]), p[3], p[4]); await get_tree().create_timer(5.0 if paced else 0.8).timeout
			var ms := []; var gpu := []; var last := Time.get_ticks_usec()
			for i in 240: await get_tree().process_frame; var now := Time.get_ticks_usec(); ms.append((now - last) / 1000.0); last = now; gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
			ms.sort(); gpu.sort(); var mid: float = ms[120]
			rows.append("%s;%s;%.1f;%.1f;%.1f;%.0f;%d;%.0f;%d x %d" % [["Low", "Medium", "High", "Ultra"][q], p[0], mid, ms[237], gpu[120], 1000.0 / mid, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0, roundi(size.x * vp.scaling_3d_scale), roundi(size.y * vp.scaling_3d_scale)]); print(rows[-1])
	print("textures %.0f MB, buffers %.0f MB, engine memory %.0f MB" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0, OS.get_static_memory_usage() / 1048576.0])
	if out: FileAccess.open(out, FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	print("LEVELS finished"); get_tree().quit()
