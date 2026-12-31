class_name Title
extends Node3D
## Before the shift. You are standing in the dark, facing the one thing you were told not to face, and a control box is hanging in front of you.

const HANG := Vector3(-0.165, 2.25, 0.80)
const EYE := Vector3(0.12, 1.27, -0.20)
const YAW := 0.265
const PITCH := 0.005
const FOV := 47.0
const SIGNS := ["PLEASE\nOPEN", "OPEN", "DO OPEN", "WHO IS\nTHERE", "NOT YOU\nAGAIN", "BEHIND\nYOU"]
var main: Node
var room: Room
var you: Player
var pend: Node3D
var parts := {}
var homes := {}
var ang := Vector2(0.04, 0.0)
var vel := Vector2(0.0, 0.25)
var hover := ""
var down := {}
var cover := 0.0
var idle := 0.0
var T := 0.0
var next_knock := 9.0
var away := 0.0
var swapped := false
var plate: Node3D
var words: Label3D
var shade: Node3D ## only its shadow is ever there
var shade_k := 0.0
var lamp: OmniLight3D
var solid: StaticBody3D
var count: Label3D
var leaving := 0.0
var last_aim := Vector2.ZERO
var lit := 0.0
var sign_n := 0

func build(m: Node) -> void:
	main = m; room = m.room; you = m.you; visible = false
	pend = load("res://assets/models/pendant.glb").instantiate(); Mats.dress(pend); add_child(pend); pend.position = HANG
	for c in pend.get_children(): if c is Node3D: c.position = Vector3.ZERO
	for c in pend.find_children("*", "Node3D", true, false): parts[String(c.name)] = c; homes[String(c.name)] = c.transform
	var o := MeshInstance3D.new(); var q := BoxMesh.new(); var sg: MeshInstance3D = room.n.sign; var bb := sg.get_aabb(); q.size = Vector3(bb.size.x * 0.93, bb.size.y * 0.90, 0.004); o.mesh = q; o.material_override = Chamber.tile("plaster", Color(0.82, 0.80, 0.72), 0.4, 2.0); plate = o; room.n.sign.add_child(o); o.position = bb.get_center() + Vector3(0, 0, bb.size.z / 2 + 0.003)
	words = Label3D.new(); words.font = load("res://assets/fonts/archivo.ttf"); words.font_size = 160; words.outline_size = 0; words.shaded = true; words.modulate = Color(0.45, 0.03, 0.03); words.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; words.line_spacing = -45; o.add_child(words); words.position.z = 0.004; words.set_meta("w", bb.size.x * 0.84); words.set_meta("h", bb.size.y * 0.74); plate.visible = false
	shade = load("res://assets/models/figure.glb").instantiate(); add_child(shade); for c in shade.get_children(): if c is Node3D: c.position = Vector3.ZERO; c.visible = not String(c.name).contains("lean")
	for mi: MeshInstance3D in shade.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var sb := StaticBody3D.new(); sb.collision_layer = 0; sb.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(0.318, 0.45, 0.125); cs.shape = bx; sb.add_child(cs); sb.position = Vector3(0, -1.145, 0.0); sb.set_meta("tint", Color(0.8, 0.6, 0.3)); pend.add_child(sb); solid = sb
	lamp = OmniLight3D.new(); lamp.light_color = Color(1.0, 0.18, 0.10); lamp.omni_range = 0.9; lamp.light_energy = 0.0; add_child(lamp)

var still := -1.0 ## tests: hold everything in place, with the cage this far open
func enter() -> void:
	visible = true; solid.collision_layer = Room.L_WORLD; T = 0.0; idle = 0.0; leaving = 0.0; cover = 0.0; hover = ""; down = {}; away = 0.0; next_knock = 9.0; ang = Vector2(0.05, 0.03); vel = Vector2.ZERO; shade.visible = false; plate.visible = false; you.free = true; you.focus_id = ""; you.focus_t = 0.0; you.cam.fov = FOV; _camera(1.0)
func leave() -> void: visible = false; solid.collision_layer = 0; plate.visible = false; shade.visible = false; lamp.light_energy = 0.0
func _camera(_dt: float) -> void:
	var a: Vector2 = main.aim - Vector2(0.5, 0.5) if still < 0.0 else Vector2.ZERO; var t: float = main.t if still < 0.0 else 0.0; var at := EYE + Vector3(-a.x * 0.10, -a.y * 0.05 + sin(t * 1.1) * 0.003, 0); you.cam.global_transform = Transform3D(Basis(Vector3.UP, PI + YAW * -1.0 - a.x * 0.16) * Basis(Vector3.RIGHT, PITCH - a.y * 0.09), at)

