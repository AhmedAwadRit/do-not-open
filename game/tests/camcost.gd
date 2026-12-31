extends Node
## What the security camera's own picture costs and why: bash tools/gd.sh --resolution 1920x1080 res://tests/camcost.tscn -- --fresh q=1
func _ready() -> void:
	Store.ephemeral = true; var q := 1
	for a in OS.get_cmdline_user_args(): if a.begins_with("q="): q = a.substr(2).to_int()
	var m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m.title.leave(); m.begin(); m._quality(q); m.you.place(Vector3(0.0, 0, 0.6), 0.0, -0.12); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); await get_tree().create_timer(3.0).timeout
	var c: SubViewport = m.room.cctv; var id := c.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(id, true); m.room.cctv_every = 0.0; var r = m.room
	var lamps := get_tree().root.find_children("*", "Light3D", true, false); var n := 0
	for l: Light3D in lamps: if l.is_visible_in_tree() and l.light_energy > 0.0: n += 1; print("lamp %-22s %-12s energy %.2f shadow %s" % [l.name, l.get_class(), l.light_energy, l.shadow_enabled])
	print("%d lamps on of %d" % [n, lamps.size()]); await say("as it is", id)
	c.msaa_3d = Viewport.MSAA_DISABLED; await say("no msaa", id)
	for t in [2.0, 6.0, 12.0]: c.mesh_lod_threshold = t; await say("coarser shapes %.0f" % t, id)
	c.mesh_lod_threshold = 6.0
	for t in [1024, 512, 0]: c.positional_shadow_atlas_size = t; await say("shadow sheet %d" % t, id)
	c.positional_shadow_atlas_size = 1024
	if r.gi: r.gi.visible = false; await say("no bounced light", id)
	for l: Light3D in lamps: if l.is_visible_in_tree() and l.light_energy > 0.0: var k := l.light_energy; l.visible = false; await say("without " + String(l.name), id); l.visible = true; l.light_energy = k
	var s := c.size; c.size = Vector2i(320, 204); await say("half size", id); c.size = s
	m.g.state.flash = false; await get_tree().create_timer(0.6).timeout; await say("torch off", id)
	print("CAMCOST finished"); get_tree().quit()
func say(what: String, id: RID) -> void:
	for i in 6: await get_tree().process_frame
	var g := []; var c := []
	for i in 14: await get_tree().process_frame; g.append(RenderingServer.viewport_get_measured_render_time_gpu(id)); c.append(RenderingServer.viewport_get_measured_render_time_cpu(id))
	g.sort(); c.sort(); print("%-26s card %5.1f ms  processor %4.1f ms  shapes %d k" % [what, g[7], c[7], RenderingServer.viewport_get_render_info(id, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000 + RenderingServer.viewport_get_render_info(id, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000])
