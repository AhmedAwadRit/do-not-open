extends RefCounted
## The Shift: thirteen ways to go home, or not to.
## The helpers with s: Stage in front are shared with telephone.gd and outside.gd.
var st: Stage

# ------------------------------------------------------------------ helpers
## Somebody. They walk on their own feet with walk_to().
static func _who(s: Stage, kind: Variant, at: Vector3, yaw := 0.0, d := 2) -> Person:
	var p := Person.new(); s.D.add_child(p); p.build(kind, d); p.place(at, yaw); p.tick(0.0); return p
## Nothing in the left hand; the torch as you say.
static func _drop(s: Stage, torch := false) -> void:
	var q: Dictionary = s.g.state; var was := [q.held, q.flash]; q.held = null; q.flash = torch; s.undo.append(func() -> void: q.held = was[0]; q.flash = was[1])
static func _no_torch(s: Stage) -> void: s.every(func(_t: float, _d: float) -> void: s.you.left_hold = 1.0)
## The lift stands open, and nobody of the old kind is in it.
static func _lift(s: Stage, open := 1.0) -> void:
	if s.room.relief: s.room.relief.visible = false
	s.room.lift_force = open
## An empty place far away from the room, to be built with the tools of view/sets/place.gd. keep: the room stays, for a camera that looks into it
static func _far(s: Stage, keep := false) -> Place:
	var c := Chamber.new(); s.add_child(c); c.room = s.room; c.position = Stage.FAR; s.hide_hands = true; s.undo.append(func() -> void: c.queue_free()); s.ticks.append(func(_t: float, d: float) -> void: c.update(d))
	if not keep: s.room.visible = false
	return Place.new(c)
## A picture of something in the world. mask: the layers it sees
static func _view(s: Stage, size: Vector2i, xf: Transform3D, fov := 50.0, amb := 0.3, mask := 1) -> SubViewport:
	var v := SubViewport.new(); v.size = size; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Chamber.msaa; v.positional_shadow_atlas_size = 1024; s.D.add_child(v); var c := Camera3D.new(); v.add_child(c); c.name = "Cam"; c.fov = fov; c.near = 0.03; c.far = 14.0; c.cull_mask = mask; c.global_transform = xf; c.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = amb; c.environment = e; return v
static func _glass(v: SubViewport, tone := Color.WHITE) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = v.get_texture(); m.albedo_color = tone; return m
## The same on a small green tube
static func _green(v: SubViewport, power := 1.5) -> ShaderMaterial:
	var sh: Shader = load("res://shaders/scene_green.gdshader")
	var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("pic", v.get_texture()); m.set_shader_parameter("power", power); return m
static func _quad(s: Stage, m: Material, size: Vector2, at: Vector3, rot := Vector3.ZERO, into: Node3D = null) -> MeshInstance3D: var q := QuadMesh.new(); q.size = size; var o := s.D._mesh(q, m, at, rot, into); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return o
## Sharp at one distance only
static func _focus(s: Stage, d: float, far := 0.5, near := 0.05, amount := 0.12) -> CameraAttributesPractical:
	var a: CameraAttributesPractical = s.you.cam.attributes if s.you.cam.attributes is CameraAttributesPractical and s.you.cam.attributes.has_meta("scene") else null
	if a == null: var was := s.you.cam.attributes; a = CameraAttributesPractical.new(); a.set_meta("scene", true); s.you.cam.attributes = a; s.undo.append(func() -> void: s.you.cam.attributes = was)
	a.dof_blur_far_enabled = true; a.dof_blur_far_distance = d + 0.02; a.dof_blur_far_transition = far; a.dof_blur_near_enabled = near > 0.0; a.dof_blur_near_distance = maxf(0.01, d - 0.04); a.dof_blur_near_transition = near; a.dof_blur_amount = amount; return a
## A sound that goes on until it is stopped, or the scene is over
static func _loop(s: Stage, n: String, db := 0.0, pitch := 1.0, at := Vector3.INF) -> Node:
	var a: Node = s.snd.one(n, db, pitch) if at == Vector3.INF else s.snd.one(n, db, pitch, at); if a: var b: AudioStream = a.stream; s.undo.append(func() -> void: if is_instance_valid(a) and a.stream == b: a.stop())
	return a
static func _fade(s: Stage, a: Node, dur: float) -> void: if a: var v: float = a.volume_db; var b: AudioStream = a.stream; s.tw(dur, func(k: float) -> void: if a.stream == b: a.volume_db = v - 40.0 * k * k); s.later(dur + 0.05, func() -> void: if a.stream == b: a.stop())
static func _zoom(s: Stage, to: float, dur: float) -> Signal: var a := s.fov; return s.tw(dur, func(k: float) -> void: s.fov = a + (to - a) * k)

## The cage gate inside the lift: flat bars with crossed links that slide across the opening. q[0]: 0 pushed together, 1 shut
static func _gate(s: Stage, x := -2.40) -> Array:
	var o := s.D.node(); var m := Mats.flat(Color(0.20, 0.17, 0.11), 0.42, 0.75); var q := [0.0]; var bars := []; var links := []; const N := 10; const L := 0.30
	for i in N: bars.append(s.D.box(m, Vector3(0.010, 2.08, 0.026), Vector3(x, 1.05, 0.3), Vector3.ZERO, o))
	for i in N - 1: for y: float in [0.42, 1.10, 1.78]: for d: float in [-1.0, 1.0]: links.append([s.D.box(m, Vector3(0.004, 0.013, L), Vector3(x + 0.006 * d, y, 0.3), Vector3.ZERO, o), i, y, d])
	s.D.box(m, Vector3(0.03, 0.03, 1.10), Vector3(x, 2.10, 0.8), Vector3.ZERO, o)
	s.every(func(_t: float, _d: float) -> void:
		var step := lerpf(0.020, 0.1155, q[0]); var a := acos(clampf(step / L, 0.0, 1.0))
		for i in N: bars[i].position.z = 1.32 - i * step
		for l: Array in links: l[0].position.z = 1.32 - (l[1] + 0.5) * step; l[0].rotation.x = a * l[3])
	return [o, q]
## The wall of the shaft, which comes down outside the gate while you go up. q[0]: how high its lower edge is
static func _shaft(s: Stage, number := "10", x := -2.31) -> Array:
	var o := s.D.node(); var q := [2.30]; s.D.box(Chamber.tile("concrete", Color(0.42, 0.42, 0.44)), Vector3(0.03, 5.0, 1.32), Vector3(x, 2.5, 0.8), Vector3.ZERO, o); s.D.box(Mats.flat(Color(0.16, 0.15, 0.14), 0.4, 0.8), Vector3(0.05, 0.07, 1.32), Vector3(x, 0.035, 0.8), Vector3.ZERO, o)
	s.D.write(number, Vector3(x - 0.018, 0.62, 0.62), 0.34, Color(0.62, 0.55, 0.36), -PI / 2, 1.0, o); s.every(func(_t: float, _d: float) -> void: o.position.y = q[0]); return [o, q]
static func _to(s: Stage, q: Array, to: float, dur: float, e := Stage.IO) -> Signal: var a: float = q[0]; return s.tw(dur, func(k: float) -> void: q[0] = a + (to - a) * k, e)

## A head's worth of toast: a slice with its crust, lying in the xy plane
static func _toast(s: Stage) -> Node3D:
	var o := s.D.node(); var crust := Chamber.tile("bark", Color(0.62, 0.38, 0.18), 0.9, 3.0); var crumb := Chamber.tile("styro", Color(0.90, 0.70, 0.42), 0.95, 2.0)
	for q: Array in [[Vector3(0.100, 0.085, 0.013), Vector3(0, 0, 0)], [Vector3(0.112, 0.036, 0.013), Vector3(0, 0.046, 0)]]: s.D.box(crust, q[0], q[1], Vector3.ZERO, o)
	for q: Array in [[Vector3(0.090, 0.080, 0.0145), Vector3(0, 0.001, 0)], [Vector3(0.102, 0.026, 0.0145), Vector3(0, 0.046, 0)]]: s.D.box(crumb, q[0], q[1], Vector3.ZERO, o)
	return o

## An arm of your own that holds a rod-like thing wherever it is. q.on: 0 the arm is down, 1 it holds
static func _fist(s: Stage, o: Node3D, at: Vector3, axis: Vector3, back: Vector3, r := 0.021, left := false, shut := 0.72) -> Dictionary:
	var a := Arm.new(); s.D.add_child(a); a.build(left); a.set_pose(Hands.mix_pose(Hands.shape("rest"), Hands.shape("fist"), shut)); var q := {"on": 1.0, "arm": a}; var x := -1.0 if left else 1.0; var down := Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(x * 0.34, -0.62, -0.10))
	s.every(func(_t: float, _d: float) -> void:
		if not is_instance_valid(o): return
		var inv := s.base.affine_inverse() * o.global_transform; var w: Transform3D = s.you.both.bar(a, inv * at, (inv.basis * axis).normalized(), (inv.basis * back).normalized(), r, 0.8); w = down.interpolate_with(w, q.on); a.global_transform = s.base; a.visible = q.on > 0.03; a.put(w, Vector3(x * 0.20, -0.30, 0.06), Vector3(x * 0.75, -0.80, 0.15)))
	return q
## The telephone in your left hand. q.at, q.rot: where it is, seen from your eyes. q.on: the hand
static func _receiver(s: Stage, at := Vector3(-0.17, -0.10, -0.33), rot := Vector3(0.25, 0.5, 1.15)) -> Dictionary:
	var own: Node3D = s.room.n.receiver; own.visible = false; s.undo.append(func() -> void: own.visible = true); var o := s.D.node(); var m: Node3D = own.duplicate(); o.add_child(m); m.transform = Transform3D(); m.visible = true; s.D._all_seen(m); var q := {"o": o, "at": at, "rot": rot}
	s.every(func(t: float, _d: float) -> void: o.global_transform = s.base * Transform3D(Basis.from_euler(q.rot), q.at + Vector3(0, 0.0016 * sin(t * 1.3), 0)))
	var f := _fist(s, o, Vector3(0, 0.004, -0.004), Vector3(1, 0, 0), Vector3(0, 0.35, -1), 0.019, true); q.hand = f; return q
