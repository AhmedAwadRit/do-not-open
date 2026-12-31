extends RefCounted
## Through the Slot: what you post through the door, and what comes back.
## The helpers with s: Stage in front are shared with damage.gd and around.gd.
var st: Stage: ## the report must stay readable, whatever a scene leaves in front of you
	set(v): st = v; _paper(v)
const SLOT := Vector3(0, 0.735, 1.93)
const PINKCUFF := Color(1.9, 0.95, 1.12)
const CLASP := [14, -12, 0, 8, 18, 2, 24, 34, 16, 0, 26, 36, 16, 0, 28, 38, 18, -2, 30, 38, 18, 8] ## a hand round another hand

# ------------------------------------------------------------------ helpers
## Somebody in the room (or in a place at Stage.FAR). They walk on their own feet with walk_to().
static func _who(s: Stage, kind: Variant, at: Vector3, yaw := 0.0, d := 1) -> Person:
	var p := Person.new(); s.D.add_child(p); p.build(kind, d); p.place(at, yaw); p.tick(0.0); return p
static func _first(of: Node) -> Person:
	for x in of.get_children(): if x is Person: return x
	return null
## An arm that stands in the world and throws a shadow. cuff colours the sleeve.
static func _arm(s: Stage, left := false, cuff := Color.WHITE, model := "arm", look := "hand_skin") -> Arm:
	var a := Arm.new(); s.D.add_child(a); a.build(left, model, look)
	if cuff != Color.WHITE: a.cloth.set_shader_parameter("tint", cuff)
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if not _more.has(model): _more[model] = _longer(a)
	if _more[model]:
		var at := BoneAttachment3D.new(); a.sk.add_child(at); at.bone_name = "upper"; var m := MeshInstance3D.new(); m.mesh = _more[model]; m.material_override = a.cloth; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.transform = a.rest[a.ix.upper].affine_inverse(); at.add_child(m)
	return a
## The sleeve of the model ends at the shoulder. This is the rest of it, so that nobody looks into an open end.
static var _more := {}
static func _longer(a: Arm) -> Mesh:
	var sl: MeshInstance3D = null
	for mi: MeshInstance3D in a.sk.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name) == "arm_sleeve": sl = mi
	if sl == null: return null
	var s: Vector3 = a.rest[a.ix.upper].origin; var u: Vector3 = a._u0; var vs := PackedVector3Array(); var uv := PackedVector2Array(); var low := INF
	for i in sl.mesh.get_surface_count():
		var ar := sl.mesh.surface_get_arrays(i); vs.append_array(ar[Mesh.ARRAY_VERTEX]); uv.append_array(ar[Mesh.ARRAY_TEX_UV])
	for v in vs: low = minf(low, (v - s).dot(u))
	var x := u.cross(Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).normalized(); var y := u.cross(x); var mid := Vector3.ZERO; var n := 0
	for v in vs:
		if (v - s).dot(u) < low + 0.012: mid += v; n += 1
	mid /= maxi(n, 1); var by := {}
	for i in vs.size():
		if (vs[i] - s).dot(u) >= low + 0.012: continue
		var d := vs[i] - mid; var k := int(fposmod(atan2(d.dot(y), d.dot(x)), TAU) / TAU * 24.0); var r := Vector2(d.dot(x), d.dot(y)).length(); if not by.has(k) or r > by[k][0]: by[k] = [r, uv[i]]
	var keys := by.keys(); keys.sort(); if keys.size() < 6: return null
	var st_ := SurfaceTool.new(); st_.begin(Mesh.PRIMITIVE_TRIANGLES); st_.set_smooth_group(0); var pt := func(k: int, j: int) -> void: var c: int = keys[k % keys.size()]; var w := (c + 0.5) * TAU / 24.0; st_.set_uv(by[c][1]); st_.add_vertex(mid + u * float([0.055, 0.008, -0.14, -0.29, -0.44][j]) + (x * cos(w) + y * sin(w)) * float(by[c][0]) * float([0.89, 0.985, 1.02, 1.055, 1.09][j]))
	for k in keys.size(): # the first ring lies inside the sleeve
		for j in 4:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]: pt.call(k + q.x, j + q.y)
	# a round piece of the same cloth inside the elbow: the end of the sleeve opens there when the arm bends
	var el: Vector3 = a.rest[a.ix.fore].origin; var bu: Vector2 = by[keys[0]][1]; for i in 10: for j in 14:
		for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			var la := (i + q.x) * PI / 10.0; var lo := (j + q.y) * TAU / 14.0; st_.set_uv(bu + Vector2(lo, la) * 0.006); st_.add_vertex(el + (u * cos(la) + (x * cos(lo) + y * sin(lo)) * sin(la)) * 0.052)
	st_.index(); st_.generate_normals(); st_.generate_tangents(); return st_.commit()
## Where a wrist is, where its fingers point, where the back of the hand looks
static func _w(at: Vector3, fingers: Vector3, back: Vector3) -> Transform3D: return Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, fingers, back), at)
static func _p(a: Array) -> PackedFloat32Array:
	var p := PackedFloat32Array(); for v in a: p.append(float(v))
	return p
