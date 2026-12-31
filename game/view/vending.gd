class_name Vending
extends Node3D
## The vending machine as you see it. The rules decide what is sold (g.state.vend). This turns the spiral, lets the thing fall and rattles the rest.
## Everything of the machine hangs under room.n.vending: x to the right, y up, z towards you, the front of the door at z = FRONT.

signal coin(at: Vector3) ## it dropped through the slot
signal relay(at: Vector3)
signal motor(on: bool, at: Vector3)
signal tipped(at: Vector3) ## it lost its footing on the shelf
signal landed(at: Vector3, heavy: float)
signal flap(at: Vector3, open: bool)
signal rattled(at: Vector3, how: float) ## the whole machine came down on its feet

const FRONT := 0.35
const TRAY := Vector3(-0.145, 0.336, 0.26)
const SLOT := Vector3(0.338, 0.865, 0.35)
const CUP := Vector3(0.285, 0.726, 0.34)
const INSIDE := 1 << 13 ## visual layer: what the machine's own lamps reach
const PANE := Rect2(-0.4205, 0.592, 0.551, 1.006)
const TURN := 0.86 ## seconds for one turn of a spiral
const TIP := 0.40 ## when half a turn has pushed it over the edge
const DOWN := 0.90 ## it is in the tray. The sound was recorded to this
const WEIGHT := {cola = 0.9, smallcan = 0.6, screwdriver = 0.8, sandwich = 0.5, chocolate = 0.35, crisps = 0.15, card = 0.08, pc_signal = 0.05}
const FALLS := ["screwdriver", "cola", "smallcan", "crisps"] ## these come to lie on their side
const SEG := {"A": 0x00f7, "B": 0x128f, "C": 0x0039, "D": 0x120f, "E": 0x00f9, "F": 0x00f1, "G": 0x00bd, "H": 0x00f6, "I": 0x1209, "J": 0x001e, "K": 0x0c70, "L": 0x0038, "M": 0x0536, "N": 0x0936, "O": 0x003f, "P": 0x00f3, "Q": 0x083f, "R": 0x08f3, "S": 0x00ed, "T": 0x1201, "U": 0x003e, "V": 0x2430, "W": 0x2836, "X": 0x2d00, "Y": 0x1500, "Z": 0x2409, "0": 0x003f, "1": 0x0006, "2": 0x00db, "3": 0x00cf, "4": 0x00e6, "5": 0x00ed, "6": 0x00fd, "7": 0x0007, "8": 0x00ff, "9": 0x00ef, "-": 0x00c0, " ": 0}

var room: Room
var power := 1.0 ## how much light the mains gives it just now
var body: Node3D
var rows := {} ## "A1" -> [node or null, ...], what is in front first
var gap := {} ## "A1" -> how far apart they stand
var turned := {} ## "A1" -> how often the spiral has gone round
var job := {}
var was := {}
var out: Node3D ## what lies in the tray
var out_id := ""
var lurk: Node3D ## the punched card behind the spiral of C4
var tilt := 0.0
var speed := 0.0
var knocks := 0
var shiver := 0.0
var flap_a := 0.0
var flap_v := 0.0
var reach := 0.0
var clock := 0.0
var said := ""
var shown := ""
var hold := 0.0 ## a message stays this long
var tube: AreaLight3D
var amber: OmniLight3D
var point: OmniLight3D
var shards := [] ## {n, v, w, down}
var rnd := RandomNumberGenerator.new()

