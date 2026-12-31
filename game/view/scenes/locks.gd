extends RefCounted
## The Locks: three lamps, a wheel, and some less official ways in.
var st: Stage
const K := preload("res://view/scenes/keypad.gd")
const B_ := preload("res://view/scenes/buttons.gd")
const RED := Color(0.62, 0.05, 0.04)

# ------------------------------------------------------------------ helpers
func _in(p: Vector3) -> Vector3: return st.ch.to_global(p)
func _snd(n: String, db := 0.0, pitch := 1.0, at := Vector3(0, 1.2, 1.98)) -> Node: return st.snd.one(n, db, pitch, at)
func _who(kind: Variant, at: Vector3, yaw := 0.0) -> Person: var p := Person.new(); st.D.add_child(p); p.build(kind, 1); p.place(at, yaw); p.tick(0.0); return p
func _lower(dur := 0.5) -> void: K._lower(st, dur)
## A sign as they have them in the stockroom. which: 0 new, 1 worn, 2 faded
func _plate(which := 0) -> MeshInstance3D:
	var key := "plate%d%s" % [which, Vector2(0.62, 0.232)]
	if not Chamber.mats.has(key) or not Chamber.mats.has("signs"): var c := Chamber.new(); c.room = st.room; st.D.add_child(c); Place.new(c).plates([Transform3D()], which); c.queue_free()
	var o := MeshInstance3D.new(); o.mesh = Chamber.mats[key]; o.material_override = Chamber.mats.signs; return o
## A written word as grains: [place in the word, how far along it from 0 to 1]
static func _word(s: String, high: float, n: int) -> Array:
	var tm := TextMesh.new(); tm.text = s; tm.font = Chamber.font("archivo"); tm.font_size = 64; tm.pixel_size = high / 64.0; tm.depth = 0.0; var f := tm.get_faces(); var sum := 0.0; var upto := []; var out := []; if f.is_empty(): return out
	for k in range(0, f.size(), 3): sum += (f[k + 1] - f[k]).cross(f[k + 2] - f[k]).length(); upto.append(sum)
	var box := tm.get_aabb()
	for i in n:
		var k := 3 * mini(upto.bsearch(randf() * sum), upto.size() - 1); var a := sqrt(randf()); var b := randf(); var p := f[k] * (1.0 - a) + f[k + 1] * a * (1.0 - b) + f[k + 2] * a * b; out.append([p - box.get_center(), clampf((p.x - box.position.x) / box.size.x, 0.0, 1.0)])
	return out
## A round softness without a bright middle
static func _soft() -> GradientTexture2D: var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0.62)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.35, Color(1, 1, 1, 0.42)); g.add_point(0.7, Color(1, 1, 1, 0.10)); var t := GradientTexture2D.new(); t.gradient = g; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5); t.width = 128; t.height = 128; return t
## Things that fly off something hot: they fall, bounce once and go out
func _sparks(n: int, from: Callable, dir: Vector3, on: Callable, life := 0.7) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var b := BoxMesh.new(); b.size = Vector3(0.0022, 0.0022, 1.0); mm.mesh = b; mm.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = mm; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.D.add_child(o)
	var ps := []; for i in n: ps.append({p = Vector3(0, -9, 0), v = Vector3.ZERO, t = randf() * life, l = life})
	st.every(func(_t: float, d: float) -> void:
		for i in n:
			var q: Dictionary = ps[i]; q.t += d
			if q.t > q.l and on.call(): q.t = 0.0; q.l = life * randf_range(0.4, 1.2); q.p = from.call(); q.v = (dir * randf_range(0.6, 1.8) + Vector3(randf_range(-1, 1), randf_range(-0.6, 1.2), randf_range(-1, 1)) * 0.75) * 1.5
			q.v.y -= 9.0 * d; q.p += (q.v as Vector3) * d
			if q.p.y < 0.01 and q.v.y < 0.0: q.v = Vector3(q.v.x * 0.5, -q.v.y * 0.35, q.v.z * 0.5); q.p.y = 0.01
			var k := clampf(1.0 - q.t / q.l, 0.0, 1.0); var v: Vector3 = q.v; mm.set_instance_transform(i, Transform3D(Basis.looking_at(v.normalized() if v.length() > 0.05 else Vector3.DOWN, Vector3.RIGHT).scaled_local(Vector3(1, 1, clampf(v.length() * 0.022, 0.003, 0.09))), q.p)); mm.set_instance_color(i, Color(6.0, 3.6, 1.4) * k * k if q.t <= q.l else Color(0, 0, 0)))

