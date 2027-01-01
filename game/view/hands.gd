class_name Hands
extends Node3D
## Your two hands, seen from your own eyes. The right one has the torch in it. The left one shows what you hold, goes to what you use, presses it and comes back.
##   build(room, player)   update(dt, t, speed)   hold(id, node)
##   use(kind, target, normal)   kind: press thumb dial key lever flat knock drawer pick inspect flinch; target and normal in the world
## Everything here is in the space of the player's rig, which moves with the camera.

const POSE := {
	rest = [8, 8, 0, 10, 15, 2, 14, 20, 8, 0, 20, 24, 10, 0, 24, 26, 12, -2, 26, 26, 12, 6],
	flat = [-6, 14, 0, -6, 0, -4, -16, -10, -4, 0, -16, -10, -4, 3, -15, -10, -4, 8, -13, -10, -4, 0],
	open = [-8, 4, 0, -4, 4, -2, -6, 2, 0, 0, -4, 4, 0, 2, -2, 6, 0, 4, 0, 8, 2, 4],
	fist = [34, 16, 0, 30, 46, 2, 66, 84, 42, 0, 70, 88, 44, -2, 72, 88, 44, -4, 74, 84, 44, 10],
	point = [30, 4, 0, 34, 40, 3, -8, 2, 2, 0, 58, 84, 40, -2, 66, 86, 42, -4, 70, 82, 42, 8],
	thumb = [4, 20, 0, -4, 8, 2, 50, 72, 36, 0, 58, 78, 40, -2, 62, 80, 40, -4, 66, 78, 40, 8],
	pinch = [20, -8, 0, 14, 16, 4, 36, 34, 14, 0, 40, 36, 16, -2, 42, 38, 16, -4, 42, 40, 18, 10],
	key = [26, 14, 0, 10, 20, 2, 46, 66, 30, 0, 56, 72, 34, -2, 62, 74, 36, -4, 66, 72, 36, 8],
	claw = [14, -12, 0, 18, 22, -4, 24, 36, 20, 0, 26, 38, 20, 4, 28, 38, 20, 8, 30, 38, 20, 14],
	wide = [-4, -16, 0, 0, 4, -4, 4, 14, 6, 0, 6, 14, 6, 4, 8, 14, 6, 8, 10, 14, 6, 6],
	hook = [6, 10, 0, 10, 20, 2, 40, 70, 34, 0, 42, 72, 34, -2, 44, 72, 34, -4, 46, 70, 34, 6]}
## kind = [shape, what touches (finger; 0 = the palm, 6 = the knuckles), how the hand lies: roll about its own length, how much it comes in along the wall's normal, movement after touching, time]
const USE := {
	press = ["point", 2, 0.35, 0.55, "push", 0.30], thumb = ["thumb", 1, 0.9, 0.35, "push", 0.32], dial = ["claw", 3, 0.2, 0.75, "turn", 0.42], key = ["key", 1, 1.35, 0.6, "turn", 0.44], lever = ["hook", 3, 0.1, 0.45, "down", 0.44],
	flat = ["flat", 0, 0.0, 0.25, "push", 0.34], knock = ["fist", 6, 0.6, 0.7, "tap", 0.46], drawer = ["hook", 3, -2.6, 0.5, "pull", 0.46], pick = ["pinch", 2, 0.25, 0.4, "take", 0.34], inspect = ["", 0, 0, 0, "", 1.6], flinch = ["", 0, 0, 0, "", 0.55]}