## A coiled cord from one place to another. q.sag: how far it hangs in the middle; it lies on the floor when it is longer
static func _cord(s: Stage, from: Callable, to: Callable, q: Dictionary, n := 380) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var t := TorusMesh.new(); t.inner_radius = 0.0042; t.outer_radius = 0.0082; t.rings = 9; t.ring_segments = 5; mm.mesh = t; mm.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Mats.flat(q.get("col", Color(0.045, 0.042, 0.040)), 0.42); o.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6)); s.D.add_child(o)
	s.every(func(_t: float, _d: float) -> void:
		var a: Vector3 = from.call(); var b: Vector3 = to.call(); var was := a - (b - a) / n; var hum: float = q.get("hum", 0.0)
		for i in n:
			var k := i / float(n - 1); var p := a.lerp(b, k); p.y = maxf(p.y - q.sag * 4.0 * k * (1.0 - k) + hum * sin(k * PI) * sin(s.T * 47.0) * 0.012, 0.010); var y := (p - was).normalized(); was = p; var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.98 else Vector3.RIGHT; mm.set_instance_transform(i, Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.RIGHT, 0.42), p)))
	return o
## Dust that settles on a thing: mostly on what looks up. q[0]: how much
static func _dusty(o: Node3D, q: Array, s: Stage, col := Color(0.55, 0.53, 0.49)) -> void:
	var sh: Shader = load("res://shaders/scene_dusty.gdshader")
	var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("col", col); m.set_shader_parameter("cloud", load(Mats.TEX + "w_noise.webp")); var all := o.find_children("*", "MeshInstance3D", true, false); if o is MeshInstance3D: all.append(o)
	for mi: MeshInstance3D in all: mi.material_overlay = m
	s.every(func(_t: float, _d: float) -> void: m.set_shader_parameter("k", q[0]))
## A door that has come by itself: its front looks to +z, it stands on the origin. Returns the node; the leaf is inside
static func _door(s: Stage, at: Vector3, yaw := 0.0, sc := 0.8) -> Node3D:
	var o := s.D.node(at, yaw); var l: Node3D = s.room.n.door_leaf.duplicate(); o.add_child(l); s.D._all_seen(l); l.visible = true; for a in l.find_children("*", "Area3D", true, false) + l.find_children("*", "StaticBody3D", true, false): a.queue_free()
	l.transform = Transform3D(Basis().scaled(Vector3.ONE * sc), Vector3(-0.53 * sc, -0.025 * sc, 0)); return o

## Your own body, for looking down at yourself: somebody without a head
static func _own_body(s: Stage, kind: String, eye: Vector3, yaw: float) -> Person:
	var p := _who(s, kind, Vector3(eye.x, 0, eye.z) - Vector3(sin(yaw), 0, cos(yaw)) * 0.10, yaw)
	for m in p.meshes: for n: String in ["Head", "Hair", "Eye", "Lash", "Cornea", "Teeth", "Mouth", "Tongue"]: if m.name.begins_with(n): m.visible = false
	return p

## An arm of your own in the picture. It is lit like everything you hold.
static func _mine(s: Stage, left := false) -> Arm: var a := Arm.new(); s.D.add_child(a); a.build(left); a.layer(Player.HANDS | Player.IN_HAND); return a
## A soft band along points of `into`: a scarf. out: where its broad side looks at each point. w, th: how broad, how thick
static func _band(s: Stage, into: Node3D, m: Material, p: PackedVector3Array, out: PackedVector3Array, w: float, th: float) -> MeshInstance3D:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var I := PackedInt32Array(); var n := p.size(); const S := 14
	for i in n:
		var d := (p[mini(i + 1, n - 1)] - p[maxi(i - 1, 0)]).normalized(); var o := (out[i] - d * out[i].dot(d)).normalized(); var e := d.cross(o)
		for j in S:
			var a := TAU * j / S; var c := cos(a); var q := sin(a); var x := signf(c) * pow(absf(c), 0.55); var y := signf(q) * pow(absf(q), 0.75); var fold := 1.0 + 0.30 * sin(c * 7.0 + i * 0.35) * absf(q)
			V.append(p[i] + e * x * w * 0.5 + o * y * th * 0.5 * fold); N.append((e * c * th + o * q * w).normalized())
			if i < n - 1: var k := i * S + j; var l := i * S + (j + 1) % S; I.append_array([k, l, k + S, l, l + S, k + S])
	for z: int in [0, n - 1]: # both ends are shut
		var k := V.size(); V.append(p[z]); N.append((p[z] - p[1 if z == 0 else z - 1]).normalized()); for j in S: var a := z * S + j; var b := z * S + (j + 1) % S; I.append_array([k, b, a] if z == 0 else [k, a, b])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_INDEX] = I; var t := ArrayMesh.new(); t.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return s.D._mesh(t, m, Vector3.ZERO, Vector3.ZERO, into)
## A scarf round somebody's neck: twice round, one end down the chest. Made on them as they stand straight, then it goes with the chest
static func _scarf(s: Stage, p: Person, col: Color) -> void:
	var o := Node3D.new(); p.add_child(o); var m: StandardMaterial3D = Chamber.tile("cloth", col, 0.95, 2.2); var k := p.model.scale.x; o.scale = Vector3.ONE * k
	for r in 2:
		var a := PackedVector3Array(); var b := PackedVector3Array()
		for i in 41: var f := TAU * i / 40.0 + 0.5; var fr := cos(f); a.append(Vector3(sin(f) * (0.092 + 0.006 * r), 1.456 - 0.020 * r - 0.036 * fr + 0.006 * sin(f * 2.0 + r), 0.030 + fr * (0.090 + 0.010 * r))); b.append(Vector3(sin(f), 0.35, fr))
		_band(s, o, m, a, b, 0.056, 0.026)
	var e := PackedVector3Array(); var g := PackedVector3Array(); var way := [Vector3(-0.030, 1.424, 0.126), Vector3(0.012, 1.412, 0.144), Vector3(0.046, 1.385, 0.146), Vector3(0.058, 1.34, 0.152), Vector3(0.064, 1.28, 0.166), Vector3(0.069, 1.20, 0.172), Vector3(0.074, 1.10, 0.176), Vector3(0.079, 1.02, 0.180)]
	for i in 36: var x := i / 35.0 * (way.size() - 1); var j := mini(int(x), way.size() - 2); e.append((way[j] as Vector3).cubic_interpolate(way[j + 1], way[maxi(j - 1, 0)], way[mini(j + 2, way.size() - 1)], x - j)); g.append(Vector3(0.10, 0.25 if i < 8 else 0.05, 1))
	_band(s, o, m, e, g, 0.080, 0.018); var end := e[e.size() - 1]
	for i in 9: s.D.cyl(m, 0.0026, 0.045, end + Vector3(-0.034 + 0.0085 * i, -0.020, 0.0), Vector3(0, 0, 0.06 * sin(i * 2.3)), 0.0034, o)
	p.pin_to(o, "spine_03")
## Trousers from bed: stripes on the cloth of the legs
static func _stripes(p: Person, col := Color(0.10, 0.16, 0.36, 0.62)) -> void:
	var im := Image.create(16, 4, false, Image.FORMAT_RGBA8); for x in 16: for y in 4: im.set_pixel(x, y, col if x < 5 else Color(col, 0.0))
	im.generate_mipmaps(); var m := StandardMaterial3D.new(); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = ImageTexture.create_from_image(im); m.uv1_scale = Vector3(34, 1, 1); m.roughness = 0.95; m.metallic_specular = 0.2; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for x in p.meshes: for i in x.mesh.get_surface_count(): if x.mesh.surface_get_material(i).resource_name == "p_trouser": var o: Material = x.get_surface_override_material(i).duplicate(); o.next_pass = m; x.set_surface_override_material(i, o)
## What the clips cannot do: fingers that close round what is held, a jaw that stands open. fist: how far each hand is shut
class Bend extends SkeletonModifier3D:
	var who: Person; var fist := {"l": 0.0, "r": 0.0}; var jaw := 0.0; var bow := [62.0, 78.0, 46.0]
	static func on(p: Person) -> Bend: var b := Bend.new(); b.who = p; p.sk.add_child(b); return b
	func _now(b: Object, i: int) -> Basis: return b.s.get_bone_global_pose(i).basis.orthonormalized() * b.s.get_bone_global_rest(i).basis.orthonormalized().inverse()
	func _process_modification() -> void:
		var b := who.bones; var s := b.s
		if jaw > 0.0: b.add_turn(b.ix.jaw, Basis(_now(b, b.ix.head) * Vector3.RIGHT, jaw))
		for h: String in fist:
			var k: float = fist[h]; if k <= 0.0: continue
			var R := _now(b, b.ix["hand_" + h]); var side := 1.0 if h == "r" else -1.0; var ax: Vector3 = (R * (b.palm[h][1] as Vector3)).normalized(); var d: Vector3 = (R * (b.palm[h][0] as Vector3)).normalized()
			for f: String in ["index", "middle", "ring", "pinky"]:
				for j in 3: var i: int = b.ix["%s_0%d_%s" % [f, j + 1, h]]; s.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i).slerp(s.get_bone_rest(i).basis.get_rotation_quaternion(), k)); b.add_turn(i, Basis(ax, deg_to_rad(bow[j]) * k * side))
			for j in 3: var i: int = b.ix["thumb_0%d_%s" % [j + 1, h]]; s.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i).slerp(s.get_bone_rest(i).basis.get_rotation_quaternion(), k)); b.add_turn(i, Basis(d if j == 0 else ax, deg_to_rad([-58.0, -26.0, -30.0][j]) * k * side * bow[0] / 62.0)) # it goes across the palm and over the fingers

