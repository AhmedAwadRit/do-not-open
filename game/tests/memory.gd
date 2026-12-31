extends Node
## What the running game keeps in memory, and which pictures are the largest.   bash tools/gd.sh res://tests/memory.tscn -- --fresh q=2
func mb(x: float) -> float: return snappedf(x / 1048576.0, 0.1)
func say(what: String) -> void:
	print("%-22s video %7.1f  textures %7.1f  buffers %6.1f  engine %7.1f (peak %7.1f) MB" % [what, mb(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)), mb(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)), mb(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)), mb(OS.get_static_memory_usage()), mb(OS.get_static_memory_peak_usage())])
func _ready() -> void:
	Store.ephemeral = true; var q := 2
	for a in OS.get_cmdline_user_args(): if a.begins_with("q="): q = a.substr(2).to_int()
	say("empty"); var t0 := Time.get_ticks_msec(); var m: Node = load("res://main.tscn").instantiate(); say("scripts"); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	print("loaded in %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0)); m.tuning = false; say("menu"); m._quality(q); await get_tree().create_timer(1.0).timeout; m.title.leave(); m.begin(); await get_tree().create_timer(2.0).timeout; say("room, level %d" % q)
	if "levels" in OS.get_cmdline_user_args():
		for k: int in [0, 1, 2, 3, 0, 2]:
			var t1 := Time.get_ticks_msec(); m._quality(k); var took := Time.get_ticks_msec() - t1; m.you.place(Vector3(0.6, 0, 0.6), -1.57, -0.05); await get_tree().create_timer(1.5).timeout; say("level %d, %d ms" % [k, took])
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://level_%d.png" % k)
		print("PICTURES IN ", ProjectSettings.globalize_path("user://")); print("MEMORY finished"); get_tree().quit(); return
	var vp := get_viewport(); var e: Environment = m.room.env
	for t: Array in [["paper canvas", func() -> void: m.paper.vp.size = Vector2i(64, 64)], ["mirror", func() -> void: m.room.mir_vp.size = Vector2i(64, 64)], ["camera", func() -> void: m.room.cctv.size = Vector2i(64, 64)], ["monitor", func() -> void: m.room.mon.size = Vector2i(64, 64)],
		["edges (msaa)", func() -> void: vp.msaa_3d = Viewport.MSAA_DISABLED], ["edges (smaa)", func() -> void: vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED], ["fog", func() -> void: e.volumetric_fog_enabled = false], ["ssao", func() -> void: e.ssao_enabled = false], ["glow", func() -> void: e.glow_enabled = false], ["ssr", func() -> void: e.ssr_enabled = false],
		["shadow atlas", func() -> void: vp.positional_shadow_atlas_size = 256; m.room.cctv.positional_shadow_atlas_size = 256; m.room.mir_vp.positional_shadow_atlas_size = 256], ["bounced light", func() -> void: if m.room.gi: m.room.gi.data = null; m.room.gi.visible = false], ["window", func() -> void: vp.scaling_3d_scale = 0.25]]:
		t[1].call(); await get_tree().create_timer(0.4).timeout; say("without " + t[0])
	var rows := []; var sum := 0.0; _dir("res://assets", rows)
	for r: Array in rows: sum += r[0]
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); print(rows.size(), " pictures held, ", snappedf(sum, 0.1), " MB as files")
	for r: Array in rows.slice(0, 80): print("  %6.1f MB  %s" % [r[0], r[1]])
	print("MEMORY finished"); get_tree().quit()
func _dir(d: String, rows: Array) -> void:
	for f in ResourceLoader.list_directory(d):
		var p := d + "/" + f
		if f.ends_with("/"): _dir(d + "/" + f.trim_suffix("/"), rows)
		elif f.get_extension() in ["png", "jpg", "webp"] and ResourceLoader.has_cached(p):
			var t := load(p); var file := FileAccess.open(t.load_path, FileAccess.READ) if "load_path" in t else null; rows.append([file.get_length() / 1048576.0 if file else 0.0, "%s  %s" % [p.trim_prefix("res://assets/"), t.get_size() if t.has_method("get_size") else ""]])
