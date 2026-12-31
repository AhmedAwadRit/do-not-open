extends Place
## This room again: seen from its door, in another colour, at another time, too large or too small.

const FURN := ["papers", "console", "monitor", "north", "cabinet", "east", "west"]
func part_of(o: Node3D, n: String) -> Node3D: return o.find_child(n, true, false)
func set_clock(o: Node3D, minutes: float) -> void:
	for q in [["clock_h", 720.0], ["clock_m", 60.0]]: var h := part_of(o, q[0]); if h: h.transform = c.room.home(q[0]) * Transform3D(Basis(Vector3.BACK, -minutes / q[1] * TAU), Vector3.ZERO)
func recolour(o: Node3D, col: Color, not_ := "") -> void:
	for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
		if not_ and String(mi.name).begins_with(not_): continue
		for i in mi.mesh.get_surface_count(): var m: Material = mi.get_active_material(i); if m is ShaderMaterial or m is StandardMaterial3D: mi.set_surface_override_material(i, Chamber.dyed(m, col))
## The chair of the room, turned so that it looks to +z when yaw is 0.
func swivel(at: Vector3, yaw := 0.0) -> Node3D: var ch: Node3D = c.room.n.chair.duplicate(); c.add_child(ch); c._all_seen(ch); ch.position = at; ch.rotation.y = yaw; return ch
func monitor_light(col: Color, e: float) -> AreaLight3D: return panel(col, e, Vector2(1.0, 0.62), Vector3(-0.05, 1.53, -3.70), Vector3(0, -0.07, 1), 5.5)

func _morning() -> void: ## six o'clock, with the sun in, eleven floors down
	s.w = 4.4; s.h = 2.6; s.d = 4.0; var o := await twin(); set_clock(o, 360.0); part_of(o, "chair2").rotation.y = 2.2
	# a window that your room does not have
	await c.rest(); var wn := c.node(Vector3(2.17, 1.55, -2.95), -PI / 2); var g := QuadMesh.new(); g.size = Vector2(0.96, 0.82); c._mesh(g, Chamber.glows(Color(1.0, 0.72, 0.42), 5.0), Vector3(0, 0.42, 0.0), Vector3.ZERO, wn); var wd := Mats.flat(Color(0.85, 0.80, 0.72), 0.5); for q: Array in [[Vector3(1.08, 0.06, 0.07), Vector3(0, 0.86, 0.03)], [Vector3(1.16, 0.05, 0.12), Vector3(0, -0.02, 0.05)], [Vector3(0.06, 0.90, 0.07), Vector3(-0.51, 0.42, 0.03)], [Vector3(0.06, 0.90, 0.07), Vector3(0.51, 0.42, 0.03)], [Vector3(0.035, 0.82, 0.04), Vector3(0, 0.42, 0.02)], [Vector3(0.96, 0.035, 0.04), Vector3(0, 0.44, 0.02)]]: c.box(wd, q[0], q[1], Vector3.ZERO, wn)
	await c.rest(); prop("palm", Vector3(2.02, 1.62, -2.72), 0.4, Color.WHITE, 0.42)
	await c.rest(); var sun := beam(Color(1.0, 0.66, 0.36), 30.0, Vector3(2.10, 2.02, -2.95), Vector3(-1.2, 0.35, -3.05), 34, 7.0, 0.01); var im := Image.create(128, 128, false, Image.FORMAT_RGB8); im.fill(Color.BLACK); for x in range(26, 102): for y in range(30, 98): if absi(x - 64) > 2 and absi(y - 64) > 2: im.set_pixel(x, y, Color.WHITE)
	await c.rest(); sun.light_projector = ImageTexture.create_from_image(im); fill(Color(1.0, 0.62, 0.42), 1.1, Vector3(1.4, 1.7, -2.7), 3.2); fill(Color(0.95, 0.66, 0.62), 0.9, Vector3(0, 2.2, -1.3), 4.5); key(Color(1.0, 0.82, 0.66), 1.0, Vector3(0.4, 2.3, -1.4), 4.5, 0.2); air(Color(1.0, 0.70, 0.58), 0.28, Vector3(4.4, 2.6, 4.0), Vector3(0, 1.3, -2.0))
	await c.rest(); var you := who("guard", Vector3(-0.32, 0, -2.30), 0.95); await c.rest(); var rel := who("relief", Vector3(0.62, 0, -2.42), -1.0, "talk"); do(you, "express", "smile", 0.9); do(rel, "express", "smile", 0.7); do(you, "look", w_(Vector3(0.6, 1.6, -2.4))); do(rel, "look", w_(Vector3(-0.3, 1.6, -2.3))); prop("clipboard2", Vector3(-0.02, 1.06, -2.06), 0.9, Color.WHITE, 0.9).rotation.x = -0.9; prop("flask", Vector3(0.95, 0.80, -3.35), 0.3, Color("#3f6a4a")); prop("satchel", Vector3(-0.95, 0, -2.15), 0.6)
	await c.rest(); dust(110, Color(1.0, 0.80, 0.55), 0.8, 0.008); haze(0.03, Color(1.0, 0.85, 0.7)); out(Color(1.0, 0.72, 0.46), 9)
	await c.rest(); tick(func(t: float, _d: float) -> void: var k := smoothstep(3.0, 3.7, t); you.rotation.y = lerpf(0.95, 0.10, k); if t > 3.0: do(you, "look", w_(Vector3(0, 1.58, 1.0))); do(you, "hand", "r", w_(Vector3(-0.30, 1.53, -2.09))); do(you, "express", "smile", 0.5); do(you, "express", "purse", 0.6))

