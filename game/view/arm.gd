class_name Arm
extends Node3D
## One arm with a hand on it, posed by numbers. The model is a right arm; the left one is the same arm in a mirror.
## Hand space: the wrist is the origin, fingers to -z, back of the hand +y, the right thumb at -x.
## A pose is 22 angles in degrees, added to a relaxed open hand:
##   0..4 thumb: in towards the palm, across it, roll, middle joint, end joint
##   5..8 index finger: sideways, knuckle, middle joint, end joint   9..12 middle   13..16 ring   17..20 little   21 hollow of the palm

const N := 22
const PADS := {arm = [[0.0205, 0.0115, 0.0094], [0.0140, 0.0125, 0.0075], [0.0155, 0.0122, 0.0065], [0.0145, 0.0112, 0.0068], [0.0105, 0.0082, 0.0042]], hand_long = [[0.0190, 0.0108, 0.0088], [0.0130, 0.0110, 0.0068], [0.0140, 0.0105, 0.0060], [0.0130, 0.0098, 0.0062], [0.0098, 0.0068, 0.0040]]} ## flesh over each finger bone on the palm side
var PAD: Array = PADS.arm
var sk: Skeleton3D
var flip := false
var ix := {}
var rest: Array[Transform3D] = [] ## in hand space
var loc: Array[Transform3D] = []
var pose := PackedFloat32Array()
var skin: ShaderMaterial
var cloth: ShaderMaterial
var fold := 0.0
var _r0: Vector3 ## at rest: from the elbow to the wrist
var _u0: Vector3 ## and from the shoulder to the elbow
var _l1 := 0.0
var _l2 := 0.0
var _n0: Vector3

func build(left := false, model := "arm", look := "hand_skin") -> Arm:
	flip = left; PAD = PADS.get(model, PADS.arm); var root: Node3D = load("res://assets/models/%s.glb" % model).instantiate(); add_child(root); if left: root.scale = Vector3(-1, 1, 1)
	skin = Eye._mat("skin", {col_map = look + "_col", nrm_map = look + "_nrm", pore_map = "skin_nrm"}); cloth = Eye._mat("cloth", {col_map = "sleeve_col", nrm_map = "sleeve_nrm"})
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false): mi.material_override = {arm_skin = skin, arm_sleeve = cloth}.get(String(mi.name), Mats.flat(Color(0.62, 0.60, 0.54), 0.35)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = 1.0
	sk = root.find_children("*", "Skeleton3D", true, false)[0]; pose.resize(N)
	for i in sk.get_bone_count(): ix[sk.get_bone_name(i)] = i; rest.append(sk.get_bone_global_rest(i)); loc.append(sk.get_bone_rest(i))
	var s := rest[ix.upper].origin; var e := rest[ix.fore].origin; _u0 = (e - s).normalized(); _r0 = -e.normalized(); _l1 = e.distance_to(s); _l2 = e.length(); _n0 = _u0.cross(_r0).normalized(); return self

func layer(bits: int) -> void: for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false): Mats.relayer(mi, bits)

static func mirror(x: Transform3D) -> Transform3D: var m := Basis.from_scale(Vector3(-1, 1, 1)); return Transform3D(m * x.basis * m, m * x.origin)
static func rad(a: float) -> float: return deg_to_rad(a)
func _turn(f: int, j: int, p: PackedFloat32Array) -> Basis: ## finger 1..5, joint 1..3
	if f == 1:
		if j == 1: return Basis(Vector3.UP, rad(p[2])) * Basis(Vector3.BACK, rad(p[1])) * Basis(Vector3.RIGHT, rad(p[0]))
		return Basis(Vector3.RIGHT, rad(p[1 + j]))
	var k := 5 + (f - 2) * 4
	return (Basis(Vector3.BACK, rad(p[k])) * Basis(Vector3.RIGHT, rad(p[k + 1]))) if j == 1 else Basis(Vector3.RIGHT, rad(p[k + j]))
func _cup(f: int, p: PackedFloat32Array) -> Basis: return Basis(Vector3.RIGHT, rad(p[21] * [0.0, 0.0, 0.0, 0.25, 0.65, 1.0][f]))

