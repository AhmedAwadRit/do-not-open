class_name Room
extends Node3D
## The guard room: every model, what can be touched, what moves, what glows. Reads the rules' state each frame and catches up with it.

const PARTS := ["shell", "papers", "console", "monitor", "door", "south", "bulb", "north", "cabinet", "vending", "east", "west", "bits", "plantleaf", "cat", "fish"]
const L_WORLD := 1
const L_SPOT := 2
const V_NORMAL := 1 ## visual layers
const V_BODY := 2 ## you, as the cameras and the mirror see you
const V_FIGURE := 4 ## only on the monitor

var g: GameRules
var n := {} ## node name -> Node3D
var k := {} ## smoothed values
var items := {} ## item id -> prototype
var shelf: Array[Node] = [] ## models that are only ever copied; nothing else frees them
var placed := {} ## hotspot id -> Node3D for things lying about
var labels := {}
var spot_areas := {} ## id -> Array of Area3D
var t := 0.0

var light_monitor: AreaLight3D
var light_bulb: OmniLight3D
var light_beacon: OmniLight3D
var light_fx: Array[OmniLight3D] = []
var light_chamber: SpotLight3D
var light_lift: OmniLight3D
var light_term: OmniLight3D
var light_vend: OmniLight3D
var vending := Vending.new()
var env: Environment

var cctv: SubViewport
var cctv_cam: Camera3D
var mon: SubViewport
var mon_label: Label
var mon_label2: Label
var mon_pic: TextureRect
var mon_big: Label
var tube ## the programs of the big monitor (view/tube.gd)
var screen_mat: ShaderMaterial
var body: Person ## your own body, seen only by cameras
var figure: Person
var cctv_wait := 0.0
var cctv_every := 0.07

var door_angle := 0.0
var door_shake := 0.0
var wheel_spin := 0.0
var bolts := 0.0 ## the three bolts of the door: 0 in the frame, 1 drawn. The leaf never moves before they are.
var bolt_sec := 1.0
var bolt_wait := 0.0
var tug := 0.0 ## somebody hangs on the locked wheel
var lift_force := -1.0
var lift_text := ""
var dim := 1.0
var flicker := 0.0
var face_for := 0.0
var alarm_force := false
var count_text := ""
var snow := 0.0
var goldrise := 0.0
var letter_drop := -1.0
var visitor: Person
var relief: Node3D
var chair_vel := Vector2.ZERO
var fish_t := 0.0
var red_down := false
var flap_open := 0.0
var letter_open := 0.0
var water_node: MeshInstance3D
var foam_bits: Array[Node3D] = []
var led_done := -1
var lights_unit: Array[OmniLight3D] = []
var reading := false ## somebody leans in to the unit under the monitor (player.gd)
var broken: Array[Node] = [] ## what is left of the boards on the window
var boards_hit := 0
var mir_vp: SubViewport
var mir_cam: Camera3D
var mir_mid := Vector3.ZERO
var mir_size := Vector2.ONE
var mir_new := true ## not drawn yet at this size
var mir_at := 0
var mir_from := Vector3.INF
var col_lit := [0.0, 0.0, 0.0, 0.0]
var puffs := []
var desk := Desk.new() ## the covers and everything on the console that is not one straight line
var finds := preload("res://view/finds.gd").new() ## what there is to find besides: cards, calendar, binders, parcel, loose paper
var quiet := preload("res://view/quiet_view.gd").new() ## the small wrong things of core/quiet.gd
var pressed := {} ## node name -> how far a button is still down

func build(rules: GameRules) -> void:
	g = rules
	Mats.cache.merge({m_unitlamp = Mats.flat(Color(0.95, 0.88, 0.72), 0.5, 0.0, 1.0, Color(1.0, 0.80, 0.50)), m_liftglow = Mats.flat(Color(0.93, 0.89, 0.78), 0.6, 0.0, 1.0, Color(1.0, 0.86, 0.62))}, true); Vending.paint(); Fur.paint() # their surfaces must be there before the models are dressed
	for p: String in PARTS:
		if not ResourceLoader.exists("res://assets/models/%s.glb" % p): continue
		var s: Node3D = load("res://assets/models/%s.glb" % p).instantiate()
		s.name = "A_" + p
		add_child(s)
		_index(s)
		Mats.dress(s)
	for asset in ["items", "tools", "cards"]:
		var s: Node3D = load("res://assets/models/%s.glb" % asset).instantiate(); shelf.append(s)
		Mats.dress(s)
		for c in s.get_children():
			if String(c.name).begins_with("i_"):
				items[String(c.name).substr(2)] = c
	_solid()
	_lights()
	_screen()
	_labels()
	_place()
	_spots()
	desk.build(self)
	_mirror()
	finds.build(self); quiet.build(self); g.fx.connect(_effect)
	vending.build(self); Fur.grow(n.cat); n.cat.transform = Transform3D(Basis(Vector3.UP, 0.35), Vector3(0.80, 0, 0.30)) # she sits down beside the rug and watches the door
	k.chair = Vector2(0.12, -0.55)
	n.fish.position = n.tank.position + Vector3(0, 0.15, 0)

func _index(s: Node) -> void:
	for c in s.find_children("*", "Node3D", true, false):
		if not n.has(String(c.name)):
			n[String(c.name)] = c
			c.set_meta("home", c.transform)

func home(id: String) -> Transform3D: return n[id].get_meta("home")

# ------------------------------------------------------------------ things you cannot walk or shine through
func _solid() -> void:
	var W := [ # centre, size, colour of the light it gives back
		[Vector3(0, -0.05, 0), Vector3(4.6, 0.1, 4.2), Color(0.42, 0.50, 0.55)], [Vector3(0, 2.65, 0), Vector3(4.6, 0.1, 4.2), Color(0.45, 0.48, 0.56)],
		[Vector3(0, 1.3, -2.05), Vector3(4.6, 2.6, 0.1), Color(0.72, 0.78, 0.95)], [Vector3(2.25, 1.3, 0), Vector3(0.1, 2.6, 4.2), Color(0.72, 0.78, 0.95)],
		[Vector3(-1.4, 1.3, 2.05), Vector3(1.6, 2.6, 0.1), Color(0.72, 0.78, 0.95)], [Vector3(1.4, 1.3, 2.05), Vector3(1.6, 2.6, 0.1), Color(0.72, 0.78, 0.95)], [Vector3(0, 2.35, 2.05), Vector3(1.2, 0.5, 0.1), Color(0.4, 0.6, 0.6)],
		[Vector3(-2.25, 1.3, -0.86), Vector3(0.1, 2.6, 2.28), Color(0.72, 0.78, 0.95)], [Vector3(-2.25, 1.3, 1.66), Vector3(0.1, 2.6, 0.68), Color(0.72, 0.78, 0.95)],
		[Vector3(-0.05, 0.75, -1.52), Vector3(2.2, 0.10, 0.90), Color(0.55, 0.65, 0.95)], [Vector3(-0.05, 1.45, -1.91), Vector3(1.36, 1.0, 0.18), Color(0.4, 0.8, 0.55)],
		[Vector3(1.68, 0.39, -1.71), Vector3(0.98, 0.78, 0.55), Color(0.75, 0.68, 0.58)], [Vector3(-1.69, 0.98, -1.80), Vector3(0.94, 1.96, 0.36), Color(0.6, 0.6, 0.65)],
		[Vector3(1.90, 0.93, 0.60), Vector3(0.6, 1.86, 0.86), Color(0.45, 0.52, 0.80)], [Vector3(-1.95, 0.93, 1.72), Vector3(0.42, 1.86, 0.42), Color(0.55, 0.65, 0.95)],
		# under the desk: two pedestals, and between them room for your knees as far as the cables
		[Vector3(-0.825, 0.35, -1.52), Vector3(0.65, 0.70, 0.90), Color(0.55, 0.65, 0.95)], [Vector3(0.705, 0.35, -1.52), Vector3(0.69, 0.70, 0.90), Color(0.55, 0.65, 0.95)], [Vector3(-0.07, 0.35, -1.67), Vector3(0.86, 0.70, 0.60), Color(0.55, 0.65, 0.95)]]
	for w in W:
		_box(self, w[0], w[1], L_WORLD).set_meta("tint", w[2])
	var b := StaticBody3D.new(); b.collision_layer = L_WORLD; b.collision_mask = 0; b.set_meta("tint", Color(0.40, 0.62, 0.62)); n.door_leaf.add_child(b)
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.06, 2.02, 0.09); cs.shape = bx; cs.position = Vector3(0.53, 1.03, 0); b.add_child(cs)

func _box(parent: Node3D, at: Vector3, size: Vector3, layer: int) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = layer; b.collision_mask = 0
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = size; cs.shape = bx
	b.add_child(cs); parent.add_child(b); b.position = at
	return b

# ------------------------------------------------------------------ light
func _omni(pos: Vector3, col: Color, energy: float, rng: float, shadow := false, size := 0.0) -> OmniLight3D:
	var l := OmniLight3D.new(); l.light_color = col; l.light_energy = energy; l.omni_range = rng; l.shadow_enabled = shadow; l.light_size = size; l.shadow_normal_bias = 0.8; l.shadow_bias = 0.03
	add_child(l); l.position = pos
	return l

