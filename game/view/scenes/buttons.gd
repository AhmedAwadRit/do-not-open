extends RefCounted
## The Buttons: the red one, the seven small ones and what they set off. They play at the desk, close to it.
## The helpers with s: Stage in front are shared with machines.gd and console.gd.
var st: Stage
const TILT := 0.2967 ## how the desk top leans: 17 degrees
const UPN := Vector3(0, 0.956, 0.292) ## straight out of the desk top
const BTN := Vector3(-0.17, 0.955, -1.407)
const COUNT := Vector3(-0.17, 0.872, -1.231)

# ------------------------------------------------------------------ helpers
## Turns the wrists of somebody before their arms go where hand_to() wants them: where the fingers point, where the back of the hand looks (both in the world), how much of it
class Wrist extends SkeletonModifier3D:
	var who: Person
	var want := {} ## "l" or "r" -> [fingers, back, 0..1]
	func _process_modification() -> void:
		var s := get_skeleton(); if who == null or who.bones == null: return
		var gi := s.global_transform.basis.orthonormalized().inverse()
		for h: String in want:
			var q: Array = want[h]; var i := s.find_bone("hand_" + h); var g := who.bones.grip(h).basis; var to := Hands.lay(who.bones.palm[h][0], g.y, gi * (q[0] as Vector3), gi * (q[1] as Vector3))
			who.bones.world_turn(i, Basis(Quaternion(s.get_bone_global_pose(i).basis.orthonormalized()).slerp(Quaternion(to.orthonormalized()), clampf(q[2], 0.0, 1.0))))
static func _wrists(p: Person) -> Wrist: var w := Wrist.new(); w.who = p; p.sk.add_child(w); p.sk.move_child(w, p.bones.get_index()); return w
## Turns single bones a little further than the clip does, about the axes of the figure (x = its left, z = ahead)
class Bend extends SkeletonModifier3D:
	var by := {} ## name of the bone -> Vector3 of angles
	func _process_modification() -> void:
		var s := get_skeleton()
		for n: String in by:
			var i := s.find_bone(n); if i < 0: continue
			var g := s.get_bone_global_pose(i); s.set_bone_global_pose(i, Transform3D(Basis.from_euler(by[n]) * g.basis, g.origin))
static func _bend(p: Person) -> Bend: var b := Bend.new(); p.sk.add_child(b); return b
static func _w(at: Vector3, fingers: Vector3, back: Vector3) -> Transform3D: return Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, fingers, back), at)
## Where the wrist has to be so that a fingertip (1 thumb ... 5 little finger) touches `at`
static func _tip(a: Arm, pose: PackedFloat32Array, f: int, at: Vector3, fingers: Vector3, back: Vector3) -> Transform3D:
	var b := Hands.lay(Vector3.FORWARD, Vector3.UP, fingers, back); return Transform3D(b, at - b * a.pad(f, pose).origin)
