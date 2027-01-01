class_name Chamber
extends Node3D
## What is behind the door. It depends how you opened it.
## x is your right, y up, and -z is away from you. The threshold is z = 0.
## The places themselves are in view/sets/: one method per place. This file holds what they are built with. List of places: docs/production/SETS.md

const LIBS := ["homes", "offices", "stores", "again", "elsewhere"]
const PINK := Color(0.93, 0.45, 0.56)
const OWN := 1 << 11 ## a layer of its own: lamps in here do not shine through the wall into the guard room
var room: Room
var ticks: Array[Callable] = []
var glow := Color(1, 0.9, 0.75) ## what comes out past the door
var glow_e := 8.0
var glow_at := Vector3(0, 1.75, -2.6)
var bright := false
var crack := false
var t := 0.0
var place: Place
var rng := RandomNumberGenerator.new() ## its own dice: a place looks the same every time, however slowly it is built
signal built
var made := true ## false while it is still being built
var budget := 0 ## millionths of a second that building may take from one picture; 0: all at once
var since := 0
var longest := 0 ## the longest piece of work so far, for view/sets/check.gd
var steps := [] ## and all of them, for view/sets/slow.gd
static var shadows := 2 ## the same for shadows alone
static var quality := 2 ## 0 Low, 1 Medium, 2 High, 3 Ultra. main.gd sets it
static var props: Node3D
static var mats := {}

# ------------------------------------------------------------------ surfaces
## name = [metres one picture covers, its average colour]. The pictures: art/sets_tiles.py
const SCANS := {ashlar = [2.0, Vector3(0.166, 0.156, 0.120)], bark = [0.8, Vector3(0.197, 0.137, 0.084)], block = [1.2, Vector3(0.314, 0.376, 0.412)], boards = [1.3, Vector3(0.111, 0.074, 0.043)], breeze = [1.9, Vector3(0.240, 0.240, 0.237)], brick = [1.15, Vector3(0.250, 0.164, 0.101)], carpet = [0.8, Vector3(0.501, 0.438, 0.296)], check = [1.2, Vector3(0.160, 0.118, 0.090)], chipped = [2.0, Vector3(0.328, 0.327, 0.302)],
	cloth = [0.5, Vector3(0.106, 0.105, 0.106)], concrete = [2.2, Vector3(0.483, 0.483, 0.483)], earth = [1.0, Vector3(0.091, 0.050, 0.034)], encaustic = [1.0, Vector3(0.364, 0.227, 0.098)], floor = [2.4, Vector3(0.713, 0.701, 0.710)], foam = [0.5, Vector3(0.011, 0.011, 0.011)], grass = [1.0, Vector3(0.121, 0.155, 0.031)], moss = [1.5, Vector3(0.319, 0.295, 0.100)], panels = [0.6, Vector3(0.060, 0.067, 0.069)], paper = [2.0, Vector3(0.727, 0.730, 0.694)],
	parquet = [1.0, Vector3(0.102, 0.038, 0.005)], planks = [1.1, Vector3(0.136, 0.063, 0.019)], plaster = [2.0, Vector3(0.516, 0.522, 0.495)], plate = [0.5, Vector3(0.149, 0.154, 0.167)], rock = [1.6, Vector3(0.080, 0.075, 0.062)], sheet = [1.5, Vector3(0.323, 0.331, 0.343)], styro = [1.0, Vector3(0.817, 0.829, 0.862)], terrazzo = [0.7, Vector3(0.684, 0.654, 0.616)], tile = [1.2, Vector3(0.522, 0.560, 0.547)], wood = [1.2, Vector3(0.356, 0.193, 0.105)]}