# ------------------------------------------------------------------ the lift, seen from inside
## The gate closes over the room in strips. The wheel of the door turns by itself, a little, once.
func notforme() -> void:
	_lift(st); _drop(st); _no_torch(st); st.hide_hands = true; var gate := _gate(st); var wall := _shaft(st); var crank := Vector3(0.0, 1.05, 1.90); st.light(0, Color(1.0, 0.86, 0.62), 0.9, Vector3(-0.35, 2.0, 0.9)); st.sfx("ding")
	await st.move(Vector3(-1.25, 1.60, 0.76), Vector3(-3.6, 1.40, 0.80), 1.35); await st.move(Vector3(-2.98, 1.52, 0.40), crank + Vector3(-0.3, 0.05, 0), 1.9)
	st.mark("reveal"); st.sfx("chains"); await _to(st, gate[1], 1.0, 1.3); st.sfx("clunk"); _zoom(st, -40.0, 1.5); await st.move(Vector3(-2.98, 1.52, 0.40), crank + Vector3(0, 0.02, 0), 1.4); await st.wait(0.35)
	st.snd.one("wheel", -2, 0.8, st.DOOR); st.room.wheel_spin = 2.4; await st.wait(0.6); st.mark("key"); await st.wait(1.3)
	st.bob = 0.8; st.light(1, Color(1.0, 0.82, 0.54), 1.6, Vector3(-1.6, 0.9, 0.8)); _zoom(st, 0.0, 2.4); st.move(Vector3(-3.05, 1.50, 0.62), Vector3(-2.35, 0.72, 0.86), 3.0); await _to(st, wall[1], 0.42, 3.4, Stage.LIN); st.mark("peak"); _to(st, wall[1], 0.36, 1.6, Stage.LIN); await st.wait(1.2)

## You go out backwards. The light in the room goes out by itself, and another one comes on, under the door.
func abandoned() -> void:
	_lift(st); _drop(st); _no_torch(st); st.hide_hands = true; var wall := _shaft(st); var glow := Mats.flat(Color(0.9, 0.6, 0.3), 1.0, 0, 0.0, Color(1.0, 0.72, 0.40)); const Z := 1.90
	var line := st.D.box(glow, Vector3(1.02, 0.023, 0.006), Vector3(0.02, 0.0125, Z + 0.03)); line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; line.visible = false; var spill := []; for i in 8: spill.append(st.D.lamp(Color.WHITE, 0.0, Vector3(-0.43 + 0.128 * i, 0.045, Z - 0.11), 0.60)); spill[i].light_specular = 0.0
	# what stands behind it: a place, a width, and how far it is off the ground
	var dark := Mats.flat(Color(0.006, 0.005, 0.004), 1.0); var feet := []; for q: Array in [[-0.27, 0.100], [-0.09, 0.100], [-0.33, 0.034], [-0.23, 0.034], [-0.03, 0.034], [0.07, 0.034], [0.05, 0.60]]: var o := st.D.box(dark, Vector3(q[1], 0.026, 0.006), Vector3(q[0], 0.05, Z)); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; feet.append({o = o, x = q[0], w = q[1], up = 1.0})
	var lit := {k = 0.0, c = Color(1.0, 0.66, 0.34)}
	st.every(func(_t: float, _d: float) -> void:
		for f: Dictionary in feet: f.o.position = Vector3(f.x, 0.0125 + 0.032 * float(f.up), Z)
		glow.emission = lit.c; glow.emission_energy_multiplier = 5.0 * float(lit.k)
		for l: OmniLight3D in spill:
			var free := 1.0; for f: Dictionary in feet: if f.o.visible: free -= (1.0 - float(f.up)) * (1.0 - smoothstep(float(f.w) * 0.5, float(f.w) * 0.5 + 0.10, absf(l.position.x - float(f.x))))
			l.light_color = lit.c; l.light_energy = 0.085 * float(lit.k) * maxf(0.06, free))
	var step := func(i: int, to: float, dur: float) -> void: var f: Dictionary = feet[i]; var x0: float = f.x; var u0: float = f.up; f.o.visible = true; st.tw(dur, func(k: float) -> void: f.x = lerpf(x0, to, k); f.up = maxf(u0 * (1.0 - k), 0.55 * sin(k * PI) if u0 < 0.5 else 0.0))
	var become := func(c: Color, those: Array) -> void: # the light goes out and on again, and it is something else
		lit.k = 0.0; for i in feet.size(): feet[i].o.visible = i in those; if i in those: feet[i].up = 0.0
		st.later(0.13, func() -> void: lit.c = c; st.snd.one("switch", -9, 0.9, st.DOOR); st.tw(0.12, func(k: float) -> void: lit.k = k))
	await st.move(Vector3(-0.95, 1.60, 0.45), Vector3(-0.02, 1.02, 2.0), 1.0); await st.move(Vector3(-3.05, 1.48, 0.36), Vector3(-0.02, 0.80, 2.0), 1.9); st.mark("reveal"); await st.wait(0.2)
	st.sfx("clockstop"); for k: float in [0.3, 0.9, 0.15, 0.6, 0.12]: st.room.dim = k; await st.wait(0.075)
	st.sfx("liftmove"); st.bob = 0.4; await _to(st, wall[1], -0.05, 1.05, Stage.IN) # you go up; it is by itself now
	st.bob = 0.0; st.fov = -28.0; st.cut(Vector3(-0.34, 0.30, 0.62), Vector3(-0.05, 0.14, 1.9)); st.move(Vector3(-0.22, 0.23, 0.92), Vector3(-0.04, 0.125, 1.9), 7.0, Stage.LIN); await st.wait(0.35); line.visible = true; st.snd.one("switch", -6, 0.7, st.DOOR)
	await st.tw(0.6, func(k: float) -> void: lit.k = k); st.mark("key"); await st.wait(0.15)
	step.call(0, -0.27, 0.22); await st.wait(0.45); step.call(1, -0.09, 0.22); await st.wait(0.60); step.call(0, 0.09, 0.34); await st.wait(0.46); step.call(1, 0.27, 0.34); await st.wait(0.75)
	become.call(Color(0.50, 1.0, 0.46), [2, 3, 4, 5]); await st.wait(0.35); for i in 8: var f: int = 2 + [0, 2, 1, 3][i % 4]; step.call(f, float(feet[f].x) + 0.10, 0.13); await st.wait(0.085)
	await st.wait(0.25); become.call(Color(1.0, 0.34, 0.72), [6]); await st.wait(0.30); st.mark("peak"); var big: Dictionary = feet[6]; st.tw(1.7, func(k: float) -> void: big.x = 0.05 - 0.16 * k + 0.03 * sin(k * 9.0)); await st.wait(1.8)

## The chair keeps the shape of you. Then it forgets it, and somebody else sits down.
func exemplary() -> void:
	_lift(st); _drop(st); _no_torch(st); var c: Vector2 = st.room.k.chair; st.undo.append(func() -> void: st.room.k.chair = c); var seat := _dent(); var p := _who(st, "relief", Vector3(-2.75, 0, 0.80), PI / 2); st.light(0, Color(1.0, 0.95, 0.85), 0.9, Vector3(c.x - 0.4, 1.9, c.y + 0.5)); st.light(1, Color(1.0, 0.90, 0.74), 0.8, Vector3(c.x + 0.75, 0.80, c.y - 0.25))
	st.cut(Vector3(c.x, 1.10, c.y + 0.02), Vector3(c.x - 0.1, 1.15, -2)); await st.wait(0.15); st.sfx("chair"); await st.move(Vector3(c.x - 0.62, 1.30, c.y - 0.06), Vector3(c.x + 0.02, 0.48, c.y - 0.02), 1.25); st.mark("reveal"); await st.wait(0.10)
	st.snd.one("foam", -4, 0.6, Vector3(c.x, 0.5, c.y)); await st.tw(1.6, func(k: float) -> void: seat.call(1.0 - k), Stage.IO); st.mark("key"); await st.wait(0.10)
	const BACK := 0.24; st.later(0.5, func() -> void: st.tw(0.8, func(k: float) -> void: st.room.k.chair = c + Vector2(0, BACK * k))) # it makes room for the next one: between it and the desk there is none
	p.walk_along([Vector3(-1.2, 0, 0.40), Vector3(-0.62, 0, c.y - 0.12), Vector3(c.x, 0, c.y + BACK - 0.44)], 1.45, PI); await st.move(Vector3(c.x + 0.10, 1.50, c.y + 1.25), Vector3(c.x - 0.12, 1.05, -1.6), 2.5); await st.wait(0.75)
	p.seated = true; p.low = false; p.sm.travel("sit_down"); # (to "sit" it would take the short way)
	await st.wait(1.45); st.sfx("chair"); st.tw(0.8, func(k: float) -> void: st.room.k.chair = c + Vector2(0, BACK * (1.0 - k)); p.position.z = c.y + BACK * (1.0 - k) - 0.44); st.mark("peak"); await st.move(Vector3(c.x + 0.02, 1.36, c.y + 1.02), Vector3(c.x - 0.10, 1.12, -1.7), 1.3); await st.wait(0.2)
