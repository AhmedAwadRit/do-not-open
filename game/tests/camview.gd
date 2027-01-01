extends Node
## What the security cameras and the mirror show of you, large: bash tools/gd.sh --windowed --resolution 640x360 res://tests/camview.tscn -- --fresh out=DIR
var m: Node; var out := "user://camview"
const SHORT := [["side", 0.0, 0.0, null, {}], ["mug", 0.0, 0.0, "back", {hold = "mug", flash = false}], ["lamp", 0.3, 0.0, "back", {hold = "torch"}], ["lowmug", 0.0, 0.0, "back", {hold = "mug", low = true}], ["axe", 0.8, 0.0, "back", {hold = "axe", flash = false}], ["both", 2.9, 0.0, "back", {hold = "resign"}]]
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void:
	Store.ephemeral = true
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(1); m.title.leave(); m.begin(); await sec(0.3); m.intro = 0.0; m.black = 0.0; m.black_to = 0.0
	var room: Room = m.room; var s: Dictionary = m.g.state; room.cctv.size = Vector2i(1100, 700); s.flash = true
	var at := Transform3D(Basis(), Vector3(1.0, 1.75, 1.2)).looking_at(Vector3(0.05, 1.05, 0.0)); var back := Transform3D(Basis(), Vector3(-1.25, 1.7, 0.9)).looking_at(Vector3(0.05, 1.05, 0.0))
	for shot: Array in (SHORT if "short" in OS.get_cmdline_user_args() else []) + ([] if "short" in OS.get_cmdline_user_args() else [["cam1", 0.0, 0.0, null, {}], ["side", 0.0, 0.0, at, {}], ["left", 0.0, 0.0, back, {}], ["up", 0.0, 0.6, at, {}], ["down", 0.0, -0.7, at, {}], ["turned", 2.2, 0.0, at, {}], ["low", 0.0, 0.0, at, {low = true}], ["lamp", 0.0, 0.0, back, {hold = "torch"}], ["off", 0.0, 0.0, at, {flash = false}], ["mug", 0.0, 0.0, back, {hold = "mug", flash = false}], ["axe", 0.6, 0.0, back, {hold = "axe", flash = false}], ["paper", 0.6, 0.0, back, {hold = "resign", flash = false}]]):
		var o: Dictionary = shot[4]; m.low = o.get("low", false); s.flash = o.get("flash", true); s.held = null
		if o.has("hold"): m.g.give(o.hold); s.held = o.hold
		m.you.place(Vector3(0.05, 0, 0.0), shot[1], shot[2]); s.ch = 1
		if shot[3] == null: room.k.erase("cctv_at")
		else: room.k.cctv_at = back if shot[3] is String else shot[3]
		await sec(1.1); room.cctv_wait = 0.0; room.cctv.render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		room.cctv.get_texture().get_image().save_png("%s/%s.png" % [out, shot[0]])
	print("CAMVIEW done"); get_tree().quit()