static func lin(c: Color) -> Vector3: var q := c.srgb_to_linear(); return Vector3(q.r, q.g, q.b)
## A wall, floor or moulding for Shell. col is the colour it should have on average (white: leave it as it was scanned).
## o: m metres per picture, turn, ink pattern (ink_m metres, a and b its colours, on, dent), grime, damp, path, gloss, bump, metal, wet, glow, shade
static func surf(n: String, col := Color.WHITE, o := {}) -> ShaderMaterial:
	var key := "%s%s%s" % [n, col, o]
	if mats.has(key): return mats[key]
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/place.gdshader"); var q: Array = SCANS[n]; mats[key] = m
	m.set_shader_parameter("map_a", load(Mats.TEX + "w_%s_a.webp" % n)); m.set_shader_parameter("map_b", load(Mats.TEX + "w_%s_b.webp" % n)); m.set_shader_parameter("cloud", load(Mats.TEX + "w_noise.webp")); m.set_shader_parameter("rep", 1.0 / float(o.get("m", q[0])))
	if col != Color.WHITE: var v := lin(col); var a: Vector3 = q[1]; m.set_shader_parameter("tint", Vector3(v.x / a.x, v.y / a.y, v.z / a.z))
	if o.has("ink"): m.set_shader_parameter("ink", load(Mats.TEX + "p_%s.webp" % o.ink)); m.set_shader_parameter("ink_rep", 1.0 / float(o.get("ink_m", 0.6))); m.set_shader_parameter("ink_on", o.get("on", 1.0)); m.set_shader_parameter("ink_dent", o.get("dent", 0.0)); m.set_shader_parameter("ink_a", lin(o.get("a", Color.WHITE))); m.set_shader_parameter("ink_b", lin(o.get("b", o.get("a", Color.WHITE))))
	if o.has("dirt"): m.set_shader_parameter("dirt", lin(o.dirt))
	for k in ["turn", "grime", "damp", "path", "gloss", "bump", "metal", "wet", "glow", "shade"]: if o.has(k): m.set_shader_parameter(k, o[k])
	return m
## The same surfaces laid on from all sides, for loose pieces without texture coordinates. Old names still work.
const OLD := {dirt = ["earth", 0.34], stripes = ["paper", 0.56], tally = ["plaster", 0.49], brick = ["brick", 0.40], carpet = ["carpet", 0.43], concrete = ["concrete", 0.31], foam = ["foam", 0.135], grass = ["grass", 0.31], planks = ["planks", 0.41], plaster = ["plaster", 0.58], plate = ["plate", 0.31], rock = ["rock", 0.26], tile = ["tile", 0.66]}
static func tile(n: String, tint := Color.WHITE, rough := 0.9, scale := 0.78) -> StandardMaterial3D:
	var key := "%s%s%.2f%.2f" % [n, tint.to_html(), rough, scale]
	if not mats.has(key):
		var w: String = OLD[n][0] if OLD.has(n) else n; var k: float = OLD[n][1] if OLD.has(n) else 0.5; var a: Vector3 = SCANS[w][1]; var v := lin(tint) * k; var m := StandardMaterial3D.new(); mats[key] = m
		m.albedo_texture = load(Mats.TEX + "w_%s_a.webp" % w); m.albedo_color = Color(v.x / a.x, v.y / a.y, v.z / a.z).linear_to_srgb(); m.normal_enabled = true; m.normal_texture = load(Mats.TEX + "w_%s_b.webp" % w); m.roughness = rough; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * scale / 0.78 / float(SCANS[w][0]); m.uv1_triplanar_sharpness = 6.0
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mats[key]
static func glows(c: Color, e := 3.0) -> StandardMaterial3D: return Mats.flat(Color(c.r * 0.4, c.g * 0.4, c.b * 0.4), 0.6, 0, e, c)

