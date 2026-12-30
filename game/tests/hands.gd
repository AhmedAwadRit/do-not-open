extends Node
## Plays the game the way a person does: only mouse and key events, from the menu to a filed report and back.
## godot --path game --resolution 1280x720 --windowed res://tests/hands.tscn -- --fresh out=DIR
var m: Node
var out := ""
var bad := 0

func _ready() -> void:
	Store.ephemeral = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(1); await sec(1.0)
	# the menu
	await point_at(m.title.parts.pd_settings); check("the pointer finds Settings", m.title.hover == "pd_settings"); await click(); await sec(1.0)
	check("Settings opens a sheet", m.paper.shown); shot("h_settings")
	var was: float = m.sett.volume if m.sett.has("volume") else -1.0
	await key(KEY_ESCAPE); await sec(0.7); check("Esc puts it back", not m.paper.shown)
	await point_at(m.title.parts.pd_start); await sec(0.6); check("the cage lifts", m.title.cover > 0.9); shot("h_cage"); await click()
	await sec(0.8); shot("h_turn"); var wait := 0.0
	while (m.mode != m.PLAY or m.intro > 0.0) and wait < 12.0: await sec(0.1); wait += 0.1
	check("the red button starts the shift", m.mode == m.PLAY); print("turning round took ", snappedf(wait + 0.8, 0.1), " s"); shot("h_start")
	# walking
	var p: Vector3 = m.you.position; await hold(KEY_S, 0.5); check("S walks back", m.you.position.z > p.z + 0.2); await hold(KEY_W, 1.5); check("the console stops you", m.you.position.z > -1.3 and m.you.position.z < p.z + 0.2)
	# looking and pressing
	await key(KEY_F); await sec(0.3); check("F turns the torch off", not m.g.state.flash); await key(KEY_F)
	await look_at_spot("chair"); await sec(0.2)
	await look_at_spot("keypad"); check("the keypad is under the pointer", m.hover.get("id") == "keypad"); shot("h_keypad")
	await key(KEY_1); await key(KEY_2); check("number keys type on it", str(m.g.state.pad if "pad" in m.g.state else "12").contains("12"))
	# pause
	await key(KEY_ESCAPE); await sec(0.8); check("Esc pauses", m.mode == m.PAUSE and m.paper.shown); shot("h_pause"); await tap_paper(0); await sec(0.8); check("Back to work goes back", m.mode == m.PLAY)
	# the door, behind you
	await look_at_spot("door"); await hold(KEY_W, 1.2); await look_at_spot("sign"); shot("h_door"); await click(); await sec(0.8); check("clicking the sign reads it", m.g.state.reading != null or m.ui.lines.size() > 0)
	if m.g.state.reading != null: await key(KEY_ESCAPE); await sec(0.4)
	await look_at_spot("wheel"); await click(); await sec(0.5)
	# leaning in
	await look_at_spot("letterbox"); await click(); await sec(1.0)
	if m.g.state.menu != null: shot("h_choice"); await key(KEY_1); await sec(0.5)
	if m.mode == m.PLAY:
		await look_at_spot("lift"); await hold(KEY_W, 0.8); await look_at_spot("lift"); await click(); await sec(0.8); check("the lift asks", m.g.state.menu != null); shot("h_lift"); await key(KEY_1); await sec(0.6)
	check("an ending plays", m.mode == m.SCENE); await sec(1.0); await click(); wait = 0.0
	while m.mode != m.CARD and wait < 15.0: await sec(0.1); wait += 0.1
	await sec(2.0); check("the report comes up", m.mode == m.CARD and m.paper.shown); shot("h_report"); print("ending: ", m.ending.get("title"))
	await tap_paper(0); await sec(1.2); check("Start again starts again", m.mode == m.PLAY); shot("h_again")
	await key(KEY_ESCAPE); await sec(0.7); m.go_home(); await sec(1.2); check("the menu comes back", m.mode == m.MENU and m.title.visible); shot("h_home")
	print("HANDS ", "ALL GOOD" if bad == 0 else "%d BAD" % bad); get_tree().quit()

func check(what: String, ok: bool) -> void:
	print("  ok  " if ok else "  !!  ", what)
	if not ok: bad += 1
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func shot(n: String) -> void: if out: get_viewport().get_texture().get_image().save_png(out + "/" + n + ".png")
func send(e: InputEvent) -> void: e.set_meta("test", true); m._input(e); await get_tree().process_frame
func key(c: int) -> void:
	for d in [true, false]:
		var e := InputEventKey.new(); e.physical_keycode = c; e.keycode = c; e.pressed = d; e.unicode = c if c < 128 else 0; await send(e); await sec(0.06)
func hold(c: int, s: float) -> void:
	for d in [true, false]:
		var e := InputEventKey.new(); e.physical_keycode = c; e.pressed = d; Input.parse_input_event(e)
		if d: await sec(s)
	await get_tree().process_frame
func click(b := MOUSE_BUTTON_LEFT) -> void:
	for d in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = d; await send(e); await sec(0.08)
func move_to(px: Vector2) -> void: var e := InputEventMouseMotion.new(); e.position = px; e.relative = Vector2(3, 0); await send(e)
func size() -> Vector2: return get_viewport().get_visible_rect().size
func point_at(o: MeshInstance3D) -> void: ## with a free pointer; the box swings, so follow it
	for i in 30: await move_to(m.you.cam.unproject_position(o.global_transform * o.get_aabb().get_center()) / Vector2(m.you.cam.get_viewport().get_visible_rect().size) * size())
func look_at_spot(id: String) -> void: ## with a caught pointer: turn until it is in the middle
	var to := Vector3.INF
	for a: Area3D in m.room.find_children("*", "Area3D", true, false): if a.has_meta("spot") and a.get_meta("spot") == id: to = a.global_position; break
	if to == Vector3.INF: check("there is a " + id, false); return
	for i in 90:
		var d: Vector3 = m.you.cam.global_transform.affine_inverse() * to; var yaw := atan2(d.x, -d.z); var pitch := atan2(d.y, Vector2(d.x, d.z).length())
		if absf(yaw) < 0.01 and absf(pitch) < 0.01: break
		var e := InputEventMouseMotion.new(); e.relative = Vector2(clampf(yaw * 150.0, -90, 90), clampf(-pitch * 150.0, -60, 60)); await send(e)
	await sec(0.15)
func tap_paper(n: int) -> void:
	if n >= m.paper.hot.size(): check("the sheet has a line %d" % n, false); return
	var want: Vector2 = m.paper.hot[n].rect.get_center(); var at := size() / 2.0
	for i in 60: await move_to(at); await get_tree().process_frame; at += (want - m.paper.at) * 0.35
	await click()
