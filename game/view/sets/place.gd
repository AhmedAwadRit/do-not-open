class_name Place
extends RefCounted
## What every place behind the door is made with: walls, light, air, small movement, people. The places are in the other files of this folder.

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.96, 0.90)
const COLD := Color(0.86, 0.94, 1.0)
var c: Chamber
var s: Shell
var seen_only: Array[Light3D] = [] ## lights that stay in here
func _init(ch: Chamber) -> void: c = ch; s = Shell.new(ch)
func finish() -> void:
	if not s.bufs.is_empty(): s.commit()
	for p: ReflectionProbe in c.find_children("*", "ReflectionProbe", true, false): p.visible = true; _blind(p)
	for v: GeometryInstance3D in c.find_children("*", "GeometryInstance3D", true, false):
		var want: int = v.get_meta("only") if v.has_meta("only") else v.layers | Chamber.OWN
		if want != v.layers: Mats.relayer(v, want)
		if Chamber.quality == 0 and v.lod_bias == 1.0: v.lod_bias = 0.4
	harden()
	for k: Node3D in c.find_children("knurl*", "MeshInstance3D", true, false): k.visible = false # made for the hand in front of your eyes
	for k: MeshInstance3D in c.find_children("i_*", "MeshInstance3D", true, false): k.lod_bias = minf(k.lod_bias, 0.3)
	# Low: one lamp with shadows, Medium: two. A lamp that has lost its shadow no longer reaches the guard room
	var most: int = [1, 2, 8, 8][Chamber.shadows]; var sh := c.find_children("*", "Light3D", true, false).filter(func(l: Light3D) -> bool: return l.shadow_enabled)
	if sh.size() > most: sh.sort_custom(func(a: Light3D, b: Light3D) -> bool: return weight(a) > weight(b)); for l: Light3D in sh.slice(most): l.shadow_enabled = false; stays(l)
## A probe is drawn once, a piece in every frame, and takes about twenty of them. Until then it holds whatever lay in the memory of the card (white-hot, with coloured noise), so nothing may look into it.
static func _blind(p: ReflectionProbe) -> void:
	var m := p.reflection_mask; p.reflection_mask = 0; var n := Engine.get_frames_drawn()
	while is_instance_valid(p) and p.is_inside_tree() and Engine.get_frames_drawn() - n < 27: await p.get_tree().process_frame
	if is_instance_valid(p): p.reflection_mask = m
## Walls, furniture and people are solid for the torch (torch.gd dims for whatever it hits close by), as boxes in one body. Nobody walks in here.
func harden() -> void:
	var b := StaticBody3D.new(); b.name = "hard"; b.collision_layer = Room.L_WORLD; b.collision_mask = 0; b.set_meta("tint", Color(0.74, 0.68, 0.60)); c.add_child(b)
	var wall := func(at: Vector3, size: Vector3) -> void: _hard(b, Transform3D(Basis(), at), size)
	wall.call(Vector3(0, s.h / 2, -s.d - 0.05), Vector3(s.w, s.h, 0.1))
	for k: float in [-1.0, 1.0]: wall.call(Vector3(k * (s.w / 2 + 0.05), s.h / 2, -s.d / 2 - 0.1), Vector3(0.1, s.h, s.d - 0.2))
	if s.w < 6.0: wall.call(Vector3(0, -0.05, -s.d / 2 - 0.1), Vector3(s.w, 0.1, s.d - 0.2))
	for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or m.has_meta("shell"): continue
		var x := m.transform; var p := m.get_parent()
		while p != c and p is Node3D: x = (p as Node3D).transform * x; p = p.get_parent()
		var bb := m.get_aabb(); var size := bb.size * x.basis.get_scale(); var long := maxf(size.x, maxf(size.y, size.z)); var thin_ := minf(size.x, minf(size.y, size.z))
		if long < 0.25 or long > 2.6 or size.x + size.y + size.z - long - thin_ < 0.12: continue
		_hard(b, Transform3D(x.basis.orthonormalized(), x * bb.get_center()), size.maxf(0.01))
static func _hard(b: StaticBody3D, x: Transform3D, size: Vector3) -> void: var o := b.create_shape_owner(b); b.shape_owner_set_transform(o, x); var q := BoxShape3D.new(); q.size = size; b.shape_owner_add_shape(o, q)
static func weight(l: Light3D) -> float: return 1000.0 if l is DirectionalLight3D else l.light_energy * (l.omni_range if l is OmniLight3D else l.spot_range * 0.5 if l is SpotLight3D else l.area_range * 0.5)
func stays(l: Light3D) -> void: var was := l.visible; l.visible = false; l.light_cull_mask = Chamber.OWN; l.visible = was; seen_only.append(l) # hidden meanwhile: see Mats.relayer

