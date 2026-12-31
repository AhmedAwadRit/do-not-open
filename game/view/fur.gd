class_name Fur
## Grows the cat's coat: the same skin again and again, each a little further out.
const SKINS := 14

static func paint() -> void:
	var fur := ShaderMaterial.new(); fur.shader = load("res://shaders/fur.gdshader")
	var eye := ShaderMaterial.new(); eye.shader = load("res://shaders/cateye.gdshader")
	Mats.cache.merge({m_fur = fur, m_cateye = eye, m_whisker = Mats.flat(Color(0.86, 0.84, 0.78), 0.4)}, true)

static func grow(cat: Node3D, skins := SKINS) -> void:
	for mi: MeshInstance3D in ([cat] if cat is MeshInstance3D else []) + cat.find_children("*", "MeshInstance3D", true, false):
		var src := mi.mesh.surface_get_material(0)
		if src == null or src.resource_name != "m_fur": continue
		for i in skins:
			var o := MeshInstance3D.new(); o.mesh = mi.mesh; o.set_surface_override_material(0, Mats.get_mat("m_fur")); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.set_instance_shader_parameter("layer", (i + 1.0) / skins); o.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			mi.add_child(o)
