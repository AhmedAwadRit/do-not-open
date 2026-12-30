class_name Chamber
extends Node3D
## What is behind the door. It depends how you opened it.
## x is your right, y up, and -z is away from you. The threshold is z = 0.

const PINK := Color(0.93, 0.45, 0.56)
var room: Room
var ticks: Array[Callable] = []
var glow := Color(1, 0.9, 0.75) ## what comes out past the door
var glow_e := 8.0
var glow_at := Vector3(0, 1.7, -1.7)
var bright := false
var crack := false
var t := 0.0
static var props: Node3D
static var mats := {}

static func tile(n: String, tint := Color.WHITE, rough := 0.9, scale := 0.78) -> StandardMaterial3D:
	var key := "%s%s%.2f%.2f" % [n, tint.to_html(), rough, scale]
	if not mats.has(key):
		var m := StandardMaterial3D.new(); m.albedo_texture = Mats.tex("t_" + n); m.albedo_color = tint; m.normal_enabled = true; m.normal_texture = Mats.tex("t_" + n + "_nrm"); m.roughness = rough; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * scale; m.uv1_triplanar_sharpness = 6.0
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC; m.cull_mode = BaseMaterial3D.CULL_DISABLED; mats[key] = m
	return mats[key]
static func glows(c: Color, e := 3.0) -> StandardMaterial3D: return Mats.flat(Color(c.r * 0.4, c.g * 0.4, c.b * 0.4), 0.6, 0, e, c)

func box(m: Material, size: Vector3, at: Vector3, rot := Vector3.ZERO, into: Node3D = null) -> MeshInstance3D: var b := BoxMesh.new(); b.size = size; return _mesh(b, m, at, rot, into)
func ball(m: Material, r: float, at: Vector3, sc := Vector3.ONE, into: Node3D = null) -> MeshInstance3D: var b := SphereMesh.new(); b.radius = r; b.height = r * 2; b.radial_segments = 24; b.rings = 12; var o := _mesh(b, m, at, Vector3.ZERO, into); o.scale = sc; return o
func cyl(m: Material, r: float, h: float, at: Vector3, rot := Vector3.ZERO, r2 := -1.0, into: Node3D = null) -> MeshInstance3D: var b := CylinderMesh.new(); b.bottom_radius = r; b.top_radius = r if r2 < 0 else r2; b.height = h; b.radial_segments = 20; return _mesh(b, m, at, rot, into)
func _mesh(b: Mesh, m: Material, at: Vector3, rot: Vector3, into: Node3D) -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = b; o.material_override = m; (into if into else self).add_child(o); o.position = at; o.rotation = rot; return o
func lamp(c: Color, e: float, at: Vector3, r := 6.0, shadow := false) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = r; l.position = at; l.shadow_enabled = shadow; l.light_size = 0.06; l.shadow_normal_bias = 1.0; add_child(l); return l
func out(c: Color, e: float, at := Vector3(0, 1.7, -1.7)) -> void: glow = c; glow_e = e; glow_at = at
func node(at := Vector3.ZERO, yaw := 0.0) -> Node3D: var o := Node3D.new(); add_child(o); o.position = at; o.rotation.y = yaw; return o
func prop(n: String, at: Vector3, yaw := 0.0, sc := 1.0, into: Node3D = null) -> Node3D:
	var o: Node3D = props.get_node("s_" + n).duplicate(); (into if into else self).add_child(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at); return o
func item(id: String, at: Vector3, yaw := 0.0, sc := 1.0) -> Node3D: var o := room.item(id); add_child(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at); return o
func part(n: String, at: Vector3, yaw := 0.0, sc := 1.0) -> Node3D: var o: Node3D = room.n[n].duplicate(); add_child(o); _all_seen(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at); return o
func guard(at: Vector3, yaw := 0.0, tint := Color.WHITE, sc := 1.0) -> Node3D:
	var o: Node3D = load("res://assets/models/guard.glb").instantiate(); Mats.dress(o); add_child(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at)
	for c in o.get_children(): if c is Node3D: c.position = Vector3.ZERO
	if tint != Color.WHITE:
		for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count(): var m := mi.get_surface_override_material(i); if m is StandardMaterial3D and m.albedo_texture: m = m.duplicate(); m.albedo_color = tint; mi.set_surface_override_material(i, m)
	return o
func thing(at: Vector3, yaw := 0.0, lean := false, sc := 1.0) -> Node3D:
	var o: Node3D = load("res://assets/models/figure.glb").instantiate(); Mats.dress(o); add_child(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at)
	for c in o.get_children(): if c is Node3D: c.position = Vector3.ZERO; c.visible = String(c.name).contains("lean") == lean
	return o
func _all_seen(o: Node) -> void: for mi in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): mi.layers = 1
## A copy of the whole door in its frame. It faces you when yaw is 0.
func door(at: Vector3, sc := 1.0, yaw := 0.0, sign_text := "") -> Node3D:
	var w := node(at, yaw + PI); w.scale = Vector3.ONE * sc; var d: Node3D = room.get_node("A_door").duplicate(); w.add_child(d); d.position = Vector3(0, 0, -2.0)
	for a in d.find_children("*", "Area3D", true, false) + d.find_children("*", "StaticBody3D", true, false): a.queue_free()
	var leaf: Node3D = d.find_child("door_leaf", true, false); if leaf: leaf.transform = room.home("door_leaf")
	if sign_text: write(sign_text, Vector3(0, 1.68, -2.0 + 1.9), 0.09, Color(0.7, 0.1, 0.08), PI, 1.0, w)
	return w
func write(s: String, at: Vector3, h: float, c: Color, yaw := 0.0, e := 1.0, into: Node3D = null, font := "archivo") -> Label3D:
	var l := Label3D.new(); l.text = s; l.font = load("res://assets/fonts/%s.ttf" % font); l.font_size = 48; l.pixel_size = h / 48.0; l.modulate = Color(c.r * e, c.g * e, c.b * e); l.outline_size = 0; l.shaded = e <= 1.0; l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; (into if into else self).add_child(l); l.position = at; l.rotation.y = yaw; return l
func shell(w: float, h: float, d: float, wall: Material, floor_: Material, ceil_: Material = null, back: Material = null) -> void:
	if ceil_ == null: ceil_ = wall
	box(floor_, Vector3(w, 0.1, d), Vector3(0, -0.05, -d / 2)); box(ceil_, Vector3(w, 0.1, d), Vector3(0, h + 0.05, -d / 2)); box(wall, Vector3(0.1, h, d), Vector3(-w / 2 - 0.05, h / 2, -d / 2)); box(wall, Vector3(0.1, h, d), Vector3(w / 2 + 0.05, h / 2, -d / 2)); box(back if back else wall, Vector3(w, h, 0.1), Vector3(0, h / 2, -d - 0.05))
	for s in [-1, 1]: box(wall, Vector3((w - 1.1) / 2, h, 0.06), Vector3(s * (0.55 + (w - 1.1) / 4), h / 2, -0.03))
	box(wall, Vector3(1.1, h - 2.06, 0.06), Vector3(0, (h + 2.06) / 2, -0.03))
func rnd(a: float, b: float) -> float: return randf_range(a, b)
func stars(n: int, r0: float, r1: float) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var b := BoxMesh.new(); b.size = Vector3.ONE * 0.035; mm.mesh = b; mm.instance_count = n
	for i in n: var v := Vector3(randfn(0, 1), randfn(0, 1), -absf(randfn(0, 1)) - 0.05).normalized(); mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * rnd(0.4, 1.5)), v * rnd(r0, r1) + Vector3(0, 1, 0)))
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = glows(Color(0.85, 0.9, 1.0), 2.4); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)

func build(kind: String, room_: Room) -> Chamber:
	room = room_; seed(kind.hash())
	if props == null: props = load("res://assets/models/setprops.glb").instantiate(); Mats.dress(props)
	if has_method("_" + kind): call("_" + kind)
	else: push_warning("No set called " + kind); _dark()
	randomize(); return self
func update(dt: float) -> void: t += dt; for f in ticks: f.call(t, dt)