static func _mix(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array: return Hands.mix_pose(a, b, clampf(k, 0.0, 1.0))
## Your own arm, standing in the world and throwing a shadow
static func _arm(s: Stage, left := false, cuff := Color.WHITE) -> Arm:
	var a := Arm.new(); s.D.add_child(a); a.build(left)
	if cuff != Color.WHITE: a.cloth.set_shader_parameter("tint", cuff)
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return a
## Moves a number of a dictionary, so that one every() can put everything where it belongs
static func _to(s: Stage, q: Dictionary, key: String, to: float, dur: float, e := Stage.IO) -> Signal: var a: float = q[key]; return s.tw(dur, func(k: float) -> void: q[key] = a + (to - a) * k, e)
## Nothing in the hands. What was held comes back at the end.
static func _drop(s: Stage) -> void:
	if not (s.g.state.alarm or s.room.alarm_force): s.room.light_beacon.light_energy = 0.0
	var was = s.g.state.held; s.g.state.held = null; s.undo.append(func() -> void: s.g.state.held = was)
## Changes something in the state of the night until the scene is over
static func _state(s: Stage, key: String, v: Variant) -> void:
	var was = s.g.state[key]; s.g.state[key] = v; s.undo.append(func() -> void: s.g.state[key] = was)
static func _power(s: Stage, key: String, on: bool) -> void:
	var was: bool = s.g.state.power[key]; s.g.state.power[key] = on; s.undo.append(func() -> void: s.g.state.power[key] = was)
## What the red figures say
static func _count(s: Stage, t: String) -> void:
	if not s.room.has_meta("count_was"): s.room.set_meta("count_was", 1); s.undo.append(func() -> void: s.room.count_text = ""; s.room.remove_meta("count_was"))
	s.room.count_text = t
static func _lift(s: Stage, open: float, t := "") -> void:
	if not s.room.has_meta("lift_was"): s.room.set_meta("lift_was", 1); s.undo.append(func() -> void: s.room.lift_force = -1.0; s.room.lift_text = ""; s.room.remove_meta("lift_was"))
	s.room.lift_force = open
	if t: s.room.lift_text = t
## A part of the room that is put in its place every frame: move its home, and it comes back at the end
static func _home(s: Stage, n: String) -> Transform3D:
	var o: Node3D = s.room.n[n]; var h: Transform3D = o.get_meta("home"); s.undo.append(func() -> void: o.set_meta("home", h)); return h
static func _hide(s: Stage, n: String) -> void: var o: Node3D = s.room.n[n]; o.visible = false; s.undo.append(func() -> void: o.visible = true)
static func _torch(s: Stage, on: bool) -> void: _state(s, "flash", on)
static func _snd(s: Stage, n: String, db := 0.0, pitch := 1.0, at := Vector3(-0.17, 0.96, -1.4)) -> void: s.snd.one(n, db, pitch, at)
## An empty place far away from the room, to be built with the tools of view/sets/place.gd
static func _empty(s: Stage, at := Stage.FAR) -> Place:
	var c := Chamber.new(); s.add_child(c); c.room = s.room; c.position = at; s.room.visible = false; s.hide_hands = true; s.undo.append(func() -> void: c.queue_free()); s.ticks.append(func(_t: float, d: float) -> void: c.update(d)); return Place.new(c)
## A picture of something in the world, for screens and glass
static func _view(s: Stage, size: Vector2i, xf: Transform3D, fov := 50.0, amb := 0.3, bg := Color.BLACK, mask := 1 | Chamber.OWN) -> SubViewport:
	var v := SubViewport.new(); v.size = size; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Chamber.msaa; s.D.add_child(v); var c := Camera3D.new(); v.add_child(c); c.name = "Cam"; c.fov = fov; c.near = 0.02; c.cull_mask = mask; c.global_transform = xf; c.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = bg; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = amb; c.environment = e; return v
static func _quad(s: Stage, m: Material, size: Vector2, at: Vector3, rot := Vector3.ZERO, into: Node3D = null) -> MeshInstance3D: var q := QuadMesh.new(); q.size = size; var o := s.D._mesh(q, m, at, rot, into); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return o
static func _glass(v: SubViewport, tone := Color.WHITE) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = v.get_texture(); m.albedo_color = tone; return m
## An opening through which another place is seen with the right perspective. at/yaw: middle of the opening, where it looks. far: the same opening in the other place.
static func _through(s: Stage, at: Vector3, yaw: float, size: Vector2, far: Transform3D, amb := 0.25, bg := Color.BLACK, tone := 1.7, px := 420.0) -> SubViewport:
	var v := _view(s, Vector2i(int(size.x * px), int(size.y * px)), far, 60.0, amb, bg); _quad(s, _glass(v, Color(tone, tone, tone)), size, at, Vector3(0, yaw, 0)); var c: Camera3D = v.get_node("Cam"); var here := Transform3D(Basis(Vector3.UP, yaw), at)
	s.every(func(_t: float, _d: float) -> void: var e := here.affine_inverse() * s.base.origin; e.z = maxf(e.z, 0.05); c.global_transform = far * Transform3D(Basis(), e); c.set_frustum(size.y, Vector2(-e.x, -e.y), e.z, 60.0))
	return v
## Sharp at one distance only
static func _focus(s: Stage, d: float, far := 0.5, near := 0.05, amount := 0.12) -> CameraAttributesPractical:
	var a: CameraAttributesPractical = s.you.cam.attributes if s.you.cam.attributes is CameraAttributesPractical and s.you.cam.attributes.has_meta("scene") else null
	if a == null: var was := s.you.cam.attributes; a = CameraAttributesPractical.new(); a.set_meta("scene", true); s.you.cam.attributes = a; s.undo.append(func() -> void: s.you.cam.attributes = was)
	a.dof_blur_far_enabled = true; a.dof_blur_far_distance = d + 0.02; a.dof_blur_far_transition = far; a.dof_blur_near_enabled = near > 0.0; a.dof_blur_near_distance = maxf(0.01, d - 0.04); a.dof_blur_near_transition = near; a.dof_blur_amount = amount; return a
## Things that fall, bounce and lie still. each: {o node, v velocity, r radius, after, on (called at the first touch)}
static func _falling(s: Stage, things: Array, floor_y := 0.0) -> void:
	s.every(func(_t: float, d: float) -> void:
		for q: Dictionary in things:
			if q.after > 0.0: q.after -= d; continue
			var o: Node3D = q.o
			if q.get("lies", false): continue
			q.v.y -= 9.0 * d; o.position += q.v * d; o.rotation += Vector3(q.v.z, 1.0, -q.v.x) * d * 5.0
			if o.position.y < floor_y + q.r:
				o.position.y = floor_y + q.r
				if q.v.y < -0.5:
					q.v = Vector3(q.v.x * 0.7, -q.v.y * 0.32, q.v.z * 0.7)
					if q.has("on"): (q.on as Callable).call(o.position, q.v.y)
				else:
					q.v = Vector3(q.v.x, 0.0, q.v.z) * exp(-d * 2.6); o.rotation = Vector3(lerp_angle(o.rotation.x, 0.0, minf(1.0, d * 12.0)), o.rotation.y, lerp_angle(o.rotation.z, 0.0, minf(1.0, d * 12.0)))
					if q.v.length() < 0.02 and absf(o.rotation.x) < 0.02 and absf(o.rotation.z) < 0.02: q.lies = true)
## A bent sheet, for visors and lamp shades: part of a cylinder, open towards -z
static func _arc(r: float, h: float, half: float, steps := 18) -> ArrayMesh:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in steps:
		var a := lerpf(-half, half, float(i) / steps); var b := lerpf(-half, half, (i + 1.0) / steps); var p := [Vector3(sin(a), 0, cos(a)), Vector3(sin(b), 0, cos(b))]
		for c: Array in [[0, -1.0], [1, -1.0], [1, 1.0], [0, -1.0], [1, 1.0], [0, 1.0]]: var n: Vector3 = p[c[0]]; t.set_normal(n); t.add_vertex(n * r + Vector3(0, c[1] * h * 0.5, 0))
	return t.commit()
## A small brass plate with words
static func _plate(s: Stage, text: String, size: Vector2, h: float, into: Node3D = null) -> Node3D:
	var o := s.D.node()
	if into: o.reparent(into, false)
	s.D.box(Mats.flat(Color(0.86, 0.66, 0.28), 0.42, 0.45), Vector3(size.x, size.y, 0.005), Vector3.ZERO, Vector3.ZERO, o); for x in [-1, 1]: s.D.ball(Mats.flat(Color(0.50, 0.36, 0.12), 0.3, 1.0), 0.0035, Vector3(x * (size.x * 0.5 - 0.009), 0, 0.003), Vector3(1, 1, 0.5), o)
	s.D.write(text, Vector3(0, 0, 0.0032), h, Color(0.012, 0.008, 0.003), 0, 1.0, o, "gothicb"); return o

# ------------------------------------------------------------------ the endings
## The red button was the lid of a small lift. Two egg cups and a spoon, still turning.
func softboiled() -> void:
	_drop(st); st.hide_hands = true; _state(st, "cover", true); _count(st, "003"); var q := {up = 0.0, spin = 0.0, spoon = 0.0}
	var hb := _home(st, "redbutton"); var hc := _home(st, "redcover"); var steel := Mats.flat(Color(0.34, 0.40, 0.42), 0.42, 0.7); var white := Mats.flat(Color(0.90, 0.88, 0.82), 0.22); var brass := Mats.flat(Color(0.74, 0.54, 0.20), 0.25, 1.0)
	st.D.box(Mats.flat(Color(0.006, 0.006, 0.007), 1.0), Vector3(0.150, 0.004, 0.150), BTN - UPN * 0.012, Vector3(TILT, 0, 0))
	var S := st.D.node(BTN); var lid := st.D.box(steel, Vector3(0.164, 0.012, 0.164), Vector3.ZERO, Vector3(TILT, 0, 0), S); lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var rb: Node3D = st.room.n.redbutton
	for mi: MeshInstance3D in rb.find_children("*", "MeshInstance3D", true, false) + ([rb] if rb is MeshInstance3D else []): var cs := mi.cast_shadow; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.undo.append(func() -> void: mi.cast_shadow = cs)
	for p: Vector2 in [Vector2(-0.066, -0.066), Vector2(0.066, -0.066), Vector2(-0.066, 0.060)]: st.D.cyl(brass, 0.0036, 0.150, Vector3(p.x, -0.075 - p.y * 0.29, p.y), Vector3.ZERO, -1, S)
	var low := st.D.node(); low.reparent(S, false); low.position = Vector3(0, -0.138, 0); st.D.cyl(steel, 0.076, 0.012, Vector3(0, -0.010, 0), Vector3.ZERO, -1, low); var table := st.D.node(); table.reparent(low, false); st.D.cyl(white, 0.064, 0.008, Vector3.ZERO, Vector3.ZERO, 0.066, table); st.D.cyl(brass, 0.067, 0.003, Vector3(0, -0.003, 0), Vector3.ZERO, -1, table)
	for x: float in [-0.028, 0.028]:
		st.D.cyl(white, 0.0165, 0.004, Vector3(x, 0.006, -0.012), Vector3.ZERO, 0.014, table); st.D.cyl(white, 0.0065, 0.012, Vector3(x, 0.013, -0.012), Vector3.ZERO, 0.008, table); st.D.cyl(white, 0.010, 0.022, Vector3(x, 0.029, -0.012), Vector3.ZERO, 0.0205, table)
		st.D.cyl(Mats.flat(Color(0.12, 0.25, 0.55), 0.3), 0.0207, 0.0025, Vector3(x, 0.0385, -0.012), Vector3.ZERO, -1, table); st.D.ball(Mats.flat(Color(0.83, 0.62, 0.44) if x < 0.0 else Color(0.88, 0.72, 0.56), 0.5), 0.0192, Vector3(x, 0.046, -0.012), Vector3(1, 1.28, 1), table)
	var sp := st.D.node(); sp.reparent(table, false); sp.position = Vector3(0.0, 0.0065, 0.030); var silver := Mats.flat(Color(0.80, 0.80, 0.78), 0.18, 1.0); st.D.ball(silver, 0.010, Vector3(-0.030, 0.001, 0), Vector3(1.35, 0.28, 0.9), sp); st.D.cyl(silver, 0.0017, 0.050, Vector3(0.005, 0.0015, 0), Vector3(0, 0, PI / 2), 0.0026, sp)
	var glow := st.D.lamp(Color(1.0, 0.74, 0.42), 0.0, BTN, 0.55); glow.light_specular = 0.1; st.light(1, Color(1.0, 0.88, 0.70), 0.55, Vector3(0.35, 1.75, -0.75)); var put := func() -> void:
		var up: float = q.up; S.position = BTN + Vector3(0, up, 0) - UPN * 0.007; st.room.n.redbutton.set_meta("home", hb.translated(Vector3(0, up, 0))); st.room.n.redcover.set_meta("home", hc.translated(Vector3(0, up, 0))); glow.position = S.position + Vector3(0, -0.028, 0.02); glow.light_energy = 0.10 * smoothstep(0.02, 0.12, up)
	st.every(func(_t: float, d: float) -> void: put.call(); table.rotation.y += q.spin * d; q.spoon = maxf(0.0, q.spoon - d * 0.55); sp.rotation = Vector3(0.10 * q.spoon * sin(st.T * 23.0), 0.5 + 1.4 * q.spoon * q.spoon, 0.05 * q.spoon * cos(st.T * 19.0)))
	st.later(0.35, func() -> void: _count(st, "002"); _snd(st, "tock0", -2)); st.later(0.95, func() -> void: _count(st, "001"); _snd(st, "tock0", 0)); await st.move(Vector3(0.10, 1.20, -0.86), Vector3(-0.17, 0.90, -1.33), 1.0)
	await st.wait(0.40); st.mark("reveal"); await st.wait(0.40); _snd(st, "contactor", -3); _snd(st, "hoist", -8, 1.5); q.spin = 3.4; _to(st, q, "up", 0.178, 2.3); st.move(Vector3(0.06, 1.150, -1.035), Vector3(-0.155, 1.030, -1.41), 2.9)
	await st.wait(1.85); st.mark("key"); q.spoon = 1.0; await st.wait(0.5); _count(st, "000"); q.spoon = 1.15; _to(st, q, "spin", 0.0, 1.7, Stage.OUT); await st.wait(1.1); st.mark("peak"); await st.wait(1.5); st.mark("resolve"); await st.wait(1.1)

## The whole unit in the lift. Visors go up, one by one. The candle on the cake is a fuse.
func showingoff() -> void:
	_drop(st); st.hide_hands = true; _count(st, "003"); var green := Mats.flat(Color(0.17, 0.21, 0.11), 0.75); var dark := Mats.flat(Color(0.08, 0.10, 0.06), 0.8); var vis := Mats.flat(Color(0.05, 0.08, 0.09, 0.72), 0.06); vis.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vis.cull_mode = BaseMaterial3D.CULL_DISABLED; vis.metallic_specular = 0.9
	var ps: Array[Person] = []; var hinges: Array[Node3D] = []
	for i in 4:
		var p := st.D.person({"head": "cfag"[i], "wear": "tunic", "suit": "#4a5632", "legs": "#3e4829", "size": 1.0 + 0.02 * (i % 3)}, [Vector3(-2.52, 0, 0.80), Vector3(-2.78, 0, 0.42), Vector3(-2.80, 0, 1.20), Vector3(-3.18, 0, 0.84)][i], PI / 2, "", 1.0, 2); st.heard(p); ps.append(p)
		var o := st.D.node(); var dome := SphereMesh.new(); dome.radius = 0.138; dome.height = 0.138; dome.is_hemisphere = true; st.D._mesh(dome, green, Vector3.ZERO, Vector3.ZERO, o).scale = Vector3(0.93, 1.0, 1.10); st.D._mesh(_arc(0.139, 0.16, 1.55), green, Vector3(0, -0.075, -0.004), Vector3(0, PI, 0), o).scale = Vector3(0.93, 1, 1.08)
		var hinge := Node3D.new(); o.add_child(hinge); hinge.position = Vector3(0, -0.01, 0); st.D._mesh(_arc(0.150, 0.165, 1.35), vis, Vector3(0, -0.078, 0.006), Vector3.ZERO, hinge); st.D._mesh(_arc(0.152, 0.016, 1.45), dark, Vector3(0, 0.006, 0.006), Vector3.ZERO, hinge); hinges.append(hinge); p.put_on(o, 0.118)
		var ring := TorusMesh.new(); ring.inner_radius = 0.085; ring.outer_radius = 0.165; ring.rings = 28; ring.ring_segments = 10; var collar := st.D.node(); collar.reparent(p, false); collar.position = Vector3(0, 1.485, -0.005); st.D._mesh(ring, green, Vector3.ZERO, Vector3(0.18, 0, 0), collar).scale = Vector3(1.05, 0.9, 1.0); p.pin_to(collar, "spine_03")
	var boss := ps[0]; boss.pose("carry"); var cake := st.D.node(); st.D.prop("cake", Vector3.ZERO, 0, 0.92, cake); st.D.cyl(Mats.flat(Color(0.85, 0.85, 0.82), 0.3), 0.215, 0.012, Vector3(0, -0.004, 0), Vector3.ZERO, 0.225, cake)
	var word := st.D.write("SORRY", Vector3(0, 0.176, 0.030), 0.058, Color(0.75, 0.02, 0.03), 0, 1.0, cake, "swash"); word.rotation = Vector3(-PI / 2, 0, 0)
	var fuse := {left = 1.0}; var stick := st.D.cyl(Mats.flat(Color(0.12, 0.10, 0.08), 0.9), 0.0035, 0.10, Vector3.ZERO, Vector3.ZERO, -1, cake); var spark := st.D.ball(Chamber.glows(Color(1.0, 0.72, 0.30), 9.0), 0.007, Vector3.ZERO, Vector3.ONE, cake); var sl := st.D.lamp(Color(1.0, 0.70, 0.35), 0.0, Vector3.ZERO, 1.4)
	st.every(func(t: float, d: float) -> void:
		var P := boss.global_transform; cake.global_transform = P * Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 1.00 + 0.004 * sin(t * 2.0), 0.43)); boss.hand_to("l", cake.global_transform * Vector3(0.205, -0.012, -0.05)); boss.hand_to("r", cake.global_transform * Vector3(-0.205, -0.012, -0.05))
		var h := 0.02 + 0.09 * float(fuse.left); stick.scale.y = h / 0.10; stick.position = Vector3(0, 0.170 + h * 0.5, -0.105); spark.position = Vector3(0, 0.170 + h, -0.105); var lit: bool = fuse.left > 0.01; spark.visible = lit; spark.scale = Vector3.ONE * (0.7 + 0.6 * absf(sin(t * 37.0))); sl.position = cake.global_transform * (spark.position + Vector3(0, 0.03, 0)); sl.light_energy = (0.35 + 0.15 * sin(t * 43.0)) if lit else 0.0)
	st.light(0, Color(1.0, 0.90, 0.74), 0.0, Vector3(-0.6, 2.25, 0.6)); st.light(1, Color(1.0, 0.92, 0.80), 0.0, Vector3(-2.75, 2.05, 0.8))
	await st.move(Vector3(-0.10, 1.26, -0.86), COUNT, 0.8); _count(st, "002"); _snd(st, "tock0"); await st.wait(0.45); st.sfx("ding"); await st.wait(0.25); _lift(st, 1.0); st.tw(1.0, func(k: float) -> void: st.room.light_fx[0].light_energy = 1.6 * k; st.room.light_fx[1].light_energy = 1.1 * k); await st.move(Vector3(0.10, 1.58, 0.10), Vector3(-2.4, 1.30, 0.80), 1.1); st.mark("reveal"); st.tw(1.0, func(k: float) -> void: st.fov = -34.0 * k); await st.wait(0.1)
	st.mark("key"); st.move(Vector3(0.10, 1.58, 0.10), Vector3(-2.4, 1.50, 0.80), 0.9); st.later(1.75, func() -> void: st.tw(1.3, func(k: float) -> void: st.fov = -34.0 * (1.0 - k)); boss.walk_to(Vector3(-0.72, 0, 0.42), 1.0, 1.95, "", 2.3))
	var open_ := func(i: int, dur: float) -> void: var h := hinges[i]; st.tw(dur, func(k: float) -> void: h.rotation.x = -1.25 * k, Stage.OUT); ps[i].look_at_point(Vector3(0.10, 1.58, 0.10)); ps[i].express("sad", 0.5)
	for q: Array in [[1, 0.60], [2, 0.50], [3, 0.50], [0, 0.36]]: open_.call(q[0], 0.28); await st.wait(q[1])
	st.tw(0.16, func(k: float) -> void: hinges[2].rotation.x = -1.25 * (1.0 - k), Stage.IN); await st.wait(0.44); open_.call(2, 0.24); await st.wait(0.15); for i: int in [1, 2]: ps[i].walk_to(ps[i].position + Vector3(0.30, 0, 0.12 if i == 1 else -0.12), 0.7, PI / 2)
	await st.wait(0.35); st.move(Vector3(0.20, 1.66, 0.30), Vector3(-0.60, 1.27, 0.42), 1.5); await st.wait(1.3); boss.express("smile", 0.5); st.mark("peak"); _to(st, fuse, "left", 0.0, 1.1, Stage.LIN)
	await st.wait(1.2); _snd(st, "hush", -8, 1.6, Vector3(-0.4, 1.2, 0.3)); await st.wait(0.25); st.mark("resolve"); await st.wait(1.1)

