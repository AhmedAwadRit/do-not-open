extends SceneTree
## Which kinds of material do all places use? Builds every place and keeps one tiny triangle for each different shader and layout of mesh in rehearse.scn.
## The game draws them once while it is loading (Chamber.rehearse), so that no door has to wait for the graphics card. The export bakes their shaders too, because they are in a file.
## Run it again when a place or a scene gets a new kind of material: bash tools/gd.sh --headless --fixed-fps 30 --disable-vsync --script res://view/sets/rehearse.gd -- --fresh
## (with --fresh it plays all the endings too; without it only the places are built)
const OUT := "res://view/sets/rehearse.scn"
const SKIP := ["resource_name", "resource_path", "resource_local_to_scene", "resource_scene_unique_id", "render_priority", "script", "next_pass"]
var top := Node3D.new()
var dot: ImageTexture
var kept := {}
var seen := {}
var memo := {}
var keep := true ## false: only note what is there
func _init() -> void: run.call_deferred()
static func key(m: Resource) -> String:
	if m is ShaderMaterial: var h: Shader = m.shader; return h.resource_path if h.resource_path and not h.resource_path.contains("::") else "code %d" % h.code.hash()
	var k := m.get_class()
	for p in m.get_property_list():
		if not (p.usage & PROPERTY_USAGE_STORAGE) or p.name in SKIP: continue
		var v: Variant = m.get(p.name)
		if p.type == TYPE_BOOL: k += "1" if v else "0"
		elif p.type == TYPE_INT: k += "," + str(v)
		elif p.type == TYPE_OBJECT: k += "t" if v else "-"
	return k
## The same kind of material without its pictures.
func bare(m: Material) -> Material:
	var k := key(m); if kept.has(k): return kept[k]
	var o: Material
	if m is ShaderMaterial:
		o = ShaderMaterial.new(); var h: Shader = m.shader
		if not h.resource_path or h.resource_path.contains("::"): var n := Shader.new(); n.code = h.code; h = n
		o.shader = h
	else:
		o = m.duplicate()
		for p in o.get_property_list(): if p.type == TYPE_OBJECT and p.usage & PROPERTY_USAGE_STORAGE and o.get(p.name) is Texture2D: o.set(p.name, dot)
	o.next_pass = null; kept[k] = o; return o
func small(mesh: Mesh, i: int, f: int) -> ArrayMesh:
	var a := mesh.surface_get_arrays(i) if mesh is ArrayMesh else (mesh as PrimitiveMesh).get_mesh_arrays(); var n: int = a[Mesh.ARRAY_VERTEX].size()
	for q in a.size():
		if a[q] == null or q == Mesh.ARRAY_INDEX: continue
		a[q] = a[q].slice(0, a[q].size() / n * 3)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3(0.01, 0, 0), Vector3(0, 0.01, 0)]); if a[Mesh.ARRAY_INDEX] != null: a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, f & ~((1 << Mesh.ARRAY_MAX) - 1)); return o
func put(o: Node3D) -> void: top.add_child(o); o.owner = top; var n := top.get_child_count(); o.position = Vector3(-0.4 + 0.05 * (n % 16), -0.3 + 0.05 * (n / 16), 0)
func scripts(d: String) -> Array:
	var out := []; for f in DirAccess.get_files_at(d): if f.ends_with(".gd"): out.append(d + "/" + f)
	for n in DirAccess.get_directories_at(d): out += scripts(d + "/" + n)
	return out