# ------------------------------------------------------------------ the sets
func _boxes() -> void:
	shell(3.6, 2.7, 4.2, tile("concrete", Color(0.75, 0.78, 0.8)), tile("concrete", Color(0.6, 0.6, 0.62))); var d := door(Vector3(0.05, 0, -1.9), 0.80, -0.12); box(Mats.get_mat("glass"), Vector3(0.95, 1.8, 0.30), Vector3(0.05, 0.92, -1.85), Vector3(0, -0.12, 0)); write("CONGRATULATIONS ON\nYOUR NEW DOOR", Vector3(0.12, 0.62, -1.68), 0.055, Color(0.12, 0.12, 0.14), -0.12); d.name = "d"
	for i in 16: prop(["box", "crate", "doorbox"][i % 3], Vector3(rnd(-1.5, -0.75) if i % 2 else rnd(0.85, 1.5), 0.0 if i < 8 else 0.5, rnd(-3.8, -0.9)), rnd(-0.6, 0.6), rnd(0.8, 1.05))
	var w := Mats.flat(Color(0.9, 0.9, 0.88), 0.9); for i in 90: ball(w, rnd(0.012, 0.026), Vector3(rnd(-1.4, 1.4), 0.02, rnd(-2.6, 0.0)))
	lamp(Color(1, 0.93, 0.8), 1.4, Vector3(0, 2.3, -1.0), 5, true); out(Color(1, 0.93, 0.8), 6)
func _audit() -> void:
	shell(2.8, 2.7, 3.4, tile("tile", Color(0.55, 0.64, 0.60)), tile("tile", Color(0.4, 0.42, 0.42))); prop("stool", Vector3(0, 0, -2.1)); var p := guard(Vector3(0, -0.36, -2.05), 0.0, Color(0.75, 0.75, 0.85)); prop("table", Vector3(1.0, 0, -2.4), PI / 2, 0.7)
	for i in 14: item("mug", Vector3(0.80 + (i % 3) * 0.12, 0.54 + 0.10 * floorf(i / 6.0), -2.7 + (i % 6) * 0.13))
	for i in 11: write("X", Vector3(-1.38, 1.2 + (i % 2) * 0.2, -1.0 - i * 0.18), 0.12, Color(0.4, 0.05, 0.05), PI / 2, 1, null, "reenie-beanie")
	var l := lamp(Color(0.9, 1.0, 0.92), 1.5, Vector3(0, 2.4, -1.9), 4, true); cyl(Mats.flat(Color(0.05, 0.06, 0.06)), 0.16, 0.10, Vector3(0, 2.47, -1.9), Vector3.ZERO, 0.03); out(Color(0.9, 1.0, 0.92), 4); ticks.append(func(t_, _d): p.rotation.x = 0.10 + sin(t_ * 6.0) * 0.012; l.light_energy = 1.5 + sin(t_ * 40.0) * 0.05)
func _party() -> void:
	shell(4.4, 2.9, 5.2, tile("stripes", Color(0.85, 0.66, 0.40)), tile("carpet", Color(0.42, 0.08, 0.10)), tile("plaster", Color(0.9, 0.85, 0.7)))
	for i in 13: var p := guard(Vector3((i % 7 - 3) * 0.56 + (0.28 if i > 6 else 0.0), 0, -3.3 if i > 6 else -2.5), rnd(-0.12, 0.12), Color(rnd(0.6, 1), rnd(0.55, 0.8), rnd(0.55, 0.8))); prop("hat", p.position + Vector3(0, 1.80, 0.02), 0, 0.9)
	box(Mats.flat(Color(0.65, 0.03, 0.05), 0.35), Vector3(3.6, 0.085, 0.006), Vector3(0, 1.02, -1.15)); prop("cloth", Vector3(1.5, 0, -1.6), PI / 2 - 0.2, 0.9); prop("table", Vector3(1.5, 0, -1.6), PI / 2 - 0.2, 0.9); prop("cake", Vector3(1.5, 0.70, -1.6)); for i in 7: prop("balloon", Vector3(rnd(-2, 2), 1.1, rnd(-3.8, -1.6)))
	lamp(Color(1.0, 0.75, 0.38), 1.7, Vector3(0, 2.4, -1.4), 6, true); lamp(Color(1.0, 0.7, 0.4), 0.9, Vector3(0, 2.4, -3.8), 5); out(Color(1, 0.78, 0.45), 9)
func _water() -> void:
	shell(5, 3.4, 8, tile("rock", Color(0.10, 0.32, 0.38)), tile("dirt", Color(0.6, 0.56, 0.42)), tile("rock", Color(0.05, 0.22, 0.28)))
	var sm := Mats.flat(Color(0.20, 0.62, 0.66, 0.26), 0.02); sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.metallic_specular = 1.0; var nm := NoiseTexture2D.new(); nm.width = 128; nm.height = 128; nm.seamless = true; nm.as_normal_map = true; nm.noise = FastNoiseLite.new(); sm.normal_enabled = true; sm.normal_texture = nm
	var q := QuadMesh.new(); q.size = Vector2(1.06, 2.06); _mesh(q, sm, Vector3(0, 1.03, 0.02), Vector3.ZERO, null); prop("table", Vector3(0, 0, -2.6), 0, 1.5); prop("bookcase", Vector3(-1.7, 0, -4.6), 0.4); item("mug", Vector3(0.45, 1.13, -2.4), 0, 1.3)
	var f: Node3D = part("fish", Vector3(0.1, 1.7, -4.2), PI / 2, 20.0); write("REGIONAL MANAGER", Vector3(0, 1.0, -2.06), 0.08, Color(0.8, 0.6, 0.2)); for i in 14: cyl(Mats.flat(Color(0.05, 0.30, 0.16)), 0.03, 2.2, Vector3(rnd(-2.3, 2.3), 1.0, rnd(-7, -3.4)), Vector3(rnd(-0.2, 0.2), 0, rnd(-0.2, 0.2)), 0.01)
	var bub: Array[Node3D] = []; for i in 26: bub.append(ball(Mats.get_mat("glass"), rnd(0.01, 0.035), Vector3(rnd(-0.9, 0.9), rnd(0, 3), rnd(-3, -0.3))))
	var l := lamp(Color(0.35, 0.95, 1.0), 2.4, Vector3(0.3, 3.0, -2.2), 7, true); lamp(Color(0.2, 0.7, 0.9), 1.6, Vector3(0, 2, -5.6), 6); out(Color(0.35, 0.95, 1.0), 11)
	ticks.append(func(t_, d): sm.uv1_offset = Vector3(t_ * 0.03, t_ * 0.05, 0); f.position.y = 1.7 + sin(t_) * 0.07; f.rotation.y = PI / 2 + sin(t_ * 0.8) * 0.25; l.light_energy = 2.3 + 0.4 * sin(t_ * 2.1) + 0.2 * sin(t_ * 5.3); for b in bub: b.position.y = fmod(b.position.y + d * 0.45, 3.0))
func _bedroom() -> void:
	shell(3.4, 2.5, 3.8, tile("stripes", Color(0.40, 0.56, 0.72)), tile("planks", Color(0.72, 0.50, 0.32)), tile("plaster", Color(0.8, 0.8, 0.78))); prop("bed", Vector3(-1.0, 0, -2.6), PI); prop("lamp", Vector3(1.1, 0.70, -3.3)); prop("table", Vector3(1.0, 0, -3.3), 0, 0.85); prop("bookcase", Vector3(1.45, 0, -1.7), -PI / 2, 0.8); item("duck", Vector3(0.75, 0.66, -3.2), 0.4, 1.4); box(tile("carpet", Color(0.75, 0.62, 0.25)), Vector3(1.2, 0.02, 1.4), Vector3(0.2, 0.01, -1.9)); prop("balloon", Vector3(-1.4, 0.9, -1.2)); box(tile("carpet", Color(0.12, 0.2, 0.5)), Vector3(0.32, 0.38, 0.16), Vector3(0.25, 0.19, -1.2), Vector3(0.1, 0.6, 0))
	var win := glows(Color(0.10, 0.16, 0.42), 0.8); box(win, Vector3(0.8, 0.8, 0.02), Vector3(0.05, 1.55, -3.79)); for s in [-1, 0, 1]: box(tile("planks", Color(0.9, 0.9, 0.9)), Vector3(0.04, 0.86, 0.05), Vector3(0.05 + s * 0.41, 1.55, -3.77)); box(tile("planks", Color(0.9, 0.9, 0.9)), Vector3(0.86, 0.04, 0.05), Vector3(0.05 + s * 0.0, 1.55 + s * 0.41, -3.77))
	write("GUARD 0417\nAGE 9", Vector3(-1.0, 0.62, -1.55), 0.05, Color(0.2, 0.2, 0.22)); lamp(Color(1.0, 0.72, 0.38), 1.3, Vector3(1.05, 1.15, -3.1), 4.5, true); lamp(Color(0.3, 0.45, 1.0), 0.4, Vector3(0, 1.6, -3.4), 3); out(Color(1.0, 0.76, 0.45), 5, Vector3(0.6, 1.5, -2.4))