# ------------------------------------------------------------------ the endings
## You are not getting any smaller.
func smallerdoor() -> void:
	var c := st.load_set("nested"); c.ticks.clear(); var ds := c.find_children("door_leaf", "", true, false); var h := st.room.home("door_leaf"); c.box(Chamber.glows(Color(1.0, 0.78, 0.42), 3.5), Vector3(0.069, 0.136, 0.002), Vector3(0, 0.520, -5.712)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.lamp(Color(1.0, 0.75, 0.4), 0.10, Vector3(0, 0.53, -5.700), 0.30).light_size = 0.0; var a := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	st.every(func(_t: float, _d: float) -> void: for i in mini(ds.size(), 7): ds[i].transform = h * Transform3D(Basis(Vector3.UP, -float(a[i])), Vector3.ZERO))
	var open := func(i: int, to: float, dur: float) -> void: st.tw(dur, func(k: float) -> void: a[i] = to * k, Stage.OUT)
	st.sfx("unlock"); await st.wait(0.25); st.swing(1.95, 1.6); await st.move(Vector3(-0.10, 1.58, 0.62), Vector3(0, 1.25, 2.4), 1.3); st.mark("reveal"); await st.move(Vector3(0.0, 1.50, 1.70), _in(Vector3(0, 0.95, -1.95)), 0.9)
	st.mark("key"); _lower(0.7); open.call(0, 1.75, 1.0); st.later(1.5, func() -> void: open.call(1, 1.75, 0.9)); st.later(2.55, func() -> void: open.call(2, 1.75, 0.55)) # the same creak at 0, 1.5, 2.6, 3.4 and 4.0
	var arm := K._arm(st, false); var q := {k = 0.0, f = 0.0}; var pose := Hands.shape("point"); var leaf: Node3D = ds[3]; var edge := h.affine_inverse() * Vector3(-0.50, 1.15, 1.85); var rest := Vector3(-0.26, 0.36, 6.50)
	st.every(func(_t: float, _d: float) -> void: var tip := leaf.global_transform * edge; var f := Vector3(0.16, 0.16, 0.97).normalized(); arm.put(K._w(rest.lerp(tip - f * 0.172 - Vector3(0.0, 0.004, 0), float(q.k)), f, Vector3(0.25, 0.95, -0.15)), st.base * Vector3(0.17, -0.30, 0.16), Vector3(-0.7, -0.6, 0)); arm.set_pose(pose); arm.visible = q.k > 0.02)
	st.later(2.75, func() -> void: K._to(st, q, "k", 1.0, 0.65)); var way := [st.base.origin, Vector3(0, 1.14, 2.9), Vector3(0, 0.92, 4.2), Vector3(0, 0.78, 5.4), Vector3(0, 0.66, 6.32)]; var eyes := [_in(Vector3(0, 0.95, -1.95)), _in(Vector3(0, 0.74, -3.3)), _in(Vector3(0, 0.66, -4.2)), _in(Vector3(0, 0.60, -4.8)), _in(Vector3(0, 0.56, -5.0))]
	await st.tw(3.4, func(k: float) -> void: var u := 0.74 * smoothstep(0.0, 2.6, k * 3.4) + 0.26 * smoothstep(2.60, 3.4, k * 3.4); st.base = Stage.look(K._cr(way, u), K._cr(eyes, u)), Stage.LIN)
	open.call(3, 1.5, 0.8); st.mark("peak"); st.later(0.5, func() -> void: K._to(st, q, "k", 0.0, 0.6, Stage.IN)); st.later(0.6, func() -> void: open.call(4, 1.6, 0.7)); st.later(1.1, func() -> void: open.call(5, 1.6, 0.6)); st.later(1.6, func() -> void: open.call(6, 0.42, 0.9)); await st.wait(0.45)
	st.tw(2.5, func(k: float) -> void: st.fov = -36.0 * k); await st.move(Vector3(0.010, 0.560, 6.93), _in(Vector3(0.0, 0.520, -5.69)), 2.5); st.mark("resolve"); var a6: float = a[6]; st.tw(1.4, func(k: float) -> void: a[6] = a6 + 0.30 * k); await st.wait(1.4)

## MOPS FALL OUT.
func mops() -> void:
	var c := st.load_set("mops"); c.ticks.clear(); var ms := []; for x in c.get_children(): if x is Node3D and x.get_node_or_null("q"): ms.append(x)
	var yaw := []; for m: Node3D in ms: yaw.append(m.rotation.y); m.rotation.x = -0.13
	var bucket := K._piece(st, "bucket", Vector3(-0.44, 0, -0.78)); var one := ms.size() / 2; var qs := []; for i in ms.size(): qs.append({t = -1.0, x = -0.13, lean = 0.0, look = 0.0})
	st.every(func(t: float, d: float) -> void:
		for i in ms.size():
			var q: Dictionary = qs[i]; var m: Node3D = ms[i]; var lim := 1.462 + 0.018 * i; var rx: float = -0.13 + 0.50 * float(q.lean)
			if q.t >= 0.0: q.t += d; var k: float = rx + float(q.t) * float(q.t) * 3.1; var hit: float = sqrt(maxf(0.01, (lim - rx) / 3.1)); rx = k if k < lim else lim - 0.11 * exp(-(float(q.t) - hit) * 5.0) * absf(sin((float(q.t) - hit) * 13.0))
			m.rotation = Vector3(rx, float(yaw[i]) + float(q.look), 0.09 * (i - one) * smoothstep(0.0, 0.7, float(q.t)) + 0.006 * sin(t * 2.0 + i)))
	var fall := func(i: int) -> void: qs[i].t = 0.0; var hit := sqrt((1.46 + 0.13 - 0.50 * float(qs[i].lean)) / 3.1); st.later(hit, func() -> void: st.shake = 0.22; if i == one: st.mark("key"))
	_snd("knock", -10, 1.6); await st.wait(0.3); st.move(Vector3(-0.04, 1.60, -0.15), Vector3(0, 1.35, 2.1), 1.2); await st.wait(0.4); st.swing(1.95, 1.9); _snd("creak", -4, 1.1); await st.wait(1.7); st.mark("reveal"); await st.move(Vector3(-0.02, 1.58, 0.02), _in(Vector3(0.05, 1.25, -0.8)), 0.8)
	_snd("creak", -14, 1.9); st.tw(1.1, func(k: float) -> void: qs[one].lean = 0.62 * k); await st.wait(0.8); await st.tw(0.45, func(k: float) -> void: qs[one].look = 1.1 * k); await st.wait(0.75); qs[one].lean = 0.62; fall.call(one); await st.wait(0.35); st.move(Vector3(0.0, 1.55, -0.28), Vector3(0.0, 0.35, 1.45), 0.6, Stage.OUT); await st.wait(0.29)
	var order := []; for i in ms.size(): if i != one: order.append(i)
	for n in order.size(): st.later([0.38, 0.72, 1.18, 1.68][n % 4], fall.bind(order[n])) # they land at 1.1 to 2.4
	await st.wait(2.55); st.mark("peak"); bucket.reparent(st.D); var b0 := bucket.global_position; var C := Vector3(-0.06, 0, 0.40); var R := 0.40; var s := {s = 0.0}; var L := 1.75; var total := L + R * TAU * 1.42; var a0 := Vector3(C.x + R, 0, C.z)
	st.every(func(_t: float, _d: float) -> void:
		var x: float = s.s; var p := Vector3.ZERO; var out := Vector3.RIGHT
		if x < L: var u := x / L; p = Vector3(lerpf(b0.x, a0.x, smoothstep(0.0, 0.8, u)), 0, lerpf(b0.z, a0.z, u)); out = Vector3(1, 0, 0)
		else: var an := (x - L) / R; out = Vector3(cos(an), 0, -sin(an)); p = C + out * R
		var tip := smoothstep(0.0, 0.18, x / L); var lie := Basis(out.cross(Vector3.UP).normalized() * -1.0, out, Vector3.UP * -1.0); lie = Basis(out.cross(Vector3(0, -1, 0)), out, Vector3(0, -1, 0)); lie = lie.rotated(out, x / 0.145); var up := Basis(); bucket.global_transform = Transform3D(Basis(Quaternion(up).slerp(Quaternion(lie.orthonormalized()), tip)), p - out * 0.20 * tip + Vector3(0, 0.150 * tip + 0.05 * absf(sin(x * 7.0)) * (1.0 - smoothstep(L * 0.55, L, x)), 0)))
	st.move(Vector3(0.02, 1.52, 0.02), Vector3(-0.02, 0.0, 0.56), 1.7);
	await st.tw(2.9, func(k: float) -> void: s.s = total * k, Stage.OUT); await st.tw(0.6, func(k: float) -> void: s.s = total - 0.05 * sin(k * PI * 3.0) * (1.0 - k), Stage.LIN); st.mark("resolve"); await st.wait(1.2)

## The paint is wet and it is not yours alone.
func wetpaint() -> void:
	var c := st.load_set("pinkwall"); var prints := []; for x in c.get_children(): if x is Node3D and not x is MeshInstance3D and (x.position.distance_to(Vector3(-0.135, 1.42, -0.1985)) < 0.02 or x.position.distance_to(Vector3(0.150, 1.40, -0.1985)) < 0.02): prints.append(x)
	var mine: Node3D = null; for x: Node3D in prints: if x.position.x < 0.0: mine = x
	if mine: mine.visible = false; mine.scale.x = -mine.scale.x
	for x: Node3D in prints: if x != mine: x.rotation.z = 0.07 # the older one: the right hand of the same size, fingers up
	var pink := Mats.flat(Color("#e8557d"), 0.12); var runs := []; for i in 5: var x0: float = [0.118, 0.140, 0.158, 0.176, 0.131][i]; runs.append([c.box(pink, Vector3(0.0058, 1.0, 0.0024), Vector3(x0, 1.36, -0.1975)), c.ball(pink, 0.0062, Vector3(x0, 1.36, -0.1965), Vector3(1, 1.5, 0.7)), 1.375 - 0.012 * (i % 2), [0.20, 0.34, 0.13, 0.26, 0.40][i], i * 0.35])
	st.every(func(_t: float, _d: float) -> void: for r: Array in runs: var h: float = 0.014 + float(r[3]) * (1.0 - exp(-maxf(0.0, st.T - 2.5 - float(r[4])) * 0.22)); r[0].scale.y = h; r[0].position.y = float(r[2]) - h / 2; r[1].position.y = float(r[2]) - h)
	_snd("squelch", -10, 0.7); await st.wait(0.35); st.move(Vector3(-0.05, 1.59, 0.55), Vector3(0.0, 1.42, 2.2), 1.4); await st.wait(0.7); _snd("cover_stuck", -2, 0.7); st.room.door_shake = 0.6; await st.swing(0.12, 0.9, Stage.OUT); await st.wait(0.25); _snd("squelch", 0, 0.8); st.swing(1.95, 1.5, Stage.OUT); await st.wait(0.6); st.mark("reveal"); st.light(0, Color(1.0, 0.92, 0.84), 0.9, Vector3(-0.45, 1.95, 1.15)); _lower(0.9); await st.move(Vector3(0.02, 1.54, 1.70), Vector3(0.02, 1.42, 2.3), 1.7)
	var a := K._arm(st, true); var face := _in(Vector3(-0.135, 1.42, -0.1985)); var q := {k = 0.0, up = 0.0}; var dc := Decal.new(); st.D.add_child(dc); dc.size = Vector3(0.12, 0.07, 0.22); dc.cull_mask = 1 << 13; dc.normal_fade = 0.25; dc.upper_fade = 0.01; dc.lower_fade = 0.01; dc.visible = false; dc.modulate = Color("#e0406c"); dc.albedo_mix = 0.94
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8); var no := FastNoiseLite.new(); no.frequency = 0.09; for x in 64: for y in 64: var e := minf(minf(x, 63 - x), minf(y, 63 - y)) / 8.0; im.set_pixel(x, y, Color(1, 1, 1, clampf(e, 0.0, 1.0) * clampf(1.35 + no.get_noise_2d(x, y) * 1.6, 0.0, 1.0)))
	dc.texture_albedo = ImageTexture.create_from_image(im); for v: VisualInstance3D in a.find_children("*", "MeshInstance3D", true, false): Mats.relayer(v, 1 | (1 << 13))
	var on := K._w(face + Vector3(0.012, -0.078, -0.036), Vector3(-0.04, 1.0, 0.10), Vector3(0, 0.12, -1)); var off := K._w(face + Vector3(0.20, -0.42, -0.50), Vector3(-0.1, 0.8, 0.6), Vector3(0.1, 0.4, -1)); var see := K._w(Vector3(0.13, 1.28, 2.04), Vector3(-0.10, 0.96, 0.22), Vector3(0.20, -0.22, 1.0))
	st.every(func(t: float, _d: float) -> void: var w := off.interpolate_with(on, q.k).interpolate_with(see, q.up); w.origin.y += 0.0012 * sin(t * 2.2); K._reach(st, a, w, 0.30); a.set_pose(K._mix(Hands.shape("open"), Hands.shape("flat"), clampf(q.k - q.up * 0.7, 0.0, 1.0))); a.visible = q.k > 0.01; dc.global_transform = w * Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, -0.012, -0.085)))
	await K._to(st, q, "k", 1.0, 1.1); st.mark("key"); await st.wait(1.7); if mine: mine.visible = true
	dc.visible = true; await K._to(st, q, "up", 1.0, 1.0, Stage.OUT); await st.wait(0.4); st.mark("peak"); await st.move(Vector3(0.02, 1.52, 1.72), _in(Vector3(0.02, 1.40, -0.2)), 1.0); K._to(st, q, "up", 0.0, 0.9); st.tw(0.9, func(k: float) -> void: q.k = 1.0 - k, Stage.IN); await st.move(Vector3(-0.02, 1.45, 1.80), _in(Vector3(0.02, 1.34, -0.2)), 1.6); st.mark("resolve"); await st.wait(1.2)

