extends Node
## Bakes the room for light that bounces, and keeps it: godot --path game res://tests/voxels.tscn
## Run again after the big shapes or colours of the room change.
const LOOSE := ["chair", "rug", "cat", "fish", "plant", "doormat", "mat", "hatch", "door_leaf", "receiver", "coat", "beacon", "glass"]
func _ready() -> void:
	var g := GameRules.new(); g.start(); var room := Room.new(); add_child(room); room.build(g); await get_tree().process_frame
	var gi := VoxelGI.new(); gi.size = Vector3(4.8, 2.9, 4.4); gi.position = Vector3(0, 1.3, 0); gi.subdiv = VoxelGI.SUBDIV_128; room.add_child(gi); var swap := {}; var count := 0
	for part: String in Room.PARTS:
		var a := room.get_node("A_" + part)
		for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
			var p: Node = mi; var loose := false
			while p != a: loose = loose or LOOSE.any(func(l): return String(p.name).begins_with(l)); p = p.get_parent()
			mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED if loose or mi.get_aabb().size.length() < 0.12 else GeometryInstance3D.GI_MODE_STATIC
			if mi.gi_mode == GeometryInstance3D.GI_MODE_DISABLED: continue
			count += 1
			for i in mi.mesh.get_surface_count(): # the voxel maker only understands plain materials
				var m := mi.get_surface_override_material(i)
				if m is ShaderMaterial:
					if not swap.has(m):
						var s := StandardMaterial3D.new(); var t = m.get_shader_parameter("col_map"); if t: var im: Image = t.get_image(); im.decompress(); im.clear_mipmaps(); im.resize(256, 256, Image.INTERPOLATE_TRILINEAR); s.albedo_texture = ImageTexture.create_from_image(im)
						else: s.albedo_color = Color(0.02, 0.03, 0.025)
						swap[m] = s
					mi.set_surface_override_material(i, swap[m])
	print("baking ", count, " things"); gi.bake(room); var d: VoxelGIData = gi.data
	d.interior = false; d.energy = 1.6; d.dynamic_range = 4.0; d.propagation = 0.6; d.bias = 2.5; d.normal_bias = 2.5; d.use_two_bounces = true
	DirAccess.make_dir_recursive_absolute("res://assets/light"); print("saved ", ResourceSaver.save(d, "res://assets/light/room_voxels.res", ResourceSaver.FLAG_COMPRESS), "  ", d.get_octree_size()); get_tree().quit()
