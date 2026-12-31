class_name Torch
extends Node3D
## The flashlight: one lamp with the pattern of a dented reflector (art/beam.py), soft shadows, a beam in the dust, and light that comes back off what it hits.

const REACH := 9.0
var on := true
var heat := 1.0 ## 0 cold filament, 1 full
var battery := 1.0
var flick := 0.0
var hot: SpotLight3D
var bounce: OmniLight3D
var body: Node3D
var filament: StandardMaterial3D
var lens: StandardMaterial3D
var violet := false
var room_dim := 1.0
var bounce_to := Vector3.ZERO
var bounce_e := 0.0
var near := 1.0
var plain := 0.42 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 1.0 ## the old renderer has no lens pattern to spread the light
var lit_room := false ## the room itself passes light on, so nothing has to be faked
var hush := 0.0 ## 1 while the violet lamp is up: you turn this one down to see by the other
var lean := 0.0 ## 1 when you have put your face to something

func build(model: Node3D) -> void:
	body = model # modelled lying along +z, held pointing along -z
	body.rotation.y = PI
	add_child(body)
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hot = SpotLight3D.new()
	hot.light_projector = load("res://assets/tex/beam.png")
	hot.spot_range = REACH; hot.spot_angle = 41.0; hot.spot_angle_attenuation = 0.12; hot.spot_attenuation = 1.45
	hot.light_color = Color(1.0, 0.95, 0.86); hot.light_size = 0.02; hot.shadow_enabled = true; hot.shadow_bias = 0.015 if plain == 1.0 else 0.06; hot.shadow_normal_bias = 0.5 if plain == 1.0 else 2.5; hot.shadow_blur = 1.0
	hot.light_volumetric_fog_energy = 0.9; hot.light_specular = 0.22; hot.light_indirect_energy = 1.0
	hot.position = Vector3(0, 0, -0.10)
	add_child(hot)
	bounce = OmniLight3D.new()
	bounce.omni_range = 3.6; bounce.omni_attenuation = 1.0; bounce.light_specular = 0.0; bounce.light_volumetric_fog_energy = 0.2; bounce.light_size = 0.3
	bounce.top_level = true
	add_child(bounce)
	filament = Mats.get_mat("m_filament"); lens = Mats.get_mat("m_lens")
	filament.emission_enabled = true; filament.emission = Color(1.0, 0.86, 0.6)
	lens.emission_enabled = true; lens.emission = Color(1.0, 0.9, 0.72)

func set_quality(q: int) -> void:
	hot.light_size = [0.0, 0.014, 0.018, 0.022][q]
	bounce.visible = q > 0 and not lit_room

func update(dt: float, t: float) -> void:
	# a filament warms faster than it cools, and glows orange on the way down
	var target := 1.0 if on else 0.0
	heat = move_toward(heat, target, dt * (9.0 if on else 5.0)) if not on else heat + (1.0 - heat) * (1.0 - exp(-dt * 16.0))
	flick = maxf(0.0, flick - dt)
	var f := 1.0
	if flick > 0.0:
		f = 0.12 if fmod(t * 13.7, 1.0) < 0.45 + 0.3 * sin(t * 31.0) else 0.9
	var e := pow(heat, 2.4) * f * (1.0 + 0.012 * sin(t * 47.0) + 0.02 * sin(t * 3.1)) * battery
	hot.light_energy = 11.0 * plain * e * near * lerpf(1.0, 0.22, lean) * lerpf(1.0, 0.13, hush) # your eyes close down when the light comes straight back at you
	hot.light_specular = lerpf(0.22, 0.06, lean)
	hot.visible = e > 0.004
	hot.light_color = Color(1.0, 0.95, 0.86).lerp(Color(1.0, 0.52, 0.2), clampf(1.0 - heat, 0, 1) * 0.8)
	filament.emission_energy_multiplier = 7.0 * e; lens.emission_energy_multiplier = 0.9 * e
	_bounce(dt, e)

func _bounce(dt: float, e: float) -> void:
	if not hot.visible:
		bounce.light_energy = 0.0
		return
	var from := hot.global_position
	var dir := -hot.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * REACH, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var want := 0.0; var nw := 1.0
	if hit:
		var d: float = from.distance_to(hit.position); nw = clampf(pow(d / 2.4, 1.5), 0.05, 1.0)
		bounce_to = hit.position + hit.normal * 0.35
		want = 0.62 / (1.0 + d * d * 0.18)
		bounce.light_color = hit.collider.get_meta("tint", Color(0.72, 0.78, 0.92))
	near += (nw - near) * (1.0 - exp(-dt * 9.0)); bounce_e += (want - bounce_e) * (1.0 - exp(-dt * 10.0))
	bounce.global_position = bounce.global_position.lerp(bounce_to, 1.0 - exp(-dt * 14.0))
	bounce.light_energy = bounce_e * e if bounce.visible else 0.0