# ------------------------------------------------------------------ simple shapes and things that stand about
## How many sides a round thing needs: small ones few, and fewer on Low.
static func fine(r: float, most: int) -> int: return clampi(int((8.0 + sqrt(r) * 40.0) * (0.7 if quality == 0 else 1.0)), 6, most)
func box(m: Material, size: Vector3, at: Vector3, rot := Vector3.ZERO, into: Node3D = null) -> MeshInstance3D: var b := BoxMesh.new(); b.size = size; return _mesh(b, m, at, rot, into)
func ball(m: Material, r: float, at: Vector3, sc := Vector3.ONE, into: Node3D = null) -> MeshInstance3D: var b := SphereMesh.new(); b.radius = r; b.height = r * 2; var n := fine(r * maxf(sc.x, maxf(sc.y, sc.z)), 24); b.radial_segments = n; b.rings = maxi(3, n / 2); var o := _mesh(b, m, at, Vector3.ZERO, into); o.scale = sc; return o
func cyl(m: Material, r: float, h: float, at: Vector3, rot := Vector3.ZERO, r2 := -1.0, into: Node3D = null) -> MeshInstance3D: var b := CylinderMesh.new(); b.bottom_radius = r; b.top_radius = r if r2 < 0 else r2; b.height = h; b.radial_segments = fine(maxf(b.bottom_radius, b.top_radius), 20); b.rings = 0; return _mesh(b, m, at, rot, into)
func _mesh(b: Mesh, m: Material, at: Vector3, rot: Vector3, into: Node3D) -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = b; o.material_override = m; (into if into else self).add_child(o); o.position = at; o.rotation = rot; return o
func lamp(c: Color, e: float, at: Vector3, r := 6.0, shadow := false) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = r; l.position = at; l.shadow_enabled = shadow; l.light_size = 0.06; l.shadow_normal_bias = 1.0; add_child(l); return l
## The light that falls through the door into the guard room. It stands well back and has no highlight: close by it burns on the door frame.
func out(c: Color, e: float, at := Vector3(0, 1.75, -2.6)) -> void: glow = c; glow_e = e; glow_at = at; if room and room.light_chamber: room.light_chamber.light_specular = 0.03
func node(at := Vector3.ZERO, yaw := 0.0) -> Node3D: var o := Node3D.new(); add_child(o); o.position = at; o.rotation.y = yaw; return o

## The furniture comes on five sheets; each is read when something on it is first wanted, and kept.
const SHEETS := {
	sethome = "bed quilt quiltbody quiltopen armchair sidetable table chair bookcase books lamp floorlamp shade curtain curtaintied window radiator frame pegs coat jacket hat umbrellas keybowl slippers satchel plane blocks globe basket dish tin stairs rug tv homepc heater blanket throw gclock wardrobe desk palm bath basin mirror fireplace fireirons saucer thermo houseleaf",
	setwork = "foldchair stackchair boss reception pigeonholes filing filedrawer rack tapedrive labbench glassware microscope scope blackboard easel mic micstand headphones recorder onair anglepoise stagelight deskbell tickets ashtray tilerack tile board clipboard2 stepladder typedesk",
	setstore = "box boxopen boxbig wrap doorbox crate hardcase pallet shelving paintpot paintlid roller tray brush mop bucket broom bottles pastetin sack toolbox flask dustsheet floorsheet styroblock styrobits timber hardhat grille duct pipes valve tubelight pendant bulkhead barebulb worklamp ladder drum conduitbox stool",
	setprops = "cloth roundcloth cake partyhat balloon balloonold sandwiches glasses ribbon scissors stanchion rope candelabra candle candles stall stand organ trophy rosette steps3 bunting trolley teaurn cups plinth",
	setwild = "rock1 rock2 rock3 pebbles trunk grass meadow fence gate busstop bench stalactite column weed deckchair parasol mound"}
static var where := {}
static func sheet_of(n: String) -> Node3D:
	if where.is_empty(): for s in SHEETS: for k in SHEETS[s].split(" "): where[k] = s
	if props == null: props = load("res://assets/models/setprops.glb").instantiate(); Mats.dress(props)
	if not props.has_meta("own"): props.set_meta("own", true); _own(props)
	var s: String = where.get(n, "setprops"); if s == "setprops": return props
	if props.has_node(s): return props.get_node(s)
	var o: Node3D = load("res://assets/models/%s.glb" % s).instantiate(); Mats.dress(o); _own(o); o.name = s; props.add_child(o); return o