## The number stands still, and so does everybody who comes to see it.
func paused() -> void:
	_drop(st); _torch(st, false); st.hide_hands = true; _state(st, "screen", false); _power(st, "console", true); _state(st, "fuse_open", true); _count(st, "031"); st.sfx("breaker"); st.dim(0.0, 0.10); st.snd.hush(3.0)
	st.light(0, Color(1.0, 0.18, 0.08), 0.35, COUNT + Vector3(0, 0.12, 0.10)); await st.move(Vector3(-0.42, 1.42, -0.42), COUNT, 1.1); st.mark("reveal"); await st.wait(1.0)
	var brass := Mats.flat(Color(0.74, 0.54, 0.20), 0.22, 1.0); var glass := Mats.flat(Color(0.75, 0.85, 0.85, 0.10), 0.03); glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; glass.metallic_specular = 0.8; var case := st.D.node(COUNT + UPN * 0.052); case.rotation.x = TILT; st.D.box(glass, Vector3(0.215, 0.100, 0.125), Vector3.ZERO, Vector3.ZERO, case)
	for x: float in [-0.1075, 0.1075]: for z: float in [-0.0625, 0.0625]: st.D.box(brass, Vector3(0.005, 0.100, 0.005), Vector3(x, 0, z), Vector3.ZERO, case)
	for y: float in [-0.050, 0.050]:
		for z: float in [-0.0625, 0.0625]: st.D.box(brass, Vector3(0.220, 0.005, 0.005), Vector3(0, y, z), Vector3.ZERO, case)
		for x: float in [-0.1075, 0.1075]: st.D.box(brass, Vector3(0.005, 0.005, 0.130), Vector3(x, y, 0), Vector3.ZERO, case)
	var pts := [Vector3(-1.10, 0, -0.42), Vector3(-0.05, 0, -0.36), Vector3(1.00, 0, -0.46)]; for p: Vector3 in pts: st.D.prop("stanchion", p); var chair: Vector2 = st.room.k.chair; st.room.k.chair = Vector2(1.10, -0.10); st.undo.append(func() -> void: st.room.k.chair = chair)
	for i in 2: for j in 21: var k := j / 20.0; st.D.ball(Mats.flat(Color(0.34, 0.02, 0.05), 0.95), 0.017, (pts[i] as Vector3).lerp(pts[i + 1], k) + Vector3(0, 0.86 - 0.20 * sin(k * PI), 0), Vector3(1.9, 1, 1))
	st.note("PLEASE DO NOT\nTOUCH THE NUMBER", 0.34, 0.17, Vector3(0.44, 0.96, -0.60), 0.25, 0.036, Color(0.03, 0.03, 0.035), Color(0.92, 0.82, 0.55), "archivo", -0.35); st.D.cyl(brass, 0.010, 0.92, Vector3(0.44, 0.46, -0.62)); st.D.cyl(brass, 0.10, 0.016, Vector3(0.44, 0.008, -0.62))
	var kids: Array[Person] = []; for i in 4: var p := st.D.person("child_%d" % (i + 1), Vector3(-0.95 + i * 0.50, 0, 0.12 + 0.10 * (i % 2)), PI + 0.25 - i * 0.16, "", 1.0, 2); st.hat(p, Color(1.0, 0.76, 0.05)); p.look_at_point(COUNT); kids.append(p)
	var g := st.D.person("guard_1974", Vector3(-1.78, 0, -0.55), PI / 2 - 0.15, "hands_behind", 1.0, 2); g.look_at_point(Vector3(-0.3, 1.0, 0.1)); var teacher := st.D.person("cleaner", Vector3(1.12, 0, 0.12), -PI / 2 - 0.30, "", 1.0, 2); teacher.look_at_point(Vector3(-0.2, 0.9, 0.1))
	st.cut(Vector3(0.30, 1.52, 1.72), Vector3(-0.32, 0.80, -0.75)); st.fov = -4.0; st.light(0, Color(1.0, 0.90, 0.70), 0.0, Vector3(-0.17, 2.25, -0.55)); st.light(1, Color(1.0, 0.92, 0.80), 0.0, Vector3(0.6, 2.3, 0.9)); _snd(st, "switch", 0, 0.9, Vector3(0, 2.2, 0)); st.later(0.22, func() -> void: st.mark("key")); st.dim(0.9, 0.12); st.tw(0.18, func(k: float) -> void: st.room.light_fx[0].light_energy = 1.25 * k; st.room.light_fx[1].light_energy = 0.45 * k)
	st.move(Vector3(0.18, 1.44, 1.45), Vector3(-0.34, 0.80, -0.75), 3.2, Stage.LIN); await st.wait(1.7); kids[2].act("point"); await st.wait(0.75); teacher.act("hush"); await st.wait(0.45); kids[0].look_at_point(teacher.bone_at("head")); kids[1].look_at_point(teacher.bone_at("head")); await st.wait(0.8)
	for p in kids: p.look_at_point(COUNT)
	st.tw(2.4, func(k: float) -> void: st.fov = -8.0 - 12.0 * k); await st.move(COUNT + Vector3(0.035, 0.500, 0.200), COUNT + Vector3(0.004, 0.0, 0.004), 2.4); st.mark("peak"); await st.wait(0.6); st.mark("resolve"); await st.wait(1.0)

## Seen through the closing doors: 31. At the top somebody in new shoes is waiting to come in.
func notmyproblem() -> void:
	_drop(st); st.hide_hands = true; st.room.alarm_force = true; st.undo.append(func() -> void: st.room.alarm_force = false; st.room.light_beacon.light_energy = 0.0); var n := {v = 33.95, last = 34, db = 0.0, go = true}
	st.every(func(_t: float, d: float) -> void:
		n.v -= d
		if ceili(n.v) != n.last: n.last = ceili(n.v); _snd(st, "tock%d" % (n.last % 2), n.db)
		if n.go: _count(st, "%03d" % maxi(31, ceili(n.v))))
	for z: float in [0.09, 1.51]: st.D.box(Mats.flat(Color(0.006, 0.006, 0.008), 1.0), Vector3(0.012, 2.4, 0.40), Vector3(-2.198, 1.2, z)) # between the car and the wall it is dark: no room and no hall beside the doors
	st.light(2, Color(1.0, 0.90, 0.74), 0.7, Vector3(-0.6, 2.2, -0.3)); await st.move(Vector3(-0.42, 1.50, -0.62), COUNT, 0.9); _lift(st, 1.0); st.sfx("ding"); await st.wait(0.45)
	await st.move(Vector3(-1.45, 1.60, 0.62), Vector3(-3.2, 1.45, 0.84), 1.0, Stage.IN); await st.move(Vector3(-2.72, 1.58, 0.92), Vector3(-4.0, 1.5, 0.90), 0.8, Stage.LIN); st.tw(1.0, func(k: float) -> void: st.fov = -47.0 * k); await st.move(Vector3(-2.95, 1.52, 1.20), COUNT + Vector3(-0.16, 0.06, 0), 1.0, Stage.OUT)
	st.mark("reveal"); await st.wait(0.35); _lift(st, 0.0); _snd(st, "ding", -4, 0.9, Vector3(-2.3, 2.0, 0.8)); await st.wait(0.30); st.mark("key"); n.db = -80.0; await st.wait(0.82); n.go = false; st.bob = 0.8; st.shake = 0.15; st.tw(1.4, func(k: float) -> void: st.fov = -47.0 + 47.0 * k); st.move(Vector3(-2.96, 1.56, 0.70), Vector3(-1.0, 1.45, 0.84), 1.4)
	var starter := _lobby(); var shut := st.D.box(Mats.flat(Color(0.006, 0.006, 0.008), 1.0), Vector3(0.006, 2.4, 1.10), Vector3(-2.190, 1.2, 0.8)); var glow := Chamber.glows(Color(1.0, 0.86, 0.62), 2.5); var floors := []; for i in 2: floors.append(st.D.box(glow, Vector3(0.002, 0.34, 0.9), Vector3(-2.196, 0, 0.8)))
	var car := st.D.lamp(Color(0.88, 0.94, 1.0), 0.0, Vector3(-2.95, 1.98, 0.80), 3.4); st.tw(0.5, func(k: float) -> void: car.light_energy = 0.8 * k); st.every(func(_t: float, _d: float) -> void: for i in 2: floors[i].position.y = 2.3 - fposmod(st.T * 4.6 + 1.15 * i, 2.3))
	for x: String in ["B-9", "B-7", "B-5", "B-3", "B-1", "G"]: _lift(st, 0.0, x); await st.wait(0.24)
	st.room.alarm_force = false; st.room.light_beacon.light_energy = 0.0; st.bob = 0.0; st.sfx("ding"); shut.visible = false; for v: Node3D in floors: v.visible = false
	st.tw(0.6, func(k: float) -> void: car.light_energy = 0.8 * (1.0 - k)); _lift(st, 1.0); await st.wait(1.0); st.mark("peak"); starter.express("smile", 0.5); await st.wait(0.7)
	# at the height of the shoes: theirs in, yours out
	var me := st.D.person("guard", Vector3(-3.05, 0, 0.56), PI / 2, "", 1.0, 2); st.heard(me); st.heard(starter); starter.look_at_point(Vector3(-3.6, 1.5, 1.0)); starter.walk_to(Vector3(-2.62, 0, 1.06), 0.62, -PI / 2, "", 2.4); me.walk_to(Vector3(-1.72, 0, 0.56), 0.62, PI / 2, "", 2.4)
	st.fov = -30.0; st.cut(Vector3(-0.72, 0.26, 0.86), Vector3(-2.40, 0.24, 0.82)); await st.move(Vector3(-0.78, 0.24, 0.84), Vector3(-2.40, 0.23, 0.82), 1.7, Stage.LIN); st.mark("resolve"); await st.wait(1.0)
