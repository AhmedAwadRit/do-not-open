extends Node
## Everything that finds.gd puts into the room, reached from where a player can stand and used with the mouse. Then the same places with the covers off: nothing there.
## bash tools/gd.sh --resolution 1280x720 --windowed res://tests/finds.tscn -- --fresh --panels [out=DIR]
var m: Node
var out := ""
var bad := 0
var g: GameRules

func _ready() -> void:
	Store.ephemeral = true
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(1); g = m.g; await sec(0.4)
	await night(true)
	for q in [["phonecard", Vector2(1.45, -0.95), "phonecard"], ["cards", Vector2(-1.35, 0.10), "cards"], ["calendar", Vector2(1.55, -1.15), "calendar"]]: await reads(q[0], null, q[1], q[2])
	for b: String in Chains.BINDERS: await reads("binders", b, Vector2(-1.45, -0.90), Chains.BINDERS[b])
	# leaning in: the smaller thing beside it can still be taken
	m.you.place(Vector3(1.45, 0, -0.95), 0.0); m.you.focus("phone"); await sec(1.0); await point("phonecard"); check("the card can be pulled out while you stand at the telephone", m.hover.get("id") == "phonecard"); m.leave_focus(); await sec(0.6)
	m.you.place(Vector3(1.40, 0, -1.10), 0.0); m.you.focus("noticeboard"); await sec(1.0); await point("calendar"); check("the calendar can be read while you stand at the noticeboard", m.hover.get("id") == "calendar"); shot("f_board"); m.leave_focus(); await sec(0.6)
	# the parcel
	check("no parcel before it is sent", not g.visible("p_parcel") and not m.room.placed.p_parcel.visible)
	g.state.parcel_at = g.state.t; m.you.place(Vector3(-1.75, 0, 0.90), 1.57); await sec(2.0); check("the lift opens for the parcel", m.room.k.lift > 0.9); await look("p_parcel"); check("the parcel can be reached", hit("p_parcel")); shot("f_parcel")
	m.primary(); m.release(); await sec(0.4); check("the parcel is taken", not m.room.placed.p_parcel.visible); await calm()
	for id in ["card", "card_signed"]: check("there is something to hold for " + id, m.room.item(id).get_child_count() > 0)
	# paper, coat, steam
	m.you.place(Vector3(-1.15, 0, 0.0), 1.57, -0.75); await sec(0.3); shot("f_wall_shut"); check("the wall is whole", not m.room.finds.paper.visible)
	g.state.thermo = 36; await sec(3.0); shot("f_wall_half"); await till(func() -> bool: return m.room.k.get("lining", 0.0) > 0.99); shot("f_wall_open"); check("the paper rolls back in the heat", m.room.finds.paper.visible and m.room.k.lining > 0.99); g.state.thermo = 19; await till(func() -> bool: return not m.room.finds.paper.visible); check("and lies down again", not m.room.finds.paper.visible)
	m.you.place(Vector3(-0.9, 0, -0.9), 1.57, -0.2); await sec(0.3); shot("f_coat0"); g.state.tags.coataside = true; await sec(1.6); shot("f_coat1"); check("the coat goes aside", absf(m.room.n.coat.basis.get_euler().z - m.room.home("coat").basis.get_euler().z) > 0.05 or not m.room.n.coat.basis.is_equal_approx(m.room.home("coat").basis)); g.state.tags.coataside = false
	m.you.place(Vector3(-1.45, 0, -0.22), 1.57, -0.03); g.effect("steam", "mirror"); await sec(0.5); shot("f_steam"); check("the mirror steams up", m.room.finds.mist.visible)
	# channel five
	g.state.ch = 5; g.state.tags.ch5 = true; m.you.place(Vector3(-0.05, 0, -0.55), 0.0, -0.05); await sec(0.6); shot("f_ch5_shut"); check("channel five has a name and is dark", m.room.mon_label.text == "CAM 5" and m.room.mon_pic.modulate.r < 0.1 and not g.save.seen.has("code_8162"))
	g.state.panels.eye = 1.0; g.state.shutter = true; await sec(1.2); shot("f_ch5_open"); check("with the eye open it shows what the eye sees", m.room.mon_pic.modulate.r > 0.9 and g.save.seen.has("code_8162"))
	# the notebook
	var fresh: int = g.save.seen.size(); m.notebook(); await sec(0.8)
	check("the notebook opens", m.paper.shown); shot("f_notebook"); m.paper_back(); await sec(0.5); check("and shuts, and all of it has been read", not m.paper.shown and g.save.read_upto == fresh)
	# not hidden by any cover, but nobody could reach them before: the cat sat outside the building, the pizza lay too deep in the lift
	g.state.screen = true; g.state.cat = "room"; m.you.place(Vector3(1.05, 0, -0.75), 0.0); await sec(0.8); await look("cat"); check("the cat is in the room", hit("cat")); shot("f_cat"); g.state.cat = "away"
	g.state.pizza_at = g.state.t; m.you.place(Vector3(-1.85, 0, 0.80), 1.57); await till(func() -> bool: return m.room.k.lift > 0.95); await calm(); await look("p_pizza"); check("the pizza can be reached", hit("p_pizza")); shot("f_pizza"); g.state.pizza_at = null
	g.give("card"); g.hold("card"); m.you.place(Vector3(0.0, 0, 0.3), PI); await sec(1.0); shot("f_card")
	# without the covers
	await night(false)
	check("without the covers there is no card, no parcel, no loose paper", not m.room.finds.card.visible and not m.room.placed.p_parcel.visible and not m.room.finds.paper.visible)
	for q in [["phonecard", Vector2(1.45, -0.95)], ["cards", Vector2(-1.35, 0.10)], ["calendar", Vector2(1.55, -1.15)], ["binders", Vector2(-1.45, -0.90)]]:
		m.you.place(Vector3(q[1].x, 0, q[1].y), 0.0); await sec(0.1); await look(q[0]); check("without the covers %s cannot be touched" % q[0], m.hover.get("id") != q[0])
	print("FINDS ", "ALL GOOD" if bad == 0 else "%d BAD" % bad); get_tree().quit(1 if bad else 0)

