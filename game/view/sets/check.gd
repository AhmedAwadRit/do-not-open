extends SceneTree
## Builds every place without a window and says what it costs. Finds errors that only show when the code runs.
## bash tools/gd.sh --headless --script res://view/sets/check.gd [-- kind kind ...]
func _init() -> void: go.call_deferred()
func go() -> void:
	var g := GameRules.new(); g.reset(); var room := Room.new(); root.add_child(room); room.build(g); await process_frame
	var t := Time.get_ticks_usec(); Chamber.warm(); print("@ warm %d ms" % ((Time.get_ticks_usec() - t) / 1000)); var list := OS.get_cmdline_user_args(); var worst := 0; var over := 0
	for kind: String in (Array(list) if list.size() else Chamber.kinds()):
		var c := Chamber.new(); c.room = room; root.add_child(c); c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10)); t = Time.get_ticks_usec(); c.build(kind, room); var ms := int((Time.get_ticks_usec() - t) / 1000.0)
		for i in 60: c.update(0.12)
		var n := cost(c); worst = maxi(worst, n[0]); var bad: String = ("  TOO MANY TRIANGLES" if n[0] > 250000 else "") + ("  TOO MANY LIGHTS" if n[1] > 8 else "") + ("  SLOW" if ms > 500 else ""); over += int(bad != ""); print("@ %-12s %4d ms  %6d tris  %d lights  %d with shadows  %4d meshes%s" % [kind, ms, n[0], n[1], n[2], n[3], bad]); c.free(); await process_frame
	print("SETS %s  %d kinds, most triangles %d, %d over a limit" % ["PASS" if over == 0 else "FAIL", list.size() if list.size() else Chamber.kinds().size(), worst, over])
	if Chamber.props: Chamber.props.free(); Chamber.props = null
	Chamber.mats.clear(); Mats.cache.clear(); room.free(); quit(0)
static func cost(c: Node) -> Array:
	var tr := 0; var li := 0; var sh := 0; var n := 0
	for o in c.find_children("*", "", true, false):
		if o is Light3D and o.visible and not o.name.begins_with("off"): li += 1; sh += int(o.shadow_enabled)
		elif o is MeshInstance3D and o.mesh and o.is_visible_in_tree(): n += 1; tr += tris(o.mesh)
		elif o is MultiMeshInstance3D and o.multimesh: n += 1; tr += tris(o.multimesh.mesh) * o.multimesh.instance_count
	return [tr, li, sh, n]
static func tris(m: Mesh) -> int:
	var k := 0
	for s in m.get_surface_count():
		if m is ArrayMesh: k += (m.surface_get_array_index_len(s) if m.surface_get_array_index_len(s) else m.surface_get_array_len(s)) / 3
		else: k += m.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size() / 3
	return k
