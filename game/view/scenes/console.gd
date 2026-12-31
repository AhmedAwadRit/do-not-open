extends RefCounted
## The Console: lamps, colours, roman numbers, the year, the tube. The desk plays first, the room answers.
const K := preload("res://view/scenes/buttons.gd") ## its helpers
const M := preload("res://view/scenes/machines.gd")
var st: Stage
const MX := Vector3(-0.89, 0.844, -1.204) ## middle of the forty-nine lamps
const GLASS := Vector3(-0.05, 1.528, -1.746)

# ------------------------------------------------------------------ helpers
## A black glass that shows what stands in front of it, the right way round
static func _mirror(s: Stage, at: Vector3, size: Vector2, tone: Color, amb := 0.05) -> StandardMaterial3D:
	var v := K._view(s, Vector2i(int(size.x * 620), int(size.y * 620)), Transform3D(), 60.0, amb, Color.BLACK, 1 | 2 | Chamber.OWN); var m := K._glass(v, tone); m.uv1_scale = Vector3(-1, 1, 1); m.uv1_offset = Vector3(1, 0, 0); m.texture_repeat = true; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; K._quad(s, m, size, at); var c: Camera3D = v.get_node("Cam")
	s.every(func(_t: float, _d: float) -> void: var e := s.base.origin; var d := maxf(0.05, e.z - at.z); c.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(e.x, e.y, at.z - d)); c.set_frustum(size.y, Vector2(e.x - at.x, at.y - e.y), d, 12.0))
	return m
## Cloth hung over something: a grid with folds that can breathe. hole(u, v) true: nothing there
static func _cloth(s: Stage, m: Material, w: float, h: float, hole: Callable, into: Node3D, seed_ := 0.0) -> MeshInstance3D:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var nx := 36; var ny := 56
	var p := func(i: int, j: int) -> Vector3: var u := float(i) / nx; var v := float(j) / ny; return Vector3((u - 0.5) * w, v * h, 0.016 * sin(u * 23.0 + seed_ + v * 2.0) * (1.1 - v) + 0.010 * sin(v * 17.0 + u * 5.0 + seed_) - 0.05 * pow(absf(u - 0.5) * 2.0, 6.0))
	for j in ny:
		for i in nx:
			if hole.call((i + 0.5) / nx, (j + 0.5) / ny): continue
			for q: Array in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]: t.set_uv(Vector2((i + q[0]) / float(nx) * w, (j + q[1]) / float(ny) * h)); t.add_vertex(p.call(i + q[0], j + q[1]))
	t.index(); t.generate_normals(); t.generate_tangents(); return s.D._mesh(t.commit(), m, Vector3.ZERO, Vector3.ZERO, into)
static func _group(s: Stage, into: Node3D, at := Vector3.ZERO, rot := Vector3.ZERO) -> Node3D: var o := s.D.node(); o.reparent(into, false); o.position = at; o.rotation = rot; return o
## Moves a piece of a place out of the way, with the solid box that stands for it
static func _aside(c: Node3D, from: Vector3, by: Vector3) -> void:
	for o in c.get_children():
		if o is Node3D and Vector2(o.position.x - from.x, o.position.z - from.z).length() < 0.12: o.position += by
	var b := c.get_node_or_null("hard") as StaticBody3D
	if b:
		for o in b.get_shape_owners():
			var x := b.shape_owner_get_transform(o)
			if Vector2(x.origin.x - from.x, x.origin.z - from.z).length() < 0.28: x.origin += by; b.shape_owner_set_transform(o, x)
## How strongly one of the scene's lamps shines back from glass and metal, until the scene is over
static func _matte(s: Stage, i: int, v: float) -> void: var l := s.room.light_fx[i]; var was := l.light_specular; l.light_specular = v; s.undo.append(func() -> void: l.light_specular = was)
static func _people(c: Node) -> Array: return c.find_children("*", "Node3D", true, false).filter(func(x: Node) -> bool: return x is Person)

# ------------------------------------------------------------------ the endings
## Forty-nine lamps, forty-nine windows. She lets the bus go.
func allon() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._power(st, "console", true); var all := []; all.resize(49); all.fill(true); K._state(st, "matrix", all); st.dim(0.15, 0.8); st.light(0, Color(0.35, 1.0, 0.5), 0.5, MX + K.UPN * 0.3)
	st.move(MX + K.UPN * 0.44, MX, 1.2); var pl := K._empty(st); st.room.visible = true; var c: Chamber = pl.c; c.position = Vector3(0, 0, 70)
	c.box(Chamber.tile("brick", Color(0.10, 0.09, 0.10), 0.9, 0.3), Vector3(10.6, 19.5, 6), Vector3(0, 9.75, -29)); c.box(Mats.flat(Color(0.05, 0.05, 0.06), 0.9), Vector3(11.0, 0.4, 6.4), Vector3(0, 19.6, -29)); c.box(Mats.flat(Color(0.03, 0.03, 0.035), 0.9), Vector3(1.6, 2.4, 0.1), Vector3(0, 1.2, -25.98))
	for q: Array in [[-13.5, 9.0, 9.0, -31.0], [13.0, 12.5, 8.5, -33.0], [-23.5, 13.0, 10.0, -36.0], [22.5, 8.0, 9.0, -30.0]]: c.box(Mats.flat(Color(0.018, 0.020, 0.028), 0.95), Vector3(q[2], q[1], 6), Vector3(q[0], q[1] / 2, q[3]))
	var wins := []; var glow := Chamber.glows(Color(0.36, 1.0, 0.55), 2.4); var frame := Mats.flat(Color(0.02, 0.022, 0.02), 0.8); var man := Mats.flat(Color(0.004, 0.006, 0.005), 1.0)
	for r in 7:
		for k in 7:
			var p := Vector3((k - 3) * 1.26, 4.0 + (6 - r) * 2.05, -25.98); var b := c.box(glow, Vector3(0.86, 1.36, 0.02), p); c.box(frame, Vector3(0.04, 1.36, 0.05), p + Vector3(0.0 if (r + k) % 3 else 0.2, 0, 0.02)); var o := c.person("guard" if (r * 3 + k) % 4 else "relief", p + Vector3(0.10 * sin(r * 5.0 + k * 3.0), -1.02, 0.05), 0.0, "", 0.92, 0); o.carve(man, Color.BLACK); o.scale.z = 0.05; o.freeze(); b.visible = false; o.visible = false; wins.append([b, o])
		await st.wait(0.03)
	c.box(Chamber.surf("concrete", Color("#23262b"), {wet = 1.0, gloss = 0.3}), Vector3(70, 0.1, 40), Vector3(0, -0.05, -20)); c.box(Chamber.surf("concrete", Color("#3a3d42"), {wet = 0.8}), Vector3(70, 0.14, 6.0), Vector3(0, 0.0, -5.0)); var pole := Mats.flat(Color(0.05, 0.05, 0.06), 0.5, 0.5); c.cyl(pole, 0.045, 5.0, Vector3(3.0, 2.5, -6.0)); c.cyl(pole, 0.03, 1.1, Vector3(2.5, 4.95, -6.0), Vector3(0, 0, PI / 2)); c.ball(Chamber.glows(Color(1.0, 0.72, 0.40), 6.0), 0.12, Vector3(2.0, 4.86, -6.0), Vector3(1.6, 0.6, 1.0))
	var street := c.lamp(Color(1.0, 0.70, 0.38), 5.0, Vector3(2.0, 4.6, -6.0), 9.0, true); street.light_size = 0.1; c.cyl(pole, 0.03, 2.7, Vector3(-1.35, 1.35, -7.3)); c.box(Mats.flat(Color(0.55, 0.05, 0.05), 0.4, 0, 0.25, Color(0.8, 0.1, 0.08)), Vector3(0.46, 0.46, 0.03), Vector3(-1.35, 2.55, -7.3)); c.write("NIGHT\n11", Vector3(-1.35, 2.55, -7.28), 0.13, Color(1, 1, 0.95), 0.0, 1.6); var green := c.lamp(Color(0.35, 1.0, 0.55), 0.0, Vector3(0, 9, -21), 16.0)
	var her := c.person("commuter", Vector3(0.45, 0.07, -7.4), PI + 0.10, "", 1.0, 1); her.look_at_point(c.global_transform * Vector3(0, 6, -26)); var drops := []
	for i in 260: drops.append(Vector3(randf_range(-8, 8), randf_range(0, 9), randf_range(-14, -2)))
	var dm := BoxMesh.new(); dm.size = Vector3(0.006, 0.34, 0.006); var rain := MultiMesh.new(); rain.transform_format = MultiMesh.TRANSFORM_3D; rain.mesh = dm; rain.instance_count = drops.size(); var ro := MultiMeshInstance3D.new(); ro.multimesh = rain; ro.material_override = Mats.flat(Color(0.35, 0.40, 0.46), 0.2, 0, 0.35, Color(0.6, 0.66, 0.72)); c.add_child(ro)
	st.every(func(_t: float, d: float) -> void: for i in drops.size(): var p: Vector3 = drops[i]; p.y -= 11.0 * d; p.y += 9.0 if p.y < 0.0 else 0.0; drops[i] = p; rain.set_instance_transform(i, Transform3D(Basis(), p)))
	# the bus
	var bus := c.node(Vector3(34, 0, -12.6)); var red := Mats.flat(Color(0.34, 0.03, 0.03), 0.25, 0.1); var warm := Chamber.glows(Color(1.0, 0.80, 0.50), 2.0); c.box(red, Vector3(9.4, 1.15, 2.4), Vector3(0, 0.98, 0), Vector3.ZERO, bus); c.box(red, Vector3(9.4, 0.42, 2.4), Vector3(0, 2.86, 0), Vector3.ZERO, bus); c.box(warm, Vector3(9.2, 1.12, 2.1), Vector3(0, 2.1, 0), Vector3.ZERO, bus)
	for i in 8: c.box(red, Vector3(0.10, 1.14, 2.42), Vector3(-4.65 + i * 1.33, 2.1, 0), Vector3.ZERO, bus)
	for x: float in [-3.1, 3.0]: c.cyl(Mats.flat(Color(0.02, 0.02, 0.02), 0.8), 0.48, 2.5, Vector3(x, 0.48, 0), Vector3(PI / 2, 0, 0), -1, bus)
	c.write("11   LAST BUS", Vector3(-0.2, 2.86, 1.215), 0.30, Color(1.0, 0.82, 0.35), 0.0, 2.2, bus); c.box(Chamber.glows(Color(1.0, 0.95, 0.8), 7.0), Vector3(0.05, 0.16, 0.30), Vector3(-4.72, 0.85, 0.8), Vector3.ZERO, bus); c.box(Chamber.glows(Color(1.0, 0.06, 0.04), 6.0), Vector3(0.05, 0.22, 0.24), Vector3(4.72, 0.95, 0.9), Vector3.ZERO, bus); var bl := c.lamp(Color(1.0, 0.80, 0.50), 2.2, Vector3.ZERO, 6.0); bl.reparent(bus, false); bl.position = Vector3(-1.1, 2.0, 2.2)
	c.box(warm, Vector3(1.1, 2.0, 0.02), Vector3(-1.1, 1.42, 1.205), Vector3.ZERO, bus); var leaves := []; for s: float in [-1.0, 1.0]: var lf := c.box(red, Vector3(0.55, 2.0, 0.04), Vector3(-1.1 + s * 0.275, 1.42, 1.23), Vector3.ZERO, bus); c.box(Mats.flat(Color(0.5, 0.36, 0.2), 0.1, 0, 0.8, Color(1.0, 0.8, 0.5)), Vector3(0.36, 1.2, 0.045), Vector3(0, 0.25, 0.002), Vector3.ZERO, lf); leaves.append([lf, s])
	st.mark("reveal"); st.move(MX + K.UPN * 0.26, MX, 0.5, Stage.IN); await st.wait(0.45)
	var O := c.position; st.room.visible = false; st.snd.rain = true; st.fov = -20.0; st.base = Stage.look(O + Vector3(0.0, 1.55, 0.2), O + Vector3(0.0, 7.4, -26)); st.move(O + Vector3(0.0, 1.62, -0.7), O + Vector3(0.0, 7.0, -26), 9.0, Stage.LIN); await st.wait(0.5)
	for r in 7:
		for k in 7: wins[(6 - r) * 7 + k][0].visible = true; wins[(6 - r) * 7 + k][1].visible = true
		K._snd(st, "contactor", -4, 0.9 + 0.03 * r, O + Vector3(0, 5, -20)); green.light_energy = 0.35 * (r + 1); await st.wait(0.24)
	st.mark("key"); await st.wait(0.7); K._snd(st, "rumble", -6, 1.2, O + Vector3(6, 1, -11)); await st.tw(1.9, func(k: float) -> void: bus.position.x = 30.0 - 28.6 * k, Stage.OUT); await st.tw(0.45, func(k: float) -> void: for q: Array in leaves: q[0].position.x = -1.1 + q[1] * (0.275 + 0.50 * k)); st.mark("peak"); await st.wait(1.55)
	await st.tw(0.32, func(k: float) -> void: for q: Array in leaves: q[0].position.x = -1.1 + q[1] * (0.775 - 0.50 * k)); await st.wait(0.12); await st.tw(2.5, func(k: float) -> void: bus.position.x = 1.4 - 26.0 * k, Stage.IN); st.mark("resolve"); await st.wait(1.5)