func _selfroom() -> void: ## a guard from behind; on the monitor a guard from behind, and somebody in a doorway
	s.w = 4.4; s.h = 2.6; s.d = 4.0; var o := await twin(); part_of(o, "chair2").position = Vector3(-0.02, 0, -0.60); part_of(o, "chair2").rotation.y = PI; await c.rest(); var p := who("guard", Vector3(-0.03, 0, -2.62), PI, "sit"); alive(p, 1.4)
	# the picture: a camera in your room, behind you. Only it can see who stands in the door.
	await c.rest(); var only := 1 << 12; var sv := SubViewport.new(); sv.size = Vector2i(400, 252); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.msaa_3d = Viewport.MSAA_DISABLED; sv.positional_shadow_atlas_size = 512; c.add_child(sv); var cam := Camera3D.new(); cam.cull_mask = 1 | Chamber.OWN | only; cam.fov = 58; sv.add_child(cam); cam.global_transform = Transform3D(c.global_transform.basis * Basis.looking_at(Vector3(-0.16, -0.24, -1.0)), w_(Vector3(0.42, 2.02, 1.75))); var ca := CameraAttributesPractical.new(); ca.exposure_multiplier = 2.2; cam.attributes = ca
	await c.rest(); var me := who("guard", Vector3(0.10, 0, 0.16), PI); for v: VisualInstance3D in me.find_children("*", "VisualInstance3D", true, false): v.set_meta("only", only); v.layers = only
	await c.rest(); var scr := QuadMesh.new(); scr.size = Vector2(1.02, 0.64); var sm := ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded; uniform sampler2D pic : source_color, filter_linear; void fragment(){ vec2 u = UV; u += (u - 0.5) * dot(u - 0.5, u - 0.5) * 0.06; float l = dot(texture(pic, u).rgb, vec3(0.3, 0.6, 0.1)); l = pow(l, 0.75); float ln = 0.80 + 0.20 * sin(u.y * 790.0); float roll = 0.92 + 0.08 * sin(u.y * 5.0 - TIME * 1.6); vec2 e = smoothstep(vec2(0.0), vec2(0.05), u) * smoothstep(vec2(0.0), vec2(0.05), 1.0 - u); ALBEDO = (vec3(0.16, 1.0, 0.46) * l * 2.4 + vec3(0.006, 0.050, 0.022)) * ln * roll * e.x * e.y; }"; sm.shader = sh; sm.set_shader_parameter("pic", sv.get_texture()); var sq := c._mesh(scr, sm, Vector3(-0.05, 1.53, -3.735), Vector3(-0.06, 0, 0), null); sq.set_meta("only", 1 << 0); sq.name = "screen_pic"
	await c.rest(); tick(func(_t: float, _d: float) -> void: c.room.k.mon_text = ""); var ch := part_of(o, "clock_h"); var cm := part_of(o, "clock_m"); tick(func(t: float, _d: float) -> void: for q in [[cm, "clock_m", 40.0], [ch, "clock_h", 480.0]]: if q[0]: q[0].transform = c.room.home(q[1]) * Transform3D(Basis(Vector3.BACK, 2.0 + t / q[2] * TAU), Vector3.ZERO))
	await c.rest(); var l := monitor_light(Color(0.32, 1.0, 0.58), 3.4); flicker(l, 0.05, 0.7); fill(Color(0.25, 0.55, 0.42), 0.18, Vector3(0, 2.2, -1.4), 4.5); air(Color(0.30, 0.75, 0.52), 0.045, Vector3(4.4, 2.6, 4.0), Vector3(0, 1.3, -2.0)); dust(20, Color(0.5, 1, 0.7), 0.3); out(Color(0.40, 1.0, 0.65), 1.8, Vector3(0, 1.5, -2.6))