## The one from behind is you.
func behindyou() -> void:
	var c := st.load_set("selfroom"); var ps := K._all(c); var seated: Person = null; var me: Person = null; for p: Person in ps:
		if p.seated: seated = p
		else: me = p
	var cha: Node3D = c.find_child("chair2", true, false); if cha: cha.rotation.y = 0.12; cha.position.z = -0.27 # they sit in it: its back towards you, the seat under them
	var only := 1 << 12; var pic: Camera3D = c.find_children("*", "Camera3D", true, false)[0]; var off := pic.global_position - me.global_position; me.look_at_point(seated.bone_at("head"))
	var third := K._arm(st, false); for v: VisualInstance3D in third.find_children("*", "MeshInstance3D", true, false): Mats.relayer(v, only)
	third.visible = false; _snd("lp_crt", -20, 1.0); st.dim(0.35, 1.2); await st.wait(0.3); st.move(Vector3(-0.18, 1.58, 0.45), Vector3(-0.1, 1.40, 2.2), 1.5); await st.wait(0.6); st.swing(1.6, 3.2); _snd("creak", -9, 0.7); await st.wait(1.5); st.mark("reveal")
	if pic.attributes: (pic.attributes as CameraAttributesPractical).exposure_multiplier = 1.5
	# the picture is nearer to your back and has more black in it; a small lamp on the camera that lights only you and the hand
	pic.fov = 36.0; var fl := OmniLight3D.new(); fl.light_cull_mask = only; fl.light_color = Color(0.7, 1.0, 0.8); fl.light_energy = 0.45; fl.omni_range = 4.0; fl.position = Vector3(0.5, 0.2, -0.2); pic.add_child(fl)
	var tube: Shader = load("res://shaders/scene_behindyou.gdshader")
	for x: MeshInstance3D in c.find_children("screen_pic", "MeshInstance3D", true, false): var tm := ShaderMaterial.new(); tm.shader = tube; tm.set_shader_parameter("pic", pic.get_viewport().get_texture()); x.material_override = tm
	for x in c.find_children("screen", "MeshInstance3D", true, false): x.visible = false # the glass is round and came through the flat picture
	var follow := {on = 0.0}; var z0 := me.global_position; st.every(func(_t: float, _d: float) -> void: var g := Vector3(st.base.origin.x, 0, maxf(st.base.origin.z, z0.z)); me.global_position = Vector3(lerpf(z0.x, g.x, clampf((g.z - z0.z) * 2.0, 0.0, 1.0)), z0.y, g.z); pic.global_position = me.global_position + off)
	await st.move(Vector3(-0.06, 1.56, 1.90), _in(Vector3(0.0, 1.42, -3.7)), 1.7); _lower(0.8); await st.move(Vector3(-0.10, 1.53, 3.78), _in(Vector3(0.02, 1.47, -3.7)), 2.1); st.tw(1.8, func(k: float) -> void: st.fov = -10.0 * k); await st.wait(0.2)
	var a := K._arm(st, true); var q := {k = 0.0, h = 0.0, mine = 0.0}; var goal := seated.bone_at("clavicle_l").lerp(seated.bone_at("upperarm_l"), 0.7) + Vector3(0.0, 0.07, -0.05); if goal.x < seated.global_position.x: goal.x = seated.global_position.x + 0.15
	var body := st.base; st.every(func(t: float, _d: float) -> void: var from := body * Vector3(-0.30, -0.50, -0.25); var to := goal + Vector3(0.02, 0.05, -0.20); var w := K._w(from.lerp(to, q.k) + Vector3(0, 0.0015 * sin(t * 6.0), 0), Vector3(-0.05, 0.05 - 0.25 * float(q.k), 1), Vector3(0.1, 1, 0.1)); a.put(w, body * Vector3(-0.19, -0.24, 0.05), Vector3(0.8, -0.6, 0)); a.set_pose(K._mix(Hands.shape("rest"), Hands.shape("open"), q.k)); me.hand_to("l", me.to_global(Vector3(0.20, 1.24, 0.50)) if q.k > 0.2 else Vector3.INF))
	K._to(st, q, "k", 0.72, 1.8); await st.wait(1.1); st.mark("key")
	third.visible = true; st.every(func(_t: float, _d: float) -> void: var sh := me.bone_at("clavicle_l").lerp(me.bone_at("upperarm_l"), 0.75) + Vector3(0, 0.055, 0); var far := sh + Vector3(0.62, 0.10, -0.55); var at := far.lerp(sh + Vector3(0.09, 0.040, -0.06), q.h); third.put(K._w(at, Vector3(-0.80, -0.14, 0.60), Vector3(0.1, 1, 0.1)), at + Vector3(0.62, -0.10, -0.26), Vector3(0.4, -0.8, 0)); third.set_pose(Hands.shape("rest")))
	K._to(st, q, "h", 1.0, 2.6); st.tw(2.4, func(k: float) -> void: st.fov = -10.0 - 12.0 * k); var hand := K._arm(st, false, Color.WHITE); var rest := body * Transform3D(Hands.lay(Vector3.FORWARD, Vector3.UP, Vector3(0.22, -0.16, -1), Vector3(-0.25, 1, 0.15)), Vector3(-0.215, -0.150, 0.035)); st.every(func(t: float, _d: float) -> void: var w := rest; w.origin.y += 0.16 * float(1.0 - q.mine) + 0.0008 * sin(t * 1.3); w.origin -= body.basis.z * -0.10 * float(1.0 - q.mine); hand.put(w, body * Vector3(-0.32, -0.28, 0.62), Vector3(0.6, -0.8, 0)); hand.set_pose(Hands.shape("rest")); hand.visible = q.mine > 0.02)
	await st.wait(2.2); await K._to(st, q, "mine", 1.0, 0.4, Stage.OUT); st.mark("peak"); await st.wait(0.8); # on the screen and on you in the same moment
	st.D.lamp(Color(0.45, 1.0, 0.65), 0.25, body * Vector3(-0.35, 0.15, -0.55), 1.2); st.tw(1.2, func(k: float) -> void: st.fov = -22.0 + 20.0 * k); var b := st.base; await st.tw(1.3, func(k: float) -> void: st.base = Transform3D(b.basis * Basis(Vector3.UP, 0.50 * k) * Basis(Vector3.RIGHT, -0.34 * k), b.origin)); st.mark("resolve"); await st.wait(1.6)

## They are for the other doors.
func signage() -> void:
	var c := st.load_set("signs"); var N := 132; var mms := []; for w in 3: var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = _plate(w).mesh; mm.instance_count = N / 3; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Chamber.mats.signs; st.D.add_child(o); mms.append(mm)
	var lay := Basis(Vector3.RIGHT, -PI / 2); var ps := []; var pile := []; var tw := [_in(Vector3(-0.30, 0, -1.02)), _in(Vector3(0.33, 0, -1.12))]
	for i in N: # two towers just behind the door; i counts from the top
		var k := i % 2; var y := (N - i) / 2 * 0.0225 + 0.14; var top: Vector3 = tw[k] + Vector3(randf_range(-0.02, 0.02) + 0.05 * sin(y * 3.0 + k), y, randf_range(-0.02, 0.02)); var b0 := Basis(Vector3.UP, PI + randf_range(-0.12, 0.12)) * lay; var to := Vector3(randf_range(-0.95, 0.45) if randf() < 0.85 else randf_range(-1.5, 0.55), 0, randf_range(0.62, 2.35)); if absf(to.x + 0.02) < 0.55 and to.z < 1.12: to.z += 0.55
		var h := 0.006; for e: Vector3 in pile: if absf(e.x - to.x) < 0.42 and absf(e.z - to.z) < 0.26: h = maxf(h, e.y + 0.0085)
		h = minf(h, 0.20); to.y = h; pile.append(to); ps.append({a = top, b = to, r0 = b0, r1 = Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, (-PI / 2 if randf() < 0.75 else PI / 2) + randf_range(-0.10, 0.10)), go = 0.0 if i == 0 else 0.90 + 1.5 * pow(float(i) / N, 0.75) + randf() * 0.12, f = randf_range(0.42, 0.60), stay = i >= N - 34, n = 1.0 + float(randi() % 2)})
	var S := {t = -1.0}; st.every(func(_t: float, d: float) -> void:
		if S.t >= 0.0: S.t += d
		for i in N:
			var q: Dictionary = ps[i]; var t: float = float(S.t) - float(q.go); var x := Transform3D(q.r0, q.a)
			if S.t >= 0.0 and t > 0.0 and not q.stay:
				var s1 := clampf(t / 0.40, 0.0, 1.0); var edge: Vector3 = q.a + Vector3(0, 0, -0.40) * s1 * s1; x.origin = edge; x.basis = Basis(Vector3.RIGHT, -0.35 * s1 * s1) * (q.r0 as Basis)
				if t > 0.40: var k := clampf((t - 0.40) / float(q.f), 0.0, 1.0); var p0: Vector3 = q.a + Vector3(0, 0, -0.40); var land: Vector3 = (q.b as Vector3) + Vector3(0, 0, 0.20) * (1.0 if q.b.z < 1.9 else 0.3); x.origin = p0.lerp(land, k); x.origin.y = lerpf(p0.y, land.y, k * k); x.basis = Basis(Vector3.RIGHT, -TAU * float(q.n) * k * (1.0 - k) * 0.55) * Basis(Quaternion((Basis(Vector3.RIGHT, -0.35) * (q.r0 as Basis)).orthonormalized()).slerp(Quaternion((q.r1 as Basis).orthonormalized()), smoothstep(0.15, 1.0, k))); if k >= 1.0: var u := clampf((t - 0.40 - float(q.f)) / 0.5, 0.0, 1.0); x.origin = land.lerp(q.b, 1.0 - (1.0 - u) * (1.0 - u)); x.origin.y = float(q.b.y)
			(mms[i % 3] as MultiMesh).set_instance_transform(i / 3, x))
	st.sfx("unlock"); await st.wait(0.3); st.move(Vector3(-0.05, 1.58, 0.35), Vector3(0, 1.10, 2.2), 1.3); await st.wait(0.4); st.swing(1.95, 2.3); await st.wait(1.3); st.mark("reveal"); await st.move(Vector3(-0.02, 1.57, 0.78), Vector3(0.10, 0.62, 3.1), 1.1); await st.move(Vector3(-0.02, 1.58, 0.80), Vector3(0.22, 1.58, 3.1), 1.7); await st.wait(0.25)
	S.t = 0.0; st.mark("key"); st.later(0.85, func() -> void: st.shake = 0.15); await st.wait(1.0)
	for i in 12: st.later(0.4 + i * 0.16, func() -> void: st.shake = maxf(st.shake, 0.32))
	st.move(Vector3(0.02, 1.52, -0.36), Vector3(-0.05, 0.25, 1.5), 1.5, Stage.OUT); await st.wait(1.4); st.mark("peak"); await st.wait(1.75)
	var last := _plate(0); st.D.add_child(last); var f := Vector3(-0.02, 0.116, 0.78); st.move(Vector3(0.04, 0.88, 0.14), f + Vector3(0, 0.02, 0), 1.9); await st.tw(1.9, func(k: float) -> void: var u := 1.0 - k; var p := Vector3(-0.30, 1.35, 1.75).lerp(f + Vector3(0, 0.0, 0), minf(1.0, k * 2.2)); p.y = lerpf(1.35, f.y, minf(1.0, pow(k * 2.2, 2.0))) + 0.05 * absf(sin(k * 9.0)) * u; last.transform = Transform3D(Basis(Vector3.UP, PI + 0.10 + u * u * 7.5) * Basis(Vector3.RIGHT, 0.55 * u * u * sin(k * 24.0)) * Basis(Vector3.BACK, 0.8 * u * u * u), p), Stage.LIN)
	await st.tw(0.7, func(k: float) -> void: last.transform = Transform3D(Basis(Vector3.UP, PI + 0.10) * Basis(Vector3.RIGHT, 0.05 * sin(k * 16.0) * (1.0 - k)), f), Stage.LIN); st.mark("resolve"); await st.wait(1.5)

