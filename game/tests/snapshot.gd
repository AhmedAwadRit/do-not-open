extends Node3D
## You and your mother, squinting, for the photograph in the drawer: art/prints.py puts them on a beach.
## bash tools/gd.sh res://tests/snapshot.tscn -- out=ABSOLUTE.png     (then commit it as art/snapshot.png)
signal done
func _ready() -> void:
	var out := "user://snapshot.png"; for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4) if a.ends_with(".png") else a.substr(4) + "/snapshot.png"
	var vp := SubViewport.new(); vp.size = Vector2i(1584, 1164); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0, 0, 0, 0); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color("#b9cbe0"); e.environment.ambient_light_energy = 0.75; e.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC; vp.add_child(e)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-46, 28, 0); sun.light_color = Color("#fff0d8"); sun.light_energy = 2.1; sun.shadow_enabled = true; vp.add_child(sun)
	var sand := DirectionalLight3D.new(); sand.rotation_degrees = Vector3(50, 10, 0); sand.light_color = Color("#e8cfa0"); sand.light_energy = 0.35; vp.add_child(sand)
	var cam := Camera3D.new(); cam.fov = 26.0; vp.add_child(cam); cam.look_at_from_position(Vector3(0.05, 1.50, 3.35), Vector3(0.03, 1.27, 0)); cam.current = true
	var mum := Person.new(); vp.add_child(mum); mum.build({"head": "d", "wear": "coat", "shirt": "#8f3338", "legs": "#3a3238", "size": 0.94}); var you := Person.new(); vp.add_child(you); you.build({"head": "a", "wear": "suit", "suit": "#33425c", "legs": "#2b2f3a", "size": 1.0})
	mum.place(Vector3(-0.24, 0, 0.05), 0.0); you.place(Vector3(0.27, 0, -0.10), 0.0); var face := cam.global_position
	for i in 2: var p: Person = [mum, you][i]; p.express("squint", 1.0); p.express("smile", [0.75, 0.45][i]); p.look_at_point(face + Vector3([-0.1, 0.25][i], [0.0, 0.05][i], 0))
	for i in 150:
		for p: Person in [mum, you]: p.drive(Vector3.ZERO, 0.0, 0.0, 1.0 / 60.0)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(out); print("shot snapshot"); done.emit(); if get_parent() == get_tree().root: get_tree().quit()