## The materials that are its own. Before any model is dressed.
static func paint() -> void:
	var page := Mats.tex("S_vend_col"); var lit: Shader = load("res://shaders/vend_lit.gdshader")
	var logo := ShaderMaterial.new(); logo.shader = lit; logo.set_shader_parameter("page", page); logo.set_shader_parameter("tubes", 1.0); logo.set_shader_parameter("glow", 0.9)
	var keys := ShaderMaterial.new(); keys.shader = lit; keys.set_shader_parameter("page", page); keys.set_shader_parameter("glow", 0.42)
	var pane := ShaderMaterial.new(); pane.shader = load("res://shaders/vend_glass.gdshader"); pane.set_shader_parameter("marks", Mats.tex("vend_smudge"))
	var disp := ShaderMaterial.new(); disp.shader = load("res://shaders/vend_display.gdshader")
	var see := func(c: Color, rough: float, spec := 0.5) -> StandardMaterial3D:
		var m := Mats.flat(c, rough); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = spec; return m
	var clear: StandardMaterial3D = see.call(Color(0.86, 0.92, 0.95, 0.10), 0.10, 0.7); clear.cull_mode = BaseMaterial3D.CULL_DISABLED
	var poly: StandardMaterial3D = see.call(Color(0.86, 0.90, 0.93, 0.13), 0.22, 0.7)
	var glow := Mats.flat(Color(0.9, 0.93, 0.95), 0.4, 0.0, 6.0, Color(0.80, 0.90, 1.0))
	Mats.cache.merge({m_vendlogo = logo, m_vendkeys = keys, m_vendglass = pane, m_disp_vend = disp, m_vendtube = glow, m_smoke = see.call(Color(0.05, 0.042, 0.035, 0.52), 0.16), m_clear = clear, m_poly = poly, m_glassedge = see.call(Color(0.42, 0.66, 0.58, 0.72), 0.12, 0.7), m_bottle = see.call(Color(0.50, 0.72, 0.62, 0.20), 0.05, 0.6)}, true)

func build(r: Room) -> void:
	room = r; body = r.n.vending; name = "Vending"; rnd.seed = 1979
	r.add_child(self)
	for id: String in r.n:
		if id.begins_with("pr_") and id.get_slice_count("_") == 3:
			var code := id.get_slice("_", 1); var i := id.get_slice("_", 2).to_int(); var row: Array = rows.get_or_add(code, [])
			while row.size() <= i: row.append(null)
			row[i] = r.n[id]; r.n[id].set_meta("stand", r.n[id].transform)
	for code: String in rows:
		var a := -1; var za := 0.0
		for i: int in range(2, (rows[code] as Array).size()): # nobody sees the shadow of the third packet
			if rows[code][i]: for mi: MeshInstance3D in ([rows[code][i]] if rows[code][i] is MeshInstance3D else []) + rows[code][i].find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i: int in (rows[code] as Array).size(): # the pitch, from two that have not slipped
			if rows[code][i] == null or (code == "A4" and i == 0): continue
			if a >= 0: gap[code] = (za - rows[code][i].position.z) / (i - a); break
			a = i; za = rows[code][i].position.z
	var driver: Node3D = r.item("screwdriver"); rows.C3[0].add_child(driver); driver.name = "goods"; driver.position = Vector3(0, 0.003, 0); driver.rotation = Vector3(0, 0.3, 0)
	# a strip that lights evenly but draws no shadow (its own would be speckled), and a bare point that draws a clean one. They see the machine only
	for mi: MeshInstance3D in ([body] if body is MeshInstance3D else []) + body.find_children("*", "MeshInstance3D", true, false): Mats.relayer(mi, mi.layers | INSIDE)
	tube = AreaLight3D.new(); tube.area_size = Vector2(0.02, 0.92); tube.area_range = 0.95; tube.light_specular = 0.8;
	point = OmniLight3D.new(); point.omni_range = 1.15; point.omni_attenuation = 0.5; point.shadow_enabled = true; point.shadow_bias = 0.012; point.shadow_normal_bias = 0.4; point.shadow_blur = 0.0; point.light_specular = 0.0
	for l: Light3D in [tube, point]: l.light_color = Color(0.82, 0.905, 1.0); l.light_volumetric_fog_energy = 0.0; l.light_cull_mask = INSIDE; body.add_child(l)
	tube.transform = Transform3D(Basis.looking_at(Vector3(-0.30, -0.02, -0.22)), Vector3(0.136, 1.10, 0.318)); point.position = Vector3(-0.20, 1.570, 0.300)
	amber = OmniLight3D.new(); amber.light_color = Color(1.0, 0.50, 0.16); amber.omni_range = 0.42; amber.omni_attenuation = 1.2; amber.light_volumetric_fog_energy = 0.0; amber.light_specular = 0.0
	body.add_child(amber); amber.position = Vector3(0.287, 1.292, 0.405)
	lurk = r.item("pc_signal"); body.add_child(lurk); _lit(lurk); lurk.transform = _lurking()
	r.n.vend_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.g.sfx.connect(func(n: String, _a): if n == "glassbreak" and room.g.state.held == "axe": break_glass()) # the other pane breaks before you have the axe
	reset()

