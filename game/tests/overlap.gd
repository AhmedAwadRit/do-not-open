extends SceneTree
## What stands inside something else in the guard room, and what hangs in the air? Writes every visible shape of the room to a file, then tools/overlap.py measures and prints a table.
## bash tools/gd.sh --headless --script res://tests/overlap.gd -- --fresh [pose=0,0.5,1] [only=monitor,console] [all=1: allowed ones too]
## pose: how far everything that moves is open: covers, painting, safe, lift, locker, fuse box, vent, drawers.
func _init() -> void: run.call_deferred()
func run() -> void:
	Store.ephemeral = true; var poses := [0.0, 0.5, 1.0]; var more := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pose="): poses = Array(a.substr(5).split_floats(","))
		elif not a.begins_with("--"): more.append(a)
	var m: Node = load("res://main.tscn").instantiate(); m.testing = true; root.add_child(m)
	while m.mode == m.LOADING: await process_frame
	AudioServer.set_bus_mute(0, true); m.tuning = false; m._quality(0); m.title.leave(); m.begin(); for i in 10: await process_frame
	var room: Room = m.room; m.set_process(false); m.set_physics_process(false); room.set_process(false)
	var dir := ProjectSettings.globalize_path("user://overlap"); DirAccess.make_dir_recursive_absolute(dir); var files := PackedStringArray()
	for p: float in poses:
		_pose(m, room, p); var f := "%s/pose_%d" % [dir, roundi(p * 100)]; _write(room, f); files.append(f)
	var out := []; var code := OS.execute("python", PackedStringArray([ProjectSettings.globalize_path("res://").path_join("../tools/overlap.py")]) + files + more, out, true)
	print("\n".join(out)); quit(code)

func _pose(m: Node, room: Room, p: float) -> void:
	var s: Dictionary = m.g.state; var open := p > 0.0; s.power.lift = true
	s.painting = open; s.safe.open = open; s.fuse_open = open; s.locker.open = open; s.vent = open; s.memo_up = open; s.cover = open; s.flap = open; s.shutter = open; s.mat_up = open; s.axe_glass = not open
	for i in [1, 2]: s.drawer[i] = open
	s.drawer[3] = 4 if open else 0
	for id: String in Desk.IDS: s.panels[id] = 1.0 if open else 0.0
	var full := {painting = 1.95, safe = 1.9, fusedoor = 2.3, locker = 1.85, vent = 1.45, memo = 1.9, cover = 1.95, flap = 1.9, shutter = 1.0, mat = -1.15, dr1 = 0.3, dr2 = 0.3, dr3 = 0.3, lift = 1.0}
	for k: String in full: room.k[k] = full[k] * p
	room.desk.jobs.clear(); for id: String in Desk.IDS: room.desk.pose[id] = p
	room.desk.screws = 1.0 if open else 0.0; room.lift_force = p; room.sync(0.0, m.you.cam); room.door_angle = 0.0

func _write(room: Room, f: String) -> void:
	var names := []; var F := FileAccess.open(f + ".bin", FileAccess.WRITE); var figures := [room.body, room.figure]
	for mi: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.mesh == null or figures.any(func(p: Node) -> bool: return p.is_ancestor_of(mi)): continue
		for k in mi.mesh.get_surface_count():
			if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).surface_get_primitive_type(k) != Mesh.PRIMITIVE_TRIANGLES: continue
			var a := mi.mesh.surface_get_arrays(k); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size()))
			var mat := mi.mesh.surface_get_material(k); v = mi.global_transform * v; var name_ := String(mi.name); var kit := "" # a thing that lies about is called by its place; what came in one model is one assembly
			var o: Node = mi
			while o != room:
				if String(o.name).begins_with("P_"): name_ = String(o.name); kit = name_
				if String(o.name).begins_with("A_") and kit == "": kit = String(o.name).substr(2)
				o = o.get_parent()
			names.append({name = name_, kit = kit if kit else name_, mat = mat.resource_name if mat else "", v = v.size(), i = ix.size()}); F.store_buffer(v.to_byte_array()); F.store_buffer(ix.to_byte_array())
	F.close(); var J := FileAccess.open(f + ".json", FileAccess.WRITE); J.store_string(JSON.stringify(names)); J.close()