func _morning() -> void:
	_twin(Color(0.95, 0.80, 0.62)); var a := guard(Vector3(-0.35, 0, -2.2), 0.8); var b := guard(Vector3(0.45, 0, -2.35), -1.0, Color(0.8, 0.85, 1.0)); prop("lamp", Vector3(9, 0, 0)); var l := lamp(Color(1.0, 0.72, 0.42), 2.6, Vector3(1.6, 2.2, -1.6), 7, true); out(Color(1.0, 0.75, 0.45), 11); b.name = "b"
	ticks.append(func(t_, _d): a.rotation.y = lerpf(0.8, 0.0, smoothstep(3.0, 3.6, t_)); l.light_energy = 2.6)
func _hell() -> void:
	shell(4.0, 2.8, 5, tile("stripes", Color(0.55, 0.08, 0.07)), tile("carpet", Color(0.62, 0.10, 0.07)), tile("rock", Color(0.25, 0.05, 0.04))); box(tile("planks", Color(0.25, 0.08, 0.05), 0.3), Vector3(2.0, 1.05, 0.5), Vector3(0, 0.52, -2.7)); box(tile("planks", Color(0.4, 0.14, 0.08), 0.2), Vector3(2.1, 0.04, 0.6), Vector3(0, 1.07, -2.7)); var p := guard(Vector3(0, 0, -3.35), 0.0, Color(1.0, 0.35, 0.30)); for s in [-1, 1]: cyl(Mats.flat(Color(0.12, 0.03, 0.03), 0.3), 0.022, 0.11, Vector3(s * 0.07, 1.84, -3.33), Vector3(0, 0, -s * 0.35), 0.002)
	write("7734", Vector3(0, 2.25, -4.92), 0.5, Color(1.0, 0.35, 0.10), 0, 2.6, null, "vt323").rotation.z = PI; item("ironkey", Vector3(0.5, 1.10, -2.6)); prop("lamp", Vector3(-0.8, 1.09, -2.7), 0, 0.8); var fl: Array[OmniLight3D] = []; for x in [-1.6, 1.6]: prop("armchair", Vector3(x, 0, -1.5), -signf(x) * 1.2, 0.9); cyl(tile("plate", Color(0.2, 0.08, 0.06)), 0.18, 0.7, Vector3(x, 0.35, -3.6), Vector3.ZERO, 0.24); cyl(glows(Color(1.0, 0.40, 0.08), 4), 0.12, 0.4, Vector3(x, 0.88, -3.6), Vector3.ZERO, 0.0); fl.append(lamp(Color(1.0, 0.34, 0.08), 2.0, Vector3(x, 1.2, -3.4), 5, x > 0))
	lamp(Color(1.0, 0.3, 0.15), 0.9, Vector3(0, 1.6, -1.0), 4); out(Color(1.0, 0.34, 0.12), 11); ticks.append(func(t_, _d): p.rotation.z = sin(t_ * 1.3) * 0.02; for i in 2: fl[i].light_energy = 2.0 + 0.5 * sin(t_ * 11.0 + i) + 0.3 * sin(t_ * 23.0 + i * 2))
func _vent() -> void:
	shell(3.2, 2.7, 4.2, tile("plate", Color(0.42, 0.46, 0.50)), tile("plate", Color(0.30, 0.33, 0.36))); for i in 8: prop("crate", Vector3(-1.05 + (i % 3) * 0.74, 0.70 * floorf(i / 3.0), -3.5 + (i % 2) * 0.06), rnd(-0.1, 0.1))
	var p := guard(Vector3(0.75, 0.13, -0.9), 0.4, Color(1.0, 1.0, 1.0)); p.rotation = Vector3(-PI / 2 + 0.05, 0.5, 0); item("torch", Vector3(0.05, 0.03, -1.0), 1.0); box(Mats.flat(Color(0.01, 0.01, 0.012)), Vector3(0.75, 0.5, 0.02), Vector3(-1.59, 0.5, -1.7), Vector3(0, PI / 2, 0)); box(tile("plate", Color(0.6, 0.62, 0.64)), Vector3(0.7, 0.05, 0.5), Vector3(-1.4, 0.03, -1.5), Vector3(0, 0.4, 0)); write("AUDIO LOG 7 OF 9", Vector3(0.45, 0.12, -0.45), 0.03, Color(0.4, 1, 0.6), 0, 2)
	lamp(Color(0.55, 0.8, 1.0), 1.4, Vector3(0.2, 2.3, -1.8), 5, true); out(Color(0.55, 0.8, 1.0), 6)
func _tally() -> void: var w := tile("tally", Color(0.72, 0.70, 0.64)); shell(2.9, 2.6, 3.5, w, tile("concrete", Color(0.6, 0.58, 0.54)), w); var r := TorusMesh.new(); r.inner_radius = 0.105; r.outer_radius = 0.125; _mesh(r, Mats.flat(Color(0.65, 0.05, 0.04), 0.9), Vector3(0.2, 1.38, -3.49), Vector3(PI / 2, 0, 0), null).scale = Vector3(1, 0.1, 1); lamp(Color(1, 0.86, 0.62), 1.4, Vector3(0, 2.2, -1.8), 5, true); ball(glows(Color(1, 0.86, 0.6), 5), 0.035, Vector3(0, 2.32, -1.8)); out(Color(1, 0.86, 0.62), 6)
func _guards() -> void:
	shell(4.0, 2.7, 4.8, tile("concrete", Color(0.55, 0.52, 0.5)), tile("planks", Color(0.4, 0.34, 0.28)))
	for i in 5:
		var a := PI / 2 + i * TAU / 5; var at := Vector3(cos(a) * 0.95, 0, -2.4 + sin(a) * 0.95); prop("stool", at, a); if i > 0: guard(at - Vector3(0, 0.38, 0), atan2(-cos(a), -sin(a)), [Color(0.7, 0.6, 0.5), Color(0.6, 0.7, 0.8), Color(0.8, 0.65, 0.65), Color(0.7, 0.8, 0.7)][i - 1])
	for i in 4: write(["9", "3", "6", "1"][i], Vector3(-1.98, 1.4, -1.2 - i * 0.7), 0.5, Color(0.55, 0.52, 0.45), PI / 2, 1, null, "reenie-beanie")
	lamp(Color(1.0, 0.78, 0.5), 1.8, Vector3(0, 2.3, -2.4), 4.5, true); cyl(Mats.flat(Color(0.03, 0.05, 0.04)), 0.22, 0.12, Vector3(0, 2.42, -2.4), Vector3.ZERO, 0.04); out(Color(1.0, 0.78, 0.5), 6, Vector3(0, 2.0, -2.0))
func _ladder() -> void:
	shell(2.6, 2.7, 3.0, tile("plaster", Color(0.72, 0.68, 0.58)), tile("concrete", Color(0.55, 0.52, 0.46))); var q := node(Vector3(0.1, 0, -1.2)); for s in [-1, 1]: var l := prop("ladder", Vector3(0, 0, 0.28 * s), 0, 0.62, q); l.rotation.x = -s * 0.26
	guard(Vector3(0.1, 0.70, -1.1), 0.0, Color(0.85, 0.85, 0.7)); for i in 20: box(tile("plate", Color(0.12, 0.12, 0.13)), Vector3(0.17, 0.23, 0.012), Vector3(-1.0 + (i % 5) * 0.21, 0.14 + floorf(i / 5.0) * 0.26, -2.9)); write(str(i % 10), Vector3(-1.0 + (i % 5) * 0.21, 0.14 + floorf(i / 5.0) * 0.26, -2.888), 0.17, Color(0.9, 0.88, 0.8))
	prop("box", Vector3(0.8, 0, -2.2), 0.3)
	lamp(Color(1, 0.88, 0.68), 1.4, Vector3(-0.4, 2.3, -0.9), 4, true); out(Color(1, 0.88, 0.68), 6)
