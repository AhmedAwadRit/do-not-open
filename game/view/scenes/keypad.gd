extends RefCounted
## The Keypad: sixteen numbers, sixteen places. The door opens differently every time.
## The helpers with s: Stage in front are shared with locks.gd.
const Shift := preload("res://view/scenes/shift.gd")
var st: Stage
const HINGE := Vector3(0.58, 0, 1.88)

# ------------------------------------------------------------------ helpers
## A point of the place behind the door, in the world
static func _in(s: Stage, p: Vector3) -> Vector3: return s.ch.to_global(p)
## A point of the closed door, where it is now that the door stands open by a
static func _leaf(p: Vector3, a: float) -> Vector3: return HINGE + Basis(Vector3.UP, -a) * (p - HINGE)
static func _all(of: Node) -> Array:
	var out := []; for x in of.get_children(): if x is Person: out.append(x)
	return out
## The one that stands nearest to a point of the place
static func _near_person(s: Stage, at: Vector3) -> Person:
	var best: Person = null; for p: Person in _all(s.ch): if best == null or p.position.distance_to(at) < best.position.distance_to(at): best = p
	return best
## The piece of the place called n that lies nearest to `at` (in the place's own measures)
static func _piece(s: Stage, n: String, at: Vector3) -> Node3D:
	var q := s.D.prop(n, Vector3(0, -50, 0)); var like := (q as MeshInstance3D) if q is MeshInstance3D else q.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D; var mesh := like.mesh; q.queue_free(); var best: Node3D = null; var far := INF
	for m: MeshInstance3D in s.ch.find_children("*", "MeshInstance3D", true, false):
		if m.mesh != mesh: continue
		var d := s.ch.to_local(m.global_position).distance_to(at)
		if d < far: far = d; best = m
	return best
## Everything that hangs within r of a point: labels, papers, lamps
static func _around(s: Stage, at: Vector3, r: float) -> Array:
	var out := []; for x in s.ch.get_children(): if x is Node3D and x.position.distance_to(at) < r: out.append(x)
	return out
static func _arm(s: Stage, left := true, cuff := Color.WHITE, model := "arm", look := "hand_skin") -> Arm:
	var a := Arm.new(); s.D.add_child(a); a.build(left, model, look)
	if cuff != Color.WHITE: a.cloth.set_shader_parameter("tint", cuff)
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return a
## Your own arm goes to a place; the shoulder is where your shoulder is
static func _reach(s: Stage, a: Arm, w: Transform3D, low := 0.26) -> void: var sx := -1.0 if a.flip else 1.0; a.put(w, s.base * Vector3(sx * 0.20, -low, 0.08), s.base.basis * Vector3(sx * 0.7, -0.7, 0.1))
## Writing of a place that is wider than its paper: made to fit
static func _fit(c: Node, part: String, k: float) -> void:
	for l: Label3D in c.find_children("*", "Label3D", true, false): if part in l.text: l.scale *= k
## Both hands go down out of the picture, the torch with them
static func _lower(s: Stage, dur := 0.5) -> void:
	var r := s.you.rig; s.undo.append(func() -> void: r.position = Vector3.ZERO); s.tw(dur, func(k: float) -> void: r.position = Vector3(0.04, -0.42, 0.10) * k; if k >= 1.0: s.hide_hands = true, Stage.IN)
## Where a wrist is, where its fingers point, where the back of the hand looks
static func _w(at: Vector3, fingers: Vector3, back: Vector3) -> Transform3D: return Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, fingers, back), at)
static func _p(a: Array) -> PackedFloat32Array:
	var p := PackedFloat32Array(); for v in a: p.append(float(v))
	return p