## You draw a door. The big one makes itself as narrow as your drawing.
func drawadoor() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._power(st, "console", true); var pic := "".join(GameRules._Codes.PICTURES.drawadoor); var m := []; m.resize(49); m.fill(false); K._state(st, "matrix", m); st.dim(0.35, 0.8); st.light(0, Color(0.35, 1.0, 0.5), 0.35, MX + Vector3(0.1, 0.25, 0.15)); st.load_set("lampdoor")
	st.move(Vector3(-1.02, 1.12, -0.86), MX, 1.0); await st.wait(0.35)
	for i in 49:
		if pic[i] != "#": continue
		var now: Array = st.g.state.matrix.duplicate(); now[i] = true; st.g.state.matrix = now; K._snd(st, "click", -5, 1.0 + 0.01 * i, MX); await st.wait(0.05)
	st.mark("reveal"); await st.wait(0.5); K._snd(st, "groan", -4, 0.8, Stage.DOOR); K._snd(st, "bolt", -2); st.light(1, Color(1.0, 0.90, 0.74), 0.8, Vector3(-0.5, 2.1, 0.4)); st.later(0.7, func() -> void: st.swing(1.95, 1.3); st.sfx("creak")); await st.move(Vector3(0.02, 1.55, 0.35), Vector3(0, 1.10, 4.6), 1.5); st.spot_k = 0.6
	var steel := Chamber.surf("sheet", Color("#2c3a32"), {metal = 0.6, gloss = 0.2}); var ps := []; for s: float in [-1.0, 1.0]: ps.append([st.D.box(steel, Vector3(0.62, 1.90, 0.035), Vector3(s * 0.90, 0.995, 4.90)), s]); st.D.box(Mats.flat(Color(0.42, 0.46, 0.42), 0.7, 0.2), Vector3(0.012, 1.90, 0.045), Vector3(-s * 0.305, 0, 0), Vector3.ZERO, ps[-1][0])
	await st.move(Vector3(0.0, 1.38, 3.10), Vector3(0, 1.05, 4.9), 1.3); st.mark("key"); var gap := func(a0: float, a1: float, dur: float) -> void: st.tw(dur, func(k: float) -> void: for q: Array in ps: q[0].position.x = q[1] * lerpf(a0, a1, k))
	gap.call(0.90, 0.74, 0.8); st.shake = 0.08; await st.wait(1.1); gap.call(0.74, 0.56, 0.7); st.shake = 0.10; await st.wait(0.9); gap.call(0.56, 0.375, 1.7)
	await st.move(Vector3(0.0, 1.32, 5.05), Vector3(0.12, 1.28, 6.5), 2.15, Stage.IN, 0.0); st.mark("peak")
	# you fit. Behind you it makes itself narrower still
	var warm := st.light(1, Color(1.0, 0.80, 0.54), 1.5, Vector3(-0.10, 1.85, 3.70)); _matte(st, 1, 0.2); st.light(2, Color(1.0, 0.90, 0.72), 2.2, Vector3(-0.2, 2.0, 0.2)); st.room.dim = 1.0; st.spot_k = 0.2; st.fov = -24.0; st.base = Stage.look(Vector3(0.0, 1.34, 5.62), Vector3(0.0, 1.22, 2.0)); st.move(Vector3(0.0, 1.36, 5.95), Vector3(0.0, 1.22, 2.0), 3.6, Stage.OUT)
	await st.wait(0.7); gap.call(0.375, 0.325, 1.7); K._snd(st, "scrape", -8, 0.6, Vector3(0, 1.0, 4.9)); await st.wait(1.7); st.mark("resolve"); st.tw(1.2, func(k: float) -> void: warm.light_energy = 1.5 - 0.5 * k); await st.wait(1.1)


## A cross under your feet, and what it is for. High up, something stops swinging. Over you.
func xmarks() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._power(st, "lights", true); K._state(st, "light_switch", true); st.dim(0.40, 0.3); M._tube(st, Stage.look(Vector3(1.30, 2.35, 0.95), Vector3(-0.05, 0.45, -0.32)), "CAM 1  FLOOR"); var x := st.D.node(Vector3(0.10, 0, -0.30)); var g := Mats.flat(Color(0.1, 0.4, 0.2), 0.6, 0, 1.0, Color(0.4, 1.0, 0.55)); g.emission_energy_multiplier = 0.0; for s: float in [-1.0, 1.0]: st.D.box(g, Vector3(0.125, 0.006, 1.7), Vector3(0, 0.026, 0), Vector3(0, s * PI / 4, 0), x)
	var gl := st.light(0, Color(0.4, 1.0, 0.55), 0.0, Vector3(0.1, 0.35, -0.3)); var q := {x = 0.10, swing = 0.0, dark = 0.0, ph = 0.0}; q.stay = false; st.every(func(_t: float, d: float) -> void: q.x = lerpf(q.x, 0.22 if q.stay else st.base.origin.x, 1.0 - exp(-d * 3.2)); x.position.x = q.x; gl.position.x = q.x)
	st.room.k.chair = Vector2(1.15, 0.55); st.undo.append(func() -> void: st.room.k.chair = Vector2(0.12, -0.55)); st.tw(1.0, func(k: float) -> void: st.fov = -16.0 * k); await st.move(Vector3(0.10, 1.55, -0.34), GLASS, 1.0); K._snd(st, "contactor", -2); await st.tw(0.25, func(k: float) -> void: g.emission_energy_multiplier = 3.2 * k; gl.light_energy = 1.1 * k); st.mark("reveal"); await st.wait(0.6)
	K._snd(st, "step_concrete", -4, 1.0, Vector3(-0.3, 0, -0.3)); await st.move(Vector3(-0.42, 1.55, -0.34), GLASS + Vector3(-0.05, 0, 0), 0.9); await st.wait(0.55); K._snd(st, "step_concrete", -4, 1.0, Vector3(0.3, 0, -0.3)); await st.move(Vector3(0.22, 1.55, -0.34), GLASS, 0.7); await st.wait(0.45)
	# it is really there: you stand in the middle of it
	var me := st.D.person("guard", Vector3(0.22, 0, -0.13), PI, "", 1.0, 2); q.stay = true; var face := me.meshes.filter(func(m: MeshInstance3D) -> bool: return ["Head", "Hair", "Eye", "Lash", "Cornea", "Teeth", "Mouth", "Tongue"].any(func(n: String) -> bool: return m.name.begins_with(n))); for m: MeshInstance3D in face: m.visible = false
	st.tw(0.8, func(k: float) -> void: st.fov = -16.0 + 26.0 * k); await st.move(Vector3(0.22, 1.60, -0.45), Vector3(0.22, 0.0, -0.66), 0.9); await st.wait(1.0)
	# the lamp swings, and something passes over it, up where the ceiling should be
	var home := K._home(st, "bulb_flex"); var bulb := Vector3(-0.1, 1.94, 0.12); var ends := [0.02, 0.72, 1.46, 2.26, 3.12]; var p := {t = -1.0}
	st.every(func(_t: float, d: float) -> void:
		if p.t < 0.0: return
		p.t += d; var t := minf(p.t, 3.55); var ph := 0.0; var n := 4
		for i in 4: if t < ends[i + 1]: n = i; break
		ph = (n + (clampf((t - ends[n]) / (ends[n + 1] - ends[n]), 0.0, 1.0) if n < 4 else 0.30 * (t - 3.12) / 0.43)) * PI; q.a = 0.40 * cos(ph); st.room.n.bulb_flex.set_meta("home", home * Transform3D(Basis(Vector3.BACK, q.a), Vector3.ZERO)); st.room.dim = 1.0 - 0.86 * exp(-pow(sin(ph + 1.35) * 2.6, 2.0)) * smoothstep(0.7, 1.6, t))
	st.later(0.55, func() -> void: me.visible = false); st.tw(0.9, func(k: float) -> void: st.fov = 10.0 - 4.0 * k); st.later(0.55, func() -> void: st.room.k.bulb_kick = 0.0; st.tw(0.35, func(k: float) -> void: st.room.n.bulb_flex.set_meta("home", home * Transform3D(Basis(Vector3.BACK, -0.40 * k), Vector3.ZERO)))); await st.move(Vector3(0.24, 1.42, -0.42), bulb + Vector3(0, 0.12, 0), 0.9)
	p.t = 0.70; var tock: Node = st.snd.one("x_xmarks", 0.0, 1.0, bulb); if tock: tock.call("seek", 0.70) # four swings are enough
	st.mark("key"); st.snd.hush(6.0); st.move(Vector3(0.21, 1.47, -0.33), bulb + Vector3(0.04, 0.13, 0), 2.8); await st.wait(2.85); st.shake = 0.12; st.mark("peak"); await st.move(Vector3(0.20, 1.50, -0.30), bulb + Vector3(0.10, 0.14, 0), 0.9)
	# from where it hangs
	me.visible = true; x.position.z = -0.17; for m: MeshInstance3D in face: m.visible = true
	var top := Vector3(0.44, 2.50, -0.02); me.look_at_point(top); me.express("wide", 0.5); st.fov = 14.0; st.cut(top, Vector3(0.22, 0.0, -0.32)); st.move(top - Vector3(0.02, 0.10, 0.03), Vector3(0.22, 0.0, -0.32), 2.6); await st.wait(0.8); st.mark("resolve"); await st.wait(1.6)

## You played it back without a mistake. The class would like to hear it.
func goodpupil() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._power(st, "console", true); st.load_set("choir"); var C := [Vector3(0.5, 0.971, -1.631), Vector3(0.615, 0.971, -1.631), Vector3(0.5, 0.938, -1.525), Vector3(0.615, 0.938, -1.525)]; for i in 4: C[i] = st.pos("colour_%d" % i)
	var a := K._arm(st); var pose := Hands.shape("point"); a.set_pose(pose); var q := {p = Vector3(0.62, 1.02, -1.36)}; st.every(func(_t: float, _d: float) -> void: a.put(K._tip(a, pose, 2, q.p, Vector3(-0.12, -0.42, -1.0), Vector3(0, 1, -0.4)), Vector3(0.86, 1.12, -0.86), Vector3(1, -0.6, 0.2)))
	st.light(0, Color(1.0, 0.9, 0.75), 0.5, Vector3(0.3, 1.5, -1.1)); st.move(Vector3(0.36, 1.30, -1.20), Vector3(0.56, 0.95, -1.57), 0.8); await st.wait(0.45)
	for i: int in [0, 3, 1, 2]:
		var from: Vector3 = q.p; var to: Vector3 = C[i] + Vector3(0, 0.012, 0); await st.tw(0.20, func(k: float) -> void: q.p = from.lerp(to, k) + Vector3(0, 0.03 * sin(k * PI), 0)); st.room.press_part("colour_%d" % i); st.room.col_lit[i] = 0.42; K._snd(st, "tone%d" % i, 0, 1.0, C[i])
		if i == 2: K._snd(st, "v_low", -2, 1.4, Stage.DOOR); st.mark("reveal")
		await st.wait(0.24)
	await st.wait(0.45); a.visible = false; var ps := _people(st.ch); var n := 0
	for p: Person in ps: n += 1; p.act("cup_ears" if n % 3 else "tiptoe", Vector3.INF, true); p.express("purse", 0.0); p.express("wide", 0.35)
	var con := st.D.person("founder", Vector3(-0.06, 0, 3.55), 0.0, "", 1.0, 2); var stick := st.D.cyl(Mats.flat(Color(0.95, 0.93, 0.88), 0.4), 0.0060, 0.44, Vector3.ZERO, Vector3(PI / 2, 0, 0), 0.0025); var sh := st.D.node(); stick.reparent(sh, false); stick.position = Vector3(0, 0, -0.17); con.act("hold_up", Vector3.INF, true); var aim := {k = 0.0}; st.every(func(t: float, _d: float) -> void: var h := con.bone_at("hand_r") + Vector3(0, 0.02, 0); var up := Vector3(0.10 * sin(t * 3.0), 1.0, 0.25).normalized(); var me := (st.base * Vector3(-0.34, 0.20, 0.0) - h).normalized(); var dir := up.slerp(me, aim.k); sh.global_transform = Transform3D(Basis.looking_at(dir, Vector3.RIGHT), h + dir * 0.03))
	st.light(1, Color(1.0, 0.72, 0.42), 0.0, Vector3(0.45, 1.9, 2.35)); await st.move(Vector3(0.25, 1.52, 0.15), Vector3(0.02, 1.38, 2.2), 1.1); st.sfx("creak"); await st.swing(0.42, 1.2); await st.wait(0.35); st.mark("key"); st.swing(1.95, 1.4); st.tw(1.4, func(k: float) -> void: st.room.light_fx[1].light_energy = 0.9 * k); st.move(Vector3(0.05, 1.50, 1.02), Vector3(0.0, 1.42, 4.6), 3.2); await st.wait(3.2)
	con.act("hold_up", Vector3.INF); st.snd.hush(5.0); await st.wait(0.25); con.turn_to(PI); await st.wait(0.9); con.look_at_point(st.base.origin); con.act("point", st.base.origin + Vector3(0.0, -0.14, 0), true); K._to(st, aim, "k", 1.0, 0.45); st.mark("peak"); await st.move(Vector3(0.03, 1.50, 1.30), Vector3(-0.03, 1.46, 3.5), 1.1); con.express("smile", 0.5); st.mark("resolve"); await st.wait(1.5)