func _clocks() -> void:
	shell(3.2, 2.7, 4.0, tile("planks", Color(0.16, 0.13, 0.11)), tile("planks", Color(0.14, 0.11, 0.10))); var hs := []; var now := Time.get_time_dict_from_system()
	for i in 44:
		var side := i % 3; var o: Node3D = room.n.clock.duplicate(); add_child(o); var at := Vector3(rnd(-1.45, 1.45), rnd(0.35, 2.45), -3.96) if side == 0 else Vector3(-1.56 if side == 1 else 1.56, rnd(0.35, 2.45), rnd(-3.7, -0.35)); o.transform = Transform3D(Basis(Vector3.UP, [0.0, PI / 2, -PI / 2][side]).scaled(Vector3.ONE * rnd(0.6, 1.5)), at); var pair := {}
		for h in ["clock_h", "clock_m", "clock_s"]:
			var c: Node3D = o.find_child(h, true, false)
			if c == null: c = room.n[h].duplicate(); o.add_child(c); c.transform = room.n.clock.global_transform.affine_inverse() * room.n[h].get_parent().global_transform * room.home(h)
			pair[h] = [c, c.transform]
		hs.append(pair)
	lamp(Color(1.0, 0.76, 0.40), 1.5, Vector3(0, 2.0, -1.6), 5, true); out(Color(1.0, 0.76, 0.40), 6)
	ticks.append(func(_t, _d): var s := Time.get_time_dict_from_system(); var m: float = now.hour * 60 + now.minute; for p in hs: p.clock_h[0].transform = p.clock_h[1] * Transform3D(Basis(Vector3.BACK, -m / 720.0 * TAU), Vector3.ZERO); p.clock_m[0].transform = p.clock_m[1] * Transform3D(Basis(Vector3.BACK, -m / 60.0 * TAU), Vector3.ZERO); p.clock_s[0].transform = p.clock_s[1] * Transform3D(Basis(Vector3.BACK, -s.second / 60.0 * TAU), Vector3.ZERO))
func _void() -> void: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.20, 0.20, 0.205); m.cull_mode = BaseMaterial3D.CULL_FRONT; m.disable_fog = true; ball(m, 9, Vector3(0, 1.4, -8.95)); write("0", Vector3(0, 1.4, -4), 0.35, Color(0.21, 0.21, 0.215), 0, 1.02); out(Color(0.7, 0.7, 0.7), 2)
func _booth() -> void:
	shell(2.6, 2.5, 3.0, tile("foam", Color(0.30, 0.22, 0.36)), tile("carpet", Color(0.18, 0.14, 0.2)), tile("foam", Color(0.2, 0.16, 0.25))); prop("table", Vector3(0, 0, -1.5)); guard(Vector3(0, -0.34, -2.1), 0.0, Color(1.0, 0.7, 0.72)); prop("mic", Vector3(0.05, 0.76, -1.75), PI); prop("lamp", Vector3(-0.5, 0.76, -1.5), 0, 0.8); write("6 2 0 9", Vector3(0.35, 0.80, -1.3), 0.05, Color(0.1, 0.1, 0.1)).rotation.x = -1.3; box(Mats.flat(Color(0.10, 0.01, 0.01)), Vector3(0.6, 0.2, 0.05), Vector3(0, 2.15, -2.95)); var l := write("ON AIR", Vector3(0, 2.15, -2.92), 0.13, Color(1.0, 0.15, 0.10), 0, 3.0)
	lamp(Color(1.0, 0.66, 0.40), 0.9, Vector3(-0.5, 1.15, -1.35), 3, true); lamp(Color(1.0, 0.12, 0.08), 0.7, Vector3(0, 2.0, -2.5), 3); out(Color(1.0, 0.6, 0.42), 4); ticks.append(func(t_, _d): if t_ > 3.4: l.visible = false)
func _slam() -> void: _dark(); lamp(Color(1.0, 0.25, 0.12), 1.6, Vector3(0, 1.4, -2.0), 4); out(Color(1.0, 0.3, 0.15), 7)
func _flicker() -> void: _stars()
func _nested() -> void:
	var z := 0.0; var s := 1.0; var pap := tile("plaster", Color(0.34, 0.42, 0.58))
	for i in 8:
		var w := 2.6 * s; var h := 2.6 * s; var d := 1.3 * s; var o := node(Vector3(0, 0, z)); for sd in [-1, 1]: box(pap, Vector3(0.05, h, d), Vector3(sd * w / 2, h / 2, -d / 2), Vector3.ZERO, o); box(pap, Vector3((w - 0.80 * s) / 2, h, 0.04), Vector3(sd * (0.40 * s + (w - 0.8 * s) / 4), h / 2, -d), Vector3.ZERO, o)
		box(tile("planks", Color(0.22, 0.24, 0.28)), Vector3(w, 0.05, d), Vector3(0, -0.025, -d / 2), Vector3.ZERO, o); box(pap, Vector3(w, 0.05, d), Vector3(0, h, -d / 2), Vector3.ZERO, o); box(pap, Vector3(0.8 * s, h - 1.56 * s, 0.04), Vector3(0, (h + 1.56 * s) / 2, -d), Vector3.ZERO, o)
		z -= d; var ns := s * 0.755; var dr := door(Vector3(0, 0, z + 0.10 * s), ns)
		if i < 7: var leaf: Node3D = dr.find_child("door_leaf", true, false); leaf.transform = room.home("door_leaf") * Transform3D(Basis(Vector3.UP, -1.75), Vector3.ZERO)
		if i % 2 == 0: lamp(Color(1.0, 0.80, 0.55), 0.8 * s, Vector3(0, h * 0.85, z + d * 0.5), 3.0 * s)
		s = ns
	out(Color(1.0, 0.82, 0.58), 5)
func _mops() -> void:
	shell(1.5, 2.4, 1.1, tile("plaster", Color(0.62, 0.58, 0.48)), tile("concrete", Color(0.4, 0.38, 0.34))); var ms: Array[Node3D] = []; for i in 5: var m := node(Vector3(-0.42 + i * 0.21, 0, -0.65)); prop("mop", Vector3.ZERO, i, 1.05, m); m.rotation.x = -0.10; ms.append(m)
	box(tile("planks", Color(0.5, 0.36, 0.24)), Vector3(1.45, 0.03, 0.3), Vector3(0, 1.72, -0.92)); prop("paintpot", Vector3(0.4, 1.74, -0.9)); prop("roller", Vector3(-0.3, 1.78, -0.9)); lamp(Color(1, 0.85, 0.6), 0.8, Vector3(0, 2.2, -0.4), 3); out(Color(1, 0.85, 0.6), 3, Vector3(0, 1.9, -0.4))
	ticks.append(func(t_, _d): for i in 5: var q := maxf(0.0, t_ - 2.4 - i * 0.22); ms[i].rotation.x = minf(1.42, -0.10 + q * q * 2.6))
func _pinkwall() -> void:
	var m := tile("plaster", PINK, 0.06); box(m, Vector3(1.3, 2.3, 0.05), Vector3(0, 1.1, -0.14)); var dark := Mats.flat(Color(0.62, 0.22, 0.32), 0.4)
	for hx in [-0.13, 0.13]:
		var h := node(Vector3(hx, 1.42, -0.112)); ball(dark, 0.05, Vector3.ZERO, Vector3(1, 1.15, 0.05), h); for f in [[-0.066, 0.01, 0.7, 0.03], [-0.034, 0.082, 0.14, 0.036], [-0.006, 0.096, 0.0, 0.04], [0.022, 0.088, -0.12, 0.036], [0.046, 0.066, -0.3, 0.028]]: var c := ball(dark, 0.0125, Vector3(f[0], f[1], 0), Vector3(1, f[3] / 0.0125, 0.2), h); c.rotation.z = f[2]
	for i in 7: var d := cyl(m, 0.006, rnd(0.1, 0.4), Vector3(rnd(-0.45, 0.45), rnd(0.2, 1.0), -0.11)); d.name = "d%d" % i
	out(Color(1.0, 0.7, 0.75), 0.5, Vector3(0, 1.6, 0.5)); lamp(Color(1.0, 0.85, 0.85), 0.7, Vector3(0, 2.0, 0.7), 2.5)
## The same room as this one, seen from its door.
func _twin(tint := Color(0.35, 0.48, 0.72)) -> Node3D:
	var o := node(Vector3(0, 0, -2.0)); for n in ["shell", "papers", "console", "monitor", "north", "cabinet", "east", "west"]: var c: Node3D = room.get_node("A_" + n).duplicate(); o.add_child(c); _all_seen(c)
	for a in o.find_children("*", "Area3D", true, false) + o.find_children("*", "SpotLight3D", true, false): a.queue_free()
	var ch: Node3D = room.n.chair.duplicate(); o.add_child(ch); ch.position = Vector3(0.0, 0, -0.62); lamp(tint, 0.6, Vector3(0, 2.2, -2.0), 5); return o