static func _mix(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array: return Hands.mix_pose(a, b, clampf(k, 0.0, 1.0))
## Moves a number of a dictionary, so that one every() can put everything where it belongs
static func _to(s: Stage, q: Dictionary, key: String, to: float, dur: float, e := Stage.IO) -> Signal: var a: float = q[key]; return s.tw(dur, func(k: float) -> void: q[key] = a + (to - a) * k, e)
## An empty place far away from the room, to be built with the tools of view/sets/place.gd
static func _empty(s: Stage) -> Place:
	var c := Chamber.new(); s.add_child(c); c.room = s.room; c.position = Stage.FAR; s.room.visible = false; s.hide_hands = true; s.undo.append(func() -> void: c.queue_free()); s.ticks.append(func(_t: float, d: float) -> void: c.update(d)); return Place.new(c)
## A picture of something in the world, for photographs, mirrors and milk
static func _view(s: Stage, size: Vector2i, xf: Transform3D, fov := 50.0, amb := 0.3, bg := Color.BLACK) -> SubViewport:
	var v := SubViewport.new(); v.size = size; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Chamber.msaa; s.D.add_child(v); var c := Camera3D.new(); v.add_child(c); c.name = "Cam"; c.fov = fov; c.near = 0.02; c.cull_mask = 1 | Chamber.OWN; c.global_transform = xf; c.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = bg; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = amb; c.environment = e; return v
static func _glass(v: SubViewport, tone := Color.WHITE) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = v.get_texture(); m.albedo_color = tone; return m
static func _quad(s: Stage, m: Material, size: Vector2, at: Vector3, rot := Vector3.ZERO, into: Node3D = null) -> MeshInstance3D: var q := QuadMesh.new(); q.size = size; var o := s.D._mesh(q, m, at, rot, into); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return o
## A round light you look straight into
static func _flare(s: Stage, at: Vector3, size: float, e := 3.0, col := Color(1.0, 0.95, 0.85)) -> MeshInstance3D:
	var sh: Shader = load("res://shaders/scene_flare.gdshader")
	var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("col", Vector3(col.r, col.g, col.b) * e); return _quad(s, m, Vector2(size, size), at)
## Sharp at one distance only
static func _focus(s: Stage, d: float, far := 0.5, near := 0.05, amount := 0.12) -> CameraAttributesPractical:
	var a: CameraAttributesPractical = s.you.cam.attributes if s.you.cam.attributes is CameraAttributesPractical and s.you.cam.attributes.has_meta("scene") else null
	if a == null: var was := s.you.cam.attributes; a = CameraAttributesPractical.new(); a.set_meta("scene", true); s.you.cam.attributes = a; s.undo.append(func() -> void: s.you.cam.attributes = was)
	a.dof_blur_far_enabled = true; a.dof_blur_far_distance = d + 0.02; a.dof_blur_far_transition = far; a.dof_blur_near_enabled = near > 0.0; a.dof_blur_near_distance = maxf(0.01, d - 0.04); a.dof_blur_near_transition = near; a.dof_blur_amount = amount; return a
## Nothing in the hands. What was held comes back at the end.
static func _drop(s: Stage) -> void: var was = s.g.state.held; s.g.state.held = null; s.undo.append(func() -> void: s.g.state.held = was)
## The report comes in front of the camera while the scene stands still behind it: no lamp of the scene may burn it out, nothing small may stick through it
static func _paper(s: Stage) -> void:
	var m := {t = 0.0, n = 0, on = false}
	s.every(func(_t: float, _d: float) -> void: if s.done and not m.on: m.on = true; s.ticks.append(func(_a: float, d: float) -> void: _clear(s, m, d)))
## For the report the eye goes to a place where the sheet has room (not in the floor, not in a pane of glass)
static func _back(s: Stage, to: Transform3D) -> void: s.every(func(_t: float, d: float) -> void: if s.done: s.base = s.base.interpolate_with(to, minf(1.0, d * 5.0)))
static func _clear(s: Stage, m: Dictionary, d: float) -> void:
	m.t += d; m.n += 1; var at_ := s.you.cam.attributes as CameraAttributesPractical; if at_: at_.dof_blur_far_enabled = false; at_.dof_blur_near_enabled = false
	var x := s.you.cam.global_transform; var z := 0.355 * 0.4348 / maxf(0.087, tan(deg_to_rad(s.you.cam.fov * 0.5))); var at := x * Vector3(0, 0, -z); var ls: Array = []; ls.append_array(s.find_children("*", "Light3D", true, false)); ls.append_array(s.room.light_fx); var most := 0.0
	for l: Light3D in ls:
		if not l.has_meta("put") or absf(l.light_energy - float(l.get_meta("put"))) > 0.0001: l.set_meta("raw", l.light_energy)
	for w: Vector3 in [Vector3(0, 0, 1.0), Vector3(-0.08, 0.11, 0.8), Vector3(0.08, 0.11, 0.8), Vector3(-0.08, -0.11, 0.8), Vector3(0.08, -0.11, 0.8)]:
		var spot := at + x.basis * Vector3(w.x, w.y, 0.0); var sum := 0.0
		for l: Light3D in ls:
			if not l.is_visible_in_tree(): continue
			var to := l.global_position - spot; var r := maxf(0.01, to.length()); var reach := 0.0
			if l is OmniLight3D: reach = pow(maxf(0.0, 1.0 - pow(r / (l as OmniLight3D).omni_range, 4.0)), 2.0) * pow(r, -(l as OmniLight3D).omni_attenuation)
			elif l is SpotLight3D:
				var sp := l as SpotLight3D; reach = pow(maxf(0.0, 1.0 - pow(r / sp.spot_range, 4.0)), 2.0) * pow(r, -sp.spot_attenuation) if (to / r).dot(sp.global_basis.z.normalized()) > cos(deg_to_rad(sp.spot_angle)) else 0.0
			sum += float(l.get_meta("raw")) * reach * maxf(0.0, (to / r).dot(x.basis.z))
		most = maxf(most, sum * w.z)
	var by := lerpf(1.0, minf(1.0, 1.0 / maxf(0.001, most)), minf(1.0, float(m.t) / 0.5))
	for l: Light3D in ls: l.light_energy = float(l.get_meta("raw")) * by; l.set_meta("put", l.light_energy)
	if int(m.n) % 6 != 1: return
	var room_ := AABB(Vector3(-0.125, -0.165, -z - 0.012), Vector3(0.25, 0.33, z)); var back := x.affine_inverse()
	for g: GeometryInstance3D in s.D.find_children("*", "GeometryInstance3D", true, false):
		if not g.visible or (g is MeshInstance3D and (g as MeshInstance3D).skin != null): continue
		var b: AABB = (back * g.global_transform) * g.get_aabb()
		if b.size.length() < 0.8 and b.intersects(room_): g.visible = false
static func _slot(s: Stage, k := 0.7) -> void: s.every(func(_t: float, _d: float) -> void: s.room.letter_open = maxf(s.room.letter_open, k))
static func _long(s: Stage, n: String, db := 0.0, pitch := 1.0, at := Vector3.INF) -> void: # a long recording, stopped with the scene
	var p: Node = s.snd.one(n, db, pitch) if at == Vector3.INF else s.snd.one(n, db, pitch, at)
	if p: s.undo.append(func() -> void: if is_instance_valid(p): p.stop())
static func _snd(s: Stage, n: String, db := 0.0, pitch := 1.0, at := Vector3(0, 0.76, 1.94)) -> void: s.snd.one(n, db, pitch, at)
static func _rain(s: Stage, into: Node3D, n: int, area: Vector3, mid: Vector3) -> Node3D:
	var m := Mats.flat(Color(0.55, 0.62, 0.70, 0.5), 0.2); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 0.7; m.distance_fade_max_distance = 1.8; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var b := BoxMesh.new(); b.size = Vector3(0.0035, 0.26, 0.0035); mm.mesh = b; mm.instance_count = n; mm.visible_instance_count = 0; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; into.add_child(o); o.position = mid
	var ps := []; for i in n: ps.append(Vector3(randf_range(-area.x, area.x), randf() * area.y, randf_range(-area.z, area.z)))
	var t0 := s.T; s.every(func(t: float, _d: float) -> void: mm.visible_instance_count = int(n * smoothstep(0.0, 2.5, s.T - t0)); for i in mm.visible_instance_count: var p: Vector3 = ps[i]; mm.set_instance_transform(i, Transform3D(Basis(), Vector3(p.x, fposmod(p.y - t * (7.5 + i % 5), area.y), p.z))))
	return o

## An envelope or a card, its front looking to +z
func _letter(col := Color(0.88, 0.85, 0.76), text := "", size := Vector2(0.17, 0.11)) -> Node3D:
	var o := st.D.node(); st.D.box(Mats.flat(col, 0.95), Vector3(size.x, size.y, 0.003), Vector3.ZERO, Vector3.ZERO, o); st.D.box(Mats.flat(Color(0.65, 0.12, 0.10), 0.8), Vector3(0.020, 0.024, 0.001), Vector3(size.x * 0.5 - 0.018, size.y * 0.5 - 0.020, 0.002), Vector3.ZERO, o)
	if text: st.D.write(text, Vector3(-0.005, -0.008, 0.0025), 0.026, Color(0.08, 0.10, 0.35), 0, 1.0, o, "reenie-beanie")
	return o

# ------------------------------------------------------------------ the endings
## Two shakes, a look at your wrist, and a lanyard that slides from their arm to yours.
func handshake() -> void:
	st.hide_hands = true; _slot(st); st.sfx("flap"); var mine := _arm(st); var theirs := _arm(st, false, PINKCUFF); var q := {mine = 0.0, theirs = 0.0, grip = 0.0, shake = 0.0, turn = 0.0, loop = 0.0, lift = 0.0, out = 0.0}
	var glow := st.D.lamp(Color(1.0, 0.66, 0.58), 0.0, SLOT + Vector3(0.05, 0.10, 0.26), 1.0); st.D.lamp(Color(1.0, 0.88, 0.72), 0.50, Vector3(0.36, 1.30, 1.25), 1.6, true)
	var pink := Mats.flat(Color(0.86, 0.25, 0.40), 0.85); var ring := TorusMesh.new(); ring.inner_radius = 0.041; ring.outer_radius = 0.045; ring.rings = 40; ring.ring_segments = 6; var loop := st.D.node(); var band := st.D._mesh(ring, pink, Vector3.ZERO, Vector3(PI / 2, 0, 0), loop); band.scale = Vector3(1.0, 3.4, 1.0)
	var card := st.D.node(); st.D.box(Mats.flat(Color(0.93, 0.90, 0.86), 0.35), Vector3(0.070, 0.092, 0.002), Vector3(0, -0.068, 0), Vector3.ZERO, card); st.D.box(pink, Vector3(0.070, 0.026, 0.0025), Vector3(0, -0.035, 0), Vector3.ZERO, card); st.D.box(pink, Vector3(0.008, 0.024, 0.002), Vector3(0, -0.012, 0), Vector3.ZERO, card)
	st.D.write("STAFF", Vector3(0, -0.035, 0.002), 0.018, Color(1, 0.95, 0.92), 0, 1.0, card); st.D.write("INSIDE", Vector3(0, -0.066, 0.002), 0.022, Color(0.12, 0.08, 0.20), 0, 1.0, card, "typed"); st.D.write("No. 2", Vector3(0, -0.092, 0.002), 0.020, Color(0.12, 0.08, 0.20), 0, 1.0, card, "typed")
	var off := _w(Vector3(-0.16, 0.66, 1.42), Vector3(0.15, 0.05, 1), Vector3(-1, 0.3, 0)); var seen := _w(Vector3(-0.055, 0.905, 1.565), Vector3(0.70, 0.62, 0.20), Vector3(0.15, 0.10, -1)); var open := Hands.shape("open"); var clasp := _p(CLASP)
	st.every(func(t: float, _d: float) -> void:
		var C := SLOT + Vector3(0.0, q.shake + 0.0008 * sin(t * 2.1), -0.105 - float(q.out)); var R := Basis(Vector3.RIGHT, float(q.shake) * 4.0) * Basis(Vector3.BACK, q.turn); var a := _w(R * Vector3(-0.017, 0, -0.076), Vector3(0, 0, 1), R * Vector3(-1, 0, 0)); a.origin += C; var b := _w(R * Vector3(0.017, 0, 0.076), Vector3(0, 0, -1), R * Vector3(1, 0, 0)); b.origin += C
		a = off.interpolate_with(a, q.mine).interpolate_with(seen, q.lift); b.origin.z += 0.34 * (1.0 - float(q.theirs)); mine.put(a, Vector3(-0.24, 0.62, 1.30).lerp(Vector3(-0.42, 0.66, 1.34), q.lift), Vector3(-0.8, -0.4, 0)); mine.set_pose(_mix(_mix(open, clasp, q.grip), Hands.shape("rest"), q.lift)); theirs.put(b, Vector3(0.10, 0.80, 2.55).lerp(b.origin + (SLOT + Vector3(0, 0, 0.01) - b.origin).normalized() * 0.5, smoothstep(0.0, 0.05, q.out)), Vector3(0.4, -0.9, 0)); # the forearm goes through the middle of the slot, whatever the hand does
		theirs.set_pose(_mix(open, clasp, q.grip)); theirs.visible = q.theirs > 0.01
		var f := -a.basis.z; var g := -b.basis.z; var at := (b.origin - g * 0.030).lerp(a.origin - f * 0.035, q.loop) + Vector3(0, 0.028 * sin(float(q.loop) * PI), 0); var ax := g.slerp(-f, q.loop).normalized(); loop.transform = Transform3D(Basis.looking_at(ax, Vector3.UP if absf(ax.y) < 0.9 else Vector3.RIGHT), at); loop.scale = Vector3.ONE * (1.0 + 0.35 * sin(float(q.loop) * PI)); loop.visible = theirs.visible or q.loop > 0.9
		card.position = at + Vector3(0, -0.040, -0.004); card.rotation = Vector3(0.05 * sin(t * 3.1), PI, 0.10 * sin(t * 4.0) * (0.3 + absf(float(q.shake)) * 20.0)); card.visible = loop.visible; glow.light_energy = 0.55 * float(q.theirs))
	_to(st, q, "mine", 1.0, 1.3); await st.move(Vector3(0.17, 1.03, 1.40), SLOT + Vector3(-0.01, -0.01, -0.11), 1.3); _to(st, q, "theirs", 1.0, 0.7, Stage.OUT); await st.wait(0.45); st.mark("reveal"); st.sfx("x_handshake"); await _to(st, q, "grip", 1.0, 0.35)
	await _to(st, q, "out", 0.060, 0.20); await st.tw(0.95, func(k: float) -> void: q.shake = 0.060 * sin(k * TAU * 2.0) * minf(1.0, 5.0 * k * (1.0 - k)), Stage.LIN); await st.wait(0.25)
	await _to(st, q, "turn", 1.25, 0.9); st.mark("key"); await st.wait(0.35); await _to(st, q, "loop", 1.0, 0.75); st.mark("peak"); await st.wait(0.4); _to(st, q, "turn", 0.2, 0.6); await _to(st, q, "grip", 0.0, 0.45); _to(st, q, "theirs", 0.0, 0.7, Stage.IN); _to(st, q, "out", 0.0, 0.5); await st.wait(0.35)
	st.D.lamp(Color(1.0, 0.90, 0.78), 0.35, Vector3(0.20, 1.12, 1.25), 0.8); st.move(Vector3(0.06, 1.06, 1.22), Vector3(-0.03, 0.88, 1.56), 1.2); await _to(st, q, "lift", 1.0, 1.2); st.sfx("clink"); st.mark("resolve"); await st.wait(1.3)

## They have a lock as well. They have a torch as well.
func theirturn() -> void:
	st.hide_hands = true; st.room.letter_open = 1.5; st.sfx("flap"); var c := st.load_set("bluefear"); var p := _first(c); st.cut(st.base.origin, st.base.origin - st.base.basis.z); await st.move(Vector3(0.05, 1.12, 1.15), SLOT, 0.9)
	var gm := Mats.flat(Color(0.3, 0.15, 0.25), 0.6, 0, 0.01, Color(1.0, 0.62, 0.92)); var gap := st.D.box(gm, Vector3(0.012, 1.90, 0.006), Vector3(-0.553, 1.06, 1.915)); gap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var spill := st.D.lamp(Color(1.0, 0.55, 0.85), 0.0, Vector3(-0.60, 1.30, 1.78), 0.8)
	var bo := []; for y: float in [1.36, 1.30]: bo.append(st.D.box(Mats.flat(Color(0.008, 0.006, 0.008), 0.9), Vector3(0.05, 0.030, 0.012), Vector3(-0.50, y, 1.912)))
	st.tw(1.1, func(k: float) -> void: gm.emission_energy_multiplier = 0.01 + 4.0 * k; spill.light_energy = 0.55 * k); await st.move(Vector3(-0.20, 1.40, 1.52), Vector3(-0.56, 1.31, 1.93), 1.3); await st.wait(0.8); st.mark("reveal")
	st.sfx("x_theirturn"); await st.wait(0.65) # the key goes in; the turns are heard at 0.7 and 1.5, the bolt at 2.3
	for i in 2: st.tw(0.30, func(k: float) -> void: bo[i].position.x = -0.50 - 0.055 * k, Stage.IN); await st.wait(0.25); st.shake = 0.12; await st.wait(0.55)
	st.mark("key"); await st.wait(0.45); for o in bo: o.visible = false
	var lens := c.item("flashlight", Vector3(0.84, 1.20, -2.42)); var beam := SpotLight3D.new(); beam.light_color = Color(1.0, 0.93, 0.80); beam.light_energy = 9.0; beam.spot_range = 8.0; beam.spot_angle = 17.0; beam.shadow_enabled = true; c.add_child(beam); if p: p.hand_to("l", c.to_global(Vector3(0.90, 1.16, -2.46))); p.look_at_point(Vector3(0, 1.5, 1.2))
	var fl := _flare(st, Vector3.ZERO, 1.1, 2.6); fl.visible = false; st.every(func(t: float, _d: float) -> void:
		var from := c.to_global(Vector3(0.80 + 0.006 * sin(t * 23.0), 1.21 + 0.006 * sin(t * 29.0), -2.42)); var to := st.base.origin + Vector3(0.05 * sin(t * 5.0), -0.10 + 0.05 * sin(t * 7.0), 0); lens.global_transform = Transform3D(Basis.looking_at(to - from), from); beam.global_transform = Transform3D(Basis.looking_at(to - from), from - (from - to).normalized() * 0.18); fl.position = beam.global_position; fl.visible = st.room.door_angle > 0.75)
	st.tw(1.0, func(k: float) -> void: gm.emission_energy_multiplier = 4.0 * (1.0 - k); spill.light_energy = 0.55 * (1.0 - k)); gap.visible = false; st.move(Vector3(0.12, 1.58, 0.45), st.DOOR, 1.4); st.sfx("creak"); await st.swing(1.95, 3.2); st.mark("peak"); await st.wait(0.4); st.snd.one("gasp", 2)
	st.tw(2.0, func(k: float) -> void: (fl.mesh as QuadMesh).size = Vector2.ONE * (1.1 + 0.6 * k)); await st.move(Vector3(-0.10, 1.55, 2.30), c.to_global(Vector3(0.72, 1.40, -2.9)), 2.0); st.mark("resolve"); await st.wait(1.2)

## The form comes back stamped. There is one way out, and it has no handle on the far side.
func accepted() -> void:
	st.hide_hands = true; _slot(st, 0.5); var f := st.D.item("resign_signed", SLOT); var stamp := st.D.node(Vector3(0, 0.0022, 0.02)); stamp.reparent(f, false); stamp.position = Vector3(0, 0.0050, 0.03); stamp.rotation = Vector3(-PI / 2, 0.0, 0.25); st.D.write("ACCEPTED", Vector3.ZERO, 0.026, Color(0.72, 0.04, 0.05), 0, 1.0, stamp, "gothicb"); st.D.write("WITH IMMEDIATE EFFECT", Vector3(0, -0.020, 0), 0.0080, Color(0.72, 0.04, 0.05), 0, 1.0, stamp, "gothicb"); for l: Label3D in stamp.get_children(): l.render_priority = 2; l.position.z += 0.0004 # over the print of the form, from wherever you look
	st.D.lamp(Color(1, 0.9, 0.75), 0.9, Vector3(0.3, 1.35, 1.15), 1.7, true)
	f.position = SLOT + Vector3(0, 0, 0.2); f.rotation.y = PI; var own := _arm(st, true); var pin := Hands.shape("pinch"); var q := {g = 0.0, d = 0.0}; own.visible = false
	st.every(func(_t: float, _d: float) -> void: # your left hand takes it by the corner as it comes out, holds it up and takes it down again
		if not f.visible: own.visible = false; return
		var x := f.global_transform; var w: Transform3D = st.you.both.pinch(own, x * Vector3(-0.060, 0.004, 0.082), x.basis.y, (x.basis * Vector3(0.80, 0, -0.62)).normalized(), pin); w.origin += Vector3(0.20, -0.34, -0.16) * (1.0 - float(q.g)); own.visible = q.g > 0.01; own.put(w, st.base * Vector3(-0.22, -0.32, 0.04), st.base.basis * Vector3(-0.75, -0.75, 0.1)); own.set_pose(_mix(Hands.shape("open"), pin, float(q.g) * 2.0 - 1.0)))
	_snd(st, "stampdown", 0, 0.9, Vector3(0, 0.8, 2.6)); await st.move(Vector3(0.03, 1.10, 1.30), SLOT + Vector3(0, 0.0, -0.1), 0.8); st.sfx("mail"); st.later(0.15, func() -> void: _to(st, q, "g", 1.0, 0.5, Stage.OUT)); await st.tw(0.5, func(k: float) -> void: f.position = SLOT + Vector3(0, 0, 0.2 - 0.33 * k)); await st.wait(0.15); await st.tw(0.5, func(k: float) -> void: f.position = SLOT + Vector3(0.01 * k, 0.17 * k, -0.13 - 0.10 * k); f.rotation = Vector3(0.95 * k, PI, 0.03 * k)); st.move(Vector3(0.02, 1.12, 1.36), SLOT + Vector3(0, 0.16, -0.23), 1.0); st.mark("reveal"); await st.wait(1.0)
	st.move(Vector3(-0.1, 1.56, 0.75), st.DOOR, 1.5); await st.tw(0.45, func(k: float) -> void: f.position = Vector3(0.01 + 0.25 * k, 0.905 - 0.62 * k, 1.70 - 0.3 * k), Stage.IN); f.visible = false; own.visible = false; st.load_set("outside"); st.sfx("creak"); st.swing(1.95, 1.6); await st.wait(1.05); st.wash(Color(1.0, 0.96, 0.89), 1.0, 1.1); await st.move(Vector3(0, 1.5, 3.1), Vector3(0, 1.4, 6.8), 1.0, Stage.IN)
	var c := st._elsewhere("outside"); var o := Stage.FAR; var brick := Chamber.tile("brick", Color(0.33, 0.24, 0.20)); for b: Array in [[Vector3(5.0, 4.2, 0.3), Vector3(-3.05, 2.1, 0.45)], [Vector3(5.0, 4.2, 0.3), Vector3(3.05, 2.1, 0.45)], [Vector3(1.2, 2.1, 0.3), Vector3(0, 3.15, 0.45)]]: c.box(brick, b[0], b[1])
	var steel := Chamber.tile("sheet", Color(0.26, 0.31, 0.30), 0.55); var leaf := c.node(Vector3(-0.53, 0, 0.36)); c.box(steel, Vector3(1.04, 2.04, 0.07), Vector3(0.53, 1.04, 0), Vector3.ZERO, leaf); for y: float in [0.12, 1.04, 1.96]: c.box(Mats.flat(Color(0.16, 0.18, 0.18), 0.5, 0.6), Vector3(1.0, 0.05, 0.012), Vector3(0.53, y, -0.04), Vector3.ZERO, leaf)
	for x: float in [-0.57, 0.57]: c.box(Mats.flat(Color(0.12, 0.13, 0.14), 0.5, 0.5), Vector3(0.09, 2.14, 0.12), Vector3(x, 1.07, 0.32))
	c.box(Mats.flat(Color(0.12, 0.13, 0.14), 0.5, 0.5), Vector3(1.23, 0.09, 0.12), Vector3(0, 2.12, 0.32)); c.box(Chamber.tile("concrete", Color(0.40, 0.40, 0.39)), Vector3(1.6, 0.10, 0.7), Vector3(0, -0.03, 0.0)); var wl := c.lamp(Color(1.0, 0.75, 0.42), 0.0, Vector3(0, 2.32, 0.10), 3.0); c.ball(Mats.flat(Color(1, 0.9, 0.7), 0.4, 0, 1.6, Color(1.0, 0.75, 0.45)), 0.06, Vector3(0, 2.36, 0.24), Vector3(1.4, 0.8, 0.8))
	for x: Node3D in c.find_children("s_trunk*", "Node3D", true, false): if x.position.z > -12.0 and x.get_parent() == c: x.visible = false # close by its leaves are as large as plates; only this one, the others hide each other's feet
	for x: Node3D in c.find_children("s_busstop*", "Node3D", false, false):
		var bs := c.node(x.position, x.rotation.y); c.write("BUS", Vector3(0, 2.38, 0.024), 0.15, Color(0.96, 0.94, 0.88), 0, 1.0, bs, "gothicb"); c.write("NIGHT SERVICE", Vector3(0, 1.62, 0.046), 0.030, Color(0.10, 0.10, 0.12), 0, 1.0, bs, "gothicb"); c.write("22.00  ----\n00.00  ----\n02.00  ----\n04.00  ----\n06.00  YOU", Vector3(0, 1.47, 0.046), 0.034, Color(0.10, 0.10, 0.12), 0, 1.0, bs, "typed")
	leaf.rotation.y = -1.1; var sun: DirectionalLight3D = c.find_children("*", "DirectionalLight3D", true, false)[0]; var lawn := Chamber.surf("grass", Color(0.33, 0.43, 0.13), {m = 1.4, grime = 0.0, path = 0.0}); lawn.set_shader_parameter("gloss", -0.8); st.undo.append(func() -> void: lawn.set_shader_parameter("gloss", 0.0)); _focus(st, 8.0, 16.0, 0.0, 0.035); st.cut(o + Vector3(0.05, 1.56, -0.9), o + Vector3(-1.2, 1.15, -7.4)); st.sfx("x_accepted")
	var dark := Chamber.tile("concrete", Color(0.16, 0.19, 0.19)); for b: Array in [[Vector3(4.4, 0.1, 4.0), Vector3(0, -0.05, 2.65)], [Vector3(4.4, 0.1, 4.0), Vector3(0, 2.65, 2.65)], [Vector3(4.4, 2.7, 0.1), Vector3(0, 1.3, 4.7)], [Vector3(0.1, 2.7, 4.0), Vector3(-2.2, 1.3, 2.65)], [Vector3(0.1, 2.7, 4.0), Vector3(2.2, 1.3, 2.65)]]: c.box(dark, b[0], b[1]) # the room you came out of
	c.box(Mats.flat(Color(0.05, 0.07, 0.07), 0.6), Vector3(2.2, 0.80, 0.90), Vector3(0.05, 0.40, 4.17)); c.box(Mats.flat(Color(0.04, 0.05, 0.05), 0.6), Vector3(0.86, 0.66, 0.24), Vector3(0.05, 1.42, 4.52)); c.box(Mats.flat(Color(0.03, 0.10, 0.06), 0.4, 0, 1.3, Color(0.25, 1.0, 0.55)), Vector3(0.66, 0.46, 0.01), Vector3(0.05, 1.42, 4.395)); c.lamp(Color(0.35, 1.0, 0.62), 0.9, Vector3(0.05, 1.45, 3.9), 3.2)
	await st.wash(Color(1.0, 0.96, 0.89), 0.0, 0.7); st.mark("key"); await st.move(o + Vector3(-0.15, 1.56, -1.7), o + Vector3(-1.3, 1.1, -7.4), 1.0)
	await st.wait(0.4); st.snd.rain = true; _rain(st, c, 420, Vector3(3.2, 5.0, 3.6), Vector3(0, 0, -3.4)); st.tw(2.6, func(k: float) -> void: sun.light_energy = 1.9 - 1.45 * k; st.fx("tint", Vector3.ONE.lerp(Vector3(0.56, 0.66, 0.80), k)); wl.light_energy = 1.7 * k); await st.wait(1.1); st.mark("peak"); await st.wait(0.1); await st.move(o + Vector3(-0.30, 1.56, -2.7), o + Vector3(-5.0, 1.3, -2.6), 1.1, Stage.IN); await st.move(o + Vector3(-0.35, 1.54, -3.0), o + Vector3(0, 1.12, 0.35), 1.1, Stage.OUT)
	await st.tw(0.9, func(k: float) -> void: leaf.rotation.y = -1.1 * (1.0 - k), Stage.IN); st.snd.one("door_move", 2, 0.9); st.sfx("clunk"); st.mark("resolve"); await st.wait(1.1)

## They read all of it, and they have questions.
func policy() -> void:
	st.hide_hands = true; _slot(st); var hb := st.D.item("handbookc", SLOT + Vector3(0, 0.0, -0.16)); hb.rotation = Vector3(0, PI, 0); st.D.lamp(Color(1.0, 0.86, 0.68), 1.7, Vector3(0.45, 1.75, 0.85), 3.0, true); st.move(Vector3(0.20, 1.06, 1.06), Vector3(0, 0.50, 1.76), 1.5); await st.tw(0.8, func(k: float) -> void: hb.position.z = SLOT.z - 0.16 + 0.34 * k, Stage.IN); hb.visible = false; st.sfx("mail"); await st.wait(0.9)
	var words := ["rule 2:\nwhat red\nbutton??", "rule 6:\nWHAT rug", "define\n\"feed\"", "who is \"it\"", "rule 3 is\nabout ME", "is this\npaid?", "we knock\nbecause\nYOU knock", "see p. 4", "UNION\nmeeting\nin 5 min", "in favour:\nall", "you too?", "tea stays\nwarm. talks\ndo not.", "ALL OUT", "ALL OUT", "ALL\nOUT", "all of us\n(1)", "bring own\nchair", "ALL OUT"]
	var cols := [Color(0.92, 0.88, 0.70), Color(0.94, 0.70, 0.76), Color(0.90, 0.90, 0.88)]; var t0 := 0.0; var gap := 0.40; var T0 := st.T; st.sfx("x_policy")
	for i in words.size():
		var n := st.note(words[i], 0.15, 0.115, SLOT + Vector3(0, 0, 0.15), PI, 0.034 if words[i].length() > 12 else 0.044, cols[i % 3], Color(0.08, 0.10, 0.35)); var end := Vector3(0.45 * sin(i * 2.39) * sqrt(i / 18.0) + 0.02, 0.012 + i * 0.0035, 1.52 - 0.42 * cos(i * 2.39) * sqrt(i / 18.0)); var flat := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -PI / 2); var fin := Basis(Vector3.UP, 0.6 * sin(i * 5.0)) * flat; var at := t0; var side := (randf() - 0.5) * 0.10
		st.every(func(_t: float, _d: float) -> void:
			var k := (st.T - T0 - at) / 0.75; n.visible = k > 0.0
			if k <= 0.22: n.transform = Transform3D(flat, SLOT + Vector3(side, 0, 0.12 - 0.20 * clampf(k / 0.22, 0, 1)))
			else: var m := clampf((k - 0.22) / 0.78, 0, 1); var a := SLOT + Vector3(side, 0, -0.08); n.transform = Transform3D(Basis(Vector3.RIGHT, -TAU * (1.0 - m) * (1.0 if i % 2 else 2.0)).slerp(Basis(), m) * flat.slerp(fin, m), Vector3(lerpf(a.x, end.x, m), lerpf(a.y, end.y, m * m) + 0.10 * sin(m * PI), lerpf(a.z, end.z, m))))
		t0 += gap; gap = maxf(0.08, gap * 0.82)
	await st.wait(1.3); st.mark("reveal"); await st.move(Vector3(0.28, 1.14, 0.94), Vector3(0, 0.40, 1.66), t0 - 1.0); st.mark("key"); await st.wait(0.6)
	var pk := st.D.node(SLOT); st.D.box(Chamber.tile("planks", Color(0.66, 0.52, 0.34)), Vector3(0.022, 0.014, 0.62), Vector3(0, 0, -0.10), Vector3.ZERO, pk); var bd := st.D.node(); bd.reparent(pk, false); bd.transform = Transform3D(Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN), Vector3(0, -0.011, -0.42)); st.D.box(Mats.flat(Color(0.93, 0.91, 0.85), 0.9), Vector3(0.245, 0.30, 0.006), Vector3.ZERO, Vector3.ZERO, bd)
	for w: Array in [["ON", 0.092, 0.085], ["STRIKE", -0.005, 0.080], ["over rule 1", -0.095, 0.052]]: st.D.write(w[0], Vector3(0, w[1], 0.004), w[2], Color(0.70, 0.04, 0.05) if w[1] > -0.05 else Color(0.08, 0.10, 0.35), 0, 1.0, bd, "covered" if w[1] > -0.05 else "reenie-beanie")
	st.move(Vector3(0.06, 1.05, 0.93), Vector3(0, 0.93, 1.80), 2.6); await st.tw(1.3, func(k: float) -> void: pk.position.z = SLOT.z + 0.62 - 0.60 * k, Stage.OUT); st.mark("peak"); await st.tw(1.0, func(k: float) -> void: pk.rotation.x = 1.12 * k + 0.10 * sin(k * PI)); await st.tw(0.4, func(k: float) -> void: pk.rotation.x = 1.12 + 0.05 * sin(k * TAU) * (1.0 - k), Stage.LIN); st.mark("resolve"); await st.wait(1.2)