## A new night, or an old one read back from the disk.
func reset() -> void:
	if not body: return
	for q in shards: q.n.queue_free()
	shards.clear(); room.n.vend_glass.visible = true
	_finish(true); _tray(""); was = {}; tilt = 0.0; speed = 0.0; knocks = 0; shiver = 0.0; flap_a = 0.0; flap_v = 0.0; reach = 0.0; hold = 0.0; turned.clear()
	for code: String in rows:
		for p: Node3D in rows[code]:
			if p: p.transform = p.get_meta("stand"); p.set_meta("rest", p.get_meta("stand")); p.visible = true
	rows.C3[0].get_node("goods").visible = true
	for id: String in room.n: if id.begins_with("coil_"): room.n[id].transform = room.home(id)

func here(p: Vector3) -> Vector3: return body.global_transform * p

# ------------------------------------------------------------------ what the rules did
func update(dt: float) -> void:
	clock += dt; hold = maxf(0.0, hold - dt)
	var v: Dictionary = room.g.state.vend
	if was.is_empty(): _catch_up(v)
	if v.credit > was.credit: coin.emit(here(SLOT)); say("THANKS", 1.1)
	if v.slot != was.slot:
		if v.slot != null: vend(_code(v), v.slot)
		else: _finish(); _tray(""); hand()
	elif was.tray and not v.tray: hand()
	if v.kicks > was.kicks: rock(0.7 + 0.16 * v.kicks)
	was = {credit = v.credit, slot = v.slot, kicks = v.kicks, tray = v.tray}
	lurk.visible = room.g.panels and not room.g.state.got.has("pc_signal") and v.slot != "pc_signal"
	_vend_step(dt); _rock_step(dt); _flap_step(dt); _shard_step(dt); _light(v)
	if out == null and v.slot != null and job.is_empty(): _tray(v.slot)

## What was sold before we started looking is gone from the shelf.
func _catch_up(v: Dictionary) -> void:
	was = {credit = v.credit, slot = v.slot, kicks = v.kicks, tray = v.tray}
	for code: String in _list():
		if room.g.state.got.has(_list()[code].item) or v.slot == _list()[code].item: _advance(code, 1.0, true)
	for p in rows.get("E5", []): if p: p.visible = room.g.panels and not (p == rows.E5[0] and room.g.state.got.has("card"))
	for p in rows.get("C4", []): if p: p.visible = not room.g.panels # sold out, but for the card that got behind the spiral
	if v.slot != null: _tray(v.slot)

func _lit(o: Node) -> void: for mi: MeshInstance3D in ([o] if o is MeshInstance3D else []) + o.find_children("*", "MeshInstance3D", true, false): Mats.relayer(mi, mi.layers | INSIDE)
func _lurking() -> Transform3D: return Transform3D(Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, PI / 2 - 0.16), room.home("coil_C4").origin + Vector3(0.004, -0.012, -0.045))
func _list() -> Dictionary: return Codes.VEND.merged(Codes.VEND_LATER)
func _code(v: Dictionary) -> String:
	if v.slot == "pc_signal": return "C4" # what hung behind the empty spiral
	if _list().has(v.sel) and _list()[v.sel].item == v.slot: return v.sel
	for c: String in _list(): if _list()[c].item == v.slot: return c
	return ""

