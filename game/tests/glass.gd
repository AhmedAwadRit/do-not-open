extends Node
## Every screen of the interface once, in the real game: captions, prompts, pockets, choices, papers, forms, the report.
## bash tools/gd.sh --resolution 1280x720 --windowed res://tests/glass.tscn -- --fresh out=ABSOLUTE_FOLDER size=1280x720 [only=menu,words,papers,forms,end,big,people]
var m: Node
var out := ""
var only := PackedStringArray()
func _ready() -> void:
	Store.ephemeral = true; var ws := Vector2i(1280, 720)
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		match a.get_slice("=", 0):
			"out": out = v
			"size": ws = Vector2i(v.get_slice("x", 0).to_int(), v.get_slice("x", 1).to_int())
			"only": only = v.split(",")
	if not OS.get_cmdline_user_args().has("--fresh"): print("ERROR add --fresh: without it the game takes the whole screen and the mouse"); get_tree().quit(1); return
	DirAccess.make_dir_recursive_absolute(out); get_window().mode = Window.MODE_WINDOWED; get_window().size = ws
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m); var t0 := Time.get_ticks_msec()
	while m.mode == m.LOADING:
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > 200000: print("ERROR the game does not load"); get_tree().quit(1); return
	m.tuning = false; m._quality(2); await wait(1.0)
	if want("menu"): await shot("menu")
	m.title.leave(); m.begin(); m.g.state.flash = true; await wait(1.4); m.intro = 0.0; m.black = 0.0; var ui: UI = m.ui
	if want("words"): await words(ui)
	if want("papers"): await papers()
	if want("forms"): await forms_()
	if want("end"): await end_()
	if want("big"): await big()
	if want("pause"):
		m.mode = m.PLAY; m.pause(); await wait(0.9)
		for c: Array in [["f_pause_low_right", 0.80, 0.90], ["f_pause_low", 0.50, 0.97], ["f_pause_low_left", 0.22, 0.90], ["f_pause_high", 0.72, 0.10]]: m.aim = Vector2(c[1], c[2]); await wait(0.6); await shot(c[0]) # the hand with the torch follows the pointer, behind the page
		get_window().size = Vector2i(1920, 1080); await wait(0.6); await shot("big_pause"); m.resume(); get_window().size = ws
	if want("people"): var two: Node = load("res://tests/snapshot.tscn").instantiate(); add_child(two); await two.done
	print("glass done"); get_tree().quit()
func want(k: String) -> bool: return only.is_empty() or only.has(k)
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(out + "/" + n + ".jpg", 0.93); print("shot ", n)
func fresh() -> void: m.ui.clear(); m.ui.saved = 0.0; await wait(0.3)
func words(ui: UI) -> void:
	m.g.act("lightswitch"); m.you.place(Vector3(0.25, 0, 0.35), 0.0, -0.05); await wait(0.8); await shot("w_keys"); await fresh(); m.hint_left = 0.0; await wait(0.8)
	ui.say("control", "Evening. You are at your desk, which is good. The desk is the part of the room that is not the door."); ui.say("door", "Hello."); await wait(0.6); await shot("w_two"); await fresh()
	ui.say("door", "I have been thinking about what you said. You did not say anything, which is what I have been thinking about, and I would like you to know that I took it well."); await wait(0.5); await shot("w_long_1"); await wait(4.6); await shot("w_long_2"); await fresh()
	m.sett.captions_sound = true; ui.heard("doorknocks", [3, 1]); ui.say("you", "Three. Then one."); await wait(0.5); await shot("w_sound"); await fresh()
	m.sett.cap_color = 1; m.sett.cap_size = 2; ui.say("operator", "You are caller number nine. There are nine callers in front of you."); ui.say("door", "Who is it?"); await wait(0.5); await shot("w_large"); m.sett.cap_color = 2; m.sett.cap_size = 0; await wait(0.1); await shot("w_contrast"); m.sett.cap_color = 0; m.sett.cap_size = 1; m.sett.captions_sound = false; await fresh()
	ui.open_menu({who = "door", text = "Would you like to know what is behind me?", choices = [{t = "Yes"}, {t = "No, and please stop asking through the letterbox"}, {t = "Say nothing"}]}); m.aim = Vector2(0.5, 0.74); await wait(0.7); await shot("w_menu"); ui.close_menu(); await fresh()
	for id in ["torch", "coin", "ironkey", "mug", "crisps", "redcard", "keycard", "battery"]: if GameRules._Codes.ITEMS.has(id): m.g.give(id)
	m.you.place(Vector3(0.0, 0, -0.35), 0.0, -0.35); await wait(0.8); ui.tray = 5.0; ui.note("Rule 4: do not eat at the desk. Noted."); ui.note("Rule 2: noted.", true); ui._mark("Saved"); await wait(0.7); await shot("w_tray"); m.g.state.held = null; ui.held = ""; await fresh()
	for v in [[0.0, 0.2, PI, -0.05], [0.0, -0.6, 0.0, -0.5], [0.9, 0.2, -PI / 2, -0.1]]: m.you.place(Vector3(v[0], 0, v[1]), v[2], v[3]); await wait(0.5); await shot("w_point_%d" % int(v[2] * 10))