## You have just done the one thing they were hired to stop.
func stillwarm() -> void:
	var c := st.load_set("blueempty"); st.swing(1.95, 2.6, Stage.IO); await st.move(Vector3(-0.10, 1.58, 0.55), Vector3(0, 1.40, 2.3), 1.4); for l: Label3D in st.room.n.door_leaf.find_children("*", "Label3D", true, false): if l.text == "DO NOT OPEN": l.scale *= 0.86
	await st.wait(0.2); st.mark("reveal"); _lower(0.9); await st.move(Vector3(-0.02, 1.55, 2.60), _in(Vector3(0.05, 0.95, -2.6)), 2.3); await st.move(Vector3(-0.14, 1.42, 3.45), _in(Vector3(0.10, 0.82, -2.75)), 1.5); await st.wait(0.5); st.mark("key"); await st.move(Vector3(-0.30, 1.36, 3.72), _in(Vector3(0.50, 0.92, -3.12)), 1.3); await st.wait(0.5)
	var low := {k = 0.0}; st.every(func(_t: float, _d: float) -> void: st.spot_k *= 1.0 - 0.93 * float(low.k)); K._to(st, low, "k", 1.0, 1.4) # seen from inside, the glow in the doorway would burn the sign white
	st.later(0.55, func() -> void: _snd("creak", -10, 0.75)); st.later(0.5, func() -> void: st.swing(0.16, 2.3, Stage.IO)); var b := st.base; await st.tw(1.6, func(k: float) -> void: st.base = Transform3D(Basis(Vector3.UP, PI * 0.93 * k) * b.basis, b.origin.lerp(Vector3(-0.05, 1.50, 3.86), k))); st.mark("peak"); await st.move(Vector3(-0.04, 1.54, 3.62), Vector3(-0.02, 1.52, 1.98), 1.5); await st.move(Vector3(-0.03, 1.56, 3.05), Vector3(-0.01, 1.58, 1.96), 1.8, Stage.OUT); st.mark("resolve"); await st.wait(1.2)

## So it was only ever us.
func bothsides() -> void:
	var c := st.load_set("bluemeet"); c.ticks.clear(); var p := K._first(c); p.hand_to("r", Vector3.INF); for x: Node3D in K._around(st, Vector3(-0.075, 1.045, -0.585), 0.05): x.visible = false
	var lf := c.place.leaf(Vector3(0, 0, -0.06), PI); var d: Node3D = lf.get_child(0); var d0 := d.transform; var hg := Vector3(-0.58, 0, 0.12); st.every(func(_t: float, _d: float) -> void: d.transform = Transform3D(Basis(), hg) * Transform3D(Basis(Vector3.UP, -st.room.door_angle), Vector3.ZERO) * Transform3D(Basis(), -hg) * d0)
	var mug := c.item("mug_tea", Vector3.ZERO); var hold := c.node(); mug.reparent(hold, false); mug.transform = Transform3D(Basis(Vector3.RIGHT, 0.0).rotated(Vector3.UP, 0.0), Vector3(0, -0.045, 0)); p.pose("drink"); p.hold(hold, "l"); st.heard(p); p.place(_in(Vector3(0.02, 0, -1.62)), p.global_rotation.y); p.express("fear", 0.2); p.express("wide", 0.2)
	st.every(func(_t: float, _d: float) -> void: var g := hold.global_transform; if hold.is_inside_tree(): mug.global_transform = Transform3D(Basis(Vector3.UP, p.global_rotation.y + 0.6), p.bone_at("grip_l") + Vector3(0, -0.050, 0)))
	for i in 3: st.later([0.0, 0.42, 0.84][i], func() -> void: _snd("doorknock", 0, 0.95))
	await st.wait(0.6); await st.move(Vector3(-0.02, 1.58, 0.42), Vector3(0, 1.44, 2.1), 1.6); st.room.unbolt(0.7); st.sfx("unlock"); _snd("unlock", -6, 1.15, _in(Vector3(0, 1.2, -0.4))); await st.wait(0.75); _snd("creak", -2, 0.92); _snd("creak", -5, 1.04, _in(Vector3(0, 1.2, -0.4))); p.look_at_point(st.base.origin); st.swing(1.95, 2.4, Stage.IO); await st.wait(1.5); st.mark("reveal"); await st.wait(0.45)
	st.mark("key"); p.express("fear", 0.9); p.express("wide", 0.9); p.walk_to(_in(Vector3(0.02, 0, -2.10)), 1.1, INF, "back"); var lit = st.g.state.flash; st.g.state.flash = false; st.undo.append(func() -> void: st.g.state.flash = lit); _lower(0.7); var soft := st.D.lamp(Color(1.0, 0.76, 0.64), 0.0, _in(Vector3(0.42, 1.78, 0.05)), 3.0); soft.light_specular = 0.05; soft.omni_attenuation = 0.7; st.tw(0.8, func(k: float) -> void: soft.light_energy = 0.75 * k) # no torch in her face: the light of her own room, warm and from the side
	await st.move(Vector3(-0.02, 1.56, 0.00), p.bone_at("head"), 0.75, Stage.OUT); await st.wait(0.75)
	p.express("fear", 0.35); p.walk_to(_in(Vector3(0.02, 0, -1.28)), 0.75); await st.move(Vector3(-0.02, 1.57, 0.78), p.bone_at("head") + Vector3(0, -0.02, -0.3), 1.35, Stage.IO); p.express("fear", 0.12); p.express("wide", 0.0); p.express("purse", 0.15); st.mark("peak"); await st.wait(0.35); p.walk_to(_in(Vector3(0.02, 0, -0.80)), 0.7); p.pose("offer_l"); p.express("fear", 0.0); p.express("purse", 0.0); p.express("smile", 0.16); p.express("squint", 0.12); await st.move(Vector3(-0.02, 1.56, 1.42), p.bone_at("head") + Vector3(0, -0.10, -0.55), 1.4); st.move(Vector3(0.0, 1.52, 1.62), p.bone_at("grip_l").lerp(p.bone_at("head"), 0.35), 1.4, Stage.OUT); await st.wait(1.4); st.mark("resolve"); await st.wait(1.6)

## The only thing that could ever have opened it.
func upperbody() -> void:
	var w0: Node3D = st.room.n.wheel; w0.visible = true; var home := w0.global_transform; var w: Node3D = w0.duplicate(); st.D.add_child(w); w.global_transform = home; w0.visible = false; st.undo.append(func() -> void: w0.visible = true)
	var q := {turn = 0.0, pull = 0.0}; var L := K._arm(st, true); var R := K._arm(st, false); var both := st.you.both; var F := {x = Transform3D(Basis(), home.origin)}; var rel := Transform3D(Basis(), home.origin).affine_inverse() * home; var rim := 0.168; var pl := Hands.shape("fist"); var grip := {k = 0.0}
	st.every(func(t: float, _d: float) -> void:
		var f: Transform3D = F.x; f.basis = f.basis * Basis(Vector3.BACK, q.turn); w.global_transform = f * rel
		for a: Arm in [L, R]: var sx := 1.0 if a.flip else -1.0; var pt := f * Vector3(sx * rim, 0, 0); var wr := both.bar(a, pt, f.basis * Vector3(0, 1, 0.05), f.basis * Vector3(sx * 0.75, 0.15, -0.65), 0.012, 0.35); var far := Transform3D(wr.basis, st.base * Vector3(-sx * 0.26, -0.45, -0.25)); K._reach(st, a, far.interpolate_with(wr, grip.k), 0.25); a.set_pose(K._mix(Hands.shape("wide"), pl, grip.k * 0.92)); a.visible = grip.k > 0.02)
	var top := st.light(0, Color(1.0, 0.95, 0.82), 0.0, Vector3(-0.10, 1.95, 0.80)); st.tw(0.9, func(k: float) -> void: top.light_energy = 1.0 * k); _lower(0.35); st.move(Vector3(0.0, 1.46, 1.32), Vector3(0, 1.10, 1.9), 1.3); await st.wait(0.9); await K._to(st, grip, "k", 1.0, 0.4); _snd("cloth", -8, 1.0); st.mark("reveal")
	for i in 3: _snd("strain", -2 + i, 0.9 + 0.05 * i); _snd("groan", -12, 1.4); st.room.door_shake = 0.25 + 0.2 * i; st.shake = 0.12 + 0.08 * i; await K._to(st, q, "turn", 0.05 + 0.02 * i, 0.40, Stage.OUT); await K._to(st, q, "turn", -0.01, 0.22)
	_snd("snap", 2, 0.7); _snd("clunk", 0, 0.7); st.mark("key"); var w1 := Transform3D(Basis(Vector3.RIGHT, 0.70) * Basis(Vector3.BACK, 0.25), Vector3(0.0, 0.60, 0.42)); var fw: Transform3D = F.x; st.tw(0.62, func(k: float) -> void: F.x = fw.interpolate_with(w1, k); F.x.origin.y += 0.22 * sin(k * PI), Stage.IN); st.later(0.5, func() -> void: _snd("thud", 2, 0.8, Vector3(0, 0, 0)); st.shake = 0.9)
	await st.move(Vector3(0.02, 0.92, -0.06), Vector3(0.0, 1.75, 1.9), 0.55, Stage.IN, 0.10); await st.move(Vector3(0.0, 1.00, 0.00), Vector3(0.0, 0.52, 0.47), 0.75, Stage.OUT); await st.wait(0.8); K._to(st, q, "turn", 0.55, 1.1); await st.wait(1.3); st.mark("peak")
	await st.move(Vector3(0.0, 1.02, -0.10), Vector3(0.0, 0.86, 1.9), 1.5); st.mark("resolve"); await st.wait(2.4)