func _lights() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.004, 0.005, 0.008)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.22, 0.40, 0.80); env.ambient_light_energy = 0.10
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.15; env.tonemap_white = 6.0
	env.ssao_enabled = true; env.ssao_radius = 0.6; env.ssao_intensity = 2.2; env.ssao_power = 1.6; env.ssao_light_affect = 0.25
	env.glow_enabled = true; env.glow_intensity = 0.5; env.glow_bloom = 0.02; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if false else Environment.GLOW_BLEND_MODE_ADDITIVE
	env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.016; env.volumetric_fog_albedo = Color(0.75, 0.80, 0.90); env.volumetric_fog_length = 7.0; env.volumetric_fog_detail_spread = 1.4; env.volumetric_fog_ambient_inject = 0.0; env.volumetric_fog_anisotropy = 0.45
	env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.02
	light_monitor = AreaLight3D.new(); light_monitor.area_size = Vector2(1.05, 0.66); light_monitor.area_range = 5.5; light_monitor.light_color = Color(0.50, 1.0, 0.74); light_monitor.shadow_enabled = true; light_monitor.shadow_bias = 0.04; light_monitor.shadow_normal_bias = 1.0; light_monitor.light_volumetric_fog_energy = 0.7; light_monitor.light_specular = 0.6
	add_child(light_monitor); light_monitor.position = Vector3(-0.05, 1.52, -1.70); light_monitor.rotation = Vector3(deg_to_rad(-4), PI, 0)
	light_bulb = _omni(Vector3(-0.1, 1.94, 0.12), Color(1.0, 0.72, 0.42), 0.0, 4.2, true, 0.035); light_bulb.omni_attenuation = 1.3; light_bulb.light_volumetric_fog_energy = 0.8
	light_beacon = _omni(Vector3(0, 2.42, 1.80), Color(1.0, 0.09, 0.04), 0.0, 5.0, true, 0.05)
	light_lift = _omni(Vector3(-2.95, 2.0, 0.8), Color(0.88, 0.94, 1.0), 0.0, 3.6, true, 0.1)
	light_term = _omni(Vector3(1.60, 1.02, -1.52), Color(1.0, 0.60, 0.20), 0.10, 1.1)
	for i in 3: var l := _omni(Vector3(-0.19 + 0.14 * i, 1.118, -1.688), Color(1.0, 0.80, 0.52), 0.0, 0.34); l.omni_attenuation = 0.6; l.light_specular = 0.15; lights_unit.append(l) # the strip lamp under the lip of the monitor
	light_vend = _omni(Vector3(1.42, 1.72, 0.60), Color(0.75, 0.84, 1.0), 0.10, 1.3)
	for i in 3:
		light_fx.append(_omni(Vector3.ZERO, Color.WHITE, 0.0, 6.0))
	light_chamber = SpotLight3D.new(); light_chamber.light_energy = 0.0; light_chamber.spot_range = 9.0; light_chamber.spot_angle = 48.0; light_chamber.shadow_enabled = true; light_chamber.light_size = 0.12; light_chamber.light_volumetric_fog_energy = 2.5
	add_child(light_chamber); light_chamber.position = Vector3(0, 1.7, 3.9)

# ------------------------------------------------------------------ light that comes off things
## A lamp that gives no light still draws its shadows. So it goes.
func _rest() -> void:
	for l: Light3D in [light_monitor, light_bulb, light_beacon, light_lift, light_term, light_vend, light_chamber] + light_fx: l.visible = l.light_energy > 0.002
var gi: VoxelGI
var motes: GPUParticles3D
func passes_light() -> bool: return gi != null and gi.visible
## q: how the light travels (bounced light from 2 up), refl: mirrors, fx: dust in the air
## The security camera: a small green picture needs no fine shapes, and a slower one looks like 1987.
func camera_quality(q: int) -> void:
	cctv_every = [0.10, 0.08, 0.05, 0.04][q]; cctv.msaa_3d = Viewport.MSAA_2X if q >= 2 else Viewport.MSAA_DISABLED; cctv.positional_shadow_atlas_size = [1024, 1024, 2048, 2048][q]; cctv.mesh_lod_threshold = [8.0, 6.0, 3.0, 2.0][q]
func quality(q: int, refl: int, fx := -1) -> void:
	fx = q if fx < 0 else fx
	if q >= 2 and gi == null: _voxels()
	if gi: gi.visible = q >= 2
	if motes == null: _motes()
	if mir_vp: var pm: float = [460.0, 700.0, 1000.0, 1400.0][clampi(refl, 0, 3)]; mir_vp.size = Vector2i(int(mir_size.x * pm), int(mir_size.y * pm)); mir_new = true; mir_vp.msaa_3d = Viewport.MSAA_2X if refl >= 2 else Viewport.MSAA_DISABLED
	motes.visible = fx >= 1; motes.amount_ratio = [0.0, 0.4, 0.8, 1.0][fx]
	var haze := env.volumetric_fog_enabled # without it nothing carries the light of the screen into the corners, so the corners get a little of their own
	env.ambient_light_energy = 0.055 if passes_light() else 0.10 if haze else 0.20; env.ambient_light_color = Color(0.22, 0.40, 0.80) if haze else Color(0.30, 0.48, 0.66)
func _voxels() -> void:
	if RenderingServer.get_current_rendering_method() != "forward_plus": return
	gi = VoxelGI.new(); gi.size = Vector3(4.8, 2.9, 4.4); gi.position = Vector3(0, 1.3, 0); gi.subdiv = VoxelGI.SUBDIV_128; add_child(gi)
	var kept := "res://assets/light/room_voxels.res"
	if not ResourceLoader.exists(kept): gi.queue_free(); gi = null; return # made by res://tests/voxels.tscn after the room changes
	gi.data = load(kept); gi.data.bias = 2.5; gi.data.normal_bias = 2.5 # farther from the surface: thin things such as papers took their own light for that of the room and glowed
## Dust in the air. It only shows where light goes through it.
func _motes() -> void:
	motes = GPUParticles3D.new(); motes.amount = 260; motes.lifetime = 22.0; motes.preprocess = 22.0; motes.visibility_aabb = AABB(Vector3(-2.3, 0, -2.1), Vector3(4.6, 2.7, 4.2)); motes.fixed_fps = 30
	var p := ParticleProcessMaterial.new(); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(2.0, 1.2, 1.8); p.gravity = Vector3(0, -0.002, 0); p.direction = Vector3(1, 0.2, 0); p.spread = 180.0; p.initial_velocity_min = 0.004; p.initial_velocity_max = 0.02
	p.turbulence_enabled = true; p.turbulence_noise_strength = 0.03; p.turbulence_noise_scale = 2.0; p.turbulence_noise_speed = Vector3(0.02, 0.01, 0.02); p.scale_min = 0.5; p.scale_max = 1.6; motes.process_material = p
	var m := StandardMaterial3D.new(); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.albedo_color = Color(0.95, 0.95, 0.92, 0.55); m.roughness = 1.0; m.metallic_specular = 0.0; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 0.12; m.distance_fade_max_distance = 0.45; m.backlight_enabled = true; m.backlight = Color(0.8, 0.8, 0.8)
	var gt := GradientTexture2D.new(); gt.width = 32; gt.height = 32; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5); var gr := Gradient.new(); gr.set_color(0, Color.WHITE); gr.set_color(1, Color(1, 1, 1, 0)); gt.gradient = gr; m.albedo_texture = gt
	var q := QuadMesh.new(); q.size = Vector2.ONE * 0.0026; q.material = m; motes.draw_pass_1 = q; motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(motes); motes.position = Vector3(0, 1.3, 0)

# ------------------------------------------------------------------ the monitor
func _screen() -> void:
	cctv = SubViewport.new(); cctv.size = Vector2i(640, 408); cctv.render_target_update_mode = SubViewport.UPDATE_DISABLED; cctv.positional_shadow_atlas_size = 2048; cctv.msaa_3d = Viewport.MSAA_2X
	add_child(cctv)
	cctv_cam = Camera3D.new(); cctv_cam.fov = 74; cctv_cam.near = 0.08; cctv_cam.far = 14; cctv_cam.cull_mask = V_NORMAL | V_BODY | V_FIGURE
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.42; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.9; e.tonemap_white = 5.0
	cctv_cam.environment = e; cctv.add_child(cctv_cam)
	mon = SubViewport.new(); mon.size = Vector2i(640, 408); mon.disable_3d = true; mon.render_target_update_mode = SubViewport.UPDATE_ALWAYS; mon.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	add_child(mon)
	mon_pic = TextureRect.new(); mon_pic.texture = cctv.get_texture(); mon_pic.size = Vector2(640, 408); mon.add_child(mon_pic)
	var f: Font = load("res://assets/fonts/vt323.ttf")
	mon_label = _mon_text(f, 32, Vector2(26, 14)); mon_label2 = _mon_text(f, 32, Vector2(26, 356)); mon_big = _mon_text(f, 64, Vector2(0, 160)); mon_big.size = Vector2(640, 80); mon_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tube = preload("res://view/tube.gd").new(); tube.pic = cctv.get_texture(); mon.add_child(tube)
	screen_mat = ShaderMaterial.new(); screen_mat.shader = load("res://shaders/screen.gdshader"); screen_mat.set_shader_parameter("feed", mon.get_texture())
	Mats.swap(n.screen, "screen", screen_mat)
	body = Person.new(); add_child(body); body.build("guard"); body.layers(V_BODY)
	body_lamp = Node3D.new(); var lamp := item("flashlight"); body_lamp.add_child(lamp); lamp.rotation.y = PI; body.hold(body_lamp); _layer(body_lamp, V_BODY); body_lamp.visible = false
	figure = Person.new(); add_child(figure); figure.build("figure"); figure.layers(V_FIGURE); figure.visible = false