static func _mix(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array: return Hands.mix_pose(a, b, clampf(k, 0.0, 1.0))
static func _to(s: Stage, q: Dictionary, key: String, to: float, dur: float, e := Stage.IO) -> Signal: var a: float = q[key]; return s.tw(dur, func(k: float) -> void: q[key] = a + (to - a) * k, e)
## A way from point to point with round corners, in even steps; and the place on it at k
static func _bent(p: Array, r: float) -> PackedVector3Array:
	var raw := PackedVector3Array([p[0]])
	for i in range(1, p.size() - 1): var c: Vector3 = p[i]; var a := c + ((p[i - 1] as Vector3) - c).normalized() * r; var b := c + ((p[i + 1] as Vector3) - c).normalized() * r; for j in 17: var t := j / 16.0; raw.append(a.lerp(c, t).lerp(c.lerp(b, t), t))
	raw.append(p[-1]); var L := PackedFloat32Array([0.0]); for i in range(1, raw.size()): L.append(L[i - 1] + raw[i].distance_to(raw[i - 1]))
	var out := PackedVector3Array(); var q := 1; const N := 400
	for i in N + 1:
		var at := L[-1] * i / N
		while q < raw.size() - 1 and L[q] < at: q += 1
		out.append(raw[q - 1].lerp(raw[q], clampf((at - L[q - 1]) / maxf(L[q] - L[q - 1], 1e-6), 0.0, 1.0)))
	return out
static func _on(p: PackedVector3Array, k: float) -> Vector3: var x := clampf(k, 0.0, 1.0) * (p.size() - 1); var i := mini(int(x), p.size() - 2); return p[i].lerp(p[i + 1], x - i)
## The sleeve of a shirt along points, from the cuff backwards: smooth where the arm is straight, folds inside the elbows, the point of the elbow outside
static func _long_sleeve(o: MeshInstance3D, p: PackedVector3Array) -> void:
	var n := p.size(); var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var up := Vector3.DOWN; var x := 0.0; const S := 20
	for i in n:
		var d := (p[mini(i + 1, n - 1)] - p[maxi(i - 1, 0)]).normalized(); up = (up - d * up.dot(d)).normalized(); var e := d.cross(up); x += p[i].distance_to(p[maxi(i - 1, 0)]); var h := mini(3, mini(i, n - 1 - i)); var turn := Vector3.ZERO
		if h > 0: var c0 := p[i] - p[i - h]; var c1 := p[i + h] - p[i]; turn = (c1.normalized() - c0.normalized()) / maxf(0.5 * (c0.length() + c1.length()), 0.001)
		var k := clampf(turn.length() / 6.0, 0.0, 1.0); var inner := turn.normalized() if k > 0.02 else Vector3.ZERO
		var R := (0.0440 if i < 3 else 0.0425) if x < 0.062 else lerpf(0.0440, 0.0530, smoothstep(0.06, 0.55, x)); var soft := smoothstep(0.06, 0.12, x)
		for j in S + 1:
			var a := TAU * j / S; var w := up * cos(a) + e * sin(a); var side := w.dot(inner); var fold := sin(x * 150.0 + 2.0 * sin(a * 2.0)) * 0.0045 * k * smoothstep(-0.2, 0.8, side) - 0.004 * k * maxf(side, 0.0) + 0.009 * k * pow(maxf(-side, 0.0), 3.0); var loose := soft * (0.0022 * sin(a * 2.0 + x * 9.0) + 0.0014 * sin(a * 3.0 - x * 17.0 + 1.0) + 0.0012 * sin(a + x * 31.0))
			V.append(p[i] + w * (R + fold + loose)); N.append(w); U.append(Vector2(float(j) / S, x * 2.0))
			if i < n - 1 and j < S: var q := i * (S + 1) + j; I.append_array([q, q + S + 1, q + 1, q + 1, q + S + 1, q + S + 2])
	for i in n:
		for j in S + 1:
			var q := i * (S + 1) + j; var u := V[i * (S + 1) + (j + 1) % S] - V[i * (S + 1) + (j + S - 1) % S]; var v := V[mini(i + 1, n - 1) * (S + 1) + j] - V[maxi(i - 1, 0) * (S + 1) + j]; var g := u.cross(v).normalized()
			if g.length() > 0.5: N[q] = -g if g.dot(N[q]) < 0.0 else g
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m: ArrayMesh = o.mesh; m.clear_surfaces(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
static func _quad(s: Stage, m: Material, size: Vector2, at: Vector3, rot := Vector3.ZERO, into: Node3D = null) -> MeshInstance3D: var q := QuadMesh.new(); q.size = size; var o := s.D._mesh(q, m, at, rot, into); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return o
static func _focus(s: Stage, d: float, far := 0.5, near := 0.05, amount := 0.12) -> CameraAttributesPractical:
	var a: CameraAttributesPractical = s.you.cam.attributes if s.you.cam.attributes is CameraAttributesPractical and s.you.cam.attributes.has_meta("scene") else null
	if a == null: var was := s.you.cam.attributes; a = CameraAttributesPractical.new(); a.set_meta("scene", true); s.you.cam.attributes = a; s.undo.append(func() -> void: s.you.cam.attributes = was)
	a.dof_blur_far_enabled = true; a.dof_blur_far_distance = d + 0.02; a.dof_blur_far_transition = far; a.dof_blur_near_enabled = near > 0.0; a.dof_blur_near_distance = maxf(0.01, d - 0.04); a.dof_blur_near_transition = near; a.dof_blur_amount = amount; return a
static func _drop(s: Stage) -> void: var was = s.g.state.held; s.g.state.held = null; s.undo.append(func() -> void: s.g.state.held = was)
static func _snd(s: Stage, n: String, db := 0.0, pitch := 1.0, at := Vector3(0, 1.2, 1.98)) -> Node: return s.snd.one(n, db, pitch, at)
static func _dark_arms(s: Stage) -> void: s.hide_hands = true
## A torch that is nobody's: the lamp, and a light in it. It shines along its own +z.
static func _torch(s: Stage, e := 7.0, r := 8.0) -> Array:
	var o := s.D.item("flashlight", Vector3.ZERO); var l := SpotLight3D.new(); l.light_projector = load("res://assets/tex/beam.png"); l.spot_range = r; l.spot_angle = 34.0; l.spot_attenuation = 1.3; l.light_energy = e; l.light_color = Color(1.0, 0.94, 0.82); l.shadow_enabled = true; l.light_size = 0.02; l.shadow_bias = 0.02; l.light_specular = 0.2; o.add_child(l); l.position = Vector3(0, 0, 0.11); l.rotation.y = PI
	var face := s.D.ball(Chamber.glows(Color(1.0, 0.94, 0.80), 6.0).duplicate(), 0.022, Vector3(0, 0, 0.086), Vector3(1, 1, 0.3), o); face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return [o, l, face]

# ------------------------------------------------------------------ the endings
## The packing comes out before anything else does.
func factory() -> void:
	var c := st.load_set("boxes"); _fit(c, "CONGRATULATIONS", 0.72); var film := _piece(st, "wrap", Vector3(0.10, 0.145, -2.28)); var fs := film.scale; var paper := _around(st, Vector3(0.13, 1.22, -2.15), 0.14); var rib := c.prop("ribbon", Vector3(0.13, 1.475, -2.140), 0.06, 0.075, null, Color("#c4182a")); paper.append(rib); var rest := []; for x: Node3D in paper: rest.append(x.position + Vector3(0, 0, 0.095)) # stuck on the wrapping, in front of the wheel
	var pea := CapsuleMesh.new(); pea.radius = 0.0115; pea.height = 0.040; pea.radial_segments = 8; pea.rings = 3; var N := 420; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = pea; mm.instance_count = N; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Mats.flat(Color(0.88, 0.90, 0.90), 0.75); st.D.add_child(o)
	var ps := []
	for i in N: # r and angle about the hinge; the first ones get out in front of the leaf and are swept along
		var early := i < 110; var r := randf_range(0.80, 1.22) if early else 0.10 + 1.10 * sqrt(randf()); var h := pow(randf(), 1.4) * 0.62; ps.append({r = r, r1 = randf_range(0.42, 1.18) if early else r + randf_range(-0.05, 0.16), h = h, a = randf_range(0.10, 0.62) if early else randf_range(-0.16, 1.70) * (0.35 + 0.65 * randf()), go = 0.05 + (0.62 - h) * (0.16 if early else 0.75) + randf() * 0.05, t = -1.0, b = Basis.from_euler(Vector3(randf() * 6.0, randf() * 6.0, randf() * 6.0)), front = early, lift = 0.012 + 0.020 * float(randf() < 0.25), spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()})
	var put := func(d: float) -> void:
		var a := st.room.door_angle
		for i in N:
			var q: Dictionary = ps[i]
			if q.t < 0.0 and a > q.go: q.t = 0.0
			if q.t >= 0.0: q.t += d
			var k := clampf(q.t / 0.42, 0.0, 1.0); var kk := 1.0 - pow(1.0 - clampf(q.t / 0.95, 0.0, 1.0), 2.0); var y: float = maxf(q.lift, q.h * (1.0 - k * k) + q.lift); var ang: float = lerpf(-0.10, q.a, kk); var r: float = lerpf(q.r, q.r1, kk); var hop := 0.03 * sin(clampf((q.t - 0.42) / 0.2, 0.0, 1.0) * PI)
			if q.front: q.a = maxf(q.a, a + 0.045 / r) if q.t > 0.6 else q.a
			elif a > 0.0: ang = minf(ang, a - 0.055 / r)
			mm.set_instance_transform(i, Transform3D(Basis(q.spin, (kk + (float(q.a) * 9.0 if q.front else 0.0)) * 4.0) * (q.b as Basis), HINGE + Vector3(-cos(ang) * r, y + hop, -sin(ang) * r + (0.13 if q.t < 0.0 else 0.13 * (1.0 - kk)))))
	var brick := st.D.prop("styroblock", Vector3(-0.26, 0, 2.02), 0.0, 0.95); brick.rotation.y = 0.12; var bk := {k = 0.0}
	st.every(func(t: float, d: float) -> void:
		put.call(d); brick.rotation.x = -PI / 2 * float(bk.k); brick.position.y = 0.075 * sin(float(bk.k) * PI / 2) * 0.95; var b := sin(t * 1.55); film.scale = fs * Vector3(1.0 - 0.012 * b, 1.0, 1.42 + 0.30 * b); for i in paper.size(): paper[i].position = (rest[i] as Vector3) + Vector3(0, 0, 0.012 + 0.030 * b))
	put.call(0.0); _snd(st, "scrape", -4, 1.6); st.room.door_shake = 0.6; await st.wait(0.25); st.swing(0.11, 0.9, Stage.OUT); await st.move(Vector3(-0.36, 1.12, 0.42), Vector3(-0.42, 0.42, 2.0), 1.15); st.mark("reveal")
	st.swing(0.55, 0.80, Stage.OUT); st.later(1.2, func() -> void: st.swing(1.10, 0.85, Stage.OUT)); st.later(2.6, func() -> void: st.swing(1.95, 1.2, Stage.OUT)); st.later(1.25, func() -> void: st.tw(0.55, func(k: float) -> void: bk.k = k, Stage.IN)) # three shoves, as the sound has them
	await st.move(Vector3(-0.34, 0.74, 0.55), Vector3(-0.30, 0.16, 1.95), 2.2); st.mark("key"); await st.wait(0.5)
	await st.move(Vector3(-0.10, 1.52, 1.35), _in(st, Vector3(0.10, 1.10, -2.2)), 1.7); st.mark("peak"); _lower(st, 0.9); st.later(1.0, func() -> void: _snd(st, "breath", -7, 0.55, _in(st, Vector3(0, 1.3, -2.2)))); await st.move(Vector3(-0.10, 1.40, 3.42), _in(st, Vector3(0.13, 1.31, -2.15)), 2.0); st.mark("resolve"); await st.wait(1.7)

## Eleven years on a folding chair, and then you are really there.
func audit() -> void:
	var c := st.load_set("audit"); c.ticks.pop_back(); var p := _first(c); p.rotation = Vector3.ZERO; var old := _piece(st, "clipboard2", Vector3(0.03, 0.86, -2.16)); old.visible = false
	var pad := c.node(); var bd := c.prop("clipboard2", Vector3.ZERO, 0, 0.95, pad); bd.transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)).scaled(Vector3.ONE * 0.95), Vector3(0, -0.012, -0.05)); var form := c.node(); form.reparent(pad, false); form.transform = bd.transform.orthonormalized() * Transform3D(Basis(), Vector3(0, 0, 0.0085))
	c.box(Mats.flat(Color(0.90, 0.89, 0.83), 0.9), Vector3(0.196, 0.262, 0.0012), Vector3(0, -0.018, 0), Vector3.ZERO, form); var ink := Color(0.10, 0.11, 0.14); c.write("ANNUAL AUDIT, DOOR", Vector3(0, 0.090, 0.0012), 0.0145, ink, 0, 1.0, form, "gothic")
	for i in 5: c.write(["guard awake", "sign straight", "code is not 1234", "door shut", "speech"][i], Vector3(0.007, 0.052 - i * 0.033, 0.0012), 0.0155, ink, 0, 1.0, form, "typed"); var bx := Mats.flat(ink, 0.9); for q: Array in [[Vector3(0.018, 0.0014, 0.0005), Vector3(0, 0.009, 0)], [Vector3(0.018, 0.0014, 0.0005), Vector3(0, -0.009, 0)], [Vector3(0.0014, 0.018, 0.0005), Vector3(0.009, 0, 0)], [Vector3(0.0014, 0.018, 0.0005), Vector3(-0.009, 0, 0)]]: c.box(bx, q[0], (q[1] as Vector3) + Vector3(-0.080, 0.052 - i * 0.033, 0.0010), Vector3.ZERO, form)
	var blue := Mats.flat(Color(0.05, 0.10, 0.55), 0.6); var tk := [c.box(blue, Vector3(0.012, 0.0028, 0.0006), Vector3(-0.0835, 0.052 - 4 * 0.033 - 0.0010, 0.0016), Vector3(0, 0, -0.85), form), c.box(blue, Vector3(0.030, 0.0028, 0.0006), Vector3(-0.0705, 0.052 - 4 * 0.033 + 0.0065, 0.0016), Vector3(0, 0, 0.95), form)]; for x: Node3D in tk: x.visible = false
	# the board lies on his thighs, and he can write on it
	var lap := {on = true, turn = 0.0}; var pen := c.item("pen", Vector3.ZERO); p.hold(pen, "r"); var hand := {k = 0.0}; var bi := bd.transform.orthonormalized().affine_inverse(); var fingers := Shift.Bend.on(p); fingers.bow = [12.0, 16.0, 10.0]
	st.every(func(t: float, _d: float) -> void:
		fingers.fist.l = move_toward(fingers.fist.l, 1.0 if lap.on else 0.0, _d * 3.0); if not lap.on: return
		var kn := (p.bone_at("calf_l") + p.bone_at("calf_r")) / 2; var th := (p.bone_at("thigh_l") + p.bone_at("thigh_r")) / 2; var y := (kn - th).normalized(); y = (y + Vector3.UP * 0.16).normalized(); var x := y.cross(Vector3.UP).normalized() ; var n := x.cross(y).normalized(); pad.global_transform = Transform3D(Basis(x, y, n), th.lerp(kn, 0.88) + Vector3(0, 0.100 + 0.030 * sin(float(lap.turn) * PI), 0)) * Transform3D(Basis(Vector3.BACK, PI * float(lap.turn)), Vector3.ZERO) * bi; var lp := pad.global_transform * bi.affine_inverse() * Transform3D(Basis(Vector3.BACK, -PI * float(lap.turn)), Vector3.ZERO)
		if p.seated and hand.k >= 0.0: p.hand_to("l", lp * Vector3(-0.118, -0.085, 0.022)); p.hand_to("r", lp * (Vector3(0.168, -0.085, 0.050)).lerp(Vector3(-0.020 + 0.006 * sin(t * 13.0) * float(hand.k), -0.120, 0.045), hand.k)))
	p.look_at_point(_in(st, Vector3(0.05, 0.75, -1.9))); _snd(st, "tock1", -14, 0.8, st.DOOR); var z0 := p.position.z; var shift := func(z: float, dur: float) -> void: var was := p.position.z; st.tw(dur, func(k: float) -> void: p.position.z = lerpf(was, z, k)) # his feet stay where they are
	await st.wait(0.3); st.move(Vector3(-0.70, 1.52, 0.86), Vector3(-0.42, 1.30, 2.2), 1.4); await st.wait(0.4); await st.swing(0.30, 1.2, Stage.OUT); await st.move(Vector3(-0.70, 1.44, 1.10), _in(st, Vector3(0.06, 1.12, -2.4)), 0.7); st.mark("reveal"); await st.wait(0.2)
	p.look_at_point(_in(st, Vector3(0.40, 1.50, 0.6))); p.express("wide", 0.8); await st.wait(0.6); st.swing(1.95, 1.9); await st.move(Vector3(-0.16, 1.54, 1.10), _in(st, Vector3(0.05, 1.32, -2.3)), 1.9); p.look_at_point(_in(st, Vector3(0.12, 1.55, 0.9)))
	st.mark("key"); lap.on = false; p.hand_to("l", Vector3.INF); p.hand_to("r", Vector3.INF); p.hold(pad, "l"); p.sit(false); shift.call(z0 + 0.34, 0.7); await st.wait(0.75); p.express("wide", 0.2); p.express("sad", 0.5); p.look_at_point(_in(st, Vector3(0.95, 1.35, -3.1))); await st.wait(0.75); p.look_at_point(_in(st, Vector3(0.10, 0.9, -1.3))) # the first line of his speech is on the easel
	await st.wait(0.45); p.sit(true); shift.call(z0, 0.7); st.move(Vector3(-0.22, 1.50, 2.55), _in(st, Vector3(0.05, 0.95, -2.2)), 1.9); await st.wait(0.95); lap.on = true; pad.reparent(c); p.express("sad", 1.0); p.look_at_point(_in(st, Vector3(0.05, 0.75, -1.9))); await st.wait(0.95); st.mark("peak")
	var at := {k = 0.0}; var from := st.base; st.every(func(_t: float, _d: float) -> void: if at.k > 0.0: var g := form.global_transform; var eye := g.origin + Vector3(-0.02, 0.50, -0.20); st.base = from.interpolate_with(Stage.look(eye, g.origin + Vector3(0, 0, 0.012)), at.k))
	_lower(st, 0.6); _to(st, hand, "k", 1.0, 0.9); from = st.base; st.tw(1.4, func(k: float) -> void: st.fov = -12.0 * k); await _to(st, at, "k", 1.0, 1.4); _snd(st, "write", -2, 1.0, form.global_position); await st.wait(0.2); tk[0].visible = true; await st.wait(0.14); tk[1].visible = true; await st.wait(0.15); pen.reparent(form); var pw := pen.transform; var len := c.box_of(pen).y; var pb := Hands.lay(Vector3.UP, Vector3.BACK, Vector3(0.98, 0.17, 0), Vector3.BACK); st.tw(0.3, func(k: float) -> void: pen.transform = pw.interpolate_with(Transform3D(pb * Basis().scaled(pw.basis.get_scale()), Vector3(0.010, -0.114, 0.0065) - pb * Vector3(0, len * 0.5, 0)), k); fingers.fist.r = k) # he puts the pen down
	_to(st, hand, "k", 0.0, 0.5); await st.wait(0.3); _snd(st, "paper", -8, 0.9, form.global_position); await _to(st, lap, "turn", 1.0, 0.75); st.mark("resolve"); await st.wait(1.3)