func papers() -> void:
	var docs := {}; docs.merge(GameRules._Texts.DOCS); docs.merge(Documents.DOCS)
	for id: String in docs:
		for i in m.g.doc(id).pages.size(): await hold(id, i)
	m.ui.plain = true; m.ui.plain_words = m.forms.plain(m.paper); await wait(0.4); await shot("p_plain"); m.ui.plain = false; await wait(0.3); m.g.state.reading = null
	for k: String in GameRules._Texts.LETTERS: var v = GameRules._Texts.LETTERS[k]; var q: Dictionary = v if v is Dictionary else {text = v}; m.paper.open(func(p): m.forms.letter(p, q)); await wait(0.45); await shot("p_letter_" + k)
	var n4: Dictionary = GameRules._Texts.LETTERS.n4; m.g.menu("other", n4.text, [{t = "Draw it on the wall"}, {t = "I was given a number, yes"}, {t = "Put the letter away"}], {letter = true, art = "S"}); await wait(0.9); await shot("p_letter_asked"); m.g.state.menu = null; m.ui.close_menu()
	m.paper.close(); await wait(0.4)
func hold(id: String, i: int, name := "") -> void: m.g.state.reading = id; m.forms.page = i; m.paper.open(func(p): m.forms.read(p, id, m.g.doc(id))); m.aim = Vector2(0.5, 0.55); await wait(0.45); await shot(name if name else "p_%s_%d" % [id, i + 1])
## The list for a window of 1920 x 1080.
func big() -> void:
	get_window().size = Vector2i(1920, 1080); await wait(0.6)
	for i in 7: await hold("handbook", i, "big_handbook_%d" % (i + 1))
	await hold("phonecard", 0, "big_phonecard"); m.g.state.reading = null
	var k: String = GameRules._Texts.LETTERS.keys()[3]; var v = GameRules._Texts.LETTERS[k]; m.paper.open(func(p): m.forms.letter(p, v if v is Dictionary else {text = v})); await wait(0.5); await shot("big_letter"); m.paper.close(); await wait(0.4)
	m.g.start(); m.mode = m.PLAY; m.pause(); await wait(0.9); await shot("big_pause") # after an ending there is no shift to pause
	for i in 5: m.forms.part = i; m.show_settings(); await wait(0.5); await shot("big_settings_%d" % i)
	m.forms.picked = "notforme"; m.forms.drawer = 0; m.paper.open(m.forms.reports); await wait(0.5); await shot("big_reports"); m.forms.leaf = 0; m.forms.wheel(0); m.paper.open(m.forms.journal); await wait(0.5); await shot("big_notebook"); m.resume(); await wait(0.4)
	var worst: Dictionary = GameRules._Endings.LIST[0]
	for e: Dictionary in GameRules._Endings.LIST: if e.text.length() > worst.text.length(): worst = e
	m.g.save.found[worst.id] = 1; m.ending = worst; m.mode = m.CARD; m.paper.open(func(p): m.forms.report(p, worst, true), true); await wait(6.5); await shot("big_report_long"); m.forms.drawer = GameRules._Endings.DRAWERS.find(worst.drawer); m.forms.picked = worst.id; m.paper.open(m.forms.reports); await wait(0.6); await shot("big_filed_long"); m.go_home(); await wait(2.0); await shot("big_title")
func forms_() -> void:
	m.pause(); m.aim = Vector2(0.46, 0.37); await wait(1.0); await shot("f_pause")
	for i in 5: m.forms.part = i; m.show_settings(); m.aim = Vector2(0.52, 0.42); await wait(0.9); await shot("f_settings_%d" % i)
	for id: String in Journal.ENTRIES: m.g.save.seen[id] = 1 + m.g.save.seen.size() / 9
	m.g.save.read_upto = m.g.save.seen.size() - 4; m.forms.show_journal(); await wait(0.9); await shot("f_notebook"); m.g.save.found = {notforme = 2, abandoned = 1, endofshift = 1}; m.g.save.hinted = {exemplary = true}; m.forms.picked = "notforme"; m.show_reports(); await wait(0.9); await shot("f_reports"); m.resume(); await wait(0.5)
func end_() -> void:
	m.g.start(); m.mode = m.PLAY; m.g.end("endofshift"); await wait(2.2); await shot("e_scene"); m.stage.skip(); await wait(1.2); await shot("e_card_typing"); await wait(5.0); await shot("e_card"); m.forms.again(); await wait(1.6); await shot("e_again")