## Your card goes in; you come out of the lift.
func identity() -> void:
	st.hide_hands = true; _slot(st, 0.4); var kl := st.D.lamp(Color(1.0, 0.88, 0.70), 0.9, Vector3(0.38, 1.40, 1.15), 1.8, true); var kc := st.D.item("keycard", SLOT + Vector3(0, 0.0, -0.12)); kc.scale = Vector3.ONE * 1.1; await st.move(Vector3(0.10, 1.08, 1.32), SLOT, 0.8); st.mark("reveal"); await st.wait(0.10); await st.tw(0.45, func(k: float) -> void: kc.position.z = SLOT.z - 0.12 + 0.24 * k, Stage.IN); kc.visible = false; st.sfx("mail"); await st.wait(0.15)
	var was: Vector2 = st.room.k.chair; var seat: float = st.room.k.get("seat", 0.0); st.undo.append(func() -> void: st.room.k.chair = was; st.room.k.seat = seat); var ch := Vector2(0.10, -0.30); st.room.k.chair = ch; st.room.chair_vel = Vector2.ZERO; st.room.k.seat = 0.0
	var p := _who(st, "guard", Vector3(-2.95, 0, 0.80), PI / 2, 2); p.look_at_point(Vector3(-0.5, 1.55, 0.9)); st.room.lift_force = 1.0; st.sfx("ding"); st.D.lamp(Color(1.0, 0.90, 0.78), 0.5, Vector3(0.4, 2.1, 0.9), 3.0, true); st.move(Vector3(0.62, 1.56, 1.22), Vector3(-2.2, 1.35, 0.72), 1.3); await st.wait(0.45); st.heard(p); p.walk_to(Vector3(-0.95, 0, 0.62), 1.2, 1.2, "", 1.4); await st.wait(1.4); var eye := func() -> void: p.look_at_point(st.base.origin)
	eye.call(); p.express("smile", 0.35); await st.tw(0.45, func(k: float) -> void: p.look_at_point(st.base.origin + Vector3(0, -0.85 * sin(k * PI), 0)), Stage.LIN); st.mark("key"); st.room.lift_force = 0.0
	# round the chair, between it and the desk, and only then down: the steps are in the sound, the chair at its third second
	p.step.disconnect(st._step); st.sfx("x_identity"); st.move(Vector3(0.42, 1.55, 1.25), Vector3(0.0, 1.10, -0.6), 2.2); p.look_at_point(Vector3(ch.x, 1.2, -1.6)); await p.walk_along([Vector3(-0.62, 0, -0.22), Vector3(-0.34, 0, ch.y - 0.42), Vector3(ch.x, 0, ch.y - 0.44)], 1.45, PI)
	p.sit(true); p.sm.travel("sit_down"); await st.tw(1.6, func(k: float) -> void: p.global_position = Vector3(ch.x, 0.03 * k, ch.y - 0.44 + 0.02 * k)) # by way of the movement: the state machine alone takes the short way and he is down in one picture
	kl.position = Vector3(0.42, 1.75, 0.62); kl.light_energy = 0.0; kl.omni_range = 2.2; st.tw(1.5, func(k: float) -> void: kl.light_energy = 0.75 * k); st.sfx("creak"); st.later(1.0, func() -> void: st.move(Vector3(0.13, 1.29, 0.78), Vector3(0.10, 1.12, 0.02), 1.5)); await st.tw(1.5, func(k: float) -> void: st.room.k.seat = -PI * k; p.rotation.y = PI - PI * k; p.global_position = Vector3(ch.x, 0.03, ch.y) + Basis(Vector3.UP, PI - PI * k) * Vector3(0, 0, 0.42); p.look_at_point(st.base.origin if k > 0.35 else p.global_position + Basis(Vector3.UP, p.rotation.y) * Vector3(0, 1.2, 1.0))); st.mark("peak"); eye.call(); await st.wait(1.0); st.mark("resolve"); await st.wait(1.2)