## They are still holding the applause.
func ribbon() -> void:
	var c := st.load_set("party"); var ps := _all(c); var her: Person = _near_person(st, Vector3(1.12, 0, -2.87)); for p: Person in ps: p.pose("clap_held"); p.express("smile", 0.8)
	c.prop("balloonold", Vector3(0.52, 0.0, -1.32), 0.7, 1.0, null, Color("#c9a24b")); c.prop("balloonold", Vector3(-0.62, 0.0, -1.62), 2.7, 0.9, null, Color("#a83c34"))
	await st.wait(0.3); st.room.unbolt(0.4); st.move(Vector3(-0.30, 1.60, 0.30), Vector3(0, 1.40, 2.4), 1.2); await st.wait(0.3)
	var bones := []; var el := her.sk.find_bone("eye_l"); var er := her.sk.find_bone("eye_r"); var hold_it := func() -> void: for p: Person in ps: p.freeze(); if p == her: bones.append(Basis(her.sk.get_bone_pose_rotation(el))); bones.append(Basis(her.sk.get_bone_pose_rotation(er)))
	var e := {y = 0.0, p = 0.0}; st.every(func(_t: float, _d: float) -> void: for i in bones.size(): her.sk.set_bone_pose_rotation([el, er][i], (Basis.from_euler(Vector3(e.p, e.y, 0)) * (bones[i] as Basis)).get_rotation_quaternion()))
	st.swing(1.9, 2.4, Stage.IO); st.later(2.1, func() -> void: st.mark("reveal")); await st.wait(0.6)
	await st.move(Vector3(0.05, 1.56, 1.55), _in(st, Vector3(0, 1.32, -2.4)), 1.8); st.mark("key"); st.later(0.9, hold_it); var face := her.bone_at("head") + Vector3(0, 0.05, 0)
	_lower(st, 0.8); await st.move(Vector3(-0.42, 1.50, 3.28), _in(st, Vector3(0.30, 1.30, -2.6)), 1.7); face = her.bone_at("head") + Vector3(0, 0.05, 0); st.tw(1.2, func(k: float) -> void: st.fov = -30.0 * k); await st.move(Vector3(-0.78, 1.53, 4.02), face, 1.2); await st.wait(0.4)
	await st.tw(0.09, func(k: float) -> void: e.y = 0.50 * k; e.p = 0.26 * k, Stage.LIN); await st.wait(0.35); await st.move(Vector3(-0.80, 1.50, 3.98), _in(st, Vector3(1.60, 0.82, -2.78)), 0.55); await st.wait(0.55); await st.move(Vector3(-0.80, 1.54, 4.10), face + Vector3(0.0, 0.01, 0), 0.7); await st.wait(0.35)
	var to := her.global_transform.affine_inverse() * st.base.origin - her.global_transform.affine_inverse() * face; var y1 := atan2(to.x, to.z); st.mark("peak"); await st.tw(0.10, func(k: float) -> void: e.y = lerpf(0.50, clampf(y1, -0.5, 0.5), k); e.p = lerpf(0.26, 0.02, k), Stage.LIN); st.move(Vector3(-0.82, 1.545, 4.20), face + Vector3(0.0, 0.015, 0), 1.6, Stage.OUT); await st.wait(1.6); st.mark("resolve"); await st.wait(1.0)

## The water stands in the frame, and it is curious.
func geraldsroom() -> void:
	var c := st.load_set("water"); for x in c.get_children(): if x is MeshInstance3D and x.mesh is QuadMesh and x.position.distance_to(Vector3(0, 1.03, 0.015)) < 0.05: x.visible = false
	var sh: Shader = load("res://shaders/scene_geraldsroom.gdshader"); var m := ShaderMaterial.new(); m.shader = sh; var q := QuadMesh.new(); q.size = Vector2(1.06, 2.06); q.subdivide_width = 70; q.subdivide_depth = 136; var sf := c._mesh(q, m, Vector3(0, 1.03, -0.02), Vector3.ZERO, null); sf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var big := c.part("fish", Vector3(5.2, 2.05, -6.5), 0, 34.0); big.rotation.y = PI / 2; big.visible = false; var a := _arm(st); var w := {k = 0.0, pull = 0.0, f = 0.0, z = 0.0}; a.visible = false
	_snd(st, "groan", -6, 0.6); st.room.door_shake = 0.8; await st.wait(0.35); st.later(0.45, func() -> void: _snd(st, "bubble", -4, 0.6); st.swing(1.95, 1.5, Stage.OUT)); await st.move(Vector3(-0.06, 1.60, 0.10), Vector3(0, 1.28, 2.1), 1.2); st.mark("reveal"); _lower(st, 1.0); for x in c.get_children(): if x is Label3D and x.position.distance_to(Vector3(0.62, 1.45, -3.62)) < 0.22: x.queue_free()
	var mug := c.item("mug", Vector3(0, -40, 0), 2.6, 2.3); var mb := c.box_of(mug); mug.queue_free(); var cup := Place.new(c); var y := 1.33 + mb.y * 0.80; for t: Array in [["REGIONAL", 0.030], ["MANAGER", 0.030], ["OF THE MONTH", 0.0185], ["(EVERY MONTH)", 0.0165]]: cup.round_write([t[0]], Vector3(0.62, y, -3.62), minf(mb.x, mb.z) / 2.0 + 0.0015, minf(mb.x, mb.z) * 1.02, t[1], Color(0.65, 0.08, 0.06), "cooper"); y -= float(t[1]) * 1.25
	await st.move(Vector3(0.0, 1.56, 1.14), Vector3(0, 1.34, 3.2), 1.7)
	var mid := Vector3(0.16, 1.36, 2.12); a.visible = true; var flat := Hands.shape("flat"); var open := Hands.shape("open")
	st.every(func(t: float, _d: float) -> void:
		var tip := Vector3(0.17, 1.30, 1.66 + 0.24 * float(w.z)); var from := Vector3(0.42, 0.92, 1.25); var at := from.lerp(tip, w.k); at += Vector3(0.003 * sin(t * 1.7), 0.004 * sin(t * 2.3), 0); _reach(st, a, _w(at, Vector3(-0.10, 0.62, 0.78), Vector3(0.10, 0.75, -0.66)), 0.30); a.set_pose(_mix(open, flat, 0.35)); m.set_shader_parameter("at", Vector2(-mid.x, mid.y - 1.03)); m.set_shader_parameter("k", 0.17 * float(w.pull)); m.set_shader_parameter("ring", float(w.f)))
	w.f = 9.0; await _to(st, w, "k", 1.0, 1.1); st.mark("key"); await _to(st, w, "pull", 1.0, 1.1, Stage.OUT); await st.wait(0.25); st.later(0.42, func() -> void: w.f = 0.0; _to(st, w, "f", 1.6, 1.4, Stage.LIN)); _to(st, w, "z", 1.0, 0.6); await st.wait(0.6)
	big.visible = true; st.tw(5.6, func(k: float) -> void: var on := 1.0 - (1.0 - k) * (1.0 - k); big.position = Vector3(-5.2 + 6.9 * on, 2.05 + 0.12 * sin(k * 7.0), -6.5); big.rotation.y = PI / 2 + 0.10 * sin(k * 21.0) - 0.85 * smoothstep(0.55, 0.95, k), Stage.LIN) # and has a look who it is; st.shake = 0.1
	_to(st, w, "pull", 0.0, 1.2); _to(st, w, "k", 0.0, 0.9, Stage.IN); await st.wait(0.5); st.tw(2.0, func(k: float) -> void: st.fx("tint", Vector3(1.0 - 0.28 * k, 1.0 - 0.02 * k, 1.0)); st.fov = -10.0 * k); st.later(1.05, func() -> void: st.shake = 0.25)
	st.move(Vector3(-0.15, 1.52, 3.55), _in(st, Vector3(0.45, 1.44, -3.9)), 2.8); await st.wait(2.6); st.mark("peak"); st.tw(1.8, func(k: float) -> void: st.fov = -10.0 - 14.0 * k); await st.move(Vector3(-0.46, 1.52, 4.62), _in(st, Vector3(0.80, 1.52, -3.75)), 1.9, Stage.OUT); st.mark("resolve"); await st.wait(1.0)