## materials that only the places use
static func _own(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count(): var q := mi.mesh.surface_get_material(i); var m := own(q.resource_name if q else ""); if m: mi.set_surface_override_material(i, m)
static func own(n: String) -> Material:
	if mats.has(n): return mats[n]
	var m: StandardMaterial3D
	match n:
		"m_bulb": m = Mats.flat(Color(1.0, 0.93, 0.8), 0.3, 0, 3.0, Color(1.0, 0.80, 0.52))
		"m_shade": m = Mats.flat(Color(0.80, 0.66, 0.46), 0.95, 0, 0.75, Color(1.0, 0.66, 0.34)); m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"m_tube": m = Mats.flat(Color(0.9, 0.95, 1.0), 0.3, 0, 3.4, Color(0.90, 0.97, 1.0))
		"m_flame": m = Mats.flat(Color(1.0, 0.7, 0.3), 1.0, 0, 5.0, Color(1.0, 0.62, 0.22))
		"m_hot": m = Mats.flat(Color(0.5, 0.12, 0.03), 0.8, 0, 3.2, Color(1.0, 0.28, 0.06))
		"m_ember": m = Mats.flat(Color(0.25, 0.05, 0.02), 1.0, 0, 2.2, Color(1.0, 0.30, 0.06))
		"m_milk": m = Mats.flat(Color(0.93, 0.91, 0.85), 0.12)
		"m_reel": m = Mats.flat(Color(0.30, 0.31, 0.32, 0.55), 0.15); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		"m_wrap": m = Mats.flat(Color(0.80, 0.86, 0.90, 0.20), 0.14); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.metallic_specular = 0.9
		"m_fizz": m = Mats.flat(Color(0.75, 0.55, 0.16, 0.55), 0.06); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		"m_liquid2": m = Mats.flat(Color(0.10, 0.50, 0.38, 0.75), 0.05, 0, 0.12, Color(0.1, 0.7, 0.45)); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		"m_led_a": m = Mats.flat(Color(0.05, 0.2, 0.08), 0.4, 0, 4.0, Color(0.25, 1.0, 0.40))
		"m_led_b": m = Mats.flat(Color(0.2, 0.12, 0.02), 0.4, 0, 3.4, Color(1.0, 0.55, 0.12))
		"m_led_c": m = Mats.flat(Color(0.2, 0.02, 0.02), 0.4, 0, 3.0, Color(1.0, 0.14, 0.08))
		"m_scope": m = Mats.flat(Color(0.01, 0.05, 0.03), 0.15, 0, 0.35, Color(0.1, 0.8, 0.5))
		"m_onair": m = Mats.flat(Color(0.30, 0.02, 0.02), 0.25, 0, 1.4, Color(1.0, 0.08, 0.04))
		"m_mirror": m = Mats.flat(Color(0.78, 0.80, 0.80), 0.04, 1.0)
		"m_screen2": m = Mats.flat(Color(0.02, 0.025, 0.03), 0.12)
		"m_pic": m = pic(0)
		"S_leaves": m = Mats.get_mat("S_leaves").duplicate(); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 0.7; m.backlight_enabled = true; m.backlight = Color(0.30, 0.38, 0.10); m.alpha_scissor_threshold = 0.4
		_: return null
	mats[n] = m; return m
## one of the twelve pictures that hang on walls (art/sets_tiles.py, p_pics): 0 door, 1 landscape, 2 ship, 3 founder fish, 4 cat, 5 guard, 6 house, 7 moon, 8 bowl, 9 lighthouse, 10 school photo, 11 blank
static func pic(i: int) -> StandardMaterial3D:
	var key := "pic%d" % i
	if not mats.has(key): var m := StandardMaterial3D.new(); m.albedo_texture = load(Mats.TEX + "p_pics.webp"); m.uv1_scale = Vector3(0.25, 1.0 / 3.0, 1); m.uv1_offset = Vector3((i % 4) * 0.25, floorf(i / 4.0) / 3.0, 0); m.roughness = 0.35; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; mats[key] = m
	return mats[key]
static func dyed(m: Material, c: Color) -> Material:
	var k := [m, c]; if not mats.has(k): mats[k] = Mats.tinted(m, c)
	return mats[k]
## A thing from the sheets. dye and dye2 colour the parts that are made for it.
func prop(n: String, at: Vector3, yaw := 0.0, sc := 1.0, into: Node3D = null, dye := Color.WHITE, dye2 := Color.WHITE) -> Node3D:
	var o: Node3D = sheet_of(n).get_node("s_" + n).duplicate(); (into if into else self).add_child(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at)
	for q in [["s_%s_dye" % n, dye], ["s_%s_dyeb" % n, dye2]]:
		if q[1] == Color.WHITE: continue
		var d: Node = o if o.name == q[0] else o.get_node_or_null(NodePath(q[0])); if d is MeshInstance3D: for i in d.mesh.get_surface_count(): d.set_surface_override_material(i, dyed(d.get_surface_override_material(i), q[1]))
	return o
func item(id: String, at: Vector3, yaw := 0.0, sc := 1.0) -> Node3D: var o := room.item(id); add_child(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at); return o
func part(n: String, at: Vector3, yaw := 0.0, sc := 1.0) -> Node3D: var o: Node3D = room.n[n].duplicate(); add_child(o); _all_seen(o); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at); return o
func guard(at: Vector3, yaw := 0.0, tint := Color.WHITE, sc := 1.0) -> Node3D:
	if tint == Color.WHITE: return person("guard", at, yaw, "", sc) # you
	if tint.is_equal_approx(Color(0.55, 0.6, 0.95)): return person("inspector", at, yaw, "", sc)
	return person(Person.tinted(["relief", "other"][absi(int(tint.r * 90 + tint.b * 40)) % 2], tint), at, yaw, "", sc)
