extends Node3D
## Ties the rules to the room: what you press, what you hear, where the camera is, what is kept.

enum {LOADING, MENU, PLAY, PAUSE, SCENE, CARD}
var g: GameRules
var room: Room
var you: Player
var ui: UI
var snd: Audio
var paper: Paper
var stage: Stage
var title: Title
var forms := Forms.new()
var we: WorldEnvironment
var sett := {}
var mode := LOADING
var paced := false ## a test that wants the pace keeper says so
var before := {} ## how things stood when the last scene began, for seeing it again
var t := 0.0
var aim := Vector2(0.5, 0.5)
var hover := {}
var held_btn := {} ## what the left button is doing: {kind, ...}
var ending := {}
var ending_new := false
var intro := 0.0 ## turning round from the door to the desk
var black := 1.0
var black_to := 0.0
var cover_ui: ColorRect
var wait_label: Label
var expo := 1.2
var thuds := []
var term_log: Array[String] = []
var term_buf := ""
var spin := 0.0
var konami := 0
var lost_at := 0
var focused := true
var from_where := "" ## which paper to go back to
var hint_left := 0.0
var hint_text := ""
var spans: Array[float] = [] ## what the last pictures took, while the menu finds out what this PC can do
var frame_sum := 0.0
var tuning := false
var pace = preload("res://view/pace.gd").new() ## draws smaller when the card cannot keep up
var testing := false
var after_card := false

const KONAMI := [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A]
const DOORISH := ["sign", "wheel", "peephole", "keyhole", "letterbox", "catflap", "hinge", "lamps", "door"]
const LEAN := {
	terminal = "Type, then Enter.   Right button: step back", radio = "Click the set: on and off.   Wheel, or drag the knob: tune.   Right button: step back", safe = "Wheel: turn the dial.   Click: enter that number.   Right button: step back", locker = "Click a wheel to turn it.   Right button: step back",
	phone = "Click the buttons or type the number.   Enter: call.   Click the handset: hang up", vending = "A letter, then a number.   Right button: step back", fusebox = "Click a breaker.   Right button: step back", noticeboard = "Right button: step back", thermostat = "Wheel, or click either side of the dial.   Right button: step back",
	mu_slot = UNIT_TIP, mu_a = UNIT_TIP, mu_b = UNIT_TIP, mu_c = UNIT_TIP, mu_send = UNIT_TIP}
const UNIT_TIP := "Wheel, or click either side of a knob: turn it.   Right button: step back"

func _ready() -> void:
	if MacStart.leave(): return
	testing = OS.get_cmdline_user_args().has("--fresh"); Store.ephemeral = testing or Store.ephemeral
	var cl := CanvasLayer.new(); cl.layer = 20; add_child(cl); cover_ui = ColorRect.new(); cover_ui.color = Color.BLACK; cover_ui.set_anchors_preset(Control.PRESET_FULL_RECT); cover_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(cover_ui)
	wait_label = Label.new(); wait_label.text = "Finding the light switch\n\nThe first start can take a minute or two.\nYour graphics card is getting to know the room."; wait_label.add_theme_font_override("font", load("res://assets/fonts/plex.ttf")); wait_label.add_theme_font_size_override("font_size", 24); wait_label.modulate = Color(0.55, 0.60, 0.62); wait_label.set_anchors_preset(Control.PRESET_CENTER); wait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; wait_label.grow_horizontal = Control.GROW_DIRECTION_BOTH; cl.add_child(wait_label)
	get_tree().auto_accept_quit = false
	await get_tree().process_frame; await get_tree().process_frame
	var d := Store.read(); sett = d.set; g = GameRules.new(d.save)
	TexSize.reserve(); await TexSize.ahead(_own("textures", _level()), get_tree()); TexSize.release()
	for i in 4: await get_tree().process_frame # the card gets it back some pictures later
	room = Room.new(); add_child(room); room.build(g); await get_tree().process_frame
	we = WorldEnvironment.new(); we.environment = room.env; add_child(we)
	you = Player.new(); add_child(you); you.build(room, g); you.cam.make_current(); you.stepped = func(): snd.play("step")
	ui = UI.new(); add_child(ui); ui.build(); await get_tree().process_frame
	paper = Paper.new(); paper.build(you.cam); paper.on_tick = func(): snd.one("tick", -8, 1.4)
	snd = Audio.new(); add_child(snd); snd.build(); await get_tree().process_frame
	stage = Stage.new(); add_child(stage); stage.build(room, you, ui, snd)
	title = Title.new(); add_child(title); title.build(self); forms.main = self
	_listen(); _dots(); tuning = int(sett.quality) < 0; pace.watch([get_viewport().get_viewport_rid(), room.cctv.get_viewport_rid()] as Array[RID]); apply(); await Chamber.rehearse(self, you.cam); await _open_once(); go_home()
	wait_label.queue_free()
	ui.load_icons()
	print("The room is ready.")   # the release job waits for this line
	_log("menu, " + RenderingServer.get_video_adapter_name() + " " + RenderingServer.get_video_adapter_api_version())
	Chamber.rehearse_quietly(self); Chamber.warm(self)
	if OS.get_cmdline_user_args().has("--plain"): ui.system("The good picture did not come up on this Mac, so this is the plainer one")

## The journal is opened once in the dark, with a leaf turning over, so that nothing stops when somebody opens it in the middle of the night.
func _open_once() -> void:
	paper.open(func(p): p.ground("notebook"), false, true)
	for i in 4: paper.update(1.0 if i == 0 else 0.03, Vector2(0.5, 0.5), you.cam); await get_tree().process_frame; if i == 1: paper.turn_leaf(1)
	paper.close(); paper.update(1.0, Vector2(0.5, 0.5), you.cam)

# ------------------------------------------------------------------ the rules talk
func _listen() -> void:
	g.said.connect(func(who, text, dur): ui.say(who, text, dur)); ui.voiced.connect(snd.speak); snd.heard.connect(ui.heard_at) # a voice starts when its words begin to stand there
	g.toast.connect(func(text): ui.note(text, text.begins_with("Rule")))
	g.sfx.connect(func(n, a): snd.at = _sound_at(n); snd.play(n, a); snd.at = Vector3.INF; if n == "hangup" and ui.hung_up(): snd.hush_voice())
	g.menu_opened.connect(_menu_opened)
	g.menu_closed.connect(func(): ui.close_menu(); aim = Vector2(0.5, 0.5); if paper.shown and mode == PLAY and g.state.reading == null: paper.close())
	g.read_opened.connect(func(id, doc): forms.page = 0; leave_focus(); _hold_up(id, doc))
	g.read_closed.connect(func(_id): paper.close(); aim = Vector2(0.5, 0.5))
	g.struck.connect(func(_n): you.shake(0.35); room.flicker = 0.25)
	g.term.connect(_term)
	g.peep.connect(func(on): stage.peephole(on))
	g.hide.connect(_hide)
	g.unfocus.connect(leave_focus)
	g.save_changed.connect(func(_s): keep())
	g.fx.connect(_fx); g.ended.connect(_ended)