## The stars are on the desk before you have turned round.
func personal() -> void:
	var c := st.load_set("bedroom"); st.room.bolts = 1.0; st.room.door_angle = 1.95; st.spot_k = 0.35; var im := Image.create(256, 256, false, Image.FORMAT_RGB8); im.fill(Color(0.02, 0.02, 0.03)); var r := RandomNumberGenerator.new(); r.seed = 9
	for i in 46:
		var a := r.randf() * TAU; var d := sqrt(r.randf()) * 112.0; var x0 := 128.0 + cos(a) * d; var y0 := 128.0 + sin(a) * d; var R := r.randf_range(4.0, 10.0); var tw := r.randf() * TAU
		for x in range(int(x0 - R), int(x0 + R) + 1): for y in range(int(y0 - R), int(y0 + R) + 1): var v := Vector2(x - x0, y - y0); var an := absf(fposmod(v.angle() + tw, TAU / 5.0) - TAU / 10.0) / (TAU / 10.0); if v.length() < R * lerpf(0.40, 1.0, pow(an, 1.6)) and x > 0 and y > 0 and x < 255 and y < 255: im.set_pixel(x, y, Color.WHITE)
	var l := SpotLight3D.new(); st.D.add_child(l); l.light_projector = ImageTexture.create_from_image(im); l.spot_range = 9.0; l.spot_angle = 33.0; l.spot_attenuation = 0.7; l.spot_angle_attenuation = 0.2; l.light_energy = 9.0; l.light_color = Color(1.0, 0.80, 0.42); l.shadow_enabled = true; l.light_size = 0.0; l.light_specular = 0.1; var from := _in(st, Vector3(0.50, 0.17, -0.92)); l.position = from
	var hd := c.node(Vector3(0.50, 0, -0.92)); c.cyl(Mats.flat(Color(0.75, 0.30, 0.24), 0.4), 0.075, 0.05, Vector3(0, 0.025, 0), Vector3.ZERO, 0.065, hd); var dome := SphereMesh.new(); dome.radius = 0.075; dome.height = 0.075; dome.is_hemisphere = true; dome.radial_segments = 20; dome.rings = 8; var cap := c._mesh(dome, Mats.flat(Color(0.16, 0.20, 0.42), 0.35, 0.0, 0.25, Color(1.0, 0.70, 0.35)), Vector3(0, 0.05, 0), Vector3.ZERO, hd); cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 26: var a := i * 2.4; var y := 0.15 + 0.8 * fmod(i * 0.618, 1.0); var n := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)); c.ball(Chamber.glows(Color(1.0, 0.84, 0.5), 5.0), 0.0045, n * 0.0745, Vector3.ONE, cap).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bag := _in(st, Vector3(0.22, 0.16, -2.02)); var card := _in(st, Vector3(-0.10, 0.17, -2.90)); var aim := {at = Vector3(-0.9, 1.35, -1.9)}; var go := func(to: Vector3, dur: float, e := Stage.IO) -> Signal: var a: Vector3 = aim.at; return st.tw(dur, func(k: float) -> void: aim.at = a.lerp(to, k), e)
	st.every(func(_t: float, d: float) -> void: l.transform = Stage.look(from, aim.at, l.get_meta("roll", 0.0)); l.set_meta("roll", float(l.get_meta("roll", 0.0)) + d * 0.35); cap.rotation.y += d * 0.8)
	st.later(0.7, func() -> void: st.mark("reveal"))
	st.move(Vector3(-0.05, 1.58, -0.70), Vector3(0.0, 1.10, -1.6), 1.2); await go.call(Vector3(0.7, 1.15, -1.9), 1.9, Stage.LIN); go.call(Vector3(2.2, 1.0, 0.6), 1.3, Stage.IN)
	st.tw(1.6, func(k: float) -> void: st.spot_k = 0.35 + 0.65 * k); await st.move(Vector3(-0.10, 1.58, 0.15), Vector3(0.0, 1.10, 3.4), 1.5); aim.at = _in(st, Vector3(-1.9, 1.0, -2.6)); _lower(st, 0.9); go.call(bag, 2.6); await st.move(Vector3(0.02, 1.36, 2.05), bag + Vector3(-0.05, 0.0, 0), 2.6); st.mark("key"); await st.wait(0.35)
	go.call(card + Vector3(0, 0.02, 0), 1.5); await st.move(Vector3(0.15, 0.62, 4.18), card, 1.9); st.mark("peak"); await st.wait(1.1)
	var quilt := _piece(st, "quilt", Vector3(-1.30, 0, -2.85)); quilt.visible = false; c.prop("quiltopen", Vector3(-1.30, 0, -2.85), 0, 1.0, null, Color("#a83c34")); go.call(_in(st, Vector3(-1.15, 0.62, -3.1)), 1.7); await st.move(Vector3(0.10, 1.02, 3.72), _in(st, Vector3(-1.22, 0.52, -3.05)), 1.8); st.mark("resolve"); await st.wait(1.7)

## You look rested.
func tomorrow() -> void:
	var c := st.load_set("morning"); c.ticks.clear(); var me := _near_person(st, Vector3(-0.32, 0, -2.30)); var rel := _near_person(st, Vector3(0.62, 0, -2.42)); me.hand_to("r", Vector3.INF); var pad := _piece(st, "clipboard2", Vector3(-0.02, 1.06, -2.06)); st.heard(me)
	me.place(_in(st, Vector3(-0.34, 0, -2.25)), me.global_rotation.y); rel.look_at_point(_in(st, Vector3(-0.3, 1.6, -2.2))); rel.pose("talk"); me.pose(""); me.look_at_point(_in(st, Vector3(0.6, 1.62, -2.4))); me.express("smile", 1.0); rel.express("smile", 0.9)
	st.snd.one("far_voice", -9, 1.2, _in(st, Vector3(0.2, 1.5, -2))); await st.wait(0.3); st.room.unbolt(0.5); st.move(Vector3(0.20, 1.60, -0.30), Vector3(-0.05, 1.40, 2.4), 1.7); await st.wait(0.5); _snd(st, "door_move", -8, 1.2); st.swing(1.35, 2.0, Stage.IO); await st.wait(1.0); st.mark("reveal"); me.act("laugh"); rel.act("laugh"); _lower(st, 0.6); st.tw(2.4, func(k: float) -> void: st.fov = -24.0 * k); await st.move(Vector3(0.02, 1.57, 0.95), _in(st, Vector3(0.08, 1.38, -2.2)), 1.2)
	me.act("sign", pad.global_position); _snd(st, "write", -10, 1.0, pad.global_position); st.move(Vector3(-0.02, 1.57, 1.38), _in(st, Vector3(-0.12, 1.40, -2.2)), 1.3); await st.wait(1.30); me.express("smile", 0.35); me.look_at_point(st.base.origin); rel.look_at_point(_in(st, Vector3(1.2, 0.9, -3.3))); rel.pose(""); await me.turn_to(st.base.origin); st.later(0.75, func() -> void: st.mark("key")); me.act("hush", Vector3.INF, true); me.express("purse", 0.6); st.tw(1.2, func(k: float) -> void: st.fov = -24.0 - 10.0 * k); st.move(Vector3(-0.08, 1.58, 1.50), _in(st, Vector3(-0.33, 1.50, -2.25)), 1.2); await st.wait(1.5); me.release(); me.express("purse", 0.0)
	me.walk_to(_in(st, Vector3(0.34, 0, -0.52)), 1.0, me.global_rotation.y); st.tw(1.4, func(k: float) -> void: st.fov = -34.0 * (1.0 - k)); st.move(Vector3(-0.16, 1.54, 0.58), Vector3(-0.30, 1.42, 2.2), 1.7); await st.wait(0.9)
	var a := _arm(st, true); a.visible = false; var q := {k = 0.0}; var gh := GapHand.on_leaf(st.room.n.door_leaf, 1.30); st.undo.append(func() -> void: if is_instance_valid(gh): gh.queue_free()) # it knows where the edge is and how fingers lie on it; the arm is the other one
	st.every(func(t: float, _d: float) -> void: # the palm lies against the edge, the fingers come round it, the arm goes back through the gap
		var k := float(q.k); var w := gh.global_transform.orthonormalized() * (gh._over(0.0015 * sin(t * 2.0)) as Transform3D).translated(Vector3(0.012 + 0.03 * (1.0 - k), 0, -0.006 - 0.16 * (1.0 - k))); a.put(w, Vector3(-0.20, 1.16, 2.50), Vector3(0.3, -1.0, 0.2)); a.set_pose(_mix(Hands.shape("open"), gh._shut, 0.25 + 0.75 * k)))
	var lm := st.light(0, Color(1.0, 0.90, 0.78), 0.0, Vector3(-0.95, 1.90, 0.85)); st.tw(1.0, func(k: float) -> void: lm.light_energy = 1.1 * k); st.swing(0.40, 2.0, Stage.IO); await st.wait(1.0); a.visible = true; await _to(st, q, "k", 1.0, 0.5); await st.wait(0.35); me.visible = false; await st.move(Vector3(-0.68, 1.45, 1.10), Vector3(-0.45, 1.31, 2.0), 1.1); st.mark("peak"); await st.swing(0.27, 1.0, Stage.OUT); st.mark("resolve"); await st.wait(1.2)
	_to(st, q, "k", 0.0, 0.18); await st.swing(0.0, 0.30, Stage.IN); a.visible = false; st.shake = 0.15; await st.wait(0.3)