## The seat of the chair remembers you. Returns f(how deep, 0 to 1)
func _dent() -> Callable:
	var o: Node3D = st.room.n.chair_seat; var all := []; var h := func(x: float, z: float) -> float: # two thighs, and what they belong to
		var b := 0.0; for s: float in [-1.0, 1.0]: b += exp(-pow((x - s * 0.36) / 0.28, 2.0) - pow((z - 0.28) / 0.36, 2.0)) + 0.85 * exp(-pow((x - s * 0.40) / 0.21, 2.0) - pow(maxf(0.0, absf(z + 0.38) - 0.45) / 0.20, 2.0))
		return 0.046 * minf(1.15, b)
	for mi: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", false, false):
		var was := mi.mesh; var to := o.global_transform.affine_inverse() * mi.global_transform; for i in was.get_surface_count():
			var a := was.surface_get_arrays(i); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var pick := []
			for j in v.size(): var p := to * v[j]; if absf(p.x) < 0.222 and absf(p.z) < 0.218 and p.y > 0.050 and p.y < 0.110 and n[j].y > 0.15: var d: float = h.call(p.x / 0.235, p.z / 0.230); if d > 0.0003: pick.append([j, v[j], n[j], d, Vector3(h.call(p.x / 0.235 + 0.04, p.z / 0.230) - h.call(p.x / 0.235 - 0.04, p.z / 0.230), 0, h.call(p.x / 0.235, p.z / 0.230 + 0.04) - h.call(p.x / 0.235, p.z / 0.230 - 0.04)) / 0.0188])
			if pick: all.append([mi, was, i, a, pick])
	st.undo.append(func() -> void: for q: Array in all: q[0].mesh = q[1])
	var im := Image.create(96, 96, false, Image.FORMAT_RGBA8); for y in 96: for x in 96: im.set_pixel(x, y, Color(0.10, 0.03, 0.01, smoothstep(0.010, 0.050, float(h.call((x + 0.5) / 48.0 - 1.0, (y + 0.5) / 48.0 - 1.0))) * 0.62))
	var de := Decal.new(); de.texture_albedo = ImageTexture.create_from_image(im); de.size = Vector3(0.47, 0.10, 0.46); de.upper_fade = 0.01; de.lower_fade = 0.01; o.add_child(de); de.position = Vector3(0, 0.070, 0); st.undo.append(func() -> void: de.queue_free()) # it is darker where it is deep
	var make := func(k: float) -> void:
		de.modulate.a = k
		for q: Array in all:
			var v: PackedVector3Array = q[3][Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = q[3][Mesh.ARRAY_NORMAL]; for p: Array in q[4]: v[p[0]] = p[1] - Vector3(0, p[3] * k, 0); n[p[0]] = (p[2] + p[4] * k).normalized()
			q[3][Mesh.ARRAY_VERTEX] = v; q[3][Mesh.ARRAY_NORMAL] = n; var m := ArrayMesh.new(); for i in q[1].get_surface_count(): m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q[3] if i == q[2] else q[1].surface_get_arrays(i)); m.surface_set_material(i, q[1].surface_get_material(i))
			q[0].mesh = m
	make.call(1.0); return make

## You hand over your torch. They weigh it, look at the door, look at you, and would rather you kept it.
func endofshift() -> void:
	_lift(st); _drop(st); st.hide_hands = true; var p := _who(st, "relief", Vector3(-2.7, 0, 0.8), PI / 2); st.sfx("ding"); st.light(0, Color(1.0, 0.94, 0.84), 1.1, Vector3(-0.9, 2.0, 0.1)); var me := Vector3(-0.42, 1.60, 0.48)
	var t := st.D.node(); var body := st.room.item("flashlight"); t.add_child(body); body.rotation.y = PI; var beam := SpotLight3D.new(); beam.light_projector = load("res://assets/tex/beam.png"); beam.spot_range = 7.0; beam.spot_angle = 36.0; beam.light_energy = 3.0; beam.light_color = Color(1.0, 0.95, 0.86); beam.shadow_enabled = true; t.add_child(beam); beam.position.z = -0.11
	var q := {"out": 0.0, "mine": true}; st.every(func(_t: float, _d: float) -> void: if q.mine: t.global_transform = st.base * Transform3D(Basis(Vector3.UP, 1.15 * q.out) * Basis(Vector3.RIGHT, 0.10 * q.out), Vector3(0.21, -0.19, -0.36).lerp(Vector3(0.05, -0.17, -0.56), q.out)))
	var a := _mine(st); var hd := {on = 1.0}; var g := st.you.both.fist(a, Vector3(0, 0, 0.055), Vector3(0.05, 0.02, -1), Hands.TORCH_BACK, 0.021, 0.50, Vector3(-0.15, 1, 0))
	st.every(func(_t: float, _d: float) -> void: # the way you have held it all night
		var T := t.global_transform.orthonormalized(); var w: Transform3D = T * g[0]; var down := st.base * Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0.34, -0.62, -0.10)); w = down.interpolate_with(w, hd.on); a.visible = hd.on > 0.03; a.set_pose(Hands.mix_pose(Hands.shape("open"), g[1], smoothstep(0.6, 1.0, hd.on))); a.put(w, st.base * Vector3(0.20, -0.30, 0.06), st.base.basis * Vector3(0.75, -0.80, 0.15)))
	var grip := Bend.on(p)
	p.walk_to(Vector3(-1.28, 0, 0.66), 1.2, PI / 2 + 0.12, "", 1.9); p.look_at_point(me); await st.move(me, Vector3(-1.28, 1.36, 0.66), 1.5); await st.wait(0.5); st.mark("reveal")
	st.tw(0.8, func(k: float) -> void: q.out = k); await st.wait(0.25); var d := p.act("take", me + Vector3(-0.50, -0.20, 0.0)); await st.wait(d); st.sfx("clink"); q.mine = false; p.hold(t, "r"); st.tw(0.25, func(k: float) -> void: grip.fist.r = k); st.tw(0.6, func(k: float) -> void: hd.on = 1.0 - k); await st.wait(1.1); st.mark("key")
	var sign_ := Vector3(0.03, 1.52, 1.86); var aim := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: if not q.mine and aim.k > 0.0: t.global_basis = t.global_basis.orthonormalized().slerp(Basis.looking_at(sign_ + Vector3(0.02 * sin(st.T * 1.3), 0.02 * sin(st.T * 1.7), 0) - t.global_position), aim.k))
	p.look_at_point(sign_); p.torch(true); p.turn_to(sign_); st.dim(0.13, 1.4); var up := st.room.light_fx[0]; st.tw(1.4, func(k: float) -> void: up.light_energy = lerpf(1.1, 0.30, k); beam.light_energy = lerpf(3.0, 11.0, k); beam.spot_angle = lerpf(36.0, 25.0, k); st.fov = -9.0 * k); st.later(0.35, func() -> void: st.tw(0.9, func(k: float) -> void: aim.k = k)); await st.move(Vector3(0.20, 1.57, -0.52), Vector3(-0.36, 1.36, 1.6), 1.7); st.mark("peak"); await st.move(Vector3(0.16, 1.56, -0.36), Vector3(-0.30, 1.38, 1.6), 1.9)

## Every slot has a card. Yours has dust.
func unpaid() -> void:
	_lift(st, 0.0); _drop(st); _no_torch(st); var slot := Vector3(-2.1665, 1.176, 0.1285); var other := Vector3(-2.179, 1.058, 0.0115) # the other empty pocket gets a card: only yours is empty
	st.D.box(Mats.flat(Color(0.80, 0.70, 0.48), 0.9), Vector3(0.0008, 0.064, 0.086), other, Vector3(0, 0, 0.20)); for i in 2: st.D.box(Mats.flat(Color(0.08, 0.08, 0.10), 0.9), Vector3(0.0004, 0.0012, 0.045 - 0.012 * i), other + Vector3(0.0062 - 0.0010 * i, 0.027 - i * 0.005, 0.012), Vector3(0, 0, 0.20))
	st.D.box(Mats.flat(Color(0.93, 0.90, 0.80), 0.9), Vector3(0.0008, 0.0125, 0.052), slot + Vector3(0.0010, -0.0125, 0.010), Vector3(0, 0, 0.10)); st.D.write("YOU", slot + Vector3(0.0022, -0.0125, 0.010), 0.0170, Color(0.10, 0.12, 0.34), PI / 2, 1.0, null, "reenie-beanie")
	st.light(0, Color(1.0, 0.92, 0.78), 0.9, Vector3(-1.5, 1.8, 0.05)); st.light(1, Color(1.0, 0.95, 0.85), 0.25, Vector3(-1.95, 1.30, 0.20)); await st.move(Vector3(-1.45, 1.42, 0.10), Vector3(-2.17, 1.16, 0.07), 1.5); st.mark("reveal")
	await st.move(Vector3(-1.915, 1.235, 0.118), slot + Vector3(0, -0.004, -0.004), 2.2); st.mark("key"); await st.wait(0.5); var wipe := [0.0]; st.you.both.use("press", slot + Vector3(0.006, 0.003, -0.030), Vector3.RIGHT); st.every(func(_t: float, d: float) -> void: st.you.both.stay = true; wipe[0] += d; st.you.both.target = slot + Vector3(0.006, 0.003, lerpf(-0.030, 0.026, smoothstep(0.6, 2.0, wipe[0]))))
	await st.wait(0.35); var dust := Mats.flat(Color(0.36, 0.34, 0.30), 1.0); var bits := []; for i in 26: bits.append([st.D.ball(dust, randf_range(0.0004, 0.0011), slot + Vector3(randf_range(0.000, 0.012), 0.002, randf_range(-0.030, 0.030))), Vector3(randf_range(0.004, 0.03), 0, randf_range(-0.010, 0.010)), randf_range(0.03, 0.10)])
	st.every(func(_t: float, dt: float) -> void: for b: Array in bits: b[0].position += (b[1] + Vector3(0.004 * sin(st.T * 5.0 + b[2] * 90.0), -b[2], 0)) * dt)
	await st.wait(2.2); st.mark("peak"); await st.wait(1.4)