## Somebody had to count.
func liftoff() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; var c := Chamber.new(); st.add_child(c); st.undo.append(func() -> void: c.queue_free()); c.room = st.room; c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 60)); c.stars(700, 26, 38); var land := c.node(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var b := BoxMesh.new(); b.size = Vector3(0.10, 0.03, 0.10); mm.mesh = b; mm.instance_count = 2600; var cols := [Color(1.0, 0.70, 0.30), Color(1.0, 0.88, 0.62), Color(0.75, 0.86, 1.0), Color(1.0, 0.58, 0.22)]
	for i in 2600:
		var r := pow(randf(), 0.6) * 46.0; var an := randf() * TAU; var p := Vector3(cos(an) * r, 0, sin(an) * r)
		if i % 3: p = p.snapped(Vector3(3.2, 1, 0.35)) if i % 2 else p.snapped(Vector3(0.35, 1, 3.2))
		mm.set_instance_transform(i, Transform3D(Basis(), p)); mm.set_instance_color(i, cols[i % 4])
	var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.vertex_color_use_as_albedo = true; lm.albedo_color = Color(2.2, 2.2, 2.2); var lo := MultiMeshInstance3D.new(); lo.multimesh = mm; lo.material_override = lm; land.add_child(lo); c.box(Mats.flat(Color(0.012, 0.014, 0.022), 1.0, 0, 0.3, Color(0.02, 0.025, 0.045)), Vector3(130, 0.02, 130), Vector3(0, -0.03, 0), Vector3.ZERO, land)
	var globe := ShaderMaterial.new(); globe.shader = load("res://shaders/scene_liftoff.gdshader")
	var ball := c.ball(globe, 30.0, Vector3(3.0, -33.5, -20.0)); (ball.mesh as SphereMesh).radial_segments = 96; (ball.mesh as SphereMesh).rings = 48; ball.visible = false; var q := {h = 1.9, v = 0.0}
	st.every(func(_t: float, d: float) -> void: q.h += q.v * d; var far: float = minf(q.h, 24.0); land.position = Vector3(0, -far, -3.0); land.scale = Vector3.ONE * (far / q.h))
	K._through(st, Vector3(1.62, 1.74, 1.915), PI, Vector2(0.84, 0.88), Transform3D(Basis(), Vector3.ZERO) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.0, 60)), 0.0, Color(0.004, 0.005, 0.012), 1.5, 620.0); st.room.n.window.visible = false; st.undo.append(func() -> void: st.room.n.window.visible = true)
	# the desk: three keys are down, and everything on it begins to walk
	st.light(0, Color(1.0, 0.86, 0.66), 0.7, Vector3(0.2, 1.9, -0.6)); var pen := st.D.cyl(Mats.flat(Color(0.75, 0.62, 0.10), 0.5), 0.004, 0.17, Vector3.ZERO, Vector3(0, 0, PI / 2)); pen.transform = Room.desk_at(-0.02, -0.02, 0.006) * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3.ZERO); var mug := st.D.item("mug", Vector3(0.30, 0.918, -1.34), 0.5, 1.0); var on := {go = 0.0}; st.every(func(t: float, d: float) -> void:
		var k: float = on.go
		for i in 3: st.room.press_part("roman_%d" % (i + 1))
		pen.position += Vector3(0.0015 * sin(t * 90.0), 0.0, 0.10 * d) * k; mug.position += Vector3(0.0008 * sin(t * 77.0), -0.02 * d, 0.07 * d) * k)
	K._snd(st, "rumble", -4, 0.8, Vector3(0, -1, 0)); st.tw(2.0, func(k: float) -> void: st.shake = maxf(st.shake, 0.7 * k); on.go = k); await st.move(Vector3(-0.04, 1.22, -1.12), Vector3(-0.12, 0.95, -1.62), 0.9); st.mark("reveal"); await st.wait(0.9)
	for i in 6: var bd: Node3D = st.room.n["board_%d" % i]; var h := bd.transform; st.undo.append(func() -> void: bd.transform = h); st.later(0.9 + i * 0.22, func() -> void: K._snd(st, "woodcrack", 0, 0.9 + 0.05 * i, Vector3(1.6, 1.7, 1.9)); st.tw(0.7, func(k: float) -> void: bd.position = h.origin + Vector3((i % 3 - 1) * 0.20 * k, -h.origin.y * k * k * 0.97, -0.30 * k); bd.rotation = h.basis.get_euler() + Vector3(1.2 * k, 0, (i % 2 - 0.5) * 1.6 * k), Stage.LIN))
	st.room.chair_vel = Vector2(1.5, 3.2); q.v = 0.6; st.every(func(_t: float, _d: float) -> void: st.shake = maxf(st.shake, on.get("burn", 0.55))); await st.move(Vector3(1.18, 1.46, 0.62), Vector3(1.62, 1.70, 2.0), 1.5); st.mark("key"); await st.wait(0.9); st.mark("peak"); on.burn = 0.9
	st.tw(4.2, func(k: float) -> void: q.v = 0.6 + 240.0 * k * k * k, Stage.LIN); await st.move(Vector3(1.50, 1.78, 1.30), Vector3(1.66, 0.9, 2.4), 2.2); await st.wait(0.65); globe.set_shader_parameter("a", 0.0); ball.visible = true; st.tw(1.4, func(k: float) -> void: globe.set_shader_parameter("a", k)); st.tw(1.4, func(k: float) -> void: lm.albedo_color = Color(2.2, 2.2, 2.2) * (1.0 - k)); st.later(1.3, func() -> void: land.visible = false); st.move(Vector3(1.60, 1.66, 1.18), Vector3(1.62, 1.58, 2.0), 2.0); await st.wait(1.3)
	on.burn = 0.0; st.shake = 0.0; st.snd.hush(6.0); mug.visible = false; var fl := [st.D.item("mug", Vector3(1.28, 1.30, 1.62), 0.6, 1.0), st.D.item("pen", Vector3(1.86, 1.72, 1.60), 0.3, 1.0)]; st.every(func(t: float, d: float) -> void: for o: Node3D in fl: o.position += Vector3(0.012, 0.055, 0.0) * d; o.rotate(Vector3(0.6, 0.3, 0.8).normalized(), d * 0.7)); await st.wait(1.0); st.mark("resolve"); await st.wait(1.6)

## Several hundred feet in good order, and nobody wearing them.
func drill() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.light(0, Color(1.0, 0.90, 0.74), 1.0, Vector3(-0.5, 2.2, 0.3)); K._snd(st, "alarmbell", -10, 0.8, Vector3(0, 3, 3)); st.move(Vector3(1.05, 1.58, -0.55), Vector3(-0.10, 0.15, 1.75), 1.2); K._lift(st, 1.0, "-11"); st.later(0.9, func() -> void: st.sfx("ding")); K._snd(st, "v_caller", -8, 0.9, Vector3(0, 3, 0)); await st.wait(1.1); st.mark("reveal")
	# where they walk: out of the door's wall, past you, into the lift. Two and two.
	var way := Curve3D.new(); way.add_point(Vector3(0.0, 0, 1.96), Vector3.ZERO, Vector3(0, 0, -0.75)); way.add_point(Vector3(-0.75, 0, 0.80), Vector3(0.75, 0, 0), Vector3(-0.4, 0, 0)); way.add_point(Vector3(-2.45, 0, 0.80)); var L := way.get_baked_length(); var N := 440; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.instance_count = 0; var sole := PlaneMesh.new(); sole.size = Vector2(1, 1); mm.mesh = sole; mm.instance_count = N; var m := Mats.flat(Color.WHITE, 1.0); m.albedo_texture = _sole(); m.vertex_color_use_as_albedo = true; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.0; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.D.add_child(o); var steps := []; var none := Transform3D(Basis().scaled(Vector3.ONE * 0.0001), Vector3(0, -1, 0))
	for i in N:
		var walker := i / 8; var k := i % 8; var row := walker / 2; var side := -1.0 if walker % 2 else 1.0; var s := (k + 0.5) / 8.0 * L + randf_range(-0.03, 0.03); var at := way.sample_baked(s); var to := way.sample_baked(minf(L, s + 0.05)); var dir := (to - at).normalized(); var out := dir.cross(Vector3.UP); var foot := -1.0 if k % 2 else 1.0; at += out * (side * 0.24 + foot * 0.07 + randf_range(-0.045, 0.045)); dir = dir.rotated(Vector3.UP, randf_range(-0.16, 0.16) - foot * 0.10); steps.append([row + k, at, dir, foot]); mm.set_instance_transform(i, none)
	var n := {t = 0.0, beat = -1, own = -1}; st.every(func(_t: float, d: float) -> void:
		n.t += d; var beat := int(n.t / 0.52)
		if beat != n.beat and beat < 13: n.beat = beat; st.shake = maxf(st.shake, 0.07)
		if beat != n.own and beat < 8:
			n.own = beat
			for j in 4: K._snd(st, "step%d" % (randi() % 5), -3 - j, 0.85 + 0.06 * j, Vector3(-0.3 - 0.5 * j, 0, 1.4 - 0.2 * j))
		for i in N:
			var q: Array = steps[i]; if q.size() == 5 or q[0] > 13 or n.t < (q[0] * 0.52 if q[0] < 13 else 4.16 + 3.10): continue
			q.append(true); var y := 0.020 if absf((q[1] as Vector3).x) < 0.62 and absf((q[1] as Vector3).z - 0.52) < 0.45 else 0.006; var bs := Basis.looking_at(q[2]); mm.set_instance_transform(i, Transform3D(bs.scaled_local(Vector3(0.118 * float(q[3]), 1.0, 0.305)), (q[1] as Vector3) + Vector3(0, y + 0.00001 * (i % 97), 0))); mm.set_instance_color(i, Color(0.46, 0.43, 0.37, randf_range(0.10, 0.26))))
	# the wind they make: the coat, the lamp, a few sheets
	var coat := K._home(st, "coat"); st.every(func(t: float, _d: float) -> void: var g: float = smoothstep(0.5, 2.5, n.t) * (1.0 - smoothstep(6.6, 8.0, n.t)); st.room.k.bulb_kick = maxf(st.room.k.get("bulb_kick", 0.0), 0.07 * g); st.room.n.coat.set_meta("home", coat * Transform3D(Basis(Vector3.BACK, g * (0.10 + 0.05 * sin(t * 5.1))), Vector3.ZERO)))
	var sheets := []; for i in 7: sheets.append([st.D.box(Mats.flat(Color(0.85, 0.83, 0.76), 0.95), Vector3(0.21, 0.001, 0.297), Vector3(-0.2, -1, 1.4)), 1.0 + i * 0.75, randf() * TAU])
	st.every(func(_t: float, _d: float) -> void: for q: Array in sheets: var k := clampf((n.t - q[1]) / 2.6, 0.0, 1.0); var p := way.sample_baked(k * L); q[0].position = p + Vector3(0.35 * sin(q[2] + k * 4.0), 0.03 + 0.55 * absf(sin(k * 7.0 + q[2])) * (1.0 - k * 0.6), 0.30 * cos(q[2])); q[0].rotation = Vector3(sin(k * 11.0 + q[2]) * 0.9, k * 6.0, cos(k * 9.0) * 0.6); q[0].visible = k > 0.0 and k < 1.0)
	await st.wait(1.3); st.move(Vector3(0.70, 1.55, -0.35), Vector3(-1.30, 0.30, 0.95), 2.6); await st.wait(4.16 - 1.3); st.mark("key"); await st.move(Vector3(0.10, 1.50, -0.30), Vector3(-2.30, 0.55, 0.80), 2.4); await st.wait(1.2)
	# the last of them
	var gl := st.D.node(Vector3(-1.72, 0.4, 0.70), 0.9); var h := Arm.new(); gl.add_child(h); h.build(false); h.scale = Vector3(1.12, 0.62, 1.12); h.set_pose(K._mix(Hands.shape("open"), Hands.shape("rest"), 0.35)); h.put(Transform3D(), Vector3(0.02, 0.0, 0.50), Vector3(0, 1, 0)); var white := Mats.flat(Color(0.86, 0.84, 0.78), 0.85)
	for mi: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false): mi.material_override = white; mi.visible = mi.name == "arm_skin"
	st.D.cyl(white, 0.036, 0.075, Vector3(0, -0.002, 0.030), Vector3(PI / 2, 0, 0), 0.043, gl).scale.z = 0.5; st.D.cyl(Mats.flat(Color(0.012, 0.012, 0.012), 1.0), 0.035, 0.002, Vector3(0, -0.002, 0.0685), Vector3(PI / 2, 0, 0), -1, gl).scale.z = 0.5
	gl.visible = false; K._lift(st, 0.0); await st.wait(0.35); gl.visible = true; st.tw(0.45, func(k: float) -> void: gl.position.y = 0.85 - 0.825 * k; gl.rotation.x = 1.5 * (1.0 - k), Stage.IN); await st.wait(0.45); st.mark("peak"); st.light(1, Color(1.0, 0.92, 0.78), 0.0, Vector3(-1.35, 0.75, 0.40)); st.tw(1.0, func(k: float) -> void: st.room.light_fx[1].light_energy = 0.45 * k); await st.move(Vector3(-1.36, 0.42, 0.46), Vector3(-1.72, 0.03, 0.72), 1.6); st.mark("resolve"); await st.wait(1.5)

