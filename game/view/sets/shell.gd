class_name Shell
extends RefCounted
## Builds the shell of a place: walls with thickness, openings, skirting, cornices, steps, vaults, pipes, ground.
## Everything lands in one mesh with one surface per material. Metres, x right, y up, -z away from the door.

class Buf extends RefCounted:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var t := PackedFloat32Array(); var uv := PackedVector2Array(); var k := PackedVector2Array(); var e := PackedFloat32Array(); var i := PackedInt32Array()

const FAR := Vector4(9, 9, 9, 9)
var bufs := {}
var into: Node3D
var xf := Transform3D()
var w := 4.0
var h := 2.7
var d := 5.0
func _init(node: Node3D) -> void: into = node

func buf(m: Material) -> Buf:
	if not bufs.has(m): bufs[m] = Buf.new()
	return bufs[m]
func _vert(b: Buf, p: Vector3, n: Vector3, tx: Vector3, up: Vector3, uv: Vector2, e: Vector4, kind: float) -> void:
	var nn := (xf.basis * n).normalized(); var tt := (xf.basis * tx).normalized(); b.v.append(xf * p); b.n.append(nn); var s := 1.0 if nn.cross(tt).dot(xf.basis * up) > 0.0 else -1.0
	b.t.append(tt.x); b.t.append(tt.y); b.t.append(tt.z); b.t.append(s); b.uv.append(uv); b.k.append(Vector2(kind, 0)); b.e.append(e.x); b.e.append(e.y); b.e.append(e.z); b.e.append(e.w)
## A flat piece. o = lower left corner, u = right, v = up, seen from the side u x v points to. The four numbers in e are metres to: bottom, top, left, right.
func sheet(m: Material, o: Vector3, u: Vector3, v: Vector3, size: Vector2, e := FAR, kind := 0.0, uv0 := Vector2.ZERO) -> void:
	var b := buf(m); var s := b.v.size(); var n := u.cross(v).normalized()
	for q in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var x: float = q.x * size.x; var y: float = q.y * size.y; _vert(b, o + u * x + v * y, n, u, v, uv0 + Vector2(x, y), Vector4(e.x + y, e.y + size.y - y, e.z + x, e.w + size.x - x), kind)
	b.i.append_array([s, s + 2, s + 1, s, s + 3, s + 2])
## The same with rectangular holes in it (x, y from the lower left corner).
func wall(m: Material, o: Vector3, u: Vector3, v: Vector3, size: Vector2, holes := [], e := Vector4.ZERO, kind := 0.0, uv0 := Vector2.ZERO) -> void:
	if holes.is_empty(): sheet(m, o, u, v, size, e, kind, uv0); return
	var xs := [0.0, size.x]; var ys := [0.0, size.y]
	for r: Rect2 in holes: xs.append_array([clampf(r.position.x, 0, size.x), clampf(r.end.x, 0, size.x)]); ys.append_array([clampf(r.position.y, 0, size.y), clampf(r.end.y, 0, size.y)])
	xs.sort(); ys.sort()
	for i in xs.size() - 1:
		for j in ys.size() - 1:
			var a := Vector2(xs[i], ys[j]); var c := Vector2(xs[i + 1], ys[j + 1]); if c.x - a.x < 0.0005 or c.y - a.y < 0.0005: continue
			var mid := (a + c) / 2; if holes.any(func(r: Rect2): return r.has_point(mid)): continue
			sheet(m, o + u * a.x + v * a.y, u, v, c - a, Vector4(e.x + a.y, e.y + size.y - c.y, e.z + a.x, e.w + size.x - c.x), kind, uv0 + a)
## The four inner sides of a hole, going back by depth.
func reveal(m: Material, o: Vector3, u: Vector3, v: Vector3, r: Rect2, depth: float, sill := true) -> void:
	var n := u.cross(v).normalized(); var a := o + u * r.position.x + v * r.position.y; var W := r.size.x; var H := r.size.y; var near := Vector4(0.3, 0.3, 0.3, 0.05)
	sheet(m, a, -n, v, Vector2(depth, H), near, 3.0); sheet(m, a + u * W - n * depth, n, v, Vector2(depth, H), Vector4(0.3, 0.3, 0.05, 0.3), 3.0); sheet(m, a + v * H - n * depth, u, n, Vector2(W, depth), near, 3.0)
	if sill: sheet(m, a, u, -n, Vector2(W, depth), near, 3.0)