func night(covers: bool) -> void:
	m.title.leave(); m.begin(); m.intro = 0.0; m.black = 0.0; m.black_to = 0.0; g.panels = covers; g.state.power.lights = true; g.act("lightswitch"); await sec(1.2)
func calm() -> void:
	if g.state.menu != null: g.choose(g.state.menu.choices.size() - 1)
	if g.state.reading != null: g.close_read()
	await sec(0.5)
func area(id: String, arg = null) -> Area3D:
	for a: Area3D in m.room.spot_areas.get(id, []): if arg == null or a.get_meta("arg") == arg: return a
	return null
func hit(id: String, arg = null) -> bool: return m.hover.get("id") == id and m.hover.near and (arg == null or m.hover.arg == arg)
func look(id: String, arg = null) -> void:
	var a := area(id, arg)
	if a == null: check("there is a " + id, false); return
	var at: Vector3 = a.get_child(0).global_position
	for i in 3: var d: Vector3 = at - m.you.cam.global_position; m.you.yaw = atan2(-d.x, -d.z); m.you.pitch = atan2(d.y, Vector2(d.x, d.z).length()); await get_tree().process_frame; await get_tree().physics_frame
	await sec(0.15)
func point(id: String) -> void:
	var vp: Vector2 = m.you.cam.get_viewport().get_visible_rect().size; m.aim = m.you.cam.unproject_position(area(id).get_child(0).global_position) / vp; await sec(0.2)
func reads(id: String, arg, from: Vector2, doc: String) -> void:
	m.you.place(Vector3(from.x, 0, from.y), 0.0); await sec(0.15); await look(id, arg); var name_: String = id if arg == null else "%s %s" % [id, arg]
	check("%s can be pointed at (%s, %.2f m)" % [name_, m.hover.get("id"), m.hover.get("dist", 9.0)], hit(id, arg if area(id, arg) != null else null)); shot("f_" + doc)
	m.primary(); m.release(); await sec(0.5); check("%s opens" % name_, g.state.reading == doc); shot("f_%s_read" % doc); await calm()
func check(what: String, ok: bool) -> void:
	print("  ok  " if ok else "  !!  ", what)
	if not ok: bad += 1
## A slow machine needs longer for the same second of the game.
func till(done: Callable) -> void:
	for i in 400:
		if done.call(): return
		await sec(0.1)
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func shot(n: String) -> void: if out: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(out + "/" + n + ".jpg", 0.9)