## How each thing sits in the left hand, in the rig's space from `left`: where it is, how it is turned, how big it looks
const MUG := [Vector3(0, -0.03, -0.02), Vector3(0.35, 0.5, 0), 1.25]
const CARD := [Vector3.ZERO, Vector3(1.1, 0.2, 0), 1.3]
const PAPER := [Vector3(0, -0.02, -0.02), Vector3(1.1, 0.15, 0), 1.0]
## [where, how it is turned (angles, or two of its own directions and where they go), how big, and - if given - the point of it that lies at "where"]
const LAMP := [Vector3(0.015, -0.015, -0.02), [Vector3.BACK, Vector3.UP, Vector3(0.20, 0.05, -1), Vector3(0.12, 1, 0)], 1.05]
const GRIP := {mug = MUG, mug_tea = MUG, mug_water = MUG, mug_fish = MUG, cola = MUG, smallcan = MUG, duck = [Vector3(0, -0.03, -0.02), Vector3(0.30, 1.0, 0), 1.15], resign = PAPER, resign_signed = PAPER, torch = LAMP, torch_dead = LAMP,
	coin = [Vector3(0.03, 0.01, 0.0), Vector3(1.05, 0.25, -0.2), 1.5], tape = [Vector3(0.03, 0.0, -0.01), Vector3(1.05, 0.20, 0.08), 1.2], keycard = [Vector3.ZERO, Vector3(1.1, 0.2, 0), 1.3], redcard = [Vector3.ZERO, Vector3(1.1, 0.2, 0), 1.3], pc_cal = CARD, pc_power = CARD, pc_signal = CARD, pc_archive = CARD, pc_net = CARD, pc_over = CARD, handbookc = [Vector3(0, -0.04, -0.03), Vector3(1.0, 0.15, 0), 0.9],
	brasskey = [Vector3(0.02, 0.0, 0.0), [Vector3.FORWARD, Vector3.UP, Vector3(0.35, 0.80, -0.45), Vector3(0.15, 0.4, 0.9)], 1.45, Vector3(0, 0, 0.010)], ironkey = [Vector3(0.02, -0.01, 0.0), [Vector3.FORWARD, Vector3.UP, Vector3(0.35, 0.80, -0.45), Vector3(0.15, 0.4, 0.9)], 1.1, Vector3(0, 0.007, 0.036)], matkey = [Vector3(0.02, -0.01, 0.0), [Vector3.FORWARD, Vector3.UP, Vector3(0.35, 0.80, -0.45), Vector3(0.15, 0.4, 0.9)], 1.25, Vector3(0, 0.003, 0.014)],
	battery = [Vector3(0.03, 0.0, 0.0), [Vector3.UP, Vector3.BACK, Vector3(0.25, 0.93, -0.25), Vector3(0.1, 0.25, 0.95)], 1.5, Vector3(0, 0.014, 0)], pen = [Vector3(0.03, 0.0, 0.0), [Vector3.UP, Vector3.BACK, Vector3(-0.10, 0.86, 0.45), Vector3(0.2, 0, 1)], 1.3, Vector3(0, 0.018, 0)],
	screwdriver = [Vector3(0.01, -0.03, 0.01), [Vector3.UP, Vector3.BACK, Vector3(0.26, 0.42, -0.86), Vector3(0, 1, 0.4)], 1.2, Vector3(0, 0.046, 0)], axe = [Vector3(-0.02, -0.05, 0.03), [Vector3.UP, Vector3.BACK, Vector3(0.12, 0.50, -0.86), Vector3(0.55, -0.80, -0.3)], 1.0, Vector3(0, 0.03, 0)],
	extinguisher = [Vector3(0.05, -0.01, -0.06), [Vector3.UP, Vector3.FORWARD, Vector3(0.10, 1, 0.04), Vector3(0.75, 0, -0.66)], 0.9, Vector3(0, 0.434, 0.060)], pizza = [Vector3(0.115, -0.05, -0.14), Vector3(0.42, 0.22, -0.06), 0.8], cat = [Vector3(0.03, -0.24, -0.1), Vector3(0, 0.9, 0), 1.0], signhalf = [Vector3(0.02, -0.06, -0.1), Vector3(0.1, 0.3, 0.05), 0.6]}
## Bars, in the thing's own space: [a point on the bar, the way the thumb points along it, where the back of the hand looks (rig), slant across the palm, thickness, 1: the thumb lies along the top of it]
const BARS := {torch = [Vector3(0, 0, -0.008), Vector3.BACK, Vector3(-0.80, -0.58, 0.15), 0.50, 0.0275, 1], torch_dead = [Vector3(0, 0, -0.008), Vector3.BACK, Vector3(-0.80, -0.58, 0.15), 0.50, 0.0275, 1],
	screwdriver = [Vector3(0, 0.046, 0), Vector3.UP, Vector3(-0.72, -0.68, 0.10), 0.60, 0.0130, 1], axe = [Vector3(0, 0.03, 0), Vector3.UP, Vector3(-0.80, -0.55, 0.15), 0.45, 0.0150, 0], extinguisher = [Vector3(0, 0.434, 0.060), Vector3.FORWARD, Vector3(-0.62, 0.42, 0.66), 0.35, 0.0170, 0]}