# ------------------------------------------------------------------ short names
static func surf(n: String, col := Color.WHITE, o := {}) -> ShaderMaterial: return Chamber.surf(n, col, o)
static func hexc(h: String) -> Color: return Color(h)
func prop(n: String, at: Vector3, yaw := 0.0, dye := Color.WHITE, sc := 1.0, into: Node3D = null, dye2 := Color.WHITE) -> Node3D: return c.prop(n, at, yaw, sc, into, dye, dye2)
func write(t: String, at: Vector3, h: float, col: Color, yaw := 0.0, e := 1.0, into: Node3D = null, face := "archivo") -> Label3D: return c.write(t, at, h, col, yaw, e, into, face)
func rnd(a: float, b: float) -> float: return c.rng.randf_range(a, b)
func tick(f: Callable) -> void: c.ticks.append(f)
func out(col: Color, e: float, at := Vector3(0, 1.75, -2.6)) -> void: c.out(col, e, at)
func room(o: Dictionary) -> void: s.room(o)

# ------------------------------------------------------------------ light
## The main light. It throws shadows.
func key(col: Color, e: float, at: Vector3, r := 6.0, size := 0.05) -> OmniLight3D: var l := c.lamp(col, e, at, r, true); l.light_size = size; l.shadow_bias = 0.03; l.omni_attenuation = 1.2; return l
## Light that comes back from walls. No shadow, no highlight, stays in here.
func fill(col: Color, e: float, at: Vector3, r := 5.0) -> OmniLight3D: var l := c.lamp(col, e, at, r); l.light_specular = 0.15; stays(l); return l
func beam(col: Color, e: float, at: Vector3, to: Vector3, angle := 35.0, r := 8.0, soft := 0.05, shadow := true) -> SpotLight3D:
	var l := SpotLight3D.new(); l.light_color = col; l.light_energy = e; l.spot_range = r; l.spot_angle = angle; l.shadow_enabled = shadow; l.light_size = soft; l.shadow_bias = 0.03; l.spot_attenuation = 0.9; c.add_child(l); l.position = at; l.basis = Basis.looking_at(to - at, Vector3.UP if absf((to - at).normalized().y) < 0.99 else Vector3.RIGHT); if not shadow: stays(l)
	return l
## Light from a surface: a window, a tube, a screen. It shines along dir.
func panel(col: Color, e: float, size: Vector2, at: Vector3, dir: Vector3, r := 6.0, shadow := true) -> AreaLight3D:
	var l := AreaLight3D.new(); l.area_size = size; l.area_range = r; l.light_color = col; l.light_energy = e; l.shadow_enabled = shadow; c.add_child(l); l.position = at; l.basis = Basis.looking_at(dir, Vector3.UP if absf(dir.normalized().y) < 0.99 else Vector3.BACK); if not shadow: stays(l)
	return l
## What shines back in corners and in gloss: one probe for the whole place.
func air(col: Color, e: float, size := Vector3.ZERO, at := Vector3.ZERO, strength := 0.7) -> ReflectionProbe:
	var p := ReflectionProbe.new(); var z := size if size != Vector3.ZERO else Vector3(s.w, s.h, s.d - 0.05); p.size = z + Vector3(0.3, 0.3, 0.1); p.interior = true; p.box_projection = true; p.ambient_mode = ReflectionProbe.AMBIENT_COLOR; p.ambient_color = col; p.ambient_color_energy = e; p.intensity = strength; p.update_mode = ReflectionProbe.UPDATE_ONCE; p.blend_distance = 0.12; p.max_distance = 14.0; p.visible = false # finish() lets it look once, when everything stands
	c.add_child(p); p.position = at if at != Vector3.ZERO else Vector3(0, z.y / 2, -z.z / 2 - 0.08); return p
## Less or more haze than in the guard room: -1 none, 0 the same, 1 thick
func haze(k: float, col := Color(0.8, 0.85, 0.9), glow := Color.BLACK) -> void:
	var f := FogVolume.new(); f.size = Vector3(s.w + 0.2, s.h + 0.4, s.d); f.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX; var m := FogMaterial.new(); m.density = 0.016 * k if k < 0.0 else 0.10 * k; m.albedo = col; m.emission = glow; m.edge_fade = 0.02; f.material = m; c.add_child(f); f.position = Vector3(0, s.h / 2, -s.d / 2)