func _mirror() -> void: ## not a mirror: half a second late, and it keeps its hand up
	s.w = 4.4; s.h = 2.6; s.d = 4.0; var o := await twin(); o.scale.x = -1.0; part_of(o, "chair2").rotation.y = -0.7
	await c.rest(); var p := who("guard", Vector3(0.04, 0, -0.98), 0.0); do(p, "look", w_(Vector3(0, 1.56, 1.06))); alive(p); pass
	await c.rest(); var t2 := c.item("flashlight", Vector3(-0.30, 0.98, -0.70), 0.0); var tl := beam(Color(1.0, 0.92, 0.78), 5.0, Vector3(-0.30, 1.0, -0.62), Vector3(0.25, 0.75, 1.2), 26, 4.0, 0.02); c.ball(Chamber.glows(Color(1.0, 0.94, 0.80), 7.0), 0.020, Vector3(-0.30, 0.985, -0.58)); t2.name = "torch"
	await c.rest(); monitor_light(Color(0.32, 1.0, 0.58), 1.1); key(Color(0.62, 0.78, 1.0), 1.3, Vector3(0.7, 2.35, -2.3), 5.0, 0.1); beam(Color(1.0, 0.92, 0.80), 3.6, Vector3(0.15, 1.75, 0.55), Vector3(0, 1.25, -1.0), 38, 4.0, 0.04, false); fill(Color(0.45, 0.58, 0.85), 0.22, Vector3(0, 2.2, -1.6), 4.5); air(Color(0.42, 0.55, 0.75), 0.07, Vector3(4.4, 2.6, 4.0), Vector3(0, 1.3, -2.0)); dust(20); out(Color(0.60, 0.78, 1.0), 1.6); tl.name = "tl"
	await c.rest(); tick(func(t: float, _d: float) -> void:
		if t > 2.6: do(p, "hand", "l", w_(Vector3(0.34, 1.52 + 0.012 * sin(t * 1.7), -0.60))); do(p, "express", "sad", 0.35 * smoothstep(4.0, 6.0, t))
		p.position.z = -0.98 + 0.22 * smoothstep(3.4, 6.4, t))

func _inside() -> void: ## the door from behind. Someone has sat here
	var cc := surf("concrete", Color("#6d7a84"), {grime = 0.8, damp = 0.5}); room({w = 3.8, h = 2.9, d = 7.0, wall = cc, floor = surf("concrete", Color("#59646c"), {grime = 0.9, path = 1.0, gloss = 0.12}), ceil = surf("concrete", Color("#4c565e"), {damp = 0.7}), lining = false})
	await c.rest(); for k in [-1, 1]: s.block(cc, Vector3(0.34, 2.9, 0.34), Vector3(k * 1.60, 0, -0.32)); s.block(surf("plate", Color("#3c454b"), {metal = 0.7}), Vector3(0.12, 2.18, 0.10), Vector3(k * 0.61, 0, -0.17))
	await c.rest(); s.block(surf("plate", Color("#3c454b"), {metal = 0.7}), Vector3(1.34, 0.14, 0.10), Vector3(0, 2.10, -0.17)); s.block(cc, Vector3(3.8, 0.30, 0.30), Vector3(0, 2.60, -0.30))
	await c.rest(); var d := c.room.n.door_leaf.duplicate() as Node3D; for a in d.find_children("*", "Area3D", true, false) + d.find_children("*", "StaticBody3D", true, false): a.queue_free()
	await c.rest(); d.visible = true; for q in d.find_children("*sign*", "", true, false): q.visible = false
	await c.rest(); c.add_child(d); c._all_seen(d); d.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10)) * c.room.home("door_leaf"); d.visible = true
	await c.rest(); sign_("DO NOT OPEN", Vector3(0, 1.62, -0.215), Vector2(0.70, 0.25), 0.105, Color(0.90, 0.88, 0.80), Color(0.64, 0.07, 0.05), PI); write("they hate it when you do that.", Vector3(0.02, 1.435, -0.222), 0.062, Color(0.93, 0.92, 0.86), PI, 1.0, null, "h_small").rotation.z = 0.02
	# somebody's evenings: scratches at hand height, marks by the frame
	await c.rest(); for i in 46: var x := 0.33 + rnd(-0.12, 0.12); c.box(Mats.flat(Color(0.62, 0.64, 0.62), 0.45, 0.7), Vector3(0.0022, rnd(0.05, 0.22), 0.0012), Vector3(-x, 1.08 + rnd(-0.18, 0.12), -0.205), Vector3(0, 0, rnd(-0.25, 0.25)))
	await c.rest(); for i in 85: var g := i / 5; c.box(Mats.flat(Color(0.80, 0.82, 0.80), 1.0), Vector3(0.005, 0.085, 0.003), Vector3(-0.98 - (g % 4) * 0.115 - (i % 5) * 0.017 + (0.036 if i % 5 == 4 else 0.0), 1.72 - (g / 4) * 0.13, -0.142), Vector3(0, 0, 1.05 if i % 5 == 4 else rnd(-0.08, 0.08)))
	await c.rest(); prop("chair", Vector3(0.62, 0, -1.22), PI + PI - 0.22); prop("blanket", Vector3(1.25, 0, -0.75), 0.3, Color("#7a8088"), 1.0); c.item("mug", Vector3(0.98, 0, -1.05), 0.4); prop("candle", Vector3(1.30, 0.16, -0.72), 0.4, Color.WHITE, 0.9); prop("conduitbox", Vector3(1.02, 1.45, -0.16), PI); prop("pipes", Vector3(-1.38, 2.34, -0.24), PI)
	await c.rest(); prop("bulkhead", Vector3(0, 2.42, -0.22), PI); key(Color(0.78, 0.88, 1.0), 2.6, Vector3(0.0, 2.36, -0.62), 5.0, 0.08); key(Color(0.60, 0.72, 0.95), 1.4, Vector3(-1.1, 2.3, -2.9), 5.5, 0.1); fill(Color(0.6, 0.7, 0.9), 0.22, Vector3(0.5, 1.2, -2.6), 4.0); air(Color(0.55, 0.66, 0.82), 0.10); dust(30, Color(0.8, 0.9, 1), 0.4); haze(-0.4); out(Color(0.7, 0.8, 1.0), 0.0)

