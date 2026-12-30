extends Node
## What each effect costs, measured one at a time against everything on, back and forth so that other programs do not decide the result.
## godot --path game res://tests/cost.tscn -- --fresh q=3
var m: Node
func _ready() -> void:
	Store.ephemeral = true; get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1280, 720); m = load("res://main.tscn").instantiate()
	if not "mode" in m: printerr("SCRIPT ERROR: main.gd does not compile, see above"); get_tree().quit(1); return
	m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	var q := 3; var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("q="): q = a.substr(2).to_int()
		elif a.begins_with("only="): only = a.substr(5).split(",")
	m.tuning = false; m.title.leave(); m.begin(); m._quality(q); m.you.place(Vector3(0.75, 0, 1.45), 0.25, -0.12); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); m.you.set_process(false); await get_tree().create_timer(3.0).timeout
	var e: Environment = m.room.env; var vp := get_viewport(); var id := vp.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); RenderingServer.viewport_set_measure_render_time(m.room.cctv.get_viewport_rid(), true); RenderingServer.viewport_set_measure_render_time(m.room.mir_vp.get_viewport_rid(), true)
	var r: Room = m.room; var tr: Torch = m.you.torch
	var T := [["bounced light", func(on): if r.gi: r.gi.visible = on], ["half-size bounced light", func(on): RenderingServer.gi_set_use_half_resolution(not on)], ["fog", func(on): e.volumetric_fog_enabled = on], ["ssao", func(on): e.ssao_enabled = on], ["ssil", func(on): e.ssil_enabled = on and q >= 3], ["reflections", func(on): e.ssr_enabled = on], ["glow", func(on): e.glow_enabled = on],
		["msaa", func(on): vp.msaa_3d = Viewport.MSAA_4X if on else Viewport.MSAA_DISABLED], ["fine bounced light", func(on): RenderingServer.voxel_gi_set_quality(RenderingServer.VOXEL_GI_QUALITY_HIGH if on else RenderingServer.VOXEL_GI_QUALITY_LOW)], ["soft shadow edges", func(on): RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if on else RenderingServer.SHADOW_QUALITY_HARD)], ["wide shadow edges", func(on): tr.hot.light_size = 0.018 if on else 0.0; r.light_bulb.light_size = 0.035 if on else 0.0], ["torch pattern", func(on): tr.hot.light_projector = load("res://assets/tex/beam.png") if on else null], ["torch shadow", func(on): tr.hot.shadow_enabled = on], ["monitor shadow", func(on): r.light_monitor.shadow_enabled = on], ["monitor light", func(on): r.light_monitor.light_cull_mask = 0xFFFFF if on else 0], ["surface detail", func(on): RenderingServer.global_shader_parameter_set("detail_amount", 1.0 if on else 0.0)],
		["camera picture", func(on): r.cctv_every = 0.04 if on else 9999.0; r.cctv_wait = 0.0 if on else 9999.0], ["dust", func(on): r.motes.visible = on], ["mirror", func(on): r.mir_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED]]
	print("size %s x %.2f, quality %d, %s" % [vp.size, vp.scaling_3d_scale, q, RenderingServer.get_video_adapter_name()])
	for t in T:
		if only.size() and not Array(only).any(func(o): return t[0].contains(o)): continue
		var a := []; var b := []
		for k in 2: t[1].call(true); a.append(await _ms(id)); t[1].call(false); b.append(await _ms(id))
		t[1].call(t[0] != "fine bounced light"); a.sort(); b.sort(); print("%-24s on %6.1f  off %6.1f  costs %6.1f ms" % [t[0], a[0], b[0], a[0] - b[0]])
	print("camera picture itself %.1f ms, mirror itself %.1f ms, draws %d" % [RenderingServer.viewport_get_measured_render_time_gpu(m.room.cctv.get_viewport_rid()), RenderingServer.viewport_get_measured_render_time_gpu(m.room.mir_vp.get_viewport_rid()), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]); get_tree().quit()
func _ms(id: RID) -> float:
	for i in 4: await get_tree().process_frame
	var s := []
	for i in 5: await get_tree().process_frame; s.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
	s.sort(); return s[1]