func _hold_up(id: String, doc: Dictionary) -> void: aim = Vector2(0.5, 0.55); paper.open(func(p): forms.read(p, id, doc))
func _hide(on: bool) -> void:
	ui.set_fx("slats", 1.0 if on else 0.0); leave_focus()
	if on: you.yaw = -1.40; you.pitch = -0.12
	else: you.position = Vector3(-1.25, 0, 1.45)

func _sound_at(n: String) -> Vector3:
	if n in ["beep", "wrong", "tone", "note", "matrix", "click"] and hover: return hover.point
	return hover.point if hover and n in ["hinge", "drawer", "locker", "breaker", "vend", "switch", "dialtick", "dialset", "locked", "pour", "kettle", "clink", "purr", "squeak"] else Vector3.INF

func _menu_opened(m: Dictionary) -> void:
	ui.open_menu(m); aim = Vector2(0.5, 0.72); snd.speak(m.who, m.text)
	if m.get("letter", false): paper.open(func(p): forms.letter(p, m)); ui.menu = m.duplicate(); ui.menu.text = ""

func _fx(n: String, a) -> void:
	match n:
		"shake": you.shake(float(a) * 1.3)
		"foam":
			var at: Vector3 = room.n.camera.global_position + Vector3(-0.05, -0.05, 0.12) if a == "camera" else you.cam.global_transform * Vector3(-0.15, -0.18, -0.6); for i in 4: get_tree().create_timer(0.09 * i + 0.01, false).timeout.connect(func(): room.foam(at if a == "camera" else you.cam.global_transform * Vector3(-0.15, -0.16, -0.6), you.forward() * 1.6, a == "camera"))
		"doorknocks": _thud(a)
		"figure": if int(a) > 0: you.torch.flick = 0.4; room.snow = 0.7; get_tree().create_timer(0.25, false).timeout.connect(func(): room.snow = 0.0)
		"face": room.face_for = 0.9; room.snow = 0.4; you.torch.flick = 0.8; snd.one("stinger", -4); get_tree().create_timer(0.9, false).timeout.connect(func(): room.snow = 0.0)
		"feed", "cat": room.flap_open = 1.0; room.door_shake = 0.4
		"letter": room.letter_open = 1.4
		"wheel": room.unbolt()
		"wheeltug": room.tug = 1.0
		"spin": spin = 1.0
		"flicker": room.flicker = 0.7; you.torch.flick = 0.6
		"lamp": you.shake(0.15)
		"rattle": room.door_shake = 1.1
		"alarm": you.shake(0.3)
		"countdown": if a: room.flicker = 0.5
		"goldrise": you.shake(0.2)
		"shrink", "grow": you.shake(0.35)
		"vendrock": you.shake(0.15 + 0.07 * int(a))
		"hush": snd.hush(float(a))
		"steam": room.finds.steam()
		"visitor": room.call_visitor(a)
		"relief": room.call_relief()
		"tune":
			var d := 0.02
			for c in a: get_tree().create_timer(d, false).timeout.connect(func(): room.col_lit[c] = 0.34; snd.one("tone%d" % c, 0, 1, room.n["colour_%d" % c].global_position)); d += 0.5

func _thud(a: Array) -> void:
	var d := 0.12
	for c in a:
		for i in int(c): thuds.append(d); d += 0.40
		d += 0.75
func knocks(a: Array) -> void: snd.play("doorknocks", a); _thud(a)

func _term(line: String, out: PackedStringArray) -> void:
	var secret: bool = not g.state.terminal["in"] and line != ""; term_log.append(GameRules._World.term_prompt(g) + " " + ("*".repeat(line.length()) if secret and out.size() and String(out[0]).begins_with("NO") else line.to_upper()))
	for l in out: term_log.append(l)
	if term_log.size() > 80: term_log = term_log.slice(-80)

func _term_paint() -> void:
	var rows := PackedStringArray(); var w := 31; var all: Array = term_log.duplicate()
	all.append(GameRules._World.term_prompt(g) + " " + term_buf + ("_" if you.focus_id == "terminal" and fmod(t, 0.8) < 0.45 else "") if g.state.power.console else "")
	for l: String in all:
		if l == "": rows.append(""); continue
		var row := ""
		for word in l.split(" "):
			while word.length() > w:
				if row: rows.append(row); row = ""
				rows.append(word.left(w)); word = word.substr(w)
			if row.length() + word.length() + 1 > w: rows.append(row); row = word
			else: row = row + " " + word if row else word
		rows.append(row)
	room.labels.term.text = "\n".join(rows.slice(-9)) if g.state.power.console else ""

# ------------------------------------------------------------------ where you are in the game
func pointer_free() -> bool: return mode != PLAY or you.focus_id != "" or paper.shown or (g.state.menu != null) or g.state.peeping > 0.0
func _mouse() -> void:
	var want := Input.MOUSE_MODE_CAPTURED if mode in [PLAY, SCENE] and focused else (Input.MOUSE_MODE_HIDDEN if focused else Input.MOUSE_MODE_VISIBLE)
	if Input.mouse_mode == want or testing: return
	var caught := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED; Input.mouse_mode = want; if caught and want == Input.MOUSE_MODE_HIDDEN: get_viewport().warp_mouse(aim * get_viewport().get_visible_rect().size) # the real pointer goes to where ours is drawn, so that it does not jump at the first movement

func go_home() -> void:
	stage.stop(); snd.stop_loops(); g.reset(); room.reset(); g.state.flash = true; mode = MENU; paper.close(); ui.clear(); ui.keys_hint = ""; ending = {}; you.enabled = false; you.rig.visible = true; term_log.clear(); intro = 0.0; for k in ["slats", "peep"]: ui.set_fx(k, 0.0)
	title.enter(); black = 1.0; black_to = 0.0; aim = Vector2(0.5, 0.42); after_card = false; if tuning: pace.reset(); spans.clear(); frame_sum = 0.0