## A moulding along a wall from a to b. prof = points (away from the wall, up). out = away from the wall. m0, m1: 1 for an inner corner, -1 for an outer one, 0 for a straight end.
func trim(m: Material, prof: PackedVector2Array, a: Vector3, b: Vector3, out: Vector3, m0 := 1.0, m1 := 1.0, kind := 3.0) -> void:
	var B := buf(m); var dir := (b - a).normalized(); var L := a.distance_to(b); var run := 0.0
	for i in prof.size() - 1:
		var p := prof[i]; var q := prof[i + 1]; var seg := p.distance_to(q); if seg < 0.0002: continue
		var pp := [a + out * p.x + Vector3.UP * p.y + dir * p.x * m0, b + out * p.x + Vector3.UP * p.y - dir * p.x * m1, b + out * q.x + Vector3.UP * q.y - dir * q.x * m1, a + out * q.x + Vector3.UP * q.y + dir * q.x * m0]
		var up := (out * (q.x - p.x) + Vector3.UP * (q.y - p.y)).normalized(); var n := dir.cross(up); var flip := n.dot(out * (q.y - p.y) - Vector3.UP * (q.x - p.x)) < 0.0; var s := B.v.size()
		if flip: n = -n
		var us := [p.x * m0, L - p.x * m1, L - q.x * m1, q.x * m0]
		for j in 4: _vert(B, pp[j], n, dir, up, Vector2(us[j], run + (seg if j > 1 else 0.0)), Vector4(0.02 + p.y, 1, 1, 1), kind)
		B.i.append_array([s, s + 1, s + 2, s, s + 2, s + 3] if flip else [s, s + 2, s + 1, s, s + 3, s + 2]); run += seg
	if m0 == 0.0: _cap(B, prof, a, out, -dir, kind)
	if m1 == 0.0: _cap(B, prof, b, out, dir, kind)
func _cap(B: Buf, prof: PackedVector2Array, at: Vector3, out: Vector3, n: Vector3, kind: float) -> void:
	var poly := prof.duplicate()
	if absf(poly[0].x) > 0.001: poly.insert(0, Vector2(0, poly[0].y))
	if absf(poly[-1].x) > 0.001: poly.append(Vector2(0, poly[-1].y))
	var tr := Geometry2D.triangulate_polygon(poly); if tr.is_empty(): return
	var s := B.v.size(); for q in poly: _vert(B, at + out * q.x + Vector3.UP * q.y, n, out, Vector3.UP, q, FAR, kind)
	for i in range(0, tr.size(), 3): _tri(B, s + tr[i], s + tr[i + 1], s + tr[i + 2], n)
func _tri(B: Buf, a: int, b: int, c: int, n: Vector3) -> void:
	if (B.v[b] - B.v[a]).cross(B.v[c] - B.v[a]).dot(xf.basis * n) > 0.0: B.i.append_array([a, c, b])
	else: B.i.append_array([a, b, c])
## A solid block with worn edges. at = middle of the bottom.
func block(m: Material, size: Vector3, at: Vector3, rot := Vector3.ZERO, bev := 0.012, kind := 3.0) -> void:
	var was := xf; xf = xf * Transform3D(Basis.from_euler(rot), at); var B := buf(m); var hx := size / 2; bev = minf(bev, minf(hx.x, minf(hx.y, hx.z)) * 0.9); var mid := Vector3(0, hx.y, 0); var F := []
	for ax in 3: for sg in [-1.0, 1.0]: var n := Vector3.ZERO; n[ax] = sg; F.append([n, Vector3(0, 0, -1) if ax == 1 else Vector3.UP])
	for f in F:
		var n: Vector3 = f[0]; var v: Vector3 = f[1]; var u: Vector3 = v.cross(n); var U := absf(u.dot(hx)); var V := absf(v.dot(hx)); var D := absf(n.dot(hx)); var s := B.v.size()
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var p: Vector3 = mid + n * D + u * q.x * (U - bev) + v * q.y * (V - bev); _vert(B, p, n, u, v, Vector2(q.x * U + at.x + at.z, q.y * V + (V if n.y == 0.0 else at.z)), Vector4(0.02 + (p.y if n.y == 0.0 else 1.0), 2, 1, 1), kind)
		B.i.append_array([s, s + 2, s + 1, s, s + 3, s + 2])
	if bev > 0.0:
		for a in 3: # twelve edges
			var b := (a + 1) % 3; var c := (a + 2) % 3
			for sb in [-1.0, 1.0]:
				for sc in [-1.0, 1.0]:
					var n := Vector3.ZERO; n[b] = sb; n[c] = sc; n = n.normalized(); var A := Vector3.ZERO; A[a] = 1.0; var s := B.v.size(); var pts := []
					for q in [[-1, 0], [1, 0], [1, 1], [-1, 1]]: var p := Vector3.ZERO; p[a] = q[0] * (hx[a] - bev); p[b] = sb * (hx[b] - (bev if q[1] == 1 else 0.0)); p[c] = sc * (hx[c] - (0.0 if q[1] == 1 else bev)); pts.append(p + mid)
					for q in 4: _vert(B, pts[q], n, A, n.cross(A), Vector2(pts[q][a], q * 0.01), Vector4(0.02 + pts[q].y, 2, 1, 1), kind)
					_tri(B, s, s + 1, s + 2, n); _tri(B, s, s + 2, s + 3, n)
		for sx in [-1.0, 1.0]: for sy in [-1.0, 1.0]: for sz in [-1.0, 1.0]:
			var g := Vector3(sx, sy, sz); var n := g.normalized(); var s := B.v.size()
			for a in 3: var p := g * (hx - Vector3.ONE * bev); p[a] = g[a] * hx[a]; _vert(B, p + mid, n, Vector3(sz, 0, -sx).normalized(), Vector3.UP, Vector2(p.x, p.y), Vector4(0.02 + p.y + mid.y, 2, 1, 1), kind)
			_tri(B, s, s + 1, s + 2, n)
	xf = was
