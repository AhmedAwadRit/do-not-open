class_name Ink
extends RefCounted
## Everything the last four guards wrote, and a few things nobody admits to. See docs/production/UV_PUZZLE_SYSTEM.md.
## The lamp is a real light with a real shadow and the ink only answers to it (uv.gdshader). A piece counts as seen when it is there,
## in the beam, not behind anything, turned towards the lamp, read from the right side, and held in the light for a moment.
## Every piece is laid on what is really there (_lay): it goes over the edge of a paper, across two boards, round a rivet.
## One is laid on from where somebody sat (_cast), and is only a sentence from there.

const WRITING: Dictionary = preload("res://core/documents.gd").UV
const REACH := 2.4
const CONE := 0.955
const DWELL := 0.25
const KEEPS := ["ceiling", "steps", "own_hand"] ## ink that keeps glowing for a while when the lamp has gone
const SEAT := Vector3(0.12, 1.12, -0.57) ## the eyes of whoever sits in the chair where it stands at midnight
const ENERGY := 3.8 ## of the lamp, at 1.4 m; closer up it is turned down
const LAMP := Vector3(-0.2, -0.17, -0.45) ## where the lamp is held, seen from the eyes
## Parts that swing, hang, get carried off or cover something: never written across, unless the piece belongs to them.
const MOVES := ["door_leaf", "coat", "painting", "safe_door", "locker_door", "receiver", "phone_cord", "chair", "cat", "fish", "plantleaf", "bulb_flex", "lightswitch", "rug", "mat", "sign_half", "memo", "clock_h", "clock_m", "clock_s",
	"drawer1", "drawer2", "drawer3", "fuse_door", "tank_water", "letter_flap", "cat_flap", "wheel", "axe_glass", "door_key", "pn_shape", "pn_array", "pn_array_stay", "pn_colour", "pn_keys", "pn_year", "pn_lid", "pn_eye", "pn_reset", "pn_logger", "pn_line", "reset", "flap", "stars", "smoke", "camera", "lift_l", "lift_r", "vent"]
const CLEAR := ["glass", "water", "m_hit", "m_lens"]

var list := [] ## {id, node, held, kept, mat, angle, keeps}
var strength := 0.0
var all := 0.0
var light: SpotLight3D
var map := {}
var tex: Texture2D
var sh: Shader
var still := [] ## what stands still in the room
var solid := {} ## MeshInstance3D -> TriangleMesh