const ELSE := [Vector3(0.02, 0.015, 0.0), Vector3(0.75, 0.6, 0), 1.35]
const HOME := Vector3(-0.20, -0.20, -0.40)

var room: Room
var you: Node3D
var right: Arm
var hand: Arm ## the left one
var left := Node3D.new() ## what is held hangs here
var id := ""
var kind := "" ## what the left hand is doing
var target := Vector3.ZERO
var normal := Vector3.UP
var _t := 0.0
var _show := 0.0 ## the empty left hand: 0 out of the picture
var _grips := {}
var _r_pose := PackedFloat32Array()
var _r_grip := Transform3D()
var _l_grip := Transform3D()
var _l_pose := PackedFloat32Array()
var _l_now := Transform3D()
var _hurt := 0.0
var busy := false
var cost := 0.0 ## ms the last new grip took to work out
var touched := func(_k): pass ## called at the moment of contact

static func shape(n: String) -> PackedFloat32Array:
	var p := PackedFloat32Array(); for v in POSE[n]: p.append(float(v))
	return p
static func mix_pose(a: PackedFloat32Array, b: PackedFloat32Array, k: float) -> PackedFloat32Array:
	var p := a.duplicate(); for i in p.size(): p[i] = lerpf(a[i], b[i], k)
	return p
static func ease_io(k: float) -> float: k = clampf(k, 0.0, 1.0); return k * k * k * (k * (k * 6.0 - 15.0) + 10.0)
static func ease_out(k: float) -> float: k = clampf(k, 0.0, 1.0); return 1.0 - pow(1.0 - k, 3.0)
## A basis that lays direction a0 on a and b0 as near to b as it will go
static func lay(a0: Vector3, b0: Vector3, a: Vector3, b: Vector3) -> Basis: return Arm._frame(a.normalized(), _off(b, a)) * Arm._frame(a0.normalized(), _off(b0, a0)).inverse()
static func _off(b: Vector3, a: Vector3) -> Vector3:
	a = a.normalized(); var o := b - a * b.dot(a); if o.length() < 0.001: o = (Vector3.UP if absf(a.y) < 0.9 else Vector3.RIGHT); o -= a * o.dot(a)
	return o.normalized()

func build(room_: Room, player: Node3D) -> Hands:
	room = room_; you = player; right = Arm.new(); add_child(right); right.build(false); hand = Arm.new(); add_child(hand); hand.build(true); add_child(left); left.position = HOME
	for a: Arm in [right, hand]: a.layer(Player.HANDS | Player.IN_HAND)
	_r_pose = shape("rest"); _l_pose = shape("rest"); _l_now = Transform3D(Basis(), HOME + Vector3(0, -0.3, 0.1)); return self

# ------------------------------------------------------------------ taking hold
## A round bar through the hand: q = a point on it, along = its direction on the thumb's side, back = where the back of the hand looks, r = its thickness (radius)
func bar(a: Arm, q: Vector3, along: Vector3, back: Vector3, r: float, slant := 0.6) -> Transform3D:
	if a.flip: q.x = -q.x; along.x = -along.x; back.x = -back.x
	var d := Vector3(-cos(slant), -0.10, -sin(slant)).normalized(); var b := lay(d, Vector3.UP, along, back); var w := Transform3D(b, q - b * Vector3(0.004, -0.026 - r, -0.074)); return Arm.mirror(w) if a.flip else w
## Between the thumb and the fingers: q = the place, n = the side the thumb is on, into = the way the fingers point
func pinch(a: Arm, q: Vector3, n: Vector3, into: Vector3, p: PackedFloat32Array, gap := 0.0) -> Transform3D:
	if a.flip: q.x = -q.x; n.x = -n.x; into.x = -into.x
	var t := a.pad(1, p); var i := a.pad(2, p); var m := a.pad(3, p); var f := i.origin.lerp(m.origin, 0.5); var b := lay(t.origin - f, Vector3(0.15, -0.2, -1), n, into); var w := Transform3D(b, q + n.normalized() * gap - b * t.origin.lerp(f, 0.5)); return Arm.mirror(w) if a.flip else w

