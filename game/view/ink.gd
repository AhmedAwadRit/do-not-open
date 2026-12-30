class_name Ink
extends RefCounted
## Everything the last four guards wrote. It is all there from the start; you just cannot see it.

var list := [] ## {id, node}
var strength := 0.0
var all := 0.0
var light: SpotLight3D

func build(room: Room, cam: Camera3D) -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/uv.json"))
	var sh: Shader = load("res://shaders/uv.gdshader"); var tex: Texture2D = load("res://assets/tex/uv.png")
	var G := Color(0.30, 1.0, 0.55); var Y := Color(0.93, 1.0, 0.25); var C := Color(0.25, 0.92, 1.0); var O := Color(1.0, 0.52, 0.18)
	var put := func(piece: String, id: String, col: Color, parent: Node3D, xf: Transform3D, scale := 1.0) -> MeshInstance3D:
		var r: Array = map[piece]; var q := QuadMesh.new(); q.size = Vector2(r[4], r[5]) * scale
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("atlas", tex); m.set_shader_parameter("rect", Vector4(r[0], r[1], r[2], r[3])); m.set_shader_parameter("ink", col); m.render_priority = 2
		var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi); mi.transform = xf; list.append({id = id, node = mi})
		return mi
	var wall := func(side: String, along: float, y: float, tilt := 0.0, off := 0.022) -> Transform3D:
		var yaw: float = {N = 0.0, S = PI, E = -PI / 2, W = PI / 2}[side]
		var at: Vector3 = {N = Vector3(along, y, -2 + off), S = Vector3(along, y, 2 - off), E = Vector3(2.2 - off, y, along), W = Vector3(-2.2 + off, y, along)}[side]
		return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt), at)
	var flat := func(at: Vector3, yaw := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI / 2), at)
	put.call("first", "first", Y, room, wall.call("S", 0.86, 0.66, 0.05)); put.call("second", "second", C, room, Transform3D(Basis(Vector3.UP, PI), Vector3(1.88, 1.30, 0.158)))
	var ch: AABB = room._aabb(room.n.chair_seat); put.call("third", "third", O, room.n.chair_seat, Transform3D(Basis(), Vector3(0, ch.end.y - 0.19, ch.end.z + 0.006)), 0.85)
	put.call("fourth", "fourth", G, room, flat.call(Vector3(room.n.hatch.position.x, 0.012, room.n.hatch.position.z + 0.40), 0.12))
	put.call("phone", "phone", G, room, wall.call("E", -1.02, 1.12, -0.03)); put.call("safe", "safe", C, room, wall.call("E", -0.34, 0.98, 0.02)); put.call("hollow", "hollow", Y, room, Transform3D(room.n.hollow.global_basis, room.n.hollow.global_position + room.n.hollow.global_basis.z * 0.03))
	var mp: Vector3 = room.n.mirror.global_position; put.call("mirror", "mirror", Y, room, Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-2.2 + 0.05, mp.y, mp.z)), 0.8)
	put.call("vend", "vend", Y, room.n.vend_uv, Transform3D(Basis(), Vector3(0, 0, 0.004)), 0.8); put.call("door", "door", G, room.n.door_leaf, Transform3D(Basis(), Vector3(0.53, 1.40, 0.075)), 0.9); put.call("door2", "door2", C, room.n.door_leaf, Transform3D(Basis(Vector3.BACK, 0.03), Vector3(0.53, 0.60, 0.075)))
	var pad := func(u: float, v: float, w: float) -> Transform3D: var d := Room.desk_at(u, v, w); return Transform3D(d.basis * Basis(Vector3.RIGHT, -PI / 2), d.origin)
	for k in [7, 2, 5, 8]:
		var bb := room._aabb(room.n["key_%d" % k]); var p: Vector3 = room.n["key_%d" % k].global_transform * Vector3(bb.get_center().x, bb.end.y + 0.0015, bb.get_center().z); put.call("finger%d" % k, "keypad", G, room, Transform3D(pad.call(0, 0, 0).basis, p), 0.45)
	var kp: Vector3 = room.n.key_0.global_position; put.call("keypad2", "keypad2", C, room, Transform3D(pad.call(0, 0, 0).basis, kp + pad.call(0, 0, 0).basis * Vector3(0.20, 0.01, 0.02)), 0.5)
	put.call("ceiling", "ceiling", O, room, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(-1.05, 2.592, 0.62))); put.call("lift", "lift", O, room, wall.call("W", -1.02, 1.93, 0.02, 0.03)); put.call("window", "window", G, room, wall.call("S", 1.30, 1.98, -0.02)); put.call("paper", "paper", Y, room, wall.call("N", 0.95, 2.02, 0.03)); put.call("behind", "behind", C, room, wall.call("S", -0.92, 1.95, 0.04))
	# one set of bare footprints, from the door to the lift. None going back.
	for i in 11:
		var t := i / 10.0; var p := Vector3(0.05, 0.008, 1.72).lerp(Vector3(-1.95, 0.008, 0.84), t); var yaw := Vector2(-2.0, -0.9).angle_to(Vector2(0, -1)); var side := Vector3(0.45, 0, -0.9).normalized() * (0.075 if i % 2 else -0.075)
		put.call("steps", "steps", C, room, Transform3D(Basis(Vector3.UP, yaw + 0.08 * sin(i * 3.0)) * Basis(Vector3.RIGHT, -PI / 2) * Basis().scaled(Vector3(1 if i % 2 else -1, 1, 1)), p + side))
	light = SpotLight3D.new(); light.light_color = Color(0.36, 0.10, 1.0); light.spot_range = 5.0; light.spot_angle = 22.0; light.spot_angle_attenuation = 0.7; light.shadow_enabled = false; light.light_volumetric_fog_energy = 2.2; light.light_specular = 0.4; light.position = Vector3(-0.2, -0.17, -0.45); cam.add_child(light)

func update(g: GameRules, dt: float, cam: Camera3D, on: bool, aim: Vector3) -> void:
	strength += ((1.0 if on else 0.0) - strength) * (1.0 - exp(-dt * 14.0))
	light.light_energy = 7.0 * strength; light.visible = strength > 0.01
	if light.visible: light.look_at(light.global_position + aim)
	var from := light.global_position
	RenderingServer.global_shader_parameter_set("violet_at", Vector4(from.x, from.y, from.z, strength)); RenderingServer.global_shader_parameter_set("violet_dir", Vector4(aim.x, aim.y, aim.z, all))
	if not on: return
	for e: Dictionary in list:
		var to: Vector3 = e.node.global_position - from
		if to.length() < 2.4 and to.normalized().dot(aim) > 0.955 and e.node.is_visible_in_tree(): g.uv_seen(e.id)