func build(room: Room, cam: Camera3D) -> void:
	map = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/uv.json")); sh = load("res://shaders/uv.gdshader"); tex = load("res://assets/tex/uv.png")
	for a in room.get_children(): if String(a.name).begins_with("A_"): still += _parts(a, MOVES)
	var G := Color(0.30, 1.0, 0.55); var Y := Color(0.93, 1.0, 0.25); var C := Color(0.25, 0.92, 1.0); var O := Color(1.0, 0.52, 0.18)
	var n := room.n; var up := Basis(Vector3.RIGHT, -PI / 2)
	var wall := func(side: String, along: float, y: float, tilt := 0.0) -> Transform3D:
		var yaw: float = {N = 0.0, S = PI, E = -PI / 2, W = PI / 2}[side]
		var at: Vector3 = {N = Vector3(along, y, -2), S = Vector3(along, y, 2), E = Vector3(2.2, y, along), W = Vector3(-2.2, y, along)}[side]
		return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt), at)
	var flat := func(at: Vector3, yaw := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, yaw) * up, at)
	var pad := func(u: float, v: float, w := 0.0) -> Transform3D: var d := Room.desk_at(u, v, w); return Transform3D(d.basis * up, d.origin)
	# ---- the four, and what they tell each other
	put("first", "first", Y, room, wall.call("S", 1.04, 0.66, 0.05)); put("second", "second", C, room, Transform3D(Basis(Vector3.UP, PI), Vector3(1.88, 1.30, 0.158)))
	var ch: AABB = room._aabb(n.chair_seat); put("third", "third", O, n.chair_seat, n.chair_seat.global_transform * Transform3D(Basis(), Vector3(0, ch.end.y - 0.19, ch.end.z)), 0.85)
	put("fourth", "fourth", G, room, flat.call(Vector3(n.hatch.position.x, 0.0, 0.85), 0.10), 0.8)
	put("phone", "phone", G, room, wall.call("E", -1.02, 1.06, -0.03)); put("safe", "safe", C, room, wall.call("E", -0.34, 0.98, 0.02)); put("hollow", "hollow", Y, room, wall.call("W", 0.05, 0.72))
	var mp: Vector3 = n.mirror.global_position; put("mirror", "mirror", Y, room, Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-2.2 + 0.05, mp.y, mp.z)), 0.8, false)
	put("vend", "vend", Y, room, Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(1.485, 1.44, 0.885)))
	put("door", "door", G, n.door_leaf, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.385, 1.93)), 0.76); put("door2", "door2", C, n.door_leaf, Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.03), Vector3(0, 0.60, 1.93)))
	for k in [7, 2, 5, 8]:
		var bb := room._aabb(n["key_%d" % k]); put("finger%d" % k, "keypad", G, room, Transform3D(pad.call(0, 0).basis, n["key_%d" % k].global_transform * Vector3(bb.get_center().x, bb.end.y + 0.0012, bb.get_center().z)), 0.45, false)
	put("keypad2", "keypad2", C, room, pad.call(0.243, -0.059), 0.34) # between the keys and the plate of the year; everything to the right of it is a cover
	put("ceiling", "ceiling", O, room, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(-0.52, 2.6, 0.64))); put("lift", "lift", O, room, wall.call("W", -1.02, 1.93, 0.02)); put("window", "window", G, room, Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -0.06), Vector3(1.60, 1.940, 1.90)), 0.70)
	put("paper", "paper", Y, room, wall.call("N", 1.06, 2.02, 0.03)); put("behind", "behind", C, room, wall.call("S", -1.33, 2.03, 0.04), 0.95)
	# one set of bare footprints, from the door to the lift. None going back.
	for i in 11:
		var t := i / 10.0; var p := Vector3(0.0, 0, 1.40).lerp(Vector3(-1.95, 0, 0.84), t); var way := Vector3(-1.95, 0, -0.56).normalized(); var yaw := atan2(-way.x, -way.z); var side := way.cross(Vector3.UP) * (0.075 if i % 2 else -0.075)
		put("steps", "steps", C, room, Transform3D(Basis(Vector3.UP, yaw + 0.08 * sin(i * 3.0)) * up * Basis().scaled(Vector3(1 if i % 2 else -1, 1, 1)), p + side))
	# ---- what has to be uncovered, warmed, crouched for or sat down for (Documents.UV)
	for c in [[1, -0.563, -0.207], [2, -0.347, -0.207], [3, -0.563, -0.323], [4, -0.347, -0.323]]: put("corner%d" % c[0], "corners", G, n.pn_logger, pad.call(c[1], c[2]))
	put("under_mat", "under_mat", C, room, flat.call(Vector3(-0.03, 0, 1.60), PI))
	var pm: Vector3 = n.painting.global_transform * room._aabb(n.painting).get_center(); put("founder_back", "founder_back", C, n.painting, Transform3D(Basis(Vector3.UP, PI / 2), Vector3(2.2, pm.y + 0.10, pm.z)), 1.0)
	put("locker_in", "locker_in", O, n.locker_door, Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-1.70, 1.36, 1.71)))
	var pic: Array = map.get("under_paper", [0, 0, 0, 0, 0, 0]) # the arrow stands upright and points at the thin place, the words stay level
	map.under_arrow = _crop(pic, 0.10, 0.12, 0.86, 0.29); map.under_words = _crop(pic, 0.03, 0.47, 0.94, 0.36)
	put("under_arrow", "under_paper", Y, room, Transform3D(Basis(Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT), Vector3(-2.2, 0.355, -0.03)), 0.52); put("under_words", "under_paper", Y, room, wall.call("W", -0.03, 0.185), 0.70)
	_cast(room, "from_chair", "from_chair", G, SEAT, Vector3(-sin(0.80), 0.72, -cos(0.80)).normalized(), 0.074) # over the top of the monitor, along the wall and into the corner
	put("skirting", "skirting", O, room, wall.call("E", -0.52, 0.046))
	put("drawer_side", "drawer_side", G, n.drawer3, n.drawer3.global_transform * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-0.185, 0.090, -0.20)), 1.35)
	put("array_lid", "array_lid", C, n.pn_array, n.pn_array.global_transform * Transform3D(Basis(Vector3.FORWARD, Vector3.RIGHT, Vector3.DOWN), Vector3(0.18, -0.011, 0)), 0.92)
	put("coat_peg", "coat_peg", O, room, wall.call("W", -1.375, 0.93, 0.04), 0.72)
	put("own_hand", "own_hand", Y, room, pad.call(-0.26, -0.375))
	put("under_axe", "under_axe", G, room, Transform3D(Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN), Vector3(-1.02, 0.985, 1.95)), 0.88); put("under_fuse", "under_fuse", C, room, Transform3D(Basis(Vector3.FORWARD, Vector3.RIGHT, Vector3.DOWN), Vector3(-2.14, 1.205, -0.67)))
	put("under_shelf", "under_shelf", Y, room, Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(-1.47, 1.075, -1.67)))
	solid.clear()
	light = SpotLight3D.new(); light.light_color = Color(0.46, 0.13, 1.0); light.spot_range = 5.0; light.spot_angle = 24.0; light.spot_angle_attenuation = 0.6; light.shadow_enabled = true; light.shadow_bias = 0.02; light.shadow_normal_bias = 0.6; light.shadow_blur = 1.4; light.spot_attenuation = 1.2; light.light_volumetric_fog_energy = 2.2; light.light_specular = 0.4; light.position = LAMP; cam.add_child(light)