# ------------------------------------------------------------------ one sale
## Turn the spiral of `code` once, and let its front one fall. `id` is what the rules say comes out.
func vend(code: String, id: String) -> void:
	_finish(); _tray("")
	var it: Node3D = null
	if rows.has(code) and rows[code].size() and rows[code][0]: it = rows[code][0]
	if code == "C3" and it: it = it.get_node("goods")
	if id == "pc_signal":
		it = room.item(id); body.add_child(it); _lit(it); it.set_meta("own", true); it.transform = _lurking()
	job = {code = code, id = id, t = 0.0, it = it, stage = 0, from = body.global_transform.affine_inverse() * it.global_transform if it else Transform3D(), spin = rnd.randf_range(-0.5, 0.5)}
	say("WAIT", 0.9)

## How it comes to lie in the tray.
func lie(id: String) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(0, 0.6, 1.3 if id in FALLS else (1.45 if id == "chocolate" else 0.0))), TRAY + Vector3(0.05 if id in FALLS else 0.0, {cola = 0.034, smallcan = 0.028, crisps = 0.022, screwdriver = 0.015, chocolate = 0.032}.get(id, 0.003), 0.0))

func _vend_step(dt: float) -> void:
	if job.is_empty(): return
	var t0: float = job.t; job.t += dt; var t: float = job.t; var code: String = job.code
	if t0 == 0.0: relay.emit(here(Vector3(0.28, 1.1, 0.2))); motor.emit(true, _behind(code))
	var turn := smoothstep(0.03, TURN, t) * 0.35 + clampf((t - 0.03) / (TURN - 0.03), 0.0, 1.0) * 0.65
	if t0 < TURN:
		_coil(code, turned.get(code, 0) + turn); _advance(code, turn)
		if t >= TURN: motor.emit(false, _behind(code)); turned[code] = turned.get(code, 0) + 1
	var it: Node3D = job.it
	if it and t < DOWN + 0.30: _drop(it, t)
	if job.stage == 0 and t >= TIP: job.stage = 1; tipped.emit(here(job.from.origin))
	if job.stage == 1 and t >= DOWN:
		job.stage = 2; landed.emit(here(TRAY), WEIGHT.get(job.id, 0.4)); flap_v += 1.6 * WEIGHT.get(job.id, 0.4) + 0.3; shiver = maxf(shiver, 0.25 * WEIGHT.get(job.id, 0.4)); say("TAKE IT", 2.2)
	if t >= DOWN + 0.30: _finish()

## Pushed to the edge, over it, down behind the glass, one bounce.
func _drop(it: Node3D, t: float) -> void:
	var a: Transform3D = job.from; var b := lie(job.id); var x := a; var push: float = gap.get(job.code, 0.06)
	if t < TIP: x.origin.z += push * 0.62 * smoothstep(0.0, TIP, t)
	else:
		var edge := a.origin + Vector3(0, 0, push * 0.62); var q := (t - TIP) / (DOWN - TIP); var lean := minf(1.0, q / 0.34)
		if q < 0.34: # it tips about its foot
			var th := 0.95 * lean * lean; x.basis = Basis(Vector3.RIGHT, th) * a.basis; x.origin = edge + Vector3(0, -0.012 * lean, 0.018 * lean)
		else:
			var f := minf(1.0, (q - 0.34) / 0.66); var from := Transform3D(Basis(Vector3.RIGHT, 0.95) * a.basis, edge + Vector3(0, -0.012, 0.018)); var y := lerpf(from.origin.y, b.origin.y, f * f * 0.80 + f * 0.20)
			x.basis = Basis(Vector3.UP, job.spin * sin(f * PI)) * Basis(from.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), f)); x.origin = Vector3(lerpf(from.origin.x, b.origin.x, smoothstep(0.55, 1.0, f)), y, lerpf(from.origin.z, b.origin.z, smoothstep(0.3, 1.0, f)))
			if t > DOWN: var h := (t - DOWN) / 0.30; var up := sin(minf(1.0, h * 1.55) * PI) if h < 0.645 else 0.25 * sin((h - 0.645) / 0.355 * PI); x = b; x.origin.y += 0.020 * up * (1.2 - WEIGHT.get(job.id, 0.4) * 0.5); x.basis = Basis(Vector3.BACK, 0.10 * up * signf(job.spin)) * b.basis
	it.global_transform = body.global_transform * x

