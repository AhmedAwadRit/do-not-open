extends SceneTree
## Plays the way to every ending in the real room and asks before each step: can a person stand somewhere and point at that? With the covers on.
## No picture, no sound: the models, the touch areas and the rules.
## bash tools/gd.sh --headless --script res://tests/reach.gd [-- only=ID,ID] [covers=0]
const Rules := preload("res://core/game.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Book := preload("res://core/endings.gd")
const WHOLE := ["safe", "radio", "thermostat", "locker", "terminal", "cctv", "screen"] ## the argument is a number you dial or type, not a part you point at

var g: Rules
var room: Room
var you: Player
var feet: Array[Vector3] = []
var known := {} ## "spot arg" -> where it worked last time
var lost := {} ## "spot arg" -> the first ending that needs it
var seen := {}


func _initialize() -> void:
	var only: PackedStringArray = []
	var covers := true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="): only = a.substr(5).split(",")
		if a == "covers=0": covers = false
	Engine.physics_ticks_per_second = 240
	await process_frame # before that nothing is in the tree and has no place
	g = Rules.new()
	g.panels = covers
	g.reset()
	room = Room.new(); root.add_child(room); room.build(g)
	you = Player.new(); root.add_child(you); you.build(room, g)
	await settle()
	stand()
	var wrong := 0
	var done := 0
	for e: Dictionary in Book.LIST:
		if only.size() and e.id not in only: continue
		var end := await play(e.id)
		done += 1
		if done % 20 == 0: print("  .. ", done, " endings, ", lost.size(), " things out of reach, ", Time.get_ticks_msec() / 1000, " s")
		if end != e.id: wrong += 1; print("  !!  ", e.id, ": ", end)
	if only.is_empty(): await finds(covers)
	for k: String in lost: print("  !!  nobody can point at %s (%s)" % [k, lost[k]])
	print("REACH %s  %d places to stand, %d things pointed at, %d out of reach, %d endings not reached" % ["PASS" if lost.is_empty() and wrong == 0 else "FAIL", feet.size(), seen.size(), lost.size(), wrong])
	quit(1 if wrong or lost.size() else 0)


## What finds.gd puts in the room is no part of any ending. With the covers off none of it may be there.
func finds(covers: bool) -> void:
	g.save = Rules.new().save
	g.start(); room.reset(); g.tick(21.0); g.state.parcel_at = g.state.t; await settle()
	var all := [["cards", ""], ["calendar", ""], ["phonecard", ""], ["p_parcel", ""]]
	for b: String in room.finds.BINDERS: all.append(["binders", b if room.n.has("binder_0") else ""])
	for q: Array in all:
		var key := ("%s %s" % q).strip_edges(); seen[key] = true
		if reach(q[0], q[1], key) != covers: lost[key] = "to find" + why(q[0], q[1]) if covers else "it is there without the covers"


func settle() -> void:
	for i in 24: room.sync(0.1, you.cam) # never more at once than main.gd allows: things swing
	await physics_frame
	await physics_frame


## Every place on the floor where the player's body fits.
func stand() -> void:
	var space := root.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new(); var c := CylinderShape3D.new(); c.radius = 0.19; c.height = 1.2; q.shape = c; q.collision_mask = Room.L_WORLD
	for i in 27:
		for j in 26:
			var p := Vector3(-1.95 + i * 0.15, 0, -1.9 + j * 0.15); q.transform = Transform3D(Basis(), p + Vector3(0, 0.75, 0))
			if p.z <= 1.86 and space.intersect_shape(q, 1).is_empty(): feet.append(p)


func play(id: String) -> String:
	g.save = Rules.new().save
	g.start(); room.reset()
	g.tick(Walks.lead_in(id))
	for step in Walks.compile(id, g):
		if g.state.over and step.verb != "start": break
		if step.verb in ["do", "press"] and not g.state.over: await check(id, step.rest)
		var problem: String = step.run.call()
		if problem != "": return "at \"%s\": %s" % [step.label, problem]
	return g.state.over if g.state.over else "no ending"


func check(ending: String, what: String) -> void:
	var words := what.split(" "); var spot := words[0]; var s := g.state
	if g._World.spots.get(spot, {}).get("global", false) or s.hiding or s.peeping or not g.visible(spot) or s.reading != null or s.menu != null: return
	var parts := [""]
	if words.size() == 2 and spot not in WHOLE: parts = Array(words[1].split(",")) if spot == "pattern" else [str(signi(words[1].to_int()))] if spot == "year" else [words[1]]
	await settle()
	for part: String in parts:
		var key := (spot + " " + part).strip_edges() + (" (small)" if s.small else "")
		seen[key] = true
		if lost.has(key) or reach(spot, part, key): continue
		lost[key] = ending + ", the clock says " + g.clock() + why(spot, part)


func reach(spot: String, part: String, key: String) -> bool:
	var areas: Array = room.spot_areas.get(spot, []).filter(func(a: Area3D) -> bool: return a.collision_layer != 0 and (part == "" or (a.has_meta("arg") and str(a.get_meta("arg")) == part)))
	var eyes: Array = [0.075] if g.state.small else [Player.EYE, Player.LOW] if g._World.spots.get(spot, {}).get("low", false) else [Player.EYE] # for low things you go down on your heels
	you.focus_id = ""
	for a: Area3D in areas:
		var cs: CollisionShape3D = a.get_child(0); var size: Vector3 = cs.shape.size; var at: Array[Vector3] = []
		for o in [Vector3.ZERO, Vector3(0.35, 0, 0), Vector3(-0.35, 0, 0), Vector3(0, 0.35, 0), Vector3(0, -0.35, 0), Vector3(0.35, 0.35, 0), Vector3(-0.35, -0.35, 0), Vector3(0, 0, 0.35), Vector3(0, 0, -0.35)]: at.append(cs.global_transform * (size * o))
		var from := feet.duplicate(); from.sort_custom(func(p: Vector3, q: Vector3) -> bool: return p.distance_squared_to(at[0]) < q.distance_squared_to(at[0]))
		if known.has(key): from.push_front(known[key])
		for p: Vector3 in from:
			if p.distance_to(Vector3(at[0].x, 0, at[0].z)) > 1.9: break
			for t: Vector3 in at:
				for eye: float in eyes: if hits(p + Vector3(0, eye, 0), t, spot, part): known[key] = p; return true
	if part != "" and (Player.VIEWS.has(spot) or Player.DESK.has(spot)): # leaned in
		var was := you.cam.global_transform
		if reach(spot, "", spot) and you.focus(spot):
			for a: Area3D in areas:
				if hits(you.focus_xf.origin, (a.get_child(0) as Node3D).global_position, spot, part): you.focus_id = ""; return true
		you.focus_id = ""; you.cam.global_transform = was
	return false


## For the report: where the thing is and what is in front of it from the nearest place to stand.
func why(spot: String, part: String) -> String:
	var out := ""
	for a: Area3D in room.spot_areas.get(spot, []):
		if part != "" and not (a.has_meta("arg") and str(a.get_meta("arg")) == part): continue
		var cs: CollisionShape3D = a.get_child(0); var at := cs.global_position; var best := Vector3.INF; var o: Node3D = a.get_meta("node")
		for p in feet: if p.distance_squared_to(Vector3(at.x, 0, at.z)) < best.distance_squared_to(Vector3(at.x, 0, at.z)): best = p
		out += "\n        %s at %.2v size %.2v layer %d shown %s, stand %.2v" % [o.name, at, cs.shape.size, a.collision_layer, o.is_visible_in_tree(), best]
		if best == Vector3.INF: continue
		var eye := best + Vector3(0, 0.075 if g.state.small else Player.EYE, 0); hits(eye, at, spot, part); var h := you.seen
		var q := PhysicsRayQueryParameters3D.create(eye, at, Room.L_WORLD); var w := root.get_world_3d().direct_space_state.intersect_ray(q)
		out += ", there one points at %s %s at %.2f m of %.2f, wall %s" % [h.get("id"), h.get("arg"), h.get("dist", -1.0), eye.distance_to(at), "%s at %.2f" % [w.collider.name, eye.distance_to(w.position)] if w else "none"]
	return out if out else " (no touch area)"


func hits(eye: Vector3, at: Vector3, spot: String, part: String) -> bool:
	var d := at - eye
	if d.length() < 0.02: return false
	you.cam.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.normalized().y) < 0.999 else Vector3.BACK), eye); you.aim = Vector2(0.5, 0.5)
	var h := you.pick()
	return h.get("id") == spot and h.near and (part == "" or str(h.arg) == part)