## A flat shape cut out and given thickness: poly in x, y; it goes back from z = 0 by depth.
func prism(m: Material, poly: PackedVector2Array, depth: float, at := Transform3D(), kind := 3.0, back := true) -> void:
	var was := xf; xf = xf * at; var B := buf(m); var tr := Geometry2D.triangulate_polygon(poly)
	for side in ([0, 1] if back else [0]):
		var n := Vector3(0, 0, 1 if side == 0 else -1); var s := B.v.size(); for q in poly: _vert(B, Vector3(q.x, q.y, -depth * side), n, Vector3.RIGHT, Vector3.UP, q, Vector4(0.02 + absf(q.y), 2, 1, 1), kind)
		for i in range(0, tr.size(), 3): _tri(B, s + tr[i], s + tr[i + 1], s + tr[i + 2], n)
	var cw := Geometry2D.is_polygon_clockwise(poly); var run := 0.0
	for i in poly.size():
		var p := poly[i]; var q := poly[(i + 1) % poly.size()]; var e := q - p; if e.length() < 0.0005: continue
		var n := Vector3(e.y, -e.x, 0).normalized() * (1.0 if not cw else -1.0); var s := B.v.size(); var L := e.length(); var tx := Vector3(e.x, e.y, 0) / L
		for z in [0.0, -depth]: _vert(B, Vector3(p.x, p.y, z), n, tx, Vector3.BACK, Vector2(run, z), Vector4(0.02 + absf(p.y), 1, 1, 1), kind); _vert(B, Vector3(q.x, q.y, z), n, tx, Vector3.BACK, Vector2(run + L, z), Vector4(0.02 + absf(q.y), 1, 1, 1), kind)
		_tri(B, s, s + 1, s + 3, n); _tri(B, s, s + 3, s + 2, n); run += L
	xf = was
## Skin over a row of rings with the same number of points. inward: seen from the inside.
func loft(m: Material, rings: Array, inward := true, closed := true, kind := 0.0, us := 1.0) -> void:
	var B := buf(m); var R := rings.size(); var N: int = rings[0].size(); var s := B.v.size(); var along := 0.0; var col := N + (1 if closed else 0); var nor := PackedVector3Array(); nor.resize(R * col)
	for r in R - 1:
		for i in (N if closed else N - 1): var a: Vector3 = rings[r][i]; var b: Vector3 = rings[r][(i + 1) % N]; var c: Vector3 = rings[r + 1][i]; var n := (b - a).cross(c - a); for q in [[r, i], [r, i + 1], [r + 1, i], [r + 1, i + 1]]: nor[q[0] * col + q[1]] += n
	if closed: for r in R: var q := nor[r * col] + nor[r * col + N]; nor[r * col] = q; nor[r * col + N] = q
	var mid := Vector3.ZERO; for p in rings[0]: mid += p / N
	var sg := 1.0; if (nor[0].dot(rings[0][0] - mid) > 0.0) == inward: sg = -1.0
	for r in R:
		if r: along += (rings[r][0] as Vector3).distance_to(rings[r - 1][0]) * 0.5 + (rings[r][N / 2] as Vector3).distance_to(rings[r - 1][N / 2]) * 0.5
		var acc := 0.0
		for i in col:
			var p: Vector3 = rings[r][i % N]; if i: acc += p.distance_to(rings[r][(i - 1) % N])
			var nx: Vector3 = rings[r][(i + 1) % N] if closed or i < N - 1 else p; var pv: Vector3 = rings[r][(i - 1 + N) % N] if closed or i > 0 else p; _vert(B, p, nor[r * col + i] * sg if nor[r * col + i].length() > 0.0 else Vector3.UP, (nx - pv), (rings[mini(r + 1, R - 1)][i % N] - rings[maxi(r - 1, 0)][i % N]), Vector2(acc * us, along), FAR, kind)
	for r in R - 1:
		for i in col - 1: var a := s + r * col + i; var b := a + 1; var c := a + col; var e := c + 1; B.i.append_array([a, b, c, b, e, c] if sg < 0.0 else [a, c, b, b, c, e])