func _selfroom() -> void:
	_twin(); guard(Vector3(0.0, -0.30, -2.55), PI); var a := AreaLight3D.new(); a.area_size = Vector2(1.05, 0.66); a.area_range = 5; a.light_color = Color(0.5, 1.0, 0.74); a.light_energy = 1.3; a.shadow_enabled = true; add_child(a); a.position = Vector3(-0.05, 1.52, -3.70); a.rotation = Vector3(-0.07, PI, 0); out(Color(0.45, 1.0, 0.7), 2.0)
	ticks.append(func(_t, _d): room.k.mon_text = "")
func _signs() -> void:
	shell(3.0, 2.7, 4.6, tile("concrete", Color(0.55, 0.58, 0.55)), tile("concrete", Color(0.42, 0.43, 0.42))); var s: Node3D = room.n.sign
	for sd in [-1, 1]:
		for j in 4:
			box(tile("plate", Color(0.4, 0.42, 0.44)), Vector3(0.55, 0.03, 4.2), Vector3(sd * 1.2, 0.30 + j * 0.60, -2.4)); for i in 8: var q := s.duplicate(); add_child(q); q.transform = Transform3D(Basis(Vector3.UP, -sd * 1.05).scaled(Vector3.ONE * 0.62), Vector3(sd * 1.1, 0.50 + j * 0.60, -0.55 - i * 0.48))
	for i in 9: var q := s.duplicate(); add_child(q); q.transform = Transform3D(Basis(Vector3.UP, rnd(-0.2, 0.2)) * Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 0.02 + i * 0.02, -3.1))
	lamp(Color(0.92, 0.97, 1.0), 1.7, Vector3(0, 2.4, -1.5), 5, true); lamp(Color(0.92, 0.97, 1.0), 1.0, Vector3(0, 2.4, -3.6), 4); out(Color(0.92, 0.97, 1.0), 7)
func _mouth() -> void:
	var m: Node3D = load("res://assets/models/mouth.glb").instantiate(); Mats.dress(m); add_child(m); for c in m.get_children(): if c is Node3D: c.position = Vector3.ZERO
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false): var mm: StandardMaterial3D = mi.get_surface_override_material(0).duplicate(); mm.roughness_texture = null; mm.roughness = 0.12; mm.metallic_texture = null; mm.metallic = 0.0; mm.cull_mode = BaseMaterial3D.CULL_DISABLED; mi.set_surface_override_material(0, mm)
	var l := lamp(Color(1.0, 0.36, 0.28), 1.8, Vector3(0, 1.5, -1.5), 4.5, true); lamp(Color(1.0, 0.25, 0.2), 0.9, Vector3(0, 1.1, -3.6), 3); out(Color(1.0, 0.40, 0.30), 5, Vector3(0, 1.5, -1.2)); ticks.append(func(t_, _d): var b := sin(t_ * 1.5); m.scale = Vector3(1 + b * 0.05, 1 + b * 0.04, 1 + b * 0.03); l.light_energy = 1.8 + b * 0.5)
func _pinkroom() -> void:
	shell(4.4, 2.6, 4.6, tile("plaster", PINK), tile("planks", Color(0.66, 0.46, 0.32)), tile("plaster", Color(0.95, 0.90, 0.84))); prop("armchair", Vector3(-1.5, 0, -3.6), 0.6); prop("bookcase", Vector3(1.55, 0, -4.35)); prop("table", Vector3(-1.5, 0, -1.6), PI / 2); prop("lamp", Vector3(-1.5, 0.76, -1.35)); item("mug_tea", Vector3(-1.35, 0.76, -1.75)); item("torch", Vector3(-1.6, 0.80, -1.9), 0.7); part("tank", Vector3(1.5, 0.8, -2.0), -PI / 2); prop("vaultlet", Vector3(1.5, -0.25, -2.0)); box(tile("carpet", Color(0.95, 0.75, 0.6)), Vector3(1.9, 0.02, 1.5), Vector3(0.1, 0.01, -2.2)); var pl: Node3D = room.n.plantleaf.duplicate(); add_child(pl); pl.transform = Transform3D(Basis(), Vector3(-0.4, 0.3, -4.1)); cyl(Mats.flat(Color(0.7, 0.32, 0.18), 0.8), 0.12, 0.3, Vector3(-0.4, 0.15, -4.1), Vector3.ZERO, 0.16)
	lamp(Color(1.0, 0.82, 0.62), 2.3, Vector3(0, 2.3, -1.9), 6, true); lamp(Color(1.0, 0.68, 0.40), 0.8, Vector3(-1.5, 1.2, -1.4), 3); lamp(Color(1.0, 0.8, 0.6), 1.0, Vector3(0, 2.2, -3.8), 5); out(Color(1.0, 0.72, 0.62), 12)
func _blueempty() -> void: _pinkroom(); var c: Node3D = room.n.chair.duplicate(); add_child(c); c.position = Vector3(0, 0, -2.3); var seat: Node3D = c.find_child("chair_seat", true, false); ticks.append(func(t_, d): if seat: seat.rotation.y += d * maxf(0.0, 3.6 - t_ * 0.42))
func _bluemeet() -> void: _pinkroom(); var p := guard(Vector3(0, 0, -1.15), 0.0, Color(1.0, 0.86, 0.86)); item("mug_tea", Vector3(0.25, 0.92, -0.95)); ticks.append(func(t_, _d): p.rotation.z = sin(t_ * 0.9) * 0.012)
func _hallway() -> void:
	shell(1.9, 2.5, 5.4, tile("stripes", Color(0.72, 0.60, 0.38)), tile("planks", Color(0.52, 0.34, 0.20)), tile("plaster", Color(0.85, 0.80, 0.7))); box(tile("carpet", Color(0.42, 0.08, 0.10)), Vector3(0.75, 0.015, 4.4), Vector3(0, 0.01, -2.5)); prop("table", Vector3(-0.72, 0, -2.2), PI / 2, 0.62); item("brasskey", Vector3(-0.72, 0.50, -2.2), 0, 1.4); prop("lamp", Vector3(-0.75, 0.48, -2.5), 0, 0.85); for i in 3: part("coat", Vector3(0.88, 1.1, -1.1 - i * 0.42), -PI / 2)
	box(glows(Color(1.0, 0.70, 0.32), 2.2), Vector3(0.72, 1.95, 0.02), Vector3(0.3, 0.98, -5.38)); for i in 4: box(tile("planks", Color(0.3, 0.2, 0.13)), Vector3(0.02, 0.30, 0.24), Vector3(-0.93, 1.55 + (i % 2) * 0.06, -1.0 - i * 0.45)); box(Mats.flat([Color(0.5, 0.6, 0.65), Color(0.7, 0.5, 0.45), Color(0.5, 0.6, 0.4), Color(0.7, 0.6, 0.4)][i], 0.6), Vector3(0.02, 0.24, 0.18), Vector3(-0.92, 1.55 + (i % 2) * 0.06, -1.0 - i * 0.45))
	lamp(Color(1.0, 0.70, 0.36), 1.6, Vector3(0.2, 1.6, -4.7), 6, true); lamp(Color(1.0, 0.76, 0.45), 1.0, Vector3(0, 2.2, -1.9), 4); out(Color(1.0, 0.74, 0.42), 9)
func _hallwayman() -> void: _hallway(); var p := guard(Vector3(0.05, 0, -0.75), 0.0, Color(0.85, 0.6, 0.75)); ticks.append(func(t_, _d): p.rotation.y = 0.0 if t_ < 1.8 else lerpf(p.rotation.y, 0.8 if t_ < 3.0 else (-0.8 if t_ < 4.2 else 0.0), 0.12))
func _beds() -> void:
	shell(4.6, 2.8, 12, tile("tile", Color(0.32, 0.38, 0.52)), tile("tile", Color(0.24, 0.26, 0.34)), tile("plaster", Color(0.24, 0.28, 0.4))); var bs: Array[Node3D] = []
	for i in 9:
		for s in [-1, 1]: var b := prop("bed", Vector3(s * 1.45, 0, -1.5 - i * 1.18), -s * PI / 2, 0.92); if i > 0 or s < 0: var p := guard(Vector3(s * 0.55, 0.56, -1.5 - i * 1.18), 0.0); p.rotation = Vector3(-PI / 2, 0, 0); p.basis = Basis(Vector3.UP, s * PI / 2) * Basis(Vector3.RIGHT, -PI / 2); p.scale = Vector3(0.9, 0.9, 0.6); bs.append(b)
	write("YOU'VE EARNED IT", Vector3(1.95, 0.60, -1.5), 0.04, Color(0.1, 0.1, 0.12), -PI / 2); for i in 3: lamp(Color(0.45, 0.60, 1.0), 0.8, Vector3(0, 2.5, -1.6 - i * 3.6), 5, i == 0)
	out(Color(0.5, 0.64, 1.0), 5); ticks.append(func(t_, _d): for b in bs: b.scale.y = 0.92 + sin(t_ * 1.5) * 0.02)