func _finish(quiet := false) -> void:
	if job.is_empty(): return
	var it: Node3D = job.it; var code: String = job.code
	if job.t < TURN and not quiet: motor.emit(false, _behind(code)); turned[code] = turned.get(code, 0) + 1; _coil(code, turned[code]); _advance(code, 1.0)
	if it: it.visible = false; if it.has_meta("own"): it.queue_free()
	for p: Node3D in rows.get(code, []): if p: p.set_meta("rest", p.transform)
	var id: String = job.id; job = {}
	if not quiet and room.g.state.vend.slot == id: _tray(id)

func _behind(code: String) -> Vector3: return here(room.home("coil_" + code).origin + Vector3(0, 0, -0.44)) if room.n.has("coil_" + code) else here(Vector3.ZERO)
func _coil(code: String, turns: float) -> void: if room.n.has("coil_" + code): room.n["coil_" + code].transform = room.home("coil_" + code) * Transform3D(Basis(Vector3.BACK, fposmod(turns, 1.0) * TAU), Vector3.ZERO)
func _advance(code: String, by: float, gone := false) -> void:
	var row: Array = rows.get(code, [])
	for i in row.size():
		var p: Node3D = row[i]
		if p == null: continue
		if i == 0:
			if gone and code == "C3": p.get_node("goods").visible = false
			elif gone: p.visible = false
			continue
		var r: Transform3D = p.get_meta("rest", p.get_meta("stand")); p.transform = Transform3D(Basis(Vector3.UP, 0.05 * sin(by * 9.0 + i)) * r.basis, r.origin + Vector3(0, 0, gap.get(code, 0.06) * by))
		if gone: p.set_meta("rest", p.transform)

func _tray(id: String) -> void:
	if out: out.queue_free(); out = null
	out_id = id
	if id: out = room.item(id); room.n.vending.add_child(out); out.transform = lie(id)

# ------------------------------------------------------------------ knocks
## Somebody pushed it. It leans out from the wall and comes back down on its feet; whatever stands inside has moved a little.
func rock(amount: float) -> void: speed += 0.36 * amount; knocks += 1

func _rock_step(dt: float) -> void:
	if tilt > 0.0 or speed > 0.0:
		tilt += speed * dt; speed -= 2.6 * dt
		if tilt <= 0.0:
			tilt = 0.0; var hit := -speed; rattled.emit(here(Vector3(0, 0, FRONT)), hit); shiver = maxf(shiver, minf(1.0, hit * 2.2)); _stir(hit); speed = hit * 0.34 if hit > 0.10 else 0.0
		var foot := Vector3(0, 0, FRONT - 0.03); body.transform = room.home("vending") * Transform3D(Basis(), foot) * Transform3D(Basis(Vector3.RIGHT, tilt), Vector3.ZERO) * Transform3D(Basis(), -foot)
	if shiver > 0.0:
		shiver = maxf(0.0, shiver - dt * 1.9)
		for code: String in rows:
			for i: int in rows[code].size():
				var p: Node3D = rows[code][i]
				if p and not (job and job.code == code): var r: Transform3D = p.get_meta("rest", p.get_meta("stand")); var f := 31.0 + i * 3.1 + code.unicode_at(1); p.transform = Transform3D(Basis(Vector3.RIGHT, 0.10 * shiver * shiver * sin(clock * f)) * r.basis, r.origin)

