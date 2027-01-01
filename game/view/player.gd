class_name Player
extends CharacterBody3D
## You: legs, eyes, two hands. The right one always has the torch in it.

const EYE := 1.60
const REACH := 1.75
const LOW := 0.61 ## how high your eyes are when you are down on your heels

var room: Room
var g: GameRules
var cam: Camera3D
var rig: Node3D
var torch: Torch
var focus_d := 0.4
var left_hold := 0.0 ## the torch in the other hand, out of the picture
var cross := 2.0 ## how far away the torch meets the line of sight
var left: Node3D
var left_id := ""
var both: Hands
var shut_in := false ## in the locker
var seen := {} ## what is under the pointer
var ink := Ink.new()

var yaw := 0.0
var pitch := 0.0
var enabled := false ## can walk and look
var sens := 1.0
var invert := false
var bob := 0.0
var step_at := 0.0
var eye := EYE
var eye_v := 0.0
var zoom := 0.0
var want_zoom := false
var base_fov := 70.0
var sway := Vector2.ZERO
var turn := Vector2.ZERO
var swing := 0.0 ## 1 at the start of a blow, 0 at rest
var focus_id := ""
var focus_t := 0.0
var focus_xf := Transform3D()
var walk_xf := Transform3D()
var aim := Vector2(0.5, 0.5) ## where you are pointing, 0..1 of the screen
var locked := false ## holding a dial: the view stays put
var glow: OmniLight3D
var free := false ## something else is moving the camera
var kick := Vector3.ZERO
var stepped := func(): pass
var crouched := false ## down on your heels, or still under something
var want_low := false
var legs: CollisionShape3D
var calm := false ## no shaking, for people it makes ill

func build(room_: Room, rules: GameRules) -> void:
	room = room_; g = rules
	collision_layer = 0; collision_mask = Room.L_WORLD; motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 0.19; cy.height = 1.2; cs.shape = cy; cs.position.y = 0.75; add_child(cs); legs = cs
	cam = Camera3D.new(); cam.fov = base_fov; cam.near = 0.02; cam.far = 40.0; cam.cull_mask = Room.V_NORMAL | Paper.PAGE | HANDS; cam.top_level = true; add_child(cam)
	glow = OmniLight3D.new(); glow.light_color = Color(1.0, 0.93, 0.82); glow.omni_range = 1.4; glow.light_cull_mask = IN_HAND; glow.light_specular = 0.3; glow.light_volumetric_fog_energy = 0.0; glow.position = Vector3(0.05, 0.12, -0.05); cam.add_child(glow)
	rig = Node3D.new(); cam.add_child(rig)
	torch = Torch.new(); rig.add_child(torch); torch.build(room.item("flashlight")); for mi: MeshInstance3D in torch.find_children("*", "MeshInstance3D", true, false): Mats.relayer(mi, HANDS)
	both = Hands.new(); rig.add_child(both); both.build(room, self); both.torch_grip(torch.body); left = both.left
	ink.build(room, cam)

func place(at: Vector3, yaw_: float, pitch_ := 0.0) -> void:
	position = at; yaw = yaw_; pitch = pitch_; focus_id = ""; focus_t = 0.0; free = false; shut_in = false; crouched = false; want_low = false

func look(rel: Vector2) -> void:
	if focus_id != "" or free: return
	var k := 0.0021 * sens * lerpf(1.0, 0.42, zoom)
	yaw -= rel.x * k; pitch = clampf(pitch - rel.y * k * (-1.0 if invert else 1.0), -1.45, 1.45); turn += rel * 0.00022

## Down on your heels, or up again. Where there is something over your head you stay down, and come up as soon as you are out from under it.
func crouch(on: bool) -> void: want_low = on
func can_stand() -> bool:
	var q := PhysicsShapeQueryParameters3D.new(); var c := CylinderShape3D.new(); c.radius = 0.17; c.height = 0.95; q.shape = c; q.transform = Transform3D(Basis(), position + Vector3(0, 1.19, 0)); q.collision_mask = Room.L_WORLD
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func forward() -> Vector3: return -cam.global_basis.z

## The direction you are pointing, which is not always the way you are facing.
func aim_dir() -> Vector3:
	var vp := cam.get_viewport().get_visible_rect().size
	return cam.project_ray_normal(aim * vp)