## The entrance hall in front of the lift, in the morning. Everything of the guard room but the wall with the lift is put away. Returns who stands there.
func _lobby() -> Person:
	for x in st.room.get_children():
		if x is Node3D and x.visible and not x is Light3D and x.name != "A_west": x.visible = false; st.undo.append(func() -> void: x.visible = true)
	var c := Chamber.new(); st.add_child(c); c.room = st.room; c.transform = Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-2.17, 0, 0.80)); st.undo.append(func() -> void: c.queue_free()); st.ticks.append(func(_t: float, d: float) -> void: c.update(d)); var p := Place.new(c); var wd := Place.surf("wood", Color("#6b4a2c"), {gloss = 0.25})
	p.room({w = 5.0, h = 2.9, d = 5.2, wall = Place.surf("plaster", Color("#cfc7ae"), {damp = 0.1}), low = [Place.surf("panels", Color("#7d5a38"), {gloss = 0.2}), 1.1], floor = Place.surf("terrazzo", Color("#c8c2b4"), {gloss = 0.35}), ceil = Place.surf("plaster", Color("#dedacb")), skirt = wd, rail = wd, back = [Rect2(1.0, 0.95, 0.96, 1.26), Rect2(2.9, 0.95, 0.96, 1.26)], hole = wd}); p.window_(Vector3(-1.02, 0.95, -5.2), 0, 0.0); p.window_(Vector3(0.88, 0.95, -5.2), 0, 0.0)
	p.prop("chair", Vector3(1.6, 0, -4.4), -0.4); p.prop("palm", Vector3(-1.9, 0, -4.4)); p.prop("pigeonholes", Vector3(-2.3, 0, -2.6), PI / 2); p.key(Color(1.0, 0.94, 0.84), 1.3, Vector3(0.4, 2.5, -2.6), 7.0); p.beam(Color(1.0, 0.86, 0.62), 4.5, Vector3(1.6, 3.4, -8.0), Vector3(-0.2, 0.0, -1.2), 22, 11.0); p.fill(Color(1.0, 0.95, 0.86), 0.35, Vector3(0, 1.4, -1.6), 4.0); p.air(Color(1.0, 0.94, 0.84), 0.5); p.finish()
	var o := st.D.person("starter", Vector3(-1.45, 0, 1.02), -PI / 2, "", 1.0, 2); o.look_at_point(Vector3(-2.96, 1.56, 0.70)); return o

## Plastic, plastic, plastic, then no plastic.
func compulsion() -> void:
	_drop(st); _torch(st, false); st.hide_hands = true; _state(st, "cover", true); st.undo.append(func() -> void: st.room.red_down = false); st.light(1, Color(1.0, 0.92, 0.80), 0.75, Vector3(-0.75, 1.95, -0.55))
	var a := _arm(st); var q := {h = 0.060, side = 0.0}; var pose := Hands.shape("point"); var hole := st.D.node(BTN); hole.rotation.x = TILT; hole.visible = false; st.D.cyl(Mats.flat(Color(0.004, 0.004, 0.005), 1.0), 0.044, 0.004, Vector3(0, -0.004, 0), Vector3.ZERO, -1, hole); var rim := TorusMesh.new(); rim.inner_radius = 0.041; rim.outer_radius = 0.052; rim.rings = 40; rim.ring_segments = 8; st.D._mesh(rim, Mats.flat(Color(0.10, 0.11, 0.11), 0.4, 0.6), Vector3(0, -0.002, 0), Vector3.ZERO, hole)
	st.every(func(_t: float, _d: float) -> void: var at: Vector3 = BTN + UPN * float(q.h) + Vector3(q.side, 0, 0); a.set_pose(pose); a.put(_tip(a, pose, 2, at, Vector3(-0.30, -0.80, -0.52), Vector3(-0.15, 0.50, -0.85)), Vector3(0.24, 1.36, -0.62), Vector3(1.0, -0.2, 0.3)))
	st.move(Vector3(-0.21, 1.40, -1.13), BTN + Vector3(0.02, 0, 0), 1.0); await st.wait(0.75); var gap := [0.34, 0.24, 0.17, 0.175, 0.175]
	for i in 6:
		_count(st, "%03d" % (20 + i)); await _to(st, q, "h", 0.006 if i < 5 else -0.004, 0.085, Stage.IN); st.room.red_down = true; 
		if i < 3: _snd(st, "bigbutton", -1, 1.0 + 0.02 * i)
		if i == 1: st.mark("reveal")
		if i == 3: st.mark("key")
		if i == 5: break
		await st.wait(0.07); st.room.red_down = false; await _to(st, q, "h", 0.050, 0.12, Stage.OUT); await st.wait(gap[i])
	st.shake = 0.12; var b := st.D.part("redbutton", BTN); b.global_basis = st.room.n.redbutton.global_basis; _hide(st, "redbutton"); hole.visible = true; _to(st, q, "h", 0.055, 0.3, Stage.OUT); var from := b.basis; var side := Basis(Vector3.BACK, 1.45) * from; var roll := {k = 0.0, stood = 0.0}
	st.every(func(_t: float, _d: float) -> void:
		var k: float = roll.k; var s: float = k * k * 0.62; var over := maxf(0.0, s - 0.40); b.basis = Basis(Vector3.RIGHT, s / 0.05) * Basis(from.get_rotation_quaternion().slerp(side.get_rotation_quaternion(), roll.stood)); b.position = BTN + Vector3(0.03 * roll.stood + 0.10 * k, -0.292 * minf(s, 0.40) - over * over * 26.0 - over * 0.3, 0.956 * minf(s, 0.40) + over) + UPN * 0.048 * roll.stood; b.visible = b.position.y > 0.1)
	await _to(st, roll, "stood", 1.0, 0.40, Stage.OUT); _to(st, roll, "k", 1.0, 0.80, Stage.LIN); await st.wait(0.80); st.move(Vector3(-0.235, 1.285, -1.215), BTN, 3.0); await st.wait(0.53)
	for i in 3: await _to(st, q, "h", -0.010, 0.12, Stage.IN); await _to(st, q, "h", 0.045, 0.16, Stage.OUT); await st.wait(0.17)
	st.mark("peak"); await _to(st, q, "h", -0.040, 0.9); st.mark("resolve"); await st.wait(1.2)

## The cat sits on the button, because it is a button. Forty people have lost a bet.
func itwasthecat() -> void:
	_drop(st); st.hide_hands = true; _state(st, "cover", true); st.undo.append(func() -> void: st.room.red_down = false); var o := BTN + UPN * 0.006; var cat := st.D.item("cat", o + Vector3(0.17, 0.075, 0.02), PI + 0.9); Fur.grow(cat); var tail: Node3D = cat.find_child("*tail*", true, false); var head: Node3D = cat.find_child("*head*", true, false); var q := {down = 0.0, squash = 0.0}; var chair: Vector2 = st.room.k.chair; st.room.k.chair = Vector2(1.12, -0.10); st.undo.append(func() -> void: st.room.k.chair = chair); st.light(1, Color(1.0, 0.92, 0.80), 0.7, Vector3(0.30, 1.95, -0.85))
	st.every(func(t: float, _d: float) -> void: cat.scale = Vector3(1.0 + 0.10 * q.squash, 1.0 - 0.13 * q.squash, 1.0 + 0.10 * q.squash); if tail: tail.rotation.y = 0.35 * sin(t * 1.7))
	cat.position = o + Vector3(0.30, 0.02, -0.02); await st.move(Vector3(-0.13, 1.50, -0.80), BTN + Vector3(0.03, 0.10, 0), 0.9); _snd(st, "meow", -5); st.tw(0.55, func(k: float) -> void: cat.position = (o + Vector3(0.30, 0.02, -0.02)).lerp(o + Vector3(0.0, 0.070, 0.0), k) + Vector3(0, 0.05 * sin(k * PI), 0); cat.rotation.y = PI + 0.9 * (1.0 - k)); await st.wait(0.7); st.mark("reveal")
	st.tw(0.8, func(k: float) -> void: cat.position = o + Vector3(0, 0.070 - 0.080 * k, 0); q.squash = k, Stage.IN); await st.wait(0.72); st.room.red_down = true; _snd(st, "bigbutton", 0, 0.85); await st.wait(0.2); _to(st, q, "squash", 0.25, 0.5, Stage.OUT); st.mark("key"); st.load_set("lab"); await st.wait(0.35); _snd(st, "purr", -6); st.swing(1.95, 2.3)
	var c := Vector3(-0.17, 1.10, -1.40); var a := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: var k: float = a.k; if k > 0.0: var g := lerpf(0.06, 2.24, k); var r := lerpf(0.64, 0.37, smoothstep(0.35, 1.0, k)); var eye := c + Vector3(sin(g) * r, lerpf(0.40, 0.165, k), cos(g) * r); eye.z = maxf(eye.z, -1.60); st.base = Stage.look(eye, BTN + Vector3(0.03, 0.10, 0)).interpolate_with(Stage.look(eye, Vector3(-0.55, 1.02, 0.6)), smoothstep(0.45, 1.0, k)))
	await _to(st, a, "k", 1.0, 2.5); var ps: Array[Person] = []; for x in st.ch.get_children(): if x is Person: ps.append(x)
	for i in ps.size():
		ps[i].express("sad", 0.7); if i % 4 == 0: ps[i].act("shake_head")
		if i + 1 < ps.size() and i % 2 == 0: st.later(0.35 + 0.16 * i, func() -> void: ps[i].act("give"); ps[i + 1].act("take"); _notes(st, ps[i], ps[i + 1]))
	st.mark("peak"); st.later(0.45, func() -> void: a.k = 0.0; st.tw(1.7, func(k: float) -> void: st.fov = -12.0 * k); st.move(Vector3(0.03, 1.62, 2.35), Vector3(-0.02, 1.30, 5.1), 1.7)) # past the empty chair and in at the door
	await st.wait(0.7); if head: st.tw(1.6, func(k: float) -> void: head.rotation.x = 0.5 * sin(minf(1.0, k * 1.4) * PI) + 0.10 * sin(k * 28.0) * sin(k * PI))
	if ps.size(): st.later(0.75, func() -> void: ps[ps.size() / 2].act("clap"); ps[ps.size() / 2].express("smile", 0.8))
	await st.wait(1.9); st.mark("resolve"); await st.wait(1.1)

## Three notes, fanned, that go from one hand into another
static func _notes(s: Stage, a: Person, b: Person) -> void:
	var o := s.D.node(); var green := Mats.flat(Color(0.30, 0.56, 0.32), 0.85); var pale := Mats.flat(Color(0.86, 0.90, 0.78), 0.9); var t0 := s.T
	for i in 3: var n := s.D.node(); n.reparent(o, false); n.rotation = Vector3(0, 0, -0.28 + 0.28 * i); n.position = Vector3(0, 0, 0.002 * i); s.D.box(pale, Vector3(0.088, 0.170, 0.0012), Vector3(0, 0.060, 0), Vector3.ZERO, n); s.D.box(green, Vector3(0.074, 0.156, 0.0020), Vector3(0, 0.060, 0), Vector3.ZERO, n)
	s.every(func(_t: float, _d: float) -> void: var k := smoothstep(0.80, 1.05, s.T - t0); o.global_position = a.bone_at("grip_r").lerp(b.bone_at("grip_r"), k); o.rotation = Vector3(-0.25, PI + 0.3, 0.3 - 0.6 * k))