func _stir(hit: float) -> void:
	for code: String in rows:
		for i: int in rows[code].size():
			var p: Node3D = rows[code][i]
			if p == null or (job and job.code == code): continue
			var r: Transform3D = p.get_meta("rest", p.get_meta("stand")); var k := minf(1.0, hit * 2.0)
			if code == "A4" and i == 0: r = Transform3D(Basis(Vector3.RIGHT, 0.035 * k) * r.basis, r.origin + Vector3(0.001, -0.0035, 0.0005) * k) # not this time either
			else: r = Transform3D(Basis(Vector3.UP, rnd.randf_range(-0.10, 0.10) * k) * r.basis, r.origin + Vector3(rnd.randf_range(-0.0015, 0.0015), 0, rnd.randf_range(-0.0005, 0.0020)) * k)
			p.set_meta("rest", r)

# ------------------------------------------------------------------ the flap
## A hand goes in.
func hand() -> void: reach = 0.55; flap.emit(here(Vector3(-0.145, 0.47, FRONT)), true)

func _flap_step(dt: float) -> void:
	var had := reach > 0.0; reach = maxf(0.0, reach - dt); var ajar := 0.16 if out else 0.0
	if had and reach == 0.0: flap.emit(here(Vector3(-0.145, 0.47, FRONT)), false)
	var want := 1.05 if reach > 0.18 else ajar; flap_v += ((want - flap_a) * 170.0 - flap_v * 13.0) * minf(dt, 0.033); flap_a += flap_v * minf(dt, 0.033)
	if flap_a < ajar * 0.0: flap_a = 0.0; flap_v = absf(flap_v) * 0.3
	room.n.vendtray.transform = room.home("vendtray") * Transform3D(Basis(Vector3.RIGHT, flap_a), Vector3.ZERO)

# ------------------------------------------------------------------ the glass
## Cracks run out from where it was hit. The pieces that sit in the frame stay there, most of them.
func break_glass(at := Vector2(-0.12, 1.16)) -> void:
	if shards.size(): return
	room.n.vend_glass.visible = false; var n := 15; var rays := []; var far := []; var rings := []
	for i in n: var a := (i + rnd.randf_range(-0.32, 0.32)) * TAU / n; var d := Vector2.from_angle(a); rays.append(d); far.append(minf(((PANE.end.x if d.x > 0 else PANE.position.x) - at.x) / (d.x if absf(d.x) > 0.001 else 0.001), ((PANE.end.y if d.y > 0 else PANE.position.y) - at.y) / (d.y if absf(d.y) > 0.001 else 0.001)))
	for k in 3:
		var ring := []
		for i in n: ring.append(at + rays[i] * minf([0.05, 0.13, 0.27][k] * rnd.randf_range(0.7, 1.35), far[i] * [0.25, 0.5, 0.76][k]))
		rings.append(ring)
	for i in n:
		var j := (i + 1) % n; var e0: Vector2 = at + rays[i] * far[i]; var e1: Vector2 = at + rays[j] * far[j]; _shard([at, rings[0][i], rings[0][j]], false)
		for k in 2: _shard([rings[k][i], rings[k + 1][i], rings[k + 1][j], rings[k][j]], false)
		var last := [rings[2][i], e0]
		if absf(e0.x - e1.x) > 0.002 and absf(e0.y - e1.y) > 0.002: last.append(Vector2(e0.x if is_equal_approx(e0.x, PANE.position.x) or is_equal_approx(e0.x, PANE.end.x) else e1.x, e0.y if is_equal_approx(e0.y, PANE.position.y) or is_equal_approx(e0.y, PANE.end.y) else e1.y))
		last.append_array([e1, rings[2][j]]); _shard(last, rnd.randf() < 0.62)