## The picture stays: you in the chair, older with every flash. The door is only sharp when you are not.
func overtime() -> void:
	_lift(st); _drop(st); _no_torch(st); var c: Vector2 = st.room.k.chair; var r := _who(st, "relief", Vector3(-2.55, 0, 0.85), PI / 2, 1); r.look_at_point(Vector3(0.1, 1.2, -0.4))
	var cam := st.D.node(); st.D.box(Mats.flat(Color(0.05, 0.05, 0.055), 0.5), Vector3(0.13, 0.085, 0.05), Vector3.ZERO, Vector3.ZERO, cam); st.D.cyl(Mats.flat(Color(0.03, 0.03, 0.03), 0.2, 0.5), 0.028, 0.05, Vector3(0, -0.004, 0.045), Vector3(PI / 2, 0, 0), -1.0, cam); st.D.cyl(Mats.flat(Color(0.7, 0.7, 0.68), 0.2, 0.9), 0.055, 0.025, Vector3(0.10, 0.05, 0.02), Vector3(PI / 2, 0, 0), 0.035, cam)
	r.hold(cam, "r"); r.pose("hold_up"); st.sfx("ding"); await st.move(Vector3(c.x, 1.12, c.y + 0.10), Vector3(-2.5, 1.30, 0.85), 1.4); st.mark("reveal"); _fade(st, _loop(st, "bd_whine", -10, 1.4), 1.4); await st.wait(0.8)
	r.act("wave"); await st.wait(0.5); st.sfx("camera"); st.flash(Color.WHITE, 1.0, 0.9); r.visible = false
	# five pictures from beside the monitor, each on its own layer, all taken in this one flash
	var years := ["1988", "1997", "2007", "2017", "2027"]; var poses := ["drink", "read", "phone", "clasped", ""]; var views := []; var at := Vector3(0.02, 1.24, -1.62)
	for i in 5:
		var p := _who(st, "guard", Vector3(c.x, 0, c.y - 0.44), PI); p.sit(true, true); p.pose(poses[i]); p.stoop(0.10 * i); p.look_at_point(at); p.layers(1 << (13 + i)); _age(p, i / 4.0); if i == 0: p.express("smile", 0.9)
		if i == 4: p.express("sad", 0.15)
		var v := _view(st, Vector2i(720, 560), Stage.look(at, Vector3(0.05, 1.12, 1.0)), 50.0, 0.35, 1 | (1 << (13 + i))); var f := CameraAttributesPractical.new(); (v.get_node("Cam") as Camera3D).attributes = f; f.dof_blur_amount = 0.16
		if i % 2 == 0: f.dof_blur_far_enabled = true; f.dof_blur_far_distance = 1.5; f.dof_blur_far_transition = 0.8
		else: f.dof_blur_near_enabled = true; f.dof_blur_near_distance = 2.6; f.dof_blur_near_transition = 0.8
		views.append(v)
	st.light(0, Color(1.0, 0.98, 0.94), 2.6, at + Vector3(0.1, 0.25, 0.1)); st.later(1.0, func() -> void: for v: SubViewport in views: v.render_target_update_mode = SubViewport.UPDATE_DISABLED)
	# the desk they fall on
	var pl := _far(st, true); pl.c.box(Chamber.tile("wood", Color(0.42, 0.26, 0.15), 0.5), Vector3(1.6, 0.05, 1.2), Vector3(0, -0.025, 0)); pl.beam(Color(1.0, 0.90, 0.74), 2.6, Vector3(-0.5, 1.1, -0.3), Vector3(0, 0, 0), 40.0, 3.0, 0.08); pl.c.lamp(Color(0.7, 0.8, 1.0), 0.25, Vector3(0.6, 0.8, 0.5), 3.0)
	var A := Stage.FAR; st.cut(A + Vector3(0, 0.40, 0.10), A + Vector3(0, 0, -0.01)); st.move(A + Vector3(0, 0.27, 0.065), A + Vector3(0, 0.0, -0.005), 8.6, Stage.LIN)
	for i in 5:
		var o := st.D.node(); var x0 := A + Vector3(0.02 * (i - 2), 0.012 * i + 0.002, 0.008 * sin(i * 2.4)); var rot := 0.10 * sin(i * 2.1 + 0.5); st.D.box(Mats.flat(Color(0.66, 0.64, 0.58), 0.6), Vector3(0.300, 0.0012, 0.268), Vector3(0, 0, 0.014), Vector3.ZERO, o); _quad(st, _glass(views[i], Color(1.0, 0.93 - 0.02 * i, 0.84 - 0.05 * (4 - i))), Vector2(0.270, 0.210), Vector3(0, 0.0012, 0), Vector3(-PI / 2, 0, 0), o)
		var w := st.D.write(years[i], Vector3(0.085, 0.0014, 0.126), 0.046, Color(0.03, 0.05, 0.22), 0.0, 1.0, o, "reenie-beanie"); w.rotation.x = -PI / 2; o.position = x0; o.rotation.y = rot
		if i == 0: await st.wait(1.2); continue
		o.position = x0 + Vector3(0, 0.6, 0.1)
		if i == 4: st.mark("key"); await st.wait(2.66) # the capacitor whines, and then the last one
		else: st.sfx("camera")
		st.flash(Color.WHITE, 0.95, 0.5); await st.tw(0.22, func(k: float) -> void: o.position = (x0 + Vector3(0, 0.12, 0.02)).lerp(x0, k), Stage.OUT); await st.wait([0.0, 0.85, 0.75, 0.65, 0.7][i])
	st.mark("peak"); await st.wait(1.2)
func _age(p: Person, k: float) -> void:
	for x in p.meshes:
		for i in x.mesh.get_surface_count():
			var o := x.get_surface_override_material(i); if o is ShaderMaterial and x.name.begins_with("Hair"): var h: ShaderMaterial = o.duplicate(); h.set_shader_parameter("grey", k); if k > 0.7: h.set_shader_parameter("tint", Color(0.80, 0.79, 0.76)); x.set_surface_override_material(i, h)

## Two of them, in step. You face the door the whole way.
func letgo() -> void:
	_lift(st); _drop(st); st.hide_hands = true; st.room.alarm_force = true; st.later(1.2, func() -> void: st.room.alarm_force = false); st.room.dim = 0.45; var from := Vector3(0.55, 1.44, 0.05); var bend := Vector3(-1.75, 1.44, 0.95); var to := Vector3(-3.40, 1.44, 0.68); var dir := (to - from).normalized(); var yaw := atan2(dir.x, dir.z); var g := []
	var room_for := [Vector3(-2.74, 0, 0.53), Vector3(-2.88, 0, 1.08)] # inside the car, clear of its front and of the doors
	for i in 2: var p := _who(st, "guard_1974" if i == 0 else "guard_1961", Vector3(1.6, 0, -0.35 + 0.9 * i), yaw); g.append(p); p.pose("escort_r" if i == 0 else "escort_l")
	st.light(0, Color(1.0, 0.86, 0.68), 1.8, Vector3(-0.2, 2.15, 0.75)); st.light(1, Color(1.0, 0.92, 0.80), 0.34, Vector3(-3.42, 1.72, 0.62)).light_specular = 0.1
	var q := [0.0]
	st.every(func(t: float, _d: float) -> void: # one on each side of you, half a step nearer to the door: you see it between their shoulders
		var k: float = q[0]; var me := from.lerp(bend, k).lerp(bend.lerp(to, k), k); var b := absf(sin(t * 5.4)) * 0.018; var into := smoothstep(0.80, 1.0, k); var aim := Vector3(0.0, 1.16, 2.0 - 0.5 * into); var fwd := (aim - me) * Vector3(1, 0, 1); fwd = fwd.normalized(); var side := fwd.cross(Vector3.UP); var wide := lerpf(0.56, 0.40, smoothstep(0.35, 0.75, k)); var on := smoothstep(0.0, 1.0, clampf(t / 0.8, 0.0, 1.0))
		for i in 2: var s := -1.0 if i == 0 else 1.0; g[i].position = Vector3(me.x, 0, me.z) + fwd * lerpf(0.20, 0.72, on) + side * s * (wide + 0.5 * (1.0 - on)); g[i].position = (g[i].position as Vector3).lerp(room_for[i], into); g[i].position.x = lerpf(g[i].position.x, maxf(g[i].position.x, me.x + 0.52), smoothstep(-0.7, -1.7, me.x)); var near := smoothstep(-1.3, -1.9, g[i].position.x); g[i].position.z = lerpf(g[i].position.z, clampf(g[i].position.z, 0.53, 1.08), near) # one behind each half of the doorway
		st.base = Stage.look(me + Vector3(0, b, 0.012 * sin(t * 5.4)), aim - Vector3(0, 0.10, 0), 0.035 * sin(t * 2.7)))
	await st.wait(0.4); st.mark("reveal"); await st.wait(0.5); st.mark("key"); await st.tw(4.3, func(k: float) -> void: q[0] = k, Stage.LIN); st.room.lift_force = 0.0; st.sfx("ding"); await st.wait(0.35); st.mark("peak"); for p: Person in g: p.express("sad", 0.5)
	await st.wait(0.45); (g[1] as Person).look_at_point(st.base.origin); await st.wait(0.5); st.sfx("liftmove"); st.bob = 0.4; (g[0] as Person).look_at_point(st.base * Vector3(-0.9, -1.1, -1.2)); (g[0] as Person).express("purse", 0.35); await st.wait(1.0) # one looks at you at last, the other cannot any more