func _nested() -> void: ## not any smaller yourself
	s.w = 2.8; s.h = 2.7; s.d = 5.6; var pap := surf("paper", Color("#5c7394"), {ink = "stripe", ink_m = 0.5, a = Color("#4c6284"), b = Color("#9a8a62"), damp = 0.3}); var low := surf("wood", Color("#34435c"), {gloss = 0.25}); var fl := surf("check", Color("#7a7f8a")); var cl := surf("plaster", Color("#7f8ea6")); var wd := surf("wood", Color("#2c394f"), {gloss = 0.3}); var z := 0.0; var y := 0.0; var k := 1.0; var ds := []
	await c.rest(); for i in 7:
		await c.rest(); var D := 1.95 if i == 0 else 1.75; var ns := k * 0.68; var W := 2.8; var H := 2.75; s.xf = Transform3D(Basis().scaled(Vector3.ONE * k), Vector3(0, y, z)); var hw := 1.06 * 0.68; var hh := 2.06 * 0.68; var up := 0.16 if i < 6 else 0.0
		s.sheet(fl, Vector3(-W / 2, 0, -0.14 if i == 0 else 0.0), Vector3.RIGHT, Vector3.FORWARD, Vector2(W, D), Vector4.ZERO, 1.0); s.sheet(cl, Vector3(-W / 2, H, -D - 0.14), Vector3.RIGHT, Vector3.BACK, Vector2(W, D + 0.14), Vector4.ZERO, 2.0)
		for sd in [-1, 1]: var o := Vector3(sd * W / 2, 0, 0.0 if sd < 0 else -D); var u := Vector3.FORWARD if sd < 0 else Vector3.BACK; s.sheet(low, o, u, Vector3.UP, Vector2(D, 0.9), Vector4(0, 9, 0, 0)); s.sheet(pap, o + Vector3.UP * 0.9, u, Vector3.UP, Vector2(D, H - 0.9), Vector4(9, 0, 0, 0), 0.0, Vector2(0, 0.9)); s.trim(wd, Shell.skirt(), o, o + u * D, u.cross(Vector3.UP)); s.trim(wd, Shell.rail(), o + Vector3.UP * 0.9, o + u * D + Vector3.UP * 0.9, u.cross(Vector3.UP)); s.trim(wd, Shell.cove(), o + Vector3.UP * H, o + u * D + Vector3.UP * H, u.cross(Vector3.UP))
		var b := Vector3(-W / 2, 0, -D); s.wall(low, b, Vector3.RIGHT, Vector3.UP, Vector2(W, 0.9), [Rect2(W / 2 - hw / 2, up, hw, hh)], Vector4(0, 9, 0, 0)); s.wall(pap, b + Vector3.UP * 0.9, Vector3.RIGHT, Vector3.UP, Vector2(W, H - 0.9), [Rect2(W / 2 - hw / 2, up - 0.9, hw, hh)], Vector4(9, 0, 0, 0), 0.0, Vector2(0, 0.9)); s.reveal(wd, b, Vector3.RIGHT, Vector3.UP, Rect2(W / 2 - hw / 2, up, hw, hh), 0.20, true); s.trim(wd, Shell.cove(), b + Vector3.UP * H, b + Vector3(W, H, 0), Vector3.BACK); s.block(wd, Vector3(hw + 0.3, up, 0.26), Vector3(0, 0, -D + 0.13)) if up > 0.0 else null; for sd in [-1, 1]: s.trim(wd, Shell.rail(), b + Vector3(0 if sd < 0 else W / 2 + hw / 2 + 0.10, 0.9, 0), b + Vector3(W / 2 - hw / 2 - 0.10 if sd < 0 else W, 0.9, 0), Vector3.BACK, 1.0 if sd < 0 else 0.0, 0.0 if sd < 0 else 1.0)
		await c.rest(); var ly := y + H * k; var pz := z - D * k * 0.52; var e := [1.5, 0.75, 0.6, 0.5, 0.45, 0.5, 1.2][i] as float; prop("shade", Vector3(0.34 * k, ly, pz), 0, Color.WHITE, k * 0.8); var l := c.lamp(WARM, e * k, Vector3(0.34 * k, ly - 0.52 * k, pz), 3.6 * k + 0.1, i < 3); l.shadow_bias = 0.02 * k; l.light_size = 0.03 * k
		await c.rest(); y += up * k; z -= D * k; var dr := c.door(Vector3(0, y, z + 0.06 * k), ns); var lf := part_of(dr, "door_leaf"); ds.append(lf); z -= 0.14 * k; k = ns
	await c.rest(); s.xf = Transform3D(); air(Color(0.55, 0.65, 0.85), 0.16); dust(24); haze(-0.4); out(Color(1.0, 0.80, 0.55), 4.5)
	await c.rest(); var h: Transform3D = c.room.home("door_leaf"); tick(func(t: float, _d: float) -> void: for i in 6: var a := smoothstep(0.0, 1.0, (t - 2.0 - i * 0.62) / 1.1); ds[i].transform = h * Transform3D(Basis(Vector3.UP, -1.75 * a), Vector3.ZERO))