func _shard(p: Array, stays: bool) -> void:
	var c := Vector2.ZERO; for q: Vector2 in p: c += q / p.size()
	var st := SurfaceTool.new(); var im := ArrayMesh.new(); var uv := func(q: Vector2) -> Vector2: return Vector2((q.x - PANE.position.x) / PANE.size.x, 1.0 - (q.y - PANE.position.y) / PANE.size.y)
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [1.0, -1.0]:
		for i in range(1, p.size() - 1):
			for q: Vector2 in ([p[0], p[i + 1], p[i]] if side > 0 else [p[0], p[i], p[i + 1]]): st.set_normal(Vector3(0, 0, side)); st.set_uv(uv.call(q)); st.add_vertex(Vector3(q.x - c.x, q.y - c.y, side * 0.002))
	st.commit(im); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in p.size():
		var a: Vector2 = p[i] - c; var b: Vector2 = p[(i + 1) % p.size()] - c; var nn := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		for q: Vector3 in [Vector3(a.x, a.y, 0.002), Vector3(b.x, b.y, -0.002), Vector3(b.x, b.y, 0.002), Vector3(a.x, a.y, 0.002), Vector3(a.x, a.y, -0.002), Vector3(b.x, b.y, -0.002)]: st.set_normal(nn); st.add_vertex(q)
	st.commit(im); var o := MeshInstance3D.new(); o.mesh = im; o.set_surface_override_material(0, Mats.get_mat("m_vendglass")); o.set_surface_override_material(1, Mats.get_mat("m_glassedge")); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.layers = 1 | INSIDE; body.add_child(o); o.position = Vector3(c.x, c.y, FRONT - 0.012)
	shards.append({n = o, v = Vector3.ZERO if stays else Vector3(rnd.randf_range(-0.35, 0.35), rnd.randf_range(-0.3, 0.5), rnd.randf_range(0.15, 1.1)), w = Vector3(rnd.randf_range(-7, 7), rnd.randf_range(-4, 4), rnd.randf_range(-5, 5)), down = stays, wait = rnd.randf_range(0.0, 0.10) + maxf(0.0, c.distance_to(Vector2(-0.12, 1.16)) - 0.15) * 0.5})

func _shard_step(dt: float) -> void:
	for q in shards:
		if q.down: continue
		q.wait -= dt
		if q.wait > 0.0: continue
		q.v.y -= 9.8 * dt; q.n.position += q.v * dt; q.n.rotation += q.w * dt
		if q.n.position.y < 0.004: q.down = true; q.n.transform = Transform3D(Basis(Vector3.UP, rnd.randf() * TAU) * Basis(Vector3.RIGHT, -PI / 2 + rnd.randf_range(-0.05, 0.05)), Vector3(q.n.position.x, rnd.randf_range(0.004, 0.009), q.n.position.z))

# ------------------------------------------------------------------ light and letters
func say(text: String, secs: float) -> void: said = text; hold = secs

func _light(v: Dictionary) -> void:
	var hum := power * (1.0 + 0.015 * sin(clock * 61.0)); tube.light_energy = 0.62 * hum; point.light_energy = 0.46 * hum; for l: Light3D in [tube, point]: l.visible = power > 0.01
	amber.light_energy = 0.050 * power
	(Mats.get_mat("m_vendlogo") as ShaderMaterial).set_shader_parameter("glow", 0.9 * hum); (Mats.get_mat("m_vendkeys") as ShaderMaterial).set_shader_parameter("glow", 0.42 * power); (Mats.get_mat("m_vendglass") as ShaderMaterial).set_shader_parameter("glow", 0.30 * hum); (Mats.get_mat("m_disp_vend") as ShaderMaterial).set_shader_parameter("power", power)
	var tm: StandardMaterial3D = Mats.get_mat("m_vendtube"); tm.emission_energy_multiplier = 6.0 * hum
	var sel := String(v.sel)
	for c in "ABCDEF123456": var key: Node3D = room.n["vk_" + c]; if key is MeshInstance3D: key.set_instance_shader_parameter("lit", 1.9 if sel.contains(c) else 1.0)
	var text := sel if sel else (said if hold > 0.0 else ("%d CR" % v.credit if v.credit else ("COIN" if fmod(clock, 9.0) < 6.0 else "ONE COIN")))
	if text != shown: shown = text; _spell(text)

func _spell(text: String) -> void:
	var c := PackedInt32Array(); c.resize(8); var left := (8 - text.length()) / 2
	for i in 8: c[i] = SEG.get(text[i - left], 0) if i >= left and i - left < text.length() else 0
	(Mats.get_mat("m_disp_vend") as ShaderMaterial).set_shader_parameter("cells", c)