## Dust in the light.
func dust(n := 50, col := Color(1.0, 0.9, 0.75), a := 0.5, size := 0.007, at := Vector3.ZERO, ext := Vector3.ZERO, drift := Vector3(0.01, -0.008, 0.004)) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = maxi(6, n / 3) if Chamber.quality == 0 else n; p.lifetime = 9.0; p.preprocess = 9.0; p.local_coords = true; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; var e := ext if ext != Vector3.ZERO else Vector3(s.w * 0.45, s.h * 0.45, s.d * 0.42); m.emission_box_extents = e
	m.gravity = Vector3.ZERO; m.direction = drift.normalized(); m.spread = 70.0; m.initial_velocity_min = drift.length() * 0.4; m.initial_velocity_max = drift.length() * 2.0; m.scale_min = 0.4; m.scale_max = 1.2; m.color = Color(col.r, col.g, col.b, a); var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.25, Color.WHITE); g.add_point(0.75, Color.WHITE); var gt := GradientTexture1D.new(); gt.gradient = g; m.color_ramp = gt
	var q := QuadMesh.new(); q.size = Vector2.ONE * size; if not Chamber.mats.has("dust"): var k := Chamber.star_mat(1.0).duplicate(); k.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; Chamber.mats.dust = k
	q.material = Chamber.mats.dust; p.draw_pass_1 = q; p.process_material = m; p.visibility_aabb = AABB(-e * 1.3, e * 2.6); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(p); p.position = at if at != Vector3.ZERO else Vector3(0, s.h * 0.5, -s.d * 0.5); return p
## Steam from a cup.
func steam(at: Vector3, k := 1.0) -> void:
	var p := GPUParticles3D.new(); p.amount = 10; p.lifetime = 2.6; p.preprocess = 2.6; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.012 * k; m.gravity = Vector3(0.004, 0.02, 0); m.direction = Vector3.UP; m.spread = 9.0; m.initial_velocity_min = 0.03 * k; m.initial_velocity_max = 0.06 * k; m.scale_min = 0.6; m.scale_max = 1.6; m.angle_min = 0; m.angle_max = 360
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.25, Color(1, 1, 1, 0.16)); var gt := GradientTexture1D.new(); gt.gradient = g; m.color_ramp = gt; var q := QuadMesh.new(); q.size = Vector2.ONE * 0.07 * k
	if not Chamber.mats.has("steam"):
		var r := Gradient.new(); r.set_color(0, Color(1, 1, 1, 1)); r.set_color(1, Color(1, 1, 1, 0)); var rt := GradientTexture2D.new(); rt.gradient = r; rt.fill = GradientTexture2D.FILL_RADIAL; rt.fill_from = Vector2(0.5, 0.5); rt.fill_to = Vector2(1, 0.5); var k2 := StandardMaterial3D.new(); k2.albedo_texture = rt; k2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; k2.vertex_color_use_as_albedo = true; k2.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; k2.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX; k2.albedo_color = Color(0.9, 0.9, 0.9); Chamber.mats.steam = k2
	q.material = Chamber.mats.steam; p.draw_pass_1 = q; p.process_material = m; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(p); p.position = at

# ------------------------------------------------------------------ small movement
func flicker(l: Light3D, k := 0.10, speed := 1.0) -> void: var e := l.light_energy; tick(func(t: float, _d: float) -> void: l.light_energy = e * (1.0 + k * (sin(t * 11.0 * speed) * 0.5 + sin(t * 23.7 * speed + 1.3) * 0.3 + sin(t * 5.1 * speed) * 0.4)))
func sway(o: Node3D, a := 0.05, speed := 1.0, ph := 0.0) -> void: var r := o.rotation; tick(func(t: float, _d: float) -> void: o.rotation = r + Vector3(sin(t * 0.83 * speed + ph) * a * 0.6, 0, sin(t * speed + ph) * a))
func turning(o: Node3D, speed: float, ax := Vector3.BACK) -> void: tick(func(_t: float, d: float) -> void: o.rotate_object_local(ax, speed * d))
## A lamp hanging on its flex with the light in it. Returns [thing, light].
## A small fire: upright cards of flame, one behind the other. at = middle of the grate.
func flames(at: Vector3, w := 0.34, h := 0.34, bright := 1.6) -> void:
	for i in 4:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/place_fire.gdshader"); m.set_shader_parameter("cloud", load(Mats.TEX + "w_noise.webp")); m.set_shader_parameter("seed", i * 0.37 + 0.11); m.set_shader_parameter("bright", bright * [1.0, 0.8, 0.7, 0.7][i]); var q := QuadMesh.new(); q.size = Vector2(w * [1.0, 0.62, 0.55, 0.7][i], h * [1.0, 0.72, 0.62, 0.5][i])
		var o := c._mesh(q, m, at + Vector3([0.0, -0.24, 0.26, 0.02][i] * w, q.size.y / 2.0, [0.0, 0.035, 0.05, 0.07][i]), Vector3(0, [0.0, 0.5, -0.45, 0.15][i], 0), null); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func hanging(n: String, at: Vector3, col: Color, e: float, drop: float, r := 6.0, a := 0.02) -> Array:
	var o := prop(n, at); var l := key(col, e, Vector3.ZERO, r, 0.04); l.reparent(o, false); l.position = Vector3(0, -drop, 0); if a > 0.0: sway(o, a, 1.1)
	return [o, l]

