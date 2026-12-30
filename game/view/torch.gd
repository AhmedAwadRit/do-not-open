class_name Torch
extends Node3D
## The flashlight: a lens-patterned spot with soft shadows, a wide weak spill, a beam in the dust, and light that comes back off what it hits.

const REACH := 9.0
var on := true
var heat := 1.0 ## 0 cold filament, 1 full
var battery := 1.0
var flick := 0.0
var hot: SpotLight3D
var spill: SpotLight3D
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
var lean := 0.0 ## 1 when you have put your face to something

static func cookie(size := 256) -> ImageTexture:
	# what a cheap reflector really throws: a hot middle, rings, a dead spot off centre, a ragged edge
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	var ns := FastNoiseLite.new(); ns.frequency = 0.02; ns.seed = 4
	for y in size:
		for x in size:
			var p := Vector2(x + 0.5, y + 0.5) / size * 2.0 - Vector2.ONE
			var r := p.length()
			var a := p.angle()
			var v := 0.40 * pow(maxf(0.0, 1.0 - r / 0.98), 0.55) + 0.95 * exp(-pow(r / 0.24, 2.0)) + 0.16 * exp(-pow((r - 0.40) / 0.035, 2.0)) + 0.10 * exp(-pow((r - 0.62) / 0.05, 2.0)) + 0.12 * exp(-pow((r - 0.86) / 0.04, 2.0))
			v *= 1.0 + 0.10 * ns.get_noise_2d(x * 1.6, y * 1.6) + 0.05 * sin(a * 9.0 + r * 5.0)
			v *= 1.0 - 0.30 * exp(-(p - Vector2(0.10, -0.07)).length_squared() / 0.0030)
			v *= smoothstep(1.0, 0.90, r + 0.012 * sin(a * 5.0) + 0.008 * sin(a * 13.0))
			var c := Color(1.0, 0.95, 0.85).lerp(Color(0.92, 0.97, 1.0), clampf(1.0 - r * 1.5, 0, 1)).lerp(Color(1.0, 0.80, 0.55), clampf((r - 0.78) * 4.0, 0, 1))
			v = clampf(v, 0, 1)
			img.set_pixel(x, y, Color(c.r * v, c.g * v, c.b * v))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func build(model: Node3D) -> void:
	body = model # modelled lying along +z, held pointing along -z
	body.rotation.y = PI
	add_child(body)
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hot = SpotLight3D.new()
	hot.light_projector = cookie()
	hot.spot_range = REACH; hot.spot_angle = 27.0; hot.spot_angle_attenuation = 0.35; hot.spot_attenuation = 1.15
	hot.light_color = Color(1.0, 0.93, 0.80); hot.light_size = 0.022; hot.shadow_enabled = true; hot.shadow_bias = 0.02; hot.shadow_normal_bias = 0.6; hot.shadow_blur = 1.0
	hot.light_volumetric_fog_energy = 1.1; hot.light_specular = 0.7
	hot.position = Vector3(0, 0, -0.10)
	add_child(hot)
	spill = SpotLight3D.new()
	spill.spot_range = 5.5; spill.spot_angle = 58.0; spill.spot_angle_attenuation = 1.6; spill.spot_attenuation = 1.2; spill.light_color = Color(1.0, 0.88, 0.72); spill.light_specular = 0.1; spill.light_volumetric_fog_energy = 0.0
	spill.position = hot.position
	add_child(spill)
	bounce = OmniLight3D.new()
	bounce.omni_range = 3.6; bounce.omni_attenuation = 1.0; bounce.light_specular = 0.0; bounce.light_volumetric_fog_energy = 0.2; bounce.light_size = 0.3
	bounce.top_level = true
	add_child(bounce)
	filament = Mats.get_mat("m_filament"); lens = Mats.get_mat("m_lens")
	filament.emission_enabled = true; filament.emission = Color(1.0, 0.86, 0.6)
	lens.emission_enabled = true; lens.emission = Color(1.0, 0.9, 0.72)

func set_quality(q: int) -> void:
	hot.light_size = [0.0, 0.018, 0.022, 0.026][q]
	bounce.visible = q > 0

func update(dt: float, t: float) -> void:
	# a filament warms faster than it cools, and glows orange on the way down
	var target := 1.0 if on else 0.0
	heat = move_toward(heat, target, dt * (9.0 if on else 5.0)) if not on else heat + (1.0 - heat) * (1.0 - exp(-dt * 16.0))
	flick = maxf(0.0, flick - dt)
	var f := 1.0
	if flick > 0.0:
		f = 0.12 if fmod(t * 13.7, 1.0) < 0.45 + 0.3 * sin(t * 31.0) else 0.9
	var e := pow(heat, 2.4) * f * (1.0 + 0.012 * sin(t * 47.0) + 0.02 * sin(t * 3.1)) * battery
	hot.light_energy = 9.0 * plain * e * near * lerpf(1.0, 0.20, lean) # your eyes close down when the light comes straight back at you
	hot.light_specular = lerpf(0.7, 0.12, lean); spill.light_energy = 0.55 * e * lerpf(1.0, 0.4, lean)
	hot.visible = e > 0.004; spill.visible = hot.visible
	hot.light_color = Color(1.0, 0.93, 0.80).lerp(Color(1.0, 0.52, 0.2), clampf(1.0 - heat, 0, 1) * 0.8)
	filament.emission_energy_multiplier = 7.0 * e; lens.emission_energy_multiplier = 0.9 * e
	_bounce(dt, e)

func _bounce(dt: float, e: float) -> void:
	if not hot.visible or not bounce.visible:
		bounce.light_energy = 0.0
		return
	var from := hot.global_position
	var dir := -hot.global_basis.z
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * REACH, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var want := 0.0; var nw := 1.0
	if hit:
		var d: float = from.distance_to(hit.position); nw = clampf(pow(d / 1.7, 1.5), 0.10, 1.0)
		bounce_to = hit.position + hit.normal * 0.35
		want = 0.62 / (1.0 + d * d * 0.18)
		bounce.light_color = hit.collider.get_meta("tint", Color(0.72, 0.78, 0.92))
	near += (nw - near) * (1.0 - exp(-dt * 9.0)); bounce_e += (want - bounce_e) * (1.0 - exp(-dt * 10.0))
	bounce.global_position = bounce.global_position.lerp(bounce_to, 1.0 - exp(-dt * 14.0))
	bounce.light_energy = bounce_e * e