func _mon_text(f: Font, size: int, at: Vector2) -> Label:
	var l := Label.new(); l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", Color(1, 1, 1)); l.add_theme_color_override("font_shadow_color", Color.BLACK); l.position = at; mon.add_child(l)
	return l

var body_lamp: Node3D
var body_thing: Node3D
## What you hold, in the hands of the one the cameras and the mirror see. Your own hands are for your own eyes only.
func _body_holds(s: Dictionary) -> void:
	body_lamp.visible = body.lit > 0.02
	var id := str(s.held) if s.held else ""
	if id: # before the chest, the elbow bent, lower when crouching
		var f := Basis(Vector3.UP, body.facing); body.hand_to("l", body.global_position + f * Vector3(0.15, 0.72 if body.low else 0.98 if s.sitting else 1.14, 0.36))
	if id == k.get("body_held", ""): return
	k.body_held = id
	if body_thing: body_thing.get_parent().queue_free(); body_thing = null
	if id:
		var o := item(id); body_thing = Node3D.new(); body_thing.add_child(o); var b := Hands.box(o); var y := (b[2] as Vector3).length()
		if y > 0.8 * maxf((b[1] as Vector3).length(), (b[3] as Vector3).length()): o.rotation.x = -PI / 2; o.position = -(o.basis * (b[0] as Vector3)) # what stands on a table stands in the hand
		body.hold(body_thing, "l"); _layer(body_thing, V_BODY)
	body.pose("offer_l" if id else "")
	if id == "": body.hand_to("l", Vector3.INF)
func _layer(o: Node, layer: int) -> void:
	for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
		mi.layers = layer
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ------------------------------------------------------------------ little displays
func _text3d(parent: Node3D, at: Vector3, basis: Basis, height: float, col: Color, energy := 1.6) -> Label3D:
	var l := Label3D.new(); l.font = load("res://assets/fonts/vt323.ttf"); l.font_size = 32; l.pixel_size = height / 32.0; l.modulate = Color(col.r * energy, col.g * energy, col.b * energy); l.outline_size = 0; l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; l.shaded = false; l.double_sided = false; l.render_priority = 1
	parent.add_child(l); l.position = at; l.basis = basis
	return l

func _labels() -> void:
	# the faces lie in Blender's xz plane looking along -y, which is +z here: exactly how Label3D sits
	var up := Basis(Vector3.RIGHT, -PI / 2)
	labels.code = _text3d(n.disp_code, Vector3(0, 0.002, 0), up, 0.072, Color(0.35, 1.0, 0.5))
	labels.count = _text3d(n.disp_count, Vector3(0, 0.002, 0), up, 0.062, Color(1.0, 0.16, 0.08), 2.0)
	labels.year = _text3d(n.disp_year, Vector3(0, 0.002, 0), up, 0.105, Color(0.35, 1.0, 0.5))
	labels.lift = _text3d(n.disp_lift, Vector3(0, 0, 0.002), Basis(), 0.085, Color(1.0, 0.45, 0.12))
	labels.lift_in = _text3d(n.disp_lift_in, Vector3(0, 0, 0.002), Basis(), 0.062, Color(1.0, 0.45, 0.12)) # the same number for whoever stands in the car
	labels.term = _text3d(n.terminal, Vector3(-0.105, 0.072, 0.012), Basis(), 0.0165, Color(1.0, 0.66, 0.22))
	labels.term.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; labels.term.vertical_alignment = VERTICAL_ALIGNMENT_TOP; labels.term.width = 0.21 / labels.term.pixel_size; labels.term.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; labels.term.line_spacing = -6
	for i in 3:
		labels["lk%d" % i] = _text3d(n["disp_lk_%d" % i], Vector3(0, 0, 0.001), Basis(), 0.034, Color(0.92, 0.90, 0.82), 1.0)
		labels["lk%d" % i].shaded = true

# ------------------------------------------------------------------ things lying about
func item(id: String) -> Node3D:
	var map := {resign = "form", resign_signed = "form", handbookc = "handbook", torch = "violet", torch_dead = "violet", mug_tea = "mug", mug_water = "mug", mug_fish = "mug", kpmanual = "leaflet", doodle = "envelope", p_ext = "extinguisher", card_signed = "card", cat = ""}
	var o := Node3D.new()
	var src: String = map.get(id, id)
	if id == "cat":
		var c: Node3D = n.cat.duplicate(); c.transform = Transform3D(); c.visible = true; o.add_child(c)
		return o
	if items.has(src):
		var c: Node3D = items[src].duplicate(); c.transform = Transform3D(); o.add_child(c)
	if src == "violet" or src == "flashlight":
		var c: Node3D = items[src + "_lens"].duplicate(); c.transform = Transform3D(); o.add_child(c)
	if id in ["mug_tea", "mug_water", "mug_fish"]:
		var c: Node3D = items.mug_liquid.duplicate(); c.transform = Transform3D(); o.add_child(c)
		if id != "mug_tea": Mats.swap(c, "m_liquid", Mats.get_mat("water"))
		if id == "mug_fish":
			var fi: Node3D = n.fish.duplicate(); fi.transform = Transform3D(Basis(Vector3.RIGHT, 1.2), Vector3(0, 0.082, 0)); o.add_child(fi)
	return o

func _put(spot: String, id: String, at: String, xf := Transform3D()) -> void:
	var o := item(id); o.name = "P_" + spot
	var into: Node3D = n[at] if at != "" else self
	into.add_child(o)
	o.transform = xf
	placed[spot] = o; n[spot + "@"] = o

func _place() -> void:
	var lie := func(yaw: float, up := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, yaw), Vector3(0, up, 0))
	_put("p_mug", "mug", "at_p_mug", lie.call(0.6)); _put("p_pen", "pen", "at_p_pen"); _put("p_resign", "resign", "at_p_resign", lie.call(0.1)); _put("p_fishfood", "fishfood", "at_p_fishfood", Transform3D(Basis(Vector3.BACK, PI / 2) * Basis(Vector3.RIGHT, 0.2), Vector3(0.03, 0.03, 0)))
	_put("kpmanual", "kpmanual", "at_kpmanual", lie.call(-0.25)); _put("p_tape", "tape", "at_p_tape", lie.call(0.2)); _put("doodle", "doodle", "at_doodle", lie.call(-0.12)); _put("p_duck", "duck", "at_p_duck", lie.call(0.3)); _put("p_matkey", "matkey", "at_p_matkey", lie.call(2.4))
	_put("p_torch", "torch", "at_p_torch", lie.call(-2.2, 0.03)); _put("fireaxe", "axe", "at_fireaxe", Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO)); _put("p_ext", "p_ext", "at_p_ext", Transform3D(Basis(), Vector3(0, -0.0125, 0.0)))
	_put("p_redcard", "redcard", "at_p_redcard", Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.0, 0, -0.072))); _put("p_signhalf", "signhalf", "at_p_signhalf", Transform3D(Basis(Vector3.BACK, 0.1) * Basis(Vector3.RIGHT, -0.15), Vector3(0, 0.005, -0.02)).scaled_local(Vector3.ONE * 0.72)); _put("p_pizza", "pizza", "at_lift", Transform3D(Basis(), Vector3(0, 0, 0.42)) * lie.call(0.4))
	_put("p_pc_cal", "pc_cal", "", Transform3D(Basis(Vector3.UP, 0.05) * Basis(Vector3.BACK, PI), Vector3(0.15, 0.7050, -1.145))); _put("p_pc_power", "pc_power", "", Transform3D(Basis(Vector3.BACK, 0.04) * Basis(Vector3.UP, PI / 2) * Basis(Vector3.RIGHT, PI / 2), Vector3(-2.155, 1.735, -0.70))); _put("p_pc_archive", "pc_archive", "at_p_redcard", Transform3D(Basis(Vector3.UP, 0.08) * Basis(Vector3.RIGHT, PI / 2 - 0.25), Vector3(0.105, 0.0235, -0.168))); _put("p_pc_net", "pc_net", "", Transform3D(Basis(Vector3.UP, 0.9), Vector3(-2.2 - 0.165, 0.1500, -0.43)))
	var strips: Node3D = items.pc_tape.duplicate(); strips.transform = Transform3D(); placed.p_pc_cal.add_child(strips) # across both ends
	# the handbook lives in the paper rest at the right end of the desk
	var hb := item("handbookc"); add_child(hb); hb.transform = desk_at(0.925, -0.185, -0.014); placed.handbook = hb; n["handbook@"] = hb
	var gb := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.030; cy.bottom_radius = 0.033; cy.height = 0.026; gb.mesh = cy; gb.material_override = Mats.flat(Color(1.0, 0.70, 0.22), 0.16, 1.0, 0.25, Color(1.0, 0.65, 0.15)); add_child(gb); gb.transform = desk_at(-0.010, -0.300, -0.036); placed.gold = gb; n["gold@"] = gb

## A place on the sloping desk top: right, away from you, up out of the panel.
static func desk_at(u: float, v: float, w: float) -> Transform3D:
	var b := Basis(Vector3.RIGHT, deg_to_rad(17))
	return Transform3D(b, Vector3(-0.05, 0.915, -1.36) + b * Vector3(u, w, -v))