func _spiral() -> void: ## left, and left, and left
	s.w = 3.0; s.h = 2.6; s.d = 7.0; var pap := surf("paper", Color("#3f6f70"), {ink = "ogee", ink_m = 0.62, a = Color("#2c5254"), b = Color("#b09a5a")}); var low := surf("wood", Color("#4b3222"), {gloss = 0.3}); var wd := surf("wood", Color("#3a2618"), {gloss = 0.35}); var fl := surf("planks", Color("#6e4c2e"), {gloss = 0.18, turn = true}); var cl := surf("plaster", Color("#a3b0a4")); var N := 96
	await c.rest(); var mid := []; var fw := []; var ks := []; var al := []; var p := Vector3(0, 0, 0.0); var a := 0.0; var k := 1.0; var run := 0.0
	await c.rest(); for i in N: mid.append(p); fw.append(Vector3(-sin(a), 0, -cos(a))); ks.append(k); al.append(run); var st := 0.105 * k; p += fw[i] * st + Vector3(0, 0.0, 0); a += 0.0105 + 0.030 * smoothstep(8, 60, i); run += 0.105; k *= 0.972
	await c.rest(); var row := func(x: float, y: float) -> Array:
		var o := []; for i in N: var rt: Vector3 = (fw[i] as Vector3).cross(Vector3.UP); o.append(mid[i] + (rt * x * 0.80 + Vector3(0, y + 1.32 * (1.0 / ks[i] - 1.0) * 0.86, 0)) * ks[i])
		return o
	await c.rest(); var eye: Array = row.call(0.0, 1.2); s.ribbon(fl, row.call(-1.0, 0.0), row.call(1.0, 0.0), al, -0.8, 0.8, eye, 1.0); s.ribbon(cl, row.call(-1.0, 2.5), row.call(1.0, 2.5), al, 0.0, 1.6, eye, 2.0)
	for q in [-1.0, 1.0]:
		await c.rest(); s.ribbon(low, row.call(q, 0.0), row.call(q, 0.92), al, 0.0, 0.92, eye); await c.rest(); s.ribbon(pap, row.call(q, 0.92), row.call(q, 2.5), al, 0.92, 2.5, eye); await c.rest(); var iq: float = q * 0.972; for b: Array in [[0.0, 0.15], [0.90, 0.97], [2.41, 2.5]]: s.ribbon(wd, row.call(iq, b[0]), row.call(iq, b[1]), al, 0.0, 0.1, eye, 3.0); s.ribbon(wd, row.call(iq, b[1] if b[0] < 2.0 else b[0]), row.call(q, b[1] if b[0] < 2.0 else b[0]), al, 0.0, 0.03, row.call(0.0, 2.6 if b[0] < 2.0 else 0.0), 3.0)
	await c.rest(); s.wall(pap, Vector3(-0.80, 0, -0.02), Vector3.RIGHT, Vector3.UP, Vector2(0.27, 2.5)) ; s.wall(pap, Vector3(0.53, 0, -0.02), Vector3.RIGHT, Vector3.UP, Vector2(0.27, 2.5))
	await c.rest(); var sp: Array = row.call(0.93, 1.72); var n := 0
	await c.rest(); for i: int in [10, 26, 42, 58, 73, 86]:
		var kk: float = ks[i]; var ot: Vector3 = (fw[i] as Vector3).cross(Vector3.UP); var at: Vector3 = sp[i]; var o := c.node(at, atan2(-ot.x, -ot.z)); o.scale = Vector3.ONE * kk; c.box(Mats.get_mat("m_brass"), Vector3(0.05, 0.12, 0.02), Vector3(0, -0.08, -0.03), Vector3.ZERO, o); c.cyl(Chamber.own("m_shade"), 0.085, 0.13, Vector3(0, 0.02, 0.05), Vector3.ZERO, 0.055, o); var l := c.lamp(WARM, [1.5, 1.1, 0.9, 0.8, 0.7, 0.9][n] * (0.35 + 0.65 * kk), at - ot * 0.20 * kk + Vector3(0, 0.05 * kk, 0), 3.4 * kk + 0.25, n < 3); l.light_size = 0.03 * kk; l.shadow_bias = 0.02; n += 1
	await c.rest(); var e := N - 1; var dk: float = ks[e]; var dr := c.door(mid[e] + Vector3(0, (row.call(0.0, 0.0)[e] as Vector3).y, 0), dk * 0.78, 0.0); dr.look_at_from_position(dr.position, dr.position + fw[e] * 1.0, Vector3.UP); dr.name = "stamp"; await c.rest(); air(Color(0.62, 0.72, 0.62), 0.13); dust(24); haze(-0.4); out(Color(1.0, 0.80, 0.50), 4.5)

