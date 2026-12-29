extends Node3D
## Pictures of the room without playing: godot --path game res://tests/look.tscn -- out_prefix [bulb] [notorch] [nomon]
var shots := [[Vector3(0.75, 1.62, 1.55), Vector3(-0.35, 1.05, -2)], [Vector3(-0.05, 1.60, -0.62), Vector3(-0.05, 0.98, -1.6)], [Vector3(-0.5, 1.62, -0.9), Vector3(0.15, 1.1, 2)], [Vector3(-1.5, 1.62, 0.0), Vector3(2.2, 1.0, -0.1)], [Vector3(1.5, 1.62, -0.2), Vector3(-2.2, 1.1, 0.15)]]
var i := 0
var wait := 0
var room: Room
var cam: Camera3D
var torch: Torch
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var rules := GameRules.new(); rules.start(); rules.state.light_switch = a.has("bulb"); rules.state.screen = not a.has("nomon")
	room = Room.new(); add_child(room); room.build(rules)
	var we := WorldEnvironment.new(); we.environment = room.env; add_child(we)
	cam = Camera3D.new(); cam.fov = 72; cam.cull_mask = 1; cam.near = 0.03; add_child(cam); cam.make_current()
	torch = Torch.new(); cam.add_child(torch); torch.build(room.item("flashlight")); torch.position = Vector3(0.17, -0.17, -0.32); torch.on = not a.has("notorch")
	print(RenderingServer.get_video_adapter_name(), " ", RenderingServer.get_current_rendering_method())
func _process(dt: float) -> void:
	if i >= shots.size(): get_tree().quit(); return
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST; get_viewport().scaling_3d_scale = minf(1.0, 900.0 / get_viewport().size.y)
	cam.position = shots[i][0]; cam.look_at(shots[i][1]); torch.update(dt, room.t); pass
	room.sync(dt, cam); wait += 1
	if wait > 50:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image(); img.save_png(OS.get_cmdline_user_args()[0] + str(i) + ".png"); wait = 0; i += 1
		if i == shots.size(): print("FPS ", Engine.get_frames_per_second())