# ------------------------------------------------------------------ leaning in
## Where to put your eyes to use something: straight in front of it, close.
const VIEWS := {terminal = [0.46, Vector3(0, 0.10, 1), Vector3(0, 0, 0)], radio = [0.44, Vector3(0, 0.02, 1), Vector3(0, -0.02, 0)], safe = [0.42, Vector3(0, 0, 1), Vector3(0, 0, 0)], locker = [0.46, Vector3(0, 0.1, 1), Vector3(0, 0, 0)], phone = [0.42, Vector3(0, 0, 1), Vector3(0, 0, 0)], vending = [0.62, Vector3(0, 0, 1), Vector3(0, 0, 0)], fusebox = [0.48, Vector3(0, 0, 1), Vector3.ZERO], mu_slot = [0.93, Vector3(0, 0, 1), Vector3.ZERO], mu_a = [0.93, Vector3(0, 0, 1), Vector3.ZERO], mu_b = [0.93, Vector3(0, 0, 1), Vector3.ZERO], mu_c = [0.93, Vector3(0, 0, 1), Vector3.ZERO], mu_send = [0.93, Vector3(0, 0, 1), Vector3.ZERO], noticeboard = [0.62, Vector3(0, 0, 1), Vector3.ZERO], thermostat = [0.34, Vector3(0, 0, 1), Vector3.ZERO]}
const UNIT := ["mu_slot", "mu_a", "mu_b", "mu_c", "mu_send"] ## one view for all of them: the whole tube, and the unit under it
const DESK := {keypad = "key_5", pattern = "dot_5", matrix = "mx_24", colour = "colour_0", roman = "roman_2", year = "disp_year"}

func focus(id: String) -> bool:
	var at: Vector3; var out: Vector3; var up := Vector3.UP; var d := 0.4
	if DESK.has(id):
		var c := Vector3.ZERO; var b := Room.desk_at(0, 0, 0).basis; at = room.n[DESK[id]].global_position + c; out = (b.y * 0.85 + b.z * 0.5).normalized(); up = -b.z; d = 0.36 if id != "matrix" else 0.42
	elif id in UNIT: at = Vector3(-0.05, 1.445, -1.73); out = Vector3(0, -0.029, 1).normalized(); d = 0.87
	elif VIEWS.has(id):
		var o: Node3D = {locker = room.n.lk_1, vending = room.n.vk_C, phone = room.n.phone, fusebox = room.n.fusebox}.get(id, room.n.get(id))
		if id == "locker" and g.state.locker.open: return false
		var bb := room._aabb(o); at = o.global_transform * bb.get_center(); out = (o.global_basis.orthonormalized() * (VIEWS[id][1] as Vector3)).normalized(); d = VIEWS[id][0]
		if id == "vending": at += o.global_basis.orthonormalized() * Vector3(-0.14, 0.02, 0); at.y = 1.22
	else: return false
	if focus_id == "": walk_xf = cam.global_transform
	focus_d = d; focus_id = id; focus_xf = Transform3D(Basis.looking_at(-out, up), at + out * d); aim = Vector2(0.5, 0.5)
	return true

func leave() -> void:
	focus_id = ""; aim = Vector2(0.5, 0.5)