## The snap, and then somebody outside with a mask on.
func wrongkey() -> void:
	var br := Mats.flat(Color(0.60, 0.42, 0.14), 0.32); var key := st.D.node(); var bow := TorusMesh.new(); bow.inner_radius = 0.0065; bow.outer_radius = 0.0125; bow.rings = 24; bow.ring_segments = 8; st.D._mesh(bow, br, Vector3(0, 0, -0.012), Vector3.ZERO, key).scale = Vector3(1, 0.55, 1); st.D.cyl(br, 0.0030, 0.030, Vector3(0, 0, 0.014), Vector3(PI / 2, 0, 0), -1.0, key); var blade := st.D.node(); blade.reparent(key, false); st.D.cyl(br, 0.0029, 0.022, Vector3(0, 0, 0.040), Vector3(PI / 2, 0, 0), -1.0, blade); st.D.box(br, Vector3(0.0022, 0.012, 0.009), Vector3(0, -0.007, 0.046), Vector3.ZERO, blade)
	for i in 5: st.D.box(br, Vector3(0.0014, 0.0014, 0.004 + 0.002 * (i % 3)), Vector3(cos(i * 1.3) * 0.0016, sin(i * 1.3) * 0.0016, 0.029), Vector3(0.2 * sin(i), 0.2 * cos(i), 0), key)
	var hole := Vector3(-0.35, 1.28, 1.905); var a := K._arm(st, false); var p := Hands.shape("key"); var lay_open := K._mix(Hands.shape("open"), Hands.shape("rest"), 0.75); var q := {k = 0.0, turn = 0.0, see = 0.0}; var in_ := Transform3D(Basis(), hole - Vector3(0, 0, 0.028)); var both := st.you.both
	st.every(func(t: float, _d: float) -> void:
		var bb := st.base.basis; var palm := K._w(st.base * Vector3(0.075, -0.150, -0.300), bb * Vector3(-0.42, 0.52, -0.74), bb * Vector3(0.05, -0.80, -0.60)); var lie := palm * Transform3D(Basis(Vector3(0.90, 0, 0.44), Vector3(0, -1, 0), Vector3(0.44, 0, -0.90)), Vector3(-0.004, -0.031, -0.062)); var from := Transform3D(Basis(), hole + Vector3(-0.10, -0.24, -0.40)); var x := from.interpolate_with(in_, q.k); x.basis = x.basis * Basis(Vector3.BACK, q.turn); x.origin.y += 0.0008 * sin(t * 2.6); key.global_transform = x.interpolate_with(lie, q.see)
		var b := x.basis; var w := both.pinch(a, x * Vector3(0, 0, -0.012), b * Vector3(0.75, 0.55, -0.1), b * Vector3(-0.15, 0.30, 0.95), p).interpolate_with(palm, q.see); K._reach(st, a, w, 0.28); a.set_pose(K._mix(p, lay_open, q.see)); a.visible = q.k > 0.02)
	var top := st.light(0, Color(1.0, 0.95, 0.82), 0.0, hole + Vector3(0.35, 0.45, -0.55)); st.tw(0.9, func(k: float) -> void: top.light_energy = 0.55 * k); st.later(4.9, func() -> void: st.tw(0.4, func(k: float) -> void: top.light_energy = 0.55 * (1.0 - k))); _lower(0.4); st.move(hole + Vector3(0.10, 0.17, -0.52), hole, 1.3); await st.wait(0.75); await K._to(st, q, "k", 1.0, 0.65); _snd("key", 0, 1.2, hole); st.mark("reveal"); await st.wait(0.35); await K._to(st, q, "turn", -0.42, 0.45, Stage.OUT); _snd("strain", -6, 1.6, hole); await K._to(st, q, "turn", -0.62, 0.5); blade.reparent(st.D); st.mark("key"); st.shake = 0.2; await K._to(st, q, "turn", -1.7, 0.10, Stage.OUT); await st.wait(0.25)
	K._to(st, q, "see", 1.0, 0.7, Stage.OUT); K._to(st, q, "turn", -0.4, 0.7); await st.wait(1.0); await st.wait(0.25)
	# the seam of the lift, from below to above: light, then a glowing bead, then nothing
	var X := -2.205; st.room.lift_force = 0.05; st.undo.append(func() -> void: st.room.lift_force = -1.0); var y := {y = 0.10}; var glow := Chamber.glows(Color(0.80, 0.90, 1.0), 7.0).duplicate(); var line := st.D.box(glow, Vector3(0.004, 1.0, 0.046), Vector3(X - 0.05, 1.0, 0.8)); line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beads := []; for i in 100: var bm := StandardMaterial3D.new(); bm.albedo_color = Color(0.05, 0.05, 0.055); bm.roughness = 0.45; bm.metallic = 0.7; bm.emission_enabled = true; var o := st.D.ball(bm, 0.017, Vector3(X, 0.02 + i * 0.0208, 0.8), Vector3(0.7, 0.85, 1.35 + 0.3 * sin(i * 2.3))); o.visible = false; beads.append([o, bm, 0.0])
	var arc := st.D.lamp(Color(0.72, 0.85, 1.0), 0.0, Vector3(X + 0.10, 0.1, 0.8), 4.6, true); arc.light_specular = 0.6; var hot := K._quad(st, Chamber.star_mat(6.0), Vector2(0.34, 0.34), Vector3(X + 0.03, 0.1, 0.8), Vector3(0, PI / 2, 0)); var on := {on = false}
	st.every(func(t: float, d: float) -> void:
		var h: float = y.y; line.scale.y = maxf(0.001, 2.06 - h); line.position.y = (2.06 + h) / 2; line.visible = h < 2.055; var fl := (0.45 + 0.55 * absf(sin(t * 61.0) * sin(t * 37.0 + 1.0))) if on.on else 0.0; arc.position.y = h; arc.light_energy = 6.5 * fl; hot.position.y = h; hot.visible = fl > 0.0; hot.scale = Vector3.ONE * (0.6 + 0.8 * fl); hot.rotation.x = t * 3.0
		for b: Array in beads: if b[0].position.y < h or b[0].visible: b[0].visible = true; b[2] += d; var c := exp(-float(b[2]) * 0.85); b[1].emission = Color(1.0, 0.25 + 0.55 * c, 0.03 + 0.4 * c * c); b[1].emission_energy_multiplier = 5.0 * c)
	_sparks(90, func() -> Vector3: return Vector3(X + 0.03, y.y, 0.8 + randf_range(-0.01, 0.01)), Vector3(1.0, 0.2, 0), func() -> bool: return on.on, 0.75); on.on = true;
	st.tw(4.4, func(k: float) -> void: y.y = lerpf(0.10, 2.06, k), Stage.LIN); K._to(st, q, "see", 0.25, 1.1, Stage.IN); await st.move(Vector3(-0.42, 1.55, 0.62), Vector3(-2.2, 1.0, 0.8), 1.35); st.mark("peak"); a.scale = Vector3.ONE * 0.001; await st.move(Vector3(-0.70, 1.58, 0.72), Vector3(-2.2, 1.60, 0.8), 2.0); await st.move(Vector3(-1.02, 1.66, 0.76), Vector3(-2.2, 1.92, 0.8), 1.15); on.on = false; st.mark("resolve"); await st.wait(1.5)

## Of course it was. You wipe your feet.
func spareKey() -> void:
	var c := st.load_set("hallway"); var up := c.lamp(Color(1.0, 0.80, 0.50), 0.0, Vector3(-0.55, 2.52, -4.45), 4.2, true); var pane := c.box(Chamber.glows(Color(1.0, 0.78, 0.48), 0.01).duplicate(), Vector3(0.80, 0.9, 0.01), Vector3(-0.60, 2.45, -4.95)); pane.visible = false
	st.sfx("unlock_key"); await st.wait(0.25); st.swing(1.95, 2.0, Stage.OUT); _snd("hinge", -8, 1.2); await st.move(Vector3(-0.06, 1.58, 0.90), Vector3(0, 1.36, 2.4), 1.5); st.mark("reveal"); await st.move(Vector3(-0.02, 1.57, 1.72), _in(Vector3(0.25, 1.35, -3.4)), 1.3); await st.wait(0.2); st.mark("key"); await st.wait(0.35)
	st.move(Vector3(0.0, 1.57, 1.85), _in(Vector3(-0.58, 1.95, -3.9)), 1.1); await st.wait(0.75); pane.visible = true; st.tw(0.12, func(k: float) -> void: up.light_energy = 3.2 * k); await st.wait(0.9)
	# your own shoes
	var me := _who({"head": "a", "wear": "uniform", "shirt": "#7d8fa6", "legs": "#1d222d"}, Vector3(0.02, 0.022, 2.77), 0.0); var feet := B_._bend(me); for m in me.find_children("*", "MeshInstance3D", true, false): if String(m.name).begins_with("Head") or String(m.name).begins_with("Hair") or String(m.name) in ["Skin", "Lashes", "Cornea", "Cap", "Brows", "Eyes", "Teeth"] or "cap" in String(m.name).to_lower(): m.visible = false
	me.visible = false; _lower(0.6); st.later(0.85, func() -> void: me.visible = true); await st.move(Vector3(0.0, 1.62, 3.10), Vector3(0.02, 0.02, 3.34), 1.1); var s := {z = 0.0}; for i in 4: st.later(0.15 + i * 0.42, func() -> void: _snd("rug", -5, 1.2 + 0.1 * (i % 2), Vector3(0, 0, 2.7)))
	st.every(func(_t: float, _d: float) -> void: var w := 0.15 * sin(float(s.z) * PI * 8.0); feet.by = {"thigh_l": Vector3(-0.04 + w, 0, 0), "foot_l": Vector3(-w, 0, 0), "thigh_r": Vector3(-0.04 - w, 0, 0), "foot_r": Vector3(w, 0, 0)}); await K._to(st, s, "z", 1.0, 1.75, Stage.LIN); await st.wait(0.15); st.mark("peak"); st.later(0.75, func() -> void: me.visible = false)
	var bowl := _in(Vector3(0.70, 0.612, -3.5)); var key := st.D.item("matkey", bowl + Vector3(0, 0.3, 0)); key.visible = false; var a := K._arm(st, false); var p := Hands.shape("pinch"); var q := {k = 0.0, open = 0.0}; var over := bowl + Vector3(0.015, 0.235, -0.01)
	st.every(func(_t: float, _d: float) -> void: var at := (bowl + Vector3(0.30, 0.02, -0.55)).lerp(over, q.k); var w := st.you.both.pinch(a, at, Vector3(0.8, 0.3, -0.3), Vector3(-0.15, -0.72, 0.66), p); K._reach(st, a, w, 0.30); a.set_pose(K._mix(p, Hands.shape("open"), float(q.open) * 0.6)); a.visible = q.k > 0.02; if q.open == 0.0: key.visible = a.visible; key.global_transform = Transform3D(Basis(Vector3(0, 0, 1), 0.3) * Basis(Vector3.RIGHT, PI / 2), at + Vector3(0, -0.02, 0)))
	await st.move(Vector3(-0.50, 1.33, 5.31), bowl + Vector3(0, 0.10, 0), 1.6); await K._to(st, q, "k", 1.0, 0.55, Stage.OUT); await st.wait(0.2); q.open = 0.001; K._to(st, q, "open", 1.0, 0.2); var k0 := key.global_transform; var k1 := Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, 0.22), bowl + Vector3(0.012, 0.050, -0.012))
	await st.tw(0.20, func(k: float) -> void: key.global_transform = k0.interpolate_with(k1, k), Stage.IN); _snd("keydrop", 2, 1.3, bowl); st.tw(0.3, func(k: float) -> void: key.global_transform = Transform3D(k1.basis * Basis(Vector3.UP, 0.35 * k), k1.origin + Vector3(0, 0.016 * sin(k * PI), 0)), Stage.OUT); K._to(st, q, "k", 0.0, 0.8, Stage.IN); await st.move(bowl + Vector3(0.12, 0.42, -0.36), bowl + Vector3(0, 0.02, 0), 1.4); st.mark("resolve"); await st.wait(1.4)