## The box of a thing in the space of its parent: [centre, x, y, z] with the axes as long as half its sides
static func box(o: Node3D) -> Array:
	var bb := AABB(); var first := true
	for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D(); var q: Node = mi
		while q != o and q is Node3D: x = (q as Node3D).transform * x; q = q.get_parent()
		if mi.visible and mi.mesh: var b := x * mi.get_aabb(); bb = b if first else bb.merge(b); first = false
	var h := bb.size * 0.5; return [o.transform * bb.get_center(), o.basis * Vector3(h.x, 0, 0), o.basis * Vector3(0, h.y, 0), o.basis * Vector3(0, 0, h.z)]

## How to hold each kind of thing. sheet: at an edge   small: between the pads   round: fingers about it   pen: to write with   hug: the flat of the hand against it   and BARS
const AS := {pizza = "tray", cat = "hug", pen = "pen", battery = "small", mug = "round", mug_tea = "round", mug_water = "round", mug_fish = "round", cola = "round", smallcan = "round", duck = "round", fishfood = "round", crisps = "sheet", sandwich = "sheet", signhalf = "sheet", handbookc = "sheet", tape = "sheet"}
func grip_of(i: String, o: Node3D) -> Array:
	var b := box(o); var c: Vector3 = b[0]; var ax: Array = [b[1], b[2], b[3]]; ax.sort_custom(func(u: Vector3, v: Vector3): return u.length() < v.length()); var thin: Vector3 = ax[0]; var mid: Vector3 = ax[1]; var long: Vector3 = ax[2]
	if BARS.has(i): var r: Array = BARS[i]; var x := o.transform; var k := x.basis.get_scale().x; return fist(hand, x * (r[0] as Vector3), (x.basis * (r[1] as Vector3)).normalized(), r[2], (r[4] as float) * k, r[3], Vector3(0.25, 1, 0) if r[5] == 1 else Vector3.ZERO)
	var how: String = AS.get(i, "sheet" if thin.length() < 0.2 * mid.length() and mid.length() > 0.025 else ("small" if long.length() < 0.06 or thin.length() < 0.012 else "round")); var eye := (-(c + HOME)).normalized() # towards your eyes
	var w: Transform3D; var p: PackedFloat32Array
	match how:
		"sheet", "small":
			var n := thin.normalized(); if n.dot(eye) < 0.0: n = -n
			var from := Vector3(-0.75, -0.62, 0.22); var into := -_off(from, n); var q := c
			if how == "sheet": # the point of its rim that is nearest to where the hand comes from
				var best := -1e9
				for k in 32:
					var u := cos(k * TAU / 32.0) * 1.42; var v := sin(k * TAU / 32.0) * 1.42; var x: Vector3 = mid * clampf(u, -1.0, 1.0) + long * clampf(v, -1.0, 1.0); var s := x.normalized().dot(-into) - 0.35 * (x.length() / long.length())
					if s > best: best = s; q = c + x + into * minf(0.026, mid.length() * 0.8)
			elif (GRIP.get(i, ELSE) as Array).size() > 3: q = GRIP[i][0]
			else: q = c - into * minf(0.35 * mid.length(), 0.01)
			var shut := shape("pinch"); var open := mix_pose(shut, shape("wide"), 0.75); shut[0] += 14; shut[3] += 16; shut[4] += 14
			for k in [6, 10, 14, 18]: shut[k] += 26; shut[k + 1] += 26; shut[k + 2] += 10
			w = pinch(hand, q, n, into, shape("pinch")); p = hand.grasp(hand.solids(o, w), open, shut)
		"round":
			var up := (b[2] as Vector3).normalized(); if up.y < 0.0: up = -up
			var r := ((b[1] as Vector3).length() + (b[3] as Vector3).length()) * 0.5; if i.begins_with("mug"): r = minf((b[1] as Vector3).length(), (b[3] as Vector3).length()); c = _body(o, c)
			w = bar(hand, c - up * (b[2] as Vector3).length() * 0.12, up, Vector3(-0.80, -0.05, 0.60), r, 0.30); p = hand.grasp(hand.solids(o, w), shape("wide"), shape("fist"))
		"tray": # the fingers flat under it, the thumb on top of its edge
			var up := thin.normalized(); if up.y < 0.0: up = -up
			var side := long.normalized() if absf(long.normalized().x) > absf(mid.normalized().x) else mid.normalized(); if side.x < 0.0: side = -side
			var thick := thin.length() * 2.0; var q := c - side * long.length() - up * thin.length() + (long if side == mid.normalized() else mid).normalized() * 0.035; var h := lay(Vector3.FORWARD, Vector3.UP, Vector3(-side.x, side.y, side.z) + Vector3(0, 0, -0.45), Vector3(up.x, -up.y, -up.z)); w = Arm.mirror(Transform3D(h, Vector3(-q.x, q.y, q.z) - h * Vector3(-0.01, -0.014, -0.078)))
			p = shape("flat"); p = thumb_to(hand, p, Vector3(-0.048, -0.016 - thick, -0.108), Vector3.UP)
		"pen": # it leans back into the fork of the thumb
			var q: Vector3 = GRIP[i][0]; var up := (o.basis * Vector3.UP).normalized(); p = shape("pinch"); var h := lay(Vector3(-0.22, 0.85, 0.46), Vector3(0, 0, -1), Vector3(-up.x, up.y, up.z), Vector3(-0.62, -0.10, -0.75)); var t := hand.pad(1, p).origin.lerp(hand.pad(2, p).origin.lerp(hand.pad(3, p).origin, 0.4), 0.5)
			w = Arm.mirror(Transform3D(h, Vector3(-q.x, q.y, q.z) - h * t)); var shut := p.duplicate(); var open := mix_pose(p, shape("wide"), 0.6); shut[0] += 12; shut[3] += 14; shut[4] += 12
			for k in [6, 10, 14, 18]: shut[k] += 22; shut[k + 1] += 26; shut[k + 2] += 10
			p = hand.grasp(hand.solids(o, w), open, shut)
		_: # hug: the palm against its side, the fingers going round
			var n := Vector3(-0.74, -0.10, 0.66).normalized(); var m := c + Vector3(0.0, 0.0, 0.02); var q := surface(o, m + n * 0.4, m); var h := lay(Vector3.FORWARD, Vector3.UP, Vector3(-0.55, 0.50, -0.67), Vector3(-n.x, n.y, n.z)); w = Arm.mirror(Transform3D(h, Vector3(-q.x, q.y, q.z) - h * Vector3(0, -0.032, -0.085)))
			p = hand.grasp(hand.solids(o, w), shape("open"), shape("claw"))
	return [w, p]