## A floor that is not on the panel. The room is on the screen now, and somebody steps out of the lift.
func promotion() -> void:
	var s := st.g.state; var held = s.held; s.held = "redcard"; s.flash = false; st.undo.append(func() -> void: s.held = held); _no_torch(st); _lift(st, 0.0); var rd := st.pos("lift_card"); var to := [Vector3(-0.20, -0.20, -0.36)]; st.light(0, Color(1.0, 0.86, 0.62), 0.9, Vector3(-1.5, 1.9, 0.3))
	st.every(func(t: float, _d: float) -> void: if s.held: st.you.both.left.position = to[0]; st.you.both.update(0.0, t, 0.0))
	await st.move(Vector3(-1.62, 1.36, 0.34), rd + Vector3(0, -0.02, 0.03), 1.3); await st.tw(0.4, func(k: float) -> void: to[0] = Vector3(-0.20, -0.20, -0.36).lerp(Vector3(-0.045, -0.055, -0.42), k)); st.sfx("beep", 7); var ok := st.light(1, Color(1.0, 0.80, 0.45), 0.35, Vector3(-1.45, 1.75, 0.0)); ok.light_specular = 0.0; st.undo.append(func() -> void: ok.light_specular = 0.5); st.mark("reveal"); await st.wait(0.45)
	st.room.lift_force = 1.0; st.sfx("ding"); st.wash(Color("#c9a24b"), 1.0, 0.9); await st.move(Vector3(-1.75, 1.50, 0.80), Vector3(-3.0, 1.45, 0.80), 0.95); st.room.lift_force = 0.0; s.held = null; st.room.light_fx[1].light_energy = 0.0
	var p := _far(st, true); var A := Stage.FAR; var c := p.c; var wood := Place.surf("wood", Color("#5a3820"), {gloss = 0.35}); p.room({w = 2.6, h = 2.5, d = 2.9, wall = Place.surf("paper", Color("#7d7048"), {grime = 0.3}), low = [wood, 1.0], floor = Place.surf("carpet", Color("#4a2a22")), ceil = Place.surf("plaster", Color("#a89a7c")), skirt = wood})
	p.prop("typedesk", Vector3(0, 0, -2.05), 0, Color.WHITE, 1.0); var top := 0.755; p.prop("mic", Vector3(-0.20, top, -1.98), 0.25); var keyat := Vector3(-0.20, top + 0.020, -1.845); c.box(Mats.flat(Color(0.10, 0.10, 0.10), 0.5), Vector3(0.085, 0.018, 0.060), keyat - Vector3(0, 0.010, 0)); var key := c.box(Mats.flat(Color(0.75, 0.06, 0.04), 0.35, 0, 0.25, Color(1.0, 0.1, 0.05)), Vector3(0.056, 0.016, 0.036), keyat + Vector3(0, 0.004, 0)); c.write("TALK", keyat + Vector3(0, -0.0005, 0.0262), 0.011, Color(0.85, 0.82, 0.70), 0, 1.0, null, "archivo").rotation.x = -PI / 2
	var view := _view(st, Vector2i(560, 376), Stage.look(Vector3(0.35, 2.22, -0.45), Vector3(-2.05, 0.92, 0.72)), 50.0, 0.7, 1 | 2); st.light(2, Color(1.0, 0.97, 0.9), 1.4, Vector3(-1.3, 2.2, 0.4)); (view.get_node("Cam") as Camera3D).far = 9.0
	var mo := c.node(Vector3(0.15, top + 0.175, -2.10), -0.14); c.box(Mats.flat(Color(0.30, 0.29, 0.25), 0.6), Vector3(0.44, 0.34, 0.26), Vector3(0, 0, -0.10), Vector3.ZERO, mo); c.box(Mats.flat(Color(0.03, 0.035, 0.03), 0.3), Vector3(0.37, 0.262, 0.012), Vector3(0, 0.012, 0.031), Vector3.ZERO, mo); var qm := QuadMesh.new(); qm.size = Vector2(0.345, 0.232); c._mesh(qm, _green(view), Vector3(0, 0.012, 0.0385), Vector3.ZERO, mo); c.write("ROOM ONE", Vector3(-0.10, -0.142, 0.0315), 0.020, Color(0.80, 0.76, 0.62), 0, 1.0, mo, "archivo")
	c.box(Mats.flat(Color(0.90, 0.86, 0.74), 0.9), Vector3(0.62, 0.26, 0.004), Vector3(-0.24, 1.38, -2.892)); p.write("SAY AS LITTLE\nAS POSSIBLE", Vector3(-0.24, 1.38, -2.885), 0.075, Color(0.35, 0.06, 0.04), 0, 1.0, null, "gothicb"); p.prop("anglepoise", Vector3(-0.52, top, -2.12), 0.5); p.beam(Place.WARM, 2.4, Vector3(-0.46, 1.24, -1.98), Vector3(-0.14, top, -1.84), 46.0, 2.5, 0.04).light_specular = 0.15; p.key(Place.WARM, 0.8, Vector3(0.4, 2.2, -1.0), 4.0).light_specular = 0.2; c.lamp(Color(0.35, 1.0, 0.55), 0.22, Vector3(0.12, 1.0, -1.80), 1.0).light_specular = 0.0
	p.finish(); var n := _who(st, "starter", Vector3(-2.85, 0, 0.8), PI / 2, 2)
	st.cut(A + Vector3(0.0, 1.55, -0.35), A + Vector3(0, 1.0, -2.2)); st.wash(Color("#c9a24b"), 0.0, 1.1); await st.move(A + Vector3(0.02, 1.25, -1.40), A + Vector3(0.03, 0.90, -2.1), 2.0); st.sfx("ding"); st.room.lift_force = 1.0; await st.wait(0.5)
	n.walk_to(Vector3(-0.95, 0, 0.55), 1.1, PI / 2 + 0.3); n.express("smile", 0.5); await st.move(A + Vector3(0.05, 1.14, -1.62), A + Vector3(0.10, 0.92, -2.1), 1.9); await st.wait(0.5); st.move(A + Vector3(0.02, 1.17, -1.44), A + Vector3(-0.02, 0.83, -2.0), 1.3); await st.wait(0.5)
	# your arm: it comes from your side, over the edge of the desk, and one finger goes down on the button
	var a := _mine(st); var q := [0.0, 0.0]; var point := Hands.shape("point"); var tip := A + keyat + Vector3(0.004, 0.0125, 0.004); a.visible = false
	st.every(func(t: float, _d: float) -> void:
		var k: float = q[0]; a.visible = k > 0.01; var f := Vector3(-0.72, -0.52, -0.46).normalized(); var at := (tip + Vector3(0.30, -0.02, 0.36)).lerp(tip + Vector3(0.010, 0.028, 0.010) * (1.0 - float(q[1])), k); at.y += 0.05 * sin(k * PI) - 0.005 * float(q[1]) + 0.0006 * sin(t * 1.3)
		a.set_pose(Hands.mix_pose(Hands.shape("rest"), point, smoothstep(0.2, 0.9, k))); var i := a.finger(2, point); var bs := Hands.lay(i[3].origin - i[0].origin, Vector3.UP, f, Vector3(-0.35, 0.80, 0.30)); a.put(Transform3D(bs, at - bs * (i[3].origin + i[2].basis.z.normalized() * 0.003)), st.base * Vector3(0.26, -0.26, 0.10), Vector3(1.0, -0.10, 0.25)))
	await st.tw(0.55, func(k: float) -> void: q[0] = k); await st.wait(0.1); st.mark("key"); await st.wait(0.3); st.tw(0.12, func(k: float) -> void: q[1] = k; key.position.y = keyat.y + 0.004 - 0.005 * k, Stage.IN); await st.wait(0.45)
	var eye: Camera3D = view.get_node("Cam"); var from := eye.global_transform; n.halt(); n.express("smile", 0.0); n.turn_to(from.origin); n.look_at_point(from.origin); st.move(A + Vector3(0.09, 1.10, -1.50), A + Vector3(0.09, 0.89, -2.1), 1.5); await st.wait(0.45) # who said that?
	var to_ := Stage.look(from.origin, n.bone_at("head") - Vector3(0, 0.10, 0)); st.tw(0.9, func(k: float) -> void: eye.global_transform = from.interpolate_with(to_, k); eye.fov = lerpf(50.0, 21.0, k)); await st.wait(0.8); st.mark("peak"); await st.wait(1.4)

## Forty years of guards on one ladder. They move over by one rung.
func betweenfloors() -> void:
	_lift(st, 0.0); _drop(st, true); var state := st.g.state; st.D.box(Mats.flat(Color(0.004, 0.004, 0.005), 1.0), Vector3(0.02, 2.1, 1.1), Vector3(-2.27, 1.05, 0.8)); await st.move(Vector3(-1.55, 1.50, 0.80), Vector3(-2.3, 1.20, 0.80), 1.2); st.room.lift_force = 1.0; st.snd.one("scrape", 0, 0.7, st.LIFT); st.shake = 0.3; await st.wait(0.7); st.mark("reveal"); await st.move(Vector3(-2.18, 1.30, 0.80), Vector3(-2.6, 0.2, 0.80), 0.9, Stage.IN)
	var p := _far(st); st.hide_hands = true; var c := p.c; var A := Stage.FAR; var con := Chamber.tile("concrete", Color(0.40, 0.42, 0.44)); const TOP := 3.0
	for q: Array in [[Vector3(2.2, 22, 0.1), Vector3(0, TOP - 9, -1.05)], [Vector3(2.2, 22, 0.1), Vector3(0, TOP - 9, 1.45)], [Vector3(0.1, 22, 2.6), Vector3(-1.1, TOP - 9, 0.2)], [Vector3(0.1, 22, 2.6), Vector3(1.1, TOP - 9, 0.2)]]: c.box(con, q[0], q[1])
	for x: float in [-0.80, 0.80]: c.box(Mats.flat(Color(0.22, 0.20, 0.18), 0.35, 0.8), Vector3(0.05, 22, 0.06), Vector3(x, TOP - 9, -0.96))
	var iron := Mats.flat(Color(0.34, 0.27, 0.20), 0.42, 0.75); for x: float in [-0.225, 0.225]: c.box(iron, Vector3(0.020, 22, 0.045), Vector3(x, TOP - 11.35, 0.0))
	for i in 76: c.cyl(iron, 0.0105, 0.45, Vector3(0, TOP - 0.468 - i * 0.28, 0.0), Vector3(0, 0, PI / 2))
	for i in 4: c.cyl(Mats.flat(Color(0.05, 0.05, 0.05), 0.6), 0.012, 22.0, Vector3(0.55 + i * 0.05, TOP - 9, -0.90))
	# they are on the far side of the ladder and look up at you between the rungs
	var kinds := ["guard_1974", "guard_1961", "officer", "guard_1974", "guard_1961", "officer_2", "guard_1974", "guard_1961"]; var g := []; var eye := A + Vector3(0.05, TOP + 0.45, 0.74); const GAP := 1.74
	for i in 8: var m := _who(st, kinds[i], A + Vector3(0, TOP - 2.45 - i * GAP, -0.40), 0.0, 2 if i < 3 else 1); m.auto = true; m.loop("climb", 0.02); m.look_at_point(eye); g.append(m)
	var sp := SpotLight3D.new(); sp.light_color = Color(1.0, 0.94, 0.82); sp.light_energy = 6.0; sp.spot_range = 22.0; sp.spot_attenuation = 0.45; sp.spot_angle = 28.0; sp.spot_angle_attenuation = 0.7; sp.shadow_enabled = true; st.D.add_child(sp); st.every(func(_t: float, _d: float) -> void: sp.global_transform = st.base * Transform3D(Basis(Vector3.RIGHT, 0.09), Vector3(0.0, 0.03, 0.0))); state.flash = false; st.undo.append(func() -> void: state.flash = true)
	st.cut(eye + Vector3(0, 0.15, 0.10), A + Vector3(0, TOP + 0.3, -0.9)); await st.move(eye, A + Vector3(0, TOP - 1.0, -0.36), 1.2); st.mark("key")
	await st.wait(0.8); _zoom(st, -14.0, 1.9); await st.move(eye, A + Vector3(0, TOP - 2.45, -0.40), 1.9); await st.wait(0.15)
	for i in 8: var m: Person = g[i]; var y0 := m.position.y; st.later(0.16 * (7 - i), func() -> void: m.loop("climb", -1.0); st.tw(0.75, func(k: float) -> void: m.position.y = y0 - 0.28 * k); st.later(0.78, func() -> void: m.loop("climb", 0.02)))
	await st.wait(2.1); st.mark("peak"); _zoom(st, -6.0, 1.5); await st.move(eye, A + Vector3(0, TOP - 0.90, -0.12), 1.5); await st.wait(1.1)

