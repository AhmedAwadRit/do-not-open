extends SceneTree
## Plays one walkthrough for every ending, then checks the rules one by one.
## Prints a line per failure, then "PASS n/n" (exit 0) or "FAIL n/n" (exit 1).

const Rules := preload("res://core/game.gd")
const Room := preload("res://core/world.gd")
const Book := preload("res://core/endings.gd")
const Texts_ := preload("res://core/texts.gd")
const Codes_ := preload("res://core/codes.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Clues := preload("res://tests/clues.gd")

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


func _initialize() -> void:
	var complaints := Complaints.new()
	OS.add_logger(complaints)

	_check_book()
	for e: Dictionary in Book.LIST:
		_check_walkthrough(e.id)
	_check_steps_are_single_calls()
	_check_clues()
	_check_wording()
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
	_check_papers()
	_check_random_play()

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
		print("FAILED: ", what)


func _same(got: Variant, want: Variant, what: String) -> void:
	_ok(typeof(got) == typeof(want) and got == want, "%s: got %s, wanted %s" % [what, got, want])


static func _afternoon() -> Dictionary:
	return {year = 2026, hour = 14, minute = 37}


func _new_game():
	var g = Rules.new()
	g.now = _afternoon
	g.sfx.connect(_note_name.bind(_sounds))
	g.fx.connect(_note_name.bind(_effects))
	return g


static func _note_name(id: String, arg: Variant, into: Dictionary) -> void:
	if not into.has(id):
		into[id] = {}
	into[id][type_string(typeof(arg)) + " " + str(arg)] = true


## A shift that is old enough to open the door in.
func _shift():
	var g = _new_game()
	g.start()
	g.tick(21.0)
	return g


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


func _check_steps_are_single_calls() -> void:
	var g = _shift()
	var known := ["do", "pick", "self", "wait", "until", "term", "close", "look", "see", "press", "away", "start", "title", "findall", "fast"]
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
	var back = Rules.new(JSON.parse_string(JSON.stringify(g.save)))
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
		var named: bool = told.call("`%s`" % id) or id.begins_with("hb") or id.begins_with("green")
		_ok(named, "EXISTING_MECHANICS.md does not mention " + id)
	for list: Array in [Codes_.KEYPAD.keys(), Codes_.PATTERNS.keys(), Codes_.VEND.keys(), Codes_.ITEMS.keys(), Codes_.RADIO.map(func(r): return "%.1f" % r.f)]:
		for what: String in list:
			_ok(told.call(what), "EXISTING_MECHANICS.md does not mention " + what)

	for e: Dictionary in Book.LIST:
		_ok(Clues.ENDINGS.has(e.id) and Clues.ENDINGS[e.id][0] in ["shown", "nudge", "outside", "luck", "none"] and not Clues.ENDINGS[e.id][1].is_empty(), "clues.gd says how anybody would find " + e.id)
	_same(Clues.ENDINGS.size(), Book.TOTAL, "endings in clues.gd")
	for id: String in Codes_.ITEMS:
		_ok(Clues.NODES.get(id, [""])[0] == "item", "clues.gd has the item " + id)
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