## A band between two rows of points, with its own measure along it (so a pattern can shrink with the corridor). eye: a point per row on the side it is seen from.
func ribbon(m: Material, P: Array, Q: Array, along: Array, v0: float, v1: float, eye: Array, kind := 0.0) -> void:
	var B := buf(m); var s := B.v.size(); var R := P.size(); var fl := false
	for r in R:
		var t: Vector3 = (P[mini(r + 1, R - 1)] - P[maxi(r - 1, 0)]).normalized(); var up: Vector3 = (Q[r] - P[r]).normalized(); var n := t.cross(up).normalized(); if r == 0: fl = n.dot(eye[0] - P[0]) < 0.0
		if fl: n = -n
		_vert(B, P[r], n, t, up, Vector2(along[r], v0), Vector4(0.02, v1 - v0, 9, 9), kind); _vert(B, Q[r], n, t, up, Vector2(along[r], v1), Vector4(v1 - v0, 0.02, 9, 9), kind)
	for r in R - 1: var a := s + r * 2; for q in [[a, a + 2, a + 1], [a + 1, a + 2, a + 3]]: _tri(B, q[0], q[1], q[2], B.n[q[0]])
## A pipe, rail or cable through points. smooth > 0 rounds the bends.
func tube(m: Material, pts: Array, r: float, seg := 10, smooth := 0, r2 := -1.0) -> void:
	var P := []
	if smooth: for i in pts.size() - 1: for k in smooth: P.append((pts[i] as Vector3).cubic_interpolate(pts[i + 1], pts[maxi(0, i - 1)], pts[mini(pts.size() - 1, i + 2)], k / float(smooth)))
	else: P = pts.slice(0, pts.size() - 1)
	P.append(pts[-1]); var rings := []; var up := Vector3.ZERO
	for i in P.size():
		var t: Vector3 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized(); if up == Vector3.ZERO: up = t.cross(Vector3.RIGHT if absf(t.x) < 0.8 else Vector3.UP).normalized()
		up = (up - t * up.dot(t)).normalized(); var sd := t.cross(up); var ring := PackedVector3Array(); var rr := r if r2 < 0.0 else lerpf(r, r2, i / float(P.size() - 1))
		for j in seg: var a := j * TAU / seg; ring.append(P[i] + (up * cos(a) + sd * sin(a)) * rr)
		rings.append(ring)
	loft(m, rings, false, true, 3.0)
func turned(m: Material, prof: PackedVector2Array, at: Vector3, seg := 20, inward := false) -> void: ## a turned shape: points (radius, up)
	var rings := []; for q in prof: rings.append(PackedVector3Array(range(seg).map(func(j: int) -> Vector3: return at + Vector3(cos(j * TAU / seg) * q.x, q.y, sin(j * TAU / seg) * q.x))))
	loft(m, rings, inward, true, 3.0)