# ------------------------------------------------------------------ every frame
func update(dt: float, t: float) -> void:
	var s := g.state
	var small: bool = s.small
	if s.sitting or s.hiding or small or s.over or free: want_low = false; crouched = false
	else: crouched = want_low or crouched and eye < EYE - 0.1 and not can_stand()
	if s.sitting or s.hiding or small or eye < LOW - 0.1: eye += ((0.075 if small else (1.12 if s.sitting else (1.36 if s.hiding else EYE))) - eye) * (1.0 - exp(-dt * 4.0)); eye_v = 0.0
	else: # knees, not a lift: slow at both ends
		var to := LOW if crouched else EYE; var far := eye - to; var q := (eye_v + 11.0 * far) * dt; var e := exp(-11.0 * dt); eye_v = (eye_v - 11.0 * q) * e; eye = to + (far + q) * e
	var top := remap(clampf(eye, LOW, EYE), LOW, EYE, 0.67, 1.35); (legs.shape as CylinderShape3D).height = top - 0.15; legs.position.y = 0.075 + top * 0.5
	var v := Vector3.ZERO
	if enabled and focus_id == "" and not s.sitting and not s.hiding and not locked:
		var i := Input.get_vector("left", "right", "forward", "back")
		v = (Basis(Vector3.UP, yaw) * Vector3(i.x, 0, i.y)) * (0.35 if small else 0.78 if crouched else (2.5 if Input.is_action_pressed("run") else 1.55))
	velocity = velocity.lerp(v, 1.0 - exp(-dt * (11.0 if v != Vector3.ZERO else 15.0)))
	if s.sitting:
		var c: Vector2 = room.k.chair; position = position.lerp(Vector3(c.x, 0, c.y - 0.02), 1.0 - exp(-dt * 7.0)); velocity = Vector3.ZERO
	elif s.hiding: # under the hat shelf, nose to the door
		if not shut_in: shut_in = true; yaw = -PI / 2; pitch = 0.0
		position = Vector3(-1.95, 0, 1.70); velocity = Vector3.ZERO
	elif shut_in: shut_in = false; position = Vector3(-1.62, 0, 1.45); velocity = Vector3.ZERO
	elif not free:
		move_and_slide(); position.y = 0.0; position.x = clampf(position.x, -1.95, 1.95); position.z = clampf(position.z, -1.9, 1.86); _push_chair()
	room.reading = focus_id in UNIT; room.light_bulb.light_specular = room.glide("tube_glare", 0.04 if room.reading else 0.5, 7, dt) # the bulb hangs right where the glass throws it back at you
	var speed := Vector2(velocity.x, velocity.z).length()
	bob += speed * dt * (6.4 if not small else 30.0)
	if bob - step_at > PI: step_at = bob; if speed > 0.2: stepped.call()
	# eyes
	zoom += ((1.0 if want_zoom and focus_id == "" else 0.0) - zoom) * (1.0 - exp(-dt * 12.0)); focus_t += ((1.0 if focus_id != "" else 0.0) - focus_t) * (1.0 - exp(-dt * 9.0))
	if free: return hands(dt, t, speed)
	var h := position + Vector3(0, eye, 0) + Vector3(0, absf(sin(bob * 0.5 + 0.0)) * -0.018 * minf(1.0, speed), 0) + Basis(Vector3.UP, yaw) * Vector3(sin(bob * 0.5) * 0.010 * minf(1.0, speed), 0, 0)
	h.y += sin(t * 1.25) * 0.003
	walk_xf = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch), h)
	var xf := walk_xf.interpolate_with(focus_xf, smoothstep(0.0, 1.0, focus_t)) if focus_t > 0.001 else walk_xf
	if kick.length() > 0.0005 and not calm: xf.origin += Vector3(sin(t * 71.0), sin(t * 57.0), sin(t * 63.0)) * 0.018 * kick.x; xf.basis = xf.basis * Basis(Vector3.BACK, sin(t * 49.0) * 0.008 * kick.x)
	kick.x = maxf(0.0, kick.x - dt * 1.2)
	cam.global_transform = xf; cam.fov = lerpf(lerpf(base_fov, 36.0, zoom), 54.0, focus_t); hands(dt, t, speed)

func shake(a: float) -> void:
	kick.x = maxf(kick.x, a); if a >= 0.6 and not calm: both.use("flinch", Vector3.ZERO)

## The left hand goes to what you just used: h is what pick() found.
func touch(h: Dictionary) -> void:
	if h and h.id == "mu_send": room.press_part("mu_send")
	if not h.is_empty() and not free: both.touch(h); swing = 0.0

func hands(dt: float, t: float, speed: float) -> void:
	turn = turn.lerp(Vector2.ZERO, 1.0 - exp(-dt * 9.0)); sway = sway.lerp(turn * 6.0, 1.0 - exp(-dt * 12.0))
	var s := g.state; var hide: float = room.glide("hands", 1.0 if s.hiding or s.peeping or s.small else 0.0, 10, dt)
	var side := 0.205 + 0.03 * focus_t; var low := -0.185 - 0.02 * zoom - 0.5 * hide - 0.05 * focus_t
	torch.position = Vector3(side + sin(bob * 0.5) * 0.008 * minf(speed, 1.0) - sway.x * 0.25, low - absf(cos(bob * 0.5)) * 0.010 * minf(speed, 1.0) + sin(t * 1.3) * 0.0022 + sway.y * 0.2, -0.36)
	torch.position = torch.position.lerp(Vector3(0.30, 0.20, 0.10), smoothstep(0.0, 1.0, focus_t)).lerp(Vector3(-0.42, 0.10, -0.16), left_hold) # up beside your ear when you lean in
	# point the torch at the very thing you are pointing at, however near it is
	var ad := aim_dir(); var from := cam.global_position; var rh := cam.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + ad * 6.0, Room.L_WORLD)); var far: float = clampf(from.distance_to(rh.position), 0.45, 3.2) if rh else 2.4; if focus_id != "": far = minf(far, focus_d)
	if focus_id in UNIT: ad = Vector3(from.x + ad.x / maxf(0.2, -ad.z) * 0.86 - from.x, 1.05 - from.y, -0.86).normalized() # the tube has light enough of its own, and a glare on it hides what it says
	cross += (far - cross) * (1.0 - exp(-dt * 10.0))
	var dir := cam.global_basis.inverse() * ad; var target := dir * cross + Vector3(sin(t * 0.83) * 0.012, cos(t * 1.07) * 0.010, 0) + Vector3(-sway.x, sway.y, 0) * 2.6
	torch.basis = torch.basis.orthonormalized().slerp(Basis.looking_at(target - torch.position, Vector3.UP), 1.0 - exp(-dt * 16.0))
	torch.on = s.flash and not s.hiding; torch.lean = smoothstep(0.0, 1.0, focus_t); torch.hush = move_toward(torch.hush, 1.0 if left_id == "torch" and enabled and not s.hiding else 0.0, dt * 3.0); torch.update(dt, t)
	glow.light_energy = lerpf(glow.light_energy, 0.05 + 0.30 * torch.heat, 1.0 - exp(-dt * 6.0))
	left.position = Hands.HOME + Vector3(-sway.x * 0.25, -0.5 * hide - 0.10 * focus_t + sin(t * 1.2 + 1.0) * 0.002 + absf(sin(bob * 0.5)) * 0.008 * minf(speed, 1.0), 0.0)
	var id: String = s.held if s.held != null else ""
	if id != left_id: _take(id)
	var violet: bool = id == "torch" and enabled
	if swing > 0.0: # something was used without saying where
		if both.kind == "": both.use("press", from + ad * cross, -ad)
		swing = 0.0
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and both.kind in ["press", "flat", "thumb"] and seen.get("near", false): both.stay = true; both.target = seen.point; both.normal = seen.normal
	both.update(dt, t, speed)
	ink.update(g, dt, cam, violet, ad)
	var vm: StandardMaterial3D = Mats.get_mat("m_violet"); vm.emission_enabled = true; vm.emission = Color(0.45, 0.15, 1.0); vm.emission_energy_multiplier = 5.0 * ink.strength