# ------------------------------------------------------------------ what can be touched
func _aabb(o: Node3D) -> AABB:
	var out := AABB(); var first := true
	var list: Array = [o] if o is MeshInstance3D else []
	if list.is_empty() or o.has_meta("whole") or String(o.name).begins_with("P_") or not (o is MeshInstance3D):
		list += o.find_children("*", "MeshInstance3D", true, false)
	for mi: MeshInstance3D in list:
		var a: AABB = (o.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
		out = a if first else out.merge(a); first = false
	return out

func spot(id: String, node, arg = null, pad := 0.006, size := Vector3.ZERO, at := Vector3.ZERO) -> Area3D:
	var o: Node3D = n[node] if node is String else node
	var a := Area3D.new(); a.collision_layer = L_SPOT; a.collision_mask = 0; a.monitoring = false; a.set_meta("spot", id); a.set_meta("arg", arg); a.set_meta("node", o)
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new()
	if size == Vector3.ZERO:
		var bb := _aabb(o); bx.size = (bb.size + Vector3.ONE * pad * 2.0).max(Vector3.ONE * 0.012); cs.position = bb.get_center()
	else:
		bx.size = size; cs.position = at
	cs.shape = bx; a.add_child(cs); o.add_child(a)
	if not spot_areas.has(id): spot_areas[id] = []
	spot_areas[id].append(a)
	return a

func _spots() -> void:
	for d in 10: spot("keypad", "key_%d" % d, d, 0.004)
	spot("keypad", "key_C", "C", 0.004); spot("keypad", "key_star", "C", 0.004)
	for i in 9: spot("pattern", "dot_%d" % (i + 1), i + 1, 0.012)
	spot("redbutton", "redbutton", null, 0.004); spot("redbutton", "redcover", "cover", 0.0)
	for i in 49: spot("matrix", "mx_%02d" % i, i, 0.002)
	for i in 4: spot("colour", "colour_%d" % i, i, 0.004); spot("green%d" % (i + 1), "green_%d" % (i + 1), null, 0.006)
	for i in 3: spot("roman", "roman_%d" % (i + 1), i + 1, 0.004)
	spot("year", "year_left", -1); spot("year", "year_right", 1)
	spot("flap", "flap"); spot("shutter", "shutter_l"); spot("shutter", "shutter_r"); spot("shutter", "desk_eye", null, 0.0); spot("reset", "reset", null, 0.015); spot("screen", "screen_rocker", null, 0.01); spot("cctv", "cctv_knob", null, 0.008); spot("panic", "panic"); spot("photo", "photo"); spot("monitor", "screen", null, 0.0)
	for l in ["code", "key", "pattern"]: spot("lamps", "lamp_" + l, null, 0.008); spot("lamps", "dlamp_" + l, null, 0.02)
	for i in range(1, 8): spot("hb%d" % i, "hb%d" % i, null, 0.012)
	spot("pedestal", self, null, 0, Vector3(0.56, 0.56, 0.03), Vector3(0.685, 0.42, -1.085)); spot("gold", "gold@", null, 0.01); spot("handbook", "handbook@")
	spot("door", "door_leaf", null, 0.0); spot("sign", "sign", null, 0.01); spot("peephole", self, null, 0, Vector3(0.09, 0.09, 0.05), Vector3(0.0, 1.415, 1.92)); spot("keyhole", self, null, 0, Vector3(0.10, 0.15, 0.06), Vector3(-0.35, 1.27, 1.92)); spot("letterbox", "letter_flap", null, 0.03); spot("catflap", "cat_flap", null, 0.01); spot("wheel", "wheel", null, 0.01)
	for i in range(1, 4): spot("hinge", "pin_%d" % i, null, 0.02)
	spot("intercom", "intercom", null, 0.0, Vector3(0.15, 0.24, 0.06), Vector3(0, 0.07, 0)); spot("bell", "bell", null, 0.02); spot("plaque", "plaque", null, 0, Vector3(0.26, 0.12, 0.02)); spot("days", "days", null, 0, Vector3(0.62, 0.25, 0.03)); spot("mat", "mat"); spot("window", "window", null, 0, Vector3(0.96, 0.9, 0.06)); spot("alarm", "alarm", null, 0.03); spot("fireaxe", "fireaxe@"); spot("fireaxe", "axe_glass", null, 0.0); spot("p_ext", "p_ext@")
	spot("smoke", "smoke", null, 0, Vector3(0.14, 0.07, 0.14)); spot("camera", "camera", null, 0.01); spot("lightswitch", "lightswitch", null, 0.03); spot("rug", "rug"); spot("hatch", "hatch"); spot("plant", "plant", null, 0, Vector3(0.36, 0.62, 0.36), Vector3(0, 0.02, 0)); spot("mousehole", "mousehole", null, 0, Vector3(0.05, 0.10, 0.10)); spot("hollow", "hollow", null, 0, Vector3(0.04, 0.5, 0.5))
	spot("tank", "tank", null, 0.0); spot("kettle", "kettle"); spot("radio", "radio", null, 0.0); spot("radio", "radio_knob", "knob", 0.012); spot("clock", "clock", null, 0.0); spot("terminal", "terminal", null, 0.02); spot("terminal", self, null, 0, Vector3(0.34, 0.03, 0.13), Vector3(1.60, 0.80, -1.545))
	for i in range(1, 4): spot("drawer%d" % i, "drawer%d" % i, null, 0, Vector3(0.44, 0.20, 0.05), Vector3(0, 0.105, 0.005))
	for p in ["p_mug", "p_pen", "p_resign", "p_fishfood", "kpmanual", "p_tape", "doodle", "p_duck", "p_matkey", "p_torch", "p_redcard", "p_signhalf", "p_pizza"]: spot(p, p + "@", null, 0.012)
	spot("noticeboard", "noticeboard", null, 0, Vector3(0.88, 0.68, 0.012)); spot("memo", "memo", null, 0.005)
	spot("phone", "phone", null, 0, Vector3(0.09, 0.235, 0.20), Vector3(0.0, 0, 0)); spot("phone", "receiver", "H", 0.004)
	for i in 12:
		var key: String = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "D"][i]
		var a := spot("phone", self, key, 0, Vector3(0.030, 0.030, 0.030), Vector3(2.2 - 0.090, 1.497 - floorf(i / 3.0) * 0.035, -1.05 + (i % 3 - 1) * 0.036)); a.set_meta("key", key)
	spot("painting", "painting", null, 0.0); spot("safe", "safe_door", null, 0.0); spot("safe", "safe_dial", "dial", 0.004)
	spot("vending", "vend_glass", null, 0.0); spot("vendtray", "vendtray", null, 0.01); spot("vendtray", "at_coin", null, 0, Vector3(0.10, 0.07, 0.03), Vector3(0, 0.02, 0)); spot("vendkick", "vendkick", null, 0, Vector3(0.24, 0.24, 0.05))
	for c in "ABCDEF123456": spot("vending", "vk_" + c, c, 0.003)
	spot("locker", "locker_door", null, 0.0)
	for i in 3: spot("locker", "lk_%d" % i, i, 0.004)
	spot("lift", "lift_l", null, 0.0); spot("lift", "lift_r", null, 0.0); spot("lift", "lift_call", null, 0.02); spot("lift", "at_lift", null, 0, Vector3(1.0, 2.1, 0.1), Vector3(0, 1.05, -0.3)); spot("punch", "punch", null, 0.0); spot("mirror", "mirror", null, 0.0); spot("coat", "coat", null, -0.02); spot("vent", "vent", null, 0.0); spot("fusebox", "fuse_door", null, 0.0)
	for f in ["lights", "maglock", "lift", "vent", "console", "mystery"]: spot("fusebox", "fuse_" + f, f, 0.014)
	spot("thermostat", "thermostat", null, 0, Vector3(0.18, 0.10, 0.04)); spot("thermostat", "therm_dial", "dial", 0.01)
	for i in ["slot", "a", "b", "c", "send"]: spot("mu_" + i, "mu_" + i, null, 0.004)
	for p in ["p_pc_cal", "p_pc_power", "p_pc_archive", "p_pc_net"]: spot(p, p + "@", null, 0.070 if p == "p_pc_archive" else 0.010) # the one in the safe stands at the very back
	for a: Area3D in spot_areas.p_pc_cal: a.set_meta("under", true)
	n.chair.set_meta("whole", true); spot("chair", "chair", null, -0.02); spot("cat", "cat")

## Hide what the rules say is not there, so that the crosshair passes through it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for s in shelf: s.free()
		shelf.clear()

func refresh_spots() -> void:
	for id: String in spot_areas:
		var on: bool = id == "monitor" or g.visible(id)
		for a: Area3D in spot_areas[id]:
			a.collision_layer = L_SPOT if on and a.get_meta("node").is_visible_in_tree() else 0

func press_part(name_: String) -> void: pressed[name_] = 1.0

# ------------------------------------------------------------------ catching up with the rules
func glide(key: String, target: float, speed: float, dt: float) -> float:
	var v: float = k.get(key, target)
	v += (target - v) * (1.0 - exp(-dt * speed))
	if absf(target - v) < 0.0004: v = target
	k[key] = v
	return v

