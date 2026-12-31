class_name Finds
extends RefCounted
## Things you find once the desk has its covers: the card under the telephone, the time cards, the calendar, seven binders, a parcel in the lift,
## the lining paper that lets go when it is hot, the coat pushed aside, steam on the mirror.
## The rules (core/chains.gd) say what they are and when; this puts them in the room. With the covers off nothing of it is there or can be touched.
##
## Room calls two things:  finds.build(self) once after _spots();  finds.update(dt) at the end of sync().   main.gd:  finds.steam() for the effect "steam".

const MODEL := "res://assets/models/finds.glb" ## art/finds.py
const SHEET := "res://assets/tex/S_finds.json" ## art/finds_sheet.py
const BINDERS := ["DOOR 1961-70", "DOOR 1971-80", "DOOR 1981-", "KNOCKS", "COMPLAINTS", "CATS", "DO NOT READ"] ## binder_0 to binder_6, as they stand on the shelf
const TIP := 0.24 ## how far a binder leans out while you read it
const HOT := 35.0
const WALL := -2.2
const PAPER := Rect2(-0.20, 0.11, 0.34, 0.36) ## the lining paper that comes loose: z and y on the west wall; it is still fast along its south edge
const ROLL := 0.060
const NU := 26
const NV := 10

var room: Room
var g: GameRules
var card: Node3D
var card_home := Transform3D.IDENTITY
var paper: MeshInstance3D
var older: MeshInstance3D
var skin := {} ## what the wall looks like where the paper is: {uv, n, t, x, mat}
var shape := Vector2(-1, -1) ## the curl and the breath the paper was last made for
var breath := 0.0 ## quiet_view.gd: a centimetre, once
var fog := 0.0
var mist: MeshInstance3D
var sheet := {}

func build(r: Room) -> void:
	room = r; g = r.g
	if FileAccess.file_exists(SHEET): sheet = JSON.parse_string(FileAccess.get_file_as_string(SHEET))
	if ResourceLoader.exists(MODEL):
		var s: Node3D = load(MODEL).instantiate(); room.shelf.append(s); Mats.dress(s)
		room.items.parcel = s.get_node("parcel")
		card = (s.get_node("phonecard") as Node3D).duplicate(); room.add_child(card); card_home = card.transform; card.name = "phonecard"
		room._put("p_parcel", "parcel", "at_lift", Transform3D(Basis(Vector3.UP, 0.35), Vector3(-0.16, 0.0, 0.40)))
	if not room.items.has("card") and room.n.has("pr_E5_0"): # until items.glb brings i_card: the one from the machine, laid on its back
		var o := Node3D.new(); var c: Node3D = room.n.pr_E5_0.duplicate(); c.visible = true; c.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 0.0012, 0.0588)); o.add_child(c); room.shelf.append(o); room.items.card = o
	_touch(); _loose_paper(); _mist()

func _touch() -> void:
	if card: room.spot("phonecard", card, null, 0, Vector3(0.080, 0.034, 0.040), Vector3(0, -0.006, 0.006)); room.spot("p_parcel", "p_parcel@", null, 0.012)
	room.spot("cards", room, null, 0, Vector3(0.05, 0.232, 0.232), Vector3(-2.180, 1.090, 0.07))
	room.spot("calendar", room, null, 0, Vector3(0.165, 0.194, 0.024), Vector3(2.002, 1.758, -1.975))
	if room.n.has("binder_0"): for i in BINDERS.size(): room.spot("binders", "binder_%d" % i, BINDERS[i], 0, Vector3(0.056, 0.30, 0.02), Vector3(0, 0.15, 0)) # the back only: seen from the side the others stand in the way
	else: room.spot("binders", room, null, 0, Vector3(0.42, 0.31, 0.27), Vector3(-1.86, 0.75, -1.66)) # the older shelf: one block, so ask which

# ------------------------------------------------------------------ every frame
func update(dt: float) -> void:
	var on: bool = g.panels; var s := g.state; var reads: String = s.reading if s.reading != null else ""
	if card: card.visible = on; card.transform = card_home.translated_local(Vector3(0, -0.45, 0.89) * 0.026 * room.glide("phonecard", 1.0 if reads == "phonecard" else 0.0, 8, dt))
	if room.placed.has("p_parcel"): room.placed.p_parcel.visible = g.visible("p_parcel")
	if room.n.has("binder_0"):
		for i in BINDERS.size():
			var out := room.glide("binder_%d" % i, 1.0 if on and reads == Chains.BINDERS[BINDERS[i]] else 0.0, 7, dt); room._turn("binder_%d" % i, Vector3.RIGHT, TIP * out)
	# the coat goes along on its hook, and stays there until somebody puts it back
	var aside := room.glide("coataside", 1.0 if on and s.tags.get("coataside", false) else 0.0, 4, dt)
	room.n.coat.basis = room.home("coat").basis * Basis(Vector3.BACK, -0.50 * aside)
	_curl(dt, on); fog = maxf(0.0, fog - dt / 26.0)
	if mist: mist.visible = fog > 0.0; (mist.material_override as StandardMaterial3D).albedo_color.a = smoothstep(0.0, 0.7, fog)