## Somebody: a name from Person.CAST, or a Dictionary like one. how: "" stands, "sit" sits on a seat 45 cm high. near: 2 close up, 1 in a room, 0 one of many. They breathe, and they walk when their node is moved.
func person(kind: Variant, at: Vector3, yaw := 0.0, how := "", sc := 1.0, near := 1) -> Person:
	var o := Person.new(); add_child(o); o.build(kind, near); o.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at)
	if how == "sit": o.sit(true, true)
	elif how: o.act(how)
	return o
func thing(at: Vector3, yaw := 0.0, lean := false, sc := 1.0) -> Node3D:
	var o := person("figure", at, yaw, "", sc, 2); o.stoop(1.0 if lean else 0.0); return o
func _all_seen(o: Node) -> void: for mi in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): mi.layers = 1
## A copy of the whole door in its frame. It faces you when yaw is 0.
func door(at: Vector3, sc := 1.0, yaw := 0.0, sign_text := "") -> Node3D:
	var w := node(at, yaw + PI); w.scale = Vector3.ONE * sc; var d: Node3D = room.get_node("A_door").duplicate(); w.add_child(d); d.position = Vector3(0, 0, -2.0)
	for a in d.find_children("*", "Area3D", true, false) + d.find_children("*", "StaticBody3D", true, false): a.queue_free()
	for v: MeshInstance3D in d.find_children("*", "MeshInstance3D", true, false): var vm := v.get_active_material(0) if v.mesh and v.mesh.get_surface_count() else null; if vm is ShaderMaterial and vm.shader.resource_path.ends_with("uv.gdshader"): v.queue_free() # the violet writing stays on the real door
	var leaf: Node3D = d.find_child("door_leaf", true, false); if leaf: leaf.transform = room.home("door_leaf")
	if sign_text: write(sign_text, Vector3(0, 1.68, -2.0 + 1.9), 0.09, Color(0.7, 0.1, 0.08), PI, 1.0, w)
	return w