## Where a line from `a` to `b` first meets the thing
static func surface(o: Node3D, a: Vector3, b: Vector3) -> Vector3:
	var best := b
	for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D(); var q: Node = mi
		while q != o.get_parent() and q is Node3D: x = (q as Node3D).transform * x; q = q.get_parent()
		var tm := Arm._skin(mi.mesh) if mi.mesh and mi.visible else null; if tm == null: continue
		var to := Arm.BIG * x.affine_inverse(); var hit := tm.intersect_segment(to * a, to * b)
		if not hit.is_empty(): var p: Vector3 = to.affine_inverse() * (hit.position as Vector3); best = p if p.distance_to(a) < best.distance_to(a) else best
	return best
## The hand closed round a bar: [wrist, pose]. top = the side of the bar the thumb lies on, stretched along it; none: it closes over the fingers
func fist(a: Arm, q: Vector3, along: Vector3, back: Vector3, r: float, slant: float, top := Vector3.ZERO, reach := 0.055) -> Array:
	var w := bar(a, q, along, back, r, slant); var d := Vector3(-cos(slant), -0.10, -sin(slant)).normalized(); var c := Vector3(0.004, -0.026 - r, -0.074); var p := a.grasp(tube(c, d, r), shape("wide"), shape("fist"))
	if top != Vector3.ZERO: var b := (Arm.mirror(w) if a.flip else w).basis; var u := _off(b.inverse() * (Vector3(-top.x, top.y, top.z) if a.flip else top), d); p = thumb_to(a, p, c + d * reach + u * r, -u)
	return [w, p]