# ------------------------------------------------------------------ the other guard room
var pinkset: Node3D
func pinkish(light := 1.0) -> void:
	var pk := surf("plaster", Color("#f2a0b2"), {gloss = 0.15, grime = 0.15}); var dp := surf("plaster", Color("#d9657f"), {gloss = 0.35, grime = 0.3}); var wd := surf("plaster", Color("#fbeee4"), {gloss = 0.35, grime = 0.15}); room({w = 4.4, h = 2.6, d = 4.14, wall = pk, low = [dp, 0.95], floor = surf("check", Color("#e9b6b4"), {m = 1.6, gloss = 0.12, path = 0.3}), ceil = surf("plaster", Color("#f6e6dc")), skirt = wd, rail = wd, cornice = wd})
	await c.rest(); var o := c.node(Vector3(0, 0, -2.0)); pinkset = o; for n: String in FURN: await c.rest(); var w: Node3D = await c.copy_slowly(n); o.add_child(w); plain(w, n)
	await c.rest(); recolour(o, Color(1.65, 1.02, 1.12)); var sc := part_of(o, "screen"); if sc is MeshInstance3D: sc.visible = false
	# their monitor: pink instead of green, and what it watches is your room
	await c.rest(); var q := QuadMesh.new(); q.size = Vector2(1.02, 0.64); var m := Chamber.glows(Color(1.0, 0.50, 0.66), 0.55 * light + 0.25); var sm := c._mesh(q, m, Vector3(-0.05, 1.53, -3.742), Vector3(-0.06, 0, 0), null); for b: Array in [[-0.30, 0.02, 0.18, 0.34, 0.25], [0.0, 0.03, 0.17, 0.33, 0.12], [0.27, -0.02, 0.24, 0.20, 0.3], [0.0, -0.24, 0.94, 0.10, 0.2]]: c.box(Chamber.glows(Color(1.0, 0.60, 0.72) * b[4], 0.8), Vector3(b[2], b[3], 0.001), Vector3(b[0], b[1], 0.002), Vector3.ZERO, sm)
	await c.rest(); write("DO NOT OPEN", Vector3(0.0, 0.10, 0.004), 0.030, Color(1.0, 0.85, 0.88), 0, 1.6, sm); write("CAM 2  THEIR SIDE", Vector3(-0.26, 0.275, 0.004), 0.034, Color(1.0, 0.8, 0.86), 0, 1.6, sm, "vt323"); prop("rug", Vector3(0.0, 0, -1.55), PI / 2, Color("#f7dcc8"), 0.9); prop("palm", Vector3(1.75, 0, -1.15), 0.3, Color.WHITE, 1.1)
	await c.rest(); var sg := sign_("DO NOT OPEN", Vector3.ZERO, Vector2(0.66, 0.24), 0.10, Color(0.97, 0.93, 0.88), Color(0.80, 0.18, 0.32)); on_leaf(sg, Vector2(0.0, 1.60), 0.02)
func pinklight(e := 1.0) -> void:
	for z in [-1.25, -2.9]: tube(Vector3(0.0, 2.58, z), Color(1.0, 0.90, 0.86), 4.0 * e, 5.5, 0.0, z > -2.0)
	fill(Color(1.0, 0.66, 0.70), 0.55 * e, Vector3(0, 1.3, -1.4), 4.0); air(Color(1.0, 0.74, 0.76), 0.42 * e); haze(-0.7); out(Color(1.0, 0.74, 0.74), 9 * e)
func _blueempty() -> void:
	await pinkish(); await c.rest(); pinklight(); await c.rest(); var ch := swivel(Vector3(-0.05, 0, -2.45), 0.6); recolour(ch, Color(1.7, 0.95, 1.1)); c.item("mug_tea", Vector3(0.52, 0.80, -3.12), 0.4); steam(Vector3(0.52, 0.90, -3.12), 1.6); var seat := part_of(ch, "chair_seat"); tick(func(t: float, d: float) -> void: if seat: seat.rotation.y += d * maxf(0.0, 3.8 - t * 0.55))
	await c.rest(); prop("headphones", Vector3(-0.55, 0.80, -3.05), 0.5); note("rule 1.\nDO NOT OPEN\nTHE DOOR.\n(they are\nwatching)", Vector3(1.30, 1.55, -3.82), Vector2(0.26, 0.30), 0.040, Vector3(0, 0, 0.04), "h_ines")