static func font(n: String) -> Font:
	for e in ["ttf", "otf"]: if ResourceLoader.exists("res://assets/fonts/%s.%s" % [n, e]): return load("res://assets/fonts/%s.%s" % [n, e])
	return load("res://assets/fonts/%s.ttf" % ("reenie-beanie" if n.begins_with("h_") else "archivo"))
## Lettering, h metres high. Over 1 in e it shines.
func write(s: String, at: Vector3, h: float, c: Color, yaw := 0.0, e := 1.0, into: Node3D = null, face := "archivo") -> Label3D:
	var l := Label3D.new(); l.text = s; l.font = font(face); l.font_size = 72; l.pixel_size = h / 72.0; l.modulate = Color(c.r * e, c.g * e, c.b * e); l.outline_size = 0; l.shaded = e <= 1.0; l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; l.double_sided = false; (into if into else self).add_child(l); l.position = at; l.rotation.y = yaw; return l
## How large something is where it stands: the sum of its parts, in its own directions.
func box_of(o: Node3D) -> Vector3:
	var b := AABB(); var first := true
	for m: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null: continue
		var x := Transform3D(); var p: Node = m
		while p != o: x = (p as Node3D).transform * x; p = p.get_parent()
		var q := x * m.get_aabb(); b = q if first else b.merge(q); first = false
	return b.size * o.scale
func rnd(a: float, b: float) -> float: return rng.randf_range(a, b)
func stars(n: int, r0: float, r1: float) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var b := QuadMesh.new(); b.size = Vector2.ONE * 0.09; mm.mesh = b; mm.instance_count = n
	for i in n:
		var v := Vector3(rng.randfn(0, 1), rng.randfn(0, 1), -absf(rng.randfn(0, 1)) - 0.05).normalized(); var at := v * rnd(r0, r1); var s := pow(rng.randf(), 5.0) * 1.7 + 0.28; mm.set_instance_transform(i, Transform3D(Basis.looking_at(v).scaled(Vector3.ONE * s), at + Vector3(0, 1, 0))); mm.set_instance_color(i, Color.from_hsv([0.60, 0.58, 0.10, 0.04, 0.12][i % 5], rnd(0.05, 0.45), rnd(0.35, 1.0)))
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = star_mat(); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
static func star_mat(e := 3.2) -> StandardMaterial3D: ## a round point of light with soft edges
	var key := "star%.2f" % e
	if not mats.has(key):
		var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.16, Color(1, 1, 1, 0.9)); g.add_point(0.34, Color(1, 1, 1, 0.16)); g.set_offset(0, 0.0); var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5); gt.width = 64; gt.height = 64
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_texture = gt; m.albedo_color = Color(e, e, e); m.vertex_color_use_as_albedo = true; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; mats[key] = m
	return mats[key]

# ------------------------------------------------------------------ building
func build(kind: String, room_: Room) -> Chamber:
	budget = 0; _begin(kind, room_)
	if place: place.call("_" + kind); place.finish()
	return self
## The same, a little in every picture, while the door is still shut. made turns true and built is sent when it is ready.
func build_slowly(kind: String, room_: Room, ms := 5.0) -> void:
	budget = int(ms * 1000.0); since = Time.get_ticks_usec(); made = false; _begin(kind, room_)
	if place: await place.call("_" + kind); await rest(); place.finish(); longest = maxi(longest, Time.get_ticks_usec() - since); steps.append(Time.get_ticks_usec() - since)
	made = true; built.emit()
