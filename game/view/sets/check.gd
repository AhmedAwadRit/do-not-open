extends SceneTree
## Builds every place without a window and says what it costs. Finds errors that only show when the code runs.
## bash tools/gd.sh --headless --script res://view/sets/check.gd [-- q=2 top letters kind kind ...]
## cold: the first time, with reading from disk. again: the second time. step: the longest piece of work between two rests when it is built slowly.
## Triangles are those drawn from where the player stands, with the simpler copies the engine picks at 1080 lines (all = their number without them).
func _init() -> void: go.call_deferred()
func go() -> void:
	var g := GameRules.new(); g.reset(); var room := Room.new(); root.add_child(room); room.build(g); await process_frame
	var list := []; var top := false; var letters := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("q="): Chamber.quality = a.substr(2).to_int(); Chamber.shadows = Chamber.quality
		elif a == "top": top = true
		elif a == "letters": letters = true
		else: list.append(a)
	if list.is_empty(): list = Chamber.kinds()
	var worst := 0; var over := 0; var slow := 0; var lng := 0; var limit := 120000 if Chamber.quality == 0 else 250000
	for kind: String in list:
		var c := fresh(room); var t := Time.get_ticks_usec(); c.build(kind, room); var cold := int((Time.get_ticks_usec() - t) / 1000.0); c.free(); await process_frame
		c = fresh(room); t = Time.get_ticks_usec(); c.build(kind, room); var warm := int((Time.get_ticks_usec() - t) / 1000.0); c.free(); await process_frame
		c = fresh(room); var step := 0.0; c.build_slowly(kind, room, 0.001)
		while not c.made: await process_frame; step = maxf(step, c.longest)
		step = maxf(step, c.longest) / 1000.0
		for i in 60: c.update(0.12)
		var who := {}; var n := cost(c, who); worst = maxi(worst, n[0]); slow = maxi(slow, int(step)); var bad: String = ("  TOO MANY TRIANGLES" if n[0] > limit else "") + ("  TOO MANY LIGHTS" if n[1] > 8 else "") + ("  LONG STEP" if step > 30 else ""); over += int(n[0] > limit or n[1] > 8); lng += int(step > 30)
		print("@ %-12s cold %5d ms  again %4d ms  step %5.1f ms  %6d tris (all %6d)  %d lights  %d with shadows  %4d meshes%s" % [kind, cold, warm, step, n[0], n[4], n[1], n[2], n[3], bad]); if top: var k := who.keys(); k.sort_custom(func(a, b): return who[a] > who[b]); print("    ", ", ".join(k.slice(0, 9).map(func(q): return "%s %dk" % [q, who[q] / 1000])))
		if letters: wide(c, kind)
		c.free(); await process_frame
	print("SETS %s  quality %d, %d kinds, most triangles %d, %d over the limit of triangles or lights; longest step %d ms, %d places with a step over 30 ms (this depends on what else the PC is doing)" % ["PASS" if over == 0 else "FAIL", Chamber.quality, list.size(), worst, over, slow, lng])
	if Chamber.props: Chamber.props.free(); Chamber.props = null
	Chamber.mats.clear(); Mats.cache.clear(); room.free(); quit(0)
func fresh(room: Room) -> Chamber: var c := Chamber.new(); c.room = room; root.add_child(c); c.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 2.10)); return c
## [triangles as drawn, lights, lights with shadows, things drawn, all triangles]; who: triangles by name
static func cost(c: Node3D, who := {}) -> Array:
	var tr := 0; var li := 0; var sh := 0; var n := 0; var whole := 0; var eye := c.to_global(Vector3(0, 1.55, 1.08))
	for o in c.find_children("*", "", true, false):
		if o is Light3D and o.visible: li += 1; sh += int(o.shadow_enabled)
		elif o is GeometryInstance3D and o.is_visible_in_tree():
			var m: Mesh = o.mesh if o is MeshInstance3D else o.multimesh.mesh if o is MultiMeshInstance3D and o.multimesh else null; if m == null: continue
			var k: int = o.multimesh.instance_count if o is MultiMeshInstance3D else 1; var bb: AABB = o.global_transform * o.get_aabb(); var near := eye.clamp(bb.position, bb.end); var sc: float = o.global_transform.basis.get_scale().length() / sqrt(3.0)
			var q := drawn(m, sc * o.lod_bias / maxf(0.01, eye.distance_to(near))); n += 1; tr += q[0] * k; whole += q[1] * k; var nm := String(o.name).rstrip("0123456789@"); if nm.begins_with("@") or nm == "": nm = m.get_class() + "<" + String(o.get_parent().name).rstrip("0123456789@")
			who[nm] = who.get(nm, 0) + q[0] * k
	return [tr, li, sh, n, whole]