## Reception is carpeted.
func hell() -> void:
	var c := st.load_set("hell"); _fit(c, "appointment", 0.77); var her := _first(c); her.pose("inspect"); her.look_at_point(her.bone_at("grip_r")); var pen := c.item("pen", Vector3.ZERO); pen.visible = false; var gold := _in(st, Vector3(0.42, 1.112, -3.10))
	await st.wait(0.35); st.room.unbolt(0.6); st.swing(1.95, 2.6, Stage.IO); await st.move(Vector3(-0.10, 1.60, 0.25), Vector3(0, 1.45, 2.4), 1.4); st.every(func(_t: float, _d: float) -> void: if her.pose_name == "inspect": her.look_at_point(her.bone_at("grip_r") + Vector3(0, 0.26, -0.22))); for w: Array in [[Color(1.0, 0.60, 0.38), 0.9, Vector3(-0.30, 2.05, -4.50), 1.7], [Color(1.0, 0.76, 0.52), 0.40, Vector3(-0.10, 1.62, -3.35), 1.3]]: c.lamp(w[0], w[1], w[2], w[3]).light_specular = 0.15 # her hair stands out against the rack
	await st.move(Vector3(0.0, 1.56, 1.30), her.bone_at("head"), 1.1); st.mark("reveal"); _lower(st, 0.7) # three steps on the carpet, and at 1.9 the bell under your finger
	var a := _arm(st, false); var q := {k = 0.0}; var point := Hands.shape("point"); a.visible = false; st.every(func(_t: float, _d: float) -> void: var f := Vector3(-0.10, -0.50, 0.86).normalized(); var tip := (gold + Vector3(0.10, -0.22, -0.40)).lerp(gold + Vector3(0, 0.075, 0), smoothstep(0.0, 0.7, float(q.k))); tip.y -= 0.028 * smoothstep(0.7, 1.0, float(q.k)); _reach(st, a, _w(tip - f * 0.172, f, Vector3(0.12, 0.88, 0.46)), 0.28); a.set_pose(point); a.visible = q.k > 0.02)
	st.later(1.05, func() -> void: _to(st, q, "k", 1.0, 0.85)); st.later(2.0, func() -> void: _to(st, q, "k", 0.0, 0.8, Stage.IN)); await st.move(Vector3(-0.10, 1.50, 4.58), her.bone_at("head") + Vector3(0, -0.12, 0), 1.85); await st.wait(0.45)
	her.pose(""); her.look_at_point(st.base.origin); her.express("squint", 0.25); await st.wait(0.9); st.mark("key"); her.look_at_point(Vector3(st.base.origin.x, 0.05, st.base.origin.z - 0.1)); her.express("sad", 0.35); await st.wait(0.9); her.look_at_point(st.base.origin + Vector3(0.10, -0.32, 0)); await st.wait(0.8); her.look_at_point(st.base.origin); her.express("purse", 0.6); her.express("squint", 0.0); await st.wait(0.7)
	pen.visible = true; pen.reparent(c, false); var hd := c.node(); pen.reparent(hd, false); pen.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 0, 0.02)); her.hold(hd, "r"); var door := _in(st, Vector3(1.225, 1.28, -5.56)); her.turn_to(her.global_position + Vector3(-1.0, 0, 0.35)); her.look_at_point(st.base.origin); her.act("point", Vector3.INF, true); await st.wait(0.8); st.mark("peak"); her.look_at_point(door)
	await st.move(Vector3(0.24, 1.50, 4.62), door.lerp(her.bone_at("grip_r"), 0.35), 1.6); await st.move(Vector3(0.28, 1.48, 4.82), door.lerp(her.bone_at("grip_r"), 0.25), 1.1, Stage.OUT); st.mark("resolve"); await st.wait(1.2)

## It works, because it always works.
func wronggame() -> void:
	var c := st.load_set("vent"); for x in c.get_children():
		if x is SpotLight3D and x.position.distance_to(Vector3(0.52, 0.06, -1.82)) < 0.1: x.visible = false
		elif x is Node3D and x.position.distance_to(Vector3(0.62, 0.035, -1.75)) < 0.02: x.visible = false
	var tq := _torch(st, 12.0, 7.0); var o: Node3D = tq[0]; var l: SpotLight3D = tq[1]; var face: MeshInstance3D = tq[2]; var q := {x = -0.75, z = 4.05, yaw = 2.75, v = 1.45, roll = 0.0, on = 1.0}; var foot := Vector3(-0.12, 0.0, 0.84)
	st.every(func(t: float, d: float) -> void:
		o.transform = Transform3D(Basis(Vector3.UP, q.yaw) * Basis(Vector3.BACK, q.roll), Vector3(q.x, 0.034, q.z)); var e: float = q.on; if e > 0.0 and e < 1.0: e *= 0.25 + 0.75 * float(sin(t * 47.0) + sin(t * 31.0) > 0.2); l.light_energy = 12.0 * e; face.visible = e > 0.1; l.visible = e > 0.02)
	_snd(st, "unlock", 0, 1.3); st.room.unbolt(0.16); await st.wait(0.12); _snd(st, "axedoor", -8, 0.8); st.shake = 0.35; st.swing(2.05, 0.50, Stage.OUT); st.later(0.50, func() -> void: st.swing(1.80, 0.9, Stage.IO))
	# you have a torch of your own. It would only make this harder to follow
	var had = st.g.state.flash; st.undo.append(func() -> void: st.g.state.flash = had); await st.move(Vector3(-0.16, 1.60, 0.02), Vector3(-0.10, 1.05, 2.6), 0.75); st.mark("reveal"); st.later(0.35, func() -> void: st.mark("key")); _lower(st, 0.6); st.later(0.35, func() -> void: st.g.state.flash = false)
	var a := Vector3(-0.62, 0, 3.60); var roll := func(k: float) -> void: var j := 1.0 - pow(1.0 - k, 1.7); var b := Vector3(-0.42, 0, 2.2); var p := a.lerp(b, j).lerp(b.lerp(foot, j), j); var was := Vector3(q.x, 0, q.z); q.x = p.x; q.z = p.z; q.roll += (p - was).length() / 0.030; q.yaw = lerpf(lerpf(2.1, 1.35, j), 0.30, smoothstep(0.55, 1.0, k)) # the head is the heavy end
	var over := st.light(0, Color(0.72, 0.86, 1.0), 0.0, foot + Vector3(-0.35, 0.75, 0.30)); st.tw(1.5, func(k: float) -> void: over.light_energy = 0.30 * k)
	st.move(Vector3(-0.12, 1.56, 0.44), _in(st, Vector3(0.15, 0.55, -2.2)), 0.7); await st.wait(0.75); st.tw(2.1, roll, Stage.LIN); await st.wait(0.25); st.tw(1.2, func(k: float) -> void: st.fov = -12.0 * k); await st.move(Vector3(-0.10, 0.94, 0.18), foot + Vector3(0.02, 0.02, 0.16), 1.35); await st.wait(0.45); st.tw(0.6, func(k: float) -> void: q.on = 0.85 - 0.55 * k); await st.wait(0.62); q.on = 0.0; await st.wait(0.2); st.mark("peak")
	# no. You have another look, and close it again
	await st.wait(0.2); st.tw(0.8, func(k: float) -> void: st.fov = -12.0 * (1.0 - k)); await st.move(Vector3(-0.12, 1.58, 0.06), _in(st, Vector3(0.10, 0.80, -2.4)), 0.9); await st.wait(0.35); _snd(st, "hinge", -4, 0.9); st.move(Vector3(-0.06, 1.50, -0.40), Vector3(-0.12, 0.47, 1.9), 1.05); await st.swing(0.0, 0.95, Stage.IN); _snd(st, "axedoor", -6, 1.0); st.shake = 0.3; st.room.door_shake = 0.8; await st.wait(0.12); st.mark("resolve"); await st.wait(0.45); q.on = 0.6; await st.wait(0.40); q.on = 0.0; await st.wait(0.75)
static func _first(of: Node) -> Person:
	for x in of.get_children(): if x is Person: return x
	return null
## A smooth way through several points
static func _cr(p: Array, k: float) -> Vector3:
	var n := p.size() - 1; var x := clampf(k, 0.0, 1.0) * n; var i := mini(int(x), n - 1); var a: Vector3 = p[maxi(i - 1, 0)]; var b: Vector3 = p[i]; var c: Vector3 = p[i + 1]; var d: Vector3 = p[mini(i + 2, n)]; return b.cubic_interpolate(c, a, d, x - i)
## The head goes along one line of points while the eyes go along another
static func _path(s: Stage, at: Array, to: Array, dur: float, e := Stage.IO) -> Signal: return s.tw(dur, func(k: float) -> void: s.base = Stage.look(_cr(at, k), _cr(to, k)), e)
## No lamp burns in the place behind the door
static func _black(s: Stage) -> void:
	for x in s.ch.find_children("*", "Light3D", true, false) + s.ch.find_children("*", "ReflectionProbe", true, false): x.visible = false
	s.ch.glow_e = 0.0
## Fine white dust, or crumbs: n pieces in a box, falling
static func _crumbs(s: Stage, n: int, mid: Vector3, area: Vector3, speed := 0.5, size := 0.006, col := Color(0.62, 0.60, 0.56)) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var b := BoxMesh.new(); b.size = Vector3(1, 0.7, 0.8); mm.mesh = b; mm.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Mats.flat(col, 1.0); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.D.add_child(o); var ps := []
	for i in n: ps.append([Vector3(randf_range(-area.x, area.x), randf() * area.y, randf_range(-area.z, area.z)), randf_range(0.35, 1.0) * speed, Basis.from_euler(Vector3(randf() * 6.0, randf() * 6.0, 0)), size * (0.3 + 1.2 * pow(randf(), 3.0))])
	var t0 := s.T; s.every(func(t: float, _d: float) -> void: for i in n: var q: Array = ps[i]; var p: Vector3 = q[0]; var y := area.y - fposmod(area.y - p.y + (s.T - t0) * float(q[1]), area.y); mm.set_instance_transform(i, Transform3D((q[2] as Basis).rotated(Vector3.UP, t * float(q[1]) * 3.0).scaled(Vector3.ONE * float(q[3])), mid + Vector3(p.x + 0.03 * sin(t * 0.8 + i), y, p.z)))); return o