## One piece of writing. at: its middle, in the room; +x along the line, +y up the letters, +z towards whoever reads it.
func put(piece: String, id: String, col: Color, parent: Node3D, at: Transform3D, scale := 1.0, lay := true) -> MeshInstance3D:
	if not map.has(piece): return null # not drawn yet
	var r: Array = map[piece]; var size := Vector2(r[4], r[5]) * scale; var mesh: Mesh = null
	if lay: mesh = _lay(at, size, still if parent is Room else _parts(parent, MOVES))
	if mesh == null: var q := QuadMesh.new(); q.size = size; mesh = q
	return _hang(piece, id, col, parent, at, mesh)

func _hang(piece: String, id: String, col: Color, parent: Node3D, at: Transform3D, mesh: Mesh) -> MeshInstance3D:
	var r: Array = map[piece]; var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("atlas", tex); m.set_shader_parameter("dense", r[2] * tex.get_width() / maxf(0.001, mesh.get_aabb().size.x)); m.set_shader_parameter("rect", Vector4(r[0], r[1], r[2], r[3])); m.set_shader_parameter("ink", col); m.set_shader_parameter("age", 0.25 + 0.4 * fposmod(hash(piece) * 0.137, 1.0)); m.render_priority = 2
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.name = "Ink_" + piece; parent.add_child(mi); mi.global_transform = at; mi.set_meta("piece", piece)
	list.append({id = id, node = mi, held = 0.0, kept = 0.0, mat = m, keeps = KEEPS.has(id), angle = float(WRITING.get(id, {}).get("angle", 180.0))})
	return mi

func _crop(r: Array, x: float, y: float, w: float, h: float) -> Array: return [r[0] + r[2] * x, r[1] + r[3] * y, r[2] * w, r[3] * h, r[4] * w, r[5] * h]

# ------------------------------------------------------------------ laying ink on things
func _parts(o: Node, without: Array) -> Array:
	var out := [o] if o is MeshInstance3D else []
	for c in o.get_children():
		var s := String(c.name)
		if not (s in without or s.begins_with("P_") or s.begins_with("Ink_")): out += _parts(c, without)
	return out

## The triangles of one part, without its glass.
func _tri(mi: MeshInstance3D) -> TriangleMesh:
	if solid.has(mi): return solid[mi]
	var faces := PackedVector3Array(); var clear := false
	for i in mi.mesh.get_surface_count(): var s := mi.mesh.surface_get_material(i); clear = clear or (s != null and s.resource_name in CLEAR)
	if not clear: faces = mi.mesh.get_faces()
	else:
		for i in mi.mesh.get_surface_count():
			var s := mi.mesh.surface_get_material(i)
			if s != null and s.resource_name in CLEAR: continue
			var a := mi.mesh.surface_get_arrays(i); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for k: int in a[Mesh.ARRAY_INDEX]: faces.append(v[k])
	var tm: TriangleMesh = null
	if faces.size(): tm = TriangleMesh.new(); tm.create_from_faces(faces)
	solid[mi] = tm; return tm