# ------------------------------------------------------------------ people
const TINTS := {"guard": Color.WHITE, "other": Color(1.0, 0.80, 0.84), "auditor": Color(0.72, 0.72, 0.80), "guard_1961": Color(0.62, 0.70, 0.62), "guard_1974": Color(0.80, 0.68, 0.50), "relief": Color(0.78, 0.86, 1.0), "cleaner": Color(0.8, 0.9, 1.0), "guest_1": Color(0.78, 0.45, 0.50), "guest_2": Color(0.40, 0.40, 0.46), "guest_3": Color(0.70, 0.66, 0.50), "guest_4": Color(0.46, 0.52, 0.72), "lab": Color(2.1, 2.1, 2.1), "robe": Color(0.30, 0.10, 0.12)}
const PEOPLE := "res://assets/models/people/"
static func puppets() -> bool: return ResourceLoader.exists(PEOPLE + "head_a.glb") and ResourceLoader.exists(PEOPLE + "moves.glb")
## Somebody. how: "" stands, "sit" sits on a seat 45 cm high, "crouch"; or a posture of the arms (read, write, drink, talk). far: one of many, made more cheaply.
## Uses the people of person.gd when their models are there, the old figure when not. Steer them with act_(), they do nothing on the old figure.
func who(kind: String, at: Vector3, yaw := 0.0, how := "", sc := 1.0, far := false) -> Node3D:
	if puppets():
		var p: Node3D = load("res://view/person.gd").new(); c.add_child(p); p.position = at; p.rotation.y = yaw; p.scale = Vector3.ONE * sc
		var h: String = "abcdefg"[c.rng.randi() % 7]; var coat := "lab" if ResourceLoader.exists(PEOPLE + "wear_lab.glb") else "suit" # until the white coats are there
		p.build({"lab": {"head": h, "wear": coat, "suit": "#e9ebe6", "legs": "#3a3d42"}, "robe": {"head": h, "wear": coat, "suit": "#5a1520", "legs": "#1a1012"}}.get(kind, kind), 0 if far or Chamber.quality == 0 else 1)
		if far: cheap(p, 0.09)
		if how == "sit": p.sit(true, true)
		elif how == "crouch": p.crouch(true)
		elif how: p.pose(how)
		p.tick(0.0); return p
	return c.guard(at - (Vector3(0, 0.42 * sc, 0) if how == "sit" else Vector3(0, 0.55 * sc, 0) if how == "crouch" else Vector3.ZERO), yaw, TINTS.get(kind, Color.WHITE), sc)
## Something far away: fewer triangles sooner. 1 as it is, 0.25 as if it stood four times as far.
func cheap(o: Node, k: float) -> void: for v: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): v.lod_bias = k
## Somebody on their back with closed eyes: at is where the back lies, the head towards -z when yaw is 0. They are set standing and laid down once their bones have settled; the door is still shut then.
func lying(kind: String, at: Vector3, yaw: float) -> Node3D:
	var o := c.node(at, yaw); var down := Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 0, 0.9))
	if not puppets(): var g := c.guard(Vector3.ZERO, 0, TINTS.get(kind, Color.WHITE)); g.reparent(o, false); g.transform = down; return o
	var p := who(kind, at, yaw, "", 1.0, true); p.express("blink", 1.0); p.tick(0.1); p.freeze(); var n := [0]; var to := o.transform * down
	tick(func(_t: float, _d: float) -> void:
		if n[0] < 5: n[0] += 1
		if n[0] == 4: p.transform = to)
	return o
## Something only the new people can do: look (point), hand (which, point), express (name, amount), act (name), hold (thing, which)
func do(o: Node3D, what: String, a = null, b = null) -> void:
	if not o.has_method("drive"): return
	match what:
		"look": o.look_at_point(a)
		"hand": o.hand_to(a, b)
		"express": o.express(a, b)
		"act": o.act(a)
		"pose": o.pose(a)
		"hold": o.hold(a, b if b else "r")
## Breathing and a little shift of weight, for the old figure.
func alive(o: Node3D, k := 1.0, ph := 0.0) -> void:
	if o.has_method("drive"): return
	var r := o.rotation; tick(func(t: float, _d: float) -> void: o.rotation = r + Vector3(sin(t * 0.9 + ph) * 0.006, sin(t * 0.37 + ph) * 0.02, sin(t * 0.6 + ph) * 0.007) * k)