## They have been sampling you. It is annoyingly good.
func mixtape() -> void:
	st.hide_hands = true; _slot(st, 0.0); var kl := st.D.lamp(Color(1.0, 0.86, 0.66), 0.75, Vector3(0.36, 1.35, 1.15), 1.7, true); var tape := st.D.item("tape", SLOT + Vector3(0, 0, -0.10)); tape.rotation.y = PI / 2; tape.scale = Vector3.ONE * 1.1; st.room.letter_open = 0.8; await st.move(Vector3(0.12, 1.02, 1.28), SLOT, 0.7); st.mark("reveal"); await st.wait(0.15); await st.tw(0.45, func(k: float) -> void: tape.position.z = SLOT.z - 0.10 + 0.26 * k, Stage.IN); tape.visible = false; st.sfx("mail"); await st.wait(0.45); _snd(st, "clunk", 2, 0.8); await st.wait(0.35)
	var glow := st.D.lamp(Color(1.0, 0.35, 0.62), 0.0, SLOT + Vector3(0, 0.08, -0.40), 2.6); glow.light_specular = 0.0; var beat := [-1]; var t0 := st.T; st.sfx("x_mixtape"); var cols := [Color(1.0, 0.25, 0.55), Color(0.25, 0.65, 1.0), Color(1.0, 0.70, 0.22), Color(0.55, 0.32, 1.0)]
	# it is light behind the door, and it gets out wherever it can
	var gap := Mats.flat(Color(0.03, 0.03, 0.03), 0.6, 0, 1.0, Color.WHITE); for r: Array in [[Vector3(0.010, 2.02, 0.006), Vector3(0.553, 1.04, 1.905)], [Vector3(0.010, 2.02, 0.006), Vector3(-0.553, 1.04, 1.905)], [Vector3(1.10, 0.010, 0.006), Vector3(0, 2.052, 1.905)], [Vector3(1.10, 0.012, 0.006), Vector3(0, 0.022, 1.905)]]: st.D.box(gap, r[0], r[1]).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var in_ := st.D.box(gap, Vector3(0.205, 0.034, 0.004), SLOT + Vector3(0, 0, 0.020)); in_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var low := st.D.lamp(Color.WHITE, 0.0, Vector3(0.0, 0.12, 1.66), 1.7); low.light_specular = 0.1
	# what it is: a table on the other side, the tape recorder, the needles, and a hand that knows what it is doing
	var far := Chamber.new(); st.add_child(far); far.room = st.room; far.position = Stage.FAR; st.undo.append(func() -> void: far.queue_free()); st.ticks.append(func(_t: float, d: float) -> void: far.update(d)); var pl := Place.new(far); pl.room({w = 2.6, h = 2.3, d = 2.4, wall = Place.surf("plaster", Color("#a85f6c"), {grime = 0.3}), floor = Place.surf("boards", Color("#5a3a30")), ceil = Place.surf("plaster", Color("#8a5560"))}); var T := Vector3(0, 0.70, -1.30)
	far.box(Chamber.tile("wood", Color(0.52, 0.34, 0.22), 0.6), Vector3(1.5, 0.04, 0.70), T + Vector3(0, -0.02, 0)); var rec := pl.prop("recorder", T + Vector3(-0.14, 0, 0.02), 0.0); pl.finish(); var ra: Node3D = rec.find_child("s_recorder_reela*", true, false); var rb: Node3D = rec.find_child("s_recorder_reelb*", true, false)
	var casing := Mats.flat(Color(0.075, 0.075, 0.085), 0.45, 0.3); var M := far.node(T + Vector3(0.0, 0.17, -0.245)); M.rotation.x = -0.12; far.box(casing, Vector3(0.98, 0.34, 0.10), Vector3(0, 0, -0.05), Vector3.ZERO, M); var needles := []; var bars := []; var ivory := Mats.flat(Color(0.93, 0.86, 0.66), 0.5, 0, 0.55, Color(1.0, 0.82, 0.50)); var black := Mats.flat(Color(0.03, 0.03, 0.03), 0.6); var redm := Mats.flat(Color(0.70, 0.05, 0.04), 0.6)
	for s: float in [-1.0, 1.0]:
		var m := far.node(Vector3(s * 0.165 - 0.16, 0.055, 0.001)); m.reparent(M, false); far.box(ivory, Vector3(0.200, 0.125, 0.004), Vector3.ZERO, Vector3.ZERO, m); far.box(black, Vector3(0.200, 0.022, 0.012), Vector3(0, -0.058, 0.003), Vector3.ZERO, m)
		for i in 9: var w := (i - 4) * 0.19; far.box(redm if i > 5 else black, Vector3(0.0030, 0.014 if i % 2 else 0.020, 0.001), Vector3(sin(w) * 0.094, -0.050 + cos(w) * 0.094, 0.0026), Vector3(0, 0, -w), m)
		far.write("YOU" if s < 0.0 else "DRUM", Vector3(0, -0.012, 0.0030), 0.017, Color(0.08, 0.07, 0.06), 0, 1.0, m, "gothicb"); var ne := far.node(Vector3(0, -0.050, 0.005)); ne.reparent(m, false); far.box(redm, Vector3(0.0028, 0.092, 0.001), Vector3(0, 0.046, 0), Vector3.ZERO, ne); needles.append(ne)
	for x in 8: for y in 7: var c: Color = Color(0.25, 1.0, 0.40) if y < 4 else (Color(1.0, 0.70, 0.15) if y < 6 else Color(1.0, 0.16, 0.10)); var lm := Mats.flat(c * 0.12, 0.4, 0, 1.0, c); far.box(lm, Vector3(0.026, 0.011, 0.004), Vector3(0.215 + x * 0.032, 0.000 + y * 0.0175, 0.003), Vector3.ZERO, M); bars.append([lm, x, y])
	for x in 5: far.cyl(Mats.flat(Color(0.55, 0.54, 0.52), 0.3, 0.9), 0.0155, 0.018, Vector3(-0.38 + x * 0.115, -0.090, 0.009), Vector3(PI / 2, 0, 0), 0.013, M)
	var lb := far.node(Vector3(0.330, -0.085, 0.002)); lb.reparent(M, false); lb.rotation.z = 0.035; far.box(Mats.flat(Color(0.90, 0.86, 0.74), 0.95), Vector3(0.250, 0.082, 0.001), Vector3.ZERO, Vector3.ZERO, lb); far.write("GUARD READS\nHANDBOOK (dub)", Vector3(0, 0, 0.0012), 0.036, Color(0.10, 0.12, 0.42), 0, 1.0, lb, "h_quick")
	var own := st.D.item("tape", Vector3.ZERO); own.reparent(far); own.position = T + Vector3(0.265, 0.002, -0.040); own.rotation = Vector3(0, 0.35, 0); own.scale = Vector3.ONE * 1.25; far.lamp(Color(1.0, 0.86, 0.70), 0.85, T + Vector3(-0.45, 0.75, 0.55), 2.4, true); far.lamp(Color(1.0, 0.72, 0.74), 0.55, T + Vector3(0.65, 0.95, 0.75), 2.6); var party := far.lamp(Color.WHITE, 0.0, T + Vector3(0.55, 0.60, 0.10), 2.2); var hand := _arm(st, false, PINKCUFF); hand.reparent(far, false); hand.set_pose(Hands.shape("point")); var press := {k = 0.0}
	st.every(func(_t: float, d: float) -> void:
		var b := int((st.T - t0) / 0.56); var k := fmod(st.T - t0, 0.56) / 0.56; var hit := exp(-k * 1.9) * (1.0 if b % 2 == 0 else 0.45); var c: Color = cols[b % 4]
		if b != beat[0]:
			beat[0] = b; if b % 2 == 0: st.room.door_shake = 0.7; st.room.letter_open = 1.2
		glow.light_color = c; low.light_color = c; glow.light_energy = 3.4 * hit; low.light_energy = 2.2 * hit; gap.emission = c; gap.emission_energy_multiplier = 0.25 + 3.2 * hit; party.light_color = c; party.light_energy = 1.3 * hit
		if ra: ra.rotate_y(d * 2.2)
		if rb: rb.rotate_y(d * 3.1)
		for i in 2: var up: float = (0.55 + 0.35 * sin(st.T * 7.3) * sin(st.T * 2.9)) if i == 0 else 0.18 + 0.75 * hit; needles[i].rotation.z = lerpf(needles[i].rotation.z, 0.72 - 1.36 * up, 1.0 - exp(-d * 16.0))
		for q: Array in bars: var lvl := 7.0 * clampf(0.30 + 0.28 * sin(st.T * (3.1 + float(q[1])) + float(q[1]) * 1.7) + 0.50 * hit, 0.05, 1.0); (q[0] as StandardMaterial3D).emission_energy_multiplier = 2.4 if float(q[2]) < lvl else 0.02
		hand.put(_w(T + Vector3(0.128, 0.252 + 0.020 * (1.0 - hit), 0.268), Vector3(-0.62, -0.42, -0.66), Vector3(0.12, 0.85, -0.50)), T + Vector3(0.66, 0.10, 0.78), Vector3(0.2, -0.5, 1.0)))
	st.tw(2.0, func(k: float) -> void: kl.light_energy = 0.75 - 0.50 * k); await st.move(Vector3(0.16, 1.26, 0.36), Vector3(0.0, 0.86, 1.95), 2.4); await st.wait(0.04 + 0.56 * 2.0 - fmod(st.T - t0, 1.12)); st.mark("key"); await st.wait(1.0)
	# down to the slot, and through it
	await st.move(Vector3(0.0, 0.775, 1.62), SLOT + Vector3(0, 0, 0.2), 1.5, Stage.IN); st.wash(Color.BLACK, 1.0, 0.12); await st.wait(0.14); st.room.visible = false; st.D.visible = false; var o := Stage.FAR; var rim := Mats.flat(Color(0.30, 0.21, 0.08), 0.35, 0.8); var fr := far.node(Vector3(0, 0.985, -0.305))
	for r: Array in [[Vector3(0.8, 0.30, 0.02), Vector3(0, 0.205, 0)], [Vector3(0.8, 0.30, 0.02), Vector3(0, -0.205, 0)], [Vector3(0.3, 0.2, 0.02), Vector3(0.252, 0, 0)], [Vector3(0.3, 0.2, 0.02), Vector3(-0.252, 0, 0)]]: far.box(rim, r[0], r[1], Vector3.ZERO, fr)
	fr.rotation.x = -0.20; st.cut(o + Vector3(0, 1.015, -0.165), o + T + Vector3(0.02, 0.13, -0.10)); st.fov = -14.0; await st.wash(Color.BLACK, 0.0, 0.25); st.tw(1.6, func(k: float) -> void: st.fov = -14.0 - 8.0 * k); st.move(o + Vector3(0, 1.005, -0.215), o + T + Vector3(0.02, 0.13, -0.10), 1.6); await st.wait(1.5); st.mark("peak"); await st.wait(0.9); st.tw(1.2, func(_k: float) -> void: fr.visible = st.base.origin.z - o.z > -0.29)
	st.tw(1.7, func(k: float) -> void: st.fov = -22.0 * (1.0 - k)); await st.move(o + T + Vector3(0.10, 0.40, 0.56), o + T + Vector3(0.09, 0.12, -0.16), 1.7); st.mark("resolve"); await st.wait(1.4)