static var known := {}
## the engine's own choice of a simpler copy: one whose edges are shorter than the threshold on the screen
static func drawn(m: Mesh, k: float) -> Array:
	if not known.has(m):
		var a := []
		for s in m.get_surface_count():
			var ar: bool = m is ArrayMesh; var full: int = ((m as ArrayMesh).surface_get_array_index_len(s) if (m as ArrayMesh).surface_get_array_index_len(s) else (m as ArrayMesh).surface_get_array_len(s)) if ar else m.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size(); var ls := []
			if ar: for l: Dictionary in RenderingServer.mesh_get_surface(m.get_rid(), s).get("lods", []): ls.append([l.edge_length, l.index_data.size() / (2 if (m as ArrayMesh).surface_get_array_len(s) <= 65536 else 4)])
			a.append([full, ls])
		known[m] = a
	var n := 0; var all := 0; var limit: float = [4.0, 2.0, 1.0, 1.0][Chamber.quality] / 1920.0 * 2.0 * tan(deg_to_rad(33.0)) * 16.0 / 9.0
	for s: Array in known[m]:
		var pick: int = s[0]
		for l: Array in s[1]:
			if l[0] * k > limit: break
			pick = l[1]
		n += pick / 3; all += s[0] / 3
	return [n, all]
## letters: writing that is wider or higher than the board or paper it stands on.
func wide(c: Chamber, kind: String) -> void:
	var boxes := []
	for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
		var z := Vector3.ZERO
		if m.mesh is BoxMesh: z = m.mesh.size
		elif m.mesh is QuadMesh: z = Vector3(m.mesh.size.x, m.mesh.size.y, 0.0)
		if z != Vector3.ZERO: boxes.append([m.global_transform, z / 2.0])
	for l: Label3D in c.find_children("*", "Label3D", true, false):
		if l.text.strip_edges() == "" or not l.is_visible_in_tree(): continue
		var q := Place.span(l); var x0 := -q.x / 2.0 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else (0.0 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT else -q.x); var mid := l.global_transform * Vector3(x0 + q.x / 2.0, 0, 0); var best := []; var size := INF
		for b: Array in boxes:
			var p: Vector3 = (b[0] as Transform3D).affine_inverse() * mid; var h: Vector3 = b[1]
			if absf(p.x) > h.x + 0.02 or absf(p.y) > h.y + 0.02 or absf(p.z) > h.z + 0.02: continue
			var f := h.x * h.y + h.y * h.z + h.x * h.z; if f < size: size = f; best = b
		if best.is_empty(): continue
		var h2: Vector3 = best[1]; var thin := h2.min_axis_index(); var by := 0.0; var inv := (best[0] as Transform3D).affine_inverse()
		for e: Vector2 in [Vector2(x0, 0.36 * l.font_size * l.pixel_size), Vector2(x0 + q.x, -0.36 * l.font_size * l.pixel_size)]:
			var p: Vector3 = inv * (l.global_transform * Vector3(e.x, e.y, 0)); for ax in 3: if ax != thin: by = maxf(by, absf(p[ax]) - h2[ax])
		if by > 0.002: print("    WIDE %s: '%s' stands out by %.0f mm" % [kind, l.text.replace("\n", " / ").left(50), by * 1000.0])