## You look down: coat, two ears, then the eyes. The light of the floors goes over them.
func stolecat() -> void:
	_lift(st); _drop(st); st.hide_hands = true; var me := Vector3(-2.95, 1.60, 0.80); await st.move(Vector3(-1.75, 1.58, 0.72), Vector3(-2.6, 1.1, 0.85), 1.1); var body := _own_body(st, "cleaner", me, PI / 2); body.position.x -= 0.07; body.pose("carry"); body.visible = false
	# she sits in the coat: what bulges is coat
	var cat := st.D.node(); var ct := st.D.item("cat", Vector3.ZERO); ct.reparent(cat, false); var head: Node3D = ct.find_child("cat_head*", true, false); var hx := head.transform if head else Transform3D(); var bulge := _bundle(st, Chamber.tile("cloth", Color(0.47, 0.57, 0.63), 0.95, 3.0), me); bulge.visible = false; var fur: MeshInstance3D = ct.find_child("cat", true, false); if fur: var neck := MeshInstance3D.new(); neck.mesh = fur.mesh; for i in fur.mesh.get_surface_count(): neck.set_surface_override_material(i, fur.get_active_material(i)); cat.add_child(neck); neck.transform = Transform3D(Basis().scaled(Vector3(0.60, 0.94, 0.34)), Vector3(0, -0.014, 0.036)); fur.mesh = null; for x in ct.find_children("cat_tail*", "", true, false): x.visible = false # only the neck of her is seen
	body.hand_to("l", me + Vector3(0.150, -0.735, -0.085)); body.hand_to("r", me + Vector3(0.150, -0.735, 0.085))
	cat.visible = false; var q := {"up": 0.0, "nod": 0.0}
	st.every(func(t: float, _d: float) -> void: cat.global_transform = Transform3D(Basis(Vector3.UP, -PI / 2).scaled(Vector3.ONE * 0.95), me + Vector3(0.070, -0.84 + 0.25 * q.up + 0.003 * sin(t * 2.2), 0.0)); if head: head.transform = hx * Transform3D(Basis(Vector3.RIGHT, -0.95 * q.nod), Vector3.ZERO))
	st.room.lift_force = 0.0; st.move(me, me + Vector3(0.23, -0.72, 0), 1.3); await st.wait(1.05); body.visible = true; bulge.visible = true; cat.visible = true; st.sfx("liftmove"); st.bob = 0.5; st.mark("reveal"); var l := st.D.lamp(Color(1.0, 0.82, 0.56), 0.0, Vector3.ZERO, 1.8, true); l.light_specular = 0.0; l.light_size = 0.05; l.shadow_bias = 0.05; l.shadow_normal_bias = 2.5; var clk := [0.15, 1.0]
	st.every(func(_t: float, d: float) -> void: clk[0] = clk[0] + 0.55 * d * clk[1]; var k := fposmod(clk[0], 1.0); l.position = me + Vector3(0.62, 0.75 - 1.5 * k, 0.16); l.light_energy = 0.22 + 1.1 * pow(sin(k * PI), 0.6))
	await st.wait(0.6); await st.tw(1.3, func(k: float) -> void: q.up = 0.62 * k); st.mark("key"); await st.wait(0.6); await st.tw(0.9, func(k: float) -> void: q.up = 0.62 + 0.38 * k; q.nod = k); st.mark("peak"); await st.move(me + Vector3(0.0, -0.02, 0), me + Vector3(0.175, -0.60, 0), 1.2); while fposmod(clk[0], 1.0) < 0.30 or fposmod(clk[0], 1.0) > 0.42: await st.wait(0.034)
	clk[1] = 0.0; await st.wait(1.4)

## What a cat looks like from above when it sits in somebody's coat: cloth that is pulled over something round, folds that run to the opening, and the two edges of the coat
func _bundle(s: Stage, m: Material, me: Vector3) -> Node3D:
	var o := s.D.node(me + Vector3(0.070, -0.60, 0)); var V := PackedVector3Array(); var N := PackedVector3Array(); var I := PackedInt32Array(); const A := 96; const R := 40; var mouth := Vector3(-0.030, 0.185, 0)
	var at := func(i: int, j: int) -> Vector3: # j: from the opening (0) over the round part down to below it
		var f := TAU * i / A; var k := float(j) / R; var t := lerpf(0.30, 2.75, k); var c := Vector3(cos(f), 0, sin(f)); var p := Vector3(c.x * sin(t) * 0.128, cos(t) * 0.20, c.z * sin(t) * 0.168); p = p.lerp(mouth + Vector3(c.x * (0.090 if c.x > 0.0 else 0.074), 0, c.z * 0.078), pow(1.0 - k, 6.0))
		var pull := exp(-pow((k - 0.22) / 0.24, 2.0)); var w := 0.0034 * pull * (sin(f * 9.0 + 0.7) + 0.6 * sin(f * 16.0 + k * 5.0)) + 0.0070 * sin(f * 3.0 + k * 8.0 + 1.0) * smoothstep(0.1, 0.4, k) + 0.0050 * sin(f * 5.0 - k * 21.0) * smoothstep(0.25, 0.6, k); return p * (1.0 + w / 0.15)
	for j in R + 1: for i in A + 1: var p: Vector3 = at.call(i, j); var u: Vector3 = at.call(i + 1, j) - at.call(i - 1, j); var v: Vector3 = at.call(i, mini(j + 1, R)) - at.call(i, maxi(j - 1, 0)); V.append(p); N.append(u.cross(v).normalized()); if i < A and j < R: var q := j * (A + 1) + i; I.append_array([q, q + A + 1, q + 1, q + 1, q + A + 1, q + A + 2])
	var B := []; B.resize(Mesh.ARRAY_MAX); B[Mesh.ARRAY_VERTEX] = V; B[Mesh.ARRAY_NORMAL] = N; B[Mesh.ARRAY_INDEX] = I; var t := ArrayMesh.new(); t.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, B); s.D._mesh(t, m, Vector3.ZERO, Vector3.ZERO, o)
	for z: float in [-1.0, 1.0]: # the edges of the coat go up to your shoulders on both sides of her
		var way := [Vector3(-0.075, 0.090, 0.070 * z), Vector3(-0.060, 0.150, 0.079 * z), Vector3(-0.035, 0.190, 0.080 * z), Vector3(0.022, 0.195, 0.064 * z), Vector3(0.058, 0.189, 0.032 * z), Vector3(0.067, 0.186 + 0.001 * z, -0.006 * z)]; var p := PackedVector3Array(); var g := PackedVector3Array()
		for i in 26: var x := i / 25.0 * (way.size() - 1); var j := mini(int(x), way.size() - 2); p.append((way[j] as Vector3).cubic_interpolate(way[j + 1], way[maxi(j - 1, 0)], way[mini(j + 2, way.size() - 1)], x - j)); g.append(Vector3(-0.25, 1.0, -0.35 * z))
		_band(s, o, m, p, g, 0.024, 0.013)
	return o

