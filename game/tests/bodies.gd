extends SceneTree
## Does anybody walk or stand inside the furniture? Plays all endings without a picture and measures the hips, chest, head, knees and feet of everybody in view against the solid things of the room,
## the chair, the leaf of the door, the doors of the lift, and (for people who walk) the furniture of the place behind the door.
## bash tools/gd.sh --headless --fixed-fps 30 --disable-vsync --script res://tests/bodies.gd -- --fresh [only=a,b] [all=1: also what no camera sees]
const POINTS := ["hips", "spine_03", "head", "calf_l", "calf_r", "foot_l", "foot_r"]
const NAMES := {5: "ceiling", 9: "desk", 10: "monitor", 11: "side desk", 12: "shelf", 13: "machine", 14: "locker"}
const DEEP := 0.045 ## metres a joint may be inside a thing: clothes and flesh round it are soft, boxes are a little larger than what stands in them
var found := {} # id -> { "guard / knee in desk": [frames, first, deepest] }
func _init() -> void: run.call_deferred()
static func deep(x: Transform3D, half: Vector3, p: Vector3) -> float: var q := (x.affine_inverse() * p).abs(); return minf(half.x - q.x, minf(half.y - q.y, half.z - q.z))
func run() -> void:
	Store.ephemeral = true; var only := PackedStringArray(); var every := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="): only = a.substr(5).split(",")
		if a == "all=1": every = true
	var m: Node = load("res://main.tscn").instantiate(); m.testing = true; root.add_child(m)
	while m.mode == m.LOADING: await process_frame
	AudioServer.set_bus_mute(0, true); m.tuning = false; m._quality(1); m.title.leave(); m.begin(); for i in 30: await process_frame
	var room: Room = m.room; var fixed := []; var n := 0
	for b in room.get_children():
		if not (b is StaticBody3D): continue
		if n > 4 and n != 5 or n in [3]: fixed.append([NAMES.get(n, "wall"), b, (b.get_child(0) as CollisionShape3D).shape.size / 2.0])
		n += 1
	var leaf: Node3D = null
	for b in room.n.door_leaf.get_children(): if b is StaticBody3D: leaf = b.get_child(0)
	var bad := 0; var played := 0
	for e: Dictionary in GameRules._Endings.LIST:
		var id: String = e.id; if only.size() and id not in only: continue
		m.g.save = {}; m.g.reset(); m.begin(); await process_frame; m.g.tick(Walkthroughs.lead_in(id))
		for step: Dictionary in Walkthroughs.compile(id, m.g):
			if m.g.state.over and step.verb != "start": break
			if step.run.call(): break
		var f := 0; var hits := {}; var own := {}
		while m.mode == m.SCENE and f < 1500:
			f += 1; await process_frame
			if f % 2: continue
			var cam := root.get_viewport().get_camera_3d(); var things := fixed.duplicate()
			if leaf: things.append(["door", leaf, (leaf as CollisionShape3D).shape.size / 2.0])
			things.append(["chair", room.n.chair, Vector3(0.21, 0.06, 0.21), Vector3(0, 0.46, 0)])
			for s: String in ["lift_l", "lift_r"]:
				var v: MeshInstance3D = room.n[s] if room.n[s] is MeshInstance3D else null
				if v: var bb := v.get_aabb(); things.append(["lift door", v, (bb.size / 2.0).max(Vector3.ONE * 0.05), bb.get_center()])
			for p: Person in _people(m):
				if not p.is_visible_in_tree() or p.sk == null or (p == room.body and not every): continue # (your own body: only mirrors see it)
				var node := String(p.sm.get_current_node()) if p.sm else ""; var seated := node.begins_with("sit") or node == "stand_up"
				for b: String in POINTS:
					if p.sk.find_bone(b) < 0: continue
					var at: Vector3 = p.bone_at(b); if not at.is_finite() or at.y < -0.5: continue
					if not every and (cam == null or not cam.is_position_in_frustum(at)): continue
					for t: Array in things:
						if seated and t[0] in ["chair", "desk"] and b != "head" and b != "spine_03": continue
						var x: Transform3D = (t[1] as Node3D).global_transform; if t.size() > 3: x = x.translated_local(t[3])
						var d := deep(x.orthonormalized(), t[2], at); if d > DEEP: _hit(hits, "%s %s in %s" % [_name(p), b, t[0]], f, d)
					if p.vel.length() > 0.15:
						for h: StaticBody3D in m.find_children("hard", "StaticBody3D", true, false): # (furniture)
							if _of_somebody(h): continue
							for o in h.get_shape_owners():
								var z: Vector3 = (h.shape_owner_get_shape(o, 0) as BoxShape3D).size
								if (absf(z.x - 0.66) < 0.05 and absf(z.y - 1.49) < 0.12 and z.z < 0.36) or z.y < 0.36 and z.x < 0.26 or (absf(z.y - 0.85) < 0.08 and absf(z.x - 0.43) < 0.05): continue # (where somebody of this place stood or sat in the beginning)
								var k := [p, h, o]; var d := deep(h.global_transform * h.shape_owner_get_transform(o), (h.shape_owner_get_shape(o, 0) as BoxShape3D).size / 2.0, at)
								if d <= DEEP: continue
								if f < 6 or own.has([p.get_instance_id(), h.get_instance_id(), o]): own[[p.get_instance_id(), h.get_instance_id(), o]] = true; continue
								_hit(hits, "%s %s in furniture %.2v of %s" % [_name(p), b, h.shape_owner_get_transform(o).origin, "%s size %.2v" % [h.get_path(), (h.shape_owner_get_shape(o, 0) as BoxShape3D).size]], f, d)
		if m.mode == m.SCENE: m.stage.skip()
		for i in 6: await process_frame
		played += 1; var out := []
		for k: String in hits: if hits[k][0] >= 3: out.append("%s: %d x, from %.1f s, %d cm" % [k, hits[k][0], hits[k][1] / 30.0, roundi(hits[k][2] * 100)])
		if out.is_empty(): print("ok ", id); continue
		bad += 1; print("!! ", id)
		for l: String in out: print("     ", l)
	print("BODIES ", "PASS" if bad == 0 else "FAIL", "  %d endings played, %d with somebody inside a thing" % [played, bad]); quit(1 if bad else 0)
func _of_somebody(n: Node) -> bool:
	var x := n.get_parent()
	while x:
		if x is Person: return true
		x = x.get_parent()
	return false
func _name(p: Person) -> String: return p.kind if p.kind else String(p.name)
func _hit(h: Dictionary, k: String, f: int, d: float) -> void:
	if not h.has(k): h[k] = [0, f, 0.0]
	h[k][0] += 1; h[k][2] = maxf(h[k][2], d)
func _people(under: Node) -> Array:
	var out := []; var todo := [under]
	while todo:
		var x: Node = todo.pop_back(); if x is Person: out.append(x)
		todo.append_array(x.get_children())
	return out
