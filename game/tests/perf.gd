extends Node3D
## Where the milliseconds go: godot --path game res://tests/perf.tscn
var room: Room
var cam: Camera3D
var torch: Torch
var rows := []
var off := [
	["all on", func(): pass], ["no cctv", func(): room.cctv_every = 9999.0; room.cctv_wait = 9999.0], ["no fog", func(): room.env.volumetric_fog_enabled = false], ["no ssao", func(): room.env.ssao_enabled = false], ["no glow", func(): room.env.glow_enabled = false],
	["msaa off", func(): get_viewport().msaa_3d = Viewport.MSAA_DISABLED], ["no monitor shadow", func(): room.light_monitor.shadow_enabled = false], ["torch hard shadow", func(): torch.hot.light_size = 0.0], ["no torch shadow", func(): torch.hot.shadow_enabled = false], ["no monitor light", func(): room.light_monitor.visible = false; room.k.nomon = true], ["no fills", func(): room.light_term.visible = false; room.light_vend.visible = false; torch.bounce.visible = false; torch.spill.light_energy = 0.0]]
func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var rules := GameRules.new(); rules.start()
	room = Room.new(); add_child(room); room.build(rules)
	var we := WorldEnvironment.new(); we.environment = room.env; add_child(we)
	cam = Camera3D.new(); cam.fov = 72; cam.cull_mask = 1; cam.near = 0.03; add_child(cam); cam.make_current(); cam.position = Vector3(0.75, 1.62, 1.55); cam.look_at(Vector3(-0.35, 1.05, -2))
	torch = Torch.new(); cam.add_child(torch); torch.build(room.item("flashlight")); torch.position = Vector3(0.17, -0.17, -0.32)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true); RenderingServer.viewport_set_measure_render_time(room.cctv.get_viewport_rid(), true)
	for i in 20: await get_tree().process_frame
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST; get_viewport().scaling_3d_scale = 900.0 / get_viewport().size.y
	for o in off:
		o[1].call()
		for i in 30: await get_tree().process_frame
		var gpu := 0.0; var cpu := 0.0; var t0 := Time.get_ticks_usec()
		for i in 60:
			await get_tree().process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()); cpu += RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid())
		print("%-20s frame %5.1f ms   gpu %5.1f   cpu %5.1f" % [o[0], (Time.get_ticks_usec() - t0) / 60000.0, gpu / 60.0, cpu / 60.0])
	print("size ", get_viewport().size, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " objects ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
	get_tree().quit()
func _process(dt: float) -> void:
	if not torch: return
	var t0 := Time.get_ticks_usec(); torch.update(dt, room.t); room.sync(dt, cam); room.k.sync_ms = (Time.get_ticks_usec() - t0) / 1000.0
	if room.k.has("nomon"): room.light_monitor.visible = false
