extends Node
## Every piece of violet writing, read the way a player reads it: the thing that hides it is moved, the player stands (or sits, hides, shrinks) somewhere they can really be,
## points the lamp, and the rules must hear of it. With the lamp off nothing may show.
## bash tools/gd.sh --resolution 1280x720 --windowed res://tests/ink.tscn -- --fresh --panels [out=DIR] [only=id,id]
var m: Node
var out := ""
var only := []
var bad := 0
## id: where the feet are (x, z), what has to be done first
const FROM := {
	first = [Vector2(0.95, 0.9)], second = [Vector2(1.55, -0.55)], third = [Vector2(0.12, 0.35)], fourth = [Vector2(0.0, 0.35), {rug = true}], phone = [Vector2(1.2, -0.75)], safe = [Vector2(1.2, -0.1)], hollow = [Vector2(-1.1, 0.0)], mirror = [Vector2(-1.3, -0.2)],
	vend = [Vector2(0.75, 0.85)], door = [Vector2(0.0, 0.85)], door2 = [Vector2(0.0, 0.6)], keypad = [Vector2(0.15, -0.72)], keypad2 = [Vector2(0.2, -0.72)], ceiling = [Vector2(-0.5, 0.75)], lift = [Vector2(-1.2, -0.75)], window = [Vector2(1.0, 0.85)], paper = [Vector2(0.75, -0.7)], behind = [Vector2(-0.8, 1.0)], steps = [Vector2(-0.6, 0.6)],
	corners = [Vector2(-0.4, -0.72)], under_mat = [Vector2(0.0, 0.95), {mat_up = true}], founder_back = [Vector2(1.45, -0.05), {painting = true}], locker_in = [Vector2(-1.62, 1.45), {hiding = true}], under_paper = [Vector2(-1.15, 0.38), {thermo = 36.0}], from_chair = [Vector2(0.12, -0.57), {sitting = true}],
	skirting = [Vector2(1.93, -0.52), {small = true}], drawer_side = [Vector2(1.85, -0.62), {drawer3 = true}], array_lid = [Vector2(-0.62, -0.72), {array = true}], coat_peg = [Vector2(-1.35, -0.85), {coataside = true}], own_hand = [Vector2(-0.3, -0.72), {found = 20}],
	under_axe = [Vector2(-0.95, 1.35), {low = true}], under_fuse = [Vector2(-1.55, -0.62), {low = true}], under_shelf = [Vector2(-1.25, -1.05), {low = true}],
}

func _ready() -> void:
	Store.ephemeral = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("only="): only = Array(a.substr(5).split(","))
	m = load("res://main.tscn").instantiate(); m.testing = true; var t0 := Time.get_ticks_msec(); add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	print("loaded in ", Time.get_ticks_msec() - t0, " ms"); m.tuning = false; m._quality(1); await sec(0.4)
	var ink: Ink = m.you.ink; var ids := []
	for e in ink.list: if e.id not in ids: ids.append(e.id)
	for id in FROM: check("%s is on something" % id, ids.has(id))
	for e in ink.list: if e.node.mesh is QuadMesh and e.id not in ["mirror", "keypad"]: check("%s lies on a surface" % e.node.get_meta("piece"), false)
	for id: String in (only if only else FROM.keys()): if ids.has(id): await one(id)
	print("INK ", "ALL GOOD" if bad == 0 else "%d BAD" % bad); get_tree().quit(1 if bad else 0)