## Seven notes, and everything that hangs or rolls leans in for the eighth. Somebody else sings it.
func inorder() -> void:
	_drop(st); st.hide_hands = true; _torch(st, false); var q := {lean = 0.0, swing = 0.0, near = 0.0}; var hb := _home(st, "bulb_flex"); var hs := _home(st, "lightswitch"); var hc := _home(st, "coat"); var chair: Vector2 = st.room.k.chair; st.room.k.chair = Vector2(0.62, -0.35); st.undo.append(func() -> void: st.room.k.chair = chair)
	var cap := st.D.item("mug", Vector3(-0.42, 0.012, 0.95), 0.5); cap.rotation = Vector3(PI / 2, 0.6, 0); var pen := st.D.item("pen", Vector3(0.30, 0.012, 0.60), PI / 2)
	st.light(0, Color(1.0, 0.84, 0.62), 1.0, Vector3(-0.10, 1.95, 0.15)); st.light(1, Color(0.72, 0.84, 1.0), 0.35, Vector3(-0.7, 1.9, -0.9)) # light enough to see everything lean
	st.every(func(t: float, _d: float) -> void:
		var a: float = q.lean + q.swing * sin(t * 4.0); st.room.n.bulb_flex.set_meta("home", Transform3D(hb.basis * Basis(Vector3.RIGHT, -0.62 * a), hb.origin)); st.room.n.lightswitch.set_meta("home", Transform3D(hs.basis * Basis(Vector3.RIGHT, -0.66 * a), hs.origin)); st.room.n.coat.set_meta("home", hc.translated(Vector3(0, 0, 0.05 * a)))
		st.room.k.chair = Vector2(0.62, -0.35 + 1.15 * maxf(0.0, a)); st.room.k.seat = 0.5 * a; cap.position.z = 0.95 + 0.55 * maxf(0.0, a); cap.rotation.y = 0.6 + 6.0 * a; pen.position.z = 0.60 + 0.75 * maxf(0.0, a)
		st.fov = -31.0 * float(q.near); st.base = Stage.look(Vector3(-0.30 + 0.32 * float(q.near), 1.52 - 0.10 * a + 0.04 * float(q.near), -0.95 + 0.55 * a + 2.75 * float(q.near)), Vector3(-0.05 + 0.08 * float(q.near), 1.42 - 0.16 * a + 0.14 * float(q.near), 2.0 + 3.2 * float(q.near))))
	await st.wait(0.2)
	for i in 7:
		st.sfx("note", i + 1); var to: float = [0.02, 0.05, 0.10, 0.18, 0.30, 0.48, 0.74][i]; _to(st, q, "lean", to, 0.26); st.room.door_shake = 0.1 + 0.05 * i
		if i == 2: st.mark("reveal")
		await st.wait(0.30 + 0.012 * i * i)
	_to(st, q, "lean", 1.0, 0.9, Stage.OUT); st.load_set("choir"); _snd(st, "strain", -8, 0.9, Vector3(0, 1.5, 0.4)); st.snd.hush(1.4); await st.wait(1.0); var solo := _gown(st.ch); st.room.unbolt(0.3); st.swing(0.30, 0.8); await st.wait(0.5); st.mark("key"); q.swing = 0.0
	await st.wait(0.35); _to(st, q, "lean", 0.0, 1.0, Stage.OUT); q.swing = 0.75; _to(st, q, "swing", 0.10, 4.2, Stage.OUT); st.swing(1.9, 1.7); _to(st, q, "near", 1.0, 4.2, Stage.OUT); for x in st.ch.get_children(): if x is Person: x.express("wide", 0.7); if solo and x != solo: x.look_at_point(solo.bone_at("head"))
	if solo: # one of them sings it
		var b := _bend(solo); var t0 := st.T; solo.express("purse", 0.0); solo.look_at_point(st.ch.to_global(Vector3(0.0, 3.0, 1.0))); st.every(func(t: float, _d: float) -> void: b.by = {"jaw": Vector3((0.30 + 0.03 * sin(t * 33.0)) * smoothstep(0.0, 0.25, st.T - t0), 0, 0)})
	await st.wait(1.4); st.mark("peak"); await st.wait(1.9); st.mark("resolve"); await st.wait(1.1)

## The empty gown among the singers hangs from a hanger one can see, and high enough not to be taken for one of them. Returns the singer beside it.
static func _gown(c: Chamber) -> Person:
	var solo: Person = null; var wd := Mats.flat(Color(0.72, 0.50, 0.28), 0.45); var brass := Mats.flat(Color(0.86, 0.68, 0.34), 0.25, 0.9)
	for x in c.get_children():
		if x is Person:
			if solo == null or x.position.distance_to(Vector3(-0.23, 0.24, -3.22)) < solo.position.distance_to(Vector3(-0.23, 0.24, -3.22)): solo = x
		elif x is Node3D and not x is Light3D and x.position.distance_to(Vector3(0.40, 1.96, -3.20)) < 0.03:
			x.position = Vector3(0.42, 2.12, -3.10); for y in x.get_children(): if String(y.name).begins_with("s_coat"): y.scale = Vector3.ONE * 0.80
			for k: float in [-1.0, 1.0]: c.cyl(wd, 0.011, 0.25, Vector3(k * 0.115, 0.012, 0.03), Vector3(0, 0, k * (PI / 2 - 0.30)), -1, x)
			var hook := TorusMesh.new(); hook.inner_radius = 0.026; hook.outer_radius = 0.040; c._mesh(hook, brass, Vector3(0, 0.135, 0.03), Vector3(PI / 2, 0, 0), x); c.cyl(brass, 0.006, 0.07, Vector3(0, 0.070, 0.03), Vector3.ZERO, -1, x)
	return solo

## The scale goes down and so does the room. Through the lift you see who else is down here.
func backwards() -> void:
	_drop(st); _torch(st, false); st.hide_hands = true; _lift(st, 0.0, "-11"); var c := Chamber.new(); st.add_child(c); c.room = st.room; c.position = Vector3(40, 0, 40); st.undo.append(func() -> void: c.queue_free()); st.ticks.append(func(_t: float, d: float) -> void: c.update(d)); var col := c.node(); var rock := Chamber.tile("rock", Color(0.50, 0.48, 0.46)); var con := Chamber.tile("concrete", Color(0.60, 0.62, 0.60)); const H := 3.0
	var walls := [Color(0.52, 0.56, 0.50), Color(0.60, 0.44, 0.34), Color(0.34, 0.44, 0.42), Color(0.55, 0.50, 0.40), Color(0.45, 0.45, 0.50)]
	for i in 7: # floor i has its floor at -H * i, seen from the front edge
		var y := -H * i; var w: Color = walls[i % 5]; var m := Chamber.tile("plaster" if i % 2 == 0 else "brick", w); c.box(rock if i > 4 else con, Vector3(4.0, 0.55, 3.0), Vector3(0, y - 0.275, -1.52), Vector3.ZERO, col); c.box(m, Vector3(4.0, 2.6, 0.1), Vector3(0, y + 1.2, -2.9), Vector3.ZERO, col); for x: float in [-1.75, 1.75]: c.box(m, Vector3(0.1, 2.6, 3.0), Vector3(x, y + 1.2, -1.5), Vector3.ZERO, col)
		c.box(Chamber.tile("planks", Color(0.4, 0.33, 0.25)), Vector3(3.6, 0.01, 2.8), Vector3(0, y + 0.005, -1.5), Vector3.ZERO, col); var on := i != 2 and i < 5; var tb := c.prop("tubelight", Vector3(0, y + 2.38, -1.4), PI / 2); tb.reparent(col, false); tb.position = Vector3(0, y + 2.38, -1.4); tb.visible = on; var l := c.lamp([Color(0.9, 1.0, 0.9), Color(1.0, 0.85, 0.6), Color(0.45, 1.0, 0.62), Color(1.0, 0.9, 0.75), Color(0.8, 0.9, 1.0), Color.WHITE, Color.WHITE][i], 1.5 if on else 0.0, Vector3.ZERO, 3.2, i == 2); l.reparent(col, false); l.position = Vector3(0, y + 2.1, -1.2)
	var put := func(o: Node3D, at: Vector3) -> void: o.reparent(col, false); o.position = at
	put.call(c.prop("filing", Vector3.ZERO, PI / 2), Vector3(-1.45, 0, -2.0)); put.call(c.prop("ladder", Vector3.ZERO, 0.3), Vector3(0.9, 0, -2.5)); put.call(c.prop("bucket", Vector3.ZERO, 0.0), Vector3(0.3, 0, -1.0)); for i in 5: put.call(c.prop("box" if i % 2 else "boxbig", Vector3.ZERO, i * 1.3), Vector3(-1.2 + i * 0.55, -H, -2.3 + 0.2 * (i % 2)))
	var desk := c.copy_of("console"); col.add_child(desk); desk.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.45, -2.0 * H, -1.45)) * Transform3D(Basis(), Vector3(0.05, 0, 0)) * desk.transform; var mon := c.copy_of("monitor"); col.add_child(mon); mon.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.45, -2.0 * H, -1.45)) * Transform3D(Basis(), Vector3(0.05, 0, 0)) * mon.transform
	var glow := c.lamp(Color(0.40, 1.0, 0.55), 1.5, Vector3.ZERO, 2.6, true); glow.reparent(col, false); glow.position = Vector3(-0.75, -2.0 * H + 1.45, -1.45); var warm := c.lamp(Color(1.0, 0.82, 0.58), 0.9, Vector3.ZERO, 2.2); warm.reparent(col, false); warm.position = Vector3(0.75, -2.0 * H + 1.9, -0.6)
	var g := c.person("other", Vector3.ZERO, -PI / 2, "", 1.0, 2); g.reparent(col, false); g.auto = false; g.position = Vector3(-0.02, -2.0 * H, -1.35)
	var sw := c.person("cleaner", Vector3.ZERO, 0.6, "", 1.0, 1); sw.reparent(col, false); sw.auto = false; sw.position = Vector3(0.5, -3.0 * H, -1.7); sw.tick(0.1)
	var y := {at = -0.6, v = 0.0}; _through(st, Vector3(-2.195, 1.045, 0.80), PI / 2, Vector2(1.10, 2.09), Transform3D(Basis(), c.position + Vector3(0, 1.045, 0)), 0.10, Color(0.0, 0.0, 0.0), 1.7, 380.0)
	st.every(func(_t: float, d: float) -> void:
		y.at += y.v * d; col.position.y = y.at; st.shake = maxf(st.shake, 0.10 + 0.05 * y.v); var fl := col.global_position.y - 2.0 * H; g.global_position.y = fl
		if g.walk: g.walk.y = fl; g.walk.to = Vector3((g.walk.to as Vector3).x, fl, (g.walk.to as Vector3).z)
		if not g.auto: g.tick(d))
	var hand := _arm(st); hand.visible = false; var wv := {up = 0.0}; var open := Hands.shape("open"); hand.set_pose(open); st.every(func(t: float, _d: float) -> void: var k: float = wv.up; hand.visible = k > 0.01; var a := 0.38 * sin(t * 8.5) * smoothstep(0.7, 1.0, k); var at := st.base * Vector3(0.20 + 0.05 * a, -0.44 + 0.31 * k, -0.52); hand.put(_w(at, st.base.basis * Vector3(-0.15 + a, 1.0, -0.15), st.base.basis * Vector3(0.1, 0.1, 1.0)), st.base * Vector3(0.36, -0.52, -0.10), st.base.basis * Vector3(1, -1, 0)))
	await st.move(Vector3(-0.35, 1.56, 0.86), Vector3(-2.2, 1.34, 0.80), 1.1); st.shake = 0.5; _snd(st, "groan", -4, 0.8, Vector3(-2, 1, 0.8)); await st.wait(0.35); st.shake = 0.5; _lift(st, 1.0, "-12"); await st.wait(0.35); st.mark("reveal"); await st.wait(0.25); st.mark("key"); st.tw(1.6, func(k: float) -> void: y.v = 1.6 * k, Stage.IN); st.light(1, Color(1.0, 0.8, 0.6), 0.25, Vector3(0.6, 1.9, 0.2)); st.dim(0.35, 1.6)
	for i in 2: await st.wait(0.75); _lift(st, 1.0, "-%d" % (13 + i))
	while y.at < 2.0 * H - 2.3: await st.wait(0.05)
	st.tw(0.7, func(k: float) -> void: y.v = 1.75 - 1.15 * k); _lift(st, 1.0, "-15"); g.act("press_desk"); await st.wait(0.75); g.look_at_point(c.global_transform * Vector3(0.6, 1.6, 1.8)); _to(st, wv, "up", 1.0, 0.7); await st.wait(0.55); g.turn_to(g.global_position + Vector3(0.3, 0, 1.0)); g.act("wave"); g.express("wide", 0.6)
	var look := func(_t: float, _d: float) -> void: g.look_at_point(c.global_transform * Vector3(0.0, 1.56, 1.85))
	st.every(look); await st.wait(1.15); st.mark("peak"); await st.wait(0.7); st.tw(1.5, func(k: float) -> void: y.v = 0.60 + 1.9 * k, Stage.IN); _to(st, wv, "up", 0.55, 0.9); await st.wait(0.55); _lift(st, 1.0, "-16"); st.mark("resolve"); await st.wait(1.2); st.wash(Color("#0b0d0c"), 0.7, 0.8); await st.wait(0.8)