## How the room stands, and back to that: a scene that is seen again starts from the same room as the first time.
const STANDS := ["door_angle", "bolts", "bolt_wait", "lift_force", "lift_text", "dim", "alarm_force", "count_text", "snow", "goldrise", "chair_vel"]
func remember() -> Dictionary:
	var m := {k = k.duplicate(true), relief = relief != null, fish = n.fish.visible}; for v: String in STANDS: m[v] = get(v)
	return m
func again(m: Dictionary) -> void:
	for v: String in STANDS: set(v, m[v])
	k.clear(); k.merge(m.k.duplicate(true)); n.fish.visible = m.fish; n.door_leaf.visible = true; flicker = 0.0; face_for = 0.0; letter_open = 0.0; flap_open = 0.0; door_shake = 0.0; red_down = false; puffs.clear()
	if visitor: visitor.queue_free(); visitor = null
	if relief: relief.queue_free(); relief = null
	if m.relief: call_relief()
func reset() -> void:
	letter_open = 0.0; flap_open = 0.0; door_shake = 0.0
	for b in foam_bits: b.queue_free()
	foam_bits.clear()
	door_angle = 0.0; bolts = 0.0; bolt_wait = 0.0; lift_force = -1.0; lift_text = ""; dim = 1.0; flicker = 0.0; face_for = 0.0; alarm_force = false; count_text = ""; snow = 0.0; goldrise = 0.0
	k.chair = Vector2(0.12, -0.55); chair_vel = Vector2.ZERO; n.fish.visible = true
	for v in [visitor, relief]:
		if v: v.queue_free()
	visitor = null; relief = null; finds.reset(); quiet.reset()
	n.door_leaf.transform = home("door_leaf"); n.door_leaf.visible = true; puffs.clear(); col_lit = [0.0, 0.0, 0.0, 0.0]; k.dial_to = 0.0; k.coat_off = false; k.fish_show = true; vending.reset()
	for c in ["cctv_at", "mon_note", "mon_text", "mirror_shift"]: k.erase(c)

## The leaf, opened by a radians. It turns about the hinge pin when the model has one (an empty called door_pin on the leaf), else about its own edge.
func door_at(a: float) -> Transform3D:
	var p: Vector3 = n.door_pin.position if n.has("door_pin") else Vector3.ZERO
	return home("door_leaf") * Transform3D(Basis(), p) * Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO) * Transform3D(Basis(), -p)
## The wheel turns, the crank with it, the bolts come out of the frame. If nothing opens the leaf then, they go home again.
func unbolt(sec := 1.1) -> void: bolt_sec = maxf(0.05, sec); bolt_wait = bolt_sec + 3.0
func _bolts(dt: float, open: bool) -> void:
	bolt_wait = maxf(0.0, bolt_wait - dt); tug = maxf(0.0, tug - dt * 1.7)
	if open: bolts = 1.0; bolt_wait = 0.0
	else: bolts = move_toward(bolts, 1.0 if bolt_wait > 0.0 else 0.0, dt / bolt_sec if bolt_wait > 0.0 else dt * 3.2)
	var b := smoothstep(0.0, 1.0, bolts)
	for i in 3: if n.has("bolt_%d" % (i + 1)): _shift("bolt_%d" % (i + 1), Vector3(-0.085 * b, 0, 0))
	if n.has("crank"): _turn("crank", Vector3.BACK, 1.89 * b + 0.05 * sin(tug * PI))
	wheel_spin *= exp(-dt * 1.6); k.wheel = k.get("wheel", 0.0) + wheel_spin * dt
	n.wheel.transform = home("wheel") * Transform3D(Basis(Vector3.BACK, k.wheel + 4.3 * b + 0.10 * sin(tug * PI) + 0.006 * tug * sin(t * 61.0)), Vector3.ZERO)
func _turn(id: String, axis: Vector3, a: float) -> void: n[id].transform = home(id) * Transform3D(Basis(axis, a), Vector3.ZERO)
func _shift(id: String, d: Vector3) -> void: n[id].transform = home(id).translated_local(d)