func _mirror() -> void:
	_twin(); var p := guard(Vector3(0, 0, -1.35), 0.0); var l := lamp(Color(1.0, 0.93, 0.8), 1.5, Vector3(0, 1.5, 0.2), 4, true); out(Color(0.6, 0.8, 1.0), 2); ticks.append(func(t_, _d): p.position.z = -1.35 + 0.5 * smoothstep(3.0, 6.0, t_); p.rotation.z = 0.10 * smoothstep(2.4, 3.6, t_); l.light_energy = 1.5)
func _spiral() -> void:
	var a := 0.0; var at := Vector3.ZERO; var s := 1.0; var w := tile("plaster", Color(0.36, 0.44, 0.60)); var fl := tile("planks", Color(0.26, 0.24, 0.24))
	for i in 15:
		var o := node(at, a); var L := 1.35 * s; for sd in [-1, 1]: box(w, Vector3(0.05, 2.5 * s, L * 1.12), Vector3(sd * 0.72 * s, 1.25 * s, -L / 2), Vector3.ZERO, o)
		box(fl, Vector3(1.45 * s, 0.05, L * 1.12), Vector3(0, -0.025, -L / 2), Vector3.ZERO, o); box(w, Vector3(1.45 * s, 0.05, L * 1.12), Vector3(0, 2.5 * s, -L / 2), Vector3.ZERO, o); if i % 3 == 0: var l := lamp(Color(1.0, 0.78, 0.48), 0.9 * s + 0.1, Vector3.ZERO, 2.6 * s + 0.4); l.reparent(o, false); l.position = Vector3(0, 2.2 * s, -L / 2)
		at += Basis(Vector3.UP, a) * Vector3(0, 0, -L * 0.96); a += 0.30; s *= 0.885
	door(at, 0.10, a); out(Color(1.0, 0.8, 0.5), 5)
func _stars() -> void:
	stars(1500, 9, 26); var p := func(dot: int) -> Vector3: return Vector3(((dot - 1) % 3 - 1) * 1.7, 2.9 - floorf((dot - 1) / 3.0) * 1.3, -8.5)
	var big: Array[Node3D] = []; for n in [4, 2, 6, 8, 5]: big.append(ball(glows(Color(1.0, 0.96, 0.75), 6), 0.075, p.call(n)))
	var seq := [4, 2, 6, 8, 5]; for i in 4: var x: Vector3 = p.call(seq[i]); var y: Vector3 = p.call(seq[i + 1]); var b := box(glows(Color(0.35, 0.45, 1.0), 0.9), Vector3(0.012, 0.012, x.distance_to(y)), (x + y) / 2); b.basis = (Basis.looking_at((y - x).normalized(), Vector3.RIGHT if absf((y - x).normalized().y) > 0.9 else Vector3.UP))
	out(Color(0.55, 0.65, 1.0), 3); ticks.append(func(t_, _d): var q := 1.0 + maxf(0.0, t_ - 3.0) * 0.9; big[4].scale = Vector3.ONE * q; big[4].position.z = -8.5 + maxf(0.0, t_ - 3.0) * 0.9)
func _cats() -> void:
	shell(3.6, 2.5, 4.2, tile("stripes", Color(0.86, 0.56, 0.34)), tile("carpet", Color(0.55, 0.30, 0.18)), tile("plaster", Color(0.9, 0.8, 0.65))); for y in [0.45, 0.92, 1.40]: box(tile("planks", Color(0.5, 0.34, 0.2)), Vector3(3.5, 0.04, 0.42), Vector3(0, y, -2.6 - y))
	prop("armchair", Vector3(1.1, 0, -1.7), -0.6); var cs: Array[Node3D] = []
	for i in 38:
		var r := i % 5; var at := Vector3(-1.55 + (i % 8) * 0.44 + rnd(-0.06, 0.06), 0.0, -0.9 - i * 0.045)
		if r > 1: var y: float = [0.47, 0.94, 1.42][r - 2]; at.y = y; at.z = -2.58 - y
		var c := part("cat", at, rnd(-0.5, 0.5), rnd(0.85, 1.05)); c.visible = true; cs.append(c)
	lamp(Color(1.0, 0.72, 0.38), 1.9, Vector3(0, 2.1, -1.3), 5, true); out(Color(1.0, 0.75, 0.42), 8); ticks.append(func(t_, _d): for i in cs.size(): var h: Node3D = cs[i].find_child("cat_head", true, false); if h: h.rotation.y = sin(t_ * 0.7 + i * 1.7) * 0.4)
func _dot() -> void: var b := ball(glows(Color.WHITE, 8), 0.006, Vector3(0.36, 1.45, -0.6)); crack = true; out(Color.WHITE, 0.6, Vector3(0, 1.5, -1.0)); ticks.append(func(t_, _d): b.scale = Vector3.ONE * (1.0 + sin(t_ * 6.0) * 0.3))
func _lab() -> void:
	shell(4.4, 2.8, 5.4, tile("tile", Color(0.80, 0.88, 0.86)), tile("tile", Color(0.6, 0.66, 0.65))); for i in 17: guard(Vector3((i % 9 - 4) * 0.46 + (0.23 if i > 8 else 0.0), 0, -3.2 if i > 8 else -2.5), rnd(-0.5, 0.5), Color(2.2, 2.2, 2.2))
	prop("labtable", Vector3(0, 0, -1.55)); write("WHAT WILL PRESS IT FIRST?", Vector3(0, 2.4, -5.3), 0.22, Color(0.05, 0.3, 0.12)); for i in 30: box(Mats.flat(Color(0.25, 0.5, 0.3), 0.9), Vector3(0.13, 0.003, 0.06), Vector3(rnd(-0.7, 0.7), 0.90, rnd(-1.8, -1.35)), Vector3(0, rnd(0, 3), 0))
	lamp(Color(0.92, 1.0, 0.98), 2.0, Vector3(0, 2.5, -1.6), 6, true); lamp(Color(0.92, 1.0, 0.98), 1.4, Vector3(0, 2.5, -4), 5); out(Color(0.92, 1.0, 0.98), 11)
func _choir() -> void:
	shell(4.4, 3.4, 6, tile("rock", Color(0.30, 0.30, 0.36)), tile("concrete", Color(0.25, 0.25, 0.28)), tile("rock", Color(0.12, 0.12, 0.16))); var ps: Array[Node3D] = []
	for j in 3: box(tile("planks", Color(0.2, 0.14, 0.1)), Vector3(4.2, 0.3 * (j + 1), 0.6), Vector3(0, 0.15 * (j + 1), -2.4 - j * 0.7)); for i in 8: ps.append(guard(Vector3((i - 3.5) * 0.5 + (j % 2) * 0.2, 0.3 * (j + 1), -2.4 - j * 0.7), 0, Color(0.75, 0.72, 0.8)))
	prop("stand", Vector3(0, 0, -1.2)); for i in 10: prop("candle", Vector3(-2.0 + i * 0.44, 0.0, -1.75))
	var l := lamp(Color(1.0, 0.62, 0.26), 1.6, Vector3(0, 0.5, -1.6), 5, true); lamp(Color(0.4, 0.5, 1.0), 0.5, Vector3(0, 3.0, -4), 5); out(Color(1.0, 0.66, 0.32), 5, Vector3(0, 0.8, -1.5)); ticks.append(func(t_, _d): l.light_energy = 1.6 + sin(t_ * 13.0) * 0.1 + sin(t_ * 7.0) * 0.12; for i in ps.size(): ps[i].rotation.z = sin(t_ * 1.1 + (i % 8) * 0.1) * 0.03)
func _server() -> void:
	shell(3.0, 2.7, 8, tile("plate", Color(0.14, 0.16, 0.18)), tile("plate", Color(0.2, 0.22, 0.24)), tile("plate", Color(0.08, 0.09, 0.1))); for i in 10: for s in [-1, 1]: prop("rack", Vector3(s * 1.0, 0, -0.95 - i * 0.72), -s * PI / 2)
	box(Mats.flat(Color(0.02, 0.03, 0.02)), Vector3(0.7, 0.5, 0.05), Vector3(0, 1.5, -6.5)); var l := write("", Vector3(0, 1.5, -6.46), 0.06, Color(0.4, 1.0, 0.5), 0, 2.4, null, "vt323"); var full := "WHAT I HAVE BEEN\nTRYING TO SAY\nSINCE 1983 IS"
	lamp(Color(0.35, 1.0, 0.5), 1.0, Vector3(0, 1.6, -5.8), 4); lamp(Color(0.3, 0.55, 1.0), 1.0, Vector3(0, 2.4, -1.6), 4, true); out(Color(0.35, 0.75, 1.0), 4); ticks.append(func(t_, _d): l.text = full.substr(0, int(maxf(0.0, t_ - 1.5) * 9.0)) + ("_" if fmod(t_, 0.8) < 0.4 else ""))
