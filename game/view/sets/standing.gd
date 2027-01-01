extends "res://view/sets/rehearse.gd"
## Every kind of material that stands in the room itself, in the hands and on the papers, at all four levels of quality: kept in standing.scn. The game never loads that file.
## It is there for the export, which bakes only the shaders of materials it finds in files. A shader it does not find is made on the player's PC at the first start. That takes long, and it can stop the game for good:
## the engine holds a lock while it waits for a worker to make the shader, and when every worker has a job that needs the same lock, all wait for each other (1 January 2027, a Mac with three cores).
## Run it again when the room gets a new kind of material: bash tools/gd.sh --headless --script res://view/sets/standing.gd -- --fresh
## Whether anything is missing: tools/shaders.sh counts what the finished game still makes itself. It must be none.
const FILE := "res://view/sets/standing.scn"
var flat := {}
func hold(m: Material, where: String) -> void:
	while m:
		var k := key(m)
		if not kept.has(k): var o := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 0.01; q.material = bare(m); o.mesh = q; put(o); seen[k] = where
		m = m.next_pass
## Letters in the room have a material the engine makes by itself, which no file shows: the same switches once more.
func letters(l: Label3D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if l.shaded else BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if l.alpha_cut == Label3D.ALPHA_CUT_DISABLED else BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if l.alpha_cut == Label3D.ALPHA_CUT_DISCARD else BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS if l.alpha_cut == Label3D.ALPHA_CUT_OPAQUE_PREPASS else BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	m.cull_mode = BaseMaterial3D.CULL_DISABLED if l.double_sided else BaseMaterial3D.CULL_BACK; m.vertex_color_is_srgb = true; m.vertex_color_use_as_albedo = true; m.albedo_texture = dot
	m.albedo_texture_msdf = l.font is FontFile and l.font.multichannel_signed_distance_field; m.no_depth_test = l.no_depth_test; m.fixed_size = l.fixed_size; m.texture_repeat = false; m.alpha_antialiasing_mode = l.alpha_antialiasing_mode as BaseMaterial3D.AlphaAntiAliasing; m.texture_filter = l.texture_filter
	if l.billboard != BaseMaterial3D.BILLBOARD_DISABLED: m.billboard_keep_scale = true; m.billboard_mode = l.billboard
	return m
func files(d: String, end: String) -> Array:
	var out := []
	for f in ResourceLoader.list_directory(d):
		if f.ends_with("/"): out += files(d.path_join(f.trim_suffix("/")), end)
		elif f.ends_with(end): out.append(d.path_join(f))
	return out
func gather(m: Node, where: String) -> void:
	for v: Node in m.find_children("*", "", true, false):
		if v is CanvasItem and v.material and not flat.has(key(v.material)):
			var r := ColorRect.new(); r.material = bare(v.material); flat[key(v.material)] = true; top.add_child(r); r.owner = top; seen["2D " + key(v.material)] = where
		if not v is GeometryInstance3D: continue
		hold(v.material_override, where); hold(v.material_overlay, where); var mesh: Mesh = null
		if v is MeshInstance3D: mesh = v.mesh
		elif v is MultiMeshInstance3D and v.multimesh: mesh = v.multimesh.mesh
		elif v is GPUParticles3D: take(v, where)
		elif v is Label3D: hold(letters(v), where)
		if mesh == null: continue
		for i in mesh.get_surface_count(): hold(mesh.surface_get_material(i), where); if v is MeshInstance3D: hold(v.get_surface_override_material(i), where)
func run() -> void:
	var im := Image.create(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color(0.5, 0.5, 1.0)); dot = ImageTexture.create_from_image(im); top.name = "standing"
	Store.ephemeral = true; var m: Node = load("res://main.tscn").instantiate(); m.testing = true; root.add_child(m)
	while m.mode == m.LOADING: await process_frame
	AudioServer.set_bus_mute(0, true); m.tuning = false
	for level in 4:
		m._quality(level); for i in 5: await process_frame
		gather(m, "menu %d" % level)
	m.title.leave(); m.begin(); for i in 30: await process_frame
	gather(m, "night")
	for c in Mats.cache.values(): if c is Material: hold(c, "store")
	# these change a switch during the night, and each state is a shader of its own: a sheet with and without relief, the alarm lamp and the dial of the radio dark and lit
	for on: bool in [false, true]:
		var sheet: StandardMaterial3D = m.paper.mat.duplicate(); sheet.normal_enabled = on; hold(sheet, "paper")
		for n: String in ["m_beacon", "m_radiodial"]: var l: StandardMaterial3D = Mats.get_mat(n).duplicate(); l.emission_enabled = on; hold(l, n)
	# a model comes with the material from its file and gets the game's own a moment later: both are met. And every shader file, whoever uses it.
	for f: String in files("res://assets/models", ".glb"): var o: Node = load(f).instantiate(); gather(o, "model"); Mats.dress(o); gather(o, "dressed"); o.free()
	for f: String in files("res://shaders", ".gdshader") + files("res://assets/models", ".gdshader"):
		var sm := ShaderMaterial.new(); sm.shader = load(f)
		if sm.shader.get_mode() == Shader.MODE_SPATIAL: hold(sm, "file")
		elif sm.shader.get_mode() == Shader.MODE_CANVAS_ITEM and not flat.has(key(sm)): var c := ColorRect.new(); c.material = bare(sm); flat[key(sm)] = true; top.add_child(c); c.owner = top; seen["2D " + key(sm)] = "file"
	var r: Node = load(OUT).instantiate(); for l: Label3D in r.find_children("*", "Label3D", true, false): hold(letters(l), "endings") # the letters in the endings, as rehearse.gd found them
	r.free()
	var ps := PackedScene.new(); print("@ pack ", ps.pack(top), "  save ", ResourceSaver.save(ps, FILE, ResourceSaver.FLAG_COMPRESS)); print("@ %d kinds of material" % top.get_child_count())
	for k: String in seen: print("@   %-8s %s" % [seen[k], k.left(150)])
	quit()