## Four thousand strokes and one that is wet.
func counting() -> void:
	var c := st.load_set("tally"); _black(st); var bulb := _piece(st, "barebulb", Vector3(0.62, 2.1, -3.15)); if bulb: bulb.visible = false
	var red := Mats.flat(Color(0.62, 0.02, 0.015), 0.12); var runs := []; for q: Array in [[-0.075, 0.150, 0.16], [0.020, 0.172, 0.30], [0.098, 0.138, 0.11]]: runs.append([c.box(red, Vector3(0.0055, 1.0, 0.003), Vector3(0.255 + q[0], 1.40 - q[1], -3.8965)), c.ball(red, 0.0052, Vector3(0.255 + q[0], 1.40 - q[1], -3.895), Vector3(1.0, 1.5, 0.7)), 1.40 - q[1], q[2]])
	st.every(func(_t: float, _d: float) -> void: for i in runs.size(): var r: Array = runs[i]; var h: float = 0.012 + float(r[3]) * (1.0 - exp(-maxf(0.0, st.T - 5.0 - i * 0.5) * 0.28)); r[0].scale.y = h; r[0].position.y = float(r[2]) - h / 2; r[1].position.y = float(r[2]) - h)
	for i in 4: st.later([0.0, 0.34, 0.55, 0.90][i], func() -> void: _snd(st, "doorknock", -4, 0.95))
	var rim := OmniLight3D.new(); rim.light_color = Color(1.0, 0.90, 0.72); rim.omni_range = 0.62; rim.light_energy = 0.0; rim.light_volumetric_fog_energy = 0.0; st.D.add_child(rim); st.every(func(_t: float, _d: float) -> void: rim.global_position = st.base * Vector3(0.02, 0.02, -0.60)); st.tw(1.5, func(k: float) -> void: rim.light_energy = 0.55 * k)
	st.dim(0.10, 1.6); await st.wait(0.25); await st.move(Vector3(-0.30, 1.58, 0.85), Vector3(-0.25, 1.40, 2.0), 1.4); st.room.unbolt(0.35); await st.wait(0.35); _snd(st, "creak", -9, 0.75); st.swing(1.30, 2.6, Stage.IO); await st.wait(0.45); st.mark("reveal")
	await st.wait(0.2); st.mark("key") # a knock for each mark, and the last one wet, seven seconds on
	await _path(st, [st.base.origin, Vector3(-0.34, 1.57, 1.50), Vector3(-0.10, 1.55, 2.55), Vector3(0.12, 1.52, 3.30), Vector3(0.12, 1.50, 3.70), Vector3(-0.06, 1.50, 4.30)], [st.ahead(1.2), Vector3(-0.60, 1.38, 2.4), Vector3(-1.55, 1.42, 3.35), Vector3(-1.55, 1.60, 5.2), Vector3(-0.35, 2.72, 5.5), Vector3(0.60, 1.90, 6.0)], 5.6); var hs := st.you.both; var tb := st.you.torch.body; var t0 := tb.position; var h0 := hs.position; st.undo.append(func() -> void: hs.position = h0; tb.position = t0); st.later(0.3, func() -> void: st.tw(1.1, func(k: float) -> void: hs.position = h0 + Vector3(0.06, -0.40, 0.12) * k; tb.position = t0 + Vector3(0.06, -0.40, 0.12) * k)); await st.move(Vector3(-0.16, 1.47, 4.92), Vector3(-0.255, 1.36, 6.0), 1.5); st.mark("peak"); await st.wait(0.5)
	st.tw(1.6, func(k: float) -> void: st.fov = -17.0 * k); await st.move(Vector3(-0.165, 1.478, 4.97), Vector3(-0.268, 1.372, 6.0), 1.6, Stage.OUT); st.mark("resolve"); await st.wait(1.5)

## Took your time.
func reunion() -> void:
	var c := st.load_set("guards"); var e := Vector3(0.05, 0, -2.0); var g := c.node(e); for x: Node3D in [_piece(st, "foldchair", e), _piece(st, "blanket", e + Vector3(0, 0.455, 0))] + _around(st, e + Vector3(0.02, 0.84, 0.26), 0.12): if x: x.reparent(g)
	var ps := _all(c); var old := _near_person(st, Vector3(-0.675, 0, -2.33)); var lap := _in(st, Vector3(0.05, 0.35, -3.0)); for p: Person in ps: p.look_at_point(lap)
	_snd(st, "far_voice", -6, 0.8, _in(st, Vector3(0, 1.2, -3))); await st.wait(0.35); st.move(Vector3(-0.34, 1.58, 0.74), Vector3(-0.30, 1.35, 2.1), 1.4); await st.wait(0.75); st.swing(1.95, 3.0); await st.wait(1.6); await st.move(Vector3(0.0, 1.56, 1.36), _in(st, Vector3(0.05, 1.05, -2.9)), 1.3); st.mark("reveal")
	var order := [old, _near_person(st, Vector3(0.98, 0, -3.47)), _near_person(st, Vector3(-0.88, 0, -3.47)), _near_person(st, Vector3(0.775, 0, -2.33))]; order.reverse(); for p: Person in order: p.look_at_point(st.base.origin); _snd(st, "cloth", -16, 1.0, p.global_position); await st.wait(0.34 if p != order[2] else 0.75)
	await st.wait(0.3); old.sit(false); _snd(st, "chair", -10, 0.8, old.global_position); await st.wait(1.45); await old.turn_to(_in(st, e)); var hit := old.act("foot_push"); st.move(Vector3(0.02, 1.36, 1.72), _in(st, Vector3(0.10, 0.62, -1.9)), 1.3); await st.wait(hit)
	st.mark("key"); st.later(0.85, func() -> void: st.mark("peak")); var r0 := g.rotation.y; st.tw(1.0, func(k: float) -> void: g.position = e + Vector3(0.05 * k, 0, 0.66 * k); g.rotation.y = r0 - 2.72 * k; g.rotation.z = 0.05 * sin(k * PI) * sin(k * 19.0), Stage.OUT)
	await st.wait(0.7); old.look_at_point(st.base.origin); await st.move(Vector3(0.06, 1.26, 1.86), _in(st, Vector3(0.02, 0.92, -1.95)), 1.7); for p: Person in ps: p.look_at_point(st.base.origin)
	st.mark("resolve"); await st.wait(1.7)

## Every single time somebody gets to about eight thousand.
func zerodays() -> void:
	var c := st.load_set("ladder"); var man := _first(c); man.look_at_point(_in(st, Vector3(-0.2, 0.8, -2.4))); man.pose("carry"); var tray := c.prop("box", Vector3.ZERO, 0, 0.62); tray.visible = false
	var B := Vector3(1.64, 2.3114, 1.9675); var ts := []; for i in 4: var o := st.D.node(B + Vector3(0.1657 - 0.1103 * i, 0, 0), PI); st.D.box(Mats.flat(Color(0.055, 0.057, 0.062), 0.35), Vector3(0.0935, 0.143, 0.004), Vector3.ZERO, Vector3.ZERO, o); st.D.box(Mats.flat(Color(0.01, 0.01, 0.01), 0.8), Vector3(0.0935, 0.0022, 0.0045), Vector3.ZERO, Vector3.ZERO, o); st.D.write("0", Vector3(0, -0.002, 0.0028), 0.135, Color(0.89, 0.87, 0.80), 0, 1.0, o, "gothicb"); o.visible = false; ts.append(o)
	var a := _arm(st, false, Color(2.15, 1.80, 1.30)); a.visible = false; for x in a.find_children("arm_sleeve", "", true, false) + a.find_children("arm_button", "", true, false): x.visible = false
	const BIG := 1.22; a.scale = Vector3.ONE * BIG; var cloth: StandardMaterial3D = Chamber.tile("cloth", Color("#c9bd9a"), 0.95, 3.0).duplicate(); cloth.uv1_triplanar = false; cloth.uv1_scale = Vector3(2, 6, 1); cloth.normal_enabled = false # the shirt he has on
	var sleeve := MeshInstance3D.new(); sleeve.mesh = ArrayMesh.new(); sleeve.material_override = cloth; sleeve.extra_cull_margin = 4.0; st.D.add_child(sleeve); sleeve.visible = false; var h := {k = 0.0, dig = 0.0, press = 0.0}
	st.sfx("unlock"); await st.wait(0.2); st.swing(1.52, 2.1); await st.move(Vector3(-0.12, 1.60, 0.10), Vector3(0, 1.45, 2.2), 1.2); await st.move(Vector3(-0.02, 1.56, 0.92), _in(st, Vector3(0.20, 1.86, -1.8)), 1.6); st.mark("reveal"); await st.wait(0.3); man.look_at_point(st.base.origin); await st.wait(0.6); man.act("shake_head"); _snd(st, "mybreath", -4, 0.75, _in(st, Vector3(0.2, 2.2, -1.6))); await st.wait(0.6)
	var way := _bent([_in(st, Vector3(-0.05, 1.95, -1.5)), Vector3(0.18, 1.85, 1.85), Vector3(0.36, 1.76, 0.80), Vector3(0.74, 2.24, 0.60), Vector3(1.64, 2.34, 1.84)], 0.13) # straight pieces with elbows between them, one more than people have
	st.light(0, Color(1.0, 0.90, 0.74), 1.0, Vector3(1.15, 1.75, 0.35)).light_specular = 0.1
	st.every(func(t: float, _d: float) -> void:
		var k: float = h.k; var goal := Vector3(1.64 + 0.1657 - 0.1103 * float(h.dig), 2.335, 1.845 + 0.040 * float(h.press)); var at := _on(way, k); var bk := _on(way, maxf(k - 0.05, 0.0)); at = at.lerp(goal, smoothstep(0.86, 1.0, k)); at += Vector3(0, 0.003 * sin(t * 3.0), 0); var f := (at - bk).normalized().lerp(Vector3(0.62, -0.10, 0.78), smoothstep(0.80, 1.0, k)).normalized(); var wr := at - f * 0.13 * BIG; var kw := maxf(0.0, k - 0.040); var s0 := wr - f * 0.016; var off := s0 - _on(way, kw); var pts := PackedVector3Array()
		a.visible = k > 0.06; sleeve.visible = a.visible; if not a.visible: return
		a.put(_w(wr / BIG, f, Vector3(0.1, 1, -0.35)), (wr - f * 0.55) / BIG, Vector3(0.0, -1.0, 0.2)); a.set_pose(Hands.shape("pinch"))
		for i in 150: var s := i / 149.0; var u := 1.0 - s * (0.55 + 0.45 * s); pts.append(_on(way, kw * u) + off * pow(u, 9.0))
		_long_sleeve(sleeve, pts))
	_snd(st, "cloth", -2, 0.8, Vector3(0.3, 1.7, 1.2)); man.act("reach_wall"); st.tw(3.0, func(k: float) -> void: h.k = k, Stage.IO); await st.wait(0.85)
	await _path(st, [st.base.origin, Vector3(0.30, 1.60, 0.40), Vector3(0.80, 1.63, -0.12), Vector3(1.10, 1.66, -0.10)], [st.ahead(2.0), Vector3(0.75, 1.85, 1.6), Vector3(1.25, 2.12, 1.9), Vector3(1.42, 2.22, 1.97)], 2.0); st.tw(1.6, func(k: float) -> void: st.fov = -12.0 * k); st.move(Vector3(1.52, 1.92, 0.78), B + Vector3(-0.06, 0.01, 0), 3.4)
	await st.wait(0.35); 
	for i in 4: # on the hooks at 0, 0.7, 1.4 and 2.3, as the sound has them
		await _to(st, h, "dig", float(i), maxf(0.02, [0.0, 0.70, 0.70, 0.90][i] - 0.27)); await _to(st, h, "press", 1.0, 0.12, Stage.IN); ts[i].visible = true
		if i == 0: st.mark("key")
		await _to(st, h, "press", 0.0, 0.14)
	st.mark("peak"); await st.tw(1.1, func(k: float) -> void: h.k = 1.0 - 0.60 * k, Stage.IN); h.k = 0.0; st.move(Vector3(1.48, 2.00, 0.80), B, 1.6); await st.wait(1.0); st.mark("resolve"); await st.wait(1.3)

