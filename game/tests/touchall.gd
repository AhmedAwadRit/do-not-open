extends Node
## Looks at everything in the room, clicks it and uses what is in the hand on it, and says the name of each thing first, so that an error in the output has an address.
## Meant for the release engine: bash tools/release_tests.sh touchall [half=0|1] [round=2]     Also: bash tools/gd.sh --windowed --resolution 640x360 res://tests/touchall.tscn -- --fresh
var m: Node
func frames(n: int) -> void: for i in n: await get_tree().process_frame
var still := []
func _state() -> String:
	var s: Dictionary = m.g.state.duplicate()
	for k in ["t", "real", "idle", "gaze", "gaze_at", "said_at", "ch_for", "stuffy", "figure_watch"]:
		s.erase(k)
	return JSON.stringify(s)
func _page(n: String, draw: Callable, book := false) -> void: printerr("# page ", n); m.paper.open(draw, false, book); await frames(3); m.paper.close(); await frames(1)
func begin_again() -> void: m.g.reset(); m.begin(); m.intro = 0.0; m.black = 0.0; m.black_to = 0.0; await frames(2)
func _ready() -> void:
	Store.ephemeral = true; var half := -1; var rounds := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("half="): half = int(a.substr(5))
		if a.begins_with("round="): rounds = int(a.substr(6))
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(0); AudioServer.set_bus_mute(0, true)
	var f = m.forms; var E := GameRules._Endings
	if "pages" in OS.get_cmdline_user_args(): # every page first, as the menu shows them, and then with half of the reports filed
		for pass_ in 2:
			printerr("# pages, pass ", pass_)
			for i in f.PARTS.size(): f.part = i; await _page("settings %d" % i, f.settings)
			await _page("pause", f.pause)
			for i in E.DRAWERS.size(): f.drawer = i; await _page("reports %d" % i, f.reports)
			for e: Dictionary in E.LIST.slice(0, 20): f.drawer = E.DRAWERS.find(e.drawer); f.picked = e.id; await _page("ask " + e.id, f.reports); await _page("report " + e.id, func(p): f.report(p, e, true))
			for i in 9: f.book.part = i; await _page("journal %d" % i, f.journal, true)
			for e: Dictionary in E.LIST.slice(0, 80): m.g.save.found[e.id] = 1 + e.n % 3
			m.g.save.hints = 2
		m.g.save.found = {}
	m.title.leave(); await begin_again(); var all: Array[Area3D] = []
	for a: Area3D in m.room.find_children("*", "Area3D", true, false): if a.has_meta("spot"): all.append(a)
	printerr("# things: ", all.size()); var ended := 0; var hits := 0; var done := 0; var held := ["", "screwdriver", "mug", "coin", "torch"]
	for r in rounds:
		for i in all.size():
			if half >= 0 and i % 2 != half: continue
			var a := all[i]; if not is_instance_valid(a): continue
			var q: Vector3 = (a.get_child(0) as Node3D).global_position if a.get_child_count() else a.global_position; var you: Player = m.you
			var from := Vector3(clampf(lerpf(q.x, 0.0, 0.5), -1.2, 1.1), 0, clampf(lerpf(q.z, 0.2, 0.55), -0.6, 1.2))
			if r > 0: var h: String = held[(i + r) % held.size()]; if h: m.g.give(h); m.g.state.held = h
			printerr("# ", a.get_meta("spot"), " ", a.get_meta("arg") if a.has_meta("arg") else "-", "  in hand: ", m.g.state.held)
			if you.focus_id != "": m.leave_focus(); await frames(1)
			m.g.state.reading = null; m.g.state.menu = null; m.g.state.hiding = false; m.g.panels = r % 2 == 1
			if m.paper.shown: m.paper.close()
			you.place(from, 0.0); await frames(1); var to := q - you.cam.global_position; you.yaw = atan2(-to.x, -to.z); you.pitch = atan2(to.y, Vector2(to.x, to.z).length()); m.aim = Vector2(0.5, 0.5); await frames(2)
			hits += int(m.hover.get("id", "") == a.get_meta("spot")); var was := _state(); var id: String = a.get_meta("spot")
			var h := {id = id, arg = a.get_meta("arg") if a.has_meta("arg") else null, point = q, normal = (you.cam.global_position - q).normalized(), near = true, area = a}
			m.g.prompt(id); m.hover = h; m.use(h); await frames(2); m.release(); await frames(2)
			if m.g.state.menu: m.g.choose(0); await frames(2)
			if you.focus_id != "" and r % 2 == 0: # leaning in: the wheel, the parts under the pointer, and the keys
				printerr("#   leaning in to ", you.focus_id); await frames(14)
				for w in [1, 1, -1]: m.wheel(w); await frames(1)
				m.primary(); await frames(2); m.release()
				for c: int in [KEY_1, KEY_A, KEY_2, KEY_H, KEY_ENTER]: var k := InputEventKey.new(); k.physical_keycode = c; k.keycode = c; k.unicode = c; k.pressed = true; k.set_meta("test", 1); m._input(k); await frames(1)
			if _state() != was: done += 1
			else: still.append(id)
			if m.g.state.over or m.mode != m.PLAY: ended += 1; await frames(40); m.stage.skip(); await frames(3); await begin_again()
	print("nothing came of: ", still)
	printerr("# looking round"); await frames(200)
	print("TOUCHALL finished, ", ended, " nights ended, ", hits, " seen, ", done, " did something"); get_tree().quit()