## What a dusty boot leaves: the tread in front, the heel behind, worn on the outside. A right one
func _sole() -> ImageTexture:
	const W := 96; const H := 248; var im := Image.create(W, H, false, Image.FORMAT_RGBA8); var n := FastNoiseLite.new(); n.frequency = 0.022; var fine := FastNoiseLite.new(); fine.frequency = 0.11; fine.seed = 4
	for y in H: for x in W:
		var v := (y + 0.5) / H; var u := (x + 0.5) / W * 2.0 - 1.0 + 0.05 * n.get_noise_2d(x * 2.0, y * 2.0); var wide := 0.0; var mid := 0.0
		if v < 0.66: var t := v / 0.66; wide = 0.86 * sqrt(maxf(0.0, 1.0 - pow(absf(1.0 - t / 0.42), 2.4))) if t < 0.42 else lerpf(0.86, 0.50, smoothstep(0.42, 1.0, t)); mid = lerpf(-0.10, 0.10, t)
		elif v > 0.71: var t := (v - 0.71) / 0.29; wide = 0.62 * (1.0 if t < 0.45 else sqrt(maxf(0.0, 1.0 - pow((t - 0.45) / 0.55, 2.0)))); mid = 0.10
		var d := wide - absf(u - mid); var a := smoothstep(0.0, 0.10, d); var rim := 1.0 - smoothstep(0.10, 0.20, d); var bar := smoothstep(-0.25, 0.25, sin(v * 118.0 + absf(u - mid) * 3.2)); var worn := clampf(0.62 + 0.85 * n.get_noise_2d(x, y) + 0.30 * fine.get_noise_2d(x, y), 0.0, 1.0); im.set_pixel(x, y, Color(1, 1, 1, a * maxf(rim * 0.8, bar) * worn))
	im.generate_mipmaps(); return ImageTexture.create_from_image(im)

## 1900. Nobody has dug the hole yet.
func bedrock() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.8, 0.2); var rock := Chamber.surf("rock", Color("#6b635a"), {bump = 1.8, grime = 0.4}); var slabs := []; var dirs := [Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.DOWN, Vector3(-0.8, 0.7, 0), Vector3(0.8, 0.7, 0), Vector3(-0.8, -0.7, 0), Vector3(0.8, -0.7, 0)]
	await st.move(Vector3(0.10, 1.10, -0.82), Vector3(0.10, 0.83, -1.03), 0.9); K._snd(st, "counter", -2, 0.8, Vector3(0.1, 0.8, -1.0)); await st.wait(0.4); st.move(Vector3(0.10, 1.45, -0.30), Vector3(0.05, 1.10, -1.9), 0.9); var shine := st.light(0, Color(1.0, 0.86, 0.66), 0.0, Vector3(0.1, 1.5, -0.35)); st.tw(0.6, func(k: float) -> void: shine.light_energy = 0.9 * k)
	for i in 8:
		var n := st.D.node(); var d: Vector3 = (dirs[i] as Vector3).normalized()
		for j in 3: var r: Node3D = st.D.prop("rock%d" % (1 + (i + j) % 3), Vector3(randf_range(-0.25, 0.25), randf_range(-0.25, 0.25), -0.5 * j), i * 1.3 + j, 1.0, n); r.scale = Vector3.ONE * randf_range(1.0, 1.3); for mi: MeshInstance3D in r.find_children("*", "MeshInstance3D", true, false): mi.material_override = rock
		slabs.append([n, d, randf_range(0.0, 0.25)])
	var q := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: for s: Array in slabs: var k := clampf((q.k - s[2]) / 0.75, 0.0, 1.0); (s[0] as Node3D).position = Vector3(0.10, 1.12, -0.95) + (s[1] as Vector3) * Vector3(1.3, 1.0, 1.0) * lerpf(2.5, 0.42, k * k)); await st.wait(0.35); st.mark("reveal"); await st.wait(0.3); st.mark("key"); st.shake = 0.5; await K._to(st, q, "k", 1.0, 2.0, Stage.LIN); await st.tw(0.22, func(k: float) -> void: shine.light_energy = 0.9 * (1.0 - k))
	# inside. For a long time.
	var pl := K._empty(st); var c: Chamber = pl.c; var O := c.position; st.base = Stage.look(O + Vector3(0, 1.5, 0), O + Vector3(0, 1.42, -2)); var wall := func(x: float, y: float) -> float: return 0.11 * sin(x * 4.1 + y * 2.0) + 0.07 * sin(y * 7.3 - x * 3.0) + 0.05 * sin(x * 13.0 + y * 9.0)
	pl.s.field(rock, Vector3(-1.8, 0, -1.05), Vector3.RIGHT, Vector3.UP, Vector2(3.6, 3.2), 60, 56, wall); for k: float in [-1.0, 1.0]: pl.s.field(rock, Vector3(k * 0.72, 0, -1.6 if k > 0.0 else 0.6), Vector3.BACK if k > 0.0 else Vector3.FORWARD, Vector3.UP, Vector2(2.4, 3.2), 40, 50, wall)
	pl.finish(); var bit := c.node(Vector3(0.10, 1.50, -1.5)); var iron := Mats.flat(Color(0.30, 0.30, 0.31), 0.35, 0.9); c.cyl(iron, 0.0, 0.16, Vector3(0, 0, 0.08), Vector3(PI / 2, 0, 0), 0.07, bit).rotation.x = -PI / 2; c.cyl(iron, 0.055, 0.9, Vector3(0, 0, -0.45), Vector3(PI / 2, 0, 0), -1, bit)
	for i in 26: c.box(iron, Vector3(0.035, 0.030, 0.028), Vector3(cos(i * 0.62), sin(i * 0.62), 0) * 0.062 + Vector3(0, 0, -0.02 - i * 0.030), Vector3(0, 0, i * 0.62), bit)
	var stone := Chamber.tile("rock", Color(0.42, 0.39, 0.36), 0.95, 2.4); var arms := []
	for s: bool in [true, false]:
		var a := Arm.new(); c.add_child(a); a.build(s)
		for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false): mi.material_override = stone
		var x := -1.0 if s else 1.0; a.set_pose(Hands.shape("open")); a.put(K._w(O + Vector3(x * 0.30, 1.62, -0.55), Vector3(x * 0.12, 1.0, -0.10), Vector3(0, 0.1, 1.0)), O + Vector3(x * 0.42, 1.18, -0.05), Vector3(x, -0.7, 0.2)); arms.append(a)
	# what they will find is made now, while it is dark: it holds its arms up and is dead still long before anybody drills
	var e := K._empty(st, Vector3(30, 0, 40)); var c2: Chamber = e.c; var P := c2.position; e.s.field(rock, Vector3(-3.0, 0, -2.2), Vector3.RIGHT, Vector3.UP, Vector2(6.0, 3.4), 90, 60, wall); e.s.field(Chamber.surf("earth", Color("#6a5a48"), {bump = 1.6}), Vector3(-3, 0, 0.6), Vector3.RIGHT, Vector3.FORWARD, Vector2(6, 3.2), 30, 20, func(x: float, y: float) -> float: return 0.04 * sin(x * 5.0 + y * 3.0)); for k: float in [-1.0, 1.0]: e.s.field(rock, Vector3(k * 1.9, 0, -2.6 if k > 0.0 else 0.8), Vector3.BACK if k > 0.0 else Vector3.FORWARD, Vector3.UP, Vector2(3.4, 3.4), 40, 40, wall)
	for i in 9: e.prop("rock%d" % (1 + i % 3), Vector3(randf_range(-1.3, 1.3), -0.05, -1.95 + randf_range(0.0, 0.35)), i, Color.WHITE, randf_range(0.22, 0.42))
	e.finish(); var gone := c2.person("guard", Vector3(0.05, 0.06, -2.00), 0.0, "", 1.03, 2); gone.carve(Mats.flat(Color(0.004, 0.003, 0.003), 1.0), Color.BLACK); var rim := c2.person("guard", Vector3(0.015, 0.075, -2.03), 0.0, "", 1.05, 2); rim.carve(Chamber.tile("rock", Color(0.95, 0.86, 0.72), 0.95, 2.4), Color(0.5, 0.45, 0.4)); for o: Person in [gone, rim]: var oz := o.position.z; o.hand_to("l", P + Vector3(0.40, 1.90, oz)); o.hand_to("r", P + Vector3(-0.30, 1.93, oz)); o.auto = true
	for o: Person in [gone, rim]: for m: MeshInstance3D in o.meshes: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beam := c.lamp(Color(1.0, 0.84, 0.58), 0.0, Vector3(0.10, 1.50, -0.86), 3.5, true); beam.light_size = 0.02; await st.wait(1.35); st.tw(1.55, func(k: float) -> void: beam.light_energy = 0.55 * k * (0.6 + 0.4 * sin(k * 60.0)); st.shake = maxf(st.shake, 0.18 * k), Stage.LIN); await st.wait(1.6); var chips := []
	for i in 22: var o := c.ball(rock, randf_range(0.012, 0.045), O - c.position + Vector3(0.10 + randf_range(-0.12, 0.12), 1.5 + randf_range(-0.12, 0.12), -0.92), Vector3(1, 0.7, 0.9)); chips.append({o = o, v = Vector3(randf_range(-0.9, 0.9), randf_range(-0.2, 1.4), randf_range(0.6, 1.7)), r = 0.02, after = 0.0})
	K._falling(st, chips); st.tw(0.12, func(k: float) -> void: beam.light_energy = 0.6 + 1.8 * k); st.every(func(_t: float, d: float) -> void: bit.rotation.z -= d * 16.0; st.shake = maxf(st.shake, 0.22)); await st.tw(0.9, func(k: float) -> void: bit.position.z = -1.5 + 0.72 * k, Stage.OUT); await st.wait(0.8)
	# from their side
	gone.freeze(); gone.scale.z = 0.10; rim.freeze(); rim.scale.z = 0.08
	st.ticks.pop_back(); st.shake = 0.0; bit.visible = false; for a: Arm in arms: a.visible = false
	beam.light_energy = 0.0; for o: Dictionary in chips: o.o.visible = false
	var man := c2.person("workman", Vector3(-0.92, 0, -0.95), PI - 0.55, "", 1.0, 2); st.hat(man); man.look_at_point(P + Vector3(0, 1.4, -2)); var wp := c2.prop("worklamp", Vector3(1.15, 0, -0.45), PI + 0.7)
	for mi: MeshInstance3D in wp.find_children("*", "MeshInstance3D", true, false) + ([wp] if wp is MeshInstance3D else []): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wl := e.beam(Color(1.0, 0.84, 0.58), 7.0, Vector3(1.05, 1.62, -0.60), Vector3(-0.10, 1.15, -2.1), 56, 6.0, 0.03); wl.shadow_enabled = true; e.fill(Color(1.0, 0.80, 0.55), 0.35, Vector3(-0.6, 1.9, 0.2), 4.0)
	st.base = Stage.look(P + Vector3(0.30, 1.52, 1.05), P + Vector3(-0.05, 1.12, -2.0)); await st.wait(0.25); st.mark("peak"); st.move(P + Vector3(0.18, 1.48, 0.72), P + Vector3(-0.02, 1.16, -2.0), 3.0); await st.wait(0.35); man.walk_to(P + Vector3(-0.70, 0, -1.34), 0.7, PI - 0.38, "", 0.9); await st.wait(1.0); man.hand_to("r", P + Vector3(-0.42, 1.26, -1.97), Vector3(0.25, 0.9, -0.35), Vector3(0.1, 0.2, 1.0)); man.look_at_point(P + Vector3(0.0, 1.45, -2.05)); await st.wait(1.15); man.act("shake_head"); st.mark("resolve"); await st.wait(1.7)