## A point of the place in the world, for hands and eyes.
func w_(p: Vector3) -> Vector3: return c.global_transform * p
## Something on the inside of the door, which is what you see of it when it stands open. at: x to the right as seen from inside, y up.
func on_leaf(o: Node3D, at: Vector2, out_ := 0.004) -> void:
	var l: Node3D = c.room.n.door_leaf; var h: Transform3D = c.room.home("door_leaf"); if o.get_parent(): o.get_parent().remove_child(o)
	var back := -INF; for mi: MeshInstance3D in ([l] if l is MeshInstance3D else []): var bb: AABB = h * mi.mesh.get_aabb(); back = maxf(back, bb.end.z)
	l.add_child(o); o.transform = h.affine_inverse() * Transform3D(Basis(), Vector3(at.x, at.y, (back if back > 0.0 else 2.1) + out_)); c.tree_exiting.connect(o.queue_free)

# ------------------------------------------------------------------ pieces several places need
## A board with lettering: plate, edge, text. Hangs with its middle at `at`, faces +z when yaw is 0.
func sign_(t: String, at: Vector3, size: Vector2, h: float, col := Color(0.92, 0.90, 0.84), ink := Color(0.62, 0.05, 0.04), yaw := 0.0, face := "archivo", into: Node3D = null) -> Node3D:
	var o := c.node(at, yaw); if into: o.reparent(into, false); o.position = at; o.rotation.y = yaw
	c.box(Mats.flat(col, 0.45), Vector3(size.x, size.y, 0.012), Vector3.ZERO, Vector3.ZERO, o); c.box(Mats.flat(col.darkened(0.55), 0.5), Vector3(size.x + 0.012, size.y + 0.012, 0.008), Vector3(0, 0, -0.004), Vector3.ZERO, o); fit(write(t, Vector3(0, 0, 0.0075), h, ink, 0, 1.0, o, face), size * Vector2(0.90, 1.05)); return o
## Writing no larger than the space it has: too wide or too high, and all of it gets smaller.
static func fit(l: Label3D, space: Vector2) -> Label3D:
	var q := Place.span(l); l.pixel_size *= minf(1.0, minf(space.x / maxf(q.x, 0.001), space.y / maxf(q.y, 0.001))); return l
static func span(l: Label3D) -> Vector2: return l.font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, -1, l.font_size) * l.pixel_size
## Writing round something round, letter by letter. at = the middle of the thing at the height of the first line, r = how far the letters are from its middle, w = how wide a line may be along the curve.
func round_write(lines: PackedStringArray, at: Vector3, r: float, w: float, h: float, col: Color, face := "archivo") -> void:
	var f := Chamber.font(face); var most := 0.0; for t in lines: most = maxf(most, f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x * h / 72.0)
	var k := minf(1.0, w / most)
	for i in lines.size():
		var full := f.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x * h * k / 72.0; var x := -full / 2.0
		for ch in lines[i]: var b := f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x * h * k / 72.0; var a := (x + b / 2.0) / r; x += b; if ch != " ": write(ch, at + Vector3(sin(a) * r, -i * h * k * 1.15, cos(a) * r), h * k, col, a, 1.0, null, face)
## A sheet of paper with writing on it.
func note(t: String, at: Vector3, size: Vector2, h: float, rot := Vector3.ZERO, face := "h_quick", ink := Color(0.06, 0.07, 0.20), col := Color(0.86, 0.84, 0.76), into: Node3D = null) -> Node3D:
	var o := c.node(at); if into: o.reparent(into, false); o.position = at
	o.rotation = rot; c.box(Mats.flat(col, 0.95), Vector3(size.x, size.y, 0.0015), Vector3.ZERO, Vector3.ZERO, o); fit(write(t, Vector3(0, 0, 0.002), h, ink, 0, 1.0, o, face), size * Vector2(0.86, 0.94)); return o
func picture(i: int, at: Vector3, yaw := 0.0, sc := 1.0) -> Node3D:
	var o := prop("frame", at, yaw, Color.WHITE, sc); var q: Node = o.find_child("s_frame_pic*", true, false); if q is MeshInstance3D: q.set_surface_override_material(0, Chamber.pic(i))
	return o
## Ceiling light with two tubes and the light it gives.
func tube(at: Vector3, col := COLD, e := 1.6, r := 6.0, yaw := 0.0, shadow := true) -> Array: var o := prop("tubelight", at, yaw); var l := panel(col, e, Vector2(1.16, 0.10), at + Vector3(0, -0.10, 0), Vector3.DOWN, r, shadow); l.rotate(Vector3.UP, yaw); return [o, l]
## A suspended ceiling: white tiles in a grid of rails, with some lit panels. cell = side of a tile
func grid_ceiling(y: float, w: float, d: float, col := Color(0.80, 0.80, 0.77), cell := 0.6) -> void:
	var m := surf("plaster", col, {ink = "ceiling", ink_m = cell * 2.0, a = Color(0.93, 0.93, 0.92), b = Color(0.42, 0.42, 0.40), on = 0.9, damp = 0.5}); s.sheet(m, Vector3(-w / 2, y, -d), Vector3.RIGHT, Vector3.BACK, Vector2(w, d - 0.14), Vector4.ZERO, 2.0, Vector2(-w / 2, 0))