func _begin(kind: String, room_: Room) -> void:
	room = room_; rng.seed = kind.hash(); place = lib_of(kind, self)
	if place == null: push_warning("No place called " + kind); _dark()
## Places call this between two pieces of work: when this picture's share is used up, the rest waits for the next picture.
func rest() -> void:
	var took := Time.get_ticks_usec() - since
	if budget and took > budget: longest = maxi(longest, took); steps.append(took); await get_tree().process_frame; since = Time.get_ticks_usec()
static func lib_of(kind: String, c: Chamber) -> Place:
	for l in LIBS: var p: Place = load("res://view/sets/%s.gd" % l).new(c); if p.has_method("_" + kind): return p
	return null
static func kinds() -> Array:
	var out_ := []
	for l in LIBS: for f in (load("res://view/sets/%s.gd" % l) as GDScript).get_script_method_list(): var n: String = f.name; if n.begins_with("_") and n != "_init" and not out_.has(n.substr(1)) and f.args.is_empty(): out_.append(n.substr(1))
	return out_
## Draws one tiny triangle of every kind of material the places use, while the game is loading and the screen is black: the graphics card has to prepare each kind once,
## and that took up to five seconds when it happened behind an opening door. sets/rehearse.gd makes the file.
## Afterwards the pieces wait far below the floor, where no camera sees them: when a setting changes, the card prepares them again by itself, in the background.
## OFF: on a PC where the driver has prepared nothing yet it took three minutes, with one picture of 55 seconds. rehearse_quietly does the same work while the menu stands, without holding anything up.
## look.tscn rehearse=1 turns this one on for measuring.
static var rehearsing := false
static func rehearse(under: Node, cam: Camera3D) -> void:
	if not rehearsing: return
	var p := "res://view/sets/rehearse.scn"; if DisplayServer.get_name() == "headless" or not ResourceLoader.exists(p): return
	var tree := under.get_tree(); var t0 := Time.get_ticks_msec(); ResourceLoader.load_threaded_request(p)
	while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: await tree.process_frame
	var o: Node3D = (ResourceLoader.load_threaded_get(p) as PackedScene).instantiate(); var t1 := Time.get_ticks_msec(); var kids := o.get_children(); for v in kids: v.owner = null; o.remove_child(v)
	under.add_child(o); o.global_transform = cam.global_transform * Transform3D(Basis(), Vector3(0, 0, -1.2))
	# a second, small camera, as the monitors in some places have one
	var sv := SubViewport.new(); sv.size = Vector2i(64, 40); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.msaa_3d = msaa; sv.positional_shadow_atlas_size = 512; under.add_child(sv); var eye := Camera3D.new(); sv.add_child(eye); eye.global_transform = cam.global_transform
	var n := 1; var last := Time.get_ticks_msec(); var worst := 0
	while kids.size(): # one at a time while they take long, more when they are quick: the window keeps answering
		for i in mini(n, kids.size()): o.add_child(kids.pop_front())
		await tree.process_frame; var now := Time.get_ticks_msec(); worst = maxi(worst, now - last); n = mini(n * 2, 16) if now - last < 40 else 1; last = now
	for i in 4: await tree.process_frame
	for v in o.get_children(): if v is Light3D or v is FogVolume or v is GPUParticles3D or v is ReflectionProbe: v.free()
	sv.free(); o.global_transform = Transform3D(Basis(), Vector3(0, -80, 0)); var t2 := Time.get_ticks_msec(); mats.rehearsal = "%.1f s to read, %.1f s to draw, longest picture %.1f s" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, worst / 1000.0]
