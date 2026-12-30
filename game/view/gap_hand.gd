class_name GapHand
extends Node3D
## The hand that comes round the edge of a door that is open a little.
## Put this node on the free edge of the door: +z is into the room, the leaf lies towards -x (mirror = true: towards +x), its front face is at z = 0.
##   h.build(thickness of the leaf)   h.reach_through(k)   0 nothing, 0.35 fingertips, 1 to the middle of the forearm
##   h.search(dt)   every frame while it looks for something to hold   h.grip(point)   it has found it: world point on the edge
##   h.let_go()   h.along = how far up and down it searches

var arm: Arm
var along := 0.16
var thick := 0.045
var k := 0.0 ## how far through it is now
var found := 0.0 ## 0 searching, 1 holding on
var strain := 0.0 ## the tremor
var _want := 0.0
var _hold := false
var _y := 0.0
var _lie := 0.0 ## 0 in the air, 1 lying on the edge
var _to := 0.0
var _y0 := 0.0
var _go := 1.0
var _len := 1.0
var _wait := 0.4
var _t := 0.0
var _shut: PackedFloat32Array
var _feel := PackedFloat32Array([0, 0, 0, 0, 0])
var _tap := [0.0, 0.3, 0.7, 1.1, 1.6]
var rng := RandomNumberGenerator.new()
const FREE := [-4, 6, 0, 2, 8, -5, -4, 12, 8, -1, 0, 14, 9, 3, 2, 16, 10, 8, 4, 20, 12, 4]
const OVER := [6, -14, 0, 6, 12, -3, 10, 62, 22, 0, 12, 66, 24, 2, 14, 66, 24, 5, 16, 62, 22, 6]

## On the free edge of a real door leaf, at height y: finds its edge and its front by feeling for them, so any model of the door will do.
static func on_leaf(leaf: MeshInstance3D, y := 1.22) -> GapHand:
	var tm := leaf.mesh.generate_triangle_mesh(); var bb := leaf.mesh.get_aabb(); var x := bb.end.x; var at := tm.intersect_segment(Vector3(x - 0.05, y, bb.end.z + 0.1), Vector3(x - 0.05, y, bb.position.z)); var z: float = at.position.z if not at.is_empty() else bb.end.z
	at = tm.intersect_segment(Vector3(x + 0.1, y, z - 0.02), Vector3(0, y, z - 0.02)); if not at.is_empty(): x = at.position.x
	var h := GapHand.new(); leaf.add_child(h); h.position = Vector3(x, y, z); h.build(bb.size.z, false, tm); return h
func build(thick_ := 0.045, mirrored := false, leaf: TriangleMesh = null) -> GapHand:
	thick = minf(thick_, 0.05); rng.randomize(); arm = Arm.new(); add_child(arm); arm.build(true, "hand_long", "hand_pale"); if mirrored: scale.x = -1.0
	for mi: MeshInstance3D in arm.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	arm.skin.set_shader_parameter("blood", Color(0.62, 0.30, 0.26)); arm.skin.set_shader_parameter("damp", 0.35)
	var s := []
	if leaf: s = [[leaf, Transform3D(Basis(), position) * _over(0.0) * Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO)]]
	else: var box := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.4, 1.0, thick_); box.mesh = bm; box.position = Vector3(-0.2, 0, -thick_ * 0.5); add_child(box); s = arm.solids(box, _over(0.0)); remove_child(box); box.free()
	_shut = arm.grasp(s, _p(OVER, -18.0), _p(OVER, 40.0), [2, 3, 4, 5, 1], 24); _apply(); return self
static func _p(a: Array, more := 0.0) -> PackedFloat32Array:
	var p := PackedFloat32Array(); for v in a: p.append(float(v))
	if more != 0.0: for f in 4: p[6 + f * 4] += more * 0.5; p[7 + f * 4] += more * 0.8; p[8 + f * 4] += more * 0.5
	if more != 0.0: p[0] += more * 0.4; p[3] += more * 0.4
	return p
func _over(y: float) -> Transform3D: return Transform3D(Basis(Vector3.BACK, -0.12) * Hands.lay(Vector3.FORWARD, Vector3.UP, Vector3(-0.10, 0.10, 1), Vector3(1, 0.1, 0.1)), Vector3(0.034, y - 0.02, -thick - 0.052)) # palm against the edge, fingers past it
func _air(y: float) -> Transform3D: return Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, Vector3(-0.16, 0.05, 1), Vector3(0.75, 0.6, 0.1)), Vector3(0.045, y, 0.05))