func _bluemeet() -> void:
	await pinkish(); await c.rest(); pinklight(); await c.rest(); var ch := swivel(Vector3(0.55, 0, -2.7), -0.9); recolour(ch, Color(1.7, 0.95, 1.1)); var p := who("other", Vector3(0.02, 0, -0.95), 0.0, "drink"); do(p, "look", w_(Vector3(0, 1.56, 1.06))); do(p, "express", "fear", 0.7); do(p, "express", "wide", 0.6); alive(p, 1.2); var mug := c.item("mug_tea", Vector3(0.20, 1.02, -0.66), 0.4); steam(Vector3(0.20, 1.13, -0.66), 1.3)
	await c.rest(); if p.has_method("drive"): do(p, "pose", ""); do(p, "hand", "r", w_(Vector3(-0.13, 1.10, -0.62))); mug.position = Vector3(-0.075, 1.045, -0.585)
func _bluefear() -> void:
	await pinkish(0.2); key(Color(0.62, 0.42, 1.0), 1.5, Vector3(-1.2, 2.3, -1.5), 5.5, 0.2); monitor_light(Color(1.0, 0.42, 0.62), 1.6); fill(Color(0.55, 0.38, 0.95), 0.40, Vector3(0.2, 1.4, -1.0), 4.0); air(Color(0.60, 0.40, 0.90), 0.10); dust(18); haze(-0.4); out(Color(0.75, 0.45, 0.95), 2.5)
	await c.rest(); var ch := swivel(Vector3(-0.72, 0, -1.75), 2.0); ch.rotation.z = 1.45; ch.position.y = 0.26; var p := who("other", Vector3(0.92, 0, -2.95), -0.30); await c.rest(); do(p, "look", w_(Vector3(0, 1.56, 1.06))); do(p, "express", "fear", 1.0); do(p, "express", "wide", 0.9); var ky := c.item("brasskey", Vector3(0.80, 1.18, -2.68), 0.3, 1.3); do(p, "hand", "r", w_(Vector3(0.74, 1.16, -2.66))); do(p, "hand", "l", w_(Vector3(0.98, 1.10, -2.64))); beam(Color(1.0, 0.90, 0.84), 2.6, Vector3(0.05, 1.5, 0.6), Vector3(0.75, 1.15, -3.0), 17, 5.5, 0.03)
	await c.rest(); note("THE THING BEHIND THE DOOR\n\nIt wears a uniform.\nIt drinks tea.\nIt has been told about us.\nIt will say please.\n\nDO NOT LET IT IN.", Vector3(1.34, 1.60, -3.90), Vector2(0.52, 0.62), 0.040, Vector3(0, 0, -0.03), "typed", Color(0.12, 0.05, 0.10), Color(0.94, 0.86, 0.84)); tick(func(t: float, _d: float) -> void:
		if not p.has_method("drive"): p.position.x = 0.92 + sin(t * 31.0) * 0.0025
		ky.rotation.z = sin(t * 27.0) * 0.05)
func _pinkroom() -> void: ## seen from above, through the grille
	await pinkish(); await c.rest(); pinklight(); await c.rest(); swivel(Vector3(0.05, 0, -2.3), 0.4); leaf(Vector3(0, 0, -0.06), PI); c.item("mug_tea", Vector3(0.52, 0.80, -3.12), 0.4); steam(Vector3(0.52, 0.90, -3.12), 1.6); prop("slippers", Vector3(0.35, 0, -1.3), 0.3, Color("#f7dcc8"))
func _bluegiant() -> void: ## the milk is very good
	await pinkish(); s.commit(); var K := 7.0; var kids := c.get_children(); for q in kids: if q is Node3D: q.position *= K; q.scale *= K
	await c.rest(); s.w = 4.4 * K; s.h = 2.6 * K; s.d = 4.1 * K; var p := who("other", Vector3(0.95, 0, -9.6), -0.20, "crouch", K); do(p, "look", w_(Vector3(-0.35, 0.6, -1.4))); do(p, "express", "smile", 0.8); do(p, "hand", "l", w_(Vector3(0.55, 1.0, -5.0))); var sa := prop("saucer", Vector3(0.15, 0.0, -3.9), 0.4, Color("#f6e8e0"), K); sa.name = "saucer"
	await c.rest(); c.ball(Mats.get_mat("glass"), 0.05, Vector3(0.75, 0.05, -3.0)); for z in [-1.25, -2.9]: prop("tubelight", Vector3(0, 2.58, z) * K, 0, Color.WHITE, K)
	await c.rest(); key(Color(1.0, 0.92, 0.86), 26.0, Vector3(-3.0, 15.0, -6.0), 34.0, 1.2); panel(Color(1.0, 0.90, 0.86), 17.0, Vector2(8, 1.4), Vector3(0, 17.5, -19), Vector3.DOWN, 34.0, false); fill(Color(1.0, 0.68, 0.72), 2.6, Vector3(-2, 3.0, -2.5), 16.0); air(Color(1.0, 0.76, 0.76), 0.32, Vector3(s.w, s.h, s.d), Vector3(0, s.h / 2, -s.d / 2)); dust(120, Color(1, 0.92, 0.85), 0.8, 0.03, Vector3(0, 5, -9), Vector3(7, 5, 8)); steam(Vector3(0.15, 0.35, -3.9), 7.0); out(Color(1.0, 0.76, 0.74), 9)