## It lets you in on the second.
func punctual() -> void:
	var c := st.load_set("clocks"); var pend := c.find_children("s_gclock_swing*", "", true, false); if pend.is_empty(): pend = [_piece(st, "gclock", Vector3(-1.52, 0, -3.95)).find_child("*swing*", true, false), _piece(st, "gclock", Vector3(1.52, 0, -3.95)).find_child("*swing*", true, false)]
	var f0 := 1.0 - fmod(Time.get_unix_time_from_system(), 1.0); if f0 < 0.25: f0 += 1.0
	var steps := [0.10, 0.34, 0.66, 1.04, 1.46, 1.95]; var q := {n = 0, stop = 0.0, mute = 0.0}; var tick_ := func(loud: float) -> void: _snd(st, "tock1", loud, 1.0, _in(st, Vector3(0, 1.4, -2.5))); for i in 5: st.snd.one("tock%d" % (i % 2), loud - 8.0, 1.15 + 0.13 * i, _in(st, Vector3(1.7 if i % 2 else -1.7, 1.3, -1.0 - i * 0.6)), 0.004 * i)
	st.every(func(_t: float, _d: float) -> void:
		var n := int(floor(st.T - f0)) + 1
		if n > q.n and q.stop == 0.0:
			q.n = n; var i := n - 1; if q.mute == 0.0: tick_.call(-12.0 + minf(i, 5) * 2.4)
			if i == 0: st.room.unbolt(0.10)
			if i < steps.size(): var a := st.room.door_angle; st.tw(0.16, func(k: float) -> void: st.room.door_angle = lerpf(a, steps[i], k); st.spot_k = float(steps[i]) / 1.95, Stage.OUT))
	st.move(Vector3(-0.15, 1.58, 0.18), Vector3(0, 1.38, 2.1), 1.5); await st.wait(f0 + 2.1); st.later(2.15, func() -> void: st.mark("reveal")); await st.move(Vector3(0.0, 1.55, 1.05), _in(st, Vector3(0, 1.30, -3.0)), 2.5); st.mark("key"); st.move(Vector3(0.04, 1.52, 2.55), _in(st, Vector3(0, 1.45, -4.0)), 3.4)
	while fmod(st.T - f0, 1.0) < 0.9: await st.wait(0.02)
	q.mute = 1.0; while fmod(st.T - f0, 1.0) > 0.1: await st.wait(0.01)
	st.mark("peak"); await st.wait(2.96); q.stop = 1.0; c.made = false; var side := []; for p: Node3D in pend: side.append(p.rotation.z)
	st.tw(0.34, func(k: float) -> void: for i in pend.size(): pend[i].rotation.z = lerpf(side[i], 0.135, k), Stage.OUT); await st.move(Vector3(0.03, 1.50, 3.05), _in(st, Vector3(-0.10, 1.35, -4.0)), 1.1, Stage.OUT); await st.move(Vector3(-0.66, 1.30, 4.30), _in(st, Vector3(1.50, 1.02, -3.92)), 2.1); st.mark("resolve"); await st.wait(1.3)

## You have not moved. The door has.
func rollover() -> void:
	var c := st.load_set("void"); for x in c.get_children(): if x is MeshInstance3D and x.mesh is SphereMesh and (x.mesh as SphereMesh).radius > 30.0: x.visible = false
	var zero: Node3D = null; for x in c.get_children(): if x is Node3D and x.position.distance_to(Vector3(-0.35, 0, -11.5)) < 0.05: zero = x
	var sh: Shader = load("res://shaders/scene_rollover.gdshader"); var m := ShaderMaterial.new(); m.shader = sh; var sp := SphereMesh.new(); sp.radius = 38.5; sp.height = 77.0; var sky := c._mesh(sp, m, Vector3.ZERO, Vector3.ZERO, null); sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sky.visible = false
	var walls := []; for q: Array in [[Vector2(12, 24), Vector3(6.55, 1, 2.125)], [Vector2(12, 24), Vector3(-6.55, 1, 2.125)], [Vector2(1.12, 12), Vector3(0, 8.075, 2.125)], [Vector2(1.12, 12), Vector3(0, -6.0, 2.125)]]: walls.append(_quad(st, m, q[0], q[1]))
	var fr := Mats.flat(Color(0.20, 0.21, 0.20), 0.5, 0.6); for q: Array in [[Vector3(0.07, 2.14, 0.09), Vector3(0.57, 1.05, 2.13)], [Vector3(0.07, 2.14, 0.09), Vector3(-0.57, 1.05, 2.13)], [Vector3(1.21, 0.07, 0.09), Vector3(0, 2.10, 2.13)]]: walls.append(st.D.box(fr, q[0], q[1]))
	for w: Node3D in walls: w.visible = false
	st.every(func(_t: float, _d: float) -> void: sky.global_position = st.you.cam.global_position; var inside := st.base.origin.z > 2.16; sky.visible = true; for w: Node3D in walls: w.visible = inside)
	st.sfx("creak"); await st.move(Vector3(-0.10, 1.60, 0.30), Vector3(0, 1.42, 2.4), 1.2); st.swing(1.95, 1.7); await st.wait(1.0); st.mark("reveal"); st.later(0.3, func() -> void: st.mark("key"))
	await st.move(Vector3(0.0, 1.57, 3.60), Vector3(0.3, 1.45, 9.0), 2.9)
	var b := st.base; await st.tw(0.8, func(k: float) -> void: st.base = Transform3D(Basis(Vector3.UP, 0.75 * k) * b.basis, b.origin)); if zero: zero.visible = false
	b = st.base; await st.tw(1.4, func(k: float) -> void: st.base = Transform3D(Basis(Vector3.UP, 2.36 * k) * b.basis, b.origin)); await st.move(Vector3(0.0, 1.57, 4.10), Vector3(0, 1.25, 2.1), 0.5); await st.wait(0.45)
	var z := {z = 4.10}; st.every(func(_t: float, _d: float) -> void: st.cut(Vector3(0, 1.57 - 0.25 * smoothstep(4.1, 30.0, z.z), z.z), Vector3(0, lerpf(1.25, 1.10, smoothstep(4.1, 20.0, z.z)), 2.1))); await _to(st, z, "z", 15.0, 2.2, Stage.IN); st.mark("peak"); await _to(st, z, "z", 31.0, 2.1, Stage.OUT); st.mark("resolve"); await st.wait(1.3)

## Finally, she says. The rest you hear from inside.
func numberslady() -> void:
	var c := st.load_set("booth"); var her := _first(c); var hp := _piece(st, "headphones", Vector3(0.10, 0.752, -1.76)); var oa: Label3D = null; var red: SpotLight3D = null
	for x in c.get_children():
		if x is Label3D and x.text == "ON AIR": oa = x
		elif x is SpotLight3D and x.light_color.g < 0.3: red = x
	st.every(func(_t: float, _d: float) -> void: if oa: oa.visible = true; if red: red.visible = true)
	hp.reparent(her); hp.transform = Transform3D(Basis(), Vector3(0, 0, 0.0)); her.put_on(hp, 0.165); var mic := _in(st, Vector3(0.05, 0.98, -2.05)); her.look_at_point(mic); her.pose("read"); _snd(st, "v_radio", -7, 1.1, mic)
	await st.wait(0.4); st.move(Vector3(0.12, 1.58, 0.35), Vector3(0.0, 1.35, 2.3), 1.5); await st.wait(0.5); st.room.unbolt(0.7); st.swing(1.95, 2.8, Stage.OUT); await st.wait(1.1); st.mark("reveal"); await st.move(Vector3(0.0, 1.50, 1.90), her.bone_at("head"), 1.8); _snd(st, "v_radio", -4, 1.1, mic); await st.move(Vector3(-0.02, 1.42, 3.12), her.bone_at("head"), 1.7)
	her.pose(""); her.look_at_point(st.base.origin); await st.wait(0.8); her.express("smile", 0.45); var t0 := her.act("cap_off"); await st.wait(t0); her.hold(hp, "r"); _snd(st, "cloth", -8, 1.3, st.base.origin); her.hand_to("r", st.base * Vector3(0.10, -0.16, -0.70)); st.hide_hands = true; await st.wait(0.55); var from := hp.global_transform; hp.reparent(st.D)
	# you take them with both hands, by the cups
	var mine := [_arm(st, true), _arm(st, false)]; var reach_ := {k = 0.0}; for x: Arm in mine: x.layer(Player.HANDS | Player.IN_HAND); x.visible = false
	st.every(func(_t: float, _d: float) -> void:
		for i in 2: # the cup on your left has x > 0 in their own measures: they look back at you
			var x: Arm = mine[i]; var sx := -1.0 if i == 0 else 1.0; var g := hp.global_transform; var cup := g * Vector3(-sx * 0.098, 0.066, 0); var out := (st.base.basis * Vector3(sx, 0.0, 0.10)).normalized(); var f := (st.base.basis * Vector3(-sx * 0.10, 0.95, -0.30)).normalized(); var at := cup + out * 0.034 - f * 0.088; var low := st.base * Vector3(sx * 0.26, -0.55, -0.25)
			x.visible = reach_.k > 0.02; x.set_pose(_mix(Hands.shape("open"), Hands.shape("rest"), 0.8)); _reach(st, x, _w(low.lerp(at, reach_.k), f, out), 0.36))
	st.tw(0.35, func(k: float) -> void: reach_.k = k)
	var cups := []; var sh: Shader = load("res://shaders/scene_numberslady.gdshader"); var m := ShaderMaterial.new(); m.shader = sh; m.render_priority = 20; for i in 2: cups.append(_quad(st, m, Vector2(0.26, 0.36), Vector3.ZERO))
	var q := {on = 0.0}; st.every(func(_t: float, _d: float) -> void: for i in 2: cups[i].transform = st.base * Transform3D(Basis(), Vector3((-0.205 + 0.055 * float(q.on)) * (1.0 if i == 0 else -1.0), 0.0, -0.10)); m.set_shader_parameter("k", q.on))
	var sc := Basis().scaled(Vector3.ONE * from.basis.get_scale().x); var off := Transform3D(Basis(Vector3.UP, PI) * sc, Vector3(0, -0.135, -0.44)); await st.tw(0.50, func(k: float) -> void: hp.global_transform = from.interpolate_with(st.base * off, k), Stage.IO); st.mark("key"); await st.wait(0.22)
	her.hand_to("r", Vector3.INF); await st.tw(0.45, func(k: float) -> void: hp.global_transform = st.base * off.interpolate_with(Transform3D(Basis(Vector3.UP, PI) * sc, Vector3(0, -0.055, 0.03)), k), Stage.IN); hp.visible = false; st.tw(0.4, func(k: float) -> void: reach_.k = 1.0 - k); _to(st, q, "on", 1.0, 0.3); st.mark("peak"); st.tw(0.5, func(k: float) -> void: st.fov = -12.0 * k); await st.wait(1.1)
	await st.move(Vector3(-0.02, 1.46, 3.20), _in(st, Vector3(0.0, 1.40, -3.0)), 1.9); st.tw(1.6, func(k: float) -> void: st.fov = -12.0 - 8.0 * k); await st.wait(0.6); st.mark("resolve"); await st.wait(1.9)