## One thing: every kind of material on it that has not been met yet becomes a small triangle.
func take(v: GeometryInstance3D, kind: String) -> void:
	var many := false; var list := []; var mesh: Mesh = null
	if v is MeshInstance3D: mesh = v.mesh
	elif v is MultiMeshInstance3D and v.multimesh: mesh = v.multimesh.mesh; many = true
	elif v is GPUParticles3D:
		mesh = v.draw_pass_1; var pk := "dust " + key(v.process_material)
		if not seen.has(pk):
			var gp := GPUParticles3D.new(); seen[pk] = kind; gp.amount = 2; gp.lifetime = 0.5; gp.process_material = v.process_material.duplicate(); gp.trail_enabled = v.trail_enabled
			var tiny := QuadMesh.new(); tiny.size = Vector2.ONE * 0.004; gp.draw_pass_1 = tiny; put(gp)
		many = true
	elif v is Label3D:
		var lk := "label %d %d %d %d %d %d %d %d" % [int(v.shaded), v.billboard, v.alpha_cut, int(v.double_sided), int(v.no_depth_test), v.texture_filter, v.alpha_antialiasing_mode, int(v.font is FontFile and v.font.multichannel_signed_distance_field)]
		if not seen.has(lk): var l: Label3D = v.duplicate(0); seen[lk] = kind; l.text = "8"; l.pixel_size = 0.0002; l.transform = Transform3D(); put(l)
	if mesh == null: return
	for i in mesh.get_surface_count():
		var m: Material = v.get_active_material(i) if v is MeshInstance3D else (v.material_override if v.material_override else mesh.surface_get_material(i))
		var f: int = (mesh as ArrayMesh).surface_get_format(i) if mesh is ArrayMesh else 0
		while m:
			var k := "%s|%d|%s" % [quick(m), f, many]; if seen.has(k): m = m.next_pass; continue
			seen[k] = kind; if not keep: m = m.next_pass; continue
			var t := small(mesh, i, f); t.surface_set_material(0, bare(m)); var o: GeometryInstance3D
			if many:
				var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D
				if v is MultiMeshInstance3D: mm.use_colors = v.multimesh.use_colors; mm.use_custom_data = v.multimesh.use_custom_data
				mm.mesh = t; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D()); o = MultiMeshInstance3D.new(); o.multimesh = mm
			else:
				o = MeshInstance3D.new(); o.mesh = t
			put(o); m = m.next_pass
## Reading every property takes long: a material whose switches stand as they did has the same key as before.
const SWITCHES := ["transparency", "blend_mode", "cull_mode", "depth_draw_mode", "no_depth_test", "shading_mode", "diffuse_mode", "specular_mode", "vertex_color_use_as_albedo", "emission_enabled", "emission_operator", "normal_enabled", "rim_enabled", "clearcoat_enabled", "anisotropy_enabled", "ao_enabled", "heightmap_enabled", "subsurf_scatter_enabled", "backlight_enabled", "refraction_enabled", "detail_enabled", "uv1_triplanar", "uv2_triplanar", "billboard_mode", "grow", "disable_receive_shadows", "distance_fade_mode", "alpha_antialiasing_mode", "albedo_texture", "emission_texture", "normal_texture", "roughness_texture", "metallic_texture"]
func quick(m: Material) -> String:
	var q := str(m.get_instance_id())
	if m is BaseMaterial3D:
		for p: String in SWITCHES: var v: Variant = m.get(p); q += "1" if v is Object else "-" if v == null else str(int(v))
	elif m is ShaderMaterial: q += str(m.shader.get_instance_id()) if m.shader else ""
	if not memo.has(q): memo[q] = key(m)
	return memo[q]