## They stand in a row, and the caps come off.
func stolefish() -> void:
	var s := st.g.state; var held = s.held; s.held = "mug_fish"; s.flash = false; st.undo.append(func() -> void: s.held = held); _no_torch(st); _lift(st, 0.0); var m := [Vector3(-0.045, -0.15, -0.34)]; var still: StandardMaterial3D = Mats.get_mat("water").duplicate(); still.roughness = 0.45; var mug: Node3D = st.you.both.left; for t: float in [0.05, 0.2, 0.5]: st.later(t, func() -> void: Mats.swap(mug, "m_liquid", still))
	st.undo.append(func() -> void: Mats.swap(mug, "m_liquid", Mats.get_mat("water")))
	st.every(func(t: float, _d: float) -> void: st.you.both.left.position = m[0] + Vector3(0.004 * sin(t * 4.2), 0.004 * absf(cos(t * 4.2)), 0); st.you.both.update(0.0, t, 0.0))
	await st.move(Vector3(-1.35, 1.52, 0.80), Vector3(-2.6, 1.10, 0.80), 1.3); st.mark("reveal"); st.sfx("splash"); st.room.lift_force = 1.0; st.sfx("ding"); st.wash(Color(1.0, 0.93, 0.80), 1.0, 0.8); await st.move(Vector3(-1.65, 1.50, 0.80), Vector3(-2.7, 1.05, 0.80), 0.8, Stage.IN)
	var p := _far(st); var c := p.c; var A := Stage.FAR; st.hide_hands = false; var wood := Place.surf("wood", Color("#6a4326"), {gloss = 0.45}); p.room({w = 4.4, h = 3.2, d = 7.0, wall = Place.surf("plaster", Color("#cdbf9c"), {grime = 0.15}), low = [wood, 1.25], floor = Place.surf("terrazzo", Color("#b9ae98"), {gloss = 0.7}), ceil = Place.surf("plaster", Color("#e6dfcc")), skirt = wood})
	for z: float in [-1.6, -3.8, -6.0]: p.key(Color(1.0, 0.90, 0.72), 2.2, Vector3(0, 2.9, z), 5.0, 0.12).light_specular = 0.0
	p.air(Color(1.0, 0.92, 0.78), 0.45); p.finish(); var kinds := ["guard_1974", "guard_1961", "officer", "guard_1961", "officer_2", "guard_1974"]; var g := []
	for i in 6: var x := -1.02 if i % 2 == 0 else 1.02; var w := _who(st, kinds[i], A + Vector3(x, 0, -2.0 - floorf(i / 2.0) * 1.15), 0.0, 2 if i < 4 else 1); w.rotation.y = -signf(x) * 1.0; w.place(w.position, -signf(x) * 1.0 + 0.34); w.look_at_point(A + Vector3(0, 1.3, 0)); g.append(w)
	_focus(st, 0.36, 2.2, 0.0, 0.06); st.cut(A + Vector3(0, 1.42, 0.35), A + Vector3(0, 0.12, -2.3)); st.wash(Color(1.0, 0.93, 0.80), 0.0, 0.9); for i in 2: st.snd.one("step_concrete", -6, 1.0, A, 0.3 + i * 0.62)
	st.move(A + Vector3(0, 1.42, -0.75), A + Vector3(0, 0.62, -3.0), 2.3, Stage.LIN); await st.wait(1.5); st.mark("key")
	for i in 6: st.later(0.12 + 0.36 * i, func() -> void: var y0: float = g[i].rotation.y; st.tw(0.11, func(k: float) -> void: g[i].rotation.y = y0 - 0.34 * k; g[i].position.y = 0.012 * sin(k * PI)))
	await st.wait(0.8); st.move(A + Vector3(0, 1.45, -1.05), A + Vector3(0, 1.22, -3.6), 2.6); await st.wait(1.7)
	for i in 6: st.later(0.14 * i, func() -> void: g[i].act("cap_off"); g[i].look_at_point(A + Vector3(0, 1.1, -1.4)))
	# he has a look at them, over the rim
	var fi: Node3D = st.you.both.left.find_child("fish*", true, false); if fi: fi.visible = true
	var rise := func(k: float) -> void: fi.transform = Transform3D(Basis(Vector3.UP, 0.7 + 1.3 * (1.0 - k) + 0.10 * sin(k * 11.0)) * Basis(Vector3.RIGHT, -0.95), Vector3(0, 0.034 + 0.078 * k, 0))
	if fi: rise.call(0.0); st.later(0.55, func() -> void: st.snd.one("bubble", -8, 1.4, A + Vector3(0, 1.2, -1.2)); st.tw(1.25, rise))
	await st.wait(2.3); st.mark("peak"); await st.wait(1.4)

## The lift opens at once. Half of them is dressed.
func fasthands() -> void:
	_drop(st); _no_torch(st); _lift(st, 0.0); var clk := st.pos("clock"); var p := _who(st, {"head": "g", "wear": "uniform", "tape": 3, "shirt": "#a9bfd6", "legs": "#8fa3c4", "size": 0.98}, Vector3(-2.62, 0, 0.80), PI / 2); p.visible = false; st.light(0, Color(1.0, 0.93, 0.80), 1.3, Vector3(-1.5, 2.0, 0.2))
	await st.move(Vector3(-0.92, 1.86, -1.42), clk + Vector3(0, -0.02, 0), 1.0); st.you.both.use("dial", clk + Vector3(0.02, -0.05, 0.02), Vector3.BACK); st.mark("reveal"); st.sfx("ding"); await st.wait(0.35); st.mark("key"); await st.wait(0.3)
	p.visible = true; p.look_at_point(Vector3(-2.2, 1.0, 0.75)); _scarf(st, p, Color(0.62, 0.22, 0.08)); _stripes(p) # the shirt and the tie are on; the trousers are still the ones from bed
	var b := Bend.on(p); b.jaw = 0.16; var t := _toast(st); t.reparent(p, false); t.position = Vector3(0.004, 1.532, 0.192) * p.model.scale.x; t.rotation = Vector3(-1.52, 0, 0.05); t.scale = Vector3.ONE * 0.86; p.pin_to(t, "head"); p.act("watch", Vector3.INF, true)
	st.room.lift_force = 1.0; await st.move(Vector3(-1.45, 1.52, 0.62), Vector3(-2.62, 1.30, 0.80), 1.3); await st.wait(1.4); p.release(); p.look_at_point(Vector3(-1.6, 1.55, 0.72)); p.express("wide", 0.8); await st.wait(0.5); st.mark("peak"); await st.move(Vector3(-1.98, 1.54, 0.74), Vector3(-2.62, 1.44, 0.80), 1.3); await st.wait(1.1)

## Everything that moves stops, one thing after another.
func longestshift() -> void:
	_drop(st); _no_torch(st); st.hide_hands = true; var mug := st.pos("at_p_mug") + Vector3(0, 0.10, 0); var clk := st.pos("clock"); st.light(0, Color(1.0, 0.86, 0.62), 1.0, Vector3(-0.7, 1.9, -0.7)); st.D.item("mug_tea", st.pos("at_p_mug"), 0.6); var pl := Place.new(st.D); var hand := st.room.home("clock_s"); var sec := [41.0, 1.0]; var n := [0.0]
	pl.steam(mug, 1.8); var steam: GPUParticles3D = st.D.find_children("*", "GPUParticles3D", true, false)[-1]
	st.every(func(_t: float, d: float) -> void:
		n[0] += d * sec[1]
		if n[0] >= 1.0: n[0] = 0.0; sec[0] += 1.0
		st.room.n.clock_s.transform = hand * Transform3D(Basis(Vector3.BACK, -sec[0] / 60.0 * TAU), Vector3.ZERO))
	st.undo.append(func() -> void: st.room.n.clock_s.transform = hand)
	# the fan on the shelf: a disc of blurred blades in front of the still ones
	var sh: Shader = load("res://shaders/scene_longestshift.gdshader")
	var fm := ShaderMaterial.new(); fm.shader = sh; var fan := _quad(st, fm, Vector2(0.236, 0.236), Vector3.ZERO); fan.transform = Transform3D(Basis(Vector3.UP, 0.35), Vector3(-1.455, 1.9115, -1.735)) * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.205, -0.015)) * Transform3D(Basis(), Vector3(0, 0, 0.046)); var f := [22.0, 0.0]
	st.every(func(_t: float, d: float) -> void: f[1] += f[0] * d; fm.set_shader_parameter("ph", f[1]); fm.set_shader_parameter("blur", smoothstep(5.0, 15.0, f[0])))
	var eye := Vector3(-0.98, 1.58, -0.52); var aim := Vector3(-1.32, 1.62, -1.80); await st.move(eye, aim, 0.95); st.mark("reveal")
	await st.tw(0.75, func(k: float) -> void: f[0] = 22.0 * (1.0 - k)); st.tw(0.4, func(k: float) -> void: fm.set_shader_parameter("vis", 1.0 - k)); await st.wait(1.4)
	await st.tw(0.6, func(k: float) -> void: steam.speed_scale = 1.0 - k); await st.wait(1.45); st.tw(0.25, func(k: float) -> void: st.room.light_fx[0].light_energy = 1.0 - 0.35 * k; st.room.dim = 1.0 - 0.3 * k); sec[1] = 0.6; await st.wait(1.8); sec[1] = 0.0; st.mark("key"); await st.wait(0.9)
	# the joint over the door drips. Then that stops as well, where it is
	var w := Mats.flat(Color(0.86, 0.95, 1.0, 0.16), 0.02); w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; w.metallic_specular = 1.0; w.rim_enabled = true; w.rim = 0.8; w.rim_tint = 0.0; w.refraction_enabled = true; w.refraction_scale = -0.22; var drop := st.D.node(); st.D.ball(w, 0.0125, Vector3.ZERO, Vector3(1, 1.10, 1), drop); st.D.ball(Chamber.glows(Color.WHITE, 2.5), 0.0016, Vector3(-0.004, 0.0045, -0.0092), Vector3.ONE, drop); drop.visible = false; var pipe := Vector3(0.70, 2.395, 1.79)
	st.light(1, Color(1.0, 0.92, 0.80), 0.9, Vector3(0.2, 2.1, 1.0)); st.move(Vector3(0.30, 1.62, 0.75), pipe - Vector3(0, 0.35, 0), 1.5); await st.wait(1.1)
	drop.visible = true; await st.tw(0.62, func(k: float) -> void: var h := k * 0.62; drop.position = pipe - Vector3(0, minf(4.9 * h * h * 1.25, 2.38), 0), Stage.LIN); drop.visible = false; await st.wait(0.45)
	drop.visible = true; st.tw(1.5, func(k: float) -> void: drop.scale = Vector3.ONE * lerpf(0.4, 1.0, minf(1.0, k * 3.0)); drop.position = pipe - Vector3(0, 0.075 * smoothstep(0.30, 1.0, k), 0), Stage.LIN) # the next one lets go, and does not arrive
	var m := st.room.motes; if m: m.speed_scale = 0.0; st.undo.append(func() -> void: m.speed_scale = 1.0)
	var hang := pipe - Vector3(0, 0.075, 0); _zoom(st, -34.0, 1.8); var dof := _focus(st, 1.6, 0.9, 0.0, 0.08); st.tw(1.8, func(k: float) -> void: dof.dof_blur_far_distance = lerpf(1.6, 0.47, k)); await st.move(hang + Vector3(-0.15, -0.075, -0.37), hang + Vector3(0, 0.022, 0), 1.9); st.mark("peak"); await st.wait(2.0)