## Collected from: here.
func delivery() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.45, 0.5); var h := st.room.n.door_leaf as Node3D; var set_ := st.load_set("delivery"); _aside(set_, Vector3(0.62, 0, -1.95), Vector3(1.20, 0, 0.30)); _aside(set_, Vector3(-1.15, 0, -3.90), Vector3(-0.42, 0, -0.10)); _aside(set_, Vector3(0.95, 0, -2.75), Vector3(0.55, 0, 0)); _aside(set_, Vector3(-0.62, 0, -2.55), Vector3(-0.50, 0, 0.20)); await st.move(Vector3(-0.35, 1.58, -0.10), Vector3(0, 1.30, 2.0), 1.0); K._snd(st, "scrape", 0, 0.7, Vector3(0, 1, 2)); K._snd(st, "bolt", -3); await st.wait(0.35)
	h.visible = false; st.undo.append(func() -> void: h.visible = true); st.spot_k = 0.9; st.flash(Color(1.0, 0.90, 0.70), 0.12, 0.5); st.mark("reveal")
	for x in set_.find_children("*", "Label3D", true, false): if String(x.text).begins_with("COLLECTED"): x.get_parent().visible = false
	# the load, and the four who carry it
	var load_ := st.D.node(Vector3(0, 0, 7.4)); var lift := st.D.node(); lift.reparent(load_, false); var leaf := st.D.part("door_leaf", Vector3.ZERO); leaf.reparent(lift, false); leaf.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO); var hx: float = st.room.home("door_leaf").origin.x; leaf.position = Vector3(hx, 0.0, 0.0)
	var wool := Chamber.surf("cloth", Color("#6f6a58"), {grime = 0.5, bump = 1.5}); var wool2 := Chamber.surf("cloth", Color("#5a3f34"), {grime = 0.5, bump = 1.5}); var skin := st.D.node(); skin.reparent(lift, false); skin.position = Vector3(0, -0.02, -0.11); skin.rotation.y = PI; var open := func(u: float, v: float) -> bool: return false
	_cloth(st, wool, 1.10, 2.14, open, skin, 1.0).position.z = 0.0; var over := _cloth(st, wool2, 1.16, 0.92, func(_u: float, _v: float) -> bool: return false, skin, 3.0); over.position = Vector3(0, 1.26, 0.028); var back := _cloth(st, wool, 1.10, 2.14, func(_u: float, _v: float) -> bool: return false, lift, 2.0); back.position = Vector3(0, -0.02, 0.10)
	var webbing := Chamber.surf("cloth", Color("#a08a5a"), {grime = 0.4, bump = 1.2}); for y: float in [0.86, 1.42]: _strap(webbing, y, skin)
	var men := []; for i in 4: var sx := -1.0 if i % 2 else 1.0; var p := st.D.person(["workman", "workman_2", "workman_2", "workman"][i], Vector3(sx * 0.80, 0, 7.4 + (-0.24 if i < 2 else 0.24)), PI, "", 1.0, 2 if i < 2 else 1); st.heard(p); men.append([p, sx, -0.24 if i < 2 else 0.24])
	var q := {z = 7.4, set = 0.0}; st.every(func(t: float, _d: float) -> void:
		load_.position = Vector3(0, 0, q.z); var step := absf(sin(q.z * 4.6)); lift.position.y = 0.16 * (1.0 - q.set) + 0.02 * step * (1.0 - q.set); lift.rotation.z = 0.012 * sin(q.z * 2.3) * (1.0 - q.set); var br := 0.5 + 0.5 * sin(t * 1.25); skin.scale = Vector3(1.0 + 0.012 * br, 1.0, 1.0 + 1.3 * br)
		for i in 4:
			var m: Array = men[i]; if m.size() > 3: continue
			m[0].hand_to("l" if m[1] > 0.0 else "r", Vector3(m[1] * 0.605, (0.86 if q.set < 0.5 or i < 2 else 1.40) + lift.position.y, q.z + m[2] * 0.42))
			if q.set < 0.5 and i > 1: m[0].hand_to("r" if m[1] > 0.0 else "l", Vector3(m[1] * 0.60, 1.40 + lift.position.y, q.z + m[2] * 0.36)))
	for m: Array in men: m[0].walk_to(Vector3(m[1] * 0.80, 0, 3.75 + m[2]), 0.95, PI, "", 3.7)
	st.tw(3.7, func(k: float) -> void: q.z = 7.4 - 3.65 * k, Stage.LIN); st.light(0, Color(1.0, 0.87, 0.66), 1.5, Vector3(-0.55, 2.1, 2.45)); st.D.lamp(Color(1.0, 0.84, 0.60), 1.4, Vector3(0.45, 2.15, 4.9), 5.0); st.light(1, Color(1.0, 0.90, 0.74), 0.5, Vector3(0.5, 1.2, 1.5)); st.move(Vector3(-0.22, 1.56, 0.75), Vector3(0.0, 1.05, 4.2), 3.6); await st.wait(1.20); st.mark("key"); await st.wait(2.50); await K._to(st, q, "set", 1.0, 0.30, Stage.IN); st.shake = 0.10; for m: Array in men: m[0].hand_to("r" if m[1] > 0.0 else "l", Vector3.INF); m[0].look_at_point(st.base.origin)
	for i: int in [0, 2]: men[i][0].act("hush", Vector3.INF, true)
	await st.wait(0.9)
	st.snd.hush(4.0); K._snd(st, "breath", 0, 0.55, Vector3(0, 1, 3.7)); await st.move(Vector3(-0.10, 1.52, 1.75), Vector3(0.0, 1.30, 3.72), 1.6); await st.wait(0.4); st.mark("peak"); await st.wait(0.35); men[0][0].release(); st.tw(1.0, func(k: float) -> void: st.room.light_fx[1].light_energy = 0.5 - 0.35 * k; st.room.light_fx[0].light_energy = 1.5 - 0.6 * k)
	var man: Person = men[1][0]; var board := st.D.node(); st.D.box(Mats.flat(Color(0.30, 0.19, 0.10), 0.7), Vector3(0.235, 0.325, 0.006), Vector3.ZERO, Vector3.ZERO, board); st.D.box(Mats.flat(Color(0.87, 0.84, 0.74), 0.95), Vector3(0.21, 0.285, 0.002), Vector3(0, -0.010, 0.004), Vector3.ZERO, board); st.D.box(Mats.flat(Color(0.6, 0.6, 0.6), 0.3, 1.0), Vector3(0.10, 0.03, 0.014), Vector3(0, 0.150, 0.006), Vector3.ZERO, board); var ink := Color(0.10, 0.10, 0.14)
	st.D.write("DELIVERY NOTE", Vector3(0, 0.103, 0.0056), 0.018, ink, 0, 1.0, board, "gothicb"); st.D.write("1 DOOR, STEEL. ASLEEP.", Vector3(0, 0.068, 0.0056), 0.0105, ink, 0, 1.0, board, "typed"); st.D.write("THIS WAY UP. DO NOT KNOCK.", Vector3(0, 0.046, 0.0056), 0.0105, ink, 0, 1.0, board, "typed"); board.visible = false; st.later(0.75, func() -> void: board.visible = true); st.D.write("COLLECTED FROM:", Vector3(-0.030, 0.004, 0.0056), 0.0125, ink, 0, 1.0, board, "typed"); st.D.write("here", Vector3(0.01, -0.045, 0.0056), 0.050, Color(0.08, 0.10, 0.36), 0, 1.0, board, "h_clerk"); st.D.box(Mats.flat(ink, 1.0), Vector3(0.17, 0.0008, 0.0004), Vector3(0, -0.072, 0.0056), Vector3.ZERO, board); st.D.write("SIGN:  x", Vector3(-0.055, -0.110, 0.0056), 0.0125, ink, 0, 1.0, board, "typed")
	man.release(); men[1].append(true); man.hand_to("r", Vector3.INF); man.hand_to("l", Vector3.INF); man.pose("offer_l"); man.walk_to(Vector3(-0.55, 0, 2.95), 0.9, PI - 0.45, "", 1.3); var to := Vector3(-0.22, 1.36, 2.42); var bq := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: var k: float = bq.k; var p := Vector3(-0.60, 1.0, 3.05).lerp(to, k); board.global_transform = Transform3D(Basis.looking_at((p - st.base.origin).normalized()), p); man.hand_to("l", p + Vector3(-0.130, -0.095, 0.002)))
	st.move(Vector3(-0.20, 1.44, 2.02), Vector3(-0.22, 1.36, 2.42), 1.9); await st.wait(0.8); await K._to(st, bq, "k", 1.0, 1.1); K._snd(st, "paper", 0, 1.0, to); st.mark("resolve"); await st.wait(1.7)

## A strap round the sleeping door: it lies on the blankets, breathes with them and goes round the edges
func _strap(m: Material, y: float, into: Node3D) -> void:
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var pts := [Vector3(-0.592, y, -0.21), Vector3(-0.592, y, -0.05)]
	for i in 41:
		var u := i / 40.0; var one := func(v: float, seed_: float) -> float: return 0.016 * sin(u * 23.0 + seed_ + v * 2.0) * (1.1 - v) + 0.010 * sin(v * 17.0 + u * 5.0 + seed_) - 0.05 * pow(absf(u - 0.5) * 2.0, 6.0)
		var z: float = one.call(y / 2.14, 1.0); if y > 1.26: z = maxf(z, 0.028 + float(one.call((y - 1.26) / 0.92, 3.0)))
		pts.append(Vector3((u - 0.5) * 1.17, y + 0.006 * sin(u * 9.0), z + 0.005))
	pts.append(Vector3(0.592, y, -0.05)); pts.append(Vector3(0.592, y, -0.21)); var way := 0.0
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]; var b: Vector3 = pts[i + 1]; var l := a.distance_to(b); var up := Vector3(0, 0.021, 0)
		for q: Array in [[a + up, way, 0.0], [b + up, way + l, 0.0], [b - up, way + l, 0.042], [a + up, way, 0.0], [b - up, way + l, 0.042], [a - up, way, 0.042]]: t.set_uv(Vector2(q[1], q[2])); t.add_vertex(q[0])
		way += l
	t.index(); t.generate_normals(); t.generate_tangents(); st.D._mesh(t.commit(), m, Vector3.ZERO, Vector3.ZERO, into)

## Everything that keeps time gives up. In order of importance.
func rolledover() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._state(st, "year", 1999); K._state(st, "clock_battery", true); st.dim(1.0, 0.3); K._snd(st, "counter", -4, 1.0, Vector3(0.1, 0.8, -1.0)); st.light(0, Color(1.0, 0.90, 0.74), 0.55, Vector3(-0.4, 1.7, -0.9)); await st.move(Vector3(0.36, 1.02, -0.72), Vector3(0.10, 0.825, -1.03), 1.0); await st.wait(0.5); st.g.state.year = 2000; K._snd(st, "counterset", 0, 1.0, Vector3(0.1, 0.8, -1.0)); await st.wait(0.65); st.mark("reveal")
	# the clock on the wall
	var face := Vector3(-0.95, 2.15, -1.95); var sec: Node3D = st.room.n.clock_s; var h := K._home(st, "clock_s"); var n := {t = 0.0, on = true, last = -1, beat = 0.0, heart = true, rate = 1.15}; var base := st.g.state.real as float; st.undo.append(func() -> void: st.g.state.real = maxf(base, st.g.state.real))
	st.every(func(_t: float, d: float) -> void: n.t += d; var s := int(n.t); if n.on and s != n.last: n.last = s; K._snd(st, "tock%d" % (s % 2), -4, 1.0, face))
	await st.move(Vector3(-0.62, 1.78, -1.02), face, 1.2); await st.wait(1.0); n.on = false; st.g.state.clock_battery = false; sec.set_meta("home", h * Transform3D(Basis(Vector3.BACK, 0.03), Vector3.ZERO)); K._snd(st, "clockstop", -2, 1.0, face); await st.wait(0.7); K._snd(st, "tapestop", -4, 1.0, Vector3(-1.7, 1.6, -1.6)); K._lift(st, 0.0, "--"); await st.wait(0.4)
	# your own watch
	var a := K._arm(st, true); var pose := Hands.shape("rest"); a.set_pose(pose); var w := st.D.node(); var steel := Mats.flat(Color(0.62, 0.60, 0.56), 0.25, 1.0); for r: Array in [[steel, 0.0185, 0.0080, 0.0], [Mats.flat(Color(0.90, 0.88, 0.80), 0.5), 0.0165, 0.0006, 0.0042]]: var disc := CylinderMesh.new(); disc.top_radius = r[1]; disc.bottom_radius = r[1]; disc.height = r[2]; disc.radial_segments = 64; st.D._mesh(disc, r[0], Vector3(0, r[3], 0), Vector3.ZERO, w)
	var strap := Mats.flat(Color(0.10, 0.055, 0.03), 0.7); var band := CylinderMesh.new(); band.top_radius = 1.0; band.bottom_radius = 1.0; band.height = 1.0; band.radial_segments = 40; band.cap_top = false; band.cap_bottom = false; strap.cull_mode = BaseMaterial3D.CULL_DISABLED; var bo := st.D._mesh(band, strap, Vector3(0, -0.0275, 0), Vector3(PI / 2, 0, 0), w); bo.scale = Vector3(0.0345, 0.0175, 0.0265)
	for i in 12: st.D.box(Mats.flat(Color(0.05, 0.05, 0.05), 0.6), Vector3(0.0009, 0.0004, 0.0030 if i % 3 else 0.0045), Vector3(sin(i * TAU / 12), 0, cos(i * TAU / 12)) * 0.0138 + Vector3(0, 0.0047, 0), Vector3(0, i * TAU / 12, 0), w)
	var ink := Mats.flat(Color(0.03, 0.03, 0.03), 0.5); var hands := []; for q: Array in [[0.0088, 0.0019, 0.0], [0.0132, 0.0013, 0.0], [0.0138, 0.0005, 1.0]]: var hd := st.D.node(); hd.reparent(w, false); hd.position = Vector3(0, 0.0051 + 0.0003 * hands.size(), 0); st.D.box(Mats.flat(Color(0.7, 0.06, 0.04), 0.5) if q[2] else ink, Vector3(q[1], 0.0003, q[0]), Vector3(0, 0, -q[0] * 0.42), Vector3.ZERO, hd); hands.append(hd)
	hands[0].rotation.y = PI / 2 - 0.10; hands[1].rotation.y = PI / 2 - 1.16; var up := {k = 0.0}; var tick := {n = 0, go = true}
	st.every(func(_t: float, _d: float) -> void: var k: float = up.k; var at := st.base * (Vector3(-0.20, -0.42, -0.12).lerp(Vector3(0.012, -0.026, -0.190), k)); var x := K._w(at, st.base.basis * Vector3(0.96, 0.18, -0.20), st.base.basis * Vector3(-0.10, 0.42, 0.90)); a.put(x, st.base * Vector3(-0.30, -0.42, 0.05), st.base.basis * Vector3(-0.6, -1, 0)); w.global_transform = Transform3D(x.basis.orthonormalized(), x * Vector3(0.003, 0.0275, 0.013)); hands[2].rotation.y = PI / 2 - tick.n * TAU / 60.0)
	st.tw(1.3, func(k: float) -> void: st.fov = -34.0 * k); st.move(Vector3(-0.30, 1.55, -0.55), Vector3(-0.13, 1.44, -1.746), 1.3); st.light(1, Color(1.0, 0.90, 0.76), 0.35, Vector3(-0.45, 1.75, -0.35)); _matte(st, 0, 0.0); _matte(st, 1, 0.0); await K._to(st, up, "k", 1.0, 1.3); tick.n = 57; st.snd.hush(8.0); var heart: Node = st.snd.one("x_rolledover"); if heart: heart.call("seek", 1.90) # the third beat, and the late one
	st.mark("key"); var beat := func() -> void: tick.n += 1; st.tw(0.30, func(k: float) -> void: st.fov = -34.0 - 2.0 * sin(k * PI))
	beat.call(); await st.wait(1.53); beat.call(); await st.wait(1.3); st.mark("peak")
	# the room first, then the picture, then you
	var lights: Array = [st.room.light_fx[0], st.room.light_fx[1]]; var had: Array = lights.map(func(l: Light3D) -> float: return l.light_energy); st.dim(0.0, 0.5); st.tw(0.5, func(k: float) -> void: lights[0].light_energy = had[0] * (1.0 - k)); await st.wait(0.7); K._state(st, "screen", false); K._snd(st, "tapestop", -10, 0.8, GLASS); await st.wait(0.6); st.mark("resolve"); await st.tw(1.1, func(k: float) -> void: lights[1].light_energy = had[1] * (1.0 - k)); await st.wait(0.4)