## Plays every ending without a picture and collects what the scenes bring along: hands, people, water, paper. What stands in the room from the start is prepared anyway.
func stages() -> void:
	Store.ephemeral = true; var m: Node = load("res://main.tscn").instantiate(); m.testing = true; root.add_child(m)
	while m.mode == m.LOADING: await process_frame
	AudioServer.set_bus_mute(0, true); m.tuning = false; m._quality(2); m.title.leave(); m.begin(); for i in 30: await process_frame
	keep = false; for v: GeometryInstance3D in m.find_children("*", "GeometryInstance3D", true, false): take(v, "room")
	keep = true; print("@ the room itself: ", seen.size()); var n := 0
	for e: Dictionary in GameRules._Endings.LIST:
		var id: String = e.id; memo.clear(); m.g.save = {}; m.g.reset(); m.begin(); await process_frame; m.g.tick(Walkthroughs.lead_in(id)); var before := top.get_child_count()
		for step: Dictionary in Walkthroughs.compile(id, m.g):
			if m.g.state.over and step.verb != "start": break
			if step.run.call(): break
		var f := 0
		while m.mode == m.SCENE and f < 1500:
			if f % 9 == 0: for v: GeometryInstance3D in m.find_children("*", "GeometryInstance3D", true, false): if v.is_visible_in_tree(): take(v, id)
			f += 1; await process_frame
		if m.mode == m.SCENE: m.stage.skip()
		for i in 12: await process_frame
		n += 1; print("@ %3d %-14s %4d pictures, %d new, %d together" % [n, id, f, top.get_child_count() - before, top.get_child_count()])
	m.free()
func run() -> void:
	var im := Image.create(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color(0.5, 0.5, 1.0)); dot = ImageTexture.create_from_image(im)
	var g := GameRules.new(); g.reset(); var room := Room.new(); root.add_child(room); room.build(g); await process_frame; Chamber.quality = 2; Chamber.shadows = 3; top.name = "rehearse"
	for kind: String in Chamber.kinds():
		var c := Chamber.new(); root.add_child(c); c.build(kind, room)
		for v: GeometryInstance3D in c.find_children("*", "GeometryInstance3D", true, false): take(v, kind)
		c.free()
	if OS.get_cmdline_user_args().has("--fresh"): await stages()
	# shaders that scenes write as text: found in the scripts, because the text alone decides what has to be prepared
	var re := RegEx.create_from_string("\"\"\"\\s*(shader_type spatial[\\s\\S]*?)\"\"\"|\"(shader_type spatial(?:[^\"\\\\]|\\\\.)*)\"(\\s*[%+])?")
	for f: String in scripts("res://view"):
		for r in re.search_all(FileAccess.get_file_as_string(f)):
			if r.get_string(3): print("@ put together from pieces, left out: ", f, "  ", r.get_string(2).left(80)); continue
			var h := Shader.new(); h.code = r.get_string(1) if r.get_string(1) else r.get_string(2).c_unescape(); var sm := ShaderMaterial.new(); sm.shader = h; var k := key(sm)
			if kept.has(k): continue
			var qm := QuadMesh.new(); qm.size = Vector2.ONE * 0.01; qm.material = bare(sm); var o := MeshInstance3D.new(); o.mesh = qm; put(o); seen[k] = f.get_file()
	# a lamp with a picture in front of it, a sun, fog in a box: each makes the card prepare something of its own
	var sp := SpotLight3D.new(); sp.light_projector = dot; sp.shadow_enabled = true; sp.light_size = 0.05; sp.spot_range = 0.5; sp.light_energy = 0.1; put(sp); var su := DirectionalLight3D.new(); su.shadow_enabled = true; su.light_energy = 0.05; put(su)
	var rp := ReflectionProbe.new(); rp.size = Vector3.ONE; rp.interior = true; rp.box_projection = true; rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rp.enable_shadows = false; put(rp); var ar := AreaLight3D.new(); ar.shadow_enabled = true; ar.light_energy = 0.05; put(ar)
	var fo := FogVolume.new(); fo.size = Vector3.ONE * 0.1; fo.material = FogMaterial.new(); put(fo)
	var ps := PackedScene.new(); print("@ pack ", ps.pack(top), "  save ", ResourceSaver.save(ps, OUT, ResourceSaver.FLAG_COMPRESS)); print("@ %d kinds of material, %d things to draw" % [kept.size(), top.get_child_count()])
	for k: String in seen: print("@   %-11s %s" % [seen[k], k.left(170)])
	quit()
