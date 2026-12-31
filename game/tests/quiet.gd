extends Node
## Every small wrong thing of core/quiet.gd: it begins when the rules say so, never where you are looking if it would jump, and everything is back afterwards.
## bash tools/gd.sh --resolution 1280x720 --windowed res://tests/quiet.tscn -- --fresh [out=DIR] [only=id,id]
## Pictures: q_<id>_0 before, q_<id>_1 while it lasts.
var m: Node
var r: Room
var g: GameRules
var out := ""
var bad := 0
var only := []
## Where you stand, what you look at, seconds until the picture.
const VIEW := {
	clock_back = [Vector2(-0.75, -0.55), Vector3(-0.95, 2.15, -1.98), 1.6], chair_turned = [Vector2(-0.9, 0.9), Vector3(0.12, 0.6, -0.55), 0.3], fourth_lamp = [Vector2(0.75, -0.75), Vector3(0.93, 0.98, -1.60), 0.9],
	sleeve = [Vector2(-1.05, -1.05), Vector3(-2.14, 1.30, -1.24), 0.3], half_ring = [Vector2(1.45, -0.75), Vector3(2.1, 1.35, -1.0), 0.15], mug_turned = [Vector2(-1.30, -1.05), Vector3(-1.4, 1.2, -1.7), 0.3],
	day_more = [Vector2(0.9, 0.6), Vector3(1.64, 2.33, 1.97), 0.3], watch_now = [Vector2(1.25, -0.40), Vector3(2.18, 1.67, -0.20), 0.3], paper_breath = [Vector2(-1.15, 0.0), Vector3(-2.2, 0.3, -0.03), 2.5],
	gerald_faces = [Vector2(-1.60, -0.95), Vector3(-1.915, 1.23, -1.72), 4.0], slippers_stop = [Vector2(0, 0.6), Vector3(0, 1.4, 1.9), 0.3], four_nods = [Vector2(-0.05, -0.62), Vector3(-0.05, 1.5, -1.8), 0.45],
	your_face = [Vector2(-0.05, -0.62), Vector3(-0.05, 1.5, -1.8), 0.0], seam = [Vector2(0.75, -0.75), Vector3(0.87, 0.93, -1.40), 1.5], stars_moved = [Vector2(-0.6, 0.9), Vector3(-1.0, 2.6, 0.25), 0.4],
	vend_again = [Vector2(0.75, 0.45), Vector3(1.5, 1.55, 0.6), 0.6], kettle_click = [Vector2(-1.30, -1.05), Vector3(-1.52, 1.1, -1.7), 0.1], bulb_dips = [Vector2(0.0, -0.3), Vector3(-0.1, 1.9, 0.12), 0.12],
}

func _ready() -> void:
	Store.ephemeral = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("only="): only = a.substr(5).split(",")
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(1); g = m.g; r = m.room; await sec(0.4)
	check("every one of them can be looked at here", Quiet.LIST.all(func(x): return VIEW.has(x.id)) and VIEW.size() == Quiet.LIST.size())
	for x: Dictionary in Quiet.LIST:
		if only.is_empty() or x.id in only: await one(x.id)
	print("QUIET ALL GOOD" if bad == 0 else "QUIET %d BAD" % bad); get_tree().quit(bad)

func night() -> void:
	g.panels = true; g.save.seen_intro = true; g.save.runs = 0; g.save.sold = "B4"; g.reset(); m.title.leave(); m.begin(); await sec(0.3)
	if g.state.menu != null: g.state.menu = null; m.ui.close_menu()
	if g.state.reading != null: g.close_read()
	g.state.t = 131.0; g.state.quiet = []; g.state.flash = true; g.state.light_switch = true; await sec(1.2)