## A person at a screen, lit from the front, leaning in a little to read. There is a door behind them.
func yourtime() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.30, 0.6); st.room.snow = 1.0; var c := Chamber.new(); st.add_child(c); c.room = st.room; c.position = Stage.FAR; st.undo.append(func() -> void: c.queue_free()); var pl := Place.new(c); pl.room({w = 3.6, h = 2.5, d = 4.0, wall = Place.surf("plaster", Color("#6f7684"), {grime = 0.2}), floor = Place.surf("wood", Color("#7a5a40"), {gloss = 0.3}), ceil = Place.surf("plaster", Color("#8a8d92")), skirt = Place.surf("wood", Color("#cfcac0"))}); st.ticks.append(func(_t: float, d: float) -> void: c.update(d))
	pl.prop("bookcase", Vector3(-1.45, 0, -3.70), 0.0); pl.prop("palm", Vector3(1.40, 0, -2.3), 0.4); pl.picture(3, Vector3(-0.55, 1.65, -3.965)); pl.finish(); c.box(Mats.flat(Color(0.002, 0.002, 0.002), 1.0), Vector3(0.90, 2.02, 0.01), Vector3(0.62, 1.01, -3.985)); var wood := Mats.flat(Color(0.86, 0.85, 0.80), 0.5); for x: float in [0.135, 1.105]: c.box(wood, Vector3(0.07, 2.08, 0.06), Vector3(x, 1.04, -3.96))
	c.box(wood, Vector3(1.04, 0.07, 0.06), Vector3(0.62, 2.07, -3.96)); var leaf := c.node(Vector3(0.18, 0, -3.945)); c.box(wood, Vector3(0.88, 2.0, 0.04), Vector3(0.44, 1.01, 0), Vector3.ZERO, leaf); for y: float in [0.55, 1.45]: c.box(Mats.flat(Color(0.62, 0.61, 0.57), 0.5), Vector3(0.62, 0.72, 0.012), Vector3(0.44, y, 0.020), Vector3.ZERO, leaf)
	c.ball(Mats.flat(Color(0.7, 0.55, 0.25), 0.3, 1.0), 0.028, Vector3(0.80, 1.02, 0.055), Vector3.ONE, leaf); var hole := c.lamp(Color(0.55, 0.70, 0.90), 0.0, Vector3(0.95, 1.5, -3.80), 0.9)
	var p := c.person("commuter", Vector3(-0.12, 0, -1.12), 0.0, "sit", 1.0, 2); var face := c.lamp(Color(0.72, 0.86, 1.0), 0.9, Vector3(-0.05, 1.10, -0.42), 2.6, true); face.light_size = 0.12; c.lamp(Color(1.0, 0.72, 0.42), 0.8, Vector3(-1.2, 1.7, -3.0), 3.4); c.box(Mats.flat(Color(0.03, 0.03, 0.035), 0.5), Vector3(1.5, 0.03, 0.50), Vector3(0, 0.735, -0.62)); var lens := Stage.FAR + Vector3(0, 1.24, -0.10); c.lamp(Color(1.0, 0.92, 0.80), 0.9, Vector3(0.9, 2.1, -2.7), 2.6); M._tube(st, Stage.look(lens, Stage.FAR + Vector3(0.14, 1.12, -2.0)), "CAM 1987"); p.hand_to("r", Stage.FAR + Vector3(-0.30, 0.775, -0.74)); var rd := {on = true}
	st.every(func(t: float, _d: float) -> void: if rd.on: var line := fmod(t, 1.5) / 1.5; p.look_at_point(Stage.FAR + Vector3(0.26 - 0.52 * minf(1.0, line * 1.15), 1.05 - 0.02 * floorf(fmod(t, 6.0) / 1.5), -0.42)))
	K._snd(st, "channel", -2, 1.0, GLASS); await st.move(Vector3(0.42, 1.30, -0.55), GLASS, 1.1); st.room.snow = 0.4; st.room.k.mon_note = "HELLO"; await st.wait(0.7); K._snd(st, "channel", -4, 1.2, GLASS); st.room.k.erase("mon_note"); st.room.snow = 0.0; st.mark("reveal"); st.move(Vector3(-0.04, 1.53, -1.12), GLASS, 5.4, Stage.LIN); await st.wait(1.2); p.act("lean"); await st.wait(1.2)
	hole.light_energy = 0.5; st.tw(2.6, func(k: float) -> void: leaf.rotation.y = -0.80 * k); st.mark("key"); await st.wait(1.7); rd.on = false; p.look_at_point(lens); p.express("wide", 0.25); await st.wait(0.9); st.mark("peak"); st.snd.hush(3.0); await st.wait(1.0); st.mark("resolve"); await st.wait(1.7)

## You are in the collection now. Hold still.
func museumpiece() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._state(st, "year", 2099); st.dim(0.35, 0.4); var me := Vector3(-0.05, 1.60, -0.42); st.room.k.chair = Vector2(-1.45, -0.55); st.undo.append(func() -> void: st.room.k.chair = Vector2(0.12, -0.55)); st.light(0, Color(1.0, 0.93, 0.80), 0.0, Vector3(0.1, 2.35, -0.35)); st.light(1, Color(1.0, 0.95, 0.86), 0.0, Vector3(0.0, 2.35, 1.0)); st.tw(0.9, func(k: float) -> void: st.room.light_fx[0].light_energy = 1.0 * k; st.room.light_fx[1].light_energy = 1.5 * k)
	var br := Mats.flat(Color(0.75, 0.55, 0.18), 0.22, 1.0); var posts := [Vector3(-1.15, 0, 0.12), Vector3(-0.42, 0, 0.30), Vector3(0.42, 0, 0.30), Vector3(1.15, 0, 0.12)]
	for p: Vector3 in posts: st.D.cyl(br, 0.016, 0.88, p + Vector3(0, 0.44, 0)); st.D.cyl(br, 0.12, 0.022, p + Vector3(0, 0.011, 0)); st.D.ball(br, 0.028, p + Vector3(0, 0.90, 0))
	var rope := Mats.flat(Color(0.38, 0.03, 0.05), 0.95)
	for i in 3:
		for j in 22: var k := j / 21.0; st.D.ball(rope, 0.016, (posts[i] as Vector3).lerp(posts[i + 1], k) + Vector3(0, 0.84 - 0.20 * sin(k * PI), 0), Vector3(1.6, 1, 1.2))
	var kids := []; var yel := Color(1.0, 0.76, 0.05)
	for i in 9: var row := i / 5; var who: Dictionary = (Person.CAST["child_%d" % (1 + i % 4)] as Dictionary).duplicate(); who.head = ["g", "b", "b", "f", "g"][i % 5]; var p := st.D.person(who, Vector3(-0.78 + (i % 5) * 0.36 + 0.18 * row, 0, 0.74 + row * 0.42), PI + 0.10 * (2 - i % 5), "", 1.0 + 0.04 * (i % 3), 2 if row == 0 else 1); _school(p, yel, i); p.look_at_point(Vector3(1.05, 1.62, 0.95) if i % 2 else me); kids.append(p)
	var tch := st.D.person("guest_1", Vector3(1.10, 0, 0.98), PI + 0.75, "", 1.0, 2); var card := st.D.box(Mats.flat(Color(0.88, 0.86, 0.80), 0.9), Vector3(0.16, 0.22, 0.003), Vector3(0, 0.02, -0.06)); tch.hold(card, "r"); tch.act("read", Vector3.INF, true); await st.move(me, Vector3(0.0, 1.22, 1.0), 1.0); st.mark("reveal"); K._snd(st, "v_caller", -4, 1.1, Vector3(1.1, 1.5, 1.0)); await st.wait(0.8)
	for p: Person in kids: p.look_at_point(me)
	await st.move(me, Vector3(-0.60, 1.45, 1.95), 0.8); await st.wait(1.0); var k2: Person = kids[2]; k2.look_at_point(Vector3(-0.05, 0.0, -0.40)); await st.move(me, Vector3(-0.06, 1.02, 0.74), 0.6); await st.wait(0.45); st.mark("key"); k2.look_at_point(me + Vector3(0, -0.2, 0)); await st.wait(0.95)
	# one of them comes up to the rope and leans over it
	st.heard(k2); k2.look_at_point(me); st.move(me, Vector3(-0.05, 1.06, 0.50), 0.9); await k2.walk_to(Vector3(-0.05, 0, 0.49), 0.8, PI, "", 0.8); k2.stoop(0.35); var low := me + Vector3(0.03, -0.24, 0.10); st.move(low, Vector3(-0.05, 1.03, 0.42), 1.0); await st.wait(0.4); k2.look_at_point(low); await st.wait(0.7); st.mark("peak"); st.snd.hush(3.0); await st.wait(0.2); await st.tw(0.07, func(k: float) -> void: st.fx("lids", k)); await st.tw(0.12, func(k: float) -> void: st.fx("lids", 1.0 - k)); await st.wait(0.2); k2.express("wide", 1.0); k2.stoop(0.0); await st.wait(0.3); st.mark("resolve"); k2.act("point", low); await st.wait(1.2); await st.wash(Color("#f3efe2"), 0.55, 0.6)

## A child of a school party: a jumper up to the neck, and a hat that somebody bought to grow into
func _school(p: Person, col: Color, i: int) -> void:
	var wool := Chamber.tile("cloth", [Color(0.20, 0.30, 0.42), Color(0.62, 0.60, 0.54), Color(0.24, 0.36, 0.26)][i % 3], 0.95, 6.0)
	for m in p.meshes: for k in m.mesh.get_surface_count(): var f := m.mesh.surface_get_material(k); if f and String(f.resource_name) == "p_linen": m.set_surface_override_material(k, wool)
	var o := st.D.node(); var y := Chamber.tile("cloth", col, 0.9, 6.0); var dome := SphereMesh.new(); dome.radius = 0.122; dome.height = 0.118; dome.is_hemisphere = true; st.D._mesh(dome, y, Vector3.ZERO, Vector3.ZERO, o).scale = Vector3(0.92, 0.92, 1.06); st.D.cyl(y, 0.178, 0.022, Vector3(0, -0.006, 0.004), Vector3.ZERO, 0.118, o).scale = Vector3(0.94, 1, 1.08); st.D.cyl(Mats.flat(Color(0.12, 0.13, 0.20), 0.9), 0.1235, 0.020, Vector3(0, 0.012, 0), Vector3.ZERO, 0.1225, o).scale = Vector3(0.925, 1, 1.065); p.put_on(o, 0.086)