## The guard room once more, one wall in every picture.
func twin() -> Node3D:
	var o := c.node(Vector3(0, 0, -2.0))
	for n: String in Chamber.ROOM: await c.rest(); var w: Node3D = await c.copy_slowly(n); o.add_child(w); plain(w, n)
	await c.rest(); var ch: Node3D = c.room.n.chair.duplicate(0); o.add_child(ch); ch.name = "chair2"; ch.position = Vector3(0.0, 0, -0.62); return o
## A wall so close that the torch has to know about it: it dims for near things, but only for solid ones. at = the middle.
func solid(at: Vector3, size: Vector3, tint := Color(0.72, 0.62, 0.6)) -> void: var b := StaticBody3D.new(); b.set_meta("tint", tint); b.collision_layer = Room.L_WORLD; b.collision_mask = 0; var h := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = size; h.shape = x; b.add_child(h); c.add_child(b); b.position = at
## A wall of the room as a copy some metres away: simpler sooner, and on Low without its knobs, hooks and screws.
func plain(w: Node3D, n: String) -> void:
	cheap(w, 0.16 if Chamber.quality == 0 else 0.2); var cord: Node3D = w.find_child("phone_cord", true, false)
	if cord: cord.visible = false
	if Chamber.quality: return
	for v: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false): if v.get_child_count() == 0 and v.get_aabb().size[v.get_aabb().size.max_axis_index()] < 0.07: v.visible = false
	for k: String in ["desk_under", "radio", "radio_door", "kettle"]: var u: Node3D = w.find_child(k, true, false); if u: u.visible = false
## Meadow, path, gate, trees, hills and sky. Used by the way out and by the stage.
func meadow(sun: bool) -> void:
	s.w = 40.0; s.d = 40.0; s.h = 12.0; var hill := func(x: float, y: float) -> float: var q := Vector2(x - 24.0, y); var far := smoothstep(9.0, 30.0, y); return (sin(q.x * 0.22 + 1.0) * 0.5 + sin(q.x * 0.11 + y * 0.09) * 1.1 + 0.9) * far * 1.7 + (sin(q.x * 1.1) * sin(y * 0.9)) * 0.05 * smoothstep(1.0, 4.0, absf(q.x) + y * 0.3) + 0.45 * smoothstep(3.0, 9.0, absf(q.x + 2.0)) * smoothstep(2.0, 12.0, y)
	await c.rest(); var g := surf("grass", Color(0.33, 0.43, 0.13), {m = 1.4, grime = 0.0, path = 0.0}); s.field(g, Vector3(-24, -0.03, 0.4), Vector3.RIGHT, Vector3.FORWARD, Vector2(48, 38), 64, 56, hill)
	await c.rest(); var pa := surf("earth", Color(0.44, 0.35, 0.24), {m = 1.2, grime = 0.2}); var prev := []
	await c.rest(); for i in 26: var z := -i * 0.62; var x := sin(i * 0.26) * 0.7 * smoothstep(0, 9, i) + sin(i * 0.11) * 1.4 * smoothstep(4, 22, i); var w := 0.50 + 0.07 * sin(i * 2.1); var h: float = hill.call(x + 24.0, -z + 0.4) - 0.03 + 0.018; prev.append([Vector3(x - w, h - 0.012, z), Vector3(x - w * 0.4, h, z), Vector3(x + w * 0.4, h, z), Vector3(x + w, h - 0.012, z)])
	await c.rest(); s.loft(pa, prev, false, false, 1.0); s.commit(false)
	await c.rest(); var sky := SphereMesh.new(); sky.radius = 36; sky.height = 72; sky.radial_segments = 48; sky.rings = 24; var o := c._mesh(sky, sky_mat(), Vector3(0, -1.0, -20), Vector3.ZERO, null); o.set_instance_shader_parameter("dome", 1.0); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	await c.rest(); for i in (70 if Chamber.quality == 0 else 150):
		var z := -0.5 - pow(c.rng.randf(), 1.6) * 15.0; var x := rnd(-1.0, 1.0) * (1.6 - z * 0.55); if absf(x - sin(-z / 0.62 * 0.26) * 0.7 * smoothstep(0, 9, -z / 0.62)) < 0.55: continue
		var tuft := prop("meadow" if i % 3 else "grass", Vector3(x, hill.call(x + 24.0, -z + 0.4) - 0.04, z), rnd(0, 6), Color.WHITE, rnd(0.8, 1.5) * (1.25 if Chamber.quality == 0 else 1.08)); cheap(tuft, 0.6 if z > -2.2 else 0.18)
	await c.rest(); for q: Array in [[-3.6, -8.5, 1.15], [3.9, -11.0, 1.35], [-6.5, -15.0, 1.6], [1.6, -19.0, 1.5], [7.5, -17.0, 1.7], [-1.9, -24.0, 1.8]]: cheap(prop("trunk", Vector3(q[0], hill.call(q[0] + 24.0, -q[1] + 0.4) - 0.05, q[1]), rnd(0, 6), Color.WHITE, q[2]), 0.4)
	await c.rest(); for i in 4: prop("fence", Vector3(-1.66 - i * 2.06, hill.call(22.3 - i * 2.06, 6.6) - 0.05, -6.2)); prop("fence", Vector3(1.72 + i * 2.06, hill.call(25.7 + i * 2.06, 6.6) - 0.05, -6.2))
	await c.rest(); var gate := prop("gate", Vector3(0.03, hill.call(24.0, 6.6) - 0.06, -6.2)); gate.name = "gate"; for i in 5: prop("rock2" if i % 2 else "rock1", Vector3([-1.5, 2.1, -2.7, 1.3, 3.4][i], -0.05, [-2.6, -4.2, -5.0, -7.7, -9.0][i]), i * 1.7, Color.WHITE, [0.5, 0.7, 0.8, 0.6, 1.1][i])
	await c.rest(); if sun:
		var d := DirectionalLight3D.new(); d.light_color = Color(1.0, 0.90, 0.72); d.light_energy = 1.9; d.shadow_enabled = true; d.rotation = Vector3(-0.62, 0.75, 0); d.directional_shadow_max_distance = 22; d.light_angular_distance = 0.6; stays(d); c.add_child(d)
		air(Color(0.62, 0.76, 0.95), 0.55, Vector3(36, 14, 36), Vector3(0, 5, -18), 0.6)