## How far along the ray the first of these parts lies, or -1.
func _far(on: Array, from: Vector3, dir: Vector3) -> float:
	var best := INF
	for mi: MeshInstance3D in on:
		var inv := mi.global_transform.affine_inverse(); var tm := _tri(mi)
		if tm == null: continue
		var h := tm.intersect_ray(inv * from, inv.basis * dir)
		if h: best = minf(best, from.distance_to(mi.global_transform * (h.position as Vector3)))
	return best if best < INF else -1.0

func _near(on: Array, box: AABB) -> Array: return on.filter(func(mi: MeshInstance3D) -> bool: return (mi.global_transform * mi.get_aabb()).intersects(box))

func _weave(P: PackedVector3Array, there: PackedByteArray, nx: int, ny: int, jump: float) -> ArrayMesh:
	var uv := PackedVector2Array(); var no := PackedVector3Array(); var ix := PackedInt32Array()
	for j in ny + 1: for i in nx + 1: uv.append(Vector2(float(i) / nx, float(j) / ny)); no.append(Vector3.BACK)
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i; var c := [a, a + 1, a + nx + 2, a + nx + 1]; var lo := INF; var hi := -INF; var ok := true
			for q: int in c: ok = ok and there[q] == 1; lo = minf(lo, P[q].z); hi = maxf(hi, P[q].z)
			if ok and hi - lo < jump: ix.append_array([c[0], c[1], c[2], c[0], c[2], c[3]])
	if ix.is_empty(): return null
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = no; A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m

## Straight on: every point goes back until it touches something, up to 10 cm in front of the place and 16 behind it.
func _lay(at: Transform3D, size: Vector2, on: Array) -> ArrayMesh:
	var z := at.basis.z.normalized(); var x := at.basis.x; var y := at.basis.y; var FRONT := 0.10
	var box := AABB(at.origin + z * FRONT, Vector3.ZERO)
	for sx in [-0.5, 0.5]: for sy in [-0.5, 0.5]: for sz in [FRONT, -0.16]: box = box.expand(at.origin + x * size.x * sx + y * size.y * sy + z * sz)
	on = _near(on, box)
	if on.is_empty(): return null
	var nx := clampi(ceili(size.x / 0.022), 2, 48); var ny := clampi(ceili(size.y / 0.022), 2, 24); var P := PackedVector3Array(); var there := PackedByteArray()
	for j in ny + 1:
		for i in nx + 1:
			var p := Vector2((float(i) / nx - 0.5) * size.x, (0.5 - float(j) / ny) * size.y); var d := _far(on, at.origin + x * p.x + y * p.y + z * FRONT, -z)
			there.append(1 if d >= 0.0 and d < FRONT + 0.16 else 0); P.append(Vector3(p.x, p.y, FRONT - d + 0.0010))
	return _weave(P, there, nx, ny, 0.035)

## From one pair of eyes: the line is held up in front of them, so many radians high, and falls on whatever is behind it.
func _cast(parent: Node3D, piece: String, id: String, col: Color, eye: Vector3, dir: Vector3, high: float) -> void:
	if not map.has(piece): return
	var r: Array = map[piece]; var size := Vector2(high * r[4] / r[5], high)
	var b := Basis.looking_at(dir, Vector3.UP); var box := AABB(eye + dir * 0.6, Vector3.ZERO)
	for sx in [-0.5, 0.5]: for sy in [-0.5, 0.5]: for l in [0.6, 3.0]: box = box.expand(eye + (dir + b.x * size.x * sx + b.y * size.y * sy) * l)
	var on := _near(still, box); var mid := _far(on, eye, dir); if mid < 0.0: return
	var at := Transform3D(b, eye + dir * mid); var inv := at.affine_inverse(); var nx := 64; var ny := 8; var P := PackedVector3Array(); var there := PackedByteArray()
	for j in ny + 1:
		for i in nx + 1:
			var d := (dir + b.x * (float(i) / nx - 0.5) * size.x + b.y * (0.5 - float(j) / ny) * size.y).normalized(); var l := _far(on, eye, d)
			there.append(1 if l > 0.0 else 0); P.append(inv * (eye + d * (l - 0.002)))
	var mesh := _weave(P, there, nx, ny, 0.30)
	if mesh: _hang(piece, id, col, parent, at, mesh)