## Somebody walks round the door with your lamp, on their side.
func lightreading() -> void:
	st.hide_hands = true; st.g.state.flash = false; _slot(st, 0.0); var lamp := st.D.item("torch", SLOT + Vector3(0, 0, -0.10)); lamp.rotation.y = PI; st.room.letter_open = 1.4; await st.move(Vector3(0.10, 1.10, 1.22), SLOT, 0.8); await st.tw(0.45, func(k: float) -> void: lamp.position.z = SLOT.z - 0.10 + 0.30 * k, Stage.IN); lamp.visible = false; st.sfx("mail"); await st.dim(0.03, 0.9)
	var V := Color(0.45, 0.20, 1.0); var seg := []; for i in 88: # up the right side, over the top, down the left side, back along the floor
		var u := i / 88.0; var at: Vector3; var up := true
		if u < 0.33: at = Vector3(-0.553, 0.05 + 2.0 * u / 0.33, 1.905)
		elif u < 0.50: at = Vector3(-0.553 + 1.106 * (u - 0.33) / 0.17, 2.055, 1.905); up = false
		elif u < 0.83: at = Vector3(0.553, 2.05 - 2.0 * (u - 0.50) / 0.33, 1.905)
		else: at = Vector3(0.553 - 1.106 * (u - 0.83) / 0.17, 0.022, 1.905); up = false
		var m := Mats.flat(Color(0.05, 0.02, 0.12), 0.5, 0, 0.01, V); var o := st.D.box(m, Vector3(0.011, 0.071, 0.008) if up else Vector3(0.068, 0.011, 0.008), at); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; seg.append([m, at, u])
	var ink := Color(0.50, 1.0, 0.72); var let := []; for s: float in [-1.0, 1.0]: for i in 5: let.append([st.D.write("HELLO"[i], Vector3(s * 0.665, 1.62 - i * 0.27, 1.815), 0.17, ink, PI, 1.0, null, "covered"), Vector3(s * 0.553, 1.62 - i * 0.27, 1.9)])
	for i in 5: let.append([st.D.write("HELLO"[i], Vector3(0.36 - i * 0.18, 2.155, 1.86), 0.13, ink, PI, 1.0, null, "covered"), Vector3(0.36 - i * 0.18, 2.055, 1.9)])
	for l in let: l[0].modulate.a = 0.0; l[0].shaded = false
	var l0 := st.light(0, V, 0.0, Vector3(0, 0.8, 1.6)); var l1 := st.light(1, V, 0.0, Vector3(0, 1.2, 1.45)); var q := {u = -0.08, all = 0.0, on = 0.0}; st.every(func(t: float, _d: float) -> void:
		var at := Vector3(0, 0.735, 1.9)
		for s in seg:
			var e := absf(wrapf(s[2] - q.u, -0.5, 0.5)); var k := exp(-pow(e / 0.055, 2.0)) * float(q.on); if e < 0.008: at = s[1]
			s[0].emission_energy_multiplier = 0.02 + 11.0 * k + (5.0 + 0.5 * sin(t * 3.0 + float(s[2]) * 20.0)) * float(q.all)
		for l in let: var d: float = (l[1] as Vector3).distance_to(at); l[0].modulate = Color(ink * 1.5, maxf(maxf(l[0].modulate.a * 0.992, exp(-pow(d / 0.30, 2.0)) * float(q.on)), float(q.all)))
		if at.y != 0.735: l0.position = l0.position.lerp(at + Vector3(0, 0, -0.18), 0.5)
		l0.light_energy = 1.5 * float(q.on) * (1.0 - float(q.all)); l1.light_energy = 1.7 * float(q.all))
	st.sfx("x_lightreading"); _to(st, q, "on", 1.0, 0.4); st.later(1.5, func() -> void: st.mark("reveal")); st.move(Vector3(-0.10, 1.42, -0.02), Vector3(0, 1.14, 2.0), 3.4); await st.tw(4.0, func(k: float) -> void: q.u = -0.08 + 1.0 * k, Stage.LIN); st.mark("key"); _to(st, q, "on", 0.0, 0.5); await _to(st, q, "all", 1.0, 1.2); st.mark("peak"); await st.move(Vector3(0.0, 1.34, 0.10), Vector3(0, 1.22, 2.0), 1.6); st.mark("resolve"); await st.wait(1.2)

## Five letters. The hands get older, both of them.
func penpals() -> void:
	st.hide_hands = true; _slot(st); var old := Vector3(-0.2, -0.2, -0.2); st.D.lamp(Color(1.0, 0.86, 0.68), 0.7, Vector3(0.45, 1.35, 1.15), 1.8, true); st.D.lamp(Color(1.0, 0.68, 0.66), 0.45, SLOT + Vector3(0.06, 0.10, 0.26), 1.0)
	var L := [["merry xmas,\nother side", Color(0.86, 0.90, 0.94), Color.WHITE, Color(1.9, 0.95, 1.12)], ["the hip\nis fine now", Color(0.92, 0.86, 0.66), Color(0.80, 0.72, 0.60), Color(1.6, 0.80, 1.05)], ["they painted\nit pink. again", Color(0.94, 0.72, 0.77), Color(0.55, 0.62, 0.50), Color(1.5, 1.05, 0.95)], ["still here?", Color(0.86, 0.85, 0.80), Color(0.95, 0.82, 0.62), Color(1.45, 1.25, 1.30)]]
	for i in 4:
		var age := i / 3.0; var a := _arm(st, false, L[i][2]); var b := _arm(st, false, L[i][3]); _aged(a, age); _aged(b, age); var e := _letter(L[i][1], L[i][0]); var q := {p = 0.0, g = 0.0, t = 0.0}; var cam: Array = [[Vector3(0.20, 1.02, 1.36), 0.0], [Vector3(-0.18, 1.06, 1.40), 0.0], [Vector3(0.02, 1.14, 1.42), 0.0], [Vector3(0.24, 0.94, 1.44), 0.0]][i]
		var tr: float = [0.0004, 0.0008, 0.0016, 0.0028][i]; st.every(func(t: float, _d: float) -> void:
			if not e.visible: return
			var j := Vector3(sin(t * 31.0), sin(t * 37.0), 0) * tr; var z: float = -0.21 + 0.10 * float(q.p) + 0.26 * float(q.t); e.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -PI / 2 + 0.55 * (1.0 - float(q.p))), SLOT + Vector3(0, 0.05 * (1.0 - float(q.p)), z) + j)
			var hold := SLOT + Vector3(-0.045, 0.012 + 0.06 * (1.0 - float(q.p)), -0.21 - 0.075 - 0.075 + 0.10 * float(q.p) - 0.10 * float(q.t)) + j; a.put(_w(hold + Vector3(-0.005, 0.045, 0.02), Vector3(0.25, -0.42, 1), Vector3(-0.35, 1, 0.42)), Vector3(-0.32, 1.05, 1.05), Vector3(-0.8, -0.5, 0)); a.set_pose(_mix(Hands.shape("pinch"), Hands.shape("open"), q.t))
			b.put(_w(SLOT + Vector3(0.055, 0.020, 0.10 - 0.10 * float(q.g) + 0.26 * float(q.t)) - j, Vector3(-0.15, -0.10, -1), Vector3(0.45, 1, -0.1)), Vector3(0.12, 0.82, 2.55), Vector3(0.7, -0.6, 0)); b.set_pose(_mix(Hands.shape("open"), Hands.shape("pinch"), q.g)); b.visible = q.g > 0.0)
		st.cut(cam[0], SLOT + Vector3(0, 0.02, -0.10)); st.wash(Color.BLACK, 0.0, 0.18); st.move(cam[0] + Vector3(0, -0.02, 0.05), SLOT + Vector3(0, 0.02, -0.09), 1.9, Stage.LIN); await _to(st, q, "p", 1.0, 0.55); await _to(st, q, "g", 1.0, 0.30, Stage.OUT); st.mark(["reveal", "key", "key", "peak"][i]); await st.wait(0.25 + 0.15 * age); await _to(st, q, "t", 1.0, 0.38, Stage.IN); await st.wash(Color.BLACK, 1.0, 0.16); e.visible = false; a.visible = false; b.visible = false
	var ph := _photo_wave(); var c := _arm(st, true, L[3][2]); _aged(c, 1.0); var pin := Hands.shape("pinch"); c.set_pose(pin); st.every(func(t: float, _d: float) -> void: var j := Vector3(sin(t * 31.0), sin(t * 37.0), 0) * 0.0012; ph.position = Vector3(0, 0.80, 1.62) + j; var x := ph.global_transform; c.put(st.you.both.pinch(c, x * Vector3(-0.086, -0.066, 0.0), x.basis.z, (x.basis * Vector3(0.80, 0.62, 0.0)).normalized(), pin), Vector3(0.40, 0.62, 1.12), Vector3(0.8, -0.6, 0)))
	st.cut(Vector3(0.0, 0.985, 1.29), Vector3(0, 0.79, 1.62)); await st.wash(Color.BLACK, 0.0, 0.4); await st.move(Vector3(0.0, 0.945, 1.365), Vector3(0.01, 0.79, 1.62), 1.4); st.mark("resolve"); await st.wait(1.3)
## Old skin: paler, thinner, veins that show
func _aged(a: Arm, k: float) -> void: a.skin.set_shader_parameter("tint", Color.WHITE.lerp(Color(1.02, 0.93, 0.86), k)); a.skin.set_shader_parameter("bump", 1.0 + 2.2 * k); a.skin.set_shader_parameter("pores", 0.5 + 0.5 * k); a.skin.set_shader_parameter("thin", 0.35 + 0.25 * k); a.skin.set_shader_parameter("blood", Color(0.75, 0.24, 0.16).lerp(Color(0.52, 0.28, 0.36), k))
## A photograph of a very old guard in a pink room, waving at a door. Taken from the door.
func _photo_wave() -> Node3D:
	var c := Chamber.new(); st.add_child(c); c.position = Vector3(30, 0, 40); c.build("blueempty", st.room); st.undo.append(func() -> void: c.queue_free()); st.ticks.append(func(_t: float, d: float) -> void: c.update(d)); var p := _who(st, {"head": "e", "wear": "uniform", "shirt": "#b9697a", "legs": "#4a1c26", "size": 0.95}, c.position + Vector3(0.0, 0, -1.55), 0.0, 1); p.look_at_point(c.position + Vector3(0, 1.45, 1)); p.express("smile", 0.9)
	st.every(func(t: float, _d: float) -> void: p.hand_to("r", p.global_position + Vector3(-0.33 + 0.05 * sin(t * 5.0), 1.62, 0.20))); var v := _view(st, Vector2i(560, 420), Stage.look(c.position + Vector3(0.10, 1.48, -0.30), c.position + Vector3(-0.06, 1.42, -1.6)), 44.0, 0.05)
	var o := st.D.node(Vector3.ZERO, PI); o.rotation = Vector3(-0.52, PI, 0.05); st.D.box(Mats.flat(Color(0.90, 0.88, 0.82), 0.5), Vector3(0.196, 0.156, 0.0015), Vector3(0, -0.004, 0), Vector3.ZERO, o); _quad(st, _glass(v, Color(1.0, 0.94, 0.84)), Vector2(0.176, 0.128), Vector3(0, 0.004, 0.0012), Vector3.ZERO, o); return o

## From inside the locker: a door, a light, a pair of slippers.
func dingdong() -> void:
	st.fx("slats", 1.0); st.hide_hands = true; st.cut(Vector3(-1.60, 1.46, 1.36), Vector3(0.05, 1.10, 1.86)); st.sfx("ding"); _snd(st, "chime", -4, 0.8, Vector3(0, 1, 2.6)); await st.wait(1.1); var c := st.load_set("hallwayman"); var own := _first(c); if own: own.visible = false
	for x in c.get_children(): if String(x.name).begins_with("s_slippers"): x.visible = false
	var p := _who(st, {"head": "f", "wear": "uniform", "shirt": "#9fb0cc", "legs": "#7f93b8", "size": 1.0}, Vector3(0.0, 0, 3.55), PI, 1); var plush := Mats.flat(Color(0.62, 0.20, 0.22), 1.0); var sole := Mats.flat(Color(0.86, 0.78, 0.66), 0.95)
	for s: String in ["l", "r"]:
		var b := p.sk.get_bone_global_rest(p.sk.find_bone("ball_" + s)).origin; var o := Node3D.new(); p.add_child(o); o.position = Vector3(b.x, 0, b.z - 0.035); st.D.ball(plush, 0.062, Vector3(0, 0.040, 0.030), Vector3(0.95, 0.72, 1.55), o); st.D.ball(plush, 0.054, Vector3(0, 0.030, -0.085), Vector3(0.95, 0.60, 1.2), o); st.D.ball(sole, 0.062, Vector3(0, 0.010, -0.02), Vector3(0.98, 0.17, 2.25), o); st.D.ball(sole, 0.022, Vector3(0, 0.092, 0.055), Vector3.ONE, o); p.pin_to(o, "foot_" + s)
	var warm := st.D.lamp(Color(1.0, 0.76, 0.46), 0.0, Vector3(-0.25, 1.9, 2.05), 3.4, true); st.sfx("creak"); st.tw(2.0, func(k: float) -> void: warm.light_energy = 1.5 * k); await st.swing(1.75, 2.2); st.mark("reveal"); p.walk_to(Vector3(-0.10, 0, 1.52), 1.0, PI, "", 2.1); st.sfx("x_dingdong")
	var low := st.D.lamp(Color(1.0, 0.84, 0.64), 0.0, Vector3(-0.75, 0.55, 1.05), 1.5); st.tw(1.6, func(k: float) -> void: st.fov = -24.0 * k; low.light_energy = 0.35 * k); await st.wait(0.5); await st.move(Vector3(-1.58, 0.98, 1.30), Vector3(-0.10, 0.02, 1.52), 1.7); p.express("angry", 0.5); p.turn_to(PI - 1.1); await st.wait(1.0); st.mark("key"); p.turn_to(PI + 1.1); await st.wait(1.4); st.mark("peak")
	p.walk_to(Vector3(0.02, 0, 3.6), 1.0, 0.0, "", 2.3); for i in 4: st.later(0.35 + i * 0.5, func() -> void: _snd(st, "step_rug", 1, 0.9, Vector3(0, 0, 2.0)))
	await st.move(Vector3(-1.54, 1.00, 1.26), Vector3(0.0, 0.02, 2.10), 0.9); st.mark("resolve"); await st.wait(0.5); st.tw(1.5, func(k: float) -> void: warm.light_energy = 1.5 * (1.0 - 0.85 * k)); await st.swing(0.0, 1.6); st.sfx("clunk"); await st.wait(0.9)

