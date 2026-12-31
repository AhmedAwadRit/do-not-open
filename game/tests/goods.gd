extends Node3D
## Pictures of single things, close to: what you can carry, what the machine sells, the cat, the plant.
## bash tools/gd.sh --resolution 960x720 --windowed res://tests/goods.tscn -- out=FOLDER [ids=coin,tape] [torch] [red] [turn=0.6,3.6]     red: what is seen from its inside is red
var cam := Camera3D.new(); var env := Environment.new(); var out := ""; var ids: Array = []; var turns: Array = [0.6, 3.7]; var floor_ := MeshInstance3D.new(); var things := {}; var red: ShaderMaterial

func _ready() -> void:
	var torch := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("ids="): ids = a.substr(4).split(",")
		if a.begins_with("turn="): turns = Array(a.substr(5).split_floats(","))
		if a == "torch": torch = true
		if a == "red": red = ShaderMaterial.new(); red.shader = Shader.new(); red.shader.code = "shader_type spatial; render_mode cull_disabled; void fragment() { if (FRONT_FACING) { ALBEDO = vec3(0.55, 0.6, 0.65); } else { ALBEDO = vec3(0.0); EMISSION = vec3(1.0, 0.0, 0.0); } }"
	Vending.paint(); Fur.paint(); DirAccess.make_dir_recursive_absolute(out)
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.03, 0.035, 0.04); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.55, 0.65, 0.8); env.ambient_light_energy = 0.02 if torch else 0.22; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.15; env.tonemap_white = 6.0; env.ssao_enabled = true; env.ssao_radius = 0.05
	var sky := Sky.new(); var sm := ProceduralSkyMaterial.new(); sm.sky_top_color = Color(0.5, 0.55, 0.6); sm.sky_horizon_color = Color(0.12, 0.13, 0.15); sm.ground_bottom_color = Color(0.05, 0.05, 0.05); sm.ground_horizon_color = Color(0.10, 0.10, 0.11); sky.sky_material = sm; env.sky = sky; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	var we := WorldEnvironment.new(); we.environment = env; add_child(we); add_child(cam); cam.near = 0.01; cam.fov = 40; get_viewport().msaa_3d = Viewport.MSAA_2X # as in the game: 4X hides what the game shows
	var pl := PlaneMesh.new(); pl.size = Vector2(6, 6); floor_.mesh = pl; floor_.material_override = Mats.flat(Color(0.20, 0.21, 0.22), 0.6); add_child(floor_)
	if torch: var s := SpotLight3D.new(); s.light_color = Color(1.0, 0.93, 0.80); s.light_energy = 1.6; s.spot_range = 5; s.spot_angle = 24; s.shadow_enabled = true; cam.add_child(s); s.position = Vector3(0.12, -0.10, 0)
	else: _omni(Vector3(-0.5, 0.75, 0.55), 1.0, Color(1.0, 0.94, 0.85), true); _omni(Vector3(0.7, 0.3, -0.4), 0.5, Color(0.65, 0.8, 1.0), false)
	for f: String in ["items", "tools", "cat", "plantleaf", "fish", "vending"]:
		if not ResourceLoader.exists("res://assets/models/%s.glb" % f): print("no ", f); continue
		var s: Node3D = load("res://assets/models/%s.glb" % f).instantiate(); Mats.dress(s); add_child(s); s.visible = false; things[f] = s
		if f in ["items", "tools"]: for c in s.get_children(): if String(c.name).begins_with("i_"): things[String(c.name).substr(2)] = c
		elif f in ["cat", "plantleaf", "fish"]: things[f] = s.get_child(0)
	if things.has("cat"): Fur.grow(things.cat)
	if ids.is_empty(): for k: String in things: if k not in ["items", "tools", "vending", "mug_liquid", "violet_lens", "flashlight_lens"]: ids.append(k)
	for i in 6: await get_tree().process_frame
	for id: String in ids:
		if not things.has(id): print("no such thing ", id); continue
		var o: Node3D = things[id].duplicate(); add_child(o); o.transform = Transform3D(); o.visible = true; var mid := _box(o).get_center(); o.position = Vector3(-mid.x, 0, -mid.z)
		for lens in ["violet", "flashlight"]: if id == lens: var l: Node3D = things[id + "_lens"].duplicate(); l.transform = Transform3D(); o.add_child(l)
		if red: for mi: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): mi.material_override = red
		var b := _box(o); b.position += o.position; var tri := 0; for mi: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): if mi.get_instance_shader_parameter("layer") == null: for i in mi.mesh.get_surface_count(): tri += mi.mesh.surface_get_array_index_len(i) / 3
		print("THING %-12s %6d triangles  %.0f x %.0f x %.0f mm" % [id, tri, b.size.x * 1000, b.size.y * 1000, b.size.z * 1000]); floor_.position.y = b.position.y - 0.0005; var r := b.size.length() * 0.5
		for i in turns.size():
			var a: float = turns[i]; var up: float = [0.75, 0.30, 0.1][mini(i, 2)]; var d := maxf(0.11, r * 3.1); cam.position = b.get_center() + Vector3(sin(a) * cos(up), sin(up), cos(a) * cos(up)) * d; cam.look_at(b.get_center())
			for q in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [out, id, i])
		o.free()
	print("done"); get_tree().quit()

func _omni(at: Vector3, e: float, c: Color, sh: bool) -> void: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = 4; l.shadow_enabled = sh; l.shadow_bias = 0.01; l.shadow_normal_bias = 0.3; l.light_size = 0.03; add_child(l); l.position = at
func _box(o: Node3D) -> AABB:
	var b := AABB(); var first := true
	for mi: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): var q: AABB = (o.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb(); b = q if first else b.merge(q); first = false
	return b