func start_shift() -> void: ## from the control box: the camera turns round to the desk without a cut
	intro = 0.001; snd.one("alarm" if false else "stinger", -8); room.flicker = 0.4
	await get_tree().create_timer(0.55, false).timeout
	_start(); intro = 0.001; you.free = true
## The log keeps what was going on, so that after a crash somebody can tell. It stays on this PC (%APPDATA%/DoNotOpen/logs).
var logged := 0.0
func _log(what: String) -> void:
	logged = t; var RS := RenderingServer
	print("%.0f s: %s (level %d, %s, card %d MB, pc %d MB free, %d things)" % [Time.get_ticks_msec() / 1000.0, what, int(sett.quality), str(get_window().size), RS.get_rendering_info(RS.RENDERING_INFO_VIDEO_MEM_USED) >> 20, int(OS.get_memory_info().get("available", 0)) >> 20, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
func begin() -> void: ## from a report or a break
	paper.close(); stage.stop(); intro = 0.0; _start(); you.place(Vector3(0.05, 0, 0.02), 0.0, -0.12); black = 1.0; black_to = 0.0
func _start() -> void:
	snd.stop_loops(); ui.clear(); room.reset(); term_log.clear(); term_buf = ""; _dots(); g.start(); for l in GameRules._World.term_greeting(g): term_log.append(l)
	_log("night"); mode = PLAY; you.enabled = true; low = false; ending = {}; hover = {}; held_btn = {}; aim = Vector2(0.5, 0.5); thuds.clear(); spin = 0.0; for k in ["slats", "peep"]: ui.set_fx(k, 0.0)
	if intro == 0.0: title.leave()
	if not g.save.seen_intro: g.save.seen_intro = true; tip("%s: walk     Mouse: look     %s: use     Right button: lean in     %s: torch     %s: crouch     %s: journal     Esc: stop" % [Keys.walk(), Keys.label("use"), Keys.label("torch"), Keys.label("crouch"), Keys.label("journal")], 16.0); keep()
func tip(s: String, sec: float) -> void: hint_text = s; hint_left = sec
func pause() -> void:
	if mode != PLAY or intro > 0.0: return
	leave_focus(); _let_go(); if g.state.over: return
	mode = PAUSE; from_where = "pause"; you.enabled = false; aim = Vector2(0.5, 0.4); paper.open(forms.pause); snd.one("paper", -4)
## A break is not a press: what the hand was doing is dropped, nothing fires when the button comes up over the form.
func _let_go() -> void:
	var h := held_btn; held_btn = {}; _dots(); if h.get("kind") != "red": return
	room.red_down = false; if h.on: g.release()
func resume() -> void:
	mode = PLAY; you.enabled = true; paper.close(); aim = Vector2(0.5, 0.5); snd.one("paper", -6); if g.state.menu and g.state.menu.get("letter", false): _menu_opened(g.state.menu)
	if g.state.reading != null: _hold_up(g.state.reading, g.doc(g.state.reading)) # the paper you were holding when you took out the journal
## Your journal, straight out of your pocket. Closing it puts you back exactly where you were: leaning over a dial, or with a paper in your hand.
func notebook() -> void:
	if mode != PLAY or intro > 0.0 or g.state.over or g.state.menu != null: return
	_let_go(); mode = PAUSE; from_where = "notebook"; you.enabled = false; aim = Vector2(0.5, 0.45); forms.show_journal()
func show_settings() -> void: forms.sure = 0; snd.one("paper", -4); paper.open(forms.settings)
func show_reports() -> void:
	forms.picked = ending.id if ending else ""; if ending: forms.drawer = GameRules._Endings.DRAWERS.find(ending.drawer)
	snd.one("drawer", -4); paper.open(forms.reports)
func paper_back() -> void:
	snd.one("paper", -5); forms.put_away()
	match mode:
		PAUSE:
			if forms.back_to_book: forms.show_journal()
			elif from_where == "notebook": resume()
			else: paper.open(forms.pause)
		CARD: paper.open(func(p): forms.report(p, ending, ending_new), true); paper.age = 60.0
		_: paper.close(); aim = Vector2(0.5, 0.42)
func quit_job() -> void:
	if g.save.found.has("donotquit"): keep(); go_home(); return
	paper.close(); mode = PLAY; you.enabled = true; g.act("quit")
func leave_for_good() -> void:
	if g.save.found.has("instincts"): black_to = 1.0; await get_tree().create_timer(0.9).timeout; _out(); return
	title.leaving = 0.001; await get_tree().create_timer(0.5).timeout; title.leave(); g.end("instincts"); after_card = true
## In the middle of a night a new guard starts a new night.
func shred() -> void:
	var night := mode == PAUSE; forms.book.forget(); g.save = {}; g.save.seen_intro = true; g.reset(); keep(); snd.one("scrape")
	if night: begin()
	else: paper.turn()
## Writes the file. While the first menu is still finding out what this PC can do, the level stays open, so that the next start finds out again.
## Everything is written down, so the program can stop at once. The long way round (get_tree().quit()) waits until the card has prepared everything that was asked for:
## eleven seconds with the window still standing there, over a minute on the first evening.
func _out() -> void:
	MacStart.well()
	if OS.has_feature("template") and DisplayServer.get_name() != "headless": OS.kill(OS.get_process_id())
	else: get_tree().quit()
func keep() -> void:
	var s: Dictionary = sett; if tuning: s = sett.duplicate(); s.quality = -1
	Store.write(g.save, s)

func _ended(id: String, is_new: bool, e: Dictionary) -> void:
	leave_focus(); you.enabled = false; you.want_zoom = false; ui.close_menu(); ui.label = {}; ui.tray = 0.0; ui.keys_hint = ""; hint_left = 0.0; if paper.shown: paper.close()
	snd.stop_loops(); for k in ["slats", "peep"]: ui.set_fx(k, 0.0)
	ui.cut_short()
	ui.notes.clear()
	_log("ending " + id); mode = SCENE; ending = e; ending_new = is_new; hover = {}; held_btn = {}; room.red_down = false; intro = 0.0; title.leave(); you.torch.flick = 0.0
	before = {cam = you.cam.global_transform, room = room.remember()}; stage.play(e, func(): _card(e, is_new))
	if id == "nothingleft": snd.warm = true
func _card(e: Dictionary, is_new: bool) -> void:
	_log("report"); paper.more = stage.settle(); mode = CARD; aim = Vector2(0.5, 0.5); paper.open(func(p): forms.report(p, e, is_new), true); ui.lines.clear()
	var fx: String = e.scene.get("fx", ""); var dr: String = e.scene.get("door", ""); var dark := fx in ["darkguards", "blackout", "off", "alarm", "static", "behind", "reflection", "drill"] or dr in ["dark", "hell", "mouth", "grin", "void"]; var warm := fx in ["confetti", "daylight", "plant", "fish"] or dr in ["light", "party", "cats", "bedroom", "cosy", "hallway", "nook", "outside"]
	snd.one("end_" + ("warm" if warm else "dark" if dark else "flat" if e.scene.has("fade") else "odd"), -3); snd.one("stampdown", -2, 1.0 if is_new else 0.86, Vector3.INF, 1.08); if is_new: snd.one("newending", -8, 1, Vector3.INF, 1.3)

# ------------------------------------------------------------------ settings
func set_opt(k: String, v) -> void:
	if k == "quality": tuning = false; sett.low = false # your choice counts, whatever the first evening looked like
	if k in ["quality", "auto", "scale", "fps", "shadows", "reflections", "fog", "light", "ao", "aa", "torch"]: pace.reset()
	if k == "fov": v = int(v)
	sett[k] = v; apply(k); keep(); paper.turn()
	if k == "fullscreen" and not paper.shown: ui.system("The whole screen" if v else "In a frame")
	if k not in ["bright", "volume", "sens", "fov", "pt_size", "pt_strength", "cap_back"]: snd.one("scrape", -14, 1.3)
func apply(k := "") -> void:
	you.sens = sett.sens; you.invert = sett.invert; you.calm = sett.calm; you.base_fov = float(sett.fov); ui.captions = sett.captions; ui.set_fx("bright", 1.0); if k in ["", "keys"]: Keys.take(sett.keys)
	if snd.has_method("volumes"): snd.volumes(sett)
	else: snd.volume(sett.volume)
	if ui.has_method("options"): ui.options(sett)
	stage.grain = 0.055 * float(sett.grain); ui.set_fx("grain", stage.grain); ui.set_fx("fringe", 0.0016 * float(sett.fringe)); ui.set_fx("sharp", float(sett.sharp))
	if k in ["", "fullscreen"] and not testing: var wm := DisplayServer.WINDOW_MODE_FULLSCREEN if sett.fullscreen else DisplayServer.WINDOW_MODE_MAXIMIZED; if DisplayServer.window_get_mode() != wm: DisplayServer.window_set_mode(wm)
	if k in ["", "vsync"] and not testing: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if sett.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = int(sett.fps)
	if k == "quality": for o in ["shadows", "reflections", "fog", "textures", "light", "ao", "aa", "torch", "fx"]: sett[o] = -1 # a new level starts clean
	if k in ["", "quality", "shadows", "reflections", "fog", "textures", "light", "ao", "aa", "torch", "fx"]: _quality(_level())

## Low, Medium, High, Ultra. Each single choice can overrule its level. docs/production/GRAPHICS_PIPELINE.md has the table.
## The level to begin with. Graphics built into the processor share the memory of the PC and begin one lower; the menu then looks how it runs.
func _level() -> int: return int(sett.quality) if int(sett.quality) >= 0 else 1 if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU else 2
func _own(k: String, q: int) -> int: return level_of(k, q) if int(sett.get(k, -1)) < 0 else clampi(int(sett[k]), 0, 3)
## What a level chooses for one line of the form. Only the edges differ: fourfold edges take more than a gigabyte of the card at full screen size, so even Ultra leaves them to you.
static func level_of(k: String, q: int) -> int: return mini(q, 2) if k == "aa" else q
## The engine prepares every material ahead, on other processor cores, but only for the kind of edges the project setting names. So the setting follows the level: otherwise each new thing in view stops the game while it is prepared.
func _quality(q: int) -> void:
	sett.quality = q; var e := room.env; var vp := get_viewport(); var RS := RenderingServer; Chamber.quality = q; vp.mesh_lod_threshold = [4.0, 2.0, 1.0, 1.0][q]
	var sh := _own("shadows", q); var rf := _own("reflections", q); var fg := _own("fog", q); var tx := _own("textures", q); var li := _own("light", q); var ao := _own("ao", q); var aa := _own("aa", q)
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][aa]; ProjectSettings.set_setting("rendering/anti_aliasing/quality/msaa_3d", vp.msaa_3d); Chamber.msaa = vp.msaa_3d; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if aa == 0 else Viewport.SCREEN_SPACE_AA_SMAA # after the exposure: hair-thin bright edges come out whole
	RS.screen_space_roughness_limiter_set_active(true, 1.0, 0.35)
	TexSize.keep(tx, get_tree()); vp.texture_mipmap_bias = [0.4, 0.2, 0.0, -0.25][tx]; vp.anisotropic_filtering_level = [Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_8X, Viewport.ANISOTROPY_16X][tx]; RS.global_shader_parameter_set("detail_amount", 0.0 if tx == 0 else 1.0)
	e.volumetric_fog_enabled = fg >= 1; RS.environment_set_volumetric_fog_volume_size([32, 48, 64, 96][fg], [32, 48, 64, 64][fg])
	e.ssao_enabled = ao >= 1; RS.environment_set_ssao_quality([RS.ENV_SSAO_QUALITY_VERY_LOW, RS.ENV_SSAO_QUALITY_LOW, RS.ENV_SSAO_QUALITY_MEDIUM, RS.ENV_SSAO_QUALITY_HIGH][ao], ao < 3, 0.5, 2, 50, 300)
	RS.gi_set_use_half_resolution(li < 3); RS.voxel_gi_set_quality(RS.VOXEL_GI_QUALITY_LOW); e.glow_enabled = q >= 1; e.ssr_enabled = rf >= 3
	vp.positional_shadow_atlas_size = [1024, 2048, 4096, 4096][sh]; RS.positional_soft_shadow_filter_set_quality([RS.SHADOW_QUALITY_HARD, RS.SHADOW_QUALITY_SOFT_LOW, RS.SHADOW_QUALITY_SOFT_MEDIUM, RS.SHADOW_QUALITY_SOFT_HIGH][sh])
	Chamber.shadows = sh; room.light_monitor.shadow_enabled = sh >= 1; room.light_lift.shadow_enabled = sh >= 1; room.camera_quality(q); room.quality(li, rf, _own("fx", q)); you.torch.set_quality(_own("torch", q)); you.torch.lit_room = room.passes_light()
func _scale() -> void:
	var vp := get_viewport(); var cap: float = [720.0, 1080.0, 1440.0, 2160.0][clampi(int(sett.quality), 0, 3)]; if sett.get("low", false): cap = 540.0
	var s := clampf(minf(1.0, cap / maxf(1.0, get_window().size.y)) * float(sett.scale) * pace.factor(), 0.25, 1.0); if paper.shown: s = maxf(s, minf(1.0, maxf(1080.0, [1080.0, 1440.0, 1440.0, 2160.0][clampi(int(sett.quality), 0, 3)] * pace.factor()) / maxf(1.0, get_window().size.y))) # a page in your hand is read, so it is drawn finer than the room
	var m := Viewport.SCALING_3D_MODE_BILINEAR if s > 0.99 or RenderingServer.get_current_rendering_method() == "gl_compatibility" else Viewport.SCALING_3D_MODE_FSR
	if vp.scaling_3d_mode != m: vp.scaling_3d_mode = m
	if absf(vp.scaling_3d_scale - s) > 0.001: vp.scaling_3d_scale = s; ui.set_fx("lines", float(get_window().size.y))
## The first time, look at how the menu runs and step down until it runs well.
func _tune(dt: float) -> void:
	if not tuning or mode != MENU or title.T < 2.0: return
	# The card says what a picture costs it. The clock counts for less: on the first evening it also measures the stutter of things being made ready. The middle value, so that a few long ones do not decide.
	var card := pace.cost(); spans.append(maxf(card, dt * 500.0) if card > 0.0 else dt * 1000.0); frame_sum += dt
	if frame_sum < 1.6 or spans.size() < 12: return
	spans.sort(); var ms := spans[spans.size() / 2]; spans.clear(); frame_sum = 0.0
	if ms > 21.5: ui.system("The picture is made simpler, so that it runs well")
	if ms > 21.5 and int(sett.quality) > 0: _quality(int(sett.quality) - (2 if ms > 45.0 and int(sett.quality) > 1 else 1)); title.T = 0.8
	elif ms > 26.0 and not sett.get("low", false): sett.low = true; _quality(0); title.T = 0.8
	else: tuning = false; keep()

# ------------------------------------------------------------------ every frame
func _process(dt: float) -> void:
	if mode == LOADING: return
	dt = minf(dt, 0.1); t += dt; if t - logged > 60.0: _log(["loading", "menu", "playing", "break", "ending", "report"][clampi(mode, 0, 5)])
	_mouse(); _scale(); _tune(dt)
	if MacStart.watching and mode == MENU and title.T > 6.0: MacStart.look(get_viewport())
	elif MacStart.watching and mode == PLAY and t > 40.0: MacStart.well()
	if sett.auto and (not testing or paced) and not (tuning and mode == MENU) and mode in [MENU, PLAY, SCENE] and not paper.shown: pace.tick(dt, int(sett.quality), int(sett.fps))
	black = move_toward(black, black_to, dt * (1.6 if black_to < black else 2.4)); cover_ui.color.a = black
	if mode == PLAY and focused: ui.ticking = true; g.tick(dt); ui.ticking = false # what is said in here nobody asked for just now
	if mode == PLAY: _holding(dt); _low()
	for i in range(thuds.size() - 1, -1, -1): thuds[i] -= dt; if thuds[i] <= 0.0: thuds.remove_at(i); room.door_shake = 0.9; you.shake(0.10); title.vel.x += randf_range(-0.03, 0.0)
	var busy: bool = g.state.menu != null or g.state.reading != null or paper.shown; you.enabled = mode == PLAY and not busy and intro <= 0.0; you.aim = Vector2(0.5, 0.5) if paper.shown else aim if pointer_free() or mode == MENU else Vector2(0.5, 0.5) # with a page up the pointer belongs to the page, and the torch keeps still
	if mode == PLAY and not pointer_free(): aim = Vector2(0.5, 0.5)
	if spin > 0.0: spin = maxf(0.0, spin - dt * 0.75); var q := dt * 0.75 * TAU * 1.5; you.yaw += q; room.k.seat = room.k.get("seat", 0.0) + q
	you.want_zoom = mode == PLAY and you.enabled and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Keys.held("lean")) and not testing
	if intro > 0.0: _turn_round(dt)
	you.left_hold = move_toward(you.left_hold, 1.0 if title.visible else 0.0, dt * 1.6); you.update(dt, t); title.update(dt, t); stage.update(dt, t); room.sync(dt, you.cam); _expose(dt)
	if mode == PLAY and not busy: _look()
	else: hover = {}; ui.label = {}
	ui.covered = mode == PAUSE; _term_paint(); forms.tick(dt); paper.update(dt, aim, you.cam); _screen(dt)
	snd.update(dt, g, you.cam.global_position, 1.0 if mode == MENU else 0.0)