static func sky_mat(night := 0.0) -> ShaderMaterial:
	var k := "sky%.2f" % night
	if not Chamber.mats.has(k): var m := ShaderMaterial.new(); m.shader = load("res://shaders/place_sky.gdshader"); m.set_shader_parameter("cloud", load(Mats.TEX + "w_noise.webp")); m.set_shader_parameter("night", night); Chamber.mats[k] = m
	return Chamber.mats[k]
## Another room, seen through an opening: five sides, its open side towards you. at = middle of the front edge on the floor.
func annex(at: Vector3, w: float, h: float, d: float, wall: Material, floor_: Material, ceil_: Material, skirt: Material = null, yaw := 0.0) -> void:
	var was := s.xf; s.xf = s.xf * Transform3D(Basis(Vector3.UP, yaw), at); s.sheet(floor_, Vector3(-w / 2, 0, 0), Vector3.RIGHT, Vector3.FORWARD, Vector2(w, d), Vector4.ZERO, 1.0); s.sheet(ceil_, Vector3(-w / 2, h, -d), Vector3.RIGHT, Vector3.BACK, Vector2(w, d), Vector4.ZERO, 2.0)
	for q: Array in [[Vector3(-w / 2, 0, -d), Vector3.RIGHT, w], [Vector3(-w / 2, 0, 0), Vector3.FORWARD, d], [Vector3(w / 2, 0, -d), Vector3.BACK, d]]: s.sheet(wall, q[0], q[1], Vector3.UP, Vector2(q[2], h), Vector4.ZERO); if skirt: s.trim(skirt, Shell.skirt(), q[0], q[0] + q[1] * q[2], (q[1] as Vector3).cross(Vector3.UP))
	s.xf = was
## A manila tag on a string, the kind that goes on things that have been filed.
func tag(t: String, at: Vector3, yaw := 0.0, sc := 1.0) -> Node3D:
	var o := c.node(at, yaw); o.rotation.z = rnd(-0.25, 0.25); o.scale = Vector3.ONE * sc; c.box(Mats.flat(Color(0.66, 0.50, 0.28), 0.95), Vector3(0.12, 0.066, 0.002), Vector3(0, -0.075, 0), Vector3.ZERO, o); c.cyl(Mats.flat(Color(0.55, 0.05, 0.04), 0.9), 0.0016, 0.05, Vector3(0, -0.022, 0), Vector3.ZERO, -1, o); write(t, Vector3(0, -0.075, 0.0015), 0.030, Color(0.08, 0.06, 0.05), 0, 1.0, o, "typed"); return o
