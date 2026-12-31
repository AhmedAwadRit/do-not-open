class_name Mats
extends RefCounted
## Materials by the names they were given in Blender.

const TEX := "res://assets/tex/"
static var cache := {}

static func tex(n: String) -> Texture2D:
	return load(TEX + n + ".png") if ResourceLoader.exists(TEX + n + ".png") else null

static func flat(color: Color, rough := 0.5, metal := 0.0, glow := 0.0, glow_color := Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if glow > 0.0 or glow_color != Color.BLACK: # a glow of 0 with a colour: something will turn it up later
		m.emission_enabled = true
		m.emission = glow_color if glow_color != Color.BLACK else color
		m.emission_energy_multiplier = glow
	return m

static func lamp(n: String) -> StandardMaterial3D: return get_mat(n)
## Another layer for something lamps already shine on. Godot 4.7 lets go of its lamps by the layer a thing has now, not the one it had when they met
## ("softshadow_count == 0 - BUG!", hundreds of times, and slow to print). Hidden first, it lets go properly.
static func relayer(v: VisualInstance3D, to: int) -> void:
	if v.layers == to: return
	var on := v.visible; v.visible = false; v.layers = to; v.visible = on
static func foam() -> ShaderMaterial:
	if not cache.has("foam"): var m := ShaderMaterial.new(); m.shader = load("res://shaders/foam.gdshader"); cache["foam"] = m
	return cache["foam"]

static func get_mat(n: String) -> Material:
	if not cache.has(n):
		cache[n] = _make(n)
	return cache[n]

## A baked sheet with real-size surface detail over it: see surface.gdshader.
static func baked(asset: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/surface.gdshader")
	m.set_shader_parameter("col_map", tex(asset + "_col"))
	m.set_shader_parameter("orm_map", tex(asset + "_orm"))
	m.set_shader_parameter("nrm_map", tex(asset + "_nrm"))
	m.set_shader_parameter("detail_a", load(TEX + "detail_a.webp"))
	m.set_shader_parameter("detail_b", load(TEX + "detail_b.webp"))
	return m

## The same surface in another colour.
static func tinted(m: Material, c: Color) -> Material:
	if m is ShaderMaterial and m.get_shader_parameter("col_map"): m = m.duplicate(); m.set_shader_parameter("tint", c)
	elif m is StandardMaterial3D and m.albedo_texture: m = m.duplicate(); m.albedo_color = c
	return m

static func _make(n: String) -> Material:
	if n.begins_with("B_"):
		return baked(n.substr(2))
	if n.begins_with("S_"): # a drawn sheet: S_pack_col, with _orm and _nrm if there are any
		var m := StandardMaterial3D.new(); m.albedo_texture = tex(n + "_col"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = 0.5; m.roughness = 0.5; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if tex(n + "_orm"): m.roughness = 1.0; m.roughness_texture = tex(n + "_orm"); m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; m.metallic = 1.0; m.metallic_texture = tex(n + "_orm"); m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		if tex(n + "_nrm"): m.normal_enabled = true; m.normal_texture = tex(n + "_nrm")
		return m
	if n.begins_with("pr_"): # the denser printed sheets: like "print", with a little height in the paper
		var m: StandardMaterial3D = get_mat("print").duplicate(); m.albedo_texture = tex(n)
		if tex(n + "_nrm"): m.normal_enabled = true; m.normal_texture = tex(n + "_nrm")
		if n == "pr_ink": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS; m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_OFF
		return m
	match n:
		"print":
			var m := StandardMaterial3D.new()
			m.albedo_texture = tex("print")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.5
			m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE; m.alpha_antialiasing_edge = 0.3
			m.roughness = 0.85
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			return m
		"glass":
			var m := flat(Color(0.62, 0.72, 0.70, 0.07), 0.09)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.metallic_specular = 0.45
			return m
		"water":
			var m := flat(Color(0.14, 0.34, 0.30, 0.42), 0.03)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			return m
		"m_hit":
			var m := flat(Color(0, 0, 0, 0))
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.9
			return m
		"m_eye":
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/eye.gdshader"); m.set_shader_parameter("white_map", tex("eye_white")); m.set_shader_parameter("iris_map", tex("eye_iris"))
			return m
		"m_founder":
			var m := StandardMaterial3D.new()
			m.albedo_texture = tex("founder")
			m.roughness = 0.45
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			return m
		"m_vendlogo":
			var m: StandardMaterial3D = get_mat("print").duplicate()
			m.emission_enabled = true
			m.emission_texture = tex("print")
			m.emission_energy_multiplier = 0.55
			return m
		"g_green": return flat(Color(0.02, 0.06, 0.03), 0.4, 0, 1.6, Color(0.25, 1.0, 0.45))
		"g_red", "m_red": return flat(Color(0.1, 0.01, 0.01), 0.4, 0, 2.2, Color(1.0, 0.10, 0.06))
		"g_amber": return flat(Color(0.1, 0.06, 0.01), 0.4, 0, 1.8, Color(1.0, 0.62, 0.18))
		"m_led": return flat(Color(0.05, 0.07, 0.05), 0.3)
		"m_led_on": return flat(Color(0.1, 0.3, 0.12), 0.3, 0, 2.4, Color(0.35, 1.0, 0.45))
		"m_matrix": return flat(Color(0.035, 0.10, 0.055), 0.35)
		"m_matrix_on": return flat(Color(0.2, 0.7, 0.35), 0.35, 0, 1.9, Color(0.30, 1.0, 0.50))
		"m_col0", "m_col1", "m_col2", "m_col3": return flat([Color(0.03, 0.26, 0.11), Color(0.34, 0.03, 0.025), Color(0.03, 0.09, 0.36), Color(0.42, 0.30, 0.03)][n.substr(5).to_int()], 0.28)
		"m_dot": return flat(Color(0.3, 0.8, 0.5), 0.3, 0, 2.6, Color(0.35, 1.0, 0.6))
		"m_lamp": return flat(Color(0.10, 0.045, 0.02), 0.2)
		"m_lamp_on": return flat(Color(0.3, 1.0, 0.4), 0.2, 0, 3.4, Color(0.25, 1.0, 0.4))
		"m_beacon": return flat(Color(0.28, 0.02, 0.015), 0.15)
		"m_bulb": return flat(Color(0.55, 0.52, 0.46), 0.2)
		"m_liquid": return flat(Color(0.16, 0.08, 0.03), 0.05)
		"m_lens": var m := flat(Color(0.9, 0.95, 1.0, 0.18), 0.03); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; return m
		"m_filament": return flat(Color(1, 0.9, 0.7), 0.4)
		"m_violet": return flat(Color(0.12, 0.08, 0.2), 0.2)
		"m_cateye": return flat(Color(0.45, 0.50, 0.10), 0.08, 0, 0.25, Color(0.6, 0.8, 0.2))
		"m_star": return flat(Color(0.42, 0.48, 0.36), 0.8)
		"m_pin": return flat(Color.WHITE, 0.3, 0, 1.6, Color(0.9, 0.95, 1.0))
		"m_balloon": return flat(Color(0.75, 0.10, 0.12), 0.12)
		"m_shade": return flat(Color(0.8, 0.62, 0.40), 0.9, 0, 1.6, Color(1.0, 0.70, 0.36))
		"m_liftcall": return flat(Color(0.5, 0.45, 0.3), 0.3, 0, 0.7, Color(1.0, 0.75, 0.35))
		"m_mirror": return flat(Color(0.16, 0.18, 0.20), 0.05, 0.9)
		"m_radiodial": var m := flat(Color(0.50, 0.47, 0.40), 0.2); m.albedo_texture = load(TEX + "radio_dial.png"); m.emission_texture = m.albedo_texture; m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; return m # tools/radio_dial.py
	if n.begins_with("m_disp"):
		return flat(Color(0.010, 0.014, 0.012), 0.12)
	return flat(Color(0.05, 0.05, 0.06), 0.4)

## Give every surface under this node its game material.
static func dress(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var only_hit := true
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var n := src.resource_name if src else ""
			mi.set_surface_override_material(i, get_mat(n))
			only_hit = only_hit and n == "m_hit"
			if n in ["glass", "water", "m_lens"]:
				mi.set_meta("clear", true)
		if only_hit:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Swap one named material on one node, leaving other nodes that share it alone.
static func swap(node: Node3D, from: String, to: Material) -> void:
	for mi: MeshInstance3D in ([node] if node is MeshInstance3D else []) + node.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			if src and src.resource_name == from:
				mi.set_surface_override_material(i, to)