## Sixty years nobody finished it. Then the lamps jump.
func twobits() -> void:
	_drop(st); st.hide_hands = true; st.snd.hush(5.0); var d0 := st.dim(0.62, 1.2); var s0: bool = st.g.state.screen; st.undo.append(func() -> void: st.g.state.screen = s0); st.move(Vector3(0.0, 1.55, 0.55), st.DOOR, 1.8); await d0; st.g.state.screen = false; st.sfx("clockstop"); st.mark("reveal"); await st.wait(1.3)
	var ls: bool = st.g.state.light_switch; var lp: bool = st.g.state.power.lights; st.undo.append(func() -> void: st.g.state.light_switch = ls; st.g.state.power.lights = lp)
	# two blows from behind that bend the door into the room against its bolts
	var leaf: Node3D = st.room.n.door_leaf; var blow := {t = 9.0, a = 0.0}; leaf.set_meta("held", true); st.undo.append(func() -> void: leaf.remove_meta("held")); st.every(func(_t: float, d: float) -> void: blow.t += d; leaf.transform = st.room.door_at(float(blow.a) * exp(-float(blow.t) * 2.8) * absf(cos(float(blow.t) * 5.2)) + st.room.door_shake * 0.004 * sin(st.T * 70.0)))
	st.sfx("x_twobits") # two knocks: 0 and 0.55
	for i in 2:
		st.g.state.light_switch = true; st.g.state.power.lights = true; st.room.dim = 1.3; if i == 0: st.later(0.30, func() -> void: st.g.state.light_switch = false)
		st.room.door_shake = 4.8; blow.t = 0.0; blow.a = 0.080 + 0.030 * i; st.shake = 1.0; st.room.k.bulb_kick = 0.34 + 0.12 * i; st.room.flicker = 0.18; _dustfall(st, Vector3(0, 2.50, 1.55), Vector3(1.0, 0.02, 0.35), 70, 0.8 + 0.5 * i); _dustfall(st, Vector3(-0.10, 2.52, 0.20), Vector3(0.62, 0.02, 0.5), 60, 1.0 + 0.6 * i); _dustfall(st, Vector3(0, 2.10, 1.72), Vector3(0.62, 0.03, 0.12), 90 + 60 * i, 1.0 + 0.4 * i)
		if i == 0:
			await st.wait(0.14); st.mark("key"); await st.wait(0.41)
	st.dim(1.6, 0.8); await st.wait(0.4); st.mark("peak"); _dustfall(st, Vector3(0, 2.06, 1.76), Vector3(0.58, 0.02, 0.08), 110, 0.8); await st.move(Vector3(0.16, 1.30, 0.62), Vector3(-0.02, 1.44, 2.0), 1.7); _dustfall(st, Vector3(0, 2.06, 1.66), Vector3(0.58, 0.02, 0.16), 90, 1.0); st.mark("resolve"); await st.wait(1.5)
## Sixty years of dust comes off the ceiling, once
static func _dustfall(s: Stage, at: Vector3, ext: Vector3, n: int, k := 1.0) -> void:
	var m := Mats.flat(Color(0.78, 0.74, 0.66), 1.0); m.backlight_enabled = true; m.backlight = Color(0.7, 0.6, 0.45); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var b := BoxMesh.new(); b.size = Vector3(0.006, 0.0015, 0.005); mm.mesh = b; mm.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.D.add_child(o)
	var ps := []; for i in n: ps.append([at + Vector3(randf_range(-ext.x, ext.x), randf_range(-ext.y, ext.y), randf_range(-ext.z, ext.z)), randf_range(0.15, 0.55), Vector3(randf(), randf(), randf()) * 6.0, randf_range(0.5, 1.6) * k, randf() * 0.5])
	var t0 := s.T; s.every(func(_t: float, _d: float) -> void:
		for i in n: var p: Array = ps[i]; var t := maxf(0.0, s.T - t0 - float(p[4])); var y := maxf(0.004, (p[0] as Vector3).y - float(p[1]) * t - 0.05 * minf(t, 0.6)); var a: Vector3 = p[2] * t if y > 0.005 else Vector3.ZERO; mm.set_instance_transform(i, Transform3D(Basis.from_euler(a).scaled(Vector3.ONE * float(p[3]) * minf(1.0, t * 8.0)), Vector3((p[0] as Vector3).x + 0.03 * sin(t * 2.0 + i), y, (p[0] as Vector3).z + 0.03 * cos(t * 1.7 + i)))))

## A stage, a stool, a microphone, and nobody.
func knockknock() -> void:
	st.hide_hands = true; await st.move(Vector3(0.80, 1.44, 1.42), Vector3(0.98, 1.36, 1.95), 0.8); st.snd.one("squelch", -4); await st.wait(0.5); var c := st.load_set("comedy"); var spots := c.find_children("*", "SpotLight3D", true, false); var lamps := c.find_children("*", "OmniLight3D", true, false); var was := lamps.map(func(l: Light3D) -> float: return l.light_energy); var sp: SpotLight3D = spots[0]; sp.light_energy = 0.0
	var dark := [0.0]; st.every(func(_t: float, _d: float) -> void: for i in lamps.size(): if (lamps[i] as Node3D).position.z < -3.9: lamps[i].light_energy = float(was[i]) * dark[0]); await st.move(Vector3(-0.05, 1.58, 0.35), st.DOOR, 0.9); st.sfx("creak"); st.swing(1.95, 2.0); await st.wait(1.8); st.mark("reveal")
	await st.move(Vector3(-0.34, 1.52, 3.10), Vector3(-0.05, 1.25, 6.8), 2.0); st.snd.one("contactor", 4, 0.8, Vector3(0, 2, 5)); sp.light_energy = 15.5; dark[0] = 1.0; st.mark("key"); await st.wait(0.7)
	var mic: Node3D; for x in c.get_children(): if String(x.name).begins_with("s_micstand"): mic = x
	var h: float = mic.scale.y if mic else 1.0; await st.move(Vector3(0.16, 1.44, 5.72), Vector3(-0.05, 1.46, 6.85), 1.9); st.mark("peak"); await st.wait(0.4); if mic: await st.tw(1.3, func(k: float) -> void: mic.scale.y = h * (1.0 - 0.22 * k))
	await st.wait(0.7); st.mark("resolve"); await st.wait(1.3)

## In sixty years, not one of you asked.
func please() -> void:
	st.hide_hands = true; var c := st.load_set("nook"); for x in c.get_children(): if String(x.name).begins_with("s_blanket"): x.visible = false
	var cu := MeshInstance3D.new(); cu.mesh = _cushion(1.0); cu.material_override = Chamber.tile("cloth", Color(0.62, 0.40, 0.14), 0.95, 1.6); c.add_child(cu); cu.position = Vector3(0.0, 0.455, -1.25); cu.rotation.y = 0.25; for m: Vector3 in [Vector3(0.19, 0.035, 0.19), Vector3(-0.19, 0.035, 0.19), Vector3(0.19, 0.035, -0.19), Vector3(-0.19, 0.035, -0.19)]: c.ball(Mats.flat(Color(0.55, 0.16, 0.12), 0.95), 0.014, m, Vector3.ONE, cu)
	var side := c.lamp(Color(1.0, 0.70, 0.36), 0.7, Vector3(-0.55, 0.72, -1.45), 1.3, true); side.light_size = 0.02
	await st.move(Vector3(0.0, 1.56, 0.70), st.DOOR, 0.9); st.sfx("x_please"); st.shake = 0.35; st.room.door_shake = 0.8; var roll := [0.0]; await st.tw(0.6, func(k: float) -> void: st.base.basis = Stage.look(Vector3(0, 1.56, 0.7), st.DOOR, 0.035 * sin(k * PI)).basis); st.sfx("creak"); st.mark("reveal"); st.swing(1.95, 2.9); await st.tw(2.5, func(k: float) -> void: roll[0] = k; st.base = Stage.look(Vector3(0.0, 1.56, 0.70 + 0.25 * k), Vector3(0, 1.42 - 0.12 * k, 3.0), -0.05 * sin(k * PI)))
	st.mark("key"); await st.move(Vector3(0.03, 1.42, 2.05), Vector3(0.0, 0.72, 3.45), 2.2); st.mark("peak"); st.tw(3.4, func(k: float) -> void: cu.mesh = _cushion(1.0 - 0.38 * k), Stage.OUT); await st.move(Vector3(0.08, 1.24, 2.30), Vector3(0.0, 0.97, 3.60), 2.0); # what they sat on, and what they wrote, in one picture
	st.mark("resolve"); await st.wait(1.5)
## A cushion somebody has been sitting on for sixty years. d: how deep they still sit in it
static func _cushion(d: float) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 26; var at := func(i: int, j: int) -> Vector3: var x := i * 2.0 / n - 1.0; var y := j * 2.0 / n - 1.0; var e := pow(maxf(0.0, (1.0 - pow(absf(x), 3.5)) * (1.0 - pow(absf(y), 3.5))), 0.42); var r := Vector2(x * 1.0 + 0.05, y * 1.12).length(); return Vector3(x * 0.20, 0.035 + e * (0.085 - 0.070 * d * exp(-pow(r / 0.52, 4.0))) + 0.004 * sin(atan2(y, x) * 7.0) * e * smoothstep(0.35, 0.8, r), y * 0.20)
	for i in n: for j in n: for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]: var v: Vector3 = at.call(i + q.x, j + q.y); s.set_smooth_group(0); s.set_uv(Vector2(v.x, v.z) * 5.0); s.add_vertex(v)
	for i in n: for j in n: for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)]: var v: Vector3 = at.call(i + q.x, j + q.y); s.set_smooth_group(1); s.set_uv(Vector2(v.x, v.z) * 5.0); s.add_vertex(Vector3(v.x, 0.035 - (v.y - 0.035) * 0.35, v.z))
	s.index(); s.generate_normals(); return s.commit()

## A hand that acts. K = [[time, wrist, fingers, stop?], ...] wrist: a Transform3D or a function that gives one. Between two keys it runs in one curve; at a "stop" it comes to rest.
## sh gives the shoulder, out says where the elbow goes
static func _perform(s: Stage, a: Arm, sh: Callable, out: Callable, K: Array, q: Dictionary) -> void:
	var at := func(i: int) -> Transform3D: return K[i][1].call() if K[i][1] is Callable else K[i][1]
	s.every(func(_t: float, _d: float) -> void:
		var t: float = q.t; var i := 0
		while i < K.size() - 2 and t >= float(K[i + 1][0]): i += 1
		var t0: float = K[i][0]; var t1: float = K[i + 1][0]; var L := maxf(t1 - t0, 0.001); var u := clampf((t - t0) / L, 0.0, 1.0); var A: Transform3D = at.call(i); var B: Transform3D = at.call(i + 1); var m0 := Vector3.ZERO; var m1 := Vector3.ZERO; var e0 := 0.0; var e1 := 0.0
		if not K[i][3] and i > 0: m0 = (B.origin - (at.call(i - 1) as Transform3D).origin) / (t1 - float(K[i - 1][0])) * L; e0 = 1.0
		if not K[i + 1][3] and i + 2 < K.size(): m1 = ((at.call(i + 2) as Transform3D).origin - A.origin) / (float(K[i + 2][0]) - t0) * L; e1 = 1.0
		var u2 := u * u; var u3 := u2 * u; var e := (u3 - 2.0 * u2 + u) * e0 + (3.0 * u2 - 2.0 * u3) + (u3 - u2) * e1
		var o := A.origin * (2.0 * u3 - 3.0 * u2 + 1.0) + m0 * (u3 - 2.0 * u2 + u) + B.origin * (3.0 * u2 - 2.0 * u3) + m1 * (u3 - u2); o += Vector3(sin(t * 2.1), sin(t * 2.9 + 1.0), sin(t * 1.7 + 2.0)) * 0.0011
		var w := Transform3D(Basis(A.basis.get_rotation_quaternion().slerp(B.basis.get_rotation_quaternion(), clampf(e, 0.0, 1.0))), o); a.set_meta("w", w); a.put(w, sh.call(), out.call()); a.set_pose(_mix(K[i][2], K[i + 1][2], smoothstep(0.0, 1.0, u))))