func _beds() -> void: ## breathing in time
	var tl := surf("tile", Color("#6b7fa3"), {grime = 0.5}); var up := surf("plaster", Color("#6a7a9c"), {damp = 0.5}); var L := 15.0; var ho := []; var hor := []; for i in 5: ho.append(Rect2(1.2 + i * 2.9, 1.75, 0.9, 1.15)); hor.append(Rect2(L - 0.14 - 2.1 - i * 2.9, 1.75, 0.9, 1.15))
	await c.rest(); room({w = 5.6, h = 3.5, d = L, wall = up, low = [tl, 1.4], floor = surf("floor", Color("#5a688a"), {gloss = 0.30, path = 0.5}), ceil = surf("plaster", Color("#4f5c7a"), {damp = 0.5}), rail = surf("plaster", Color("#3a4a70"), {gloss = 0.3}), left = ho, right = hor, deep = 0.22})
	await c.rest(); for i in 5: for k in [-1, 1]: var g := QuadMesh.new(); g.size = Vector2(1.6, 1.8); var z := -0.14 - (1.65 + i * 2.9); c._mesh(g, sky_mat(1.0), Vector3(k * 3.2, 2.4, z), Vector3(0, -k * PI / 2, 0), null).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.block(up, Vector3(0.05, 1.15, 0.04), Vector3(k * 2.88, 1.75, z)); s.block(up, Vector3(0.05, 0.04, 0.9), Vector3(k * 2.88, 2.32, z))
	await c.rest(); var qs := []; var cap := 0
	await c.rest(); for i in 9:
		for k: int in [-1, 1]:
			await c.rest(); var z := -1.95 - i * 1.42; var y := k * -PI / 2.0; prop("bed", Vector3(k * 1.74, 0, z), y); prop("sidetable", Vector3(k * 2.48, 0, z + 0.71), 0, Color.WHITE, 0.9)
			if i == 0 and k == 1: prop("quiltopen", Vector3(k * 1.74, 0, z), y, Color("#d8dce8")); continue
			var q := prop("quiltbody", Vector3(k * 1.74, 0, z), y, Color("#5f7299") if (i + k) % 3 else Color("#7a86a6")); qs.append(q)
			if i < 4: var g := lying("guard", Vector3(k * 1.62, 0.50, z), y); g.name = "sleeper"; cap += 1
			else: c.ball(Mats.flat(Color(0.30, 0.22, 0.18), 0.8), 0.10, Vector3(k * 2.42, 0.62, z), Vector3(1.1, 0.95, 0.85))
	await c.rest(); prop("lamp", Vector3(2.48, 0.505, -1.24), 0, Color.WHITE, 0.95); note("0417\nYOU'VE EARNED IT", Vector3(2.36, 0.665, -1.95), Vector2(0.30, 0.17), 0.036, Vector3(-0.9, -0.7, 0.0), "schola"); prop("slippers", Vector3(1.0, 0, -1.45), -0.4, Color("#4a5a80")); prop("rug", Vector3(0.0, 0, -8.0), PI / 2, Color("#4a5678"), 1.6)
	await c.rest(); key(Color(1.0, 0.76, 0.46), 1.7, Vector3(2.46, 0.92, -1.24), 4.0); for i in 3: beam(Color(0.52, 0.66, 1.0), 8.0, Vector3(-4.1, 3.6, -1.8 - i * 2.9 - 0.2), Vector3(0.6, 0.2, -2.6 - i * 2.9), 24, 9.0, 0.02, i < 2)
	await c.rest(); key(Color(0.50, 0.62, 1.0), 1.5, Vector3(0, 2.9, -11.5), 6.0, 0.2); fill(Color(0.42, 0.54, 0.95), 0.35, Vector3(0, 2.4, -2.5), 6.0); air(Color(0.42, 0.54, 0.90), 0.10); dust(30, Color(0.7, 0.8, 1), 0.35); haze(0.02, Color(0.6, 0.7, 1.0)); out(Color(0.60, 0.68, 1.0), 3)
	await c.rest(); tick(func(t: float, _d: float) -> void: var b := 1.0 + 0.035 * sin(t * 1.45); for q in qs: q.scale.y = b)