static func tube(c: Vector3, d: Vector3, r: float) -> Array: return [[null, c, d.normalized(), r]]
## Bends the thumb until its pad lies at `at`, looking along `face` (hand space)
static func thumb_to(a: Arm, p0: PackedFloat32Array, at: Vector3, face: Vector3) -> PackedFloat32Array:
	const LO := [-10.0, -34.0, -25.0, 0.0, 0.0]; const HI := [62.0, 46.0, 25.0, 58.0, 48.0]; const MID := [20.0, 5.0, 0.0, 14.0, 12.0]
	var p := p0.duplicate(); for k in 5: p[k] = MID[k]
	var price := func(v: PackedFloat32Array) -> float:
		var t := a.pad(1, v); var e := t.origin.distance_squared_to(at) / 0.000009 + (1.0 - t.basis.z.normalized().dot(face)) * 1.2
		for k in 5: e += pow((v[k] - MID[k]) / (HI[k] - LO[k]), 2.0) * 0.8
		return e
	var best: float = price.call(p); var step := 16.0
	while step > 0.6:
		var better := false
		for k in 5:
			for s: float in [step, -step]:
				var v := p.duplicate(); v[k] = clampf(v[k] + s, LO[k], HI[k]); var e: float = price.call(v)
				if e < best: best = e; p = v; better = true
		if not better: step *= 0.5
	return p
## The middle of a mug without its handle
static func _body(o: Node3D, c: Vector3) -> Vector3: return (o.transform * Vector3(0, (o.transform.affine_inverse() * c).y, 0))

static func lie(i: String) -> Transform3D:
	var g: Array = GRIP.get(i, ELSE); var b := (lay(g[1][0], g[1][1], g[1][2], g[1][3]) if g[1] is Array else Basis.from_euler(g[1])).scaled(Vector3.ONE * (g[2] as float)); return Transform3D(b, (g[0] as Vector3) - (b * (g[3] as Vector3) if g.size() > 3 else Vector3.ZERO))
func hold(i: String, o: Node3D) -> void:
	id = i; for c in left.get_children(): c.queue_free()
	if o == null: return
	left.add_child(o); o.transform = lie(i)
	for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; Mats.relayer(mi, Player.HANDS | Player.IN_HAND)
	if not _grips.has(i): var t0 := Time.get_ticks_usec(); _grips[i] = grip_of(i, o); cost = (Time.get_ticks_usec() - t0) / 1000.0
	_l_grip = _grips[i][0]; _l_pose = _grips[i][1]; _up = 0.0; _mid = box(o)[0]
var _up := 1.0 ## 0 just picked up, 1 in its place

## The torch in the right hand. t = the torch, its lens towards -z
func torch_grip(_t: Node3D, r := 0.021) -> void: var g := fist(right, Vector3(0, 0, 0.055), Vector3(0.05, 0.02, -1), TORCH_BACK, r, 0.50, Vector3(-0.15, 1, 0)); _r_grip = g[0]; _r_pose = g[1]
const TORCH_BACK := Vector3(0.62, -0.75, 0.15)

# ------------------------------------------------------------------ using
## What the hand does at each thing in the room
const DOES := {keypad = "press", pattern = "press", matrix = "press", colour = "press", roman = "press", year = "press", redbutton = "flat", reset = "press", screen = "press", cctv = "dial", panic = "press", flap = "drawer", shutter = "flat", photo = "pick", handbook = "pick", door = "knock", sign = "press", peephole = "flat", keyhole = "key", letterbox = "flat", catflap = "flat", wheel = "dial", hinge = "press", intercom = "thumb", bell = "press", plaque = "press", window = "knock", alarm = "press", fireaxe = "drawer", p_ext = "pick", lightswitch = "drawer", tank = "knock", kettle = "press", radio = "dial", terminal = "press", noticeboard = "press", memo = "pick", phone = "press", painting = "flat", safe = "dial", vending = "press", vendtray = "pick", vendkick = "flat", locker = "drawer", lift = "press", punch = "flat", mirror = "flat", coat = "pick", vent = "drawer", fusebox = "thumb", thermostat = "dial", chair = "flat", cat = "open", pedestal = "key", gold = "pick", lamps = "press"}
func touch(h: Dictionary) -> void:
	var i: String = h.id; var k: String = DOES.get(i, "pick" if i.begins_with("p_") or i in ["kpmanual", "doodle"] else ("drawer" if i.begins_with("drawer") else "press")); if i == "redbutton" and str(h.get("arg")) == "cover": k = "drawer"
	if i == "phone" and str(h.get("arg")) == "H": k = "pick"
	if k == "open": k = "pick"
	use(k, h.point, h.get("normal", -_dir(h.point)))