## The same pieces, but never drawn: each is put far below the floor while the menu stands and the night begins. The engine then prepares its material on another processor core, without holding up a picture,
## and an opening door finds everything ready. One piece at a time, with a pause, so that a small PC does not notice it.
## This works only while the project setting for smooth edges names the kind in use (main.gd, _quality): before 31 December it did not, and the first door stopped for up to nine seconds on every PC.
static func rehearse_quietly(under: Node) -> void:
	var p := "res://view/sets/rehearse.scn"; if rehearsing or DisplayServer.get_name() == "headless" or not ResourceLoader.exists(p): return
	var tree := under.get_tree(); var t0 := Time.get_ticks_msec(); reading = true; ResourceLoader.load_threaded_request(p)
	while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: await tree.process_frame
	var made := ResourceLoader.load_threaded_get(p) as PackedScene; reading = false
	if made == null: return # the list names something that is gone: play without it
	var o: Node3D = made.instantiate(); var kids := o.get_children(); for v in kids: v.owner = null; o.remove_child(v)
	o.name = "rehearse"; o.position = Vector3(0, -80, 0); under.add_child(o); var all := kids.size()
	for v in kids:
		if v is Light3D or v is FogVolume or v is ReflectionProbe: v.free(); continue
		if not is_instance_valid(o) or not o.is_inside_tree(): v.free(); continue
		if v is GPUParticles3D: v.emitting = false
		o.add_child(v); await tree.create_timer(rehearse_pause, true, false, true).timeout
	mats.rehearsal = "%d pieces, %.1f s in the background" % [all, (Time.get_ticks_msec() - t0) / 1000.0]
static var rehearse_pause := 0.1
## Somebody is reading from the disk in the background. These pieces first, then the sounds, then the places (warm.gd): all at once, they waited for each other's files twice and the engine complained ("Invalid Task ID").
static var reading := false
static var msaa := Viewport.MSAA_DISABLED ## the edges of the main picture; every small second picture uses the same, or its materials would have to be prepared once more
## Reads everything the places need in the background. main.gd calls it once, when the menu stands.
static func warm(under: Node) -> void: under.add_child(load("res://view/sets/warm.gd").new())
func update(dt: float) -> void:
	if not made: return
	t += dt; for f in ticks: f.call(t, dt)
func _dark() -> void: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.001, 0.001, 0.002); m.cull_mode = BaseMaterial3D.CULL_FRONT; ball(m, 6, Vector3(0, 1.4, -5.9)); out(Color(0.4, 0.5, 0.9), 0.0)

# ------------------------------------------------------------------ used by the stage as well
## The same room as this one, seen from its door.
const ROOM := ["shell", "papers", "console", "monitor", "north", "cabinet", "east", "west"]
func copy_of(n: String) -> Node3D:
	var o: Node3D = room.get_node("A_" + n).duplicate(0); _all_seen(o)
	for a in o.find_children("*", "CollisionObject3D", true, false) + o.find_children("*", "Light3D", true, false): if is_instance_valid(a) and a != o: a.free()
	return o
## The same over several pictures: the console has more than four hundred parts.
func copy_slowly(n: String) -> Node3D:
	var from: Node3D = room.get_node("A_" + n); if from is MeshInstance3D or from.get_child_count() < 30: return copy_of(n)
	var o := Node3D.new(); o.name = from.name; o.transform = from.transform
	for k in from.get_children():
		if k is CollisionObject3D or k is Light3D: continue
		var d := k.duplicate(0); o.add_child(d); _all_seen(d)
		for a in d.find_children("*", "CollisionObject3D", true, false) + d.find_children("*", "Light3D", true, false): if is_instance_valid(a): a.free()
		await rest()
	return o
func _twin(tint := Color(0.35, 0.48, 0.72), e := 0.6) -> Node3D:
	var o := node(Vector3(0, 0, -2.0)); for n in ROOM: o.add_child(copy_of(n))
	var ch: Node3D = room.n.chair.duplicate(); o.add_child(ch); ch.name = "chair2"; ch.position = Vector3(0.0, 0, -0.62); if e > 0.0: lamp(tint, e, Vector3(0, 2.2, -2.0), 5)
	return o
func _meadow(sun := true) -> void:
	var p := Place.new(self); p.meadow(sun)