func sync(dt: float, cam: Camera3D) -> void:
	t += dt
	var s := g.state
	var power: bool = s.power.console
	refresh_spots()
	for p: String in pressed.keys():
		pressed[p] = maxf(0.0, pressed[p] - dt * 6.0)
		if p == "reset": _turn("reset", Vector3.RIGHT, sin(minf(1.0, pressed[p]) * PI) * 0.7)
		elif p == "mu_send": _shift(p, Vector3(0, -0.005 * sin(pressed[p] * PI), 0))
		elif p.begins_with("vk_") or p in ["lift_call", "bell", "intercom", "alarm"]: _shift(p, Vector3(0, 0, -0.006 * sin(pressed[p] * PI)))
		else: _shift(p, Vector3(0, -0.011 * sin(pressed[p] * PI), 0))
		if pressed[p] <= 0.0: pressed.erase(p)
	# ---- door
	door_shake = maxf(0.0, door_shake - dt * 1.6)
	var ajar := 0.10 if g.finale else 0.0
	var a := maxf(door_angle, ajar) + door_shake * 0.004 * sin(t * 70.0)
	if not n.door_leaf.has_meta("held"): n.door_leaf.transform = door_at(a)
	_bolts(dt, maxf(door_angle, ajar) > 0.002)
	n.sign_half.visible = s.sign_fixed; n.door_key.visible = s.lock.key
	for i in 3: n["pin_%d" % (i + 1)].visible = i < s.pins
	letter_open = maxf(0.0, letter_open - dt * 1.5); _turn("letter_flap", Vector3.RIGHT, -minf(1.0, letter_open * 2.0) * 1.2 - (0.35 if s.letter else 0.0))
	flap_open = maxf(0.0, flap_open - dt * 1.2); _turn("cat_flap", Vector3.RIGHT, -sin(minf(1.0, flap_open) * PI) * 1.1)
	for l in ["code", "key", "pattern"]:
		var m := Mats.get_mat("m_lamp_on" if s.lock[l] and power else "m_lamp"); _paint("lamp_" + l, m); _paint("dlamp_" + l, m)
	# ---- desk
	_turn("flap", Vector3.RIGHT, -glide("flap", 1.9 if s.flap else 0.0, 9, dt))
	var sh := glide("shutter", 1.0 if s.shutter else 0.0, 7, dt); _shift("shutter_l", Vector3(-0.142 * sh, 0, 0)); _shift("shutter_r", Vector3(0.142 * sh, 0, 0)); n.shutter_l.scale.x = 1.0 - 0.90 * sh; n.shutter_r.scale.x = 1.0 - 0.90 * sh
	_turn("redcover", Vector3.RIGHT, -glide("cover", 1.95 if s.cover else 0.0, 8, dt)); _shift("redbutton", Vector3(0, -0.016 * glide("red", 1.0 if red_down else 0.0, 26, dt), 0))
	_turn("screen_rocker", Vector3.BACK, glide("rock", 0.0 if s.screen else 0.34, 22, dt)); _turn("cctv_knob", Vector3.UP, glide("knob", -(s.ch - 1) * 0.70, 14, dt))
	for i in 49: _paint("mx_%02d" % i, Mats.get_mat("m_matrix_on" if s.matrix[i] and power else "m_matrix"))
	labels.code.text = "" if not power else (s.kp_msg if s.kp_msg else String(s.kp).rpad(4, "-")); labels.year.text = str(s.year) if power else ""
	labels.count.text = "" if not power else (count_text if count_text else ("%03d" % ceili(s.cd) if s.cd != null and s.cd is float else ("%03d" % int(s.cd) if s.cd != null else "---")))
	var gp := glide("gold", 1.0 if s.hb.size() >= 7 else 0.0, 1.6, dt); placed.gold.transform = desk_at(-0.010, -0.300, -0.036 + 0.048 * smoothstep(0.35, 1.0, gp)); placed.gold.visible = gp > 0.02
	if led_done != g.found_count():
		led_done = g.found_count()
		for i in 26: _paint("led_%02d" % i, Mats.get_mat("m_led_on" if i < ceili(led_done / 6.0) else "m_led"))
	var eye: ShaderMaterial = Mats.get_mat("m_eye"); var to: Vector3 = (n.desk_eye.global_transform.affine_inverse() * cam.global_position).normalized() if cam else Vector3.UP
	k.eye = (k.get("eye", Vector3.UP) as Vector3).slerp((to + Vector3(sin(floorf(t * 1.7) * 7.1), 0, cos(floorf(t * 2.3) * 3.3)) * 0.03).normalized(), 1.0 - exp(-dt * 12.0)); eye.set_shader_parameter("look", k.eye); eye.set_shader_parameter("pupil", 0.30 + 0.12 * sin(t * 0.6) + (0.12 if g.dark() else 0.0))
	placed.handbook.visible = g.visible("handbook")
	# ---- the unit under the monitor: what is in the slot, where the knobs point, whether something runs
	var mu: Dictionary = s.get("mon", {}); var card: String = mu.get("card", "")
	if k.get("mu_card", "") != card:
		k.mu_card = card; k.mu_in = 0.028
		for c in n.mu_card.get_children(): c.queue_free()
		if card: n.mu_card.add_child(item(card))
	var read := glide("mu_read", 0.0 if not power else (1.0 if card or reading else 0.22), 6, dt) # faint, until somebody has to read the dials
	for l: OmniLight3D in lights_unit: l.light_energy = 0.42 * read * dim; l.visible = l.light_energy > 0.004
	(Mats.get_mat("m_unitlamp") as StandardMaterial3D).emission_energy_multiplier = 1.8 * read * dim
	_shift("mu_card", Vector3(0, 0, glide("mu_in", 0.0, 11, dt))); _paint("mu_lamp", Mats.get_mat("m_lamp") if not power else (Mats.get_mat("m_lamp_on") if mu.get("prog", "") else Mats.get_mat("g_amber")))
	for i in 3: _turn("mu_" + "abc"[i], Vector3.UP, glide("mu_%d" % i, deg_to_rad(150.0 - int(mu.get("k", [0, 0, 0])[i]) * 300.0 / 9.0), 20, dt))
	for p in ["p_pc_cal", "p_pc_power", "p_pc_archive", "p_pc_net"]: placed[p].visible = g.visible(p) or not s.got.has(p.trim_prefix("p_"))
	# ---- light
	flicker = maxf(0.0, flicker - dt)
	var fl := 1.0 if flicker <= 0.0 else (0.05 if fmod(sin(floorf(t * 22.0) * 12.9) * 43758.5, 1.0) > 0.1 else 0.8)
	var lit: bool = g.lights_on()
	var be := glide("bulb", 1.0 if lit else 0.0, 14 if lit else 9, dt) * fl * dim
	light_bulb.light_energy = 1.15 * be; light_bulb.visible = be > 0.01
	var bm: StandardMaterial3D = Mats.get_mat("m_bulb"); bm.emission_enabled = true; bm.emission = Color(1.0, 0.76, 0.42).lerp(Color(1, 0.3, 0.05), 1.0 - be); bm.emission_energy_multiplier = 5.0 * be
	var sway: float = 0.02 * sin(t * 0.9) + k.get("bulb_kick", 0.0) * sin(t * 4.4); k.bulb_kick = k.get("bulb_kick", 0.0) * exp(-dt * 0.8)
	_turn("bulb_flex", Vector3.BACK, sway); light_bulb.global_position = n.bulb.global_transform * Vector3(0, -0.06, 0); _turn("lightswitch", Vector3.BACK, sway * 0.6 + 0.012 * sin(t * 1.3)); 
	if k.get("cord", 0.0) > 0.0: k.cord = maxf(0.0, k.cord - dt * 3.0); n.lightswitch.position.y -= 0.05 * sin(k.cord * PI)
	var mon_on: bool = g.monitor_on()
	var mp := glide("screen", 1.0 if mon_on else 0.0, 12 if mon_on else 20, dt); screen_mat.set_shader_parameter("power", mp); face_for = maxf(0.0, face_for - dt)
	var sn := maxf(snow, 0.5 if s.ch == 4 else 0.0) + (0.5 if fmod(t, 13.7) < 0.12 else 0.0); screen_mat.set_shader_parameter("snow", sn); screen_mat.set_shader_parameter("roll", fmod(t * 1.7, 1.0) if fmod(t, 31.0) < 0.4 else 0.0); screen_mat.set_shader_parameter("gain", fl)
	light_monitor.light_energy = (1.25 + 0.04 * sin(t * 31.0) + 0.06 * sin(t * 7.3)) * mp * fl * dim * (1.25 if sn > 0.4 else 1.0); light_monitor.visible = mp > 0.02
	light_term.light_energy = 0.10 * dim; light_vend.light_energy = 0.11 * dim * fl; vending.power = dim * fl
	var al: bool = s.alarm or alarm_force; light_beacon.visible = al; var bk: StandardMaterial3D = Mats.get_mat("m_beacon"); bk.emission_enabled = al; bk.emission = Color(1, 0.08, 0.03)
	if al: var q := pow(maxf(0.0, sin(t * 5.2)), 2.0); light_beacon.light_energy = 3.4 * q; bk.emission_energy_multiplier = 5.0 * q
	else: light_beacon.light_energy = 0.0 # or _rest() keeps it burning after the alarm is over
	var day := 1.0 if lit else 0.0; k.glow = glide("glow", 0.0 if lit else 1.0, 0.5, dt); var st: StandardMaterial3D = Mats.get_mat("m_star"); st.emission_enabled = true; st.emission = Color(0.55, 1.0, 0.45); st.emission_energy_multiplier = 0.55 * k.glow * (1.0 if g.dark() else 0.35) + 0.0 * day
	# ---- lift
	var want := lift_force if lift_force >= 0.0 else (1.0 if (s.shift_over or (s.pizza_at != null and s.t >= s.pizza_at and not s.got.has("pizza")) or g.visible("p_parcel")) and s.power.lift else 0.0)
	var li := glide("lift", want, 2.6, dt); _shift("lift_l", Vector3(-0.50 * li, 0, 0)); _shift("lift_r", Vector3(0.50 * li, 0, 0)); var lamp := maxf(li, 1.0 if cam and cam.global_position.x < -2.16 else 0.0); light_lift.light_energy = 1.5 * lamp * dim; light_lift.visible = lamp > 0.02; (Mats.get_mat("m_liftglow") as StandardMaterial3D).emission_energy_multiplier = 1.9 * lamp * dim; labels.lift.text = (lift_text if lift_text else "-11") if s.power.lift else ""; labels.lift_in.text = labels.lift.text; _paint("lift_call", Mats.get_mat("m_liftcall"))
	# ---- south and floor
	var rg := glide("rug", 1.0 if s.rug else 0.0, 5, dt); n.rug.scale.x = 1.0 - 0.72 * rg; n.rug.scale.y = 1.0 + 3.0 * sin(rg * PI); n.hatch.visible = rg > 0.05
	_turn("mat", Vector3.RIGHT, -glide("mat", 0.0 if not s.mat_up else -1.15, 7, dt)); placed.p_matkey.visible = g.visible("p_matkey")
	var gr := glide("plant", 0.55 + 0.45 * s.plant.drinks.size() + (0.6 if s.plant.drinks.size() >= 3 else 0.0), 1.2, dt); n.plantleaf.scale = Vector3.ONE * gr; n.plantleaf.rotation.y = 0.03 * sin(t * 0.7)
	var hits: int = s.once.get("boards", 0)
	if boards_hit != hits: boards_hit = hits; _boards(mini(hits, 2))
	if k.get("days0", false) != s.tags.has("days0"): k.days0 = s.tags.has("days0"); for o in quiet.board: o.visible = k.days0
	_door_flash(dt)
	n.axe_glass.visible = s.axe_glass; n.axe_shards.visible = not s.axe_glass; placed.fireaxe.visible = g.visible("fireaxe"); placed.p_ext.visible = g.visible("p_ext"); n.smoke.visible = not s.smoke_taken
	_turn("camera", Vector3.UP, 0.0 if s.camera_blind else 0.10 * sin(t * 0.31))
	# ---- shelves
	fish_t += dt * (2.4 if s.fish.fed.size() and s.real - s.fish.fed_real < 4.0 else 1.0); var fa := fish_t * 0.5
	if n.fish.visible and not s.fish.out:
		var fp := Vector3(0.13 * sin(fa) , 0.155 + 0.03 * sin(fish_t * 0.83), 0.055 * sin(fa * 2.0)); var fv := Vector3(cos(fa) * 0.13, 0.02 * cos(fish_t * 0.83), cos(fa * 2.0) * 0.11); n.fish.position = n.tank.position + fp; n.fish.basis = Basis.looking_at(-fv.normalized(), Vector3.UP) * Basis(Vector3.UP, 0.18 * sin(t * 11.0)) * Basis(Vector3.UP, PI); n.fish.scale = Vector3.ONE * 1.1
	n.fish.visible = not s.fish.out and k.get("fish_show", true)
	var rf: float = s.radio.f; n.radio_needle.position = home("radio_needle").origin + Vector3((rf - 98.0) / 20.0 * 0.27, 0, 0); _turn("radio_knob", Vector3.BACK, -rf * 1.3)
	var rd: StandardMaterial3D = Mats.get_mat("m_radiodial"); rd.emission_enabled = s.radio.on; rd.emission = Color(1.0, 0.62, 0.25); rd.emission_energy_multiplier = 1.1
	n.kettle.position = home("kettle").origin + (Vector3(sin(t * 60.0), 0, cos(t * 53.0)) * 0.0006 if s.kettle.boil else Vector3.ZERO)
	var mins: float = s.t; n.clock_h.transform = home("clock_h") * Transform3D(Basis(Vector3.BACK, -mins / 720.0 * TAU), Vector3.ZERO); n.clock_m.transform = home("clock_m") * Transform3D(Basis(Vector3.BACK, -mins / 60.0 * TAU), Vector3.ZERO)
	if s.clock_battery and s.started: n.clock_s.transform = home("clock_s") * Transform3D(Basis(Vector3.BACK, -floorf(s.real) / 60.0 * TAU), Vector3.ZERO)
	for p in ["p_mug", "p_pen", "p_resign", "p_fishfood", "kpmanual", "p_tape", "doodle", "p_duck", "p_torch", "p_redcard", "p_signhalf", "p_pizza"]: placed[p].visible = g.visible(p) or (p in ["p_resign", "p_fishfood", "kpmanual"] and not s.got.has(p.trim_prefix("p_"))) or (p == "p_tape" and not s.got.has("tape")) or p == "doodle" or (p == "p_duck" and not s.got.has("duck"))
	placed.p_pizza.visible = g.visible("p_pizza")
	for i in range(1, 4): _shift("drawer%d" % i, Vector3(0, 0, glide("dr%d" % i, (0.30 if s.drawer[i] else 0.0) if i < 3 else [0.0, 0.004, 0.010, 0.02, 0.30][mini(4, int(s.drawer[3]))], 9, dt)))
	# ---- walls
	_turn("painting", Vector3.UP, -glide("painting", 1.85 if s.painting else 0.0, 5, dt)); _turn("safe_door", Vector3.UP, -glide("safe", 1.9 if s.safe.open else 0.0, 4, dt)); _turn("memo", Vector3.RIGHT, -glide("memo", 1.9 if s.memo_up else 0.0, 7, dt))
	_turn("locker_door", Vector3.UP, -glide("locker", 0.10 if s.hiding else (1.22 if s.locker.open else 0.0), 6, dt)); _turn("fuse_door", Vector3.UP, -glide("fusedoor", 2.3 if s.fuse_open else 0.0, 7, dt))
	for i in 3: labels["lk%d" % i].text = str(int(s.locker.dial[i])); n["lk_%d" % i].transform = home("lk_%d" % i) * Transform3D(Basis(Vector3.RIGHT, glide("lk%d" % i, s.locker.dial[i] * TAU / 10.0, 16, dt)), Vector3.ZERO)
	for f in s.power: _turn("fuse_" + f, Vector3.RIGHT, glide("f_" + f, 0.0 if s.power[f] else 0.7, 20, dt))
	var off := smoothstep(0.0, 1.0, glide("vent", 1.0 if s.vent else 0.0, 4, dt)) # unscrewed: it stands on the floor beside the hole, against the wall
	n.vent.transform = home("vent").interpolate_with(Transform3D(Basis(Vector3.BACK, 0.09) * Basis(Vector3.RIGHT, PI / 2) * home("vent").basis, Vector3(-2.2 + 0.050, 0.212, -0.135)), off); n.vent.position += Vector3(0.16, 0.44, 0) * sin(off * PI); n.therm_dial.rotation = home("therm_dial").basis.get_euler() + Vector3(0, 0, 0); n.therm_dial.transform = home("therm_dial") * Transform3D(Basis(Vector3.BACK, -(s.thermo - 19) * 0.09), Vector3.ZERO)
	n.coat.position = home("coat").origin + Vector3(0, 0, 0); n.coat.visible = not k.get("coat_off", false)
	vending.update(dt)
	n.receiver.transform = home("receiver").translated_local(Vector3(0, 0.03, 0.05) * (1.0 if s.phone.line != null else 0.0)) * Transform3D(Basis(Vector3.BACK, 0.02 * sin(t * 60.0) if s.ring and fmod(t, 3.0) < 1.2 else 0.0), Vector3.ZERO)
	n.cat.visible = s.cat == "room"
	for i in 4:
		col_lit[i] = maxf(0.0, col_lit[i] - dt); var cm: StandardMaterial3D = Mats.get_mat("m_col%d" % i); cm.emission_enabled = true; cm.emission = COLS[i]; cm.emission_energy_multiplier = 3.2 * minf(1.0, col_lit[i] * 8.0)
	k.dial = lerpf(k.get("dial", 0.0), k.get("dial_to", 0.0), 1.0 - exp(-dt * 14.0)); _turn("safe_dial", Vector3.BACK, k.dial * TAU / 100.0)
	desk.update(dt); finds.update(dt); quiet.update(dt, cam)
	_puff(dt); _people(dt)
	_figure(s); _chair(dt, s); _cctv(dt, s, cam); _reflect(cam); _rest()