func _dir(p: Vector3) -> Vector3: return (p - global_position).normalized()

func use(k: String, at: Vector3, n := Vector3.UP) -> void:
	if not USE.has(k): return
	if k == "flinch": _hurt = 1.0; return
	kind = k; target = at; normal = n.normalized() if n.length() > 0.1 else Vector3.UP; _t = 0.0; _from = _l_now; _from_pose = hand.pose.duplicate(); _was_left = left.transform; busy = true; _said = false; stay = false
var stay := false ## keep the finger where it is (a button held down, a pattern being drawn): the caller sets it every frame and moves `target`
var _from := Transform3D()
var _from_pose := PackedFloat32Array()
var _was_left := Transform3D()
var _said := false

## Where the hand has to be to touch `at` (rig space): [wrist, pose]
func _reach(k: String, at: Vector3, n: Vector3) -> Array:
	var u: Array = USE[k]; var p := shape(u[0]); var sh := Vector3(0.17, -0.27, 0.05); at.x = -at.x; n.x = -n.x # everything in the mirror, as for a right hand
	var go := (at - sh).normalized().lerp(-n, u[3]).normalized(); var up := Basis(go, u[2]) * _off(Vector3.UP + n * 0.4, go); var c: Vector3; var b: Basis
	match u[0]:
		"flat": c = Vector3(0, -0.030, -0.088); var f := _off(Vector3(0.10, 0.9, -0.5), n); b = lay(Vector3.UP, Vector3.FORWARD, n, f)
		"fist": c = right.finger(3, p)[1].origin + Vector3(0, 0.006, -0.008); b = lay(Vector3(0, 0.1, -1), Vector3.UP, go, up)
		"thumb": var t := right.pad(1, p); c = t.origin; b = lay(t.basis.z, t.basis.y, -n.lerp(-go, 0.25), _off(Vector3(0.35, 0.8, -0.5), n))
		"point": var i := right.finger(2, p); c = i[3].origin + i[2].basis.z.normalized() * 0.003; b = lay(i[3].origin - i[0].origin, Vector3.UP, go, up)
		"hook": c = right.pad(3, p).origin + Vector3(0, 0, -0.006); b = lay(Vector3.FORWARD, Vector3.UP, go, up)
		_: c = right.pad(1, p).origin.lerp(right.pad(2, p).origin.lerp(right.pad(3, p).origin, 0.5), 0.5); b = lay(c + Vector3(0, 0.02, 0.02), Vector3.UP, go, up)
	return [Arm.mirror(Transform3D(b, at - b * c)), p]