func one(id: String) -> void:
	await night(); var v: Array = VIEW[id]; var s := g.state
	if id == "stars_moved": s.light_switch = false; s.flash = false; s.screen = false; m.leave_focus()
	if id == "four_nods": s.ch = 4; s.sitting = true
	if id == "your_face": s.ch = 1; s.sitting = true; s.screen = true
	if id == "bulb_dips" or id == "paper_breath": check("the light is on for %s" % id, g.lights_on())
	m.you.place(Vector3(v[0].x, 0, v[0].y), 0.0); face(v[1]); await sec(1.0); face(v[1]); await sec(0.3)
	var was := look(id); await shot("q_%s_0" % id); var sly: bool = id in QuietView.SLY; var q := r.quiet
	g.quiet.emit(id, Quiet.item(id))
	if id == "your_face":
		await till(func() -> bool: return r.k.has("cctv_at") and q.frames < 3); check("your_face takes its picture from the front", r.k.has("cctv_at")); await shot("q_your_face_1"); seen(id)
	await sec(0.3)
	if sly:
		check("%s waits while you look at it" % id, q.due.has(id) and not q.on.has(id) and look(id) == was)
		m.you.yaw += PI; m.you.pitch = 0.0; await till(func() -> bool: return q.on.has(id)); check("%s begins behind your back" % id, q.on.has(id)); await sec(0.3); face(v[1])
	elif id != "your_face": check("%s begins" % id, q.on.has(id) or Quiet.item(id).secs <= 0.3)
	if id != "your_face":
		await sec(maxf(0.02, v[2] - (0.0 if sly else 0.3))); if id not in ["slippers_stop", "kettle_click", "half_ring"]: check("%s shows" % id, look(id) != was)
		await shot("q_%s_1" % id); seen(id)
	# and back
	match id:
		"chair_turned": s.sitting = true; await till(func() -> bool: return not q.on.has(id)); s.sitting = false; await sec(0.3)
		"mug_turned": g.reset(); r.reset()
		"sleeve": g.reset(); r.reset()
		"stars_moved": s.light_switch = true; await sec(0.4)
		"day_more", "watch_now":
			q.on[id] = Quiet.item(id).secs; await sec(0.4); check("%s stays as long as you look" % id, q.on.has(id)); m.you.yaw += PI; await sec(0.4)
		"gerald_faces": q.on[id] = 27.4; await sec(1.0)
	await till(func() -> bool: return not q.on.has(id)); await sec(0.2)
	check("%s is over and has left nothing behind" % id, not q.on.has(id) and (id in ["clock_back", "gerald_faces", "bulb_dips"] or look(id) == was))
	s.sitting = false

## Whether the picture itself is another one, where it should be. A lamp that is on and cannot be seen is not on.
func seen(id: String) -> void:
	var at: Dictionary = {fourth_lamp = [Room.desk_at(1.0785, 0.255, 0.014).origin, 12, 0.03], sleeve = [r.n.coat.global_transform * Vector3(0.112, -0.59, 0.10), 24, 0.03], seam = [Room.desk_at(0.925, -0.0065, 0.0).origin, 24, 0.01], your_face = [Vector3(-0.05, 1.5, -1.8), 60, 0.05]}
	if not at.has(id) or DisplayServer.get_name() == "headless": return
	var a := Image.load_from_file("%s/q_%s_0.jpg" % [out, id]); var b := Image.load_from_file("%s/q_%s_1.jpg" % [out, id]); var c := Vector2i(m.you.cam.unproject_position(at[id][0]) * Vector2(a.get_size()) / m.you.cam.get_viewport().get_visible_rect().size); var s := 0.0; var n := 0; var h: int = at[id][1]
	for y in range(c.y - h, c.y + h):
		for x in range(c.x - h, c.x + h):
			if Rect2i(Vector2i.ZERO, a.get_size()).has_point(Vector2i(x, y)): var p := a.get_pixel(x, y); var o := b.get_pixel(x, y); s += absf(p.r - o.r) + absf(p.g - o.g) + absf(p.b - o.b); n += 3
	check("%s can be seen in the picture (%.3f at %s)" % [id, s / maxf(1, n), c], n > 0 and s / n > at[id][2])

## What this one changes, as something that can be compared.
func look(id: String) -> String:
	match id:
		"clock_back": return str(roundi(fposmod(-r.n.clock_s.transform.basis.get_euler().z, TAU) / TAU * 60.0) - int(g.state.real) % 60)
		"chair_turned": return "%.1f" % absf(wrapf(r.k.get("seat", 0.0), -PI, PI))
		"fourth_lamp": return str(r.quiet.lamp.visible)
		"sleeve": return str(r.n.coat_sleeve.transform)
		"mug_turned": return str(r.placed.p_mug.transform)
		"day_more": return str(r.quiet.board[0].visible)
		"watch_now": return str(r.n.painting.get_surface_override_material(r.quiet._surface()) == r.quiet.watch_mat and r.quiet.watch_mat != null)
		"paper_breath": return "%.3f" % r.finds.breath
		"gerald_faces": return "%.2f" % r.n.fish.position.distance_to(r.n.tank.position + Vector3(0, 0.155, 0.02))
		"four_nods": return str(r.k.get("nod", 0.0) > 0.05 and float(r.screen_mat.get_shader_parameter("snow")) < 0.4)
		"your_face": return str(r.k.has("cctv_at"))
		"seam": return str(r.quiet.seam.visible)
		"stars_moved": return str(r.n.stars.transform)
		"vend_again": return str(r.vending.shown == "B4")
		"bulb_dips": return "%.2f" % r.light_bulb.light_energy
	return ""
func face(p: Vector3) -> void:
	var d: Vector3 = p - (m.you.position + Vector3(0, m.you.eye, 0)); m.you.yaw = atan2(-d.x, -d.z); m.you.pitch = atan2(d.y, Vector2(d.x, d.z).length())
func check(what: String, ok: bool) -> void:
	print("  ok  " if ok else "  !!  ", what)
	if not ok: bad += 1
func till(done: Callable) -> void:
	for i in 300:
		if done.call(): return
		await sec(0.1)
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func shot(n: String) -> void: if out: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(out + "/" + n + ".jpg", 0.92)