## You press the gold one. The rest let go of the walls like teeth.
func gold() -> void:
	_drop(st); _torch(st, false); st.hide_hands = true; st.room.k.gold = 1.0; var a := _arm(st); var pose := Hands.shape("point"); var g := Room.desk_at(-0.010, -0.300, 0.012).origin; var q := {h = 0.13, away = 0.0}; st.light(1, Color(1.0, 0.86, 0.62), 0.9, Vector3(0.45, 2.1, 0.35))
	st.every(func(_t: float, _d: float) -> void: a.set_pose(pose); a.visible = q.away < 0.98; a.put(_tip(a, pose, 2, g + UPN * (0.010 + float(q.h)) + Vector3(0.10, -0.1, 0.35) * float(q.away), Vector3(-0.25, -0.62, -0.74), Vector3(-0.15, 0.68, -0.70)), Vector3(0.24, 1.08, -0.35), Vector3(1.0, -0.2, 0.3)))
	st.move(Vector3(-0.16, 1.14, -0.70), g, 0.9); await st.wait(0.55); await _to(st, q, "h", 0.0, 0.30, Stage.IN); _snd(st, "bigbutton", 0, 1.2, g); st.mark("reveal"); await st.wait(0.45); _to(st, q, "away", 1.0, 0.5)
	var ivory := Mats.flat(Color(0.90, 0.87, 0.78), 0.32); var root := Mats.flat(Color(0.62, 0.45, 0.16), 0.35, 1.0); var things := []; var tick := func(_at: Vector3, _v: float) -> void: pass
	var make := func(at: Vector3, out: Vector3, after: float, n := 0) -> void:
		var o := st.D.node(at); st.D.cyl(ivory, 0.0205, 0.010, Vector3.ZERO, Vector3.ZERO, 0.019, o); st.D.cyl(root, 0.0215, 0.003, Vector3(0, -0.006, 0), Vector3.ZERO, -1, o); for x: float in [-0.008, 0.008]: st.D.cyl(root, 0.0028, 0.018, Vector3(x, -0.015, 0), Vector3(0, 0, x * 9.0), 0.0014, o)
		if n: var l := st.D.write(str(n), Vector3(0, 0.0056, 0), 0.026, Color(0.1, 0.08, 0.05), 0, 1.0, o, "helvb"); l.rotation = Vector3(-PI / 2, 0, 0)
		o.basis = Basis.looking_at(-out, Vector3.UP) * Basis(Vector3.RIGHT, PI / 2); o.visible = false; st.later(maxf(0.01, after - 0.25), func() -> void: o.visible = true); things.append({"o": o, "v": out * randf_range(0.5, 1.0) + Vector3(randf_range(-0.2, 0.2), 0.35, randf_range(-0.2, 0.2)), "r": 0.020, "after": after, "on": tick})
	var E := Vector3(2.17, 0, 0); make.call(Vector3(2.17, 1.10, -0.10), Vector3(-1.0, 0, 0.25), 0.52, 3); make.call(Vector3(2.17, 1.40, 0.02), Vector3(-1.1, 0, 0.1), 1.36, 1); make.call(Vector3(1.52, 1.25, 0.35), Vector3(-0.8, 0, -0.1), 2.08, 6); make.call(Vector3(2.17, 1.15, -0.45), Vector3(-1.0, 0, 0.2), 2.22, 5)
	for i in 64:
		var s := i % 3; var at: Vector3 = [Vector3(2.17, randf_range(0.9, 2.3), randf_range(-0.9, 0.2)), Vector3(randf_range(-0.8, 1.6), randf_range(1.6, 2.5), -1.95), Vector3(1.50, randf_range(0.6, 1.8), randf_range(0.2, 1.0))][s]; var out: Vector3 = [Vector3(-1.1, 0, 0.2), Vector3(0.1, 0, 1.5), Vector3(-0.9, 0, -0.1)][s]; make.call(at, out, 2.72 + 0.030 * i + randf() * 0.25, 1 + i % 7)
	_falling(st, things); await st.move(Vector3(0.10, 0.30, 0.95), Vector3(1.55, 0.62, -0.35), 0.85); await st.wait(0.20); st.mark("key"); await st.wait(3.1); st.mark("peak"); await st.wait(1.1)
	var p1 := _plate(st, "THANK YOU FOR TESTING\nOUR BUTTONS", Vector2(0.245, 0.064), 0.0158); var p2 := _plate(st, "THE PLAQUE ABOVE\nHAS BEEN TESTED", Vector2(0.226, 0.037), 0.0128); st.D.box(Mats.flat(Color(0.86, 0.66, 0.28), 0.42, 0.45), Vector3(0.226, 0.030, 0.005), Vector3(0, -0.0335, 0), Vector3.ZERO, p2); st.light(2, Color(1.0, 0.93, 0.80), 0.8, Vector3(-0.35, 1.75, -0.45)); var up := {a = 0.0, b = 0.0}; var slot := Room.desk_at(-0.080, -0.232, 0.0); st.D.box(Mats.flat(Color(0.004, 0.004, 0.005), 1.0), Vector3(0.247, 0.002, 0.014), slot * Vector3(0.0, 0.001, 0), Vector3(TILT, 0, 0))
	st.every(func(_t: float, _d: float) -> void: p1.transform = slot * Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(0.0, -0.040 + 0.131 * float(up.a), 0.0)); p2.transform = slot * Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(0.0, -0.030 + 0.068 * float(up.b), 0.012)); p2.visible = up.b > 0.01; p1.visible = up.a > 0.01)
	await st.move(Vector3(-0.05, 1.17, -0.66), slot * Vector3(0, 0.035, 0), 1.1); _snd(st, "cover_rise", -2); await _to(st, up, "a", 1.0, 0.7, Stage.OUT); await st.wait(0.8); _snd(st, "cover_rise", -6, 1.4); await _to(st, up, "b", 1.0, 0.5, Stage.OUT); _snd(st, "ding", -12, 1.8); st.move(Vector3(-0.085, 1.11, -0.86), slot * Vector3(0, 0.045, 0), 1.5); await st.wait(0.5); st.mark("resolve"); await st.wait(1.4)