func _expose(dt: float) -> void: ## eyes get used to the dark, a little
	var want := 1.12 if g.lights_on() else (1.75 if g.dark() else 1.32); if mode in [SCENE, CARD]: want = 1.25
	elif g.state.hiding: want = 2.6
	if stage.active and stage.ch and stage.ch.bright: want = 0.95
	expo += (want - expo) * (1.0 - exp(-dt * (0.45 if want > expo else 2.2))); room.env.tonemap_exposure = expo * float(sett.bright)

func _turn_round(dt: float) -> void:
	if mode != PLAY: return
	intro += dt; var k := smoothstep(0.0, 1.0, clampf((intro - 0.25) / 2.3, 0, 1)); var a := Title.EYE; var b := Vector3(0.05, Player.EYE, 0.02); you.free = true
	you.cam.global_transform = Transform3D(Basis(Vector3.UP, (PI - Title.YAW) * (1.0 - k)) * Basis(Vector3.RIGHT, lerpf(Title.PITCH, -0.10, k)), a.lerp(b, k) + Vector3(0, sin(k * PI) * 0.03, 0)); you.cam.fov = lerpf(Title.FOV, you.base_fov, k); aim = Vector2(0.5, 0.5)
	if k > 0.55 and title.visible: title.leave()
	if k >= 1.0: intro = 0.0; you.place(Vector3(b.x, 0, b.z), 0.0, -0.10); you.free = false