## You on the floor, them on theirs. A slice goes over, a crust comes back, a hand asks for another one.
func extralarge() -> void:
	st.hide_hands = true; _drop(st); var card := Mats.flat(Color(0.62, 0.47, 0.31), 0.95); var bx := st.D.node(Vector3(0.36, 0.0135, 1.36), 0.22); bx.rotation.x = -0.078; st.D.box(card, Vector3(0.35, 0.006, 0.35), Vector3(0, 0.004, 0), Vector3.ZERO, bx); for w: Array in [[Vector3(0.35, 0.036, 0.005), Vector3(0, 0.02, 0.173)], [Vector3(0.35, 0.036, 0.005), Vector3(0, 0.02, -0.173)], [Vector3(0.005, 0.036, 0.35), Vector3(0.173, 0.02, 0)], [Vector3(0.005, 0.036, 0.35), Vector3(-0.173, 0.02, 0)]]: st.D.box(card, w[0], w[1], Vector3.ZERO, bx)
	var lid := st.D.node(); lid.reparent(bx, false); lid.position = Vector3(0.175, 0.038, 0); lid.rotation.z = -1.95; st.D.box(card, Vector3(0.35, 0.005, 0.35), Vector3(-0.175, 0, 0), Vector3.ZERO, lid); st.D.write("EXTRA\nLARGE", Vector3(-0.175, 0.004, 0), 0.05, Color(0.65, 0.08, 0.06), 0, 1.0, lid, "cooper").rotation = Vector3(-PI / 2, PI / 2, 0)
	for i in [3, 4, 5, 6]: _slice(bx, Vector3(0, 0.012, 0), i * TAU / 8.0 + 0.3)
	st.D.lamp(Color(1.0, 0.86, 0.66), 1.25, Vector3(0.70, 1.15, 1.00), 2.4, true); var glow := st.D.lamp(Color(1.0, 0.60, 0.56), 0.9, Vector3(0, 0.26, 2.14), 1.2); var two := st.you.both; var pin := Hands.shape("pinch"); var open := Hands.shape("open"); var wide := _mix(Hands.shape("pinch"), Hands.shape("wide"), 0.75); var ask := _mix(open, Hands.shape("fist"), 0.55); var keep := _mix(open, Hands.shape("fist"), 0.30)
	# where a slice lies in the box: its crust to you, its point to the middle
	var lies := func(i: int) -> Transform3D: var th := i * TAU / 8.0 + 0.3; var dir := Vector3(cos(th), 0, -sin(th)); return bx.global_transform * Transform3D(Basis.looking_at(dir, Vector3.UP), dir * 0.148 + Vector3(0, 0.012, 0))
	var one := st.D.node(); _slice(one, Vector3(0, 0, 0.140), PI / 2); var next := st.D.node(); _slice(next, Vector3(0, 0, 0.140), PI / 2 + 0.05); var crust := _crust(st.D.node()); var mine := _crust(st.D.node()); one.global_transform = lies.call(1); next.global_transform = lies.call(2); crust.visible = false; mine.visible = false
	var a := _arm(st); var b := _arm(st, false, PINKCUFF); var q := {t = 0.0}; var tilt := func(yaw: float, pitch: float, at: Vector3) -> Transform3D: return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch), at)
	var G: Transform3D = two.pinch(a, Vector3(0.012, 0.014, -0.002), Vector3(0.05, 1, -0.12), Vector3(-0.12, -0.30, 1), pin); var over: Transform3D = tilt.call(-0.05, 0.10, Vector3(0.015, 0.128, 1.760)); var tip: Transform3D = two.pinch(b, over * Vector3(0.004, 0.012, 0.118), Vector3(0.06, 1, 0.10), Vector3(0.10, -0.22, -1), pin); var gone := Transform3D(tip.basis, Vector3(-0.02, 0.17, 2.52))
	var laid: Transform3D = tilt.call(0.40, 0.0, Vector3(-0.075, 0.012, 1.690)); var Gb: Transform3D = two.pinch(b, laid * Vector3(0.0, 0.018, 0.0), Vector3(0.05, 1, 0.12), Vector3(0.12, -0.50, -0.9), pin); var palm := _w(Vector3(0.015, 0.078, 1.885), Vector3(-0.06, 0.10, -1), Vector3(0.10, -1, -0.12)); var onto: Transform3D = tilt.call(-0.10, 0.03, Vector3(0.018, 0.116, 1.690)); var beside: Transform3D = tilt.call(-0.18, 0.0, Vector3(0.020, 0.012, 1.610)); var Gm: Transform3D = two.pinch(a, Vector3(0.012, 0.018, 0.0), Vector3(0.05, 1, -0.15), Vector3(-0.40, -0.45, 0.8), pin)
	var idle := func() -> Transform3D: return st.base * Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0.26, -0.60, -0.22))
	var up := func(x: Transform3D, y: float) -> Transform3D: return Transform3D(x.basis, x.origin + Vector3(0, y, 0))
	var s1: Transform3D = lies.call(1); var s2: Transform3D = lies.call(2)
	_perform(st, a, func() -> Vector3: return st.base * Vector3(0.20, -0.32, 0.06), func() -> Vector3: return st.base.basis * Vector3(0.75, -0.80, 0.15), [[0.0, up.call(s1 * G, 0.09), wide, true], [0.42, s1 * G, wide, true], [0.62, s1 * G, pin, true], [1.15, (tilt.call(-0.30, 0.16, Vector3(0.27, 0.150, 1.32)) as Transform3D) * G, pin, false], [1.70, (tilt.call(-0.14, 0.20, Vector3(0.11, 0.190, 1.56)) as Transform3D) * G, pin, false], [2.20, over * G, pin, true], [2.62, over * G, pin, true], [2.80, over * G, wide, false], [3.35, idle, open, true],
		[7.00, idle, wide, true], [7.55, s2 * G, wide, true], [7.75, s2 * G, pin, true], [8.20, (tilt.call(0.10, 0.14, Vector3(0.22, 0.165, 1.36)) as Transform3D) * G, pin, false], [8.85, onto * G, pin, true], [9.05, onto * G, wide, true], [9.55, idle, open, true], [9.70, idle, pin, true], [10.45, beside * Gm, pin, true], [10.62, beside * Gm, wide, true], [11.20, idle, open, true]], q)
	_perform(st, b, func() -> Vector3: return Vector3(-0.10, 0.42, 2.86), func() -> Vector3: return Vector3(-0.8, -0.35, 0.0), [[1.55, gone, wide, true], [2.32, tip, wide, true], [2.52, tip, pin, true], [2.66, tip, pin, true], [3.30, gone, pin, true], [4.45, gone, pin, true], [5.00, Transform3D(Gb.basis, Vector3(-0.030, 0.165, 2.06)), pin, false], [5.50, Gb, pin, true], [5.66, Gb, wide, true], [5.90, up.call(Gb, 0.045), wide, true], [6.02, up.call(Gb, 0.012), wide, true], [6.14, up.call(Gb, 0.040), wide, true], [6.26, up.call(Gb, 0.012), wide, true], [6.42, up.call(Gb, 0.045), open, false],
		[6.90, palm, open, true], [7.10, palm, ask, true], [7.30, palm, open, true], [7.50, palm, ask, true], [7.72, palm, open, true], [8.80, palm, open, true], [8.98, up.call(palm, -0.010), open, true], [9.15, up.call(palm, -0.004), keep, true], [9.45, up.call(palm, 0.008), keep, false], [10.10, Transform3D(palm.basis, Vector3(0.0, 0.150, 2.52)), keep, true], [30.0, Transform3D(palm.basis, Vector3(0.0, 0.150, 2.52)), keep, true]], q)
	var f := {o = 0.10, by = "", rel = Transform3D(), n = "", rn = Transform3D()}; var W := func(x: Arm) -> Transform3D: return x.get_meta("w", Transform3D())
	st.every(func(_t: float, d: float) -> void: # who has what
		q.t += d; var t: float = q.t; var g := G.affine_inverse()
		if t > 0.60 and t < 2.58: one.global_transform = (W.call(a) as Transform3D) * g
		elif t >= 2.58:
			if f.by == "": f.by = "b"; f.rel = (W.call(b) as Transform3D).affine_inverse() * one.global_transform
			one.global_transform = (W.call(b) as Transform3D) * (f.rel as Transform3D); one.visible = t < 3.32
		crust.visible = t > 4.5; if t > 4.5 and t < 5.60: crust.global_transform = (W.call(b) as Transform3D) * Gb.affine_inverse() * laid
		elif t >= 5.60: crust.global_transform = laid
		if t > 7.74 and t < 8.98: next.global_transform = (W.call(a) as Transform3D) * g
		elif t >= 8.98:
			if f.n == "": f.n = "b"; f.rn = (W.call(b) as Transform3D).affine_inverse() * next.global_transform
			next.global_transform = (W.call(b) as Transform3D) * (f.rn as Transform3D); next.visible = t < 10.12
		mine.visible = t > 9.70; if t > 9.70: mine.global_transform = (W.call(a) as Transform3D) * Gm.affine_inverse() if t < 10.55 else beside
		var want := 0.46 if (t > 1.9 and t < 3.15) or (t > 4.72 and t < 9.95) else 0.11 + (0.012 * absf(sin(t * 9.0)) if (t > 3.3 and t < 4.5) or t > 10.3 else 0.0); f.o = lerpf(f.o, want, 1.0 - exp(-d * 11.0)); st.room.flap_open = f.o; b.visible = t > 1.5 and (t < 3.35 or t > 4.4) and t < 10.15; glow.light_energy = 0.9 + 0.25 * sin(t * 6.3) * float((t > 3.3 and t < 4.5) or t > 10.3))
	st.cut(Vector3(0.44, 0.60, 0.88), Vector3(0.21, 0.02, 1.50)); await st.wait(0.45); st.move(Vector3(0.27, 0.45, 1.13), Vector3(0.03, 0.13, 1.80), 1.5); st.later(1.35, func() -> void: st.sfx("catflap")); await st.wait(2.45)
	for i in 4: st.later(0.35 + i * 0.30, func() -> void: _snd(st, "eat", 0, 0.8, Vector3(0, 0.3, 2.3)))
	st.move(Vector3(0.21, 0.32, 1.13), Vector3(-0.02, 0.09, 1.80), 1.6); await st.wait(1.85); st.sfx("catflap"); await st.wait(0.55); st.mark("reveal"); await st.wait(0.68); st.snd.one("tap", -8, 1.5, Vector3(-0.07, 0, 1.7)); await st.wait(0.24); st.snd.one("tap", -8, 1.6, Vector3(-0.07, 0, 1.7))
	await st.wait(0.60); st.move(Vector3(0.33, 0.47, 1.00), Vector3(0.10, 0.07, 1.64), 0.9); await st.wait(0.40); st.mark("key"); await st.wait(0.75); st.move(Vector3(0.21, 0.38, 1.12), Vector3(0.01, 0.09, 1.76), 1.2); await st.wait(0.95); st.mark("peak"); await st.wait(1.15); _snd(st, "eat", -4, 0.8, Vector3(0, 0.3, 2.3))
	await st.wait(0.42); st.sfx("tap"); st.move(Vector3(0.03, 0.30, 1.20), Vector3(-0.03, 0.045, 1.72), 1.7); for i in 4: st.later(0.2 + i * 0.33, func() -> void: _snd(st, "eat", -3, 0.8, Vector3(0, 0.3, 2.3)))
	await st.wait(1.7); st.mark("resolve"); await st.wait(1.1)
## An eighth of a pizza, its point at `at`, lying flat. Each knows which part of the whole it was.
func _slice(into: Node3D, at: Vector3, yaw: float) -> Node3D:
	var o := st.D.node(); o.reparent(into, false); o.position = at; o.rotation.y = yaw; st.D._mesh(_pie(-yaw, false), _baked(), Vector3.ZERO, Vector3.ZERO, o); return o
## What is left of a slice when somebody knows what a crust is for
func _crust(o: Node3D) -> Node3D: st.D._mesh(_pie(o.get_index() * 1.7, true), _baked(), Vector3(0, 0.008, 0.140), Vector3(0, PI / 2, 0), o); return o
func _baked() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/scene_extralarge.gdshader"); return m
## A wedge around +x. turn: where it was in the whole. rest: only the rim, bitten off along the inside
func _pie(turn: float, rest: bool) -> ArrayMesh:
	const R := 0.148; const NA := 22; var fs := [0.0, 0.12, 0.24, 0.36, 0.48, 0.60, 0.70, 0.78, 0.82, 0.845, 0.865, 0.89, 0.92, 0.95, 0.975, 0.992, 1.0]; var A := TAU / 16.0 * (0.985 if not rest else 0.90); var n := FastNoiseLite.new(); n.frequency = 1.0; var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var net := PackedVector3Array(); for i in NA + 1: for j in fs.size():
		var a := -A + 2.0 * A * i / NA; var g := a + turn; var f: float = fs[j]; if rest: f = maxf(f, 0.845 + 0.045 * absf(sin(a * 21.0 + turn)) + 0.012 * n.get_noise_1d(g * 30.0))
		var puff := 0.86 + 0.42 * n.get_noise_1d(g * 7.0) + 0.16 * n.get_noise_1d(g * 23.0 + 40.0); var u := clampf((f - 0.82) / 0.18, 0.0, 1.0); var y := 0.0086 + 0.0012 * n.get_noise_2d(cos(g) * f * 9.0, sin(g) * f * 9.0) + 0.0125 * puff * sqrt(maxf(0.0, 1.0 - pow(2.0 * u - 1.0, 2.0))) * float(u > 0.0) - 0.0030 * smoothstep(0.9, 1.0, u); var r := R * f * (1.0 + 0.016 * n.get_noise_1d(g * 5.0 + 90.0) * f); net.append(Vector3(cos(a) * r, y, sin(a) * r))
	var spot := func(i: int, j: int) -> Vector3: return net[i * fs.size() + j]
	var put := func(v: Vector3, side: float) -> void: var q := Vector2(v.x, v.z).rotated(turn) / R; t.set_uv(q); t.set_uv2(Vector2(side, v.y)); t.add_vertex(v)
	t.set_smooth_group(0)
	for i in NA: for j in fs.size() - 1:
		if (spot.call(i, j) as Vector3).distance_to(spot.call(i, j + 1)) < 0.00001 and (spot.call(i + 1, j) as Vector3).distance_to(spot.call(i + 1, j + 1)) < 0.00001: continue
		for e: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]: put.call(spot.call(i + e.x, j + e.y), 0.0)
	var wall := func(a: Vector3, b: Vector3, side: float) -> void: var a0 := Vector3(a.x, 0, a.z); var b0 := Vector3(b.x, 0, b.z); for v: Vector3 in [a, b, b0, a, b0, a0]: put.call(v, side)
	t.set_smooth_group(1); for i in NA: wall.call(spot.call(i, fs.size() - 1), spot.call(i + 1, fs.size() - 1), 0.0)
	t.set_smooth_group(-1); for j in fs.size() - 1: wall.call(spot.call(NA, j), spot.call(NA, j + 1), 1.0); wall.call(spot.call(0, j + 1), spot.call(0, j), 1.0)
	if rest: for i in NA: wall.call(spot.call(i + 1, 0), spot.call(i, 0), 1.0)
	t.index(); t.generate_normals(); return t.commit()