func one(id: String) -> void:
	var from: Array = FROM[id]; var does: Dictionary = from[1] if from.size() > 1 else {}
	m.title.leave(); m.begin(); await sec(0.1); m.intro = 0.0; m.black = 0.0; m.black_to = 0.0
	var g: GameRules = m.g; var s: Dictionary = g.state; s.said_at = 0.0; g.give("torch")
	for what: String in does:
		match what:
			"drawer3": s.drawer[3] = 4
			"low": m.low = true
			"array": s.panels.array = 1.0
			"coataside": s.tags.coataside = true
			"found":
				for i in 20: g.save.found[Endings.LIST[i].id] = 1
			_: s[what] = does[what]
	m.room.desk.snap(); s.held = "torch"; s.flash = false; m.you.place(Vector3(from[0].x, 0, from[0].y), 0.0); await sec(1.0)
	var all: Array = m.you.ink.list.filter(func(e): return e.id == id); check("%s can be seen now" % id, all.all(func(e): return e.node.is_visible_in_tree()))
	var hit := false
	for e in all.slice(0, 1) if id in ["steps", "keypad", "corners", "under_paper"] else all:
		look_at(e.node.global_position); await sec(0.9)
		for i in 40: if float(e.held) <= Ink.DWELL: look_at(e.node.global_position); await sec(0.1) # a slow machine gets its time
		hit = hit or float(e.held) > Ink.DWELL
		if out: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/ink_" + id + ".png")
		if e == all[0] and id != "from_chair": var c := await contrast(e); check("%s stands out from what it is written on (%.2f)" % [id, c], c > 0.12)
	check("%s is read from where a player stands (%s)" % [id, ", ".join(all.slice(0, 2).map(func(e): return "%.2f m" % m.you.cam.global_position.distance_to(e.node.global_position)))], hit)
	s.held = null; await sec(0.5); check("%s goes out with the lamp" % id, m.you.ink.strength < 0.02 and all.all(func(e): return e.held == 0.0))
	if id not in ["from_chair", "mirror", "ceiling"]: # the ceiling glows on for a while, like the stars; for the others: light that comes back off a blue wall is blue too: the common torch must not bring it out
		s.flash = true; look_at(all[0].node.global_position); await sec(0.7); await sec(0.6); var still := await contrast(all[0], false); var c := await contrast(all[0])
		if c >= still * 1.5 + 0.02: await sec(0.8); still = await contrast(all[0], false); c = await contrast(all[0]) # a moving shadow can spoil one measurement
		check("%s stays hidden from the torch (%.3f, the room by itself %.3f)" % [id, c, still], c < still * 1.5 + 0.02); s.flash = false
		if out: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/torch_" + id + ".png")
	if not does.is_empty() and "corners" != id:
		var hides := true; s.held = "torch"
		for what: String in does:
			match what:
				"drawer3": s.drawer[3] = 0
				"array": s.panels.array = 0.0
				"coataside": s.tags.coataside = false
				"found": pass
				"low": m.low = false
				"thermo": s.thermo = 19.0
				_: s[what] = false
		if id != "own_hand": await sec(0.2); hides = all.all(func(e): return not e.node.visible)
		if does.has("low"): hides = all.all(func(e): return e.node.global_basis.z.y < -0.9) # it looks at the floor; nobody who stands can see that side
		check("%s is hidden before that" % id, hides)

## The same view with the ink and without it: how much brighter the strokes are, 0 to 1. A place where everything burns out gives 0.
func contrast(e: Dictionary, really := true) -> float: # really = false: how much the picture changes by itself in that time
	var a := await picture(); var had = e.mat.get_shader_parameter("strength"); if really: e.mat.set_shader_parameter("strength", 0.0)
	await sec(0.25); var b := await picture(); e.mat.set_shader_parameter("strength", had if had != null else 1.0)
	var bb: AABB = e.node.mesh.get_aabb(); var k: Vector2 = Vector2(a.get_size()) / m.you.cam.get_viewport().get_visible_rect().size; var r: Rect2 = Rect2(m.you.cam.unproject_position(e.node.global_transform * bb.get_center()) * k, Vector2.ZERO)
	for i in 8: r = r.expand(m.you.cam.unproject_position(e.node.global_transform * bb.get_endpoint(i)) * k)
	r = r.intersection(Rect2(Vector2.ZERO, a.get_size())); var by := []
	for y in 90: for x in 160: var p := Vector2i(r.position + r.size * Vector2((x + 0.5) / 160.0, (y + 0.5) / 90.0)); var u := a.get_pixelv(p); var v := b.get_pixelv(p); by.append((absf(u.r - v.r) + absf(u.g - v.g) + absf(u.b - v.b)) / 3.0)
	by.sort(); var top := by.slice(int(by.size() * 0.95)); return top.reduce(func(q, w): return q + w, 0.0) / top.size()
func picture() -> Image: await RenderingServer.frame_post_draw; return get_viewport().get_texture().get_image()

func look_at(at: Vector3) -> void:
	for i in 3: var d: Vector3 = at - m.you.cam.global_position; m.you.yaw = atan2(-d.x, -d.z); m.you.pitch = atan2(d.y, Vector2(d.x, d.z).length())
func check(what: String, ok: bool) -> void:
	print("  ok  " if ok else "  !!  ", what)
	if not ok: bad += 1
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
