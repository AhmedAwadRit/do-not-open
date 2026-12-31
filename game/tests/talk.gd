extends Node
## Pressing the same thing again and again: every press reaches the rules, the words stand there once and are spoken once. Then: what somebody else says is never lost.
## bash tools/gd.sh --resolution 640x360 --windowed res://tests/talk.tscn -- --fresh
var m: Node
var bad := 0
func _ready() -> void:
	Store.ephemeral = true; get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(640, 360); m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m); var t0 := Time.get_ticks_msec()
	while m.mode == m.LOADING:
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > 200000: print("ERROR the game does not load"); get_tree().quit(1); return
	m.title.leave(); m.begin(); m.intro = 0.0; m.black = 0.0; m.g.state.flash = true; await wait(0.5); m.set_process(true); var ui: UI = m.ui; var snd: Audio = m.snd; var asked := [0]; var heard := [0]; m.g.said.connect(func(_w, t, _d): asked[0] += int("boarding" in t or "Hello" in t)); ui.voiced.connect(func(_w, t): heard[0] += int("boarding" in t or "Hello" in t))
	# one thing, ten times (it says something else the first two times)
	for i in 3: press("window"); await wait(0.1)
	ui.clear(); ui.tried.clear(); await wait(0.4); asked[0] = 0; heard[0] = 0; var most := 0
	for i in 10: press("window"); await wait(0.12); most = maxi(most, count(ui, "boarding"))
	await wait(0.3); ok("10 presses: %d reach the rules" % asked[0], asked[0] == 10); ok("the line stands there %d times at most" % most, most == 1); ok("its voice is asked for %d times" % heard[0], heard[0] == 1)
	while count(ui, "boarding") > 0: await wait(0.1)
	await wait(0.9); press("window"); await wait(0.15); ok("when it is over it can be asked for again", count(ui, "boarding") == 1)
	# the same with a real voice over the loudspeaker
	for i in 6: press("camera"); await wait(0.1)
	ui.clear(); ui.tried.clear(); await wait(0.5); asked[0] = 0; heard[0] = 0; var voices := snd.talk_id
	for i in 10: press("camera"); await wait(0.15)
	ok("Control, 10 presses: %d reach the rules, %d voice" % [asked[0], snd.talk_id - voices], asked[0] == 10 and snd.talk_id - voices == 1 and heard[0] == 1)
	# the red button counts to 25 (the first press lifts its cover)
	ui.clear(); press("redbutton"); var was: int = m.g.state.presses; for i in 12: press("redbutton"); await wait(0.03)
	ok("12 presses on the button count %d" % (m.g.state.presses - was), m.g.state.presses - was == 12); ok("the queue is %d long" % ui.lines.size(), ui.lines.size() <= 13)
	# somebody speaks while you go on pressing: every line of theirs is seen
	ui.clear(); ui.tried.clear(); var told := ["Good evening, guard.", "This is a test of the line.", "Thank you for holding it."]; var seen := {}; var both := 0; ui.voiced.connect(func(_w, t): seen[t] = true)
	ui.ticking = true; for t: String in told: ui.say("control", t)
	ui.ticking = false; var t1 := 0.0
	while t1 < 14.0 and not told.all(func(t): return seen.has(t)): press(["window", "plant", "calendar", "clock"][int(t1 * 5.0) % 4]); await wait(0.2); t1 += 0.2; both = maxi(both, ui.on_glass().filter(func(l): return not l.sound).size())
	ok("three lines of Control, all shown (%.1f s)" % t1, told.all(func(t): return seen.has(t))); ok("one voice at a time (%d)" % both, both <= 1)
	# keys: another one for the torch, crouching by pressing and by holding, a key asked for by the form
	m.g.close_read(); m.begin(); m.intro = 0.0; await wait(0.5); ui.clear(); m.set_opt("keys", {torch = [KEY_G, 0]}); var lit: bool = m.g.state.flash; key(KEY_F); await wait(0.1); ok("the old key does nothing", m.g.state.flash == lit); key(KEY_G); await wait(0.1); ok("the new key is the torch", m.g.state.flash != lit)
	key(KEY_C); await wait(0.1); var a: bool = m.low; key(KEY_C); await wait(0.1); ok("pressed once: down, pressed again: up", a and not m.low)
	m.set_opt("crouch_hold", true); key(KEY_C, 1); await wait(0.1); a = m.low; key(KEY_C, 0); await wait(0.1); ok("held: down only as long as it is held (needs a real key: %s)" % a, not m.low); m.set_opt("crouch_hold", false)
	m.pause(); await wait(0.3); m.show_settings(); m.forms.part = 5; await wait(0.8); m.forms.asking = ["run", 1]; key(KEY_H); await wait(0.1); ok("the form takes the key", Keys.now.run[1] == KEY_H and m.sett.keys.has("run")); m.forms.asking = ["run", 1]; key(KEY_ESCAPE); await wait(0.1); ok("Esc leaves it and does not close the form", Keys.now.run[1] == KEY_H and m.paper.shown and m.mode == m.PAUSE); m.set_opt("keys", {}); m.resume()
	# writing in the back of the journal: letters are letters, not commands
	var idle := 0.0; for i in 30: var t2 := Time.get_ticks_usec(); await get_tree().process_frame; idle = maxf(idle, (Time.get_ticks_usec() - t2) / 1000.0)
	var slow := 0.0; m.notebook(); for i in 30: var t2 := Time.get_ticks_usec(); await get_tree().process_frame; slow = maxf(slow, (Time.get_ticks_usec() - t2) / 1000.0)
	var first := slow; m.paper_back(); await wait(0.6); slow = 0.0; var t3 := Time.get_ticks_usec(); m.notebook(); t3 = Time.get_ticks_usec() - t3; for i in 30: var t2 := Time.get_ticks_usec(); await get_tree().process_frame; slow = maxf(slow, (Time.get_ticks_usec() - t2) / 1000.0)
	print("        opening the journal: the longest picture took %d ms the first time, %d ms the second; reading what is in it %.1f ms; with nothing going on %d ms" % [first, slow, t3 / 1000.0, idle]); await wait(0.5); var b: Notebook = m.forms.book; b.to_part(b.notes_part()); await wait(0.6); key(KEY_ENTER); for q: Array in [[KEY_J, "j"], [KEY_F, "f"], [KEY_BACKSPACE, ""], [KEY_1, "1"], [KEY_ENTER, ""], [KEY_E, "e"]]: key(q[0], 2, q[1])
	ok("written: %s" % b.own().c_escape(), b.own() == "j1\ne" and m.paper.shown); key(KEY_ESCAPE); ok("Esc puts the pencil away first", not b.writing and m.paper.shown); key(KEY_ESCAPE); await wait(0.3); ok("and then shuts the journal; you are back in the room", not m.paper.shown and m.mode == m.PLAY); ok("the notes are kept", m.g.save.own_notes == "j1\ne")
	print("TALK %s" % ("PASS" if bad == 0 else "FAIL %d" % bad)); get_tree().quit(bad)
## down: 1 only down, 0 only up, 2 both
func key(c: int, down := 2, letter := "") -> void:
	for d: int in [1, 0]:
		if down != 2 and down != d: continue
		var e := InputEventKey.new(); e.physical_keycode = c as Key; e.keycode = c as Key; e.unicode = letter.unicode_at(0) if letter else 0; e.pressed = d == 1; e.set_meta("test", true); m._input(e)
func press(id: String) -> void: m.g.act(id)
func count(ui: UI, words: String) -> int: return ui.lines.filter(func(l): return words in l.whole).size()
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func ok(what: String, yes: bool) -> void: print("  %s  %s" % ["ok  " if yes else "BAD ", what]); bad += 0 if yes else 1