func _screen(dt: float) -> void:
	hint_left = maxf(0.0, hint_left - dt); var lean: String = LEAN.get(you.focus_id, ""); ui.keys_hint = "" if mode != PLAY else (lean if lean else (hint_text if hint_left > 0.0 else ("Hold, and draw over the dots" if hover.get("id") == "pattern" and hover.near else "")))
	ui.aim = aim if pointer_free() or mode == MENU else Vector2(0.5, 0.5); ui.free = pointer_free(); ui.show_dot = mode != SCENE and mode != LOADING and black < 0.5 and intro <= 0.0 and (testing or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE); ui.inv = g.state.inv; ui.held = g.state.held if g.state.held else ""
	ui.on_page = title.hover != "" if mode == MENU and not paper.shown else paper.shown and paper.over >= 0 and paper.over < paper.hot.size(); ui.slides = paper.shown and (paper.grabbed >= 0 or ui.on_page and paper.hot[paper.over].kind == "slide")
	ui.set_fx("warp", maxf(0.0, spin) * 0.8) if mode == PLAY else null
	ui.quiet = mode in [PAUSE, CARD, MENU]; ui.update(dt)

## What is under the pointer, and what it says on the label.
func _look() -> void:
	hover = you.pick(); var s := g.state; ui.label = {}
	if hover and hover.id == "monitor": g.look_at_spot("monitor"); hover = {}; return
	g.look_at_spot("" if hover.is_empty() else ("door" if hover.id in DOORISH else hover.id))
	if hover.is_empty() or intro > 0.0: return
	if s.hiding: ui.label = {name = "Locker", verb = "Get out"}; return
	if you.focus_id and hover.id != you.focus_id and hover.id not in ["safe", "hb3", "hb4", "hb6", "memo", "calendar", "phonecard"]: hover = {}; return
	var p := g.prompt(hover.id); if p.is_empty(): return
	var a = hover.arg; var verb: String = p.verb
	if not p.use and a != null:
		match hover.id:
			"keypad": verb = "Clear" if str(a) == "C" else "Press %s" % a
			"matrix", "pattern", "colour": if hover.near: return
			"roman": verb = "Press " + ["I", "II", "III"][int(a) - 1]
			"year": verb = "Later" if a > 0 else "Earlier"
			"mu_a", "mu_b", "mu_c": verb = "Turn up" if a > 0 else "Turn down"
			"phone": verb = {"H": "Hang up" if s.phone.line != null else "Lift", "C": "Clear", "D": "Call " + s.phone.digits}.get(str(a), "Press %s" % a)
			"vending": verb = "Press %s" % a
			"locker": verb = "Turn it. It says %d" % s.locker.dial[int(a)]
			"safe": verb = "Enter %02d" % int(roundf(fposmod(room.k.get("dial_to", 0.0), 100.0)))
			"radio": verb = "%.1f MHz" % s.radio.f
			"thermostat": verb = "Turn"
			"fusebox": verb = "Switch " + ("off " if s.power.get(a, true) else "on ") + {lights = "lights", maglock = "door lock", lift = "lift", vent = "air", console = "console", mystery = "...it isn't marked"}.get(a, a)
	ui.label = {name = p.name, verb = verb, use = p.use, far = not hover.near}