## Honestly.
func bruteforce() -> void:
	var keys := ["key_1", "key_2", "key_3", "key_4", "key_5", "key_6", "key_7", "key_8", "key_9", "key_star", "key_0", "key_C"]; var goes := [7, 0, 5, 10, 1, 8, 3, 11, 2, 4, 9, 6]; const SAYS := {key_1 = "P", key_2 = "L", key_3 = "E", key_4 = "A", key_5 = "S", key_6 = "E", key_7 = "S", key_8 = "T", key_9 = "O", key_C = "P"}
	st.load_set("slam"); var up := Basis(Vector3.RIGHT, deg_to_rad(17)) * Vector3.UP; var clear := StandardMaterial3D.new(); clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; clear.albedo_color = Color(0, 0, 0, 0)
	st.sfx("wrong"); await st.move(Vector3(0.16, 1.29, -1.13), Vector3(0.195, 0.940, -1.475), 0.8)
	for i in 12: # each key gets up, turns over once and comes down somewhere else, and then it is a letter
		var o: Node3D = st.room.n[keys[i]]; var a := st.room.home(keys[i]); var b := st.room.home(keys[goes[i]]); var mi: MeshInstance3D = o if o is MeshInstance3D else o.find_children("*", "MeshInstance3D", true, false)[0]; var was := mi.get_surface_override_material(1); var let := st.D.write(SAYS.get(keys[goes[i]], ""), Vector3(0, 0.0269, 0), 0.050, Color(0.035, 0.035, 0.035), 0, 1.0, o, "archivo"); let.rotation.x = -PI / 2; let.visible = false
		st.undo.append(func() -> void: o.transform = a; mi.set_surface_override_material(1, was); let.queue_free())
		var turn := func(k: float) -> void:
				var x := a.interpolate_with(b, smoothstep(0.18, 0.82, k)); var mid := x * Vector3(0, 0.013, 0); x.basis = x.basis * Basis(Vector3.RIGHT, TAU * smoothstep(0.16, 0.84, k)); x.origin = mid - x.basis * Vector3(0, 0.013, 0) + up * (0.040 + 0.022 * (i % 2)) * smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.75, 1.0, k)); o.transform = x
				if k > 0.5 and not let.visible: let.visible = true; mi.set_surface_override_material(1, clear)
		st.later(0.05 + i * 0.11 + 0.04 * (i % 3), func() -> void: _snd(st, "matrix", -8, 0.9 + 0.05 * (i % 4), o.global_position); st.tw(0.66, turn, Stage.LIN))
	await st.wait(2.1); st.mark("reveal"); await st.wait(1.05); st.room.unbolt(0.25); _snd(st, "unlock", 0, 0.9); await st.wait(0.15); await st.move(Vector3(-0.86, 1.46, 0.98), Vector3(-0.44, 1.30, 1.9), 0.9)
	# two centimetres, seen from the side where they are; it is red in there
	var red := st.D.lamp(Color(1.0, 0.50, 0.28), 0.0, Vector3(-0.36, 1.40, 2.30), 2.4, true); red.light_specular = 0.2; var hot := Mats.flat(Color(0.9, 0.4, 0.2), 1.0, 0, 0.0, Color(1.0, 0.46, 0.22)); var slit := st.D.box(hot, Vector3(0.34, 2.05, 0.01), Vector3(-0.40, 1.04, 2.14)); slit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; slit.visible = false; st.later(0.05, func() -> void: slit.visible = true); hot.emission_energy_multiplier = 2.6; _snd(st, "hinge", -2, 0.7); st.tw(0.4, func(k: float) -> void: red.light_energy = 3.0 * k); await st.swing(0.14, 0.45, Stage.OUT); st.mark("key"); await st.wait(0.45); _snd(st, "drawer", 2, 0.62); await st.tw(0.35, func(k: float) -> void: st.room.door_shake = 0.5 * k); await st.wait(0.55)
	await st.swing(0.0, 0.07, Stage.IN); red.light_energy = 0.0; slit.visible = false; st.shake = 1.6; st.room.door_shake = 2.4; st.mark("peak"); st.flash(Color(0.0, 0.0, 0.0), 0.55, 0.35); st.hide_hands = true; st.room.chair_vel = Vector2(5.0, 0.6); st.undo.append(func() -> void: st.room.k.chair = Vector2(0.12, -0.55); st.room.chair_vel = Vector2.ZERO); var up2 := st.light(0, Color(1.0, 0.62, 0.42), 0.0, Vector3(-0.35, 1.75, 0.25)); st.later(0.35, func() -> void: st.tw(0.6, func(k: float) -> void: up2.light_energy = 1.1 * k)); _crumbs(st, 260, Vector3(-0.1, 0, 0.85), Vector3(1.1, 2.6, 0.9), 0.55); _crumbs(st, 34, Vector3(-0.1, 0, 0.75), Vector3(0.7, 2.6, 0.7), 1.6, 0.016)
	# and now you both sit
	st.later(0.36, func() -> void: st.shake = 0.7); await st.move(Vector3(-0.10, 0.44, -0.30), Vector3(-0.30, 2.1, 1.6), 0.42, Stage.IN, 0.22); await st.move(Vector3(-0.05, 0.38, -0.46), Vector3(-0.10, 1.14, 1.9), 0.75, Stage.OUT, 0.08); st.mark("resolve"); st.move(Vector3(-0.05, 0.40, -0.44), Vector3(-0.09, 1.12, 1.9), 2.0, Stage.OUT, 0.05); await st.wait(1.4)

## The eye sees 40 metres; a bigger sky would have a hole in it
static func _near_sky(c: Node) -> void:
	if not is_instance_valid(c): return
	for m in c.get_children(): if m is MeshInstance3D and m.mesh is SphereMesh and (m.mesh as SphereMesh).radius > 30.0 and (m.mesh as SphereMesh).radius < 40.0: m.scale = Vector3.ONE * 0.70

func _make(room: Room, kinds: Array, cs: Array, ready_: Array) -> void:
	for i in cs.size():
		if not is_instance_valid(cs[i]): return
		await cs[i].build_slowly(kinds[i], room, 7.0)
		ready_[0] = i + 1
## The keypad is not rated for hot drinks.
func everynumber() -> void:
	var kinds := ["hell", "bathroom", "water", "bedroom", "vent", "stars", "slam", "beach"]; var cs := []; var pad := Vector3(0.195, 0.955, -1.475); var tea := Mats.flat(Color(0.16, 0.065, 0.02, 0.72), 0.06); tea.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; var tilt := Basis(Vector3.RIGHT, deg_to_rad(17)); var wet := []
	for i in 9: var o := st.D.ball(tea, 0.030, pad + tilt * Vector3(randf_range(-0.10, 0.10), 0.010, randf_range(-0.11, 0.12))); o.basis = tilt.scaled(Vector3(1, 1, 1)); o.scale = Vector3.ZERO; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; wet.append([o, Vector3(randf_range(0.7, 1.7), 0.10, randf_range(0.8, 2.0)), randf() * 0.5])
	st.later(3.4, func() -> void: _near_sky(cs[7])); for k: String in kinds: var c := Chamber.new(); st.add_child(c); c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10)); c.visible = false; cs.append(c)
	st.undo.append(func() -> void: for c: Node in cs: if is_instance_valid(c): c.queue_free())
	var ready_ := [0]; _make(st.room, kinds, cs, ready_); var spark := {t = 0.0}; st.every(func(_t: float, d: float) -> void:
		spark.t -= d; var on := st.T < 4.4
		if on and spark.t < 0.0: spark.t = randf_range(0.10, 0.34); st.light(0, Color(0.60, 0.80, 1.0), randf_range(1.6, 3.4), pad + Vector3(randf_range(-0.1, 0.1), 0.07, randf_range(-0.1, 0.1))); st.room.press_part("key_%d" % (randi() % 10)); if randf() > 0.45: _snd(st, "spark", -7, randf_range(0.9, 1.4), pad)
		st.room.light_fx[0].light_energy *= exp(-d * 13.0))
	_snd(st, "pour", -4, 1.2, pad); st.tw(1.4, func(k: float) -> void: for q: Array in wet: q[0].scale = (q[1] as Vector3) * smoothstep(float(q[2]), 1.0, k), Stage.OUT); st.move(Vector3(-0.02, 1.42, -0.92), pad, 1.0); await st.wait(1.2); st.mark("reveal"); await st.wait(0.7)
	st.move(Vector3(-0.14, 1.58, 0.28), Vector3(0, 1.35, 2.1), 1.4); await st.wait(1.0); while ready_[0] < cs.size() and st.T < 12.0: await st.wait(0.05)
	var show := func(i: int) -> void:
		for j in cs.size(): cs[j].visible = j == i
		st.ch = cs[i]; st.spot_k = 1.0
	st.room.unbolt(0.3); show.call(0); st.swing(1.95, 2.4, Stage.OUT); st.move(Vector3(0.0, 1.55, 1.02), Vector3(0, 1.30, 4.6), 3.4, Stage.IO); await st.wait(0.75)
	var spin := [1, 2, 0, 3, 4, 7, 5, 1, 6, 2, 3, 0, 5, 7, 4, 1, 2, 3]
	for i in spin.size():
		show.call(spin[i])
		if i == 0: st.mark("key")
		if i == 11: st.mark("peak")
		await st.wait(lerpf(0.34, 0.11, float(i) / spin.size()))
	_near_sky(cs[7]); show.call(7); st.move(Vector3(0.0, 1.53, 1.35), Vector3(0, 1.25, 4.6), 2.2, Stage.OUT); await st.wait(1.3); st.mark("resolve"); await st.wait(1.1)
