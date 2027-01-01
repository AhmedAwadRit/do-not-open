extends SceneTree
## Plays one walkthrough for every ending, then checks the rules one by one: the desk as it was, then the desk with covers.
## Prints a line per failure, then "PASS n/n" (exit 0) or "FAIL n/n" (exit 1).

const Rules := preload("res://core/game.gd")
const Room := preload("res://core/world.gd")
const Book := preload("res://core/endings.gd")
const Texts_ := preload("res://core/texts.gd")
const Codes_ := preload("res://core/codes.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Clues := preload("res://tests/clues.gd")
const Panels_ := preload("res://core/panels.gd")
const Documents_ := preload("res://core/documents.gd")
const Journal_ := preload("res://core/journal.gd")
const Routes_ := preload("res://core/routes.gd")
const Machine_ := preload("res://core/machine.gd")
const Quiet_ := preload("res://core/quiet.gd")
const Pace_ := preload("res://core/pace.gd")
const JumpTo := preload("res://tests/jump_to.gd")
const Words := preload("res://tests/words.gd")

const EXPECTED_ENDINGS := 156


## Counts anything the engine complains about, so that a script error cannot hide behind a passing check.
class Complaints extends Logger:
	var seen: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		seen.append("%s:%d %s %s" % [file, line, code, rationale])


## What a game told its listeners.
class Ear extends RefCounted:
	var lines: Array = []
	var sounds: Array = []
	var effects: Array = []
	var other: Array = []

	func _init(g) -> void:
		g.said.connect(func(who, text, _dur): lines.append([who, text]))
		g.sfx.connect(func(id, arg): sounds.append([id, arg]))
		g.fx.connect(func(id, arg): effects.append([id, arg]))
		g.menu_opened.connect(func(menu): other.append(["menu", menu.text]))
		g.term.connect(func(line, out): other.append(["term", line, out]))

	func heard(text: String) -> bool:
		return lines.any(func(l): return l[1].contains(text))

	func count(id: String) -> int:
		return sounds.filter(func(x): return x[0] == id).size()

	func fx_args(id: String) -> Array:
		return effects.filter(func(x): return x[0] == id).map(func(x): return x[1])


var _done := 0
var _failed := 0
var _sounds := {}
var _effects := {}
var _covers := false ## the games made by _new_game() have covers on the desk


func _initialize() -> void:
	var complaints := Complaints.new()
	OS.add_logger(complaints)

	_check_book()
	for covers: bool in [true]: # the desk without covers is gone from the game: its endings have no puzzles
		_covers = covers
		for e: Dictionary in Book.LIST:
			_check_walkthrough(e.id)
		_check_career()
		_check_steps_are_single_calls()
		_check_input_types()
		_check_light()
		_check_matrix()
		_check_colour()
		_check_roman_and_year()
		_check_lid_and_shutter()
		_check_reset()
		_check_no_power()
		_check_desk_is_harmless()
		_check_figure()
		_check_signal()
		_check_save()
		_check_nothing_leaks()
		_check_random_play()
	_check_clues()
	_check_wording()
	_check_papers()
	_check_covers()
	_check_cover_habits()
	_check_works()
	_check_chains()
	_check_line()
	_check_hidden_writing()
	_check_journal()
	_check_quiet()
	_check_pace()
	_check_without_covers()
	_check_held_back()
	_check_machine()
	_check_tools()

	OS.remove_logger(complaints)
	for line in complaints.seen:
		_ok(false, "the engine complained: " + line)
	_ok(complaints.seen.is_empty(), "no script errors")
	if OS.get_cmdline_user_args().has("--names"):
		_print_names()
	print("%s %d/%d" % ["PASS" if _failed == 0 else "FAIL", _done - _failed, _done])
	quit(0 if _failed == 0 else 1)


func _ok(good: bool, what: String) -> void:
	_done += 1
	if not good:
		_failed += 1
		print("FAILED: ", "with covers: " if _covers else "", what)


func _same(got: Variant, want: Variant, what: String) -> void:
	_ok(typeof(got) == typeof(want) and got == want, "%s: got %s, wanted %s" % [what, got, want])


static func _afternoon() -> Dictionary:
	return {year = 2026, hour = 14, minute = 37}


func _new_game():
	var g = Rules.new({}, _covers)
	g.now = _afternoon
	g.sfx.connect(_note_name.bind(_sounds))
	g.fx.connect(_note_name.bind(_effects))
	return g


static func _note_name(id: String, arg: Variant, into: Dictionary) -> void:
	if not into.has(id):
		into[id] = {}
	into[id][type_string(typeof(arg)) + " " + str(arg)] = true


## A shift that is old enough to open the door in. If the desk has covers they all stand open, unless shut is true.
func _shift(shut := false):
	var g = _new_game()
	g.start()
	g.tick(21.0)
	for id: String in g.state.panels:
		if not shut:
			g.state.panels[id] = 1.0
	return g


## Runs steps in the walkthrough language. Returns "" or what went wrong.
func _run(g, script: String) -> String:
	for label in Walks.expand(script, g):
		var verb := label.get_slice(" ", 0)
		var bad: String = Walks._run(g, verb, label.substr(verb.length() + 1))
		if bad != "":
			return "at \"%s\": %s" % [label, bad]
	return ""


# ---------------------------------------------------------------- ported from web/test

func _check_book() -> void:
	_same(Book.TOTAL, EXPECTED_ENDINGS, "number of endings")
	var ids := {}
	var titles := {}
	for e: Dictionary in Book.LIST:
		ids[e.id] = true
		titles[e.title] = true
		_ok(e.title != "" and e.text != "" and e.hint != "" and not e.scene.is_empty(), e.id + " is written and staged")
	_same(ids.size(), Book.TOTAL, "ending ids are unique")
	_same(titles.size(), Book.TOTAL, "ending titles are unique")
	_same(Walks.LIST.size(), Book.TOTAL, "number of walkthroughs")
	_same(Book.LIST.filter(func(e): return e.drawer == "The Console").size(), 19, "endings in The Console")
	_same(Book.LIST[-1].id, "nothingleft", "the last ending")


func _check_walkthrough(id: String) -> void:
	var g = _new_game()
	_same(Walks.play(id, g) if Walks.LIST.has(id) else "no walkthrough", id, "walkthrough " + id)
	if _covers: # and again for a guard who has had every cover open before
		var old = _new_game()
		for panel: String in Panels_.LIST:
			old.save.seen["panel_" + panel] = 1
		_same(Walks.play(id, old), id, "walkthrough with everything ajar " + id)


## One guard, one save, every ending in turn, and then the last one. Nothing is given away: this is the proof for nothingleft.
func _check_career() -> void:
	var g = _new_game()
	for e: Dictionary in Book.LIST:
		if e.id != "nothingleft":
			_ok(not g.finale, "the door is not ajar yet")
			_same(Walks.play(e.id, g), e.id, "in one career " + e.id)
			g.save = JSON.parse_string(JSON.stringify(g.save))
	g.start()
	_ok(g.finale, "the door is ajar when the rest is found")
	g.tick(21.0)
	g.act("door")
	_same(g.state.over, "nothingleft", "the last ending, earned")
	_same(g.found_count(), Book.TOTAL, "endings in one save")


func _check_steps_are_single_calls() -> void:
	var g = _shift()
	var known := ["do", "pick", "self", "wait", "until", "term", "close", "look", "see", "press", "away", "start", "title", "findall", "fast", "knobs", "channel", "wave", "lay", "echo"]
	for id: String in Walks.LIST:
		for step in Walks.compile(id, g):
			if not step.verb in known:
				_ok(false, "%s has a step nobody can run: %s" % [id, step.label])


func _check_clues() -> void:
	var all := str(Texts_.DOCS) + str(Texts_.LETTERS)
	for clue in ["0000", "9999", "1961", "555-0188"]:
		_ok(all.contains(clue), "the clue %s is written somewhere" % clue)


func _check_random_play() -> void:
	seed(7)
	var args := {
		keypad = [0, 1, 2, 5, 7, 8, "C"], phone = [0, 1, 5, 8, 9, "D", "H", "C"], vending = ["A", "B", "C", "D", "F", 1, 2, 3, 6],
		locker = [0, 1, 2], fusebox = ["lights", "lift", "vent", "console", "maglock"], thermostat = [1, -1], safe = [8, 15, 61, 3],
		radio = ["power", 89.1, 97.3, 106.6, "stop"], pattern = [[1, 2], [5, 6, 9]], terminal = ["gerald", "help", "mail", "read 2", "records", "zz"],
		matrix = [0, 6, 24, 48, "C"], colour = [0, 1, 2, 3], roman = [1, 2, 3], year = [-10, -1, 1, 10],
		pn_logger = [1, 2, 3, 4], linebox = ["OUT", "WORKS", "THRU"], binders = ["KNOCKS", "DO NOT READ"],
	}
	var ids: Array = Room.spots.keys().filter(func(id): return id == "flashlight" or not Room.spots[id].get("global", false))
	var gazes := ["door", "monitor", "", "lift"]
	var seen := {}
	for run in 300:
		var g = _new_game()
		g.start()
		for i in 260:
			var s: Dictionary = g.state
			if s.over:
				break
			if s.menu != null:
				g.choose(randi() % s.menu.choices.size())
				continue
			if s.reading != null:
				g.close_read()
				continue
			var r := randf()
			if r < 0.1 and not s.inv.is_empty():
				g.hold(s.inv.pick_random())
			elif r < 0.15:
				g.self_use()
			elif r < 0.2:
				g.look_at_spot(gazes.pick_random())
			elif r < 0.35:
				g.tick(randf() * 20.0)
			else:
				var id: String = ids.pick_random()
				g.act(id, args[id].pick_random() if args.has(id) and randf() < 0.8 else null)
				var p: Dictionary = g.prompt(id)
				if p.name == "" or p.verb == "":
					_ok(false, "%s has no name or verb" % id)
			if not is_finite(s.t) or s.inv.has(null) or s.inv.has(""):
				_ok(false, "random play broke the state")
		if g.state.over:
			seen[g.state.over] = true
	_ok(seen.size() > 24, "random play only found %d endings" % seen.size())


# ---------------------------------------------------------------- the room as it is now

func _check_wording() -> void:
	var pages := {}
	for e: Dictionary in Book.LIST:
		pages["ending " + e.id] = "%s %s %s" % [e.title, e.text, e.hint]
	for part: Array in [["docs", Texts_.DOCS], ["letters", Texts_.LETTERS], ["uv", Texts_.UV], ["items", Codes_.ITEMS]]:
		for key in part[1]:
			pages["%s %s" % [part[0], key]] = str(part[1][key])
	pages["mails"] = str(Texts_.MAILS)
	pages["rules"] = str(Texts_.RULES)
	for part: Array in [["docs", Documents_.DOCS], ["uv", Documents_.UV], ["journal", Journal_.ENTRIES], ["covers", Panels_.LIST]]:
		for key in part[1]:
			pages["later %s %s" % [part[0], key]] = str(part[1][key])
	pages["later mails"] = str(Documents_.MAILS)
	pages["chains.gd"] = FileAccess.get_file_as_string("res://core/chains.gd")
	pages["world.gd"] = FileAccess.get_file_as_string("res://core/world.gd")
	var other_room := ["ending wetpaint", "ending stillwarm", "ending bothsides", "ending penpals", "ending throughflap", "ending ductwork", "ending asleep", "ending nothingleft"]
	for page: String in pages:
		var text: String = pages[page].to_lower()
		_ok(not text.contains("strip light"), page + " mentions a strip light")
		_ok(not text.contains("pink") or page in other_room, page + " mentions pink in the wrong room")
		_ok(not (text.contains("meadow") and text.contains("photograph")) or page == "world.gd", page + " mentions the meadow photograph")
		_ok(not text.contains("blue room"), page + " mentions a blue room")
	_ok(not pages["world.gd"].contains("meadow"), "world.gd mentions a meadow")
	_same(Texts_.DOCS.handbook.pages.filter(func(p): return p.h == "The Console").size(), 1, "handbook pages about the console")


func _check_input_types() -> void:
	for digits: Array in [[7, 2, 5, 8], ["7", "2", "5", "8"], [7, "2", 5, "8"]]:
		var g = _shift()
		for k in digits:
			g.act("keypad", k)
		_ok(g.state.lock.code and g.state.kp == "7258", "the keypad takes %s" % str(digits))
	var phone = _shift()
	var ear := Ear.new(phone)
	for k in [1, "2", 3, "D"]:
		phone.act("phone", k)
	_ok(ear.heard("At the third stroke"), "the telephone takes numbers and strings")
	_same(phone.now.call().year, 2026, "the clock can be replaced")
	var real = Rules.new()
	_ok(real.now.call().has_all(["year", "hour", "minute"]), "the real clock has a year, an hour and a minute")


func _check_light() -> void:
	var g = _shift()
	var ear := Ear.new(g)
	_ok(not g.lights_on() and not g.dark(), "a shift starts with the bulb off, the torch and monitor on")
	g.act("screen")
	_ok(not g.dark(), "the torch is enough")
	g.act("flashlight")
	_ok(g.dark(), "no torch, monitor or bulb is dark")
	g.tick(1.0)
	_ok(ear.heard("That's better. No. That isn't better."), "the first dark is remarked on")
	g.act("lightswitch")
	_ok(g.lights_on() and not g.dark(), "the cord turns the bulb on")
	g.act("fusebox", "lights")
	_ok(not g.lights_on() and g.dark(), "the bulb needs its breaker")
	g.act("screen")
	_ok(not g.dark(), "the monitor is a light")
	g.act("fusebox", "console")
	_ok(g.dark(), "the monitor needs its breaker")

	# One breaker is not enough to open the door.
	for breaker: String in ["lights", "maglock"]:
		var one = _shift()
		one.act("fusebox", breaker)
		one.tick(10.0)
		_same(one.state.over, null, "only the %s breaker" % breaker)

	# The violet lamp keeps you out of the dark.
	var lamp = _shift()
	lamp.give("torch")
	lamp.act("screen")
	lamp.act("flashlight")
	lamp.tick(70.0)
	_same(lamp.state.over, null, "holding the violet lamp in the dark")

	var knob = _shift()
	var hears := Ear.new(knob)
	knob.act("screen")
	knob.act("cctv")
	_ok(knob.state.ch == 1 and hears.heard("It's off."), "the channel knob does nothing while the monitor is off")


func _press_picture(g, id: String) -> void:
	var lamps := "".join(Codes_.PICTURES[id])
	for i in lamps.length():
		if lamps[i] == "#":
			g.act("matrix", i)


func _check_matrix() -> void:
	var g = _shift()
	g.act("matrix", 8)
	_ok(g.state.matrix[8] and g.state.matrix.count(true) == 1, "a lamp comes on")
	g.act("matrix", 8)
	_ok(not g.state.matrix[8], "and goes off again")
	g.act("matrix", 3)
	g.act("matrix", 48)
	g.act("matrix", "C")
	_same(g.state.matrix.count(true), 0, "lamps after clearing")
	g.state.mon.sharp = true
	_press_picture(g, "smile")
	g.tick(1.0)
	_same(g.state.over, null, "a picture is looked at before it counts")
	g.tick(0.5)
	_same(g.state.over, "smile", "a smile")
	var almost = _shift()
	almost.act("matrix", 0)
	_press_picture(almost, "drawadoor")
	almost.tick(3.0)
	_same(almost.state.over, null, "a door with an extra lamp")


func _check_colour() -> void:
	var g = _shift()
	var ear := Ear.new(g)
	var m: Dictionary = g.state.colour
	g.act("colour", 3)
	_ok(m.round == 1 and m.playing, "any button starts the first round")
	_same(ear.fx_args("tune"), [[0, 2]], "the first tune")
	g.act("colour", 0)
	_same(m.pos, 0, "nothing counts while it plays")
	g.tick(1.75)
	_ok(not m.playing, "then it is your turn")
	g.act("colour", 0)
	g.act("colour", 2)
	g.tick(0.8)
	_same(m.round, 2, "a right answer")
	_same(ear.fx_args("tune")[-1], [0, 2, 1], "the second tune")
	g.tick(2.5)
	g.act("colour", 1)
	_ok(m.round == 0 and m.wrong == 1 and ear.heard("No.") and ear.count("wrong") == 1, "a wrong answer goes back to the start")


func _check_roman_and_year() -> void:
	var g = _shift()
	var ear := Ear.new(g)
	for k in [1, 2, 3]:
		g.act("roman", k)
	_ok(ear.heard("Everyone tries that.") and g.state.roman.is_empty(), "one, two, three")
	for k in [2, 2, 2]:
		g.act("roman", k)
	_ok(ear.heard("(Three clunks, a long way down.)"), "any other order")
	g.act("year", 10)
	g.tick(2.5)
	g.act("year", 1)
	g.tick(2.5)
	_same(ear.count("clunk"), 0, "the year waits for you to stop")
	g.tick(1.0)
	_ok(g.state.year == 1998 and ear.heard("Then it changed its mind."), "an ordinary year")
	g.act("year", 1)
	g.tick(4.0)
	_ok(g.state.over == null and ear.heard("a great many computers hold their breath"), "1999")
	for i in 30:
		g.act("year", 10)
	_same(g.state.year, 2099, "the last year")
	for i in 30:
		g.act("year", -10)
	_same(g.state.year, 1900, "the first year")
	var home = _shift()
	home.act("year", 1)
	home.act("year", -1)
	home.tick(4.0)
	_ok(home.state.over == null and not home.state.once.has("year"), "1987 is nothing special")


func _check_lid_and_shutter() -> void:
	var g = _shift()
	var ear := Ear.new(g)
	_ok(not g.visible("green1"), "the green buttons are under the lid")
	g.act("flap")
	_ok(g.visible("green1") and ear.heard("It doesn't say which one."), "the lid lifts")
	for i in [3, 3, 1, 2]:
		g.act("green%d" % i)
	_same(g.state.greens, [3, 1, 2], "green buttons pressed")
	_same(ear.fx_args("doorknocks"), [[1]], "knocks from the third button")
	g.tick(5.0)
	_same(g.state.over, null, "three would have been lovely")

	var eye = _shift()
	var hears := Ear.new(eye)
	eye.act("shutter")
	eye.tick(13.0)
	_ok(hears.heard("I have, twice."), "the eye does not blink")
	eye.act("shutter")
	eye.act("shutter")
	eye.tick(30.0)
	_same(eye.state.over, null, "closing the shutter starts the contest again")
	eye.give("pen")
	eye.act("shutter")
	_ok(eye.state.shutter and hears.lines[-1] == ["you", "No."], "not the pen")
	eye.give("mug_water")
	var trust: int = eye.state.trust
	eye.act("shutter")
	_ok(eye.state.trust == trust + 1 and eye.has("mug") and not eye.has("mug_water"), "it is grateful for the water")


func _check_reset() -> void:
	var g = _shift()
	g.act("matrix", 5)
	g.act("keypad", 4)
	g.act("roman", 2)
	g.act("year", 10)
	g.act("colour", 0)
	g.act("flap")
	g.act("shutter")
	g.act("reset")
	var s: Dictionary = g.state
	_ok(s.matrix.count(true) == 0 and s.kp == "" and s.roman.is_empty() and s.year == 1987 and s.colour.round == 0 and not s.colour.playing and not s.flap and not s.shutter, "the lever puts the desk back")
	g.tick(10.0)
	_same(g.state.over, null, "nothing on the desk is still pending")
	g.act("reset")
	_same(g.state.over, null, "the second pull")
	g.act("reset")
	_same(g.state.over, "resetting", "the third pull")


func _check_no_power() -> void:
	var g = _shift()
	g.act("fusebox", "console")
	var before: String = str([g.state.matrix, g.state.colour, g.state.roman, g.state.year, g.state.flap, g.state.shutter, g.state.resets])
	var ear := Ear.new(g)
	var tries := {matrix = 3, colour = 1, roman = 2, year = 10, flap = null, shutter = null, reset = null}
	for id: String in tries:
		g.act(id, tries[id])
	_same(ear.count("dead"), tries.size(), "dead modules")
	_same(str([g.state.matrix, g.state.colour, g.state.roman, g.state.year, g.state.flap, g.state.shutter, g.state.resets]), before, "the desk without power")
	g.act("terminal", Codes_.PASSWORD)
	g.act("pattern", [3, 2, 1, 4, 5, 6, 9, 8, 7])
	_ok(not g.state.terminal["in"] and ear.other.is_empty() and not g.state.lock.pattern, "the terminal and the glass need power as well")


func _check_desk_is_harmless() -> void:
	var g = _shift()
	g.act("punch")
	g.act("matrix", 5)
	g.act("colour", 0)
	g.act("roman", 1)
	g.act("year", 1)
	g.act("flap")
	g.act("green1")
	g.act("shutter")
	g.act("shutter")
	g.act("reset")
	g.act("screen")
	g.act("screen")
	g.act("cctv")
	g.tick(2.0) # channel two opens a cover
	for id: String in g.state.panels: # with covers, a good guard also shuts the desk before the inspection
		if g.state.panels[id] >= 1.0:
			g.act("pn_" + id)
	_ok(g.state.rules.is_empty() and g.state.strikes == 0 and not g.state.touched_door, "the desk breaks no rules")
	g.act("chair")
	g.choose(0)
	g.state.idle = 0.0
	for i in 4000:
		if g.state.shift_over or g.state.over:
			break
		if g.state.menu != null:
			g.choose(0)
		elif not g.state.sitting and g.state.visitor == null: # the inspector makes you stand up
			g.act("chair")
			g.choose(0)
		g.tick(0.25)
	g.act("lift")
	_same(g.state.over, "exemplary", "a good guard who played with the desk")


# ---------------------------------------------------------------- the figure and the torch

func _half_past_two(touch: bool):
	var g = _shift()
	if touch:
		g.act("cctv")
	g.state.t = 149.9
	g.state.next_letter = null
	for minute in [60, 120, 180, 225, 240]:
		g.state.once["at%d" % minute] = true
	g.look_at_spot("lift")
	return g


func _check_figure() -> void:
	var ignores = _half_past_two(false)
	ignores.tick(80.0)
	_ok(ignores.state.figure == 0 and ignores.state.over == null, "nobody comes for a guard who leaves the monitor alone")

	var g = _half_past_two(true)
	var ear := Ear.new(g)
	g.tick(1.0)
	_ok(g.state.figure == 1 and ear.heard("(On the monitor, there is somebody standing by the door.)"), "somebody is by the door")
	g.tick(29.0)
	_same(g.state.figure, 3, "two steps while nobody looks")
	g.look_at_spot("monitor")
	g.tick(8.5)
	_same(g.state.figure, 2, "one step back while watched")
	g.tick(30.0)
	_same(g.state.figure, 1, "never further back than the door")
	_same(ear.fx_args("figure"), [1, 2, 3, 2, 1], "every step is announced")

	g.look_at_spot("lift")
	g.act("chair")
	g.choose(0)
	g.tick(2.0)
	_same(g.state.figure, 1, "sitting down pauses it")
	g.act("chair")

	g.act("screen")
	g.tick(10.0)
	g.act("screen")
	_same(g.state.figure, 0, "off and on again")
	g.poke()
	g.tick(70.0)
	_same(g.state.figure, 0, "it stays away for a while")
	g.poke()
	g.tick(12.0)
	_same(g.state.figure, 1, "and then it comes back")
	_same(ear.lines.filter(func(l): return l[1].contains("somebody standing by the door")).size(), 1, "times it is pointed out")

	var fuse = _half_past_two(true)
	fuse.tick(1.0)
	fuse.act("fusebox", "console")
	fuse.tick(31.0)
	_same(fuse.state.over, "offscreen", "cutting the power to the monitor")


func _check_signal() -> void:
	var g = _shift()
	g.look_at_spot("lift")
	for i in 20:
		g.act("flashlight")
	_same(g.state.over, null, "flashing at the lift")
	g.look_at_spot("door")
	for i in 20:
		g.act("flashlight")
		g.tick(2.0)
	_same(g.state.over, null, "flashing slowly at the door")


# ---------------------------------------------------------------- saves and memory

func _check_save() -> void:
	var g = _new_game()
	Walks.play("donotquit", g)
	_ok(g.save.hints == 4 and g.save.found.donotquit == 1 and g.found_count() == 1, "a new ending earns a hint")
	_ok(g.hint("allon") and g.save.hints == 3 and g.hint("allon") and g.save.hints == 3, "a hint is paid for once")
	var back = Rules.new(JSON.parse_string(JSON.stringify(g.save)), _covers)
	_same(back.save, g.save, "a save survives JSON")
	_ok(Rules.new({hints = 0}).hint("smile") == false, "no hints left")
	var almost := {}
	for e: Dictionary in Book.LIST:
		if e.id != "nothingleft":
			almost[e.id] = 1
	_ok(Rules.new({found = almost}).finale, "the last shift")
	almost.erase("signal")
	_ok(not Rules.new({found = almost}).finale, "not the last shift yet")


func _check_nothing_leaks() -> void:
	var refs: Array = []
	for script: String in ["do intercom; pick Knock", "dial 617; wait 5", "do chair", "do door; do bell", "key 0000", "colour ok", "do p_pen; wait 42; do letterbox with none", "sit; until 240"]:
		var g = _new_game()
		g.start()
		g.tick(21.0)
		for label in Walks.expand(script, g).slice(0, 12):
			var verb := label.get_slice(" ", 0)
			Walks._run(g, verb, label.substr(verb.length() + 1))
		refs.append(weakref(g))
	_ok(refs.all(func(r): return r.get_ref() == null), "a game dropped half-way is freed")


## For the view: every sound and effect the game can ask for, with the arguments seen.
func _print_names() -> void:
	print("SPOTS ", ", ".join(Room.spots.keys()))
	for part: Array in [["SFX", _sounds], ["FX", _effects]]:
		var names: Array = part[1].keys()
		names.sort()
		for id: String in names:
			print(part[0], " ", id, "  ", ", ".join(part[1][id].keys().slice(0, 8)))


# ---------------------------------------------------------------- what is written about the rules

## The inventories in docs/production are only worth something while they are complete.
func _check_papers() -> void:
	var docs := ProjectSettings.globalize_path("res://") + "../docs/production/"
	var mechanics := FileAccess.get_file_as_string(docs + "EXISTING_MECHANICS.md")
	var told := func(what: String) -> bool: return mechanics.contains(what)
	for id: String in Room.spots:
		if Room.spots[id].has("panels"):
			continue # the desk with covers is described in CONSOLE_DESIGN.md
		var named: bool = told.call("`%s`" % id) or id.begins_with("hb") or id.begins_with("green")
		_ok(named, "EXISTING_MECHANICS.md does not mention " + id)
	var items: Array = Codes_.ITEMS.keys().filter(func(id): return not Codes_.ITEMS[id].has("later"))
	for list: Array in [Codes_.KEYPAD.keys(), Codes_.PATTERNS.keys(), Codes_.VEND.keys(), items, Codes_.RADIO.map(func(r): return "%.1f" % r.f)]:
		for what: String in list:
			_ok(told.call(what), "EXISTING_MECHANICS.md does not mention " + what)

	for e: Dictionary in Book.LIST:
		_ok(Clues.ENDINGS.has(e.id) and Clues.ENDINGS[e.id][0] in ["shown", "nudge", "outside", "luck", "none"] and not Clues.ENDINGS[e.id][1].is_empty(), "clues.gd says how anybody would find " + e.id)
	_same(Clues.ENDINGS.size(), Book.TOTAL, "endings in clues.gd")
	var nodes: Dictionary = Clues.NODES.merged(Clues.LATER_NODES).merged(Clues.MACHINE_NODES)
	_same(nodes.size(), Clues.NODES.size() + Clues.LATER_NODES.size() + Clues.MACHINE_NODES.size(), "things in clues.gd with a name of their own")
	for id: String in Codes_.ITEMS:
		_ok(nodes.get(id, [""])[0] == "item", "clues.gd has the item " + id)
	for id: String in Clues.LATER_NODES:
		for way: Array in Clues.LATER_NODES[id][3]:
			for need: String in way:
				_ok(nodes.has(need), "clues.gd: %s needs %s, which is not there" % [id, need])
	for id: String in Clues.LATER:
		_ok(Clues.ENDINGS.has(id) and Clues.LATER[id][1].all(func(way): return way.all(func(need): return nodes.has(need))), "clues.gd: a later way to %s is not there" % id)
	for id: String in Panels_.LIST:
		_ok(Clues.LATER_NODES.has("panel_" + id), "clues.gd has the cover " + id)
	_check_no_dead_ends(nodes)
	for id: String in Clues.NODES:
		for way: Array in Clues.NODES[id][3]:
			for need: String in way:
				_ok(Clues.NODES.has(need), "clues.gd: %s needs %s, which is not there" % [id, need])
	for id: String in Clues.ENDINGS:
		for way: Array in Clues.ENDINGS[id][1]:
			for need: String in way:
				_ok(Clues.NODES.has(need), "clues.gd: %s needs %s, which is not there" % [id, need])

	var table := FileAccess.get_file_as_string(docs + "ENDING_COVERAGE.csv").strip_edges().split("\n")
	_same(table.size(), Book.TOTAL + 1, "lines in ENDING_COVERAGE.csv")
	for e: Dictionary in Book.LIST:
		_ok(e.n < table.size() and table[e.n].begins_with("%03d,%s," % [e.n, e.id]), "ENDING_COVERAGE.csv is behind at " + e.id)


## Start with what is simply there and keep adding what can be had with it. Whatever is left over at the end is out of reach or waits for itself.
func _check_no_dead_ends(nodes: Dictionary) -> void:
	var have := {}
	var more := true
	while more:
		more = false
		for id: String in nodes:
			var ways: Array = nodes[id][3]
			if not have.has(id) and (ways.is_empty() or ways.any(func(way): return way.all(func(need): return have.has(need)))):
				have[id] = true
				more = true
	for id: String in nodes:
		_ok(have.has(id), "clues.gd: %s can never be had" % id)
	for e: Dictionary in Book.LIST:
		var ways: Array = Clues.DEEPER.get(e.id, Clues.ENDINGS[e.id][1])
		_ok(ways.any(func(way): return way.all(func(need): return have.has(need))), "clues.gd: %s is out of reach" % e.id)
	for id: String in Routes_.NEEDS:
		_ok(Book.BY_ID.has(id) and Journal_.LEADS.has(id), "%s is held back and the journal has a line for it" % id)
		_ok(Routes_.NEEDS[id].has("say") or Routes_.NEEDS[id].has("do"), "%s says why nothing happens" % id)


## Every ending that is held back: the last deed alone does not do it, says something, and leaves a question in the journal.
func _check_held_back() -> void:
	_covers = true
	for id: String in Routes_.NEEDS:
		var g = _shift()
		if Routes_.NEEDS[id].ok.call(g.state, g, {}):
			_ok(false, id + " asks for something that is true from the start")
			continue
		var ear := Ear.new(g)
		_ok(not g.end(id), id + " is held back")
		_ok(g.state.over == null and not ear.lines.is_empty() and g.save.seen.has("lead_" + id), id + " is held back with a word and a line in the journal")
		var said := ear.lines.size()
		g.end(id)
		_ok(ear.lines.size() == said or Routes_.NEEDS[id].has("each"), id + " does not repeat itself")
		g.tick(3.0)
		_ok(g.state.over == null, id + " does not happen by itself")


# ---------------------------------------------------------------- the desk with covers

func _check_covers() -> void:
	_covers = true
	for code: String in Panels_.CODES:
		_ok(not Codes_.KEYPAD.has(code) and code != Codes_.OFFICIAL_CODE and (code.left(2).to_int() > 23 or code.right(2).to_int() > 59), code + " can be neither another code nor a time of day")
	for id: String in Panels_.LIST:
		var c: Dictionary = Panels_.LIST[id]
		for spot: String in c.covers:
			_ok(Room.spots.has(spot), "%s covers %s, which is not there" % [id, spot])
		_ok(["why", "way", "clue", "other", "shows", "sound", "move", "well"].all(func(k): return c.has(k)) and ["kind", "axis", "by", "sec", "how"].all(func(k): return c.move.has(k)), id + " is described in full")
		_ok(Walks.OPEN.has(id) and Walks.OTHER.has(id), id + " has two ways in")

		var shut = _shift(true)
		shut.state.idle = 0.0
		var before := str(shut.state)
		for spot: String in c.covers:
			_ok(not shut.visible(spot), spot + " is out of sight under its cover")
			for arg: Variant in [null, 1, 3]:
				shut.act(spot, arg)
		shut.state.idle = 0.0
		_same(str(shut.state), before, "nothing under %s can be used" % id)
		_same(shut.state.panels[id], 0.0, id + " starts shut")

		for way: Dictionary in [Walks.OPEN, Walks.OTHER]:
			var g = _shift(true)
			var moves := []
			var learned := []
			g.panel.connect(func(which, to, how): moves.append([which, to, how]))
			g.learned.connect(func(what, entry): learned.append([what, entry]))
			_same(_run(g, way[id]), "", "opening %s with: %s" % [id, way[id]])
			_ok(g.panel_open(id) and c.covers.any(func(spot): return g.visible(spot)), "%s is open after: %s" % [id, way[id]])
			_ok(moves.any(func(m): return m[0] == id and m[1] == 1.0), "the view hears that %s opens" % id)
			_ok(g.save.seen.get("panel_" + id) == 1 and learned.any(func(x): return x[0] == "panel_" + id and x[1].text != ""), id + " goes into the journal")
			_same(g.state.over, null, "opening %s is not the end" % id)

			g.save = JSON.parse_string(JSON.stringify(g.save))
			g.start()
			_same(g.state.panels[id], Panels_.AJAR, id + " stands ajar the next night")
			_ok(not g.panel_open(id), id + " still covers what it covers")
			g.act("pn_" + id)
			_ok(g.panel_open(id), id + " opens with one click")
			g.act("pn_" + id)
			_same(g.state.panels[id], Panels_.AJAR, id + " closes with another")


func _check_cover_habits() -> void:
	var g = _shift()
	g.act("shutter")
	g.act("pn_eye")
	g.act("pn_eye")
	_ok(not g.state.shutter, "the eye is shut away with its cover")
	g.act("colour", 0)
	g.act("pn_colour")
	g.tick(5.0)
	_ok(not g.state.colour.playing and g.state.colour.round == 0, "a covered panel forgets its tune")
	g.act("reset")
	_same(g.state.panels.values().filter(func(v): return v >= 1.0).size(), 1, "covers open after the lever")
	_ok(g.panel_open("reset"), "the lever does not shut itself in")

	var wrong = _shift(true)
	_run(wrong, "key 1987; key 8162; key 1987")
	_ok(wrong.state.kp_wrong == 0 and wrong.panel_open("year") and wrong.panel_open("line"), "service codes are not wrong tries")
	wrong.state.panels.shape = 1.0
	_run(wrong, "key 8001; draw 12; wait 3")
	_same(wrong.state.panels.reset, 0.0, "two mistakes")
	_run(wrong, "key 8002; wait 3")
	_same(wrong.state.panels.reset, Panels_.AJAR, "and the third")

	for open: bool in [true, false]:
		var seen = _shift(true)
		_run(seen, "key 1987" if open else "key 1987; do pn_year")
		seen.state.t = 239.9
		seen.tick(1.0)
		seen.tick(3.0)
		_run(seen, "pick No, sir")
		seen.tick(3.0)
		_same(seen.state.strikes, 1 if open else 0, "strikes for a desk left %s at the inspection" % ("open" if open else "ajar"))

	var early = _shift(true)
	_run(early, "year 1977; wait 4")
	_ok(Panels_.LIST.keys().all(func(id): return early.panel_open(id)), "1977 was before the covers")
	_same(early.state.year, 1977, "and the counter was under one of them")
	_run(early, "do year 1; wait 4")
	_ok(not Panels_.any_open(early), "1978 was not")

	var mains = _shift(true)
	_run(mains, "do redbutton; do redbutton; do mains")
	_same(mains.state.over, "paused", "the isolator is the same circuit as the breaker")
	var plate = _shift(true)
	_run(plate, "do pn_array")
	_ok(not plate.panel_open("array"), "the plate over the lamps is held while there is power")
	_run(plate, "do fusebox console; do pn_array")
	_ok(plate.panel_open("array"), "the breaker does as well as the isolator")


func _check_works() -> void:
	var g = _shift(true)
	var ear := Ear.new(g)
	_run(g, "dial 118")
	_ok(ear.heard("You have to have tried it first."), "Works wants to know which")
	_run(g, "do pn_shape; do pn_array; do pn_eye; dial 118")
	_same(g.state.menu.choices.size(), 4, "covers Works can be asked about, and hanging up")
	_run(g, "pick VIEWING; wait 2")
	_ok(g.state.panels.eye == 0.0 and not g.state.once.has("works"), "Works does not do that one")
	_run(g, "dial 118; pick LIFT; wait 2")
	_same(g.state.panels.shape, Panels_.AJAR, "a catch dropped by Works")
	_run(g, "dial 118; wait 2")
	_ok(g.state.menu == null and ear.heard("One a night."), "once a night")


func _check_chains() -> void:
	var g = _shift(true)
	var ear := Ear.new(g)
	_same(_run(g, "do drawer1; do p_resign; dial 250; pick R-1; pick battery; wait 21; do p_parcel"), "", "a battery from Stores")
	_ok(g.has("battery") and g.state.strikes == 0 and not g.visible("p_parcel"), "without upsetting anybody")
	_same(_run(g, "do handbook; pick Take; do kettle with handbookc"), "", "a cold kettle")
	_ok(g.state.reading == null, "does not steam anything open")
	_same(_run(g, "do kettle with none; wait 7; do kettle with handbookc"), "", "a hot one")
	_ok(g.state.reading == "alterations" and g.doc("handbook").pages.size() == Texts_.DOCS.handbook.pages.size() + 1, "the last page of the handbook")
	_run(g, "close; self handbookc")
	_ok(g.state.reading == "handbook", "and it is in the book from then on")
	_run(g, "close")
	g.start()
	_ok(g.doc("handbook").pages.size() == Texts_.DOCS.handbook.pages.size() + 1, "every night")

	var card = _shift(true)
	_same(_run(card, "do p_pen; do chair; pick cushion; do radio power; do radio 104.2; do vending with coin; vend E5; do vendtray; self card; do letterbox with card_signed; wait 4"), "", "a card for the other side")
	_ok(card.state.trust == 2 and card.save.seen.has("card_sent") and card.save.seen.has("radio_canteen"), "is appreciated")

	var cola = _shift(true)
	_same(_run(cola, "do chair; pick cushion; do vending with coin; vend B2; do vendtray; do drawer3 with cola; do p_duck"), "", "cola on a stuck drawer")
	var mirror = _shift(true)
	_same(_run(mirror, "do p_mug; do door with mug; do kettle with none; wait 7; do kettle with mug; do mirror with mug_tea"), "", "listening, and steam on the mirror")
	_ok(mirror.has("mug_tea") and mirror.save.seen.has("mirror_steam") and mirror.save.seen.has("mug_door") and mirror.state.mirror == 0, "the mirror shows what was drawn on it")

	for name: String in ["KNOCKS", "COMPLAINTS", "CATS", "DOOR 1961-70", "DOOR 1971-80", "DOOR 1981-", "DO NOT READ"]:
		var book = _shift(true)
		book.act("binders", name)
		_ok(book.state.reading != null and book.doc(book.state.reading).pages.size() > 0, "the binder %s opens" % name)
	for id: String in Documents_.DOCS:
		var paper: Dictionary = Documents_.DOCS[id]
		_ok(paper.title != "" and paper.style != "" and paper.pages.all(func(page): return not page.p.is_empty()), id + " can be read")
		_ok(not Texts_.DOCS.has(id), id + " does not hide an older paper")

	var log = _shift(true)
	log.save.last = ["dizzy", "dizzy"]
	var hears := Ear.new(log)
	_same(_run(log, "do logger; pick Record; pick Founder; do logger; pick Play; wait 8"), "", "the tape deck")
	_ok(hears.heard("Look behind the Founder.") and hears.heard(Book.BY_ID.dizzy.title), "plays the note and the last shift")
	_run(log, "do logger; pick Erase")
	_same(log.save.last, [], "and forgets it when told to")
	log.save = JSON.parse_string(JSON.stringify(log.save))
	_same(log.save.note, 2, "the note is kept for the next guard")

	var typed = _shift(true)
	var reads := Ear.new(typed)
	_run(typed, "term gerald; term covers; term read 8; term help")
	_ok(str(reads.other).contains("INTERLOCK: LIFT VIEW") and str(reads.other).contains("ONE A NIGHT") and str(reads.other).contains("STATE OF THE DESK"), "the terminal knows about the covers")


func _check_line() -> void:
	var g = _shift(true)
	var ear := Ear.new(g)
	_same(_run(g, "do chair; pick cushion; do vending with coin; vend C3; do vendtray; do cctv with screwdriver; do cctv; do cctv; do cctv; do cctv"), "", "a knob that goes to five")
	_ok(g.state.ch == 5 and ear.heard("Something is shut in front of it."), "five is dark until the eye is open")
	_same(_run(g, "do shutter; " + "; ".join(range(5).map(func(_i): return "do cctv"))), "", "open the eye and go round again")
	_ok(g.state.ch == 5 and ear.heard("LINE 8162") and g.save.seen.has("code_8162"), "then it reads a label")
	_same(_run(g, "key 8162; do linebox THRU; do phone D; pick shape; do phone D; pick Hang"), "", "through to the other side")
	_ok(ear.heard("Like a snake sitting up straight."), "they describe the shape")
	_run(g, "do linebox OUT; do phone 1; do phone 2; do phone 3; do phone D")
	_ok(ear.heard("At the third stroke"), "OUT is an ordinary telephone")

	var away = _shift(true)
	var hears := Ear.new(away)
	_run(away, "key 8162; do linebox WORKS")
	away.state.t = 59.9
	away.tick(1.0)
	_ok(away.state.ring == null and hears.heard("but not this one"), "a call that is missed")

	var pair = _shift(true)
	_same(_run(pair, "see keypad; key 8162; do linebox THRU; do phone D; pick 7258; key 7258; draw 321456987; do drawer1; do p_fishfood; do tank with fishfood; do tank with none; pick Reach; do keyhole with ironkey; do linebox OUT; look monitor; until 301; do wheel with none; wait 3"), "", "agreeing on it by telephone")
	_same(pair.state.over, "bothsides", "is as good as by letter")


func _check_hidden_writing() -> void:
	var ways := {
		corners = "", under_mat = "do mat", founder_back = "do painting", under_paper = "do fusebox vent", from_chair = "sit",
		skirting = "", drawer_side = "do drawer3; do drawer3; do drawer3; do drawer3", array_lid = Walks.OPEN.array, coat_peg = "do coat; close; do coat", own_hand = "", locker_in = "", under_axe = "", under_fuse = "", under_shelf = "",
	}
	_same(ways.keys().filter(func(id): return not Documents_.UV.has(id)), [], "every new writing is checked")
	_same(ways.size(), Documents_.UV.size(), "new writings")
	for id: String in Documents_.UV:
		var g = _shift(true)
		if not Documents_.UV[id].when.is_empty() and id != "corners":
			_ok(not g.uv_shown(id), id + " is not there at first")
			g.uv_seen(id)
			_ok(not g.save.seen.has("uv_" + id), id + " cannot be found before it is there")
		_same(_run(g, ways[id]), "", "uncovering " + id)
		match id:
			"under_paper": g.state.thermo = 35
			"skirting": g.state.small = true
			"locker_in": g.state.hiding = true
			"own_hand":
				for e: Dictionary in Book.LIST.slice(0, 20):
					g.save.found[e.id] = 1
		_ok(g.uv_shown(id), id + " is there afterwards")
		g.uv_seen(id)
		_ok(g.save.seen.has("uv_" + id), id + " is remembered")
	var old = _shift(true)
	old.uv_seen("first")
	_ok(old.save.seen.has("uv_first"), "the older writing is remembered as well")


func _check_journal() -> void:
	var source := ""
	for file: String in ["world", "chains", "panels", "game", "machine", "routes"]:
		source += FileAccess.get_file_as_string("res://core/%s.gd" % file)
	var old_uv := ["first", "second", "third", "fourth", "keypad", "phone", "safe", "hollow", "mirror", "vend"]
	for id: String in Journal_.ENTRIES:
		var e: Dictionary = Journal_.ENTRIES[id]
		_ok(e.group in Journal_.GROUPS and e.text != "", id + " is a proper entry")
		var rest := id.substr(id.find("_") + 1)
		var known: bool = source.contains("learn(\"%s\")" % id) or (id.begins_with("panel_") and Panels_.LIST.has(rest)) or (id.begins_with("read_") and (Documents_.DOCS.has(rest) or Texts_.DOCS.has(rest))) \
			or (id.begins_with("prog_") and Machine_.PROGRAMS.has(rest)) or (id.begins_with("wave_") and Machine_.WAVES.has(rest)) or (id.begins_with("line_") and rest in Machine_.ENDS) \
			or (id.begins_with("file_") and (id in Machine_.GUARDS.values() or Machine_.FILES.has(rest.to_int()))) or (id.begins_with("uv_") and (Documents_.UV.has(rest) or rest in old_uv)) or (id.begins_with("letter_") and Texts_.LETTERS.has(rest))
		_ok(known, "nothing in the rules can teach " + id)
	for id: String in Panels_.LIST:
		_ok(Journal_.ENTRIES.has("panel_" + id), "the journal has a line for " + id)
	for id: String in Documents_.UV:
		_ok(Journal_.ENTRIES.has("uv_" + id), "the journal has a line for the writing " + id)
	var g = _shift(true)
	g.panels = true
	# channel five was dark; now somebody opens the eye while it is on
	g.state.ch = 5
	g.tick(1.0)
	_ok(not g.save.seen.has("code_8162"), "channel five shows nothing while the eye is shut")
	g.state.panels.eye = 1.0
	g.tick(1.0)
	_ok(not g.save.seen.has("code_8162"), "nor while the shutter is")
	g.state.shutter = true
	g.tick(1.0)
	_ok(g.save.seen.has("code_8162"), "and then the label, without turning the knob again")


func _check_quiet() -> void:
	var g = _new_game()
	var ids := {}
	for x: Dictionary in Quiet_.LIST:
		ids[x.id] = 0
		_ok(["weight", "cooldown", "when", "secs", "show"].all(func(k): return x.has(k)) and x.when.from < x.when.to, x.id + " is described in full")
	_same(ids.size(), Quiet_.LIST.size(), "anomaly ids are unique")
	g.start()
	_same(g.state.quiet, [], "the first night is quiet")
	for i in 20:
		g.save.found[Book.LIST[i].id] = 1
	var nights := {0: 0, 1: 0, 2: 0}
	for night in 600:
		var twin = Rules.new(JSON.parse_string(JSON.stringify(g.save)), true)
		g.start()
		twin.start()
		if str(g.state.quiet) != str(twin.state.quiet):
			_ok(false, "the same save gave two different nights")
		nights[g.state.quiet.size()] += 1
		for q: Dictionary in g.state.quiet:
			if g.save.quiet.has(q.id) and g.save.runs - g.save.quiet[q.id] <= Quiet_.item(q.id).cooldown:
				_ok(false, q.id + " came back too soon")
			g.save.quiet[q.id] = g.save.runs
			ids[q.id] += 1
	_ok(nights[0] > 200 and nights[1] > 150 and nights[2] > 10, "most nights have none or one: " + str(nights))
	_ok(ids.values().all(func(n): return n > 0), "every anomaly turns up sooner or later: " + str(ids))

	for x: Dictionary in Quiet_.LIST:
		var one = _shift(true)
		for i in 20:
			one.save.found[Book.LIST[i].id] = 1
		var shown := []
		one.quiet.connect(func(id, item): shown.append([id, item.show]))
		one.save.sold = "C3"
		one.state.t = x.when.from + 0.0
		one.state.quiet = [{id = x.id, at = x.when.from}]
		one.state.ch = x.when.get("ch", 1)
		one.state.light_switch = x.when.get("lit", false)
		if x.when.get("dark", false):
			one.state.screen = false
			one.state.flash = false
		if x.when.get("look_away", "") != "":
			one.look_at_spot(x.when.look_away)
			Quiet_.tick(one)
			_same(shown.size(), 0, x.id + " waits until you look away")
			one.look_at_spot("")
		var before: Dictionary = one.state.duplicate(true)
		Quiet_.tick(one)
		Quiet_.tick(one)
		_same(shown.size(), 1, x.id + " comes once")
		before.quiet = []
		_same(str(one.state), str(before), x.id + " changes nothing in the rules")


## The time between the appointments: see docs/production/PACING.md.
func _check_pace() -> void:
	var g = _new_game()
	g.start()
	_same(g.state.pace, {hush = [117.5], early = false, opening = ""}, "nothing is held back on the first night but the air at two")
	for drawer: String in Book.DRAWERS:
		_ok(Pace_.OPENING.has(drawer) and Pace_.COMPLAINT.has(drawer), "Control and the complaints have heard about " + drawer)
	for id: String in Pace_.OPENING:
		_ok(Book.BY_ID.has(id) or Book.DRAWERS.has(id), id + " is an ending or a drawer")

	var early := 0
	var greeted := 0
	var false_hush := 0
	for night in 300:
		g.save.last = [Book.LIST[(night * 7) % Book.LIST.size()].id]
		var twin = Rules.new(JSON.parse_string(JSON.stringify(g.save)), true)
		var before: String = g.save.opening
		g.start()
		twin.start()
		if str(g.state.pace) != str(twin.state.pace):
			_ok(false, "the same save gave two different paces")
		if before != "" and before == g.state.pace.opening:
			_ok(false, "Control said the same thing twice running")
		early += int(g.state.pace.early)
		greeted += int(g.state.pace.opening != "")
		false_hush += int(g.state.pace.hush.any(func(at): return at < 117.0 or (at > 118.0 and at < 297.0)))
	_ok(early > 60 and early < 150 and greeted > 120 and greeted < 260 and false_hush > 70 and false_hush < 170, "now and then, not every night: %d %d %d" % [early, greeted, false_hush])

	# a paper may grow a line, but whatever it told you it still tells you
	for id: String in Documents_.DOCS:
		for e: Dictionary in Book.LIST:
			g.save.last = [e.id]
			for night in [1, 2, 3, 4, 40]:
				g.save.runs = night
				g.state.reads = {}
				var now: Dictionary = g.doc(id)
				if not str(now.pages).length() >= str(Documents_.DOCS[id].pages).length() or not _keeps(Documents_.DOCS[id], now):
					_ok(false, "%s lost something after %s on night %d" % [id, e.id, night])
	g.save.runs = 1
	g.save.last = []
	_same(str(g.doc("binder_81")), str(Documents_.DOCS.binder_81), "and on the first night nothing has grown")

	# the card
	g = _shift()
	g.give("card")
	g.read("card")
	_ok(str(g.doc("card")).contains("it is blank"), "the card is blank")
	g.close_read()
	g.read("card")
	_ok(str(g.doc("card")).contains("pencil line"), "and then there is a line to sign on")

	# the air stops before the knocking, and small things only come when it is calm
	g = _shift()
	var heard := []
	g.fx.connect(func(n, _a): heard.append(n))
	while g.state.t < 121.0:
		g.tick(0.25)
		g.poke()
		g.state.figure_away = 0.0
	_ok(heard.has("hush") and heard.has("doorknocks") and heard.find("hush") < heard.find("doorknocks"), "silence, then the knocking")
	g = _shift()
	g.state.t = 90.0
	g.state.said_at = g.state.real - 20.0
	g.state.slow = 0.0
	_ok(Pace_.calm(g), "half past one is calm")
	g.say("you", "Hm.")
	_ok(not Pace_.calm(g), "not while somebody is talking")
	g.state.said_at = -99.0
	for at: int in Pace_.APPOINTMENTS:
		g.state.t = at - 3.0
		_ok(not Pace_.calm(g), "not just before %d" % at)

	# somebody knocks first, once, on a later night
	g = _shift()
	var knocks := []
	g.fx.connect(func(n, a): if n == "doorknocks": knocks.append(a))
	g.state.pace.early = true
	g.state.t = 140.0
	g.state.next_letter.at = 999.0 # the jump would drop the letters of the last hour through the slot, talking
	g.state.said_at = -99.0
	g.state.slow = 0.0
	g.state.once.at60 = true
	g.state.once.at120 = true
	g.look_at_spot("door")
	g.tick(6.0)
	_same(knocks, [[1]], "one knock before yours")
	g.tick(6.0)
	_same(knocks.size(), 1, "and no more")

	g = _new_game()
	g.save.runs = 4
	g.save.last = ["penpals"]
	g.start()
	_same(g.state.next_letter.at, 9.0, "they write sooner to somebody who wrote")


## Every line of the first is still in the second, or has grown.
func _keeps(was: Dictionary, now: Dictionary) -> bool:
	for i in was.pages.size():
		for j in was.pages[i].p.size():
			if not now.pages[i].p[j].begins_with(was.pages[i].p[j]):
				return false
	return true


## With the constant off the player must not notice that any of this exists.
func _check_without_covers() -> void:
	_covers = false
	_ok(Rules.new().panels == Rules.panels_wanted(), "the constant decides for the real game")
	var g = _shift()
	var ear := Ear.new(g)
	for id: String in Room.spots:
		if Room.spots[id].has("panels"):
			_ok(not g.visible(id), id + " is not there without covers")
	_ok(g.panel_open("shape") and g.visible("pattern"), "nothing is covered")
	_run(g, "dial 118; key 1987; do radio power; do radio 104.2; do p_mug; do door with mug; dial 101")
	_ok(ear.heard("Extension 118 has been disconnected."), "nobody answers on 118")
	_ok(g.state.kp_wrong == 1 and g.save.seen.is_empty() and g.state.quiet.is_empty(), "nothing is learned")
	_same(g.state.menu.choices.size(), 3, "things to say to Control")
	var before = Rules.new({found = {dizzy = 2.0}, runs = 3.0, hints = 2.0, hinted = {}, last = ["dizzy"], seen_intro = true}, true)
	_ok(before.save.seen == {} and before.save.found.dizzy == 2 and before.state.panels.shape == 0.0, "a save from before the covers still loads")


# ---------------------------------------------------------------- the big monitor

func _check_machine() -> void:
	var g = _shift()
	var m: Dictionary = g.state.mon
	for to: String in Machine_.ENDS:
		var way: Array = Machine_.solve(m, to)
		_ok(not way.is_empty(), "a line to %s can be laid" % to)
		_ok(way.reduce(func(sum, r): return sum + r[2], 0) in range(5, 14), "a line to %s takes some turning, not all night: %s" % [to, way])
		_ok(not Machine_.linked(g, to), "no line to %s at the start" % to)
	g.act("mu_send")
	g.act("mu_a", 1)
	_ok(m.prog == "" and m.k == [0, 0, 0], "without a card the knobs do nothing")
	_same(g._Machine.load_number(g, "44").size(), 2, "a program that has never run")
	_ok(m.prog == "", "LOAD wants the card once")
	_same(_run(g, "do p_pc_cal; do mu_slot with pc_cal; knobs 2,7,4"), "", "the test picture")
	_ok(m.sharp and g.save.seen.has("prog_cal"), "the picture is true")
	_run(g, "knobs 4,1,7")
	_ok(m.last and m.sharp, "last night is on the screen, and the picture stays true")
	g.act("mu_slot")
	_ok(m.card == "" and m.prog == "" and g.has("pc_cal"), "the card comes out again")
	g._Machine.load_number(g, "44")
	_ok(m.prog == "cal", "LOAD works from now on")
	g.act("cctv")
	_ok(m.view == "cam" and g.state.ch == 1, "the camera knob fetches the camera back first")

	var second = Rules.new(JSON.parse_string(JSON.stringify(g.save)), true)
	second.now = _afternoon
	second.start()
	second._Machine.load_number(second, "44")
	_ok(second.state.mon.prog == "cal" and second.state.mon.card == "", "and on the next night, without the card")

	var lines = _shift()
	lines.state.fuse_open = true
	_run(lines, "do p_pc_power; do mu_slot with pc_power; knobs 0,4,0; do mu_send")
	_same(lines.state.mon.heat, 0, "there is nothing left over for the heating at first")
	_run(lines, "do fusebox lift; do fusebox vent; do mu_send")
	_same(lines.state.mon.heat, 4, "four are left with the lift and the fan off")
	_run(lines, "do fusebox lift; wait 1")
	_same(lines.state.mon.heat, 0, "the lift takes its share back")

	# Whichever comes first, the year or the change to the file.
	for script: String in ["do fusebox lift; year 1900; wait 3; do mu_send; wait 3", "year 1900; wait 3; do mu_send; wait 1; do fusebox lift; wait 3"]:
		var b = _shift()
		_run(b, Walks._FILE)
		_run(b, script)
		_same(b.state.over, "bedrock", "1900 by way of " + script)
	var wrong = _shift()
	wrong.end("counting")
	wrong.tick(3.0)
	wrong.act("door")
	wrong.tick(6.0)
	_ok(wrong.state.over == null and wrong.state.tags.has("count_to"), "a wrong number of knocks gets another try")


# ---------------------------------------------------------------- the tools

func _check_tools() -> void:
	for covers: bool in [true]:
		_covers = covers
		for e: Dictionary in Book.LIST:
			var g = _new_game()
			var words: PackedStringArray = ["to=" + e.id]
			g.save = JumpTo.save(words)
			g.start()
			_same(JumpTo.apply(g, words), "", "jumping to " + e.id)
			_ok(g.state.over == null or e.id in ["habit", "nothingleft"], "a jump to %s stops short of it" % e.id)
		var g = _new_game()
		var words: PackedStringArray = ["at=03:40", "found=20", "seen=all", "do=do rug; do coat; close"]
		g.save = JumpTo.save(words)
		g.start()
		_same(JumpTo.apply(g, words), "", "jumping to a time")
		_ok(g.clock() == "03:40" and g.state.rug and g.found_count() == 20 and g.state.once.has("at180") and not g.state.once.has("at240"), "twenty to four, with twenty endings")
		_same(JumpTo.apply(g, PackedStringArray(["to=nowhere"])), "there is no ending called nowhere", "a jump to nowhere")
	_covers = false
	_ok(Words.new().how("wetpaint").contains("pattern 321456987"), "a walkthrough in plain words")