func _screenroom() -> void: _twin(Color(0.2, 0.3, 0.6)); guard(Vector3(0, -0.30, -2.55), PI, Color(0.85, 0.85, 0.95)); lamp(Color(0.6, 0.85, 1.0), 1.4, Vector3(0, 1.4, -3.2), 3.5, true); out(Color(0.5, 0.8, 1.0), 3)
func _inside() -> void: shell(3.4, 2.7, 6, tile("concrete", Color(0.32, 0.34, 0.36)), tile("concrete", Color(0.25, 0.26, 0.28))); door(Vector3(0, 0, -0.10), 1.0, PI); out(Color(0.7, 0.8, 1.0), 0.0); lamp(Color(0.7, 0.82, 1.0), 1.0, Vector3(0.4, 2.3, -2.2), 5, true); write("they hate it when you do that", Vector3(0, 1.36, -0.22), 0.07, Color(0.8, 0.8, 0.7), PI, 1, null, "reenie-beanie")
func _bluefear() -> void: _pinkroom(); var p := guard(Vector3(0.4, 0, -3.6), 0.0, Color(1.0, 0.86, 0.86)); ticks.append(func(t_, _d): p.position.z = -3.6 - minf(0.5, maxf(0.0, t_ - 2.0) * 0.12); p.position.x = 0.4 + sin(t_ * 34.0) * 0.003)
func _meadow(sun := true) -> void:
	box(tile("grass", Color(0.35, 0.55, 0.18)), Vector3(40, 0.1, 40), Vector3(0, -0.06, -20)); var sky := StandardMaterial3D.new(); sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sky.albedo_color = Color(0.62, 0.80, 0.98) * 1.2; sky.cull_mode = BaseMaterial3D.CULL_FRONT; sky.disable_fog = true; ball(sky, 22, Vector3(0, 0, -21.5)); for i in 30: prop("grass", Vector3(rnd(-3.4, 3.4), 0, rnd(-7, -0.2)), rnd(0, 6), rnd(0.7, 1.2))
	for i in 5: prop("tree", Vector3(rnd(-8, 8), 0, rnd(-15, -7)), rnd(0, 6), rnd(0.8, 1.4))
	if sun: var d := DirectionalLight3D.new(); d.light_color = Color(1.0, 0.92, 0.74); d.light_energy = 1.6; d.shadow_enabled = true; d.rotation = Vector3(-0.8, 0.5, 0); d.directional_shadow_max_distance = 16; add_child(d)
func _outside() -> void: _meadow(false); lamp(Color(1.0, 0.93, 0.75), 6, Vector3(1.5, 4, -2.5), 12); lamp(Color(1.0, 0.93, 0.75), 6, Vector3(-3, 5, -8), 14); out(Color(1.0, 0.94, 0.80), 26, Vector3(0.6, 2.6, -2.4)); bright = true
func _comedy() -> void:
	shell(4.0, 2.8, 5, tile("brick", Color(0.42, 0.20, 0.15)), tile("planks", Color(0.32, 0.22, 0.15)), tile("plaster", Color(0.06, 0.06, 0.07))); box(tile("planks", Color(0.45, 0.30, 0.18)), Vector3(3.2, 0.24, 1.8), Vector3(0, 0.12, -3.6)); prop("mic", Vector3(0, 1.32, -3.0), 0, 1.4); cyl(Mats.get_mat("m_beacon"), 0.012, 1.1, Vector3(0, 0.78, -3.0)); prop("stool", Vector3(0.6, 0.24, -3.4)); item("mug_water", Vector3(0.6, 0.72, -3.4))
	var s := SpotLight3D.new(); s.light_color = Color(1, 0.94, 0.8); s.light_energy = 14; s.spot_range = 6; s.spot_angle = 17; s.shadow_enabled = true; add_child(s); s.position = Vector3(-1.0, 2.7, -0.8); s.basis = Basis.looking_at(Vector3(0, 0.3, -3.3) - s.position); lamp(Color(1.0, 0.3, 0.2), 0.7, Vector3(0, 2.4, -2.2), 5); out(Color(1.0, 0.5, 0.3), 4)
func _nook() -> void: shell(1.5, 2.4, 1.5, tile("plaster", Color(0.62, 0.56, 0.46)), tile("planks", Color(0.4, 0.3, 0.22))); prop("stool", Vector3(0, 0, -0.95)); prop("candle", Vector3(0, 0.48, -0.95)); write("thank you", Vector3(0, 1.35, -1.44), 0.10, Color(0.25, 0.2, 0.16), 0, 1, null, "reenie-beanie"); var l := lamp(Color(1.0, 0.66, 0.30), 1.0, Vector3(0, 0.85, -0.85), 3, true); out(Color(1.0, 0.70, 0.36), 3, Vector3(0, 1.0, -0.7)); ticks.append(func(t_, _d): l.light_energy = 1.0 + sin(t_ * 12.0) * 0.08 + sin(t_ * 5.0) * 0.08)
func _decorator() -> void:
	shell(2.4, 2.7, 3.0, tile("plaster", Color(0.88, 0.84, 0.76)), tile("planks", Color(0.55, 0.46, 0.36))); box(tile("carpet", Color(0.85, 0.83, 0.78)), Vector3(1.8, 0.012, 1.8), Vector3(0, 0.008, -1.6), Vector3(0, 0.2, 0)); for s in [-1, 1]: prop("ladder", Vector3(0.2, 0, -1.7 + 0.3 * s), 0, 0.62).rotation.x = -s * 0.26
	prop("paintpot", Vector3(-0.4, 0.01, -1.2)); prop("paintpot", Vector3(0.7, 0.01, -1.4), 1.0); prop("roller", Vector3(-0.2, 0.05, -1.0), 0.6); cyl(Mats.flat(Color(0.5, 0.08, 0.06), 0.4), 0.05, 0.26, Vector3(0.7, 0.13, -1.0)); write("back in 20 mins", Vector3(0.2, 1.3, -1.32), 0.10, Color(0.15, 0.15, 0.2), 0, 1, null, "reenie-beanie"); lamp(Color(1.0, 0.92, 0.78), 1.6, Vector3(-0.5, 2.3, -0.9), 4.5, true); out(Color(1.0, 0.92, 0.78), 7)
func _bluegiant() -> void:
	_pinkroom(); for c in get_children(): if c is Node3D: c.position *= 7.0; c.scale *= 7.0; if c is Light3D: c.set("omni_range", 44.0); c.light_energy *= 14.0
	guard(Vector3(0.6, -1.5, -9.5), 0.0, Color(1.0, 0.86, 0.86), 6.2); cyl(Mats.flat(Color(0.92, 0.92, 0.9), 0.15), 0.9, 0.12, Vector3(-0.6, 0.06, -3.2), Vector3.ZERO, 1.25); cyl(Mats.flat(Color(0.98, 0.97, 0.93), 0.1), 1.0, 0.02, Vector3(-0.6, 0.12, -3.2))