const HANDS := 1 << 10 ## your own hands, the torch and what you hold, as you see them yourself. No other camera draws this layer: an arm that begins at the elbow hung in the air beside you on the monitor
const IN_HAND := 1 << 12 ## what you hold is lit by the light that comes back off the walls
func _take(id: String) -> void: left_id = id; both.hold(id, room.item(id) if id != "" else null)

func _push_chair() -> void:
	var c: Vector2 = room.k.chair; var d := c - Vector2(position.x, position.z); var l := d.length()
	if l < 0.46 and l > 0.001 and not g.state.small:
		room.k.chair = c + d / l * (0.46 - l) * 0.6; room.chair_vel = d / l * maxf(0.3, Vector2(velocity.x, velocity.z).length()); position -= Vector3(d.x, 0, d.y) / l * (0.46 - l) * 0.4; room.k.seat = room.k.get("seat", 0.0) + 0.01

# ------------------------------------------------------------------ pointing
## The smallest thing under the pointer that is not behind something solid: {id, arg, node, point, area} or empty.
func pick() -> Dictionary:
	var from := cam.global_position; var dir := aim_dir(); var reach := (0.5 if g.state.small else REACH) + (4.0 if false else 0.0)
	var space := get_world_3d().direct_space_state
	var qb := PhysicsRayQueryParameters3D.create(from, from + dir * 8.0, Room.L_WORLD); var solid := space.intersect_ray(qb); var wall: float = from.distance_to(solid.position) + 0.14 if solid else 99.0
	var skip: Array[RID] = []; var best := {}; var size := 1e9; var first := -1.0
	for i in 8:
		var q := PhysicsRayQueryParameters3D.create(from, from + dir * 8.0, Room.L_SPOT, skip); q.collide_with_areas = true; q.collide_with_bodies = false; q.hit_from_inside = true
		var h := space.intersect_ray(q)
		if h.is_empty(): break
		var d: float = from.distance_to(h.position)
		if d > wall or (first >= 0.0 and d > first + 0.30): break
		var a: Area3D = h.collider; skip.append(a.get_rid())
		if a.has_meta("under") and from.y > a.global_position.y: continue # stuck to the under side of something
		var bx: Vector3 = a.get_child(0).shape.size; var vol := bx.x * bx.y * bx.z
		if first < 0.0: first = d
		if vol < size: size = vol; best = {id = a.get_meta("spot"), arg = a.get_meta("arg") if a.has_meta("arg") else null, node = a.get_meta("node"), point = h.position, normal = h.normal, dist = d}
	seen = best
	if best.is_empty(): return best
	if focus_id in UNIT and best.id in UNIT: # the view belongs to all of them; the left half of a knob turns it back
		focus_id = best.id
		if best.id in ["mu_a", "mu_b", "mu_c"]: best.arg = 1 if best.point.x > room.n[best.id].global_position.x - 0.002 else -1
	best.near = best.dist < reach or focus_id != ""
	return best