# ------------------------------------------------------------------ hands
var low := false ## you want to be down
## Down while the key is held, or down at one press and up at the next (settings). Under a table you stay down until there is room.
func _low() -> void:
	if not you.has_method("crouch"): return
	if sett.get("crouch_hold", false): low = Keys.held("crouch") and you.enabled if not testing else low
	if g.state.sitting or g.state.hiding or g.state.small: low = false
	you.crouch(low) # under the desk they stay down by themselves and come up outside

func leave_focus() -> void:
	if you.focus_id == "": return
	you.leave(); held_btn = {}; aim = Vector2(0.5, 0.5); term_buf = ""

func primary() -> void:
	if paper.shown: paper.point(aim, you.cam)
	match mode:
		MENU:
			if paper.shown: _on_paper()
			else: title.press()
			return
		PAUSE, CARD: _on_paper(); return
		SCENE:
			if stage.T > 0.6: stage.skip()
			return
	if mode != PLAY or intro > 0.0: return
	g.poke(); var s := g.state
	if s.over: return
	if s.menu != null:
		if ui.hover >= 0: g.choose(ui.hover)
		return
	if s.reading != null:
		if not paper.press() and paper.beside(): g.close_read()
		return
	if s.hiding: g.act("locker"); return
	if s.peeping: g.act("peephole"); return
	if hover.is_empty() or not hover.near: return
	use(hover)
func _on_paper() -> void: if not paper.press() and (mode == MENU or mode == PAUSE and paper.as_book) and paper.beside(): paper_back()

func use(h: Dictionary) -> void:
	var s := g.state; var id: String = h.id; var a = h.arg; var p := g.prompt(id); print("  ", id, "" if a == null else " " + str(a), "" if s.held == null else "  with " + str(s.held))
	if p.is_empty(): return
	you.touch(h)
	if p.use and not (you.focus_id == id and a != null and str(a) not in ["cover", "knob", "dial"]):
		if id == "redbutton" and s.held == "cat": you.swing = 0.6
		you.swing = 1.0; g.act(id); return
	if id == "redbutton":
		if not s.cover: g.act(id); return
		if str(a) == "cover": return
		held_btn = {kind = "red", t = 0.0, on = false}; room.red_down = true; return
	if a == null or str(a) in ["cover"]:
		match id:
			"radio": if you.focus_id == "radio": g.act("radio", "power"); return
			"safe", "noticeboard", "terminal", "vending", "thermostat": if you.focus_id == id: return
			"phone": if you.focus_id == id and not s.ring: return
			"year": return
			"mu_a", "mu_b", "mu_c": if you.focus_id == "" and you.focus(id): return # from the chair a knob is too small to turn: lean in first
		var ringing: bool = id == "phone" and s.ring != null; if id not in ["terminal"]: g.act(id)
		if s.over or s.menu != null or s.reading != null: return
		_press_look(id, h)
		if (you.VIEWS.has(id) or id.begins_with("mu_")) and not (id == "safe" and s.safe.open) and not (id == "locker" and (s.locker.open or s.hiding)) and you.focus_id != id:
			if g.can_reach(id) and you.focus(id): aim = Vector2(0.5, 0.5); if id == "terminal": term_buf = ""
		if ringing: return
		return
	_part(id, a, h)