## Where the bones of a finger are in hand space with these angles: [knuckle, middle, end, tip]
func finger(f: int, p: PackedFloat32Array) -> Array[Transform3D]:
	var g := rest[ix.wrist]
	if f > 1: g = rest[ix["meta%d" % f]]; g.basis = g.basis * _cup(f, p)
	var out: Array[Transform3D] = []
	for j in [1, 2, 3]: g = g * loc[ix["f%d%d" % [f, j]]]; g.basis = g.basis * _turn(f, j, p); out.append(g)
	out.append(g * loc[ix["f%d4" % f]]); return out
## The soft part of a fingertip, and the way it faces
func pad(f: int, p: PackedFloat32Array) -> Transform3D: var g := finger(f, p); var x: Transform3D = g[2]; x.origin = g[2].origin.lerp(g[3].origin, 0.62) + g[2].basis.z.normalized() * (PAD[f - 1][2] as float); return x

func set_pose(p: PackedFloat32Array) -> void:
	pose = p
	for f in range(1, 6):
		if f > 1: var m: int = ix["meta%d" % f]; sk.set_bone_pose_rotation(m, (loc[m].basis * _cup(f, p)).get_rotation_quaternion())
		for j in range(1, 4): var i: int = ix["f%d%d" % [f, j]]; sk.set_bone_pose_rotation(i, (loc[i].basis * _turn(f, j, p)).get_rotation_quaternion())

static func _frame(d: Vector3, n: Vector3) -> Basis: var t := n.cross(d).normalized(); return Basis(d, t, d.cross(t))
## Put the hand there. All in this node's space; `out` is where the elbow would like to go.
func put(wrist: Transform3D, shoulder: Vector3, out: Vector3) -> void:
	if flip: wrist = mirror(wrist); shoulder.x = -shoulder.x; out.x = -out.x
	var H := wrist.basis.orthonormalized(); var W := wrist.origin; var to := W - shoulder; var d := to.length(); var far := (_l1 + _l2) * 0.985
	if d > far: shoulder = W - to / d * far; d = far
	var a := to.normalized(); var c := clampf((_l1 * _l1 + d * d - _l2 * _l2) / (2.0 * _l1 * d), -1.0, 1.0); var o := (out - a * out.dot(a)).normalized(); var E := shoulder + a * (c * _l1) + o * (sqrt(maxf(0.0, 1.0 - c * c)) * _l1)
	var r := (W - E).normalized(); var u := (E - shoulder).normalized(); var n := u.cross(r); n = n.normalized() if n.length() > 0.02 else a.cross(o).normalized()
	var U := _frame(u, n) * _frame(_u0, _n0).inverse(); var F0 := _frame(r, n) * _frame(_r0, _n0).inverse(); var hr := H * _r0; var F1 := Basis(Quaternion(hr, r) if hr.dot(r) > -0.999 else Quaternion.IDENTITY) * H
	var q0 := F0.get_rotation_quaternion(); var q1 := F1.get_rotation_quaternion(); var g_up := Transform3D(U * rest[ix.upper].basis, shoulder);
	var g_u2 := Transform3D(U * rest[ix.upper2].basis, shoulder + U * (rest[ix.upper2].origin - rest[ix.upper].origin)); var B := Basis(q0.slerp(q1, 0.45)); var g_f := Transform3D(B * rest[ix.fore].basis, E); var g_f2 := Transform3D(Basis(q0.slerp(q1, 0.92)) * rest[ix.fore2].basis, E + B * (rest[ix.fore2].origin - rest[ix.fore].origin)); var g_w := Transform3D(H * rest[ix.wrist].basis, W)
	_put(ix.upper, g_up); _put(ix.upper2, g_up.affine_inverse() * g_u2); _put(ix.fore, g_u2.affine_inverse() * g_f); _put(ix.fore2, g_f.affine_inverse() * g_f2); _put(ix.wrist, g_f2.affine_inverse() * g_w)
	if ix.has("elbow"): _put(ix.elbow, g_u2.affine_inverse() * Transform3D(Basis(U.get_rotation_quaternion().slerp(B.get_rotation_quaternion(), 0.5)) * rest[ix.elbow].basis, E)) # half as far as the forearm
func _put(i: int, x: Transform3D) -> void: sk.set_bone_pose_position(i, x.origin); sk.set_bone_pose_rotation(i, x.basis.get_rotation_quaternion())