## DO NOT OPEN / UNTIL PAINT IS DRY. It is dry.
func restofsign() -> void:
	st.hide_hands = true; _drop(st); st.g.state.sign_fixed = false; st.undo.append(func() -> void: st.g.state.sign_fixed = true); var src: Node3D = st.room.n.sign_half; var h: Node3D = src.duplicate(); st.D.add_child(h); h.visible = true; var home: Transform3D = st.room.n.door_leaf.global_transform * src.transform if src.get_parent() == st.room.n.door_leaf else src.global_transform; home.origin.z -= 0.013 # over the ring of the peephole, which would stand in the middle of a word
	var a := _arm(st); var q := {k = 0.0, t = 0.0, d = 0.0}; st.D.lamp(Color(1.0, 0.88, 0.72), 0.7, Vector3(0.45, 1.95, 0.95), 2.2, true); st.every(func(_t: float, _d: float) -> void:
		var off := Vector3(-0.06, -0.24, -0.46) * (1.0 - float(q.k)); var tilt := Basis(Vector3.RIGHT, -0.45 * (1.0 - float(q.k))) * Basis(Vector3.BACK, 0.16 * (1.0 - float(q.k))); if h.get_parent() == st.D: h.global_transform = Transform3D(tilt * home.basis, home.origin + off)
		var hold := _w(home.origin + off + tilt * Vector3(-0.36, -0.10, -0.085), Vector3(0.62, 0.50, 0.55), Vector3(-0.45, 0.05, -0.85)); var flat := _w(Vector3(-0.21, 1.115 - 0.05 * float(q.d), 1.885), Vector3(0.18, 1.0, 0.05), Vector3(0, 0.05, -1)); a.put(hold.interpolate_with(flat, q.t), Vector3(-0.34, 1.12, 0.92), Vector3(-0.8, -0.6, 0)); a.set_pose(_mix(Hands.shape("pinch"), Hands.shape("flat"), q.t)))
	st.cut(Vector3(0.02, 1.50, 1.02), Vector3(-0.02, 1.52, 2.0)); st.later(0.32, func() -> void: st.sfx("x_restofsign")); await _to(st, q, "k", 0.97, 1.4); st.mark("reveal"); await _to(st, q, "k", 1.0, 0.22, Stage.IN); q.k = 1.0; h.reparent(st.room.n.door_leaf); st.undo.append(func() -> void: if is_instance_valid(h): h.queue_free()); st.shake = 0.08; await st.wait(0.8)
	st.move(Vector3(0.10, 1.42, 1.08), Vector3(-0.12, 1.30, 1.95), 0.9); await _to(st, q, "t", 1.0, 0.8); st.sfx("tap"); await st.wait(0.25); _snd(st, "cloth", -2, 1.2); await _to(st, q, "d", 1.0, 0.6); st.mark("key"); await st.wait(0.35); var c := st.load_set("decorator"); var dt := c.node(Vector3(-0.055, 1.327, -2.222)); dt.rotation = Vector3(-0.2, 0.30, -0.07); c.box(Mats.flat(Color(0.80, 0.70, 0.46), 0.95), Vector3(0.172, 0.056, 0.001), Vector3.ZERO, Vector3.ZERO, dt); c.write("12.3.1931", Vector3(0, 0, 0.0014), 0.042, Color(0.06, 0.07, 0.20), 0, 1.0, dt, "h_quick")
	st.tw(0.6, func(k: float) -> void: a.position = Vector3(-0.35 * k, -0.4 * k, -0.35 * k), Stage.IN); st.move(Vector3(0.0, 1.56, 0.72), st.DOOR, 1.0); st.sfx("creak"); st.swing(1.95, 2.2); await st.wait(1.9); a.visible = false; st.mark("peak"); await st.move(Vector3(-0.02, 1.52, 2.60), Vector3(0.10, 1.50, 4.4), 1.9); await st.move(Vector3(-0.04, 1.47, 3.72), c.to_global(Vector3(-0.085, 1.435, -2.235)), 1.4); st.mark("resolve"); await st.wait(1.4)

## Somebody seven times your size comes in with a saucer in both hands, goes down on their heels and puts it before you, and is pleased.
## Everything in their own measure: S = the middle of the saucer, before their feet
func _saucer(c: Node3D, p: Person, sa: Node3D, home: Vector3, eye0: Vector3) -> void:
	var at := Vector3(0.50, 0, -7.75); var from_ := Vector3(1.9, 0, -16.2); var to_cam := eye0 - c.to_global(at); var yaw := atan2(to_cam.x, to_cam.z); var K := p.global_transform.basis.get_scale().x
	for h: String in ["l", "r"]: p.hand_to(h, Vector3.INF)
	p.crouch(false); p.sm.start("loco"); p.look_at_point(Vector3.INF); p.express("smile", 0.25); p.place(c.to_global(from_), 0.0); p.global_rotation = Vector3(0, yaw, 0); p.facing = yaw
	var end: Vector3 = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * K), c.to_global(at)).affine_inverse() * c.to_global(home); var q := {k = 0.0, w = 0.0, off = 0.0, in_hand = true}; var carry := Vector3(0.0, 1.02, 0.36); var spin := sa.global_rotation.y
	var put := func(_t: float, _d: float) -> void:
		var X := p.global_transform; var k: float = q.k; var ch: Vector3 = X.affine_inverse() * p.bone_at("spine_03"); carry = carry.lerp(Vector3(0.0, ch.y - 0.30, 0.36), 0.35); var S := carry.lerp(end, k) + Vector3(0, 0.05, 0.10) * sin(k * PI); if q.in_hand: sa.global_position = X * S
		for h: String in ["l", "r"]:
			var e := 1.0 if h == "l" else -1.0; var rim := S + Vector3(e * 0.098, 0.004, -0.030); var o: float = q.off; var B := X.basis.orthonormalized(); var knee: Vector3 = X.affine_inverse() * p.bone_at("calf_" + h) + Vector3(-e * 0.02, 0.085, 0.035)
			var v := rim.lerp(rim + Vector3(e * 0.09, 0.06, -0.06), clampf(o * 3.0, 0.0, 1.0)).lerp(knee, smoothstep(0.2, 1.0, o)); var f := Vector3(-e * 0.30, lerpf(-0.08, -0.16, k), 0.94).lerp(Vector3(-e * 0.45, -0.62, 0.64), o); var back := Vector3(e * 0.92, -0.34, 0.12).lerp(Vector3(e * 0.25, 0.80, 0.50), smoothstep(0.1, 0.8, o)); p.hand_to(h, X * v, B * f, B * back)
	st.every(put); p.curl("l", 0.42); p.curl("r", 0.42); p.step.connect(func(_w: Vector3) -> void: if q.in_hand and float(q.k) < 0.05: st.shake = maxf(st.shake, 0.55); st.snd.one("tap", -4, 0.42))
	p.walk_to(c.to_global(at), 0.80 * K, yaw); st.wash(Color.BLACK, 0.0, 0.8); st.move(eye0 + Vector3(0, 0.02, 0.05), c.to_global(Vector3(0.62, 3.6, -9.0)), 1.9); await st.wait(0.7); st.mark("reveal"); await st.wait(1.35)
	p.crouch(true); p.look_at_point(c.to_global(home)); st.move(eye0 + Vector3(-0.04, 0.10, 0.02), c.to_global(home + Vector3(0.1, 1.5, -1.4)), 2.2); await st.wait(0.25); await _to(st, q, "k", 1.0, 2.0)
	q.in_hand = false; sa.position = home; st.sfx("slam"); st.snd.one("smash", -16, 0.45); st.shake = 0.8; st.mark("key"); var ring := []
	for i in 16: var a := randf() * TAU; ring.append([c.ball(Mats.flat(Color(0.95, 0.92, 0.88), 0.12), 0.006 + 0.020 * pow(randf(), 2.0), home + Vector3(cos(a), 0.0, sin(a)) * 0.42 + Vector3(0, 0.25, 0)), Vector3(cos(a) * randf_range(0.2, 0.7), 0.5 + 0.9 * randf(), sin(a) * randf_range(0.2, 0.7))])
	st.every(func(_t: float, d: float) -> void: for r in ring: r[1].y -= 3.2 * d; r[0].position += r[1] * d; if r[0].position.y < 0.012: r[0].position.y = 0.012; r[1] = Vector3.ZERO; r[0].scale = Vector3(1.6, 0.35, 1.6))
	await st.wait(0.25); p.curl("l", 0.08); p.curl("r", 0.08); await st.wait(0.25); st.tw(0.5, func(_k: float) -> void: pass); _to(st, q, "off", 1.0, 1.3); await st.wait(0.45); p.look_at_point(st.you.cam.global_position); p.express("smile", 1.0); p.curl("l", 0.22); p.curl("r", 0.22); await st.wait(0.35)

## The way the cat goes. The milk is very good.
func throughflap() -> void:
	st.hide_hands = true; await st.move(Vector3(0.0, 0.26, 1.25), st.pos("cat_flap") + Vector3(0, -0.13, 0), 0.9); st.room.flap_open = 1.0; st.sfx("catflap"); await st.move(Vector3(0, 0.235, 1.80), Vector3(0, 0.235, 2.6), 0.6, Stage.IN); await st.wash(Color(0.02, 0.01, 0.01), 1.0, 0.12); var c := st.load_set("bluegiant"); c.out(c.glow, c.glow_e * 0.35, c.glow_at); st.fx("tint", Vector3(0.90, 0.88, 0.90)); st.room.n.door_leaf.visible = false; st.undo.append(func() -> void: st.room.n.door_leaf.visible = true)
	var p := _first(c); var sa: Node3D = c.find_child("saucer", false, false); var home := sa.position; var milk := ([sa] if sa is MeshInstance3D else []) + sa.find_children("*", "MeshInstance3D", true, false); var eye0 := Vector3(0.35, 0.46, 2.95); st.cut(eye0, Vector3(-0.35, 0.90, 9.0))
	if p == null: await st.wash(Color.BLACK, 0.0, 0.7); st.mark("reveal"); await st.wait(1.5); st.mark("key")
	else: await _saucer(c, p, sa, home, eye0)
	st.tw(1.6, func(k: float) -> void: st.fov = -15.0 * k); await st.move(Vector3(0.22, 0.60, 3.25), p.global_transform * Vector3(-0.02, 0.98, 0.10) if p else c.to_global(Vector3(0.80, 5.6, -9.2)), 1.3); await st.wait(1.0); st.mark("peak")
	var rr := 0.40; var y := 0.24; var mid := Vector3(-home.x, y, 2.10 - home.z); var pool: MeshInstance3D = milk[0]
	for m: MeshInstance3D in milk: if m.get_aabb().size.y < pool.get_aabb().size.y: pool = m # the milk is the flat one
	if milk: var bb := pool.global_transform * pool.get_aabb(); rr = bb.size.x * 0.5; y = bb.end.y; mid = bb.get_center()
	mid.y = y
	var see := SubViewport.new(); see.size = Vector2i(800, 450); see.msaa_3d = Chamber.msaa; see.render_target_update_mode = SubViewport.UPDATE_ALWAYS; st.D.add_child(see); var mc := Camera3D.new(); see.add_child(mc); mc.cull_mask = 1 << 13; mc.current = true; var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.75, 0.62, 0.60); e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(1.0, 0.86, 0.84); e.ambient_light_energy = 0.5; mc.environment = e; if p: p.layers(1 | Chamber.OWN | (1 << 13))
	var sh: Shader = load("res://shaders/scene_milk.gdshader"); var mm := ShaderMaterial.new(); mm.shader = sh; mm.set_shader_parameter("see", see.get_texture()); mm.set_shader_parameter("mid", mid); mm.set_shader_parameter("size", rr); pool.material_override = mm; var ls := c.find_children("*", "Light3D", true, false); var e0 := ls.map(func(l: Light3D) -> float: return l.light_energy); st.tw(1.6, func(k: float) -> void: for i in ls.size(): (ls[i] as Light3D).light_energy = float(e0[i]) * (1.0 - 0.62 * k); (ls[i] as Light3D).light_specular *= 1.0 - k)
	if p: p.look_at_point(mid)
	st.every(func(_t: float, _d: float) -> void: var g := st.you.cam.global_transform; mc.fov = st.you.cam.fov; var R := Basis.from_scale(Vector3(1, -1, 1)); mc.global_transform = Transform3D(Basis(R * g.basis.x, -(R * g.basis.y), R * g.basis.z), Vector3(g.origin.x, 2.0 * y - g.origin.y, g.origin.z)))
	var up := p.bone_at("head") if p else mid + Vector3(0, 5.4, 6.2); var im := Vector3(up.x, 2.0 * y - up.y - 0.35, up.z); var from := mid + (mid - im).normalized() * 1.05; st.tw(2.0, func(k: float) -> void: st.fov = lerpf(-15.0, -20.0, k))
	await st.move(from, mid + Vector3(0, 0, 0.03), 2.0); st.mark("resolve"); await st.wait(1.6)

## You look at it. It leans on that. In the end you are only a person with a nose.
func watchedpot() -> void:
	st.hide_hands = true; _drop(st); st.load_set("light"); st.cut(Vector3(0.0, 1.50, 0.85), Vector3(0, 1.32, 2.0)); var leaf: Node3D = st.room.n.door_leaf; var q := {a = 0.0, v = 0.34, w = 0.0, l = 0.0, o = 0.0}; leaf.set_meta("held", true); st.undo.append(func() -> void: leaf.remove_meta("held"); st.fx("vignette", 0.34))
	st.every(func(t: float, _d: float) -> void:
		var x := st.room.door_at(q.o); var foot := Vector3(0, 0, 1.94); var R := Basis(Vector3.RIGHT, -float(q.a) - 0.0012 * float(q.a) * 20.0 * sin(t * 37.0)); leaf.transform = Transform3D(R * x.basis, foot + R * (x.origin - foot)); st.fx("vignette", q.v); st.fx("warp", st.ui.get_fx("warp") if st.done else q.w); st.fx("lids", st.ui.get_fx("lids") if st.done else clampf(float(q.l) + 0.03 * float(q.w) * sin(t * 13.0), 0.0, 1.0)))
	var a0 := 0.0; var zoom := func(k: float) -> void: var d := 1.15 + 1.35 * k; st.cut(Vector3(0, 1.50 - 0.02 * k, 2.0 - d), Vector3(0, 1.32, 2.0)); st.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(33.0)) * 1.15 / d)) - 66.0
	_to(st, q, "a", 0.030, 3.0); _to(st, q, "v", 2.6, 4.5); st.tw(6.4, zoom, Stage.LIN); await st.wait(0.5); st.mark("reveal"); await st.wait(0.6); st.mark("key"); await st.wait(1.6); _to(st, q, "a", 0.058, 2.6); _to(st, q, "w", 0.55, 2.6); await st.wait(1.3); _to(st, q, "l", 0.22, 0.5); await st.wait(0.55); _to(st, q, "l", 0.0, 0.35); await st.wait(0.7)
	_to(st, q, "l", 0.35, 0.35); await st.wait(0.7); st.mark("peak"); await _to(st, q, "l", 0.0, 0.45, Stage.OUT); await st.wait(0.35); st.snd.one("bolt", 2, 0.8, Vector3(-0.5, 1.2, 1.9)); st.later(0.10, func() -> void: q.a = a0; q.o = 0.075; st.spot_k = 0.8; q.w = 0.1); await _to(st, q, "l", 0.80, 0.22, Stage.IN); st.sfx("creak"); st.mark("resolve"); await st.wait(1.3)