## Ground or a rough wall: a grid pushed about by f(x, y) -> height along the normal.
func field(m: Material, o: Vector3, u: Vector3, v: Vector3, size: Vector2, nx: int, ny: int, f: Callable, kind := 1.0) -> void:
	var B := buf(m); var s := B.v.size(); var n := u.cross(v).normalized(); var H := PackedFloat32Array(); H.resize((nx + 1) * (ny + 1)); var sx := size.x / nx; var sy := size.y / ny
	for j in ny + 1: for i in nx + 1: H[j * (nx + 1) + i] = f.call(i * sx, j * sy)
	for j in ny + 1:
		for i in nx + 1:
			var hx := (H[j * (nx + 1) + mini(i + 1, nx)] - H[j * (nx + 1) + maxi(i - 1, 0)]) / (sx * (mini(i + 1, nx) - maxi(i - 1, 0))); var hy := (H[mini(j + 1, ny) * (nx + 1) + i] - H[maxi(j - 1, 0) * (nx + 1) + i]) / (sy * (mini(j + 1, ny) - maxi(j - 1, 0)))
			_vert(B, o + u * i * sx + v * j * sy + n * H[j * (nx + 1) + i], n - u * hx - v * hy, u + n * hx, v + n * hy, Vector2(i * sx, j * sy), FAR, kind)
	for j in ny: for i in nx: var a := s + j * (nx + 1) + i; B.i.append_array([a, a + nx + 2, a + 1, a, a + nx + 1, a + nx + 2])

# ------------------------------------------------------------------ mouldings: (away from the wall, up)
static func skirt(hh := 0.12, dd := 0.018) -> PackedVector2Array: return PackedVector2Array([Vector2(dd, 0), Vector2(dd, hh - 0.030), Vector2(dd - 0.003, hh - 0.022), Vector2(dd - 0.004, hh - 0.012), Vector2(dd * 0.45, hh - 0.003), Vector2(0, hh)])
static func rail(hh := 0.06, dd := 0.024) -> PackedVector2Array: return PackedVector2Array([Vector2(0, -hh / 2), Vector2(dd * 0.4, -hh * 0.42), Vector2(dd * 0.5, -hh * 0.2), Vector2(dd, -hh * 0.08), Vector2(dd, hh * 0.18), Vector2(dd * 0.6, hh * 0.34), Vector2(0, hh / 2)])
static func cove(s := 0.10) -> PackedVector2Array: return PackedVector2Array([Vector2(0, -s), Vector2(0.008, -s), Vector2(0.012, -s * 0.88), Vector2(s * 0.18, -s * 0.55), Vector2(s * 0.45, -s * 0.24), Vector2(s * 0.85, -s * 0.08), Vector2(s, -0.010), Vector2(s, 0)])

## The usual room with the door in its front wall. o:
## w h d, wall floor ceil: materials, low: [material, height] another surface below, skirt cornice rail: material, rail_h,
## back left right: holes in that wall as Rect2 (x from the left as you face it), deep: how far holes go back, hole: their material, lining: door lining material (false for none)
func room(o: Dictionary) -> void:
	w = o.get("w", 4.0); h = o.get("h", 2.7); d = o.get("d", 5.0); var W: Material = o.wall; var z0 := -0.14; var L := d + z0
	var sides := {back = [Vector3(-w / 2, 0, -d), Vector3.RIGHT, w], left = [Vector3(-w / 2, 0, z0), Vector3.FORWARD, L], right = [Vector3(w / 2, 0, -d), Vector3.BACK, L], front = [Vector3(w / 2, 0, z0), Vector3.LEFT, w]}
	var lo: Array = o.get("low", []); var split: float = lo[1] if lo else 0.0
	sheet(o.floor, Vector3(-w / 2, 0, z0), Vector3.RIGHT, Vector3.FORWARD, Vector2(w, L), Vector4.ZERO, 1.0, Vector2(-w / 2, 0.14)); sheet(o.floor, Vector3(-0.53, 0, 0.02), Vector3.RIGHT, Vector3.FORWARD, Vector2(1.06, 0.16), Vector4(1, 1, 0.1, 0.1), 1.0, Vector2(-0.53, -0.02))
	if o.get("ceil"): sheet(o.ceil, Vector3(-w / 2, h, -d), Vector3.RIGHT, Vector3.BACK, Vector2(w, L), Vector4.ZERO, 2.0)
	for k in sides:
		var s: Array = sides[k]; var holes: Array = o.get(k, []).duplicate(); var a: Vector3 = s[0]; var u: Vector3 = s[1]; var len: float = s[2]; var n := u.cross(Vector3.UP).normalized()
		if k == "front": holes.append(Rect2(w / 2 - 0.53, 0, 1.06, 2.06))
		if split > 0.0: wall(lo[0], a, u, Vector3.UP, Vector2(len, split), holes, Vector4(0, 9, 0, 0)); var hh := holes.map(func(r: Rect2): return Rect2(r.position - Vector2(0, split), r.size)); wall(W, a + Vector3.UP * split, u, Vector3.UP, Vector2(len, h - split), hh, Vector4(split, 0, 0, 0), 0.0, Vector2(0, split))
		else: wall(W, a, u, Vector3.UP, Vector2(len, h), holes)
		for r: Rect2 in o.get(k, []): reveal(o.get("hole", W), a, u, Vector3.UP, r, o.get("deep", 0.16), r.position.y > 0.01)
		if o.get("skirt"): _along(o.skirt, skirt(o.get("skirt_h", 0.12)), a, u, n, len, holes, 0.0)
		if o.get("rail"): _along(o.rail, rail(), a + Vector3.UP * o.get("rail_h", split if split > 0.0 else 0.95), u, n, len, holes, o.get("rail_h", split if split > 0.0 else 0.95))
		if o.get("cornice"): trim(o.cornice, cove(o.get("cornice_s", 0.10)), a + Vector3.UP * h, a + u * len + Vector3.UP * h, n)
	var lm = o.get("lining", o.get("skirt")); if lm: lining(calm(lm), Vector3(0, 0, z0), 1.06, 2.06, 0.16)
	else: reveal(calm(W), Vector3(0.53, 0, z0), Vector3.LEFT, Vector3.UP, Rect2(0, 0, 1.06, 2.06), 0.16, false)