# ------------------------------------------------------------------ paper that lets go in the heat
## Until it moves nobody can see it: it carries the very piece of wall it covers, colour, dirt and all, taken from the model.
func _loose_paper() -> void:
	if not room.n.has("shell") or sheet.is_empty(): return
	var mi: MeshInstance3D = room.n.shell; var inv := mi.global_transform; var near := []
	for k in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(k); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var ta: PackedFloat32Array = a[Mesh.ARRAY_TANGENT] if a[Mesh.ARRAY_TANGENT] else PackedFloat32Array()
		for i in range(0, ix.size(), 3):
			var p0 := inv * v[ix[i]]
			if absf(p0.x - WALL) > 0.02: continue
			var p1 := inv * v[ix[i + 1]]; var p2 := inv * v[ix[i + 2]]
			if absf(p1.x - WALL) > 0.02 or absf(p2.x - WALL) > 0.02: continue
			var q := [Vector2(p0.z, p0.y), Vector2(p1.z, p1.y), Vector2(p2.z, p2.y)]
			if maxf(q[0].x, maxf(q[1].x, q[2].x)) < PAPER.position.x or minf(q[0].x, minf(q[1].x, q[2].x)) > PAPER.end.x or maxf(q[0].y, maxf(q[1].y, q[2].y)) < PAPER.position.y or minf(q[0].y, minf(q[1].y, q[2].y)) > PAPER.end.y: continue
			var t := Vector4(0, 0, -1, 1) if ta.is_empty() else Vector4(ta[ix[i] * 4], ta[ix[i] * 4 + 1], ta[ix[i] * 4 + 2], ta[ix[i] * 4 + 3])
			near.append({q = q, uv = [uv[ix[i]], uv[ix[i + 1]], uv[ix[i + 2]]], x = [p0.x, p1.x, p2.x], t = t, k = k})
	if near.is_empty(): return
	var U := PackedVector2Array(); var X := PackedFloat32Array(); var T := []; var which := 0
	for j in NV + 1:
		for i in NU + 1:
			var p := Vector2(PAPER.end.x - PAPER.size.x * i / NU, PAPER.position.y + PAPER.size.y * j / NV); var best := {}; var off := 1e9; var w := Vector3.ZERO
			for f: Dictionary in near:
				var b := _bary(p, f.q); var o := maxf(0.0, -minf(b.x, minf(b.y, b.z)))
				if o < off: off = o; best = f; w = b
				if o == 0.0: break
			U.append(best.uv[0] * w.x + best.uv[1] * w.y + best.uv[2] * w.z); X.append(best.x[0] * w.x + best.x[1] * w.y + best.x[2] * w.z); T.append(best.t); which = best.k
	var mat := mi.get_surface_override_material(which); skin = {uv = U, x = X, t = T, mat = mat if mat else mi.mesh.surface_get_material(which)}
	paper = MeshInstance3D.new(); paper.name = "LooseLining"; paper.visible = false; room.add_child(paper)
	older = MeshInstance3D.new(); older.name = "OlderPaper"; older.visible = false; older.mesh = _picture("oldpaper", PAPER.size - Vector2(0.004, 0.004), Rect2(0.0, 0.0, 0.74, 0.82)); older.material_override = Mats.get_mat("S_finds"); older.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; room.add_child(older)
	var c := PAPER.get_center(); older.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(WALL + 0.0005, c.y, c.x))

func _bary(p: Vector2, q: Array) -> Vector3:
	var a: Vector2 = q[1] - q[0]; var b: Vector2 = q[2] - q[0]; var c: Vector2 = p - q[0]; var d := a.cross(b)
	if absf(d) < 1e-12: return Vector3(-9, -9, -9)
	var v := c.cross(b) / d; var w := a.cross(c) / d; return Vector3(1.0 - v - w, v, w)