## Once is enough.
func overkill() -> void:
	_drop(st); _torch(st, false); st.hide_hands = true; _count(st, "---"); st.light(1, Color(1.0, 0.90, 0.75), 0.9, Vector3(0.35, 2.0, -0.60)); var axe := st.D.item("axe", Vector3.ZERO); var haft := (Vector3(0.865, -0.092, 0.301) + UPN * 0.38).normalized(); var bite := (haft * haft.dot(UPN) - UPN).normalized(); var sb := Basis((-haft).cross(bite), -haft, bite); var stuck := Transform3D(sb, BTN - UPN * 0.006 - sb * Vector3(0, 0.250, 0.139)) # the middle of the edge in the middle of the button, the haft to the right
	var q := {k = 0.0, hold = 1.0}
	var l := _arm(st, true); var r := _arm(st); var fist := Hands.shape("fist"); var open := Hands.shape("open"); var bb := AABB(); for mi: MeshInstance3D in ([axe] if axe is MeshInstance3D else []) + axe.find_children("*", "MeshInstance3D", true, false): bb = bb.merge(axe.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb())
	var low := bb.position.y; var grip := [Vector3(0, low + 0.10, 0), Vector3(0, low + 0.36, 0)]
	st.every(func(_t: float, _d: float) -> void:
		var k: float = q.k; var up := Transform3D(Basis.from_euler(Vector3(-0.35, 0.4, 0.25)), Vector3(0.10, 1.62, -0.98)); var a: Transform3D
		if k <= 1.0:
			a = Transform3D(Basis.from_euler(Vector3(0.1, 0.5, 1.2)), Vector3(0.10, 1.02, -0.72)).interpolate_with(up, k)
		else:
			var j := k - 1.0; a = up.interpolate_with(stuck, j); a.origin = up.origin.lerp(stuck.origin, j) + Vector3(0, 0.22, -0.02) * sin(j * PI)
			if q.has("hit"): var e := st.T - float(q.hit); a = Transform3D(Basis(sb.z.cross(sb.y).normalized(), 0.035 * exp(-3.2 * e) * sin(e * 46.0)), BTN) * Transform3D(Basis(), -BTN) * a
		axe.global_transform = a; var ax := a.basis.y.normalized(); var h: float = q.hold
		for i in 2:
			var arm: Arm = [r, l][i]; var at: Vector3 = a * (grip[i] as Vector3); var to := (at - st.base.origin).normalized(); var f := (to - ax * to.dot(ax)).normalized(); var back := f.cross(ax).normalized()
			if back.dot(Vector3.UP) < 0.0: back = -back
			var W := _w(at - f * 0.085 + back * 0.026, f, back); W.origin += (st.base.basis * Vector3(0.22 if i == 0 else -0.22, -0.28, 0.12)) * (1.0 - h); arm.set_pose(_mix(open, fist, h)); arm.visible = h > 0.02; arm.put(W, st.base * Vector3(0.26 if i == 0 else -0.26, -0.36, 0.12), st.base.basis * Vector3(1 if i == 0 else -1, -0.7, 0.2)))
	var cam := {lift = 0.0}; await st.move(Vector3(-0.06, 1.50, -0.62), BTN + Vector3(0, 0.02, 0), 0.8); st.mark("reveal"); _snd(st, "mybreath", -6); st.move(Vector3(-0.06, 1.60, -0.50), Vector3(-0.12, 1.42, -1.6), 0.95); await _to(st, q, "k", 1.0, 1.0); await st.wait(0.35); st.move(Vector3(-0.08, 1.42, -0.72), BTN, 0.24, Stage.IN); await _to(st, q, "k", 2.0, 0.22, Stage.IN)
	st.mark("key"); st.shake = 1.5; st.room.red_down = true; st.undo.append(func() -> void: st.room.red_down = false); _count(st, "   "); var bits := []; _hide(st, "redcover"); _hide(st, "redbutton"); var well := Mats.flat(Color(0.010, 0.008, 0.008), 1.0); var split := st.D.node(BTN); split.basis = Basis(Vector3.RIGHT, TILT); st.D.cyl(well, 0.053, 0.004, Vector3(0, -0.003, 0), Vector3.ZERO, -1, split)
	var halves := []; for k: float in [-1.0, 1.0]: var half := st.D._mesh(_half(0.051, 0.022), Mats.flat(Color(0.66, 0.025, 0.02), 0.28), Vector3(0.002 * k, 0.001, 0.008 * k), Vector3.ZERO, split); half.rotation = Vector3(-0.24 if k > 0.0 else -0.30, PI if k < 0.0 else 0.0, 0.05 * k); halves.append(half)
	q.hit = st.T
	for i in 34: var o := st.D.box(Mats.get_mat("glass") if i % 3 else Mats.flat(Color(0.55, 0.02, 0.02), 0.3), Vector3(randf_range(0.01, 0.035), 0.003, randf_range(0.01, 0.03)), BTN + Vector3(randf_range(-0.04, 0.04), 0.02, randf_range(-0.04, 0.04))); bits.append({"o": o, "v": Vector3(randf_range(-1.6, 1.6), randf_range(1.0, 2.8), randf_range(0.3, 2.2)), "r": 0.004, "after": 0.0})
	_falling(st, bits); for i in 9: var c := Vector2.from_angle(i * 0.7 + randf() * 0.4); st.D.box(Mats.flat(Color(0.004, 0.004, 0.005), 1.0), Vector3(0.0035, 0.002, randf_range(0.06, 0.13)), BTN + Room.desk_at(0, 0, 0).basis * Vector3(c.x * 0.075, 0.0, c.y * 0.075), Vector3(TILT, atan2(c.x, c.y), 0))
	for i in 5: st.later(0.1 + i * 0.13, func() -> void: st.flash(Color(0.8, 0.9, 1.0), 0.10, 0.08))
	await st.wait(0.75); _to(st, q, "hold", 0.0, 0.7); await st.wait(0.75); _count(st, " OW"); st.mark("peak"); st.move(Vector3(-0.19, 1.16, -0.86), COUNT + Vector3(0.02, 0.08, -0.04), 1.9); await st.wait(2.2); _count(st, "  0"); _snd(st, "beep0", -4, 0.8); await st.wait(0.35)
	var h1: Node3D = halves[1]; var p0 := h1.position; var r0 := h1.rotation; _snd(st, "tock1", -10, 1.6); st.tw(0.5, func(k: float) -> void: h1.position = p0 + Vector3(0.020 * k, 0.026 * sin(minf(1.0, k * 1.6) * PI) + 0.004 * k, 0.064 * k); h1.rotation = r0 + Vector3(0.24 * k, 0.55 * k, 0), Stage.IN) # what is left of it slides off
	await st.wait(0.3); st.mark("resolve"); await st.wait(1.1)

## Half of a flat round button: the cut lies on the x axis, the half on the side of +z
static func _half(r: float, high: float) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); s.set_smooth_group(-1); var n := 18; var up := Vector3(0, high, 0); var lip := Vector3(0, high * 0.72, 0)
	for i in n:
		var a := Vector3(cos(PI * i / n), 0, sin(PI * i / n)) * r; var b := Vector3(cos(PI * (i + 1) / n), 0, sin(PI * (i + 1) / n)) * r
		for v: Vector3 in [up, a * 0.86 + up, b * 0.86 + up, a * 0.86 + up, a + lip, b + lip, a * 0.86 + up, b + lip, b * 0.86 + up, a + lip, a, b, a + lip, b, b + lip]: s.add_vertex(v)
	var e := Vector3(r, 0, 0); for v: Vector3 in [-e, e * 0.86 + up, -e * 0.86 + up, -e, e, e * 0.86 + up]: s.add_vertex(v)
	s.generate_normals(); return s.commit()

## One wire. It goes further than you do.
func followwire() -> void:
	_drop(st); _torch(st, false); st.hide_hands = true; _snd(st, "screwdrop", -4); var red := Mats.flat(Color(0.62, 0.05, 0.04), 0.4); var c := st.load_set("bedroom"); var C := c.global_transform; var bed := Vector3(-1.30, 0, -2.85)
	for x in c.get_children(): if x is Node3D and x.position.distance_to(bed) < 0.01 and x.find_child("*quilt*", true, false): x.visible = false
	for x in c.get_children(): if String(x.name).begins_with("s_slippers"): x.visible = false
	# one sleeper, on the edge of the bed, the head on the pillow, the rest under the quilt; the arm that comes out later is their own
	var p := Place.new(c); var qu := p.prop("quiltbody", bed + Vector3(0, -0.08, 0.12), 0, Color("#a83c34")); qu.scale = Vector3(1.0, 1.24, 1.0); p.prop("slippers", bed + Vector3(0.70, 0.012, -0.22), 1.25, Color("#5a7a9a"))
	var zz := Person.new(); c.add_child(zz); zz.build("pyjamas", 2); zz.position = bed; zz.express("blink", 1.0); zz.auto = false; zz.tick(0.1); var zw := _wrists(zz); var up := {k = 0.5}; var zb := _bend(zz); zz.sk.move_child(zb, zz.bones.get_index()); var zn := [0]
	var zat := C * Transform3D(Basis(Vector3.BACK, -0.14), bed + Vector3(0.09, 0.31, 0)) * Transform3D(Basis(Vector3.RIGHT, 0.10 - PI / 2), Vector3(0, 0, 0.90))
	st.every(func(_t: float, d: float) -> void:
		zn[0] += 1
		if zn[0] == 4: zz.global_transform = zat; zz.bones.forget() # laid down when the bones have settled
		if zn[0] >= 4: zz.tick(d))
	var shade: StandardMaterial3D = Chamber.own("m_shade"); var glow := shade.emission_energy_multiplier; shade.emission_energy_multiplier = 0.0; st.undo.append(func() -> void: shade.emission_energy_multiplier = glow); var night: OmniLight3D; var full := 1.5
	for x in c.get_children(): if x is OmniLight3D and x.position.distance_to(Vector3(-0.52, 0.93, -3.62)) < 0.05: night = x; full = night.light_energy; night.light_energy = 0.0
	# the bell on its board over the bed
	var brass := Mats.flat(Color(0.86, 0.62, 0.20), 0.28, 0.55); var bell := Node3D.new(); c.add_child(bell); bell.position = Vector3(-1.22, 1.28, -3.89); bell.scale = Vector3.ONE * 1.25; var shine := c.lamp(Color(1.0, 0.86, 0.60), 0.0, Vector3(-1.20, 1.44, -3.60), 0.60); shine.light_specular = 0.22; st.later(3.6, func() -> void: st.tw(0.8, func(k: float) -> void: shine.light_energy = 0.38 * k)); c.box(Mats.flat(Color(0.20, 0.12, 0.07), 0.5), Vector3(0.12, 0.20, 0.02), Vector3(0, 0.01, -0.082), Vector3.ZERO, bell); c.box(brass, Vector3(0.012, 0.012, 0.09), Vector3(0, 0.075, -0.040), Vector3.ZERO, bell)
	var cup := Node3D.new(); bell.add_child(cup); cup.position = Vector3(0, 0.07, 0.005); c.ball(brass, 0.037, Vector3(0, -0.040, 0), Vector3.ONE, cup); c.cyl(brass, 0.056, 0.040, Vector3(0, -0.062, 0), Vector3.ZERO, 0.036, cup); c.cyl(brass, 0.061, 0.006, Vector3(0, -0.083, 0), Vector3.ZERO, 0.056, cup); c.ball(Mats.flat(Color(0.05, 0.04, 0.03), 0.4), 0.011, Vector3(0, -0.094, 0), Vector3.ONE, cup); var ring := {a = 0.0}
	st.every(func(_t: float, d: float) -> void: ring.a = maxf(0.0, ring.a - d * 0.7); cup.rotation = Vector3(0.10 * ring.a * sin(st.T * 41.0), 0, 0.42 * ring.a * sin(st.T * 33.0)))
	# the wire: on this side, then along the picture rail on the other
	var here := _wire(red, [Vector3(-0.17, 0.80, -0.968), Vector3(-0.17, 0.40, -0.960), Vector3(-0.16, 0.05, -0.93), Vector3(-0.02, 0.008, -0.72), Vector3(0.52, 0.008, -0.25), Vector3(0.80, 0.008, 0.35), Vector3(0.74, 0.008, 1.10), Vector3(0.79, 0.008, 1.80), Vector3(0.80, 0.06, 1.975), Vector3(0.80, 0.16, 1.985), Vector3(0.80, 0.19, 2.06)])
	var there := _wire(red, [C * Vector3(-0.80, 0.19, -0.08), C * Vector3(-0.84, 0.20, -0.17), C * Vector3(-1.10, 0.35, -0.158), C * Vector3(-1.50, 1.20, -0.158), C * Vector3(-1.84, 2.06, -0.22), C * Vector3(-1.885, 2.08, -0.80), C * Vector3(-1.885, 2.07, -2.40), C * Vector3(-1.86, 2.05, -3.88), C * Vector3(-1.50, 1.94, -3.975), C * Vector3(-1.24, 1.62, -3.985), C * Vector3(-1.22, 1.40, -3.975)])
	st.light(2, Color(1.0, 0.86, 0.66), 0.7, Vector3(0.12, 0.62, -0.52)); var q := {s = 0.0}; await st.move(Vector3(-0.02, 0.98, -0.46), Vector3(-0.17, 0.56, -1.0), 0.9); var L := here.get_baked_length(); st.mark("reveal"); await st.wait(0.35); _snd(st, "swing", -8, 0.8)
	var start := st.base; st.light(1, Color(1.0, 0.84, 0.62), 0.55, Vector3(0.3, 0.7, 0.2)); await st.tw(2.3, func(k: float) -> void: var s: float = k * (L - 0.30); var at := here.sample_baked(s) + Vector3(0.02, 0.17 - 0.06 * k, 0.0); at.z += 0.36 * (1.0 - smoothstep(0.0, 0.35, k)) - 0.10 * k; var x := Stage.look(at, here.sample_baked(minf(L, s + 0.42)) + Vector3(0, 0.03, 0)); st.base = start.interpolate_with(x, smoothstep(0.0, 0.22, k)))
	_snd(st, "scrape", -10, 0.7, Vector3(0.8, 0.3, 2.0)); await st.move(Vector3(0.80, 0.24, 2.02), Vector3(0.80, 0.24, 3.0), 0.35, Stage.IN); st.room.visible = false; st.undo.append(func() -> void: st.room.visible = true); st.cut(C * Vector3(-0.80, 0.24, -0.02), C * Vector3(-0.80, 0.26, -1.0)); await st.move(C * Vector3(-0.72, 0.80, -0.75), C * Vector3(-1.70, 1.55, -2.4), 0.85, Stage.LIN); await st.move(C * Vector3(-0.52, 1.46, -2.55), C * Vector3(-1.24, 1.42, -3.95), 1.2, Stage.OUT)
	st.mark("key"); ring.a = 1.3; st.shake = 0.10; await st.move(C * Vector3(-1.02, 1.38, -3.30), C * Vector3(-1.22, 1.31, -3.92), 1.2, Stage.OUT); st.mark("peak")
	if night: night.light_energy = full
	shade.emission_energy_multiplier = glow; await st.wait(0.35)
	# an arm comes out from under the quilt and feels about for the slippers
	var h := {out = 0.0, x = 0.0, y = 1.0, grip = 0.0}
	st.every(func(_t: float, _d: float) -> void:
		if h.out <= 0.0: return
		var to: Vector3 = C * (bed + Vector3(0.62, 0.15 + 0.07 * float(h.y), -0.36 + 0.13 * float(h.x))); var from: Vector3 = C * (bed + Vector3(0.40, 0.62, -0.20)); zz.hand_to("l", from.lerp(to, h.out) + Vector3(0.10, 0.10, 0) * sin(float(h.out) * PI)); zw.want["l"] = [C.basis * Vector3(0.45, -0.60 - 0.4 * float(h.out), 0.25), C.basis * Vector3(0.85, 0.45, -0.1), h.out])
	st.every(func(_t: float, _d: float) -> void: var k: float = up.k; zb.by = {"spine_01": Vector3(0.14 * k, 0, 0), "spine_02": Vector3(0.18 * k, 0, 0), "spine_03": Vector3(0.18 * k, 0, 0), "neck_01": Vector3(0.12 * k, 0, 0)})
	var seen := c.lamp(Color(1.0, 0.80, 0.60), 0.0, Vector3(-0.10, 1.35, -2.75), 2.4); seen.light_specular = 0.1; st.tw(0.8, func(k: float) -> void: seen.light_energy = 0.55 * k)
	st.move(C * Vector3(0.08, 1.06, -2.92), C * Vector3(-0.90, 0.46, -3.24), 1.6); await st.wait(1.0); await _to(st, h, "out", 1.0, 0.8)
	await _to(st, h, "y", 0.0, 0.10, Stage.IN)
	for x: float in [0.9, 0.0]:
		if x == 0.0: # and then they look at who it was this time
			_to(st, up, "k", 1.3, 0.8); st.later(0.10, func() -> void: zz.express("blink", 0.35)); st.later(0.45, func() -> void: zz.express("blink", 0.0)); zz.express("sad", 0.5); zz.express("angry", 0.35); zz.look_at_point(C * Vector3(-0.10, 1.00, -2.98)); st.tw(1.4, func(k: float) -> void: st.fov = -16.0 * k); st.move(C * Vector3(-0.02, 1.02, -2.94), C * Vector3(-0.98, 0.62, -3.46), 1.4)
		await _to(st, h, "y", 0.35, 0.10, Stage.OUT); await _to(st, h, "x", x, 0.20); await _to(st, h, "y", 0.0, 0.10, Stage.IN)
	await _to(st, h, "grip", 1.0, 0.3); await st.wait(0.3); st.mark("resolve"); st.later(0.45, func() -> void: zz.express("blink", 1.0)); st.later(0.62, func() -> void: zz.express("blink", 0.0)); await st.wait(1.2)
