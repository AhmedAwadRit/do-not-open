class_name QuietView
extends RefCounted
## The small wrong things of core/quiet.gd, as you see them. The rules say when one is due; this shows it and puts everything back.
## Nothing here changes what can be used, read or won. What jumps from one state to another only does so while nobody can see it.
##
## Room calls:  quiet.build(self) once;  quiet.update(dt, cam) at the end of sync(), after everything it bends;  quiet.reset() with the room.
## The sounds are asked for by name as the thing happens ("q_" and its id); audio.gd knows which of them make one.

const SLY := ["chair_turned", "sleeve", "mug_turned", "day_more", "watch_now", "stars_moved"] ## these wait until you look elsewhere
const STAY := ["chair_turned", "sleeve", "mug_turned", "stars_moved"] ## until the night is over, or until somebody uses it
const FOURTH := Vector3(1.0785, 0.255, 0.0140) ## on the desk: one lamp further than the third, in the steel of its cheek
const THIRTEENTH := Rect2(0.822, -0.0065, 0.206, 0.073) ## on the desk: the blank strip between the lamps and the book
const LINE := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform vec2 size; uniform float gap;
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }
void fragment() {
	vec2 p = (UV - 0.5) * size; float d = box(p, size * 0.5 - 0.004, 0.004); float w = max(fwidth(d), 0.00005);
	float dark = 1.0 - smoothstep(gap * 0.5 - w * 0.5, gap * 0.5 + w * 0.5, abs(d)); float rim = 1.0 - smoothstep(0.0, w * 1.5, abs(d - gap * 0.5 - w * 0.6));
	ALBEDO = mix(vec3(0.62, 0.66, 0.64), vec3(0.004), dark); ROUGHNESS = mix(0.35, 1.0, dark); METALLIC = 0.0; SPECULAR = mix(0.5, 0.0, dark);
	ALPHA = clamp(max(dark, rim * 0.35 * step(0.0, p.y)), 0.0, 1.0) * smoothstep(0.0, 0.0004, gap);
}"""

var room: Room
var g: GameRules
var on := {} ## id -> seconds since it began
var due: Array[String] = [] ## waiting for you to look somewhere else
var step := 0.0
var lamp: MeshInstance3D
var seam: MeshInstance3D
var board: Array[MeshInstance3D] = []
var seat := 0.0 ## how the chair stood before
var mug := Transform3D.IDENTITY ## and the mug
var stood := 0.0 ## where the second hand was
var frames := 0 ## pictures the camera still takes from the front
var front := Transform3D.IDENTITY
var picture: Image ## the Founder with a watch that has no hands
var pocket := Transform3D.IDENTITY

func build(r: Room) -> void:
	room = r; g = r.g; g.quiet.connect(_due)
	var at := Room.desk_at(FOURTH.x, FOURTH.y, FOURTH.z); var flat := at.basis * Basis(Vector3.RIGHT, -PI / 2)
	lamp = _hang(0.040 * Vector2.ONE, Transform3D(flat, at.origin)); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.disable_fog = true
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.58, 0.76, 1.0]); gr.colors = PackedColorArray([Color.WHITE, Color(0.72, 0.72, 0.72), Color(0.16, 0.16, 0.16), Color.BLACK])
	var tx := GradientTexture2D.new(); tx.gradient = gr; tx.fill = GradientTexture2D.FILL_RADIAL; tx.fill_from = Vector2(0.5, 0.5); tx.fill_to = Vector2(1.0, 0.5); tx.width = 128; tx.height = 128; m.albedo_texture = tx; lamp.material_override = m
	var c := THIRTEENTH.get_center(); at = Room.desk_at(c.x, c.y, 0.0006); seam = _hang(THIRTEENTH.size, Transform3D(flat, at.origin)); var s := ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = LINE; s.set_shader_parameter("size", THIRTEENTH.size); seam.material_override = s
	if room.finds.sheet.has("nought0") and room.n.has("days"):
		var k := 0.600 / 210.0 # the print is 210 wide, and 0.6 m on the wall
		for i in 4:
			var o := MeshInstance3D.new(); o.mesh = room.finds._picture("nought%d" % i, Vector2(32, 49) * k); o.material_override = Mats.get_mat("S_finds"); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; room.n.days.add_child(o)
			o.position = Vector3((47.0 + i * 38.6 - 105.0) * k, (42.0 - 48.5) * k, -0.0075); board.append(o)
	if room.n.has("coat_sleeve"): pocket = room.home("coat_sleeve") * Transform3D(Basis(Vector3.BACK, deg_to_rad(-12.5)) * Basis(Vector3.RIGHT, deg_to_rad(0.5)) * Basis.from_scale(Vector3(1, 0.90, 1)), Vector3.ZERO) # an arm that is bent looks shorter: the cuff ends behind the flap

func _hang(size: Vector2, at: Transform3D) -> MeshInstance3D:
	var o := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = size; o.mesh = q; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; room.add_child(o); o.transform = at; return o

# ------------------------------------------------------------------ one of them is due
func _due(id: String, _item: Dictionary) -> void:
	if on.has(id) or due.has(id): return
	if id in SLY: due.append(id)
	else: _start(id)

func _start(id: String) -> void:
	match id:
		"mug_turned": if not room.placed.p_mug.visible: return
		"clock_back": if not g.state.clock_battery: return
		"gerald_faces": if g.state.fish.out: return
		"day_more": if board.is_empty(): return
		"chair_turned": if g.state.sitting: return
		"your_face": if room.k.has("cctv_at"): return
		"stars_moved": if not g.dark(): return
	on[id] = 0.0; g.sound("q_" + id)
	match id:
		"chair_turned":
			seat = room.k.get("seat", 0.0); var to: Vector3 = Vector3(0, 0, 2.0) - room.n.chair.position; room.k.seat = seat + wrapf(atan2(-to.x, -to.z) - seat, -PI, PI)
		"your_face": frames = 3
		"clock_back": stood = floorf(g.state.real)
		"mug_turned": mug = room.placed.p_mug.transform; room.placed.p_mug.transform = mug * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		"vend_again": room.vending.say(g.save.sold, _lasts(id))
		"watch_now": _watch(true)

func _end(id: String) -> void:
	on.erase(id)
	match id:
		"mug_turned": room.placed.p_mug.transform = mug
		"day_more": for o in board: o.visible = false
		"watch_now": _watch(false)
		"fourth_lamp": lamp.visible = false
		"seam": seam.visible = false
		"paper_breath": room.finds.breath = 0.0
		"four_nods": room.k.erase("nod")
		"sleeve": room.n.coat_sleeve.transform = room.home("coat_sleeve")
		"stars_moved": room.n.stars.transform = room.home("stars")
		"your_face": if room.k.get("cctv_at") == front: room.k.erase("cctv_at")

func _lasts(id: String) -> float: return INF if id in STAY else maxf(1.0 if id == "your_face" else 0.0, Quiet.item(id).secs)

## A new night: everything back where it was, at once.
func reset() -> void:
	for id: String in on.keys(): _end(id)
	due.clear(); room.k.seat = 0.0

# ------------------------------------------------------------------ every frame
func update(dt: float, cam: Camera3D) -> void:
	if cam == null or on.is_empty() and due.is_empty(): return
	step = dt
	for id: String in due.duplicate():
		if not _seen(id, cam): due.erase(id); _start(id)
	for id: String in on.keys():
		var t: float = on[id] + dt; on[id] = t; var over: bool = t >= _lasts(id)
		if over and id in SLY: over = not _seen(id, cam) or id == "watch_now" and t > 60.0 # it goes back as it came. The watch is a clue: nobody has to look away for it
		if over or _spoilt(id): _end(id)
		else: call("_" + id, t, cam)

## Would you catch it moving? A little more than the picture shows, and it does not matter what stands in between.
func _seen(id: String, cam: Camera3D) -> bool:
	var p: Vector3
	match id:
		"chair_turned": p = room.n.chair.global_position + Vector3(0, 0.6, 0)
		"sleeve": p = room.n.coat.global_transform * Vector3(0.05, -0.4, 0)
		"mug_turned": p = room.placed.p_mug.global_position
		"day_more": p = room.n.days.global_position
		"watch_now": p = room.n.painting.global_transform * Vector3(0.47, 0.07, 0.02)
		"stars_moved": p = room.n.stars.global_position
	var v := cam.global_transform.affine_inverse() * p; var tall := tan(deg_to_rad(cam.fov) * 0.5); var wide := tall * cam.get_viewport().get_visible_rect().size.aspect(); var r := 0.45 # how big it is, about
	return v.z < 0.0 and absf(v.x) < -v.z * wide + r and absf(v.y) < -v.z * tall + r

## Somebody used it, or it can no longer be what it was.
func _spoilt(id: String) -> bool:
	var s := g.state
	match id:
		"mug_turned": return not room.placed.p_mug.visible
		"sleeve": return room.k.get("coat_off", false)
		"stars_moved": return not g.dark()
		"four_nods": return s.ch != 4 or not g.monitor_on()
		"your_face": return s.ch != 1 or not g.monitor_on()
		"gerald_faces": return s.fish.out
		"clock_back": return not s.clock_battery
		"bulb_dips": return not g.lights_on()
		"chair_turned": return s.sitting and absf(room.k.seat - seat) < 0.01
	return false

func _clock_back(t: float, _c: Camera3D) -> void: # three ticks back, a rest, and four quick ones; audio.gd counts the same
	var back := 0
	for i in 3: if t > 0.02 + i * 0.5: back += 1
	var real := floorf(g.state.real); var held := stood - back # the seconds go on without it
	if t > 2.2: held = lerpf(held, real, clampf(ceilf((t - 2.2) / 0.16) / 4.0, 0.0, 1.0))
	room.n.clock_s.transform = room.home("clock_s") * Transform3D(Basis(Vector3.BACK, -roundf(held) / 60.0 * TAU), Vector3.ZERO)
func _chair_turned(_t: float, _c: Camera3D) -> void: if g.state.sitting: room.k.seat = move_toward(room.k.seat, seat, step * 6.0) # you turn it round as you sit down
func _fourth_lamp(t: float, _c: Camera3D) -> void:
	var a := smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(1.7, 2.5, t)); lamp.visible = a > 0.0; (lamp.material_override as StandardMaterial3D).albedo_color = (Color(0.05, 0.70, 0.12) * a).linear_to_srgb()
func _sleeve(_t: float, _c: Camera3D) -> void: room.n.coat_sleeve.transform = pocket
func _half_ring(t: float, _c: Camera3D) -> void:
	if g.state.phone.line == null and not g.state.ring: room.n.receiver.transform = room.home("receiver") * Transform3D(Basis(Vector3.BACK, 0.02 * sin(t * 60.0)), Vector3.ZERO)
func _mug_turned(_t: float, _c: Camera3D) -> void: pass
func _day_more(_t: float, _c: Camera3D) -> void: for o in board: o.visible = true
func _watch_now(_t: float, _c: Camera3D) -> void: if minute != int(g.state.t): _watch(true)
func _paper_breath(t: float, _c: Camera3D) -> void: room.finds.breath = 0.010 * pow(sin(PI * t / 5.0), 2.0)
func _gerald_faces(t: float, _c: Camera3D) -> void:
	var f: Node3D = room.n.fish; var a := smoothstep(0.0, 2.5, t) * (1.0 - smoothstep(27.5, 30.0, t))
	f.position = f.position.lerp(room.n.tank.position + Vector3(0, 0.155, 0.02), a); var q := f.basis.orthonormalized().get_rotation_quaternion().slerp((Basis.looking_at(Vector3.FORWARD) * Basis(Vector3.UP, PI)).get_rotation_quaternion(), a); f.basis = Basis(q).scaled(Vector3.ONE * 1.1)
func _slippers_stop(_t: float, _c: Camera3D) -> void: pass
func _four_nods(t: float, _c: Camera3D) -> void: # channel four is nearly all snow: it clears for as long as the nod takes
	var clear := smoothstep(0.0, 0.2, t) * (1.0 - smoothstep(1.75, 2.0, t)); room.screen_mat.set_shader_parameter("snow", lerpf(0.85, 0.15, clear))
	room.k.nod = 0.50 * pow(sin(PI * clampf((t - 0.2) / 0.8, 0.0, 1.0)), 2.0) + 0.30 * pow(sin(PI * clampf((t - 1.0) / 0.7, 0.0, 1.0)), 2.0)
func _your_face(_t: float, cam: Camera3D) -> void:
	if frames <= 0: return _end("your_face")
	if room.cctv_wait <= 0.0 or room.k.get("cctv_at") != front:
		var head := room.body.bone_at("head"); var way := -cam.global_basis.z; way.y = 0.0; way = way.normalized(); front = Transform3D(Basis.looking_at(-way + Vector3(0, -0.10, 0)), head + way * 0.62 + Vector3(0, 0.13, 0)); room.k.cctv_at = front
	if room.cctv_wait - step <= 0.0: frames -= 1 # this is one of them
func _seam(t: float, _c: Camera3D) -> void: seam.visible = true; (seam.material_override as ShaderMaterial).set_shader_parameter("gap", 0.0022 * smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(3.6, 5.9, t)))
func _stars_moved(_t: float, _c: Camera3D) -> void: room.n.stars.transform = room.home("stars") * Transform3D(Basis.from_scale(Vector3(1, 1, -1)), Vector3.ZERO)
func _vend_again(_t: float, _c: Camera3D) -> void: pass
func _kettle_click(_t: float, _c: Camera3D) -> void: pass
func _bulb_dips(t: float, _c: Camera3D) -> void:
	var a := 1.0 - 0.125 * smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.22, 0.4, t)); room.light_bulb.light_energy *= a; (Mats.get_mat("m_bulb") as StandardMaterial3D).emission_energy_multiplier *= a

# ------------------------------------------------------------------ the Founder's watch
## The hands are wiped off the portrait and drawn again at the time on the wall. Everything is measured by the width of the picture, so a larger one will do as well.
var minute := -1
var watch_mat: StandardMaterial3D
var watch_tex: ImageTexture
const DIAL := Vector2(0.7655, 0.4055) ## its middle on the picture, 0 to 1
const UNIT := 2.037 ## one metre of the watch, in widths of the picture

func _surface() -> int:
	var me: Mesh = room.n.painting.mesh; var want: Texture2D = Mats.tex("founder")
	for i in me.get_surface_count():
		var o: Material = room.n.painting.get_surface_override_material(i); var m := (o if o else me.surface_get_material(i)) as StandardMaterial3D
		if m and (m == watch_mat or m.albedo_texture == want): return i
	return -1

func _watch(now: bool) -> void:
	var i := _surface()
	if i < 0: return
	if not now: minute = -1; room.n.painting.set_surface_override_material(i, Mats.get_mat("m_founder")); return
	minute = int(g.state.t)
	if picture == null: _wipe()
	var im: Image = picture.duplicate(); var w := float(im.get_width()); var c := Vector2(DIAL.x * w, DIAL.y * im.get_height()); var u := UNIT * w
	for h: Array in [[minute / 720.0, 0.024, 0.0050], [minute / 60.0, 0.036, 0.0035]]:
		var d := Vector2(sin(h[0] * TAU), -cos(h[0] * TAU)); var L: float = h[1] * u; var half: float = h[2] * u * 0.5; var R := int(L + 3)
		for y in range(-R, R + 1):
			for x in range(-R, R + 1):
				var p := Vector2(x, y); var a := clampf(half + 0.5 - (p - d * clampf(p.dot(d), 0.0, L)).length(), 0.0, 1.0); var q := Vector2i((c + p).round())
				if a > 0.0: im.set_pixelv(q, im.get_pixelv(q).lerp(Color(0.055, 0.05, 0.05), a))
	im.generate_mipmaps()
	if watch_tex == null: watch_tex = ImageTexture.create_from_image(im); watch_mat = Mats.get_mat("m_founder").duplicate(); watch_mat.albedo_texture = watch_tex
	else: watch_tex.update(im)
	room.n.painting.set_surface_override_material(i, watch_mat)

func _wipe() -> void:
	picture = Mats.tex("founder").get_image()
	if picture.is_compressed(): picture.decompress()
	picture.clear_mipmaps(); picture.convert(Image.FORMAT_RGB8); var was: Image = picture.duplicate(); var w := float(was.get_width()); var c := Vector2(DIAL.x * w, DIAL.y * was.get_height()); var R := int(0.0345 * UNIT * w)
	for y in range(-R, R + 1):
		for x in range(-R, R + 1):
			var p := Vector2(x, y)
			if p.length() > R: continue
			var best := Color.BLACK
			for k in 4: var o := was.get_pixelv(Vector2i((c + p).round())); best = o if o.get_luminance() > best.get_luminance() else best; p = Vector2(-p.y, p.x) # a hand never covers all four quarters
			picture.set_pixelv(Vector2i((c + Vector2(x, y)).round()), best)