# ------------------------------------------------------------------ closing round something
## Everything solid under `o`, ready to be asked where it is. `wrist` = the hand in the same space as `o`'s parent (o.transform counts).
func solids(o: Node3D, wrist: Transform3D) -> Array:
	var out := []; var w := wrist
	for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false) + ([o] if o is MeshInstance3D else []):
		if mi.mesh == null or not mi.visible: continue
		var x := Transform3D(); var q: Node = mi
		while q != o.get_parent() and q is Node3D: x = (q as Node3D).transform * x; q = q.get_parent()
		var tm := _skin(mi.mesh)
		if tm: out.append([tm, BIG * x.affine_inverse() * w * (Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO) if flip else Transform3D())])
	return out
## A hundred times as large: the engine's test misses triangles as small as those of a mug. Made once for every mesh and kept with it.
const BIG := Transform3D(Vector3(100, 0, 0), Vector3(0, 100, 0), Vector3(0, 0, 100), Vector3.ZERO)
static func _skin(m: Mesh) -> TriangleMesh:
	if m.has_meta("grip"): return m.get_meta("grip")
	var f := m.get_faces(); if f.is_empty(): return null
	for k in f.size(): f[k] *= 100.0
	var t := TriangleMesh.new(); t.create_from_faces(f); m.set_meta("grip", t); return t
static func _hit(s: Array, a: Vector3, b: Vector3) -> bool:
	for t in s:
		if t[0] == null: # a round bar: [null, a point on it, its direction, its radius]
			var d: Vector3 = t[2]; var u := a - (t[1] as Vector3); var v := b - a; u -= d * u.dot(d); v -= d * v.dot(d); var k := clampf(-u.dot(v) / maxf(v.length_squared(), 1e-9), 0.0, 1.0)
			if (u + v * k).length() < (t[3] as float): return true
		elif not (t[0] as TriangleMesh).intersect_segment(t[1] * a, t[1] * b).is_empty(): return true
	return false
func _touch(f: int, p: PackedFloat32Array, s: Array, from: int) -> int: ## the outermost bone from `from` on that touches; -1: none
	var g := finger(f, p)
	for j in range(2, from - 1, -1):
		var a := g[j].origin; var b := g[j + 1].origin; var z: Vector3 = g[j].basis.z.normalized() * (PAD[f - 1][j] as float) * 0.94
		if _hit(s, a, b): return j
		for k in ([0.30, 0.62, 0.92] if j == 2 else [0.45, 0.85]): var m := a.lerp(b, k); if _hit(s, m - z * 0.6, m + z): return j
	return -1
const START := [0.0, 0.12, 0.22]
const SPAN := [0.72, 0.80, 0.78]
## Close from `open` towards `shut`; every joint stops when what lies beyond it touches.
func grasp(s: Array, open: PackedFloat32Array, shut: PackedFloat32Array, which := [2, 3, 4, 5, 1], steps := 18) -> PackedFloat32Array:
	var p := open.duplicate(); p[21] = shut[21]
	for f: int in which:
		var at: Array = [[0, 1, 2], [3], [4]] if f == 1 else [[5 + (f - 2) * 4, 6 + (f - 2) * 4], [7 + (f - 2) * 4], [8 + (f - 2) * 4]]; var fixed := 0; var i := 1.0
		while i <= steps and fixed < 3:
			var was := p.duplicate(); _step(p, at, open, shut, fixed, i / steps); var h := _touch(f, p, s, fixed)
			if h >= 0: # go back and creep up to it
				var lo := (i - 1.0) / steps; var hi := i / steps
				for n in 4:
					var mid := (lo + hi) * 0.5; _step(p, at, open, shut, fixed, mid)
					if _touch(f, p, s, fixed) >= 0: hi = mid
					else: lo = mid
				_step(p, at, open, shut, fixed, lo); fixed = h + 1
			i += 1.0
	return p
static func _step(p: PackedFloat32Array, at: Array, open: PackedFloat32Array, shut: PackedFloat32Array, fixed: int, k: float) -> void:
	for j in range(fixed, 3): for a: int in at[j]: p[a] = lerpf(open[a], shut[a], clampf((k - START[j]) / SPAN[j], 0.0, 1.0))