# ------------------------------------------------------------------ the mirror over the punch clock
const COLS := [Color(0.15, 1.0, 0.35), Color(1.0, 0.12, 0.08), Color(0.2, 0.42, 1.0), Color(1.0, 0.75, 0.12)]
func _mirror() -> void:
	var o: MeshInstance3D = n.mirror; var bb := AABB(); var first := true
	for i in o.mesh.get_surface_count():
		if o.mesh.surface_get_material(i) and o.mesh.surface_get_material(i).resource_name == "m_mirror" or String(o.get_surface_override_material(i).resource_name) == "m_mirror" or o.get_surface_override_material(i) == Mats.get_mat("m_mirror"):
			for v: Vector3 in o.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: var w := o.global_transform * v; bb = AABB(w, Vector3.ZERO) if first else bb.expand(w); first = false
	if first: return
	mir_mid = Vector3(bb.end.x + 0.0015, bb.get_center().y, bb.get_center().z); mir_size = Vector2(bb.size.z, bb.size.y)
	mir_vp = SubViewport.new(); mir_vp.size = Vector2i(int(mir_size.x * 460), int(mir_size.y * 460)); mir_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(mir_vp); mir_cam = Camera3D.new(); mir_cam.cull_mask = V_NORMAL | V_BODY; mir_vp.add_child(mir_cam); mir_cam.environment = Environment.new(); mir_cam.environment.background_mode = Environment.BG_COLOR; mir_cam.environment.background_color = Color.BLACK; mir_cam.environment.tonemap_mode = Environment.TONE_MAPPER_AGX; mir_cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; mir_cam.environment.ambient_light_color = env.ambient_light_color; mir_cam.environment.ambient_light_energy = 0.12
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = mir_vp.get_texture(); m.albedo_color = Color(0.82, 0.88, 0.86); m.uv1_scale = Vector3(-1, 1, 1); m.uv1_offset = Vector3(1, 0, 0); m.texture_repeat = true; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var q := QuadMesh.new(); q.size = mir_size; var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = m; mi.name = "Glass"; add_child(mi); mi.position = mir_mid; mi.rotation.y = PI / 2; n.mirror_glass = mi
func _reflect(cam: Camera3D) -> void:
	if mir_vp == null or cam == null: return
	var e := cam.global_position; var to := mir_mid - e; var ahead: bool = visible and e.x > mir_mid.x + 0.03 and to.normalized().dot(-cam.global_basis.z) > 0.25; var near := ahead and to.length() < 3.2
	# from across the room now and then is enough: only after some steps, so that it does not cost a picture its time. A picture that was never drawn shows whatever lay in the card's memory: coloured noise
	var now := Time.get_ticks_msec(); var once: bool = not near and (ahead or mir_new and visible and e.x > mir_mid.x + 0.03) and (mir_new or now - mir_at > 1500 and mir_from.distance_to(e) > 0.7)
	mir_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if near else SubViewport.UPDATE_ONCE if once else SubViewport.UPDATE_DISABLED
	if not near and not once: return
	mir_new = false; mir_at = now; mir_from = e
	var d := e.x - mir_mid.x; mir_cam.global_transform = Transform3D(Basis.looking_at(Vector3.RIGHT), Vector3(mir_mid.x - d, e.y, e.z)); mir_cam.set_frustum(mir_size.y, Vector2(mir_mid.z - e.z, mir_mid.y - e.y), d, 12.0)

# ------------------------------------------------------------------ what the rules let happen here
func _effect(what: String, arg = null) -> void:
	match what:
		"doorflash": k.flash_n = int(arg); k.flash_t = 0.0

## The boards on the window give way one after the other: a board breaks across, its ends hang from their nails, and there is daylight behind it that has no business down here.
const HIT := [3, 2]
func _boards(hits: int) -> void:
	for o in broken: o.queue_free()
	broken.clear()
	for i in 2:
		var w: MeshInstance3D = n["board_%d" % HIT[i]]
		if not w.has_meta("whole"):
			var own := {}; for q in w.get_surface_override_material_count(): own[q] = w.get_surface_override_material(q)
			w.set_meta("whole", w.mesh); w.set_meta("dressed", own)
		w.mesh = w.get_meta("whole") if hits <= i else null # the halves hang on it, so whatever moves the board later moves them
		if w.mesh: for q: int in w.get_meta("dressed"): w.set_surface_override_material(q, w.get_meta("dressed")[q])
	if hits <= 0: return
	for i in mini(hits, 2):
		var b: MeshInstance3D = n["board_%d" % HIT[i]]; var dressed: Dictionary = b.get_meta("dressed", {})
		for side: float in [-1.0, 1.0]:
			var half := MeshInstance3D.new(); half.mesh = _half(b.get_meta("whole"), side); half.layers = b.layers; b.add_child(half); broken.append(half)
			for q in half.mesh.get_surface_count(): if dressed.has(q): half.set_surface_override_material(q, dressed[q])
			var nail := Vector3(0.43 * side, 0, 0); half.transform = Transform3D(Basis(Vector3.BACK, side * (0.22 + 0.10 * i + (0.09 if side > 0 else 0.0))) * Basis(Vector3.UP, side * 0.10), nail) * Transform3D(Basis(), -nail)
	var gap := MeshInstance3D.new(); var quad := QuadMesh.new(); quad.size = Vector2(0.80, 0.070 if hits == 1 else 0.215); gap.mesh = quad; gap.material_override = Mats.flat(Color(1.0, 0.93, 0.74), 1.0, 0.0, 2.2, Color(1.0, 0.90, 0.66)); gap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.window.add_child(gap); gap.position = Vector3(0, 0.085 if hits == 1 else 0.018, -0.069); broken.append(gap)
	var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.90, 0.68); l.light_energy = 0.10 * hits; l.omni_range = 1.5; n.window.add_child(l); l.position = Vector3(0, 0.02, 0.16); broken.append(l)