func update(dt: float, t: float) -> void:
	if not visible: return
	T += dt; _camera(dt); var a: Vector2 = main.aim
	if a.distance_to(last_aim) > 0.002: vel += Vector2(0, (a.x - last_aim.x)) * 0.10 if hover else Vector2.ZERO; idle = 0.0
	else: idle += dt
	last_aim = a
	# a heavy box on two metres of cable
	var g := -7.2; vel.x += (g * sin(ang.x) - vel.x * 0.24) * dt + sin(t * 0.37) * 0.010 * dt; vel.y += (g * sin(ang.y) - vel.y * 0.24) * dt + sin(t * 0.53 + 1.0) * 0.016 * dt; ang += vel * dt; pend.basis = Basis.from_euler(Vector3(ang.x, PI + sin(t * 0.21) * 0.05, ang.y))
	_hover()
	if still >= 0.0: hover = ""; cover = still; ang = Vector2.ZERO; vel = Vector2.ZERO; pend.basis = Basis(Vector3.UP, PI)
	if still < 0.0: cover = move_toward(cover, 1.0 if hover in ["pd_start", "pd_cover"] or leaving > 0.0 else 0.0, dt * 4.5)
	if parts.has("pd_cover"): parts.pd_cover.transform = homes.pd_cover * Transform3D(Basis(Vector3.RIGHT, -1.95 * smoothstep(0.0, 1.0, cover)), Vector3.ZERO)
	for b in ["pd_start", "pd_settings", "pd_reports", "pd_exit"]:
		var want := 1.0 if down.get(b, 0.0) > 0.0 else (0.25 if hover == b else 0.0); down[b] = maxf(0.0, down.get(b, 0.0) - dt * 4.0); room.k["pd" + b] = lerpf(room.k.get("pd" + b, 0.0), want, 1.0 - exp(-dt * 26.0)); if parts.has(b): parts[b].transform = homes[b].translated_local(Vector3(0, 0, -(0.013 if b == "pd_start" else 0.006) * room.k["pd" + b]))
	lit = move_toward(lit, 1.0 if cover > 0.5 else 0.12 + 0.10 * sin(t * 2.0), dt * 5.0)
	if parts.has("pd_lamp"):
		lamp.global_position = parts.pd_lamp.global_position - Vector3(0, 0, 0.03); lamp.light_energy = 0.30 * lit
		var m := parts.pd_lamp as MeshInstance3D
		if m: m.set_surface_override_material(0, Mats.get_mat("m_red"))
	if leaving > 0.0: leaving += dt; return
	if still < 0.0: _dread(dt, t)

func _hover() -> void:
	var from := you.cam.global_position; var dir := you.aim_dir(); hover = ""; var best := 9.0
	for b in ["pd_start", "pd_cover", "pd_settings", "pd_reports", "pd_exit"]:
		var o := parts.get(b) as MeshInstance3D
		if o == null: continue
		var inv := o.global_transform.affine_inverse(); var bb := o.get_aabb().grow(0.006); var hit = bb.intersects_ray(inv * from, inv.basis * dir)
		if hit != null: var d := from.distance_to(o.global_transform * (hit as Vector3)); if d < best: best = d; hover = b
	if hover == "pd_cover": hover = "pd_start"

## Things that happen while nobody is deciding anything.
func _dread(dt: float, t: float) -> void:
	var on_door := you.aim_dir().angle_to(room.n.sign.global_position - you.cam.global_position)
	if on_door < 0.20:
		away = 0.0
	else: away += dt
	# it only turns when the light is somewhere else
	var on_wheel := you.aim_dir().angle_to(room.n.wheel.global_position - you.cam.global_position)
	if on_wheel > 0.34 and T > 5.0:
		room.wheel_spin = lerpf(room.wheel_spin, 0.55, 0.05); if fmod(t, 1.9) < dt: main.snd.one("creak", -26, 0.6, Vector3(0, 1.0, 1.9))
	elif absf(room.wheel_spin) > 0.05: room.wheel_spin = 0.0
	if away > 5.5 and not swapped: swapped = true; sign_n += 1; var w: String = SIGNS[sign_n % SIGNS.size()]; words.text = w; words.pixel_size = 0.001; var sz := words.get_aabb().size; words.pixel_size = 0.001 * minf(words.get_meta("w") / maxf(0.001, sz.x), words.get_meta("h") / maxf(0.001, sz.y)); plate.visible = true
	elif swapped and away == 0.0 and T > 0.0:
		k_seen += dt; if k_seen > 1.6: swapped = false; k_seen = 0.0; plate.visible = false; you.torch.flick = 0.35; main.snd.one("flash", -14)
	next_knock -= dt
	if next_knock <= 0.0: next_knock = randf_range(17.0, 34.0); main.knocks([3] if randf() < 0.7 else [2, 1]); vel += Vector2(-0.10, randf_range(-0.05, 0.05))
	# stand still for long enough and somebody tall comes and stands behind you
	var want := 1.0 if idle > 14.0 else 0.0
	if want > shade_k: shade_k = minf(1.0, shade_k + dt * 0.055)
	elif shade_k > 0.0 and want == 0.0:
		if shade_k > 0.15: room.flicker = 0.30; main.snd.one("stinger", -16, 0.7)
		shade_k = 0.0
	shade.visible = shade_k > 0.02; shade.position = Vector3(0.30 - 0.22 * shade_k, -1.5 + 1.5 * smoothstep(0.0, 0.5, shade_k), -1.05 + 0.75 * shade_k); shade.rotation.y = 0.05 * sin(t * 0.7)
var k_seen := 0.0

func press() -> bool:
	if leaving > 0.0 or hover == "": return false
	down[hover] = 1.0; vel += Vector2(0.10, 0.0); main.snd.one("click", 0, 0.8)
	match hover:
		"pd_start":
			if cover < 0.5: return true
			leaving = 0.001; vel += Vector2(0.45, 0.1); main.snd.one("breaker", 2); main.start_shift()
		"pd_settings": main.show_settings()
		"pd_reports": main.show_reports()
		"pd_exit": main.leave_for_good()
	return true