## A thing with parts: which key, which dot, which breaker.
func _part(id: String, a, h: Dictionary) -> void:
	var s := g.state
	match id:
		"keypad": room.press_part("key_" + ("C" if str(a) == "C" else str(a))); g.act(id, a)
		"pattern": held_btn = {kind = "pattern", dots = [a]}; _dots(); snd.play("tick")
		"matrix": held_btn = {kind = "paint", to = not s.matrix[a], seen = {a: true}}; g.act(id, a)
		"colour": room.press_part("colour_%d" % a); room.col_lit[a] = 0.3; g.act(id, a)
		"roman": room.press_part("roman_%d" % a); g.act(id, a)
		"year": held_btn = {kind = "year", d = a, t = 0.45}; room.press_part("year_left" if a < 0 else "year_right"); g.act(id, a * (10 if Keys.held("run") else 1))
		"phone":
			if str(a) == "H" and s.phone.line == null and not s.ring and you.focus_id != "phone": g.act(id); you.focus("phone"); return
			g.act(id, a); if you.focus_id != "phone" and not s.over and s.menu == null: you.focus("phone")
		"vending": room.press_part("vk_" + str(a)); g.act(id, a)
		"locker": g.act(id, a)
		"safe":
			if you.focus_id != "safe": you.focus("safe")
			else: g.act(id, int(roundf(fposmod(room.k.get("dial_to", 0.0), 100.0))))
		"radio": held_btn = {kind = "radio"}; if you.focus_id != "radio": you.focus("radio")
		"thermostat":
			if you.focus_id != "thermostat": you.focus("thermostat")
			else: g.act(id, 1 if h.point.z < room.n.therm_dial.global_position.z else -1)
		"fusebox": g.act(id, a)
		_: g.act(id, a)
func _press_look(id: String, h: Dictionary) -> void:
	if id.begins_with("green") : room.press_part("green_" + id.substr(5))
	elif id == "reset": room.press_part("reset")
	elif id in ["bell", "alarm", "panic", "intercom"]: room.press_part(id)
	elif id == "lift": room.press_part("lift_call")
	elif id == "lightswitch": room.k.cord = 1.0; room.k.bulb_kick = 0.10
	elif id == "chair" and h.is_empty(): pass

func release() -> void:
	paper.release(); var h := held_btn; held_btn = {}
	match h.get("kind", ""):
		"red":
			room.red_down = false
			if h.on: g.release()
			if not g.state.over: g.act("redbutton")
		"pattern":
			g.act("pattern", h.dots); get_tree().create_timer(0.6, false).timeout.connect(func(): if held_btn.is_empty(): _dots())
func _dots() -> void:
	var on: Array = held_btn.get("dots", [])
	for i in range(1, 10): room.n["doton_%d" % i].visible = i in on if room.n.has("doton_%d" % i) else false

func _holding(dt: float) -> void:
	if held_btn.is_empty(): return
	if held_btn.kind == "red":
		held_btn.t += dt
		if not held_btn.on and held_btn.t > 0.5: held_btn.on = true; g.press("redbutton")
	elif held_btn.kind == "pattern" and hover.get("id") == "pattern" and hover.arg != null:
		if hover.arg not in held_btn.dots: held_btn.dots.append(hover.arg); snd.play("tick"); _dots()
	elif held_btn.kind == "paint" and hover.get("id") == "matrix":
		if not held_btn.seen.has(hover.arg): held_btn.seen[hover.arg] = true; if g.state.matrix[hover.arg] != held_btn.to: g.act("matrix", hover.arg)
	elif held_btn.kind == "year":
		held_btn.t -= dt
		if held_btn.t <= 0.0: held_btn.t = 0.09; g.act("year", held_btn.d * (10 if Keys.held("run") else 1))

func secondary() -> void:
	match mode:
		MENU: if paper.shown: paper_back()
		PAUSE:
			if from_where != "notebook" and paper.draw_page.get_method() != "pause": paper_back()
			else: forms.put_away(); resume()
		PLAY:
			if g.state.reading != null: g.close_read()
			elif you.focus_id: leave_focus()
func wheel(d: int) -> void:
	if mode in [MENU, PAUSE, CARD] and forms.wheel(d): return
	if mode != PLAY or intro > 0.0: return
	g.poke(); var s := g.state
	if s.reading != null: forms.turn(d, g.doc(s.reading).pages.size()); return
	if s.menu != null: return
	var on: String = you.focus_id if you.focus_id else ""
	if on == "radio": g.act("radio", s.radio.f - d * 0.1); return
	if on == "safe": room.k.dial_to = roundf(room.k.get("dial_to", 0.0) - d); snd.play("dialtick"); return
	if on == "thermostat": g.act("thermostat", -d); return
	if on in ["mu_a", "mu_b", "mu_c"]: g.act(on, -d); return
	if on != "": return
	cycle(d)
func cycle(d: int) -> void:
	var v: Array = g.state.inv; ui.tray = 3.0
	if v.is_empty(): return
	var i: int = (v.find(g.state.held) if g.state.held else -1) + d
	if i < -1: i = v.size() - 1
	if i >= v.size() or i == -1:
		if g.state.held: g.hold(g.state.held)
	else: g.hold(v[i])

# ------------------------------------------------------------------ mouse and keys
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:   # let go of shared models and materials while there is still a renderer to give them back to
		if Chamber.props: Chamber.props.free(); Chamber.props = null
		Chamber.mats.clear(); Mats.cache.clear(); TexSize.drop(); return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if g and mode != LOADING: keep()
		_out(); return
	if testing or mode == LOADING: return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false; lost_at = Time.get_ticks_msec(); if mode == PLAY: release()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focused = true; if mode == PLAY and lost_at: g.was_away((Time.get_ticks_msec() - lost_at) / 1000.0)

func _input(e: InputEvent) -> void:
	if mode == LOADING or testing and not e.has_meta("test"): return
	var sz := get_viewport().get_visible_rect().size
	if e is InputEventMouseMotion:
		if e.relative.length() > 1.0 and mode == PLAY: g.poke()
		if (mode in [PLAY, SCENE]) if testing else Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if held_btn.get("kind") == "radio": g.act("radio", g.state.radio.f + e.relative.x * 0.02); return
			if pointer_free(): aim = (aim + e.relative * 0.9 / sz).clamp(Vector2(0.01, 0.01), Vector2(0.99, 0.99))
			elif mode == PLAY and intro <= 0.0 and spin <= 0.0: you.look(e.relative)
		else: aim = (e.position / sz).clamp(Vector2.ZERO, Vector2.ONE)
	elif e is InputEventMouseButton:
		if forms.asking and e.pressed and e.button_index not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: forms.answer(-e.button_index)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed and mode in [MENU, PAUSE, CARD] and (testing or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED): aim = (e.position / sz).clamp(Vector2.ZERO, Vector2.ONE)
			if e.pressed: primary()
			else: release()
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed: secondary()
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: wheel(-1)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: wheel(1)
		elif Keys.of(-e.button_index): var k := InputEventKey.new(); k.pressed = e.pressed; _key(k, -e.button_index) # the other buttons are keys like any other
	elif e is InputEventKey: _key(e)
	elif e is InputEventPanGesture: _pan(e.delta.y)