## There is more of it on the back.
func wesaid() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; _greens(); st.dim(0.8, 0.3); st.room.k.chair = Vector2(1.15, 0.15); st.undo.append(func() -> void: st.room.k.chair = Vector2(0.12, -0.55)); st.light(0, Color(1.0, 0.90, 0.72), 0.45, Vector3(-0.60, 1.65, -1.10)); var note := st.D.node(); var lidn: Node3D = st.room.n.flap; var home: Transform3D = lidn.global_transform * Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0.0, -0.0115, 0.155)); note.transform = home; st.D.box(Mats.flat(Color(0.93, 0.88, 0.62), 0.95), Vector3(0.150, 0.105, 0.0008), Vector3.ZERO, Vector3.ZERO, note); var pen := Color(0.10, 0.10, 0.30)
	st.D.write("DON'T", Vector3(0, 0.002, 0.0008), 0.050, pen, 0, 1.0, note, "h_tall"); st.D.write("DON'T PRESS ALL FOUR.\nTHREE IS FINE.\nTHREE WOULD HAVE\nBEEN LOVELY.", Vector3(0, 0, -0.0008), 0.0118, pen, PI, 1.0, note, "h_neat"); await st.move(Vector3(-0.84, 1.24, -1.24), Vector3(-0.915, 1.03, -1.65), 1.0); await st.wait(0.4); K._snd(st, "tape", -4, 1.5, note.position); await st.tw(0.4, func(k: float) -> void: note.transform = home * Transform3D(Basis(), Vector3(0, 0.0525, 0)) * Transform3D(Basis(Vector3.RIGHT, -0.5 * k), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, -0.0525, 0))); await st.wait(0.2)
	var from := note.position; var tilt := note.rotation.x; var to := Vector3(-0.915, 1.008, -1.657); K._snd(st, "paper", 0, 0.9, from); await st.tw(1.0, func(k: float) -> void: note.position = from.lerp(to, sqrt(k)) + Vector3(0.02 * sin(k * PI), 0.03 * sin(k * PI), 0); note.rotation = Vector3(tilt * (1.0 - k) + 0.95 * k, PI * k, 0.12 * sin(k * PI))); note.rotation = Vector3(0.95, PI, 0.0); st.mark("reveal"); st.move(Vector3(-0.900, 1.145, -1.460), to, 1.2); await st.wait(2.0)
	# what one of them was holding shut
	st.dim(0.25, 0.8); var steel := Chamber.surf("sheet", Color("#3a4642"), {metal = 0.6, gloss = 0.2, grime = 0.6}); var flap := st.D.node(Vector3(-0.07, 0.03, -1.915)); st.D.box(steel, Vector3(0.84, 0.66, 0.018), Vector3(0, 0.335, 0), Vector3.ZERO, flap); st.D.box(Mats.flat(Color(0.35, 0.35, 0.34), 0.3, 0.9), Vector3(0.10, 0.03, 0.03), Vector3(0, 0.60, 0.018), Vector3.ZERO, flap)
	var c := Chamber.new(); st.add_child(c); st.undo.append(func() -> void: c.queue_free()); c.room = st.room; c.position = Vector3(0, 0, 60); var pl := Place.new(c); pl.room({w = 0.86, h = 0.68, d = 7.0, wall = Chamber.surf("rock", Color("#4a4640"), {bump = 1.6, damp = 0.6}), floor = Chamber.surf("earth", Color("#3a322a"), {bump = 1.4}), ceil = Chamber.surf("rock", Color("#3a3732"))}); pl.finish(); c.lamp(Color(1.0, 0.86, 0.66), 0.55, Vector3(0, 0.45, 0.35), 2.4); K._through(st, Vector3(-0.07, 0.365, -1.925), 0.0, Vector2(0.84, 0.66), Transform3D(Basis(), Vector3(0, 0.335, 60)), 0.0, Color.BLACK, 1.5, 700.0)
	st.light(1, Color(1.0, 0.86, 0.66), 0.0, Vector3(-0.05, 0.55, -0.95)); st.tw(1.2, func(k: float) -> void: st.room.light_fx[1].light_energy = 0.55 * k); await st.move(Vector3(0.10, 0.62, -0.28), Vector3(-0.07, 0.30, -1.9), 1.5); await st.wait(0.25); st.mark("key"); st.tw(0.5, func(k: float) -> void: flap.rotation.x = 0.05 * k + 0.006 * sin(k * 50.0)); await st.wait(0.6); st.shake = 0.35; await st.tw(0.38, func(k: float) -> void: flap.rotation.x = 0.05 + 1.45 * k, Stage.IN); st.shake = 0.5; await st.wait(0.35); st.mark("peak")
	var sh := st.D.box(Mats.flat(Color(0.86, 0.84, 0.76), 0.95), Vector3(0.21, 0.001, 0.297), Vector3(0.16, 0.03, -0.95)); st.later(0.2, func() -> void: st.tw(1.5, func(k: float) -> void: sh.position = Vector3(0.16 - 0.22 * k, 0.03 + 0.09 * absf(sin(k * 5.0)), -0.95 - 0.95 * k); sh.rotation = Vector3(0.3 * sin(k * 9.0), k * 1.2, 0.2 * sin(k * 7.0)); sh.visible = k < 0.99, Stage.IN)); await st.move(Vector3(0.02, 0.50, -0.72), Vector3(-0.07, 0.30, -2.4), 2.4); st.mark("resolve"); await st.wait(1.5)
## The four small ones do not come up again
func _greens() -> void: st.every(func(_t: float, _d: float) -> void: for i in 4: st.room.press_part("green_%d" % (i + 1)))

## Three lids. Then two taps, politely.
func blinkfirst() -> void:
	st.tw(0.9, func(k: float) -> void: st.room.k.mirror_shift = 0.66 * k); st.undo.append(func() -> void: st.room.k.mirror_shift = 0.0); K._drop(st); K._torch(st, false); st.hide_hands = true; K._state(st, "shutter", true); st.room.k.shutter = 1.0; K._hide(st, "desk_eye"); K._hide(st, "eye_socket"); st.dim(0.5, 0.5); var P: Vector3 = st.pos("desk_eye"); var up := K.UPN; var B := Basis(Vector3.RIGHT, up.cross(Vector3.RIGHT), up); var e := Eye.new(); st.D.add_child(e); e.build(0.057); e.transform = Transform3D(B * Basis.from_scale(Vector3(1.52, 1.52, 0.42)), P - up * 0.003); e.blinks = false; e.look(Vector3(-0.5, 1.5, -1.0)); e.light(0.4); st.D.box(Mats.flat(Color(0.01, 0.007, 0.007), 0.4), Vector3(0.27, 0.20, 0.004), P - up * 0.075, Vector3(K.TILT - PI / 2, 0, 0))
	# between the wall of the hatch and its frame it is dark
	for s: float in [-1.0, 1.0]:
		var rim := Mats.flat(Color(0.012, 0.010, 0.010), 0.9); var across := st.D.box(rim, Vector3(0.46, 0.090, 0.003), Vector3.ZERO); across.transform = Transform3D(B, P + up * 0.054 + B.y * (s * 0.1662))
		var along := st.D.box(rim, Vector3(0.090, 0.42, 0.003), Vector3.ZERO); along.transform = Transform3D(B, P + up * 0.054 + B.x * (s * 0.1937))
	var l := st.light(0, Color(1.0, 0.92, 0.80), 0.5, P + Vector3(0.30, 0.45, 0.30)); l.light_energy = 0.5; var film := Mats.flat(Color(0.80, 0.74, 0.52, 0.42), 0.10); film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; var horn := Mats.flat(Color(0.200, 0.098, 0.044), 0.34); var lids := []
	for q: Array in [[film, 0.0638, Vector3.RIGHT, PI], [horn, 0.0650, Vector3.UP, 0.0]]:
		var hinge := st.D.node(); hinge.reparent(e, false); hinge.position = Vector3.ZERO; var dome := SphereMesh.new(); dome.radius = q[1]; dome.height = q[1]; dome.is_hemisphere = true; dome.radial_segments = 40; dome.rings = 16; var o := st.D._mesh(dome, q[0], Vector3.ZERO, Vector3(0, 0, q[3]) if q[2] == Vector3.RIGHT else Vector3(0, 0, -PI / 2), hinge); o.name = "Lid"; lids.append([hinge, q[2], -1.0 if q[3] == 0.0 else 1.0])
	var k := [0.0, 0.0]; st.every(func(_t: float, _d: float) -> void: for i in 2: var a: Array = lids[i]; (a[0] as Node3D).visible = k[i] > 0.01; (a[0] as Node3D).basis = Basis(a[1], -(a[2] as float) * lerpf(-0.62, 0.78, k[i]) if i == 0 else lerpf(0.95, -0.66, k[i])))
	var lid := func(i: int, to: float, dur: float) -> Signal: var a: float = k[i]; return st.tw(dur, func(x: float) -> void: k[i] = a + (to - a) * x)
	await st.move(P + Vector3(0.0, 0.30, 0.13), P, 1.1); e.look(st.base.origin); await st.wait(0.8); st.mark("reveal"); await st.wait(0.25)
	# the first is a lid like yours, the second is thin, the third is horn
	K._snd(st, "squelch", -4, 0.8, P); await st.tw(0.45, func(x: float) -> void: e.open = 1.0 - x); await st.wait(0.25); K._snd(st, "squelch", -6, 1.1, P); await st.tw(0.3, func(x: float) -> void: e.open = x); await lid.call(0, 1.0, 0.6); st.mark("key"); await st.wait(0.2); K._snd(st, "scrape", -10, 1.6, P); await lid.call(1, 1.0, 0.8); await st.wait(0.6)
	var pen := st.D.cyl(Mats.flat(Color(0.75, 0.62, 0.10), 0.5), 0.0038, 0.16, Vector3.ZERO); var R := Transform3D(Basis(Vector3.RIGHT, K.TILT) * Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, PI / 2), P + Vector3(0.17, -0.027, 0.115)); pen.transform = R
	st.mark("peak"); st.snd.hush(3.0)
	for i in 2: st.shake = 0.16; st.tw(0.16, func(x: float) -> void: pen.position = R.origin + Vector3(0, 0.022 * sin(x * PI), 0)); await st.wait(0.42)
	await st.wait(0.5); K._snd(st, "scrape", -12, 1.8, P); await lid.call(1, 0.0, 0.5); await lid.call(0, 0.0, 0.35); e.recognise(); st.move(P + Vector3(0.0, 0.225, 0.10), P, 1.2); await st.wait(0.8); st.mark("resolve"); await st.wait(1.4)

## Everything goes back to where it was. Somebody else is starting.
func resetting() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._power(st, "console", true); K._state(st, "year", 2004); var m := []; for i in 49: m.append(i % 3 != 1)
	K._state(st, "matrix", m); st.light(0, Color(1.0, 0.92, 0.80), 0.5, Vector3(-0.3, 1.9, -0.7)); var chair: Vector2 = Vector2(0.12, -0.55); st.room.k.chair = Vector2(1.0, 0.5); st.undo.append(func() -> void: st.room.k.chair = chair); var mug := st.D.item("mug_tea", Vector3(0.40, 0.925, -1.28), 0.4, 1.0); await st.move(Vector3(-0.62, 1.36, -0.62), Vector3(-0.17, 0.83, -1.13), 0.8); st.room.press_part("reset"); K._snd(st, "breaker", 2, 0.9); st.shake = 0.2; await st.wait(0.35); st.mark("reveal")
	for r in 7:
		var now: Array = st.g.state.matrix.duplicate()
		for i in 7: now[(6 - r) * 7 + i] = false
		st.g.state.matrix = now; K._snd(st, "click", -4, 1.3 - 0.06 * r, MX); await st.wait(0.07)
	st.g.state.year = 1987; K._snd(st, "counterset", 0); await st.wait(0.35); var a := mug.position; K._snd(st, "scrape", -12, 1.6, a); st.tw(0.7, func(k: float) -> void: mug.position = a.lerp(Vector3(-1.33, 1.08, -1.60), k) + Vector3(0, 0.30 * sin(k * PI), 0.10 * sin(k * PI))); st.later(0.72, func() -> void: K._snd(st, "clink", 0, 1.0, mug.position)); K._snd(st, "chair", 0, 1.1, Vector3(0.8, 0, 0)); var cf: Vector2 = st.room.k.chair; st.tw(0.8, func(k: float) -> void: st.room.k.chair = cf.lerp(chair, k)); await st.move(Vector3(-0.30, 1.50, -0.30), Vector3(0.05, 0.90, -1.35), 0.9); await st.wait(0.4); st.mark("key")
	# somebody in new shoes
	var p := st.D.person("starter", Vector3(-2.78, 0, 0.80), PI / 2, "", 1.0, 2); st.heard(p); st.light(1, Color(1.0, 0.94, 0.82), 0.7, Vector3(-1.2, 2.2, 0.5)); K._lift(st, 1.0, "-11"); st.sfx("ding"); await st.move(Vector3(0.45, 1.56, 0.62), Vector3(-2.2, 1.15, 0.75), 1.4); p.walk_to(Vector3(-1.15, 0, 0.70), 0.9, PI / 2 - 0.2, "", 1.9); K._snd(st, "squeak", -6, 1.2, Vector3(-1.5, 0, 0.7)); await st.wait(1.7); p.act("look_behind"); await st.wait(0.9)
	# the microphone is in front of your mouth
	var mic := st.D.node(); var grey := Mats.flat(Color(0.52, 0.53, 0.53), 0.32, 0.45); var mesh := Mats.flat(Color(0.36, 0.365, 0.37), 0.45, 0.25); st.D.ball(mesh, 0.027, Vector3.ZERO, Vector3(1, 1.08, 1), mic)
	for i in 7: var ring := -1.05 + 0.35 * i; st.D.cyl(Mats.flat(Color(0.07, 0.07, 0.075), 0.5, 0.6), 0.0272 * cos(ring) + 0.0006, 0.0016, Vector3(0, 0.0290 * sin(ring), 0), Vector3.ZERO, -1, mic)
	st.D.cyl(grey, 0.0290, 0.006, Vector3.ZERO, Vector3.ZERO, -1, mic); st.D.cyl(grey, 0.0135, 0.030, Vector3(0, -0.040, 0), Vector3.ZERO, 0.017, mic)
	st.D.cyl(Mats.flat(Color(0.25, 0.02, 0.02), 0.3, 0, 1.6, Color(1.0, 0.10, 0.05)), 0.0284, 0.0018, Vector3(0, -0.0050, 0), Vector3.ZERO, -1, mic)
	# the neck comes from below the picture and bends towards your mouth
	var turn := Basis(Vector3.BACK, -0.42) * Basis(Vector3.RIGHT, 0.62); var neck := st.D.node(); var p0 := turn * Vector3(0, -0.052, 0); var p1 := turn * Vector3(0, -0.150, 0); var p2 := Vector3(-0.10, -0.42, -0.02)
	for i in 40: var t := i / 39.0; var on := p0.lerp(p1, t).lerp(p1.lerp(p2, t), t); var way := (p1 - p0).lerp(p2 - p1, t).normalized(); st.D.cyl(grey if i % 2 else mesh, 0.0076 if i % 2 else 0.0066, 0.0125, on, Vector3.ZERO, -1, neck).basis = Basis(Quaternion(Vector3.UP, way))
	var u := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: var at := st.base * Transform3D(Basis(), Vector3(-0.128, -0.330 + 0.242 * u.k, -0.215)); neck.global_transform = at; mic.global_transform = at * Transform3D(turn, Vector3.ZERO)); st.light(2, Color(1.0, 0.92, 0.80), 0.22, Vector3(0.75, 1.75, 0.55)); await K._to(st, u, "k", 1.0, 0.8); st.mark("peak"); await st.wait(0.5); st.mark("resolve"); await st.wait(0.45); p.look_at_point(Vector3(0.98, 1.60, 1.95)); await st.wait(1.0); p.express("smile", 0.5); await st.wait(1.6)