## You are standing exactly where the letterbox lands.
func unhinged() -> void:
	var c := st.load_set("nested"); c.ticks.clear(); c.crack = false; var leaf: Node3D = st.room.n.door_leaf; var h := st.room.home("door_leaf"); var fall := func(a: float) -> void: leaf.set_meta("held", true); leaf.global_transform = Transform3D(Basis(Vector3.RIGHT, -a), Vector3(0, 0, h.origin.z)) * Transform3D(h.basis, Vector3(h.origin.x, 0, 0))
	var at := func(a: float) -> Vector3: return Vector3(0, 0, h.origin.z) + Basis(Vector3.RIGHT, -a) * Vector3(0, 0.735, 0.055)
	_lower(0.32); var A := 1.10; var eye: Vector3 = at.call(A); var end := PI / 2 - 0.07; st.room.unbolt(0.4); _snd("clink", 0, 0.8, Vector3(0.6, 0.1, 1.9)); st.every(func(_t: float, _d: float) -> void: st.room.letter_open = 3.0 if st.T > 1.5 else st.room.letter_open)
	await st.wait(0.35); st.move(Vector3(-0.02, 1.58, 0.62), Vector3(0, 1.45, 2.0), 1.4); await st.wait(0.8); _snd("groan", 0, 0.7); await st.tw(1.3, func(k: float) -> void: fall.call(0.085 * k); st.spot_k = 0.5 * k); st.mark("reveal"); await st.wait(0.3); st.mark("key"); st.tw(0.5, func(k: float) -> void: fall.call(0.085 + 0.05 * k)); await st.wait(0.2)
	st.move(eye, eye + Vector3(0, 0.42, 1.0), 0.68, Stage.OUT); await st.wait(0.51); await st.tw(0.62, func(k: float) -> void: fall.call(0.135 + (A - 0.135) * k); st.spot_k = 1.0, Stage.IN); st.tw(0.10, func(k: float) -> void: st.fx("lids", 0.75 * sin(k * PI)), Stage.LIN); await st.tw(0.17, func(k: float) -> void: fall.call(A + (end - A) * k), Stage.LIN)
	st.shake = 1.5; K._crumbs(st, 220, Vector3(0, 0, 0.9), Vector3(1.3, 0.8, 1.2), 0.35, 0.005, Color(0.5, 0.48, 0.45)); await st.wait(0.75); await st.move(Vector3(0, 1.52, eye.z - 0.02), _in(Vector3(0, 0.95, -1.95)), 1.9); st.mark("peak"); await st.wait(1.1)
	var me := _who("guard", Vector3(0, 0.06, eye.z - 0.10), 0.0); me.look_at_point(_in(Vector3(0, 0.9, -1.9))); st.light(0, Color(0.95, 0.85, 0.70), 1.1, Vector3(0.5, 2.45, 0.5)); st.cut(Vector3(0.10, 2.52, 0.78), Vector3(0.0, 0.0, 1.12)); st.move(Vector3(0.16, 2.54, 0.60), Vector3(0.0, 0.0, 1.10), 3.0, Stage.LIN); await st.wait(1.0); st.mark("resolve"); me.look_at_point(Vector3(0.0, 0.0, eye.z + 0.35)); await st.wait(1.8)


## A hundred of them, breathing as one.
func naproom() -> void:
	var c := st.load_set("beds"); var bed := Vector3(1.74, 0, -1.95); var was := K._piece(st, "quiltopen", bed); var dye: Material = null
	for m: MeshInstance3D in [was] + was.find_children("*", "MeshInstance3D", true, false): if m.material_override and dye == null: dye = m.material_override
	var qs := []; for m in c.find_children("*", "MeshInstance3D", true, false): if m.get_parent() == c and absf(m.position.x) > 1.7 and absf(m.position.x) < 1.8 and m != was and m.get_aabb().size.y > 0.30 and m.get_aabb().size.z > 1.3 and m.position.y < 0.01 and m.get_aabb().position.y > 0.2: qs.append(m)
	st.every(func(t: float, _d: float) -> void: for m: Node3D in qs: m.scale.y = 1.20 + 0.050 * sin(t * 1.45)); was.visible = false; var shut := c.prop("quilt", bed, PI / -2.0, 1.0, null, Color("#d8dce8"));
	K._fit(c, "EARNED", 0.72); st.dim(0.35, 2.0); await st.wait(0.2); st.move(Vector3(-0.10, 1.58, 0.62), Vector3(-0.05, 1.32, 2.4), 1.6); await st.wait(0.4); st.room.unbolt(0.8); await st.wait(0.6); st.swing(1.95, 2.6); _snd("creak", -14, 0.6); await st.wait(1.7); st.mark("reveal"); await st.move(Vector3(-0.02, 1.55, 1.90), _in(Vector3(-0.25, 0.90, -6.0)), 1.9); await st.wait(0.4)
	var turn := {k = 0.0}; var flap := _flap(c, dye); st.every(func(_t: float, _d: float) -> void: flap.call(float(turn.k))); shut.visible = false; await st.move(Vector3(-0.28, 1.45, 2.95), _in(Vector3(1.95, 0.56, -1.95)), 1.6); st.mark("key"); await st.wait(0.25); _lower(1.3); await K._to(st, turn, "k", 1.0, 1.4); st.mark("peak"); await st.wait(0.3)
	await st.move(Vector3(-1.42, 1.18, 3.72), _in(Vector3(2.36, 0.665, -1.95)), 1.7); await st.move(Vector3(-1.80, 1.02, 3.86), _in(Vector3(2.36, 0.665, -1.95)), 1.2, Stage.OUT); st.mark("resolve"); await st.wait(1.4)
## A blanket on the first bed whose corner by the pillow can be folded back: call it with 0..1
func _flap(c: Chamber, dye: Material) -> Callable:
	var NX := 26; var NZ := 34; var o := MeshInstance3D.new(); c.add_child(o); o.position = Vector3(1.74, 0, -1.95); o.rotation.y = -PI / 2; o.material_override = dye if dye else Mats.flat(Color("#c8ccd8"), 0.95); var lin := MeshInstance3D.new(); o.add_child(lin); lin.material_override = Mats.flat(Color("#dcdcd6"), 0.95); var last := [-1.0]
	return func(k: float) -> void:
		if absf(k - last[0]) < 0.0005: return
		last[0] = k; var pts := []
		for j in NZ + 1:
			for i in NX + 1: # x across the bed (the aisle side is where you are), z from the pillow to the foot
				var u := -0.72 + 1.44 * i / NX; var v := -0.52 + 1.50 * j / NZ; var over := maxf(0.0, absf(u) - 0.50); var p := Vector3(clampf(u, -0.50, 0.50) + signf(u) * 0.045 * minf(1.0, over / 0.05), 0.545 - maxf(0.0, over - 0.02) + 0.012 * sin(u * 9.0) * sin(v * 6.0), v)
				var n := Vector2(0.62, -0.785); var dd := Vector2(u, v).dot(n) - 0.30; if dd > 0.0 and u > -0.3: var r := 0.045; var an := minf(dd / r, PI * k); var rest := dd - an * r; var fl := Vector2(u, v) - n * dd; var out := r * sin(an) + rest * cos(an); var hgt := r * (1.0 - cos(an)) + rest * sin(an); var g := fl + n * out; p = p.lerp(Vector3(clampf(g.x, -0.62, 0.55), 0.556 + hgt, g.y), smoothstep(0.0, 0.12, k))
				pts.append(p)
		for side in 2: # the cloth, and its lighter lining
			var sf := SurfaceTool.new(); sf.begin(Mesh.PRIMITIVE_TRIANGLES); sf.set_smooth_group(0)
			for j in NZ: for i in NX: var a := j * (NX + 1) + i; for t: int in ([a, a + 1, a + NX + 1, a + 1, a + NX + 2, a + NX + 1] if side == 0 else [a, a + NX + 1, a + 1, a + 1, a + NX + 1, a + NX + 2]): sf.set_uv(Vector2(t % (NX + 1), t / (NX + 1)) / 20.0); sf.add_vertex(pts[t])
			sf.index(); sf.generate_normals(); sf.generate_tangents(); (o if side == 0 else lin).mesh = sf.commit()

## Half a second late.
func itsyou() -> void:
	var c := st.load_set("mirror"); c.ticks.clear(); var p := K._first(c); p.hand_to("l", Vector3.INF); p.express("sad", 0.0); var lamp := c.node(Vector3(-0.30, 0.98, -0.70)); for x: Node3D in c.get_children(): if x is Node3D and x != lamp and x != p and x.position.distance_to(Vector3(-0.30, 0.99, -0.65)) < 0.09: x.reparent(lamp)
	for x in c.get_children(): if x is SpotLight3D and x.position.distance_to(Vector3(0.15, 1.75, 0.55)) < 0.05: x.light_energy *= 0.12 # yours is on as well
	p.hold(c.node(), "l"); var z := {z = -1.12}; var jaw := p.sk.find_bone("jaw"); var j0 := p.sk.get_bone_pose_rotation(jaw); var o := {o = 0.0}
	st.every(func(_t: float, _d: float) -> void: p.global_position = _in(Vector3(0.04, 0, z.z)); lamp.position = Vector3(0.33, 1.02 + 0.002 * sin(_t * 1.3), float(z.z) + 0.36); p.hand_to("l", _in(lamp.position + Vector3(0.0, -0.015, -0.13))); p.look_at_point(st.base.origin); p.sk.set_bone_pose_rotation(jaw, j0 * Quaternion(Vector3.RIGHT, float(o.o))))
	await st.wait(0.35); st.room.unbolt(0.5); await st.move(Vector3(0.0, 1.58, 0.70), Vector3(0, 1.50, 2.1), 1.5); st.swing(1.95, 1.5, Stage.OUT); await st.wait(0.55); st.mark("reveal"); await st.wait(0.7); st.mark("key"); await st.wait(0.5); await st.move(Vector3(0.0, 1.57, 1.10), p.bone_at("head") + Vector3(0, -0.10, 0), 1.2)
	var a := K._arm(st, true); var q := {k = 0.0, t = 0.0}; var low := func() -> Transform3D: return K._w(st.base * Vector3(-0.32, -0.60, -0.25), st.base.basis * Vector3(0.1, 0.6, -0.7), st.base.basis * Vector3(-0.3, 0.4, 0.8))
	st.every(func(t: float, _d: float) -> void: var hi := K._w(st.base * Vector3(-0.235, -0.150 + 0.002 * sin(t * 2.0), -0.44), st.base.basis * Vector3(0.05, 1.0, -0.12), st.base.basis * Vector3(0.12, 0.1, 1.0)); K._reach(st, a, (low.call() as Transform3D).interpolate_with(hi, q.k)); a.set_pose(K._mix(Hands.shape("rest"), Hands.shape("open"), q.k)); a.visible = q.k > 0.02)
	K._to(st, q, "k", 1.0, 0.65); st.later(0.50, func() -> void: p.act("wave", Vector3.INF, true)); await st.wait(1.35); await st.wait(0.4); K._to(st, q, "k", 0.0, 0.6); await st.wait(1.5); st.mark("peak")
	st.tw(2.6, func(k: float) -> void: z.z = -1.12 + 0.34 * k); st.tw(2.6, func(k: float) -> void: st.fov = -12.0 * k); await st.move(Vector3(0.0, 1.57, 1.16), p.bone_at("head") + Vector3(0, 0.02, -0.15), 1.2); p.express("sad", 0.4); await st.wait(0.9); p.express("wide", 0.3); K._to(st, o, "o", 0.30, 0.8); await st.wait(0.8); st.mark("resolve"); await st.wait(1.3)