func reach_through(k_: float) -> void: _want = clampf(k_, 0.0, 1.0)
func grip(point: Vector3) -> void: _hold = true; _y0 = _y; _to = to_local(point).y; _go = 0.0; _len = 0.55
func let_go() -> void: _hold = false; _wait = 0.8
## Feeling its way up and down the edge, one finger after another
func search(dt: float) -> void:
	if _hold: return
	_wait -= dt
	if _wait < 0.0 and _go >= 1.0: _y0 = _y; _to = clampf(_y + rng.randf_range(-1.0, 1.0) * along * 0.8, -along, along); _go = 0.0; _len = rng.randf_range(0.5, 1.3); _wait = _len + rng.randf_range(0.15, 0.9)
	for f in 5:
		_tap[f] -= dt
		if _tap[f] < 0.0: _tap[f] = rng.randf_range(0.22, 0.95)
		_feel[f] = lerpf(_feel[f], sin(clampf(_tap[f] / 0.22, 0.0, 1.0) * PI) * 1.0, 1.0 - exp(-dt * 16.0))
func _process(dt: float) -> void:
	if arm == null: return
	_lie = move_toward(_lie, maxf(smoothstep(0.25, 0.75, k) * 0.86, found) if _want > 0.0 or found > 0.3 else 0.0, dt * 1.6); _t += dt; k += clampf(_want - k, -dt * 1.4, dt * 0.55); found = move_toward(found, 1.0 if _hold and _go >= 0.7 else 0.0, dt * 3.2); strain = move_toward(strain, found, dt * 0.35)
	if _go < 1.0: _go = minf(1.0, _go + dt / _len); _y = lerpf(_y0, _to, Hands.ease_io(_go))
	_apply()
func _apply() -> void:
	visible = k > 0.004; var lying := smoothstep(0.0, 1.0, _lie)
	var back := Vector3(0.012, 0, -0.30 * (1.0 - smoothstep(0.0, 0.55, k))); var a := _air(_y); a.origin.z = lerpf(-0.24, 0.02, smoothstep(0.0, 0.6, k)); var w := a.interpolate_with(_over(_y), smoothstep(0.35, 1.0, lying)); w.origin += back * (1.0 - found)
	w.origin.x += 0.012 * (1.0 - found) * lying; var tr := strain * 0.0011; w.origin += Vector3(sin(_t * 61.0) * sin(_t * 7.1), sin(_t * 67.0) * sin(_t * 5.3), 0) * tr
	var p := Hands.mix_pose(_p(FREE), _shut, clampf(lying * 1.05, 0.0, 1.0)); var lift := (1.0 - found)
	for f in 4: var i := 5 + f * 4; var l := _feel[f + 1] * lift; p[i + 1] -= 26.0 * l; p[i + 2] -= 20.0 * l; p[i + 3] -= 6.0 * l; p[i + 2] += found * 5.0 + strain * sin(_t * (52.0 + 5.0 * f) + f) * 0.8; p[i] += sin(_t * 0.9 + f * 1.9) * 2.0 * lift
	p[0] -= 14.0 * _feel[0] * lift; p[4] += found * 8.0
	arm.put(w, Vector3(0.10, w.origin.y * 0.4 - 0.30, -0.58), Vector3(0.6, -0.7, 0)); arm.set_pose(p)

# ------------------------------------------------------------------ on its own
signal heard(what: String) ## "slide", "tap", "gone"
var _seen := 0.0
var _next := 25.0
## It comes when you are looking somewhere else, and goes when you have looked at it long enough to be sure.
func lurk(cam: Camera3D, dt: float) -> void:
	var d := (global_position - cam.global_position); var facing := d.normalized().dot(-cam.global_basis.z); _seen = _seen + dt if facing > 0.90 else maxf(0.0, _seen - dt * 0.5)
	if _want <= 0.0:
		_next -= dt if facing < 0.55 else 0.0
		if _next < 0.0: _next = rng.randf_range(4.0, 7.0); reach_through(1.0); heard.emit("slide")
		return
	search(dt); _next -= dt
	if not _hold and _next < 0.0: grip(to_global(Vector3(0, rng.randf_range(-0.05, 0.05), 0))); heard.emit("tap")
	if _seen > (1.5 if _hold else 2.2): let_go(); reach_through(0.0); _seen = 0.0; _next = rng.randf_range(60.0, 130.0); heard.emit("gone")