## A sash window in a hole of the back wall (yaw 0), with curtains. night: how dark it is outside.
func window_(at: Vector3, yaw: float, night: float, curtain := Color.WHITE, sc := 1.0) -> Node3D:
	var o := c.node(at, yaw); prop("window", Vector3(0, 0, -0.06), 0, Color.WHITE, sc, o); var q := QuadMesh.new(); q.size = Vector2(2.4, 2.4); var g := c._mesh(q, sky_mat(night), Vector3(0, 0.6, -0.55), Vector3.ZERO, o); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.box(Mats.get_mat("glass"), Vector3(0.86 * sc, 1.16 * sc, 0.004), Vector3(0, 0.63 * sc, -0.045), Vector3.ZERO, o)
	if curtain != Color.WHITE: for k in [-1, 1]: var d := prop("curtain", Vector3(k * 0.62 * sc, -0.50 * sc, 0.09), 0, curtain, 0.94 * sc, o); sway(d, 0.006, 0.8, k)
	return o
## The door's leaf alone, standing on its lower edge at `at`; the side with the sign looks to +z.
func leaf(at: Vector3, yaw := 0.0, sc := 1.0, near := 1.0) -> Node3D:
	var o := c.node(at, yaw); o.scale = Vector3.ONE * sc; var d: Node3D = c.room.n.door_leaf.duplicate(); o.add_child(d); c._all_seen(d); for a in d.find_children("*", "Area3D", true, false) + d.find_children("*", "StaticBody3D", true, false): a.queue_free()
	d.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, 0, -2.0)) * c.room.home("door_leaf"); cheap(o, near * (0.5 if Chamber.quality == 0 else 1.0)); return o
## Many signs at once. which: 0 new, 1 worn, 2 faded, 3 the polite one. xs: Transform3D, the front looks to +z.
func plates(xs: Array, which := 0, size := Vector2(0.62, 0.232)) -> void:
	var key := "plate%d%s" % [which, size]
	if not Chamber.mats.has(key):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var y0 := which * 0.25 + 0.002; var y1 := y0 + 0.246; var a := size / 2; var t := 0.004
		for f: Array in [[Vector3(0, 0, 1), Vector3(-a.x, -a.y, t), Vector3(a.x, -a.y, t), Vector3(a.x, a.y, t), Vector3(-a.x, a.y, t), 0], [Vector3(0, 0, -1), Vector3(a.x, -a.y, -t), Vector3(-a.x, -a.y, -t), Vector3(-a.x, a.y, -t), Vector3(a.x, a.y, -t), 1], [Vector3(0, 1, 0), Vector3(-a.x, a.y, t), Vector3(a.x, a.y, t), Vector3(a.x, a.y, -t), Vector3(-a.x, a.y, -t), 1], [Vector3(0, -1, 0), Vector3(-a.x, -a.y, -t), Vector3(a.x, -a.y, -t), Vector3(a.x, -a.y, t), Vector3(-a.x, -a.y, t), 1], [Vector3(1, 0, 0), Vector3(a.x, -a.y, t), Vector3(a.x, -a.y, -t), Vector3(a.x, a.y, -t), Vector3(a.x, a.y, t), 1], [Vector3(-1, 0, 0), Vector3(-a.x, -a.y, -t), Vector3(-a.x, -a.y, t), Vector3(-a.x, a.y, t), Vector3(-a.x, a.y, -t), 1]]:
			var uv := [Vector2(0, y1), Vector2(0.94, y1), Vector2(0.94, y0), Vector2(0, y0)] if f[5] == 0 else [Vector2(0.955, y1), Vector2(0.995, y1), Vector2(0.995, y0), Vector2(0.955, y0)]
			for i in [0, 2, 1, 0, 3, 2]: st.set_normal(f[0]); st.set_uv(uv[i]); st.add_vertex(f[i + 1])
		Chamber.mats[key] = st.commit()
	if not Chamber.mats.has("signs"): var m := StandardMaterial3D.new(); m.albedo_texture = load(Mats.TEX + "p_signs.webp"); m.roughness = 0.42; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; Chamber.mats.signs = m
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Chamber.mats[key]; mm.instance_count = xs.size(); for i in xs.size(): mm.set_instance_transform(i, xs[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Chamber.mats.signs; c.add_child(o)
static func at_(p: Vector3, rot := Vector3.ZERO, sc := 1.0) -> Transform3D: return Transform3D(Basis.from_euler(rot).scaled(Vector3.ONE * sc), p)
## The same shape many times, one drawing.
func many(mesh: Mesh, m: Material, xs: Array, shadow := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xs.size(); for i in xs.size(): mm.set_instance_transform(i, xs[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; if not shadow: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(o); return o