## Left, and left, and left.
func inward() -> void:
	var c := st.load_set("spiral"); var N := 96; var mid := []; var fw := []; var ks := []; var p := Vector3.ZERO; var a := 0.0; var k := 1.0; for i in N: mid.append(p); fw.append(Vector3(-sin(a), 0, -cos(a))); ks.append(k); p += (fw[i] as Vector3) * 0.105 * k; a += 0.0105 + 0.030 * smoothstep(8, 60, i); k *= 0.972
	var eye := func(x: float, up: float) -> Vector3: x = clampf(x, 0.0, N - 1.001); var i := int(x); var f := x - i; var kk := lerpf(ks[i], ks[i + 1], f); return c.to_global((mid[i] as Vector3).lerp(mid[i + 1], f) + Vector3(0, up * kk + 1.135 * (1.0 - kk), 0))
	var dr: Node3D = c.get_node_or_null("stamp"); var kz: float = ks[N - 1]; var az := atan2(-fw[N - 1].x, -fw[N - 1].z); var foot: Vector3 = mid[N - 1] + Vector3(0, 1.135 * (1.0 - kz), 0); var tip: Vector3 = c.to_global(foot + Vector3(0, 0.024, 0) - fw[N - 1] * 0.004)
	if dr: dr.global_transform = c.global_transform * Transform3D(Basis(Vector3.UP, az + PI).scaled(Vector3.ONE * kz * 0.29), foot - fw[N - 1] * 0.003); dr.visible = true
	c.box(Mats.flat(Color(0.20, 0.35, 0.35), 0.9), Vector3(1.7 * kz, 2.7 * kz, 0.002), foot + Vector3(0, 1.3 * kz, 0) + fw[N - 1] * 0.006, Vector3(0, az, 0))
	var l := c.lamp(Color(1.0, 0.82, 0.52), 0.05, foot + Vector3(0, 0.080, 0) - fw[N - 1] * 0.03, 0.25); l.light_size = 0.0; var near_l := []; for x in c.get_children(): if x is OmniLight3D and x != l and x.position.distance_to(foot) < 0.30: near_l.append([x, x.light_energy])
	_snd("cloth", -12, 0.8); await st.wait(0.25); st.swing(1.95, 2.0); _snd("creak", -7, 0.9); await st.move(Vector3(0.0, 1.57, 0.95), Vector3(0, 1.35, 2.3), 1.5); st.mark("reveal"); await st.move(Vector3(0.0, 1.45, 1.90), eye.call(9.0, 1.15), 1.1); var s := {x = -1.8, up = 1.30, bob = 0.0}
	var from := st.base; var blend := {k = 0.0}; var b := {t = 0.0, d = 0.55}; st.every(func(t: float, d: float) -> void:
		var x: float = s.x; var kk: float = ks[clampi(int(x), 0, N - 1)]; var at: Vector3 = eye.call(x, float(s.up) + 0.035 * sin(t * 6.5) * float(s.bob)) if x >= 0.0 else c.to_global(Vector3(0, 1.30, -x * 0.1)); var to: Vector3 = eye.call(maxf(x, 0.0) + 7.0 + 4.0 * kk, lerpf(1.18, 0.80, smoothstep(40.0, 80.0, x))).lerp(tip + Vector3(0, 0.004, 0), smoothstep(68.0, 80.0, x)); var y := Stage.look(at, to, 0.10 * smoothstep(6.0, 40.0, x) + 0.03 * sin(t * 3.2) * float(s.bob)); st.base = from.interpolate_with(y, blend.k)
		b.d = d)
	st.mark("key"); K._to(st, blend, "k", 1.0, 0.8); K._to(st, s, "bob", 1.0, 0.8); await K._to(st, s, "x", 34.0, 3.0, Stage.IN); _lower(0.8); K._to(st, s, "up", 0.95, 1.5); await K._to(st, s, "x", 66.0, 2.7, Stage.LIN); st.mark("peak"); K._to(st, s, "bob", 0.0, 1.8); await K._to(st, s, "x", 80.5, 2.4, Stage.OUT)
	var arm := K._arm(st, false); var q := {k = 0.0}; var pose := Hands.shape("thumb"); var near := tip + (st.base.origin - tip).normalized() * 0.03; st.every(func(_t: float, _d: float) -> void: var side := st.base.basis.x; var up := st.base.basis.y; var f := -st.base.basis.z; var ends: Vector3 = near + side * 0.025 + up * 0.044; var w := K._w(ends + side * 0.035 - up * 0.135 - f * 0.05 - up * 0.16 * float(1.0 - q.k), (up * 0.30 + f * 0.95).normalized(), side); arm.put(w, st.base * Vector3(0.14, -0.40, 0.22), side * 0.8 - up); arm.set_pose(pose); arm.visible = q.k > 0.02)
	st.tw(0.8, func(kk: float) -> void: for x: Array in near_l: x[0].light_energy = float(x[1]) * (1.0 - 0.80 * kk)); st.tw(1.6, func(kk: float) -> void: st.fov = -24.0 * kk); await K._to(st, q, "k", 1.0, 0.9, Stage.OUT); st.mark("resolve"); await st.wait(1.8)

## You hear it get to its feet.
func planetarium() -> void:
	var c := st.load_set("stars"); c.ticks.clear(); var at0 := Vector3(0, 2.1, -7.6); var it: Node3D = null; var sky := c.node(Vector3(0, 1.8, -9.0)); var parts := []
	for x in c.get_children():
		if x is Node3D and x.position.distance_to(at0) < 0.03 and x.get_child_count() > 0: it = x
		elif x is Node3D and not x is Light3D and x != sky: parts.append(x)
	for x: Node3D in parts: x.reparent(sky)
	for x in it.get_children(): if not x is MeshInstance3D: x.visible = false
	var fig := Person.new(); c.add_child(fig); fig.build("figure", 1); fig.scale = Vector3.ONE * 2.6; var black := StandardMaterial3D.new(); black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; black.albedo_color = Color(0.0006, 0.0006, 0.0012); fig.carve(black, Color.BLACK); fig.auto = true; fig.place(_in(Vector3(0.10, -2.6, -10.4)), c.global_rotation.y); fig.sit(true, true); fig.look_at_point(_in(Vector3(0, 1.6, 0)))
	# a little mist of stars behind the head, wherever it goes: black on black has no head
	var mist: StandardMaterial3D = Chamber.star_mat(1.0).duplicate(); mist.vertex_color_use_as_albedo = false; mist.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mist.albedo_texture = _soft(); mist.albedo_color = Color(0.40, 0.34, 0.66); var veil := K._quad(st, mist, Vector2(6.4, 5.4), Vector3.ZERO); st.every(func(_t: float, _d: float) -> void: var hp := fig.bone_at("head") + Vector3(0, 0.15, 0); veil.global_position = hp + (hp - st.base.origin).normalized() * 1.4)
	var grow := {k = 0.0, z = 0.0, turn = 1.0}; st.every(func(_t: float, d: float) -> void: sky.rotation.z += d * 0.050 * float(grow.turn); fig.global_position = _in(Vector3(0.10, -2.6, -10.4 + 3.4 * float(grow.z))); var hd := c.to_local(fig.bone_at("hand_r")) + Vector3(0, 0.10, 0.12); it.position = at0.lerp(hd, grow.k); it.scale = Vector3.ONE * (1.0 + 1.0 * float(grow.z)))
	st.dim(0.12, 1.2); await st.wait(0.2); await st.move(Vector3(-0.05, 1.58, 0.70), Vector3(0, 1.55, 2.3), 1.3); st.swing(1.95, 2.6, Stage.IO); await st.wait(1.2); st.later(0.75, func() -> void: st.mark("reveal")); await st.move(Vector3(0.0, 1.55, 1.95), _in(Vector3(0.0, 1.5, -7.6)), 1.5); st.move(Vector3(0.0, 1.52, 2.02), Vector3(0.05, -1.2, 4.4), 0.9); await st.wait(1.0); await st.move(Vector3(0.0, 1.55, 2.0), _in(Vector3(0.0, 2.05, -7.6)), 1.1); st.mark("key")
	K._to(st, grow, "k", 0.10, 0.5); await st.wait(1.9); fig.sit(false); fig.act("wave", Vector3.INF, true); await st.wait(0.25); K._to(st, grow, "k", 1.0, 0.9); await st.wait(1.1); st.mark("peak"); K._to(st, grow, "z", 1.0, 3.2);
	await st.move(Vector3(0.0, 1.56, 1.85), _in(Vector3(0.05, 2.0, -7.6)), 2.5); st.mark("resolve"); await st.wait(1.5)