## One half of a board. Its long splinters end where its triangles end.
func _half(mesh: Mesh, side: float) -> ArrayMesh:
	var out := ArrayMesh.new()
	for q in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(q); var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var keep := PackedInt32Array()
		for i in range(0, ix.size(), 3):
			if (v[ix[i]].x + v[ix[i + 1]].x + v[ix[i + 2]].x) * side > 0.0: keep.append_array([ix[i], ix[i + 1], ix[i + 2]])
		if keep.is_empty(): keep = PackedInt32Array([0, 0, 0])
		a[Mesh.ARRAY_INDEX] = keep; out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); out.surface_set_material(q, mesh.surface_get_material(q))
	return out

## Somebody on the other side with a torch: n times on and off, 0.8 s apart.
func _door_flash(dt: float) -> void:
	if not n.has("flash_strip"):
		var o := MeshInstance3D.new(); var quad := QuadMesh.new(); quad.size = Vector2(1.04, 0.012); o.mesh = quad; o.material_override = Mats.flat(Color(1.0, 0.95, 0.82), 1.0, 0.0, 5.0, Color(1.0, 0.94, 0.80)); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); o.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.012, 1.905)); n.flash_strip = o
		var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.94, 0.80); l.omni_range = 1.7; l.omni_attenuation = 1.4; add_child(l); l.position = Vector3(0, 0.035, 1.80); n.flash_light = l
	var on := false
	if k.get("flash_n", 0) > 0:
		k.flash_t += dt; on = fmod(k.flash_t, 0.8) < 0.36
		if k.flash_t >= k.flash_n * 0.8: k.flash_n = 0; on = false
	n.flash_strip.visible = on; n.flash_light.visible = on; n.flash_light.light_energy = 0.9 if on else 0.0

# ------------------------------------------------------------------ foam, and people who come down in the lift
func foam(at: Vector3, dir: Vector3, stay := false) -> void:
	for i in 16:
		var b := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = randf_range(0.02, 0.05); sp.height = sp.radius * 2; sp.radial_segments = 20; sp.rings = 10; b.mesh = sp; b.material_override = Mats.foam(); add_child(b); b.position = at + Vector3(randf_range(-0.03, 0.03), randf_range(-0.03, 0.03), randf_range(-0.03, 0.03)); foam_bits.append(b)
		if not stay: puffs.append([b, dir * randf_range(1.2, 2.6) + Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.5), randf_range(-0.4, 0.4)), 3.0 + randf()])
		else: b.scale = Vector3(1.4, 1.4, 0.8)
func _puff(dt: float) -> void:
	for p in puffs.duplicate():
		if not is_instance_valid(p[0]): puffs.erase(p); continue
		p[2] -= dt; p[1] *= exp(-dt * 3.0); p[1].y -= dt * 1.4; p[0].position += p[1] * dt; p[0].position = p[0].position.clamp(Vector3(-2.15, 0.02, -1.95), Vector3(2.15, 2.55, 1.93)); p[0].scale = Vector3.ONE * minf(1.6, maxf(0.01, p[2]))
		if p[2] <= 0.0: foam_bits.erase(p[0]); p[0].queue_free(); puffs.erase(p)
func someone(kind: String) -> Person: var o := Person.new(); add_child(o); o.build(kind); return o
func call_visitor(on: bool) -> void:
	if on:
		if visitor: visitor.queue_free()
		visitor = someone("inspector"); visitor.position = Vector3(-2.95, 0, 0.8); k.vis = 0.0; k.vis_to = 1.0
	else: k.vis_to = 0.0
func call_relief() -> void:
	if relief == null: relief = someone("relief"); relief.position = Vector3(-2.75, 0, 0.85); relief.rotation.y = PI / 2
func _people(dt: float) -> void:
	if visitor == null: return
	k.vis = move_toward(k.vis, k.vis_to, dt * 0.45); var e: float = smoothstep(0.0, 1.0, k.vis); visitor.position = Vector3(-2.95, 0, 0.8).lerp(Vector3(-1.05, 0, 0.62), e); visitor.rotation.y = lerp_angle(visitor.rotation.y, PI / 2 if k.vis_to > 0.5 else -PI / 2, 0.08); lift_force = 1.0 if k.vis != k.vis_to or k.vis_to > 0.5 and k.vis < 0.8 else -1.0
	if k.vis_to == 0.0 and k.vis == 0.0: visitor.queue_free(); visitor = null; lift_force = -1.0

func _paint(id: String, m: Material) -> void:
	var mi := n[id] as MeshInstance3D
	if mi and mi.get_surface_override_material(0) != m: mi.set_surface_override_material(0, m)

func _chair(dt: float, s: Dictionary) -> void:
	var c: Vector2 = k.chair + chair_vel * dt; chair_vel *= exp(-dt * 3.2)
	c.x = clampf(c.x, -1.6, 1.25); c.y = clampf(c.y, -0.80, 1.45); k.chair = c
	n.chair.position = Vector3(c.x, 0, c.y); n.chair_seat.rotation.y = k.get("seat", 0.0)

func _figure(s: Dictionary) -> void:
	var on: bool = s.figure > 0 and not k.get("figure_real", false)
	if k.get("figure_real", false): return
	figure.visible = on
	if not on: return
	var steps := [Vector3(-0.45, 0, 1.55), Vector3(-0.35, 0, 1.55), Vector3(-0.05, 0, 1.05), Vector3(0.22, 0, 0.55), Vector3(0.10, 0, 0.10), Vector3(0, 0, -0.2)]
	figure.position = steps[clampi(s.figure, 0, 5)]; figure.rotation.y = PI + 0.05 * sin(t * 0.4); figure.stoop(1.0 if s.figure >= 4 else 0.0)

## Whether any of the monitor's glass is in the picture. While it is not, its camera draws only twice a second.
var cctv_seen := true
var _glass := PackedVector3Array()
func _glass_seen(cam: Camera3D) -> bool:
	if _glass.is_empty(): var b := _aabb(n.screen); for i in 5: for j in 4: _glass.append((n.screen as Node3D).global_transform * (b.position + b.size * Vector3(i / 4.0, j / 3.0, 1.0)))
	if cam.global_position.distance_to(_glass[7]) < 1.0: return true
	for p: Vector3 in _glass: if cam.is_position_in_frustum(p): return true
	return false
func _cctv(dt: float, s: Dictionary, cam: Camera3D) -> void:
	cctv_wait -= dt
	if cam and dt > 0.0:
		var p := Vector3(cam.global_position.x, 0.0, cam.global_position.z + k.get("mirror_shift", 0.0)); var yaw := cam.global_rotation.y + PI; body.sit(s.sitting); body.crouch(cam.global_position.y < 1.25 and not s.sitting)
		p += Vector3(sin(yaw), 0, cos(yaw)) * (-0.02 if s.sitting else -0.11); body.position = p; body.drive((p - k.get("body_was", p)) / dt, yaw, cam.global_rotation.x - k.get("nod", 0.0), dt); k.body_was = p; body.torch(s.flash and not s.sitting); _body_holds(s)
		if visitor: visitor.look_at_point(cam.global_position)
	body.visible = not s.hiding
	if not g.monitor_on(): return
	var covered: bool = tube.follow(g, dt); screen_mat.set_shader_parameter("swim", 0.0 if s.mon.sharp or covered else 1.0)
	if covered and not s.mon.last: return
	var h := int(s.t)
	mon_label.text = ["", "CAM 1  DOOR", "CAM 2  LIFT", "CAM 3  CORRIDOR", "CAM 4", "CAM 5"][s.ch]; mon_label2.text = "%02d:%02d:%02d  21-12-%d%s" % [floori(h / 60.0), h % 60, int(fmod(s.real, 60.0)), s.year, "  REC" if fmod(t, 1.2) < 0.7 else ""]
	var seen: bool = s.over or cam == null or _glass_seen(cam)
	if seen and not cctv_seen: cctv_wait = 0.0 # you have turned round to it: a fresh picture at once
	cctv_seen = seen
	if cctv_wait > 0.0: return
	cctv_wait = cctv_every if seen else maxf(cctv_every, 0.5)
	match int(s.ch):
		2: cctv_cam.position = Vector3(0.4, 2.35, -0.9); cctv_cam.look_at(Vector3(-2.4, 0.9, 0.9))
		3: cctv_cam.position = Vector3(-2.9, 1.9, 1.25); cctv_cam.look_at(Vector3(-2.9, 0.6, 0.3))
		5: cctv_cam.global_transform = Desk.eye_view()
		_: cctv_cam.position = Vector3(0.95, 2.36, -1.60); cctv_cam.look_at(Vector3(-0.15, 0.72, 1.3))
	if k.has("cctv_at"): cctv_cam.global_transform = k.cctv_at
	if face_for > 0.0: cctv_cam.global_transform = Transform3D(Basis.looking_at(Vector3(0, -0.03, 1)), Vector3(-0.35, 1.93, 1.02)); figure.visible = true; figure.position = Vector3(-0.35, 0, 1.55); figure.rotation.y = PI
	if s.camera_blind and s.ch == 1: mon_pic.modulate = Color(0.9, 0.9, 0.9); mon_pic.texture = null; mon_big.text = "NO PICTURE"
	else: mon_pic.texture = cctv.get_texture(); mon_pic.modulate = Color(0.015, 0.015, 0.015) if s.ch == 5 and not (g.panel_open("eye") and s.shutter) else Color.WHITE; mon_big.text = k.get("mon_text", k.get("mon_note", ""))
	cctv.render_target_update_mode = SubViewport.UPDATE_ONCE