## A flat piece of the drawn sheet. part: which part of the picture, 0 to 1 from its top left.
func _picture(name_: String, size: Vector2, part := Rect2(0, 0, 1, 1)) -> ArrayMesh:
	var r: Dictionary = sheet[name_]; var top := 1.0 - float(r.v1); var high: float = r.v1 - r.v0; var wide: float = r.u1 - r.u0; var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		s.set_normal(Vector3.BACK); s.set_uv(Vector2(r.u0 + wide * (part.position.x + part.size.x * c.x), top + high * (part.position.y + part.size.y * c.y))); s.add_vertex(Vector3((c.x - 0.5) * size.x, (0.5 - c.y) * size.y, 0))
	s.generate_tangents(); return s.commit()

func _curl(dt: float, on: bool) -> void:
	if paper == null: return
	var k := 1.0 if on and g.state.thermo >= HOT else 0.0; var c: float = room.k.get("lining", k); c = move_toward(c, k, dt / 7.0); room.k.lining = c; var now := Vector2(smoothstep(0.0, 1.0, c), breath)
	paper.visible = now.x > 0.0005 or breath > 0.00005; older.visible = paper.visible
	if not paper.visible or now.is_equal_approx(shape): return
	shape = now
	var L := PAPER.size.x; var fast := lerpf(L, 0.022, now.x); var P := PackedVector3Array(); var N := PackedVector3Array(); var T := PackedFloat32Array(); var B := PackedVector3Array(); var M := PackedVector3Array(); var bu := PackedVector2Array(); var r: Dictionary = sheet.liner
	for j in NV + 1:
		var v := float(j) / NV; var lazy := ROLL * (1.0 + 0.16 * v) # the lower end is wound tighter
		for i in NU + 1:
			var u := float(i) / NU; var s := L * u; var a := maxf(0.0, s - fast) / lazy; var along := minf(s, fast) + lazy * sin(a); var out := lazy * (1.0 - cos(a)) + 0.0011 + breath * sin(PI * u) * sin(PI * v)
			var turn := Basis(Vector3.UP, -a) # from flat on the wall, facing +x, round to its own back
			var at := Vector3(skin.x[j * (NU + 1) + i] + out, PAPER.position.y + PAPER.size.y * v, PAPER.end.x - along); var no := turn * Vector3.RIGHT; var tg: Vector4 = skin.t[j * (NU + 1) + i]; var t := turn * Vector3(tg.x, tg.y, tg.z)
			P.append(at); N.append(no); T.append_array([t.x, t.y, t.z, tg.w]); B.append(at - no * 0.0004); M.append(-no); bu.append(Vector2(lerpf(r.u0, r.u1, u), 1.0 - lerpf(r.v0, r.v1, v)))
	var fr := PackedInt32Array(); var bk := PackedInt32Array()
	for j in NV:
		for i in NU:
			var a := j * (NU + 1) + i; var b := a + 1; var c2 := a + NU + 2; var d := a + NU + 1 # i runs north, which is to the right for somebody who looks at the wall
			fr.append_array([a, c2, b, a, d, c2]); bk.append_array([a, b, c2, a, c2, d])
	var m := ArrayMesh.new(); var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TANGENT] = T; A[Mesh.ARRAY_TEX_UV] = skin.uv; A[Mesh.ARRAY_INDEX] = fr; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	A = []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = B; A[Mesh.ARRAY_NORMAL] = M; A[Mesh.ARRAY_TEX_UV] = bu; A[Mesh.ARRAY_INDEX] = bk; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	m.surface_set_material(0, skin.mat); m.surface_set_material(1, Mats.get_mat("S_finds")); paper.mesh = m

# ------------------------------------------------------------------ steam on the mirror, with a U in it that is on the other side
func _mist() -> void:
	if sheet.is_empty() or not room.n.has("mirror_glass"): return
	mist = MeshInstance3D.new(); mist.mesh = _picture("smear", Vector2.ONE * minf(room.mir_size.x, room.mir_size.y) * 0.96); var m := StandardMaterial3D.new(); m.albedo_texture = Mats.tex("S_finds_col"); m.albedo_color = Color(0.80, 0.84, 0.86, 0.0); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.6; m.metallic_specular = 0.2
	mist.material_override = m; mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mist.visible = false; room.add_child(mist); mist.transform = Transform3D(Basis(Vector3.UP, PI / 2), room.mir_mid + Vector3(0.002, 0.03, 0))
func steam() -> void: fog = 1.0

## A new night: everything back where it was, at once.
func reset() -> void: fog = 0.0; breath = 0.0; for k in ["lining", "coataside", "phonecard"]: room.k.erase(k)