## You from behind, in detail. It is not on the picture. Your hair moves.
func behindme() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; st.dim(0.22, 0.6); K._state(st, "figure", 0); var seat := Vector3(0.12, 0, -0.52); st.room.body.layers(0); st.undo.append(func() -> void: st.room.body.layers(Room.V_BODY)); var me := st.D.person("guard", seat, PI, "sit", 1.0, 2); me.layers(Room.V_BODY); me.look_at_point(GLASS); st.room.k.chair = Vector2(0.12, -0.52); var hq := {blow = 0.0, z = 1.35}
	# loose hair at the back of the head, to be breathed on
	var tuft := MultiMesh.new(); tuft.transform_format = MultiMesh.TRANSFORM_3D; var sb := CylinderMesh.new(); sb.top_radius = 0.0001; sb.bottom_radius = 0.0011; sb.height = 1.0; sb.radial_segments = 4; sb.rings = 1; tuft.mesh = sb; tuft.instance_count = 260; var to := MultiMeshInstance3D.new(); to.multimesh = tuft; to.material_override = Mats.flat(Color(0.10, 0.06, 0.035), 0.6); to.layers = Room.V_BODY; st.D.add_child(to); var hs := []
	for i in 260: var an := randf_range(-1.0, 1.0); var el := randf_range(-0.35, 0.75); hs.append([Vector3(sin(an) * cos(el), sin(el), cos(an) * cos(el)), randf_range(0.034, 0.078), randf() * TAU])
	st.every(func(t: float, _d: float) -> void: var hd: Vector3 = me.bone_at("head") + Vector3(0, 0.075, 0.012); for i in hs.size(): var h: Array = hs[i]; var o: Vector3 = h[0]; var lay := (Vector3(0, -1.0, 0.25) + o * 0.35).normalized(); var up := (o * 0.8 + Vector3(0.75 * sin(h[2]) * 0.5 + 0.55, 0.30 + 0.35 * sin(t * 17.0 + h[2]), 0.1)).normalized(); var dir := lay.lerp(up, clampf(hq.blow, 0.0, 1.35)).normalized(); var root := hd + o * Vector3(0.080, 0.105, 0.098); var x := Transform3D(Basis(Quaternion(Vector3.UP, dir)), root + dir * (h[1] as float) * 0.5); x.basis = x.basis * Basis.from_scale(Vector3(1, h[1], 1)); tuft.set_instance_transform(i, x))
	M._tube(st, Stage.look(Vector3(0.45, 1.42, 1.35), Vector3(0.12, 1.12, -0.6)), "CAM 1  DOOR"); st.light(0, Color(0.85, 0.95, 0.90), 0.55, Vector3(0.65, 1.95, 0.45)); _matte(st, 0, 0.0); await st.move(Vector3(0.12, 1.14, -0.56), GLASS + Vector3(0, -0.02, 0), 1.0); st.tw(4.6, func(k: float) -> void: st.fov = -14.0 * k); st.move(Vector3(-0.045, 1.520, -1.255), GLASS, 4.6); st.mark("reveal"); await st.wait(0.9)
	M._cut_tube(st, func() -> void: st.room.k.cctv_at = Stage.look(Vector3(0.42, 1.44, 0.62), Vector3(0.12, 1.12, -0.60))); await st.wait(1.3); st.snd.hush(9.0); M._cut_tube(st, func() -> void: st.room.k.cctv_at = Stage.look(me.bone_at("head") + Vector3(0.13, 0.15, 0.37), me.bone_at("head") + Vector3(0.0, 0.05, 0.0))); st.mark("key"); await st.wait(1.6); st.mark("peak"); await st.wait(0.12); await K._to(st, hq, "blow", 1.35, 0.40, Stage.OUT); await st.wait(0.75); me.express("fear", 0.8); K._to(st, hq, "blow", 0.10, 1.1); await st.wait(0.5); st.mark("resolve"); await st.wait(1.4)

## A thing that only exists on a screen has to be somewhere when the screen goes dark.
func offscreen() -> void:
	K._drop(st); K._torch(st, false); st.hide_hands = true; K._state(st, "screen", false); st.dim(0.0, 0.6); st.room.k.figure_real = true; st.undo.append(func() -> void: st.room.k.erase("figure_real")); st.room.figure.visible = false; st.room.body.layers(0); st.undo.append(func() -> void: st.room.body.layers(Room.V_BODY)); st.later(0.25, func() -> void: st.mark("reveal"))
	var me := st.D.person("guard", Vector3(0, 0, -0.6), PI, "", 1.0, 2); me.layers(Room.V_BODY); var it := st.D.thing(Vector3(0.52, 0, 1.7), PI); it.layers(Room.V_BODY); var glass := _mirror(st, GLASS + Vector3(0, 0, 0.056), Vector2(1.04, 0.65), Color(0, 0, 0)); var l := st.light(0, Color(0.72, 0.82, 1.0), 0.0, Vector3(-0.55, 1.75, -1.35)); st.light(1, Color(0.60, 0.72, 1.0), 0.0, Vector3(0.55, 1.95, -0.9)); var q := {z = 1.7}
	st.every(func(_t: float, d: float) -> void: var o := st.base.origin; me.place(Vector3(o.x, 0, o.z + 0.10), PI); me.look_at_point(GLASS + Vector3(0, 0.02, 0)); it.position = Vector3(lerpf(0.60, 0.40, (1.7 - q.z) / 1.7) + o.x * 0.6, 0, q.z); it.rotation.y = PI)
	st.tw(1.6, func(k: float) -> void: glass.albedo_color = Color(1.5, 1.6, 1.8) * k; l.light_energy = 0.65 * k); it.look_at_point(Vector3(1.5, 1.2, -1.7)); await st.move(Vector3(0.62, 1.50, -0.72), GLASS + Vector3(-0.05, 0, 0), 1.0); st.move(Vector3(-0.12, 1.56, -0.86), GLASS, 2.6); await st.wait(2.6)
	st.tw(2.4, func(k: float) -> void: q.z = 1.7 - 1.86 * k); st.later(0.7, func() -> void: st.tw(1.6, func(k: float) -> void: st.room.light_fx[1].light_energy = 0.55 * k)); await st.wait(1.6); st.mark("key"); await st.wait(1.1); st.snd.hush(4.0); await st.wait(0.5)
	it.look_at_point(GLASS + Vector3(0.3, 0, -0.9)); me.express("wide", 0.9); it.express("wide", 1.0); K._snd(st, "gasp_me", -4, 1.0, st.base.origin); st.mark("peak"); await st.move(Vector3(-0.10, 1.56, -1.00), GLASS + Vector3(0.06, 0.02, 0), 1.0); st.mark("resolve"); await st.wait(1.6)

## Nine times, at your speed. Then once more.
## ("signal" is a word of the language: the stage has to look for signal_, see the report)
func signal_() -> void:
	K._drop(st); K._hide(st, "mat"); st.dim(0.12, 0.4); await st.move(Vector3(0.28, 1.56, 0.42), Vector3(0.02, 0.35, 1.95), 0.8); K._state(st, "flash", true)
	for i in 3: st.g.state.flash = true; K._snd(st, "click", 0, 1.0, st.base.origin); await st.wait(0.12); st.g.state.flash = false; K._snd(st, "click", -3, 0.9, st.base.origin); await st.wait(0.12)
	st.hide_hands = true; await st.wait(0.75)
	# the light on the other side: a real lamp behind a real gap
	for mi: MeshInstance3D in st.room.n.door_leaf.find_children("*", "MeshInstance3D", true, false) + ([st.room.n.door_leaf] if st.room.n.door_leaf is MeshInstance3D else []): var was := mi.cast_shadow; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.undo.append(func() -> void: mi.cast_shadow = was)
	var wall := st.D.box(Mats.flat(Color.BLACK), Vector3(3.0, 2.4, 0.03), Vector3(0, 1.225, 2.02)); wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; var slit := Mats.flat(Color(0.2, 0.18, 0.1), 0.6, 0, 0.0, Color(1.0, 0.92, 0.72)); st.D.box(slit, Vector3(0.98, 0.022, 0.004), Vector3(0, 0.013, 1.985)); var L := SpotLight3D.new(); st.D.add_child(L); L.light_color = Color(1.0, 0.92, 0.72); L.spot_range = 4.0; L.spot_angle = 62.0; L.spot_attenuation = 0.6; L.shadow_enabled = true; L.shadow_bias = 0.01; L.shadow_normal_bias = 0.2; L.light_size = 0.01; L.light_energy = 0.0; L.light_volumetric_fog_energy = 0.0; L.position = Vector3(0, 0.085, 2.75); L.rotation = Vector3(-0.055, 0, 0)
	var glow := st.light(0, Color(1.0, 0.92, 0.72), 0.0, Vector3(0, 0.05, 1.86)); var foggy := glow.light_volumetric_fog_energy; glow.light_volumetric_fog_energy = 0.0; st.undo.append(func() -> void: glow.light_volumetric_fog_energy = foggy); var on := func(v: float) -> void: slit.emission_energy_multiplier = 9.0 * v; L.light_energy = 16.0 * v; glow.light_energy = 0.7 * v
	st.move(Vector3(0.34, 0.17, 0.98), Vector3(-0.02, 0.05, 1.98), 2.0)
	for i in 9:
		on.call(1.0); K._snd(st, "click", -6, 0.8, Vector3(0, 0.1, 2.2))
		if i == 0: st.mark("reveal")
		await st.wait(0.34 if i == 0 else 0.12); on.call(0.0); await st.wait(0.13)
	st.mark("key"); st.snd.hush(5.0); await st.wait(1.3); on.call(1.0); st.mark("peak"); await st.wait(1.4); on.call(0.0); await st.wait(1.1)
	var feet := []; for s: float in [-1.0, 1.0]: feet.append(st.D.box(Mats.flat(Color(0.004, 0.004, 0.004), 1.0), Vector3(0.105, 0.06, 0.05), Vector3(s * 0.12 - 0.04, 0.03, 1.978)))
	var fp: Vector3 = st.pos("cat_flap"); var dark := Mats.flat(Color(0.012, 0.010, 0.008, 0.93), 1.0); dark.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; dark.metallic_specular = 0.0
	for s: float in [-1.0, 1.0]:
		st.D.cyl(dark, 0.027, 0.190, Vector3(fp.x + s * 0.043, fp.y - 0.096, fp.z - 0.009), Vector3(0, 0, s * 0.035), 0.021).scale.z = 0.03
		st.D.ball(dark, 0.031, Vector3(fp.x + s * 0.050, fp.y - 0.205, fp.z - 0.011), Vector3(1.0, 0.62, 0.03))
	st.move(Vector3(0.26, 0.175, 1.14), Vector3(-0.03, 0.10, 1.98), 1.6)
	await st.tw(0.30, func(k: float) -> void: on.call(k)); await st.wait(0.25)
	st.mark("resolve"); await st.wait(1.6)