func _light() -> void: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(2.2, 2.0, 1.7); m.cull_mode = BaseMaterial3D.CULL_FRONT; ball(m, 6, Vector3(0, 1.4, -5.9)); bright = true; out(Color(1.0, 0.92, 0.75), 34, Vector3(0, 1.6, -0.9))
func _dark() -> void: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.001, 0.001, 0.002); m.cull_mode = BaseMaterial3D.CULL_FRONT; ball(m, 6, Vector3(0, 1.4, -5.9)); out(Color(0.4, 0.5, 0.9), 0.0)
func _cosy() -> void: shell(2.8, 2.4, 3.2, tile("stripes", Color(0.72, 0.40, 0.28)), tile("carpet", Color(0.5, 0.22, 0.14)), tile("planks", Color(0.4, 0.26, 0.16))); prop("armchair", Vector3(0.55, 0, -2.2), -0.45); prop("lamp", Vector3(-0.8, 0.52, -2.5)); prop("table", Vector3(-0.8, 0, -2.5), 0, 0.68); item("mug_tea", Vector3(-0.6, 0.52, -2.3)); prop("bookcase", Vector3(-1.2, 0, -1.3), PI / 2, 0.9); box(tile("carpet", Color(0.75, 0.55, 0.25)), Vector3(0.7, 0.05, 0.62), Vector3(0.55, 0.52, -2.0), Vector3(0.2, -0.45, 0.05)); part("cat", Vector3(0.0, 0.0, -1.5), 0.8).visible = true; lamp(Color(1.0, 0.66, 0.32), 1.7, Vector3(-0.75, 1.05, -2.2), 4.5, true); out(Color(1.0, 0.66, 0.34), 7)
func _colours() -> void:
	var rings: Array[MeshInstance3D] = []; for i in 26: var tm := TorusMesh.new(); tm.inner_radius = 1.15; tm.outer_radius = 1.4; rings.append(_mesh(tm, glows(Color.from_hsv(fmod(i * 0.09, 1.0), 0.85, 1.0), 2.0), Vector3(0, 1.1, -i * 0.42), Vector3(PI / 2, 0, 0), null))
	bright = true; out(Color(1.0, 0.5, 0.9), 10); ticks.append(func(t_, _d): for i in rings.size(): rings[i].position.z = -fmod(i * 0.42 + 40.0 - t_ * 1.6, 10.9); rings[i].scale = Vector3(1 + 0.16 * sin(t_ * 2 + i), 1, 1 + 0.16 * cos(t_ * 1.7 + i)); glow = Color.from_hsv(fmod(t_ * 0.3, 1.0), 0.7, 1.0))
func _checklist() -> void:
	shell(2.6, 2.7, 3.2, tile("plaster", Color(0.62, 0.66, 0.72)), tile("concrete", Color(0.45, 0.46, 0.5))); box(tile("plaster", Color(0.95, 0.93, 0.85)), Vector3(1.5, 2.2, 0.02), Vector3(0, 1.25, -3.15)); var y := 2.1; for i in 10: write("%d." % (i + 1), Vector3(-0.60, y, -3.13), 0.10, Color(0.12, 0.12, 0.15)); box(Mats.flat(Color(0.2, 0.2, 0.24)), Vector3(0.75, 0.012, 0.004), Vector3(-0.08, y, -3.13)); write("/", Vector3(0.50, y, -3.12), 0.18, Color(0.05, 0.45, 0.12), 0, 1, null, "reenie-beanie"); y -= 0.175
	write("WELL DONE", Vector3(0, 0.32, -3.12), 0.17, Color(0.65, 0.08, 0.06)); lamp(Color(1.0, 0.95, 0.85), 2.0, Vector3(0, 2.4, -1.6), 5, true); out(Color(1.0, 0.95, 0.85), 9)
func _lampdoor() -> void:
	_dark(); var g := Mats.get_mat("m_matrix_on"); var d := Mats.get_mat("m_matrix"); var pic: Array = GameRules._Codes.PICTURES.get("drawadoor", GameRules._Codes.PICTURES.values()[0])
	for r in 7: for c in 7: box(g if String(pic[r])[c] == "#" else d, Vector3(0.13, 0.26, 0.06), Vector3((c - 3) * 0.165, 1.95 - r * 0.30, -0.9 - (0.0 if String(pic[r])[c] == "#" else 0.05)))
	lamp(Color(0.3, 1.0, 0.5), 1.4, Vector3(0, 1.3, -0.4), 3); out(Color(0.3, 1.0, 0.5), 6)
func _grin() -> void:
	_dark(); var tooth := tile("plaster", Color(0.85, 0.80, 0.62), 0.12); var gum := Mats.flat(Color(0.25, 0.03, 0.04), 0.1); var o := node(Vector3(0, 0.95, -1.7)); for i in 23: var x := (i - 11) / 11.0; var y := x * x * 0.55 - 0.12; for u in [1, -1]: var h := 0.17 - 0.05 * absf(x); var tt := box(tooth, Vector3(0.082, h, 0.05), Vector3(x * 1.0, y + u * h * 0.52, -absf(x) * 0.25), Vector3(0, -x * 0.35, x * 0.5), o); tt.name = "t"; ball(gum, 0.06, Vector3(x * 1.0, y + u * (h + 0.04), -0.03 - absf(x) * 0.25), Vector3(0.9, 0.7, 0.7), o)
	for e in [[-0.42, 0.85], [0.33, 0.90], [0.55, 0.72]]: ball(glows(Color(0.95, 1.0, 0.9), 3), 0.022, Vector3(e[0], e[1], -0.2), Vector3.ONE, o)
	var l := lamp(Color(0.9, 1.0, 0.8), 0.8, Vector3(0, 1.0, -0.6), 2.6); out(Color(0.6, 0.9, 0.6), 0.6); ticks.append(func(t_, _d): var q := smoothstep(0.5, 5.0, t_); o.scale = Vector3(0.55 + 0.6 * q, 0.7 + 0.3 * q, 1); o.position.z = -1.9 + 0.75 * q; l.position.z = o.position.z + 0.9)
func _delivery() -> void:
	shell(3.4, 2.7, 4, tile("brick", Color(0.55, 0.48, 0.40)), tile("concrete", Color(0.5, 0.48, 0.44))); for i in 6: prop(["crate", "box", "doorbox"][i % 3], Vector3(-1.2 + (i % 3) * 1.1, 0, -3.2 + (i % 2) * 0.6), rnd(-0.4, 0.4))
	prop("ladder", Vector3(1.4, 0, -2.0), 0.4).rotation.x = -0.2; lamp(Color(1.0, 0.84, 0.55), 1.8, Vector3(0, 2.3, -1.6), 5, true); out(Color(1.0, 0.84, 0.55), 7)
func _devgrid() -> void:
	var sh := StandardMaterial3D.new(); var img := Image.create(64, 64, false, Image.FORMAT_RGB8); img.fill(Color(0.30, 0.31, 0.33)); for i in 64: img.set_pixel(i, 0, Color(0.55, 0.56, 0.6)); img.set_pixel(0, i, Color(0.55, 0.56, 0.6))
	sh.albedo_texture = ImageTexture.create_from_image(img); sh.uv1_triplanar = true; sh.uv1_scale = Vector3.ONE * 2; sh.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; box(sh, Vector3(5, 0.1, 5), Vector3(0, -0.05, -2.5)); for i in 14: box(sh, Vector3(rnd(0.3, 1), rnd(0.3, 1.8), rnd(0.3, 1)), Vector3(rnd(-2.2, 2.2), rnd(0.2, 0.9), rnd(-4.6, -2.4)))
	cyl(sh, 0.3, 1.7, Vector3(0.9, 0.85, -1.9)); ball(sh, 0.24, Vector3(0.9, 1.95, -1.9)); box(tile("plaster", Color(1.0, 0.92, 0.4)), Vector3(0.62, 0.46, 0.01), Vector3(-0.05, 1.4, -1.5)); write("You weren't supposed to\ncome round the back.\nHello, though.", Vector3(-0.05, 1.4, -1.49), 0.085, Color(0.1, 0.1, 0.2), 0, 1, null, "reenie-beanie"); write("chamber_final_FINAL_v2", Vector3(0.9, 2.35, -1.9), 0.07, Color(1, 0.4, 1), 0, 2, null, "vt323")
	lamp(Color.WHITE, 2.4, Vector3(0, 2.6, -1.0), 7, true); out(Color(0.9, 0.95, 1.0), 9)
func _record() -> void: _light(); write("00:00:%02d" % clampi(int(room.g.state.real), 1, 59), Vector3(0, 1.6, -2.2), 0.42, Color(0.75, 0.08, 0.06), 0, 1.01)
func _final() -> void: shell(2.8, 2.5, 3.2, tile("plaster", PINK, 0.12), tile("planks", Color(0.6, 0.44, 0.32)), tile("plaster", Color(0.95, 0.88, 0.82))); var c: Node3D = room.n.chair.duplicate(); add_child(c); c.position = Vector3(0.0, 0, -2.0); prop("paintpot", Vector3(0.45, 0, -1.6)); box(tile("plaster", Color(0.95, 0.94, 0.88), 0.3), Vector3(0.9, 0.3, 0.02), Vector3(-0.75, 0.16, -2.8), Vector3(-0.25, 0.3, 0)); item("pen", Vector3(-0.6, 0.02, -2.4)); lamp(Color(1.0, 0.84, 0.68), 2.0, Vector3(0, 2.2, -1.4), 5, true); out(Color(1.0, 0.75, 0.66), 10)