## Two fingers on a trackpad, or one on the back of a Magic Mouse: a stream of small moves that runs on for a while by itself. It becomes steps of the wheel, never faster than a hand can follow.
var panned := 0.0
var pan_at := 0
var pan_step := 0
func _pan(d: float) -> void:
	var now := Time.get_ticks_msec(); if now - pan_at > 250 or d * panned < 0.0: panned = 0.0
	pan_at = now; panned += d
	if absf(panned) < 1.0: return
	if now - pan_step < (350 if paper.shown or you.focus_id == "" else 60): panned = signf(panned); return # leaves and pockets one by one, dials quickly
	pan_step = now; var to := int(signf(panned)); panned = 0.0; wheel(to)

func _key(e: InputEventKey, code := 0) -> void:
	var c := code if code else int(e.physical_keycode); var s := g.state; var act := Keys.of(c)
	if Keys.mac and e.pressed and e.meta_pressed: # with Cmd nothing is meant for the room
		if c == KEY_F and not e.echo: set_opt("fullscreen", DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN) # (the green button may have changed it)
		return
	if e.pressed and not e.echo and forms.asking: forms.answer(c); return
	if mode == PAUSE and paper.shown and forms.book_key(e, c, act): return
	if e.pressed and (c == KEY_F11 or e.alt_pressed and c == KEY_ENTER):
		if not e.echo: set_opt("fullscreen", not sett.fullscreen)
		return
	if not e.pressed:
		if act == "use": release()
		return
	if e.echo and c != KEY_BACKSPACE: return
	if mode == SCENE:
		if (c in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE] or act == "use") and stage.T > 0.6: stage.skip()
		return
	if mode in [MENU, PAUSE, CARD] and (c in [KEY_LEFT, KEY_RIGHT] or act in ["left", "right"]) and forms.wheel(1 if c == KEY_RIGHT or act == "right" else -1): return
	if mode == MENU:
		if c == KEY_ESCAPE and paper.shown: paper_back()
		return
	if mode == PAUSE:
		if c == KEY_ESCAPE:
			if paper.draw_page.get_method() == "pause": resume()
			else: paper_back()
		elif act == "journal" and paper.draw_page.get_method() == "pause": forms.show_journal()
		return
	if mode == CARD:
		if c == KEY_R or c == KEY_ENTER: begin()
		elif c == KEY_ESCAPE:
			if paper.as_card: go_home()
			else: paper_back()
		return
	if intro > 0.0: return
	g.poke(); konami = konami + 1 if c == KONAMI[konami] else (1 if c == KONAMI[0] else 0)
	if konami == KONAMI.size(): konami = 0; g.act("konami"); return
	var digit := c - KEY_0 if c >= KEY_0 and c <= KEY_9 else (c - KEY_KP_0 if c >= KEY_KP_0 and c <= KEY_KP_9 else -1)
	if s.menu != null:
		if digit >= 1: g.choose(digit - 1)
		elif act == "use" and ui.hover >= 0: g.choose(ui.hover)
		elif c == KEY_ESCAPE: pause()
		return
	if s.reading != null:
		var n: int = g.doc(s.reading).pages.size()
		if c == KEY_ESCAPE or act == "next": g.close_read()
		elif act == "journal": notebook()
		elif c in [KEY_RIGHT, KEY_SPACE] or act in ["right", "use"]:
			if forms.page < n - 1: forms.turn(1, n)
			else: g.close_read()
		elif c == KEY_LEFT or act == "left": forms.turn(-1, n)
		return
	var on := you.focus_id
	if on:
		if c == KEY_ESCAPE: leave_focus(); return
		match on:
			"terminal":
				if c in [KEY_ENTER, KEY_KP_ENTER]: var l := term_buf; term_buf = ""; g.act("terminal", l)
				elif c == KEY_BACKSPACE: term_buf = term_buf.left(-1); snd.play("key2")
				elif e.unicode >= 32 and e.unicode < 127 and term_buf.length() < 28: term_buf += char(e.unicode).to_upper(); snd.play("key2")
				return
			"phone":
				if digit >= 0: g.act("phone", str(digit)); return
				if c in [KEY_ENTER, KEY_KP_ENTER]: g.act("phone", "D"); return
				if c == KEY_BACKSPACE: g.act("phone", "C"); return
			"vending":
				if digit in range(1, 7): _part("vending", str(digit), {}); return
				if c >= KEY_A and c <= KEY_F: _part("vending", char(c), {}); return
			"safe":
				if c in [KEY_LEFT, KEY_RIGHT]: wheel(1 if c == KEY_LEFT else -1); return
				elif c == KEY_ENTER: _part("safe", "dial", {}); return
			"locker": if digit in range(1, 4): g.act("locker", digit - 1); return
			"radio": if c in [KEY_LEFT, KEY_RIGHT]: g.act("radio", s.radio.f + (0.1 if c == KEY_RIGHT else -0.1)); return
			"thermostat": if c in [KEY_UP, KEY_DOWN]: g.act("thermostat", 1 if c == KEY_UP else -1); return
		if act == "next" or act in Keys.WALK and c not in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]: leave_focus()
		elif act == "use": primary()
		elif act == "torch": g.act("flashlight")
		elif act == "journal": notebook()
		return
	if hover.get("id") == "keypad" and hover.near and digit >= 0: _part("keypad", digit, {}); return
	if c == KEY_ESCAPE: pause(); return
	match act:
		"pause": pause()
		"use": primary()
		"torch": g.act("flashlight")
		"self": if s.held: g.self_use()
		"pockets": ui.tray = 0.0 if ui.tray > 0.5 else 8.0
		"journal": notebook()
		"next": cycle(1)
		"crouch": if not sett.get("crouch_hold", false): low = not low
		"forward", "back", "left", "right":
			if s.peeping: g.act("peephole")
			elif s.sitting: g.act("chair")
		"": if digit >= 1 and digit <= s.inv.size(): ui.tray = 3.0; g.hold(s.inv[digit - 1])