func update(dt: float, t: float, speed: float) -> void:
	_hurt = maxf(0.0, _hurt - dt / 0.55); var ouch := sin(minf(1.0, _hurt * 1.15) * PI) * _hurt; _up = minf(1.0, _up + dt * 3.6)
	# ---- the right hand goes where the torch goes
	var tr: Transform3D = you.torch.transform; var w := tr * _r_grip; var lh: float = you.left_hold; right.visible = lh < 0.98 and is_visible_in_tree()
	if lh > 0.001: w = w.interpolate_with(Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(0.34, -0.55, -0.10)), smoothstep(0.0, 0.35, lh))
	var br := Vector3(0, sin(t * 1.25) * 0.003, 0); right.put(w, Vector3(0.20, -0.30, 0.06) + br, Vector3(0.75, -0.80, 0.15)); right.set_pose(_squeeze(_r_pose, t, 0.0))
	# ---- the left hand
	var held := id != ""; var home := left.transform * _l_grip if held else Transform3D(Basis(Vector3.UP, -0.35) * Basis(Vector3.RIGHT, -0.35), Vector3(-0.24, -0.46 + 0.10 * minf(speed, 1.0) * 0.0, -0.22)); var pose := _l_pose if held else shape("rest"); var lw := home; var item := left.transform
	if held and _up < 1.0: var k := ease_out(_up); var off := Vector3(-0.05, -0.30 * (1.0 - k), 0.06 * (1.0 - k)); item.origin += off * (1.0 if k < 1.0 else 0.0); lw.origin += off
	if kind != "":
		var u: Array = USE[kind]; var T: float = u[5]; _t += dt; var q := _t / T; var inv := (get_parent() as Node3D).global_transform.affine_inverse() if get_parent() is Node3D else Transform3D(); var at := inv * target; var n := (inv.basis * normal).normalized()
		if stay: _t = minf(_t, T * 0.40); q = _t / T
		if kind == "inspect":
			if held: var s := sin(clampf(q, 0, 1) * PI); var pivot := left.transform * _mid; var R := Basis(Vector3.UP, sin(q * TAU) * 1.0 * s) * Basis(Vector3.RIGHT, -0.35 * s); var M := Transform3D(R, pivot - R * pivot + Vector3(0.09, 0.07, 0.10) * s); item = M * item; lw = M * lw
		else:
			var r := _reach(kind, at, n); var c: Transform3D = r[0]; var far := c.origin - Vector3(-0.17, -0.27, 0.05); if far.length() > 0.86: c.origin -= far * (1.0 - 0.86 / far.length())
			var hit := smoothstep(0.30, 0.42, q) * (1.0 - smoothstep(0.44, 0.58, q)); if stay: hit = 1.0 if q >= 0.40 else hit
			match u[4]:
				"push": c.origin -= n * 0.006 * hit
				"turn": var a := (smoothstep(0.32, 0.60, q) - 0.5) * 0.9; var R := Basis(n, a); c = Transform3D(R * c.basis, at + R * (c.origin - at))
				"down": c.origin.y -= 0.05 * smoothstep(0.32, 0.60, q)
				"pull": c.origin += n * 0.07 * smoothstep(0.34, 0.62, q)
				"tap": c.origin += n * 0.05 * (0.5 - 0.5 * cos(clampf((q - 0.28) / 0.40, 0, 1) * TAU * 2.0))
				"take": c.origin += (n * 0.02 + Vector3(0, 0.02, 0)) * smoothstep(0.42, 0.62, q)
			var go := ease_out(q / 0.30) if q < 0.30 else 1.0 - ease_io((q - 0.52) / 0.48)
			if held: # it goes along; the nearest part of it touches
				var d := at + n * 0.05 - item * _mid; if d.length() > 0.62: d = d.normalized() * 0.62
				d *= go * 0.82; item.origin += d; lw.origin += d; var tilt := Basis(Vector3.RIGHT, -0.35 * go); item = Transform3D(tilt * item.basis, item.origin); lw = Transform3D(tilt * lw.basis, item.origin + tilt * (lw.origin - item.origin))
			else:
				var arc := Vector3(0, 0.03, 0.02) * sin(clampf(go, 0, 1) * PI) * (1.0 if q > 0.4 else 0.5); lw = (_from if q < 0.30 else home).interpolate_with(c, go); lw.origin += arc; pose = mix_pose(_from_pose if q < 0.30 else pose, r[1], minf(1.0, go * 1.25))
			if q >= 0.30 and not _said: _said = true; touched.call(kind)
		if q >= 1.0: kind = ""; busy = false
	lw.origin += Vector3(0.05, 0.10, 0.12) * ouch; if ouch > 0.0 and not held: pose = mix_pose(pose, shape("open"), ouch); lw.origin += Vector3(0.10, 0.26, -0.14) * ouch
	if held: for c in left.get_children(): if c is Node3D: _carry(c, item)
	_l_now = lw; hand.visible = held or kind != "" or ouch > 0.02; if hand.visible: hand.put(lw, Vector3(-0.20, -0.30, 0.06) + br, Vector3(-0.75, -0.80, 0.15)); hand.set_pose(_squeeze(pose, t, 2.0))
	stay = false
var _mid := Vector3.ZERO ## the middle of what is held, seen from `left`
func _carry(c: Node3D, item: Transform3D) -> void:
	c.transform = left.transform.affine_inverse() * item * lie(id)

## A living hand is never quite still
func _squeeze(p: PackedFloat32Array, t: float, o: float) -> PackedFloat32Array:
	var q := p.duplicate(); for f in 4: var k := 5 + f * 4; var a := sin(t * (0.7 + 0.13 * f) + o + f * 1.7) * 0.6 + sin(t * 2.3 + f * 2.1 + o) * 0.25; q[k + 1] -= maxf(0.0, a) * 0.9; q[k + 2] -= maxf(0.0, a) * 0.6
	return q