## It was the draught they minded.
func miso() -> void:
	var c := st.load_set("cats"); c.ticks.clear(); var cats := []; var mesh: Mesh = null
	for h in c.find_children("cat_head", "", true, false): var o: Node3D = h.get_parent(); cats.append({h = h, o = o, r = (h as Node3D).rotation, y = o.rotation.y, turn = randf_range(-1.0, 1.0), k = 0.0, off = 0.0})
	if cats.is_empty(): for h in c.find_children("*", "Node3D", true, false): if String(h.name).contains("cat_head"): var o: Node3D = h.get_parent(); cats.append({h = h, o = o, r = (h as Node3D).rotation, y = o.rotation.y, turn = randf_range(-1.0, 1.0), k = 0.0, off = 0.0})
	var q := {k = 0.0, yawn = 0.0}; var best := {}; var bd := INF; for x: Dictionary in cats: var d := absf((x.o as Node3D).position.x - 0.05) + absf((x.o as Node3D).position.z + 2.0); if d < bd: bd = d; best = x
	st.every(func(t: float, _d: float) -> void:
		for i in cats.size():
			var x: Dictionary = cats[i]; var h: Node3D = x.h; var e := smoothstep(0.0, 1.0, float(q.k)); var o: Node3D = x.o; var yaw := wrapf(atan2(-o.position.x, 1.2 - o.position.z) - o.rotation.y, -PI, PI); h.rotation = (x.r as Vector3) + Vector3(-0.55 * float(q.yawn) if x == best else 0.0, lerpf(float(x.turn) * 0.9 + 0.05 * sin(t * 0.6 + i), clampf(yaw, -1.2, 1.2), e), 0.10 * sin(i * 2.1) * (1.0 - e)))
	var near := st.D.item("cat", Vector3(-0.27, 0.0, 2.52), atan2(-0.25, -1.25)); Fur.grow(near); near.visible = false; var nh: Node3D = near.find_child("*head*", true, false); var warm := st.D.lamp(Color(1.0, 0.84, 0.64), 0.0, Vector3(-0.55, 0.95, 1.60), 1.8) # the one who sees to the draught
	_snd("catflap", -10, 1.0); await st.wait(0.2); st.move(Vector3(-1.02, 1.22, 0.78), Vector3(-0.30, 0.72, 2.3), 1.3); await st.wait(0.4); await st.swing(0.26, 1.1, Stage.OUT); st.mark("reveal"); await st.wait(0.3); st.mark("key"); st.swing(1.95, 2.0, Stage.IO); await st.move(Vector3(-0.02, 0.92, 1.35), _in(Vector3(0.0, 0.62, -3.2)), 1.8)
	await st.wait(0.15); await st.tw(0.28, func(k: float) -> void: q.k = k, Stage.OUT); await st.wait(0.35); var bo: Node3D = best.o; await st.move(Vector3(-0.04, 0.52, 2.75), bo.global_position + Vector3(0, 0.20, 0), 1.3); st.mark("peak"); await st.tw(0.8, func(k: float) -> void: q.yawn = k); await st.wait(0.5); st.tw(0.4, func(k: float) -> void: q.yawn = 1.0 - k)
	_lower(0.5); await st.tw(0.55, func(k: float) -> void: st.fx("lids", k)); for x: Dictionary in cats: var o: Node3D = x.o; o.rotation.y = atan2(-o.position.x, 1.2 - o.position.z) + PI + randf_range(-0.35, 0.35); x.turn = 0.0
	q.k = 0.0; near.visible = true; warm.light_energy = 0.55; st.fov = -14.0; st.cut(Vector3(-0.52, 0.66, 0.92), near.position + Vector3(0.02, 0.24, 0)); st.swing(1.3, 0.3)
	if nh: var r0 := nh.rotation; st.every(func(t: float, _d: float) -> void: nh.rotation = r0 + Vector3(0.05 * sin(t * 0.9), 0.10 * sin(t * 0.7), 0.05 * sin(t * 1.3)))
	await st.wait(0.35); await st.tw(0.45, func(k: float) -> void: st.fx("lids", 1.0 - k)); await st.wait(0.35); _snd("rug", 0, 0.7, Vector3(0, 0, 1.7)); _snd("hinge", -8, 0.8); st.move(Vector3(-0.50, 0.40, 1.34), near.position + Vector3(0, 0.265, 0), 2.2); st.tw(2.2, func(k: float) -> void: st.fov = -14.0 - 26.0 * k); await st.swing(0.52, 2.2); st.mark("resolve"); await st.swing(0.51, 1.3); _snd("clunk", -4, 0.9)

## One word gets out.
func smallest() -> void:
	var c := st.load_set("dot"); c.ticks.clear(); for x in c.get_children(): if x is Label3D: x.visible = false
	var n := 940; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var qm := QuadMesh.new(); qm.size = Vector2.ONE * 0.0056; mm.mesh = qm; mm.instance_count = n; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = Chamber.star_mat(2.6); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; st.D.add_child(o); var ps := []; for i in n: ps.append({p = Vector3(randf_range(-0.86, -0.50), randf_range(0.85, 2.0), randf_range(0.75, 1.86)), v = Vector3.ZERO, s = randf_range(0.35, 1.0), f = randf() * TAU})
	# most of the dust is the word itself: it comes out letter by letter, hangs there, and is nearly readable
	var said := _word("nearly", 0.066, 750); var hang := Stage.look(Vector3(-0.72, 1.50, 1.42), Vector3(-0.46, 1.46, 1.93)); hang.origin = Vector3(-0.592, 1.482, 1.665)
	var sh: Shader = load("res://shaders/scene_smallest.gdshader"); var m := ShaderMaterial.new(); m.shader = sh; var sheets := []; for i in 3: var s := K._quad(st, m, Vector2(1.2, 2.0), Vector3.ZERO); sheets.append(s)
	var slit := st.light(0, Color(1.0, 0.97, 0.90), 0.0, Vector3(-0.66, 1.46, 1.58)); var g := {k = 0.0, puff = -9.0}; st.every(func(t: float, d: float) -> void:
		var a := st.room.door_angle; var gap := Vector3(-0.505, 1.40, 1.90); m.set_shader_parameter("k", float(g.k)); slit.light_energy = 0.35 * float(g.k); for i in 3: sheets[i].global_transform = Transform3D(Basis(Vector3(-0.06 * i, 0, -1).normalized(), Vector3.UP, Vector3(-0.06 * i, 0, -1).normalized().cross(Vector3.UP)), gap + Vector3(-0.012 * i, 0, 0) + Vector3(-0.06 * i, 0, -1).normalized() * 0.6)
		var age: float = st.T - float(g.puff)
		for i in n:
			var q: Dictionary = ps[i]; var p: Vector3 = q.p; var from := Vector3(-0.51, 1.47, 1.92); var r := p - from
			if i < said.size():
				var w: Array = said[i]; var f: float = q.f; var e := smoothstep(0.0, 0.42, age - 0.02 - 0.42 * float(w[1])); var gone := maxf(0.0, age - 1.25); if e <= 0.0: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), from)); continue
				var way := Vector3(sin(f * 3.0) * 0.8 - 0.25, cos(f * 5.0) * 0.6, 0.35 + 0.5 * sin(f * 7.0)) # each its own way, once nobody holds them together
				p = Vector3(-0.512, 1.47 + (w[0] as Vector3).y * 1.6, 1.90).lerp(hang * ((w[0] as Vector3) + Vector3(0.0016 * sin(t * 1.3 + f), 0.0016 * cos(t * 1.1 + f * 2.0), 0.004 * sin(f * 9.0)) + way * 0.045 * pow(gone, 1.4)), e); var big := 0.22 + 0.24 * float(q.s); mm.set_instance_transform(i, Transform3D(st.base.basis.scaled(Vector3.ONE * big), p)); mm.set_instance_color(i, Color(1.0, 0.96, 0.88) * (0.35 + 0.65 * float(q.s)) * (0.5 + 0.5 * e) * exp(-gone * 0.45)); continue
			for w in 2: var ag := age - 0.36 * w; if ag > 0.0 and ag < 0.7: var near := exp(-pow((r.length() - ag * 1.7) / 0.16, 2.0)); q.v += (r.normalized() * 0.9 + Vector3(-r.y, r.z * 0.4, r.x) * 2.2) * near * d * (2.4 - 0.9 * w) * exp(-absf(r.y) * 1.6)
			q.v = (q.v as Vector3) * exp(-d * 2.6) ; p += (q.v as Vector3) * d + Vector3(0.006 * sin(t * 0.5 + float(q.f)), -0.004 + 0.005 * cos(t * 0.7 + float(q.f)), 0.004 * sin(t * 0.3 + float(q.f))) * d * 2.0; q.p = p
			var lit := float(g.k) * exp(-absf(p.x + 0.53) * 4.5) * (0.35 + 0.65 * exp(-(1.9 - p.z) * 1.1)) * float(q.s) * 2.2 * (0.6 + 0.4 * sin(t * 2.0 + float(q.f) * 5.0)); var fl: Vector3 = (q.v as Vector3) * st.base.basis; fl.z = 0.0; var len_ := fl.length(); var bs := st.base.basis * Basis(Vector3.BACK, fl.angle_to(Vector3.RIGHT) * signf(fl.y) if len_ > 0.02 else 0.0); mm.set_instance_transform(i, Transform3D(Basis(bs.x * float(q.s) * (1.0 + 9.0 * len_), bs.y * float(q.s), bs.z), p)); mm.set_instance_color(i, Color(1.0, 0.96, 0.88) * lit))
	st.snd.one("lp_hush", -30, 1.0); st.dim(0.10, 1.2); await st.wait(0.3); _lower(0.9); await st.move(Vector3(-0.28, 1.58, 1.00), Vector3(-0.52, 1.46, 2.0), 1.7); st.mark("reveal"); await st.move(Vector3(-0.72, 1.50, 1.42), Vector3(-0.46, 1.46, 1.93), 1.5, Stage.IO); await st.wait(0.4)
	st.room.unbolt(0.3); await st.wait(0.3); _snd("click", -14, 0.8, Vector3(-0.5, 1.4, 1.9)); st.swing(0.052, 0.5, Stage.OUT); K._to(st, g, "k", 1.0, 0.5, Stage.OUT); await st.wait(0.8); st.mark("key"); g.puff = st.T - 0.24; st.tw(0.5, func(k: float) -> void: st.shake = 0.06 * sin(k * PI)); await st.wait(0.75); st.mark("peak"); await st.wait(0.7); st.swing(0.012, 0.6, Stage.IN); K._to(st, g, "k", 0.42, 0.6); await st.move(Vector3(-0.715, 1.50, 1.37), Vector3(-0.47, 1.465, 1.93), 1.5, Stage.OUT); st.mark("resolve"); await st.wait(1.1)