## A moulding along a wall that stops at openings standing in its way.
func _along(m: Material, prof: PackedVector2Array, a: Vector3, u: Vector3, n: Vector3, L: float, holes: Array, y: float) -> void:
	var cuts := []; for r: Rect2 in holes: if r.position.y <= y + 0.02 and r.end.y > y: cuts.append(Vector2(r.position.x - 0.07, r.end.x + 0.07))
	cuts.sort_custom(func(p, q): return p.x < q.x); var x := 0.0; var m0 := 1.0
	for c: Vector2 in cuts:
		if c.x > x + 0.01: trim(m, prof, a + u * x, a + u * c.x, n, m0, 0.0)
		x = c.y; m0 = 0.0
	if x < L - 0.01: trim(m, prof, a + u * x, a + u * L, n, m0, 1.0)
## The same surface nearly flat: the lining of the door stands so close to the light that every grain of it sparkles.
func calm(m: Material) -> Material:
	if not m is ShaderMaterial: return m
	var k := "calm %d" % m.get_instance_id(); if not Chamber.mats.has(k): var n: ShaderMaterial = m.duplicate(); n.set_shader_parameter("bump", 0.22); n.set_meta("of", m); Chamber.mats[k] = n
	return Chamber.mats[k]
## Door lining and architrave round an opening in a wall that faces -z (you look at it from inside); at = middle of the opening on the floor, on the wall face.
func lining(m: Material, at: Vector3, W := 0.84, H := 2.02, depth := 0.16, yaw := 0.0) -> void:
	var was := xf; xf = xf * Transform3D(Basis(Vector3.UP, yaw + PI), at); var fr := 0.07
	for s in [-1, 1]: block(m, Vector3(fr, H + fr, 0.022), Vector3(s * (W / 2 + fr / 2 - 0.012), 0, 0.010), Vector3.ZERO, 0.006)
	block(m, Vector3(W + fr * 2 - 0.024, fr, 0.024), Vector3(0, H - 0.012, 0.011), Vector3.ZERO, 0.006)
	for s in [-1, 1]: block(m, Vector3(0.022, H, depth), Vector3(s * (W / 2 - 0.004), 0, -depth / 2 + 0.004), Vector3.ZERO, 0.003)
	block(m, Vector3(W, 0.022, depth), Vector3(0, H - 0.018, -depth / 2 + 0.004), Vector3.ZERO, 0.003); xf = was

func commit(shadow := true) -> MeshInstance3D:
	var am := ArrayMesh.new()
	for m in bufs:
		var b: Buf = bufs[m]; if b.i.is_empty(): continue
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = b.v; A[Mesh.ARRAY_NORMAL] = b.n; A[Mesh.ARRAY_TANGENT] = b.t; A[Mesh.ARRAY_TEX_UV] = b.uv; A[Mesh.ARRAY_TEX_UV2] = b.k; A[Mesh.ARRAY_CUSTOM0] = b.e; A[Mesh.ARRAY_INDEX] = b.i
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); am.surface_set_material(am.get_surface_count() - 1, m)
	var o := MeshInstance3D.new(); o.mesh = am; if not shadow: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.set_meta("shell", true); into.add_child(o); bufs = {}; return o