## A thin wire through these points. Returns its line.
func _wire(m: Material, way: Array) -> Curve3D:
	var cu := Curve3D.new(); cu.bake_interval = 0.02
	for i in way.size(): var t: Vector3 = ((way[mini(i + 1, way.size() - 1)] as Vector3) - (way[maxi(i - 1, 0)] as Vector3)) / 6.0; cu.add_point(way[i], -t, t)
	var p := cu.tessellate_even_length(4, 0.03)
	for i in p.size() - 1: var o := st.D.cyl(m, 0.0055, p[i].distance_to(p[i + 1]) + 0.002, (p[i] + p[i + 1]) * 0.5); o.basis = Basis(Quaternion(Vector3.UP, (p[i + 1] - p[i]).normalized()))
	return cu

## One man, out of breath, with a hat.
func response() -> void:
	_drop(st); st.hide_hands = true; var k := st.D.person({"tape": 6, "head": "e", "wear": "uniform", "shirt": "#8894a2", "legs": "#2a2d33", "size": 0.98}, Vector3(-2.90, 0, 0.80), PI / 2, "", 1.0, 2); st.heard(k); var hat := _hard_hat(); k.put_on(hat, 0.072); var rad := st.D.node(); rad.reparent(k, false); rad.position = Vector3(-0.105, 1.245, 0.148); rad.rotation.x = -0.10; st.D.box(Mats.flat(Color(0.045, 0.047, 0.05), 0.5), Vector3(0.052, 0.092, 0.028), Vector3.ZERO, Vector3.ZERO, rad); st.D.cyl(Mats.flat(Color(0.03, 0.03, 0.03), 0.6), 0.0045, 0.040, Vector3(0.018, 0.064, -0.004), Vector3.ZERO, 0.0035, rad); for i in 4: st.D.box(Mats.flat(Color(0.012, 0.012, 0.014), 0.8), Vector3(0.036, 0.0028, 0.001), Vector3(0, -0.006 - i * 0.008, 0.0145), Vector3.ZERO, rad)
	var led := st.D.ball(Mats.flat(Color(0.5, 0.05, 0.02), 0.3, 0.0, 6.0, Color(1.0, 0.16, 0.05)), 0.0035, Vector3(-0.014, 0.030, 0.0145), Vector3.ONE, rad); led.visible = false; k.pin_to(rad, "spine_03"); k.loop("breathless", 1.15); k.express("fear", 0.35); k.express("wide", 0.4); st.light(0, Color(1.0, 0.90, 0.76), 0.9, Vector3(-0.5, 2.2, 0.3)); st.light(1, Color(1.0, 0.92, 0.80), 0.5, Vector3(-2.7, 2.05, 0.8))
	await st.move(Vector3(0.78, 1.60, 0.10), Vector3(-2.2, 1.35, 0.85), 1.0); st.sfx("ding"); _lift(st, 1.0); await st.wait(0.40); st.mark("reveal"); st.tw(1.5, func(j: float) -> void: st.fov = -20.0 * j); await st.wait(0.35); st.mark("key"); await st.wait(1.2)
	k.loop(""); k.look_at_point(Vector3(0, 1.4, 1.95)); st.later(1.1, func() -> void: led.visible = true; k.look_at_point(k.bone_at("head") + k.global_transform.basis.z * 0.22 + Vector3(0, -0.42, 0))); st.later(1.8, func() -> void: k.look_at_point(Vector3(0, 1.4, 1.95))) # the radio asks for him by name
	k.walk_along([Vector3(-1.30, 0, 0.98), Vector3(-0.02, 0, 1.40)], 1.35, 0.0); st.tw(1.8, func(j: float) -> void: st.fov = -20.0 * (1.0 - j)); st.move(Vector3(0.98, 1.56, 0.62), Vector3(-0.10, 1.36, 1.62), 2.6); await st.wait(2.85); k.act("knock", Vector3(-0.12, 1.36, 1.925)); var soft := st.D.lamp(Color(1.0, 0.90, 0.78), 0.0, Vector3(0.95, 1.50, 0.45), 2.4); soft.light_specular = 0.1; st.tw(1.2, func(j: float) -> void: soft.light_energy = 0.55 * j); st.later(0.75, func() -> void: _snd(st, "doorknock", -2, 1.0, Vector3(-0.1, 1.36, 1.93))); st.later(1.15, func() -> void: _snd(st, "doorknock", -3, 1.02, Vector3(-0.1, 1.36, 1.93)))
	await st.wait(1.9); st.mark("peak"); k.look_at_point(Vector3(1.6, 1.3, 1.95)); k.express("squint", 0.6); await st.wait(0.6); k.express("squint", 0.0); k.look_at_point(st.base.origin); _snd(st, "vq_other", -4, 1.05, k.bone_at("head")); k.turn_to(PI * 0.62); await st.wait(0.8)
	k.look_at_point(Vector3(0.4, 2.4, 1.0)); await st.wait(0.45); k.act("cap_off"); await st.wait(0.62); var with_ := st.D.node(); with_.global_transform = hat.global_transform; _in_hand(k, with_, "r"); hat.reparent(st.D); k.pose("carry", 1.5)
	# from the head down before the belt, and there both hands have it by the brim
	var hq := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: var goal := k.global_transform * Transform3D(Basis(Vector3.RIGHT, Vector3(0, 0.45, 0.89), Vector3(0, -0.89, 0.45)), Vector3(0.0, 1.06, 0.30)); hat.global_transform = with_.global_transform.interpolate_with(goal, hq.k); if hq.k > 0.35: k.hand_to("l", hat.global_transform.orthonormalized() * Vector3(0.122, 0.0, 0.015)); k.hand_to("r", hat.global_transform.orthonormalized() * Vector3(-0.122, 0.0, 0.015)))
	await st.wait(0.15); _to(st, hq, "k", 1.0, 0.95); await st.wait(0.55); var down := k.global_transform * Vector3(0.0, 1.02, 0.62); k.look_at_point(down); k.express("sad", 0.6); st.move(Vector3(0.80, 1.50, 0.72), k.bone_at("head") + Vector3(0.0, -0.22, 0), 1.4); await st.wait(1.3); st.mark("resolve"); await st.wait(1.2)
func _hard_hat(col := Color(0.95, 0.74, 0.05)) -> Node3D:
	var o := st.D.node(); var m := Mats.flat(col, 0.35); var dome := SphereMesh.new(); dome.radius = 0.115; dome.height = 0.115; dome.is_hemisphere = true; st.D._mesh(dome, m, Vector3.ZERO, Vector3.ZERO, o).scale = Vector3(0.90, 0.86, 1.08); st.D.cyl(m, 0.132, 0.007, Vector3(0, 0.002, 0.016), Vector3.ZERO, -1.0, o).scale = Vector3(0.88, 1, 1.12); st.D.box(m, Vector3(0.016, 0.018, 0.22), Vector3(0, 0.098, 0), Vector3.ZERO, o); return o
## Puts something that somebody wears into their hand, from exactly where it is.
static func _in_hand(p: Person, o: Node3D, hand := "r") -> void:
	var at := o.global_transform; var b := BoneAttachment3D.new(); b.bone_name = "hand_" + hand; p.sk.add_child(b); o.get_parent().remove_child(o); b.add_child(o); o.global_transform = at