# ------------------------------------------------------------------ the lamp
## aim: where you look. The lamp is held beside you and meets it there.
func update(g: GameRules, dt: float, cam: Camera3D, on: bool, aim: Vector3) -> void:
	strength += ((1.0 if on else 0.0) - strength) * (1.0 - exp(-dt * 14.0))
	light.visible = strength > 0.01
	var space := cam.get_world_3d().direct_space_state
	if light.visible:
		# close to something, very small or shut in a locker, the lamp is held closer too: never through what you are looking at
		var tight: bool = g.state.hiding or g.state.small; var k := 0.10 if tight else 1.0; var at := cam.global_position; var far := 0.32 if tight else 2.4
		if k == 1.0: var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at - cam.global_basis.z * 1.2, Room.L_WORLD)); if h: k = clampf(at.distance_to(h.position) * 1.1, 0.10, 1.0)
		light.position = LAMP * k
		# the beam meets the middle of what you look at, and pale steel close by does not burn out: then only the ink would be lost
		if not tight: var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + aim * 2.4, Room.L_WORLD)); if h: far = maxf(0.2, at.distance_to(h.position))
		if not tight: # a lid or a picture that stands open in front of the wall
			var q := PhysicsRayQueryParameters3D.create(at, at + aim * far, Room.L_SPOT); q.collide_with_areas = true; q.collide_with_bodies = false; var h := space.intersect_ray(q)
			if h and h.collider.get_meta("spot") in ["painting", "pn_array"]: far = maxf(0.2, at.distance_to(h.position))
		if not tight: # an edge can stand out further than what is solid of it: the beam meets the writing you look at
			for e: Dictionary in list:
				var d: float = (e.node.global_position - at).dot(aim)
				if d > 0.3 and d < far - 0.04 and e.node.is_visible_in_tree() and e.node.global_basis.z.dot(aim) < 0.0 and (at + aim * d).distance_to(e.node.global_position) < 0.05: far = d
		var to := at + aim * far; light.look_at(to); light.light_energy = ENERGY * strength * clampf(light.global_position.distance_to(to) / 1.4, 0.05, 1.0); aim = (to - light.global_position).normalized()
	var from := light.global_position
	RenderingServer.global_shader_parameter_set("violet_at", Vector4(from.x, from.y, from.z, strength)); RenderingServer.global_shader_parameter_set("violet_dir", Vector4(aim.x, aim.y, aim.z, all))
	for e: Dictionary in list:
		var node: Node3D = e.node; node.visible = g.uv_shown(e.id) and (e.id != "fourth" or g.state.rug)
		var lit := on and node.is_visible_in_tree() and _lands(node, from, aim, space)
		if e.keeps:
			e.kept = minf(1.0, e.kept + dt * 0.7) if lit else maxf(0.0, e.kept - dt * (0.05 + 0.25 * e.kept))
			e.mat.set_shader_parameter("glow", 0.5 * e.kept * e.kept)
		e.held = e.held + dt if lit and _read(e, cam) else 0.0
		if e.held > DWELL: g.uv_seen(e.id)

## Does the beam reach it? In reach, in the cone, on the side it was written on, with nothing solid in between.
func _lands(node: Node3D, from: Vector3, aim: Vector3, space: PhysicsDirectSpaceState3D) -> bool:
	var at := node.global_position; var to := at - from; var l := to.length()
	if l > REACH or to.dot(aim) < CONE * l or node.global_basis.z.normalized().dot(to) > -0.08 * l: return false
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, at, Room.L_WORLD))
	return hit.is_empty() or hit.position.distance_to(at) < 0.16

func _read(e: Dictionary, cam: Camera3D) -> bool:
	if not cam.is_position_in_frustum(e.node.global_position): return false
	return e.angle >= 179.0 or rad_to_deg(e.node.global_basis.z.angle_to(cam.global_position - e.node.global_position)) <= e.angle
