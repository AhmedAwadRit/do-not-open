class_name World
extends "res://core/spots.gd"
## Every object in the room and what happens when you interfere with it.
##
## spots: id -> {name, verb, when, act, use, more, door, low, focus, hold, global, panels}
##   name, verb: String, or func(state, game) -> String      when: func(state, game) -> bool
##   act: func(game, arg)      use: {item id: func(game, item)}
##   door: counts as touching the door     low: reachable when small     focus: the view steps up to it
##   panels: only there when the desk has covers (g.panels)     more: like use, but only then
## The game is always passed in and never captured, so that a finished game can be freed.

const _Codes := preload("res://core/codes.gd")
const _Texts := preload("res://core/texts.gd")
const _Panels := preload("res://core/panels.gd")
const _Chains := preload("res://core/chains.gd")
const _Documents := preload("res://core/documents.gd")
const _Machine := preload("res://core/machine.gd")

const FOOD := ["crisps", "chocolate", "sandwich", "pizza"]
const FIGURE_STEP := 14.0 ## seconds of nobody looking before it comes one step closer
const FIGURE_BACK := 8.0 ## seconds of being looked at before it goes one step back

static var spots: Dictionary = {}


static func _static_init() -> void:
	_door()
	_locks()
	_red_button()
	_console()
	_desk()
	_monitor()
	_telephone()
	_radio()
	_west_wall()
	_safety()
	_east_wall()
	_vending()
	_floor()
	_global()
	spots.merge(_Panels.spots())
	spots.merge(_Chains.spots())
	spots.merge(_Machine.spots())
	var uses: Dictionary = _Chains.uses()
	for id: String in uses:
		spots[id].more = uses[id]
	for id in spots.keys(): # plain Strings, so that a list of ids sorts and prints cleanly
		var h: Dictionary = spots[id]
		spots.erase(id)
		spots[String(id)] = h


# ---------------------------------------------------------------- helpers

static func _pick(id: String, item: String, name: String, when := Callable(), extra := {}) -> void:
	var h := {
		name = name, verb = "Take",
		when = func(s, g): return not s.got.has(item) and (not when.is_valid() or when.call(s, g)),
		act = func(g, _a): g.give(item),
	}
	h.merge(extra, true)
	spots[id] = h


# ================================================================ THE DOOR

static func _door() -> void:
	spots.door = {
		name = "The door", door = true,
		verb = func(_s, g): return "Go through" if g.finale else "Knock",
		act = _knock,
		use = {
			axe = _axe_door,
			screwdriver = _line("No screws on the front. The hinges look promising."),
			signhalf = _mend_sign,
			duck = _squeak,
			extinguisher = func(g, _i):
				g.sound("foam")
				g.effect("foam", "door")
				g.say("you", "It wasn't on fire. Now it's not on fire and damp."),
		},
	}
	spots.sign = {
		name = "Enamel sign", door = true, verb = "Read",
		act = func(g, _a): g.say("you", "DO NOT OPEN UNTIL PAINT IS DRY." if g.state.sign_fixed else "DO NOT OPEN. The bottom edge is snapped off, as if there used to be more of it."),
		use = {signhalf = _mend_sign},
	}
	spots.peephole = {name = "Peephole", door = true, hold = true, verb = "Look through", act = _peep}
	spots.letterbox = {
		name = func(s, _g): return "Letterbox (there's a note)" if s.letter else "Letterbox",
		door = true,
		verb = func(s, _g): return "Take the note" if s.letter else "Open",
		act = _letterbox,
		use = {
			ironkey = func(g, i): _post(g, i); g.open_in(2.0, "theirturn"),
			resign_signed = func(g, i): _post(g, i); g.open_in(2.0, "accepted"),
			resign = _line("It isn't signed. Whoever's in there will want it signed."),
			handbookc = func(g, i): _post(g, i); g.end_in(2.0, "policy"),
			keycard = func(g, i): _post(g, i); g.after(2.0, func(q): q.sound("ding"); q.end("identity")),
			tape = func(g, i): _post(g, i); g.end_in(2.0, "mixtape"),
			torch = func(g, i): _post(g, i); g.end_in(2.0, "lightreading"),
			torch_dead = _line("A dead lamp is a rude thing to post."),
			crisps = _feed_door,
			chocolate = _feed_door,
			sandwich = _line("It won't fit. The cat flap might take it."),
			pizza = _line("Not through there. It would have to be the cat flap."),
			coin = func(g, i): _post(g, i); g.after(2.0, _coin_comes_back),
			pen = _line("I'd rather keep it. They seem to have their own."),
			brasskey = func(g, i): _post(g, i); g.after(2.0, func(q): q.give("brasskey", true); q.say("other", "Not mine. Try your desk.")),
			axe = _line("It won't fit, and it sends the wrong message."),
			duck = _line("I'd miss it."),
			signhalf = _line("It belongs on the front, not the inside."),
			redcard = _line("Give them a promotion? They'd have to come round here to take it."),
		},
	}
	spots.catflap = {
		name = "Cat flap", door = true, low = true,
		verb = func(s, _g): return "Go in" if s.small else "Push",
		act = _cat_flap,
		use = {
			sandwich = _leave_sandwich,
			crisps = _feed_door,
			chocolate = _feed_door,
			pizza = func(g, i): g.take(i); g.break_rule(4); g.sound("flap"); g.end_in(1.5, "extralarge"),
			mug_tea = _tea_for_door,
			cat = _line("Miso looks at the flap, and then at me, and does not go through it."),
			duck = _squeak,
		},
	}
	spots.mat = {
		name = "Doormat", low = true, door = true,
		verb = func(s, _g): return "Put it back" if s.mat_up else "Lift",
		act = _lift_mat,
	}
	_pick("p_matkey", "matkey", "Key", func(s, _g): return s.mat_up, {low = true})
	spots.bell = {name = "Doorbell", door = true, verb = "Ring", act = _ring_bell}
	spots.plaque = {name = "Brass plaque", verb = "Read", act = func(g, _a): g.read("plaque")}
	spots.days = {name = "Safety board", verb = "Read", act = _days, more = {screwdriver = _turn_days}}
	spots.hollow = {
		name = func(s, _g): return "Thin bit of wall" if s.tags.has("uv_hollow") else "Wall",
		verb = func(s, _g): return "Tap" if s.tags.has("uv_hollow") else "Touch",
		act = func(g, _a):
			g.sound("tap")
			g.say("you", "Hollow. Somebody marked it for a reason." if g.state.tags.has("uv_hollow") else "Blank paper. It sounds a little different just here."),
		use = {axe = _axe_wall},
	}


static func _turn_days(g, _i) -> void:
	if not g.state.armed.has("zerodays"):
		g.say("you", "I could change it. I'd need a reason. A big one.")
		return
	g.state.tags.days0 = true
	g.sound("screw")
	g.effect("days0")
	g.say("you", "Four screws, four tiles. 8395 to nought. I've ruined somebody's year.")


static func _days(g, _a) -> void:
	g.learn("seen_days")
	if g.state.tags.has("days0"):
		g.say("you", "DAYS SINCE LAST OPENING: 0. It's only slightly early.")
	elif g.state.armed.has("zerodays"):
		g.say("you", "8395. It'll have to say nought. The tiles are behind a little window with four screws in it.")
	else:
		g.say("you", "DAYS SINCE LAST OPENING: 8395. That's twenty-three years. So it has been opened before.")


static func _knock(g, _a) -> void:
	var s: Dictionary = g.state
	if g.finale:
		g.end("nothingleft")
		return
	g.break_rule(10)
	g.sound("knock")
	s.knocks = s.knocks.filter(func(k): return s.real - k < 7.0)
	s.knocks.append(s.real)
	if s.knocks.size() == 5:
		s.knocks = []
		g.end_in(1.6, "twobits", "answer")
		g.say("sys", "(Five knocks. The monitor stops humming.)")
	elif s.t >= 120.0 and s.knocks.size() == 1:
		g.after(3.2, func(q): if q.state.knocks.size() < 3: _door_knocks(q), "reply")


static func _door_knocks(g) -> void:
	g.learn("knocks")
	g.sound("doorknocks", [3, 1, 4, 2])
	g.effect("doorknocks", [3, 1, 4, 2])
	g.say("door", "• • •    •    • • • •    • •", 7.0)
	g.attention(9.0)


static func _axe_door(g, _i) -> void:
	var s: Dictionary = g.state
	s.door_hits += 1
	g.sound("axedoor")
	g.effect("shake", 0.5)
	g.strike("Fires only, please.", "axeuse")
	if s.door_hits >= 5:
		g.end("ow")
		return
	g.say("sys", _nth(s.door_hits, ["(The axe bounces.)", "(A scratch, about as long as an eyelash.)", "(Somewhere inside, something shifts its weight.)", "(You hear a breath being drawn in.)"]))


static func _mend_sign(g, i) -> void:
	g.state.sign_fixed = true
	g.take(i)
	g.sound("clunk")
	g.open_in(1.4, "restofsign")


static func _peep(g, _a) -> void:
	var s: Dictionary = g.state
	if s.peeping:
		s.peeping = 0.0
		g.peep.emit(false)
		return
	s.peeping = 0.01
	s.peeps += 1
	g.peep.emit(true)
	g.say("you", _nth(s.peeps, ["Dark in there. Warm, wet sort of dark.", "Still dark. It moves a bit when I do.", "It's not dark. It's black. There's a difference and I don't like it."]))


static func _letterbox(g, _a) -> void:
	if g.state.letter:
		_read_letter(g)
		return
	g.sound("flap")
	g.menu("you", "A brass letterbox. A little warm air comes out of it.", [
		{t = "Reach in", f = func(q): q.sound("flap"); q.end("handshake")},
		{t = "Say hello through it", f = _hello_through},
		{t = "Close it"},
	])


static func _hello_through(g) -> void:
	g.break_rule(3)
	if g.state.letters.is_empty():
		g.say("sys", "(Somebody moves a chair.)")
	else:
		g.say("other", "Write it down. They listen.")


static func _post(g, item: String) -> void:
	g.take(item)
	g.sound("flap")
	g.say("sys", "(It drops. It takes slightly too long to land.)")


static func _coin_comes_back(g) -> void:
	g.say("sys", "(The coin comes back. It is still warm, and it has been polished.)")
	g.give("coin", true)
	g.sound("coin")


static func _feed_door(g, item) -> void:
	g.take(item)
	g.break_rule(4)
	g.sound("flap")
	if _once(g, "fed_" + item):
		g.state.trust += 1
	g.say_in(1.5, "sys", "(Rustling. Then a small, pleased noise.)")


static func _cat_flap(g, _a) -> void:
	if g.state.small:
		g.open_door("throughflap")
		return
	g.sound("flap")
	g.say("you", "A cat flap. In a containment door. There's a name painted on it: MISO, with a very large M.")


static func _leave_sandwich(g, item) -> void:
	var s: Dictionary = g.state
	g.take(item)
	g.break_rule(4)
	s.trust += 1
	g.sound("flap")
	if s.cat == "away":
		s.cat = "coming"
		s.cat_at = s.t + 8.0
	g.say("sys", "(You leave the sandwich half in and half out.)")


static func _tea_for_door(g, _i) -> void:
	g.swap("mug_tea", "mug")
	g.break_rule(4)
	g.sound("flap")
	if _once(g, "teagift"):
		g.state.trust += 1
	g.after(2.0, func(q):
		if q.state.letters.is_empty():
			q.say("sys", "(A slurp. The mug slides back, empty and rinsed.)")
		else:
			q.say("other", "Oh, bless you."))


static func _lift_mat(g, _a) -> void:
	g.state.mat_up = not g.state.mat_up
	g.sound("cloth")
	if g.state.mat_up and not g.state.got.has("matkey"):
		g.say("you", "You have got to be joking.")


static func _ring_bell(g, _a) -> void:
	g.state.bell_at = g.state.real
	g.sound("chime")
	g.after(2.5, func(q): q.say("sys", _nth(_count(q, "bell"), ["(Slippers. They're in no hurry. They stop just behind the door, listening for you.)", "(Slippers again. A sigh.)", "(Slippers. Muttering.)"])), "bell")


static func _axe_wall(g, _i) -> void:
	var s: Dictionary = g.state
	s.wall_hits += 1
	g.sound("axewall")
	g.effect("shake", 0.4)
	g.strike("That is a wall.", "axeuse")
	if s.wall_hits >= 3:
		g.end("longway")
		return
	g.say("you", _nth(s.wall_hits, ["Paper, then plaster, then more paper.", "There's air behind it."]))


# ================================================================ LOCKS

static func _locks() -> void:
	spots.keypad = {
		name = "Keypad", door = true, focus = true, verb = "Use", act = _keypad,
		use = {
			mug_tea = _drown_keypad,
			mug_water = _drown_keypad,
			mug_fish = _line("Absolutely not. He's the Regional Manager."),
			axe = _line("I'd never find out the code."),
		},
	}
	spots.pattern = {name = "Pattern lock", door = true, focus = true, verb = "Use", act = _pattern}
	spots.keyhole = {
		name = func(s, _g): return "Keyhole (key in)" if s.lock.key else "Keyhole",
		door = true,
		verb = func(s, _g): return "Take key back" if s.lock.key else "Look into",
		act = _keyhole,
		use = {
			ironkey = _turn_iron_key,
			brasskey = func(g, i): g.take(i); g.sound("snap"); g.end_in(1.2, "wrongkey"),
			matkey = func(g, i): g.take(i); g.sound("key"); g.open_in(1.2, "spareKey"),
			screwdriver = _line("That's how you lose a screwdriver."),
		},
	}
	spots.wheel = {name = "Wheel", door = true, verb = "Turn", act = _wheel}
	spots.lamps = {
		name = "Three lamps", verb = "Look",
		act = func(g, _a):
			g.learn("desk_lamps")
			g.say("you", "Numbers, metal, shape. %s lit." % ["No", "One", "Two", "All three"][g.state.lock.values().count(true)]),
	}
	spots.hinge = {
		name = "Hinges", door = true, verb = "Look",
		act = func(g, _a): g.say("you", "Three hinge pins, each held by a screw. On my side of the door. That seems like an oversight." if g.state.pins == 3 else "Down to %d." % g.state.pins),
		use = {screwdriver = _unscrew_hinge, axe = _axe_door},
	}
	spots.intercom = {name = "Intercom", door = true, verb = "Talk", act = _intercom}


static func _keypad(g, key) -> void:
	var s: Dictionary = g.state
	if key == null or _no_power(g):
		return
	key = str(key)
	if key == "C":
		s.kp = ""
		s.kp_msg = ""
		g.sound("beep", 0)
		return
	if s.kp.length() >= 4:
		s.kp = ""
	s.kp_msg = ""
	s.kp += key
	g.sound("beep", key.to_int() + 1)
	if s.kp.length() < 4:
		return
	var code: String = s.kp
	if code == _Codes.OFFICIAL_CODE:
		s.knows_code = true
		g.learn("code_7258")
		s.kp_msg = "OK"
		if not s.lock.code:
			s.lock.code = true
			g.sound("unlock")
			g.effect("lamp", "code")
			g.say("sys", "(One of the three lamps on the desk lights up. Behind you, the wheel gives a little.)")
		return
	var d: Dictionary = g.now.call()
	g._Journal.tried(g, code)
	if g.panels and _Machine.keypad(g, code, "%02d%02d" % [d.hour, d.minute]):
		s.kp_msg = "OK"
		return
	if code == "0001" and s.armed.has("rollover"):
		s.kp_msg = "OK"
		s.tags.one_more = true
		return
	var hit: String = _Codes.KEYPAD.get(code, "punctual" if code == "%02d%02d" % [d.hour, d.minute] else "")
	if hit != "":
		s.kp_msg = "OK"
		g.sound("unlock")
		g.open_in(1.2, hit)
		return
	if g.panels and _Panels.CODES.has(code):
		s.kp_msg = "OK"
		g.sound("unlock")
		_Panels.release(g, _Panels.CODES[code], "code")
		return
	s.kp_wrong += 1
	s.kp_msg = "NO"
	g.sound("wrong")
	_Panels.mistake(g)
	if s.kp_wrong >= 10:
		g.open_in(1.0, "bruteforce")
		return
	match s.kp_wrong:
		1: g.say("sys", "No.")
		3: g.say("sys", "Still no.")
		5: g.say("you", "The keypad would like you to stop guessing.")
		7: g.say("you", "It has started sighing between tries.")
		9: g.say("you", "I think it's going to do something.")


static func _drown_keypad(g, item) -> void:
	g.swap(item, "mug")
	g.sound("spark")
	g.open_in(1.5, "everynumber")


## dots: the dots in the order they were drawn, 1 to 9.
static func _pattern(g, dots) -> void:
	var s: Dictionary = g.state
	if not dots is Array or dots.is_empty() or _no_power(g):
		return
	var p := _Codes.norm_pattern(dots)
	if p == _Codes.OFFICIAL_PATTERN:
		if not s.lock.pattern:
			s.lock.pattern = true
			g.sound("unlock")
			g.effect("lamp", "pattern")
			g.say("sys", "(A lamp lights. The S stays on the glass for a second, as if someone on the other side had drawn it back.)")
	elif _Codes.PATTERNS.has(p):
		g.sound("unlock")
		g.open_in(1.0, _Codes.PATTERNS[p])
	else:
		g.sound("wrong")
		_Panels.mistake(g)
		if _once(g, "patwrong"):
			g.say("you", "Not that shape. It must be a shape somebody would remember.")


static func _keyhole(g, _a) -> void:
	var s: Dictionary = g.state
	if s.lock.key:
		s.lock.key = false
		g.give("ironkey", true)
		g.sound("key")
		return
	g.say("you", "There's a light in there. It goes out when I look, like a fridge.")


static func _turn_iron_key(g, item) -> void:
	g.take(item)
	g.state.lock.key = true
	g.sound("key")
	g.effect("lamp", "key")
	g.say("sys", "(It turns. Across the room, a lamp lights on the desk. The wheel gives a little.)")


static func _wheel(g, _a) -> void:
	var s: Dictionary = g.state
	var k: String = ("c" if s.lock.code else "") + ("k" if s.lock.key else "") + ("p" if s.lock.pattern else "")
	if k == "":
		s.wheel_tugs += 1
		g.sound("strain")
		g.effect("shake", 0.1)
		g.effect("wheeltug")
		if s.wheel_tugs >= 10:
			g.end("upperbody")
			return
		g.say("you", _nth(s.wheel_tugs, ["Locked. Over on the desk, three little lamps, all dark.", "Locked. It moved a hair. Or I did.", "Something in it creaks. Might be me.", "I felt that give.", "It's definitely looser.", "It is coming.", "Nearly.", "Nearly.", "One more."]))
		return
	g.sound("wheel")
	g.effect("wheel")
	var all_three := "bothsides" if s.synced and s.knocked_five and s.t >= 298.0 else "stillwarm"
	g.open_in(1.8, {c = "smallerdoor", k = "mops", p = "wetpaint", ck = "behindyou", cp = "signage", kp = "breathesin"}.get(k, all_three))


static func _unscrew_hinge(g, _i) -> void:
	var s: Dictionary = g.state
	s.pins -= 1
	g.sound("screw")
	if s.pins <= 0:
		g.open_in(1.0, "unhinged")
	else:
		g.say("you", "One pin out. It didn't seem to mind." if s.pins == 2 else "Two out. The door has started to lean.")


static func _intercom(g, _a) -> void:
	g.sound("click")
	g.menu("you", "You hold down the button on the intercom.", [
		{t = "\"Knock knock.\"", f = func(q): q.break_rule(3); q.after(1.0, _whos_there)},
		{t = "\"Please.\"", f = _say_please},
		{t = "\"What are you?\"", f = func(q): q.break_rule(3); q.sound("click"); q.say_in(0.9, "door", "A door. What do you need me to be?")},
		{t = "Let go of the button"},
	])


static func _whos_there(g) -> void:
	g.menu("door", "Who's there?", [
		{t = "\"Door.\"", f = func(q): q.after(1.0, _door_who)},
		{t = "\"The guard.\"", f = func(q): q.say("door", "Oh. You're allowed to be there. That isn't a joke.")},
		{t = "Let go of the button"},
	])


static func _door_who(g) -> void:
	g.menu("door", "Door who?", [
		{t = "\"...\"", f = func(q): q.open_in(1.5, "knockknock")},
		{t = "Let go of the button"},
	])


static func _say_please(g) -> void:
	var s: Dictionary = g.state
	g.break_rule(3)
	s.pleases += 1
	g.sound("click")
	if s.pleases >= 3:
		g.open_in(1.5, "please")
	else:
		g.say_in(1.0, "door", "...pardon?" if s.pleases == 1 else "Say that again.")


# ================================================================ THE RED BUTTON

static func _red_button() -> void:
	spots.redbutton = {
		name = func(s, _g): return "Red button" if s.cover else "Safety cage",
		hold = true,
		verb = func(s, _g): return "Lift" if not s.cover else "Press" if s.cd == null else "Press (stop)",
		act = _press_red,
		use = {
			axe = func(g, _i): g.state.cover = true; g.sound("smash"); g.break_rule(2); g.end("overkill"),
			cat = _cat_red,
			screwdriver = _follow_wire,
		},
	}
	spots.pedestal = {
		name = "Side panel", low = true, verb = "Look",
		act = func(g, _a): g.say("you", "A panel under the red button, held on by four screws. " + ("And seven tiny unlit lights in a row." if g.state.hb.is_empty() else "There's a round gap in the top I hadn't noticed. %d of seven tiny lights are on." % g.state.hb.size())),
		use = {screwdriver = _follow_wire},
	}
	spots.gold = {
		name = "Gold button", verb = "Press",
		when = func(s, _g): return s.hb.size() >= 7,
		act = func(g, _a): g.sound("bigbutton"); g.end("gold"),
	}
	# Seven hidden ones: under the desk, in the plant pot, on the back of the portrait,
	# on the side of the vending machine, in the fuse box, under the memo, in the locker.
	_tiny_button(1, true)
	_tiny_button(2, true, func(s, _g): return s.plant.dug)
	_tiny_button(3, false, func(s, _g): return s.painting)
	_tiny_button(4, false)
	_tiny_button(5, false, func(s, _g): return s.fuse_open)
	_tiny_button(6, false, func(s, _g): return s.memo_up)
	_tiny_button(7, false, func(s, _g): return s.locker.open)


static func _tiny_button(n: int, low: bool, when := Callable()) -> void:
	var h := {name = "Tiny button marked %d" % n, verb = "Press", low = low, act = func(g, _a): _press_tiny(g, n)}
	if when.is_valid():
		h.when = when
	spots["hb%d" % n] = h


static func _press_red(g, _a) -> void:
	var s: Dictionary = g.state
	if not s.cover:
		s.cover = true
		g.sound("glass")
		if _once(g, "cover"):
			g.say("control", "You have lifted the cage. People do that. Now they put it back.")
		return
	s.presses += 1
	g.sound("bigbutton")
	g.break_rule(2)
	if not s.power.console:
		g.say("you", "Click. No power. Oddly unsatisfying.")
		return
	g.strike("You pressed the red button.", "red")
	if s.presses >= 25:
		g.end("compulsion")
		return
	if s.cd == null:
		s.cd = 60.0
		g.effect("countdown", true)
		if s.presses == 1:
			g.say_in(3.0, "control", "There is now a number. We would like there to not be a number. You could press it again.", "cdsay")
		return
	var left: float = s.cd
	s.cd = null
	g.effect("countdown", false)
	g.cancel("cdsay")
	if left <= 3.0:
		g.end("showingoff")
		return
	g.say("control", _nth(ceili(s.presses / 2.0), ["Thank you. Do not do that again.", "And again you have stopped it. Is this fun for you?", "We are going to stop commenting.", "..."]))


static func _cat_red(g, item) -> void:
	if not g.state.cover:
		g.say("you", "Miso sits on the cage. The cage holds. Miso looks at me as though that's my fault.")
		return
	g.take(item)
	g.break_rule(2)
	g.sound("meow")
	g.open_in(1.5, "itwasthecat")


static func _follow_wire(g, _i) -> void:
	g.sound("screw")
	if not g.panels:
		g.end_in(1.5, "followwire")
	elif g.state.tags.has("wire"):
		g.say("you", "The panel's off. It's only the one wire, and it doesn't stop here.")
	else:
		g.state.tags.wire = 1
		g.learn("wire")
		if g.state.rug:
			g.state.tags.wire = 2
			g.say("you", "The panel comes off. For all that button there's one wire. It runs across the floor where the rug was, to the hole in the skirting.")
		else:
			g.say("you", "The panel comes off. For all that button there's one wire. It goes down through the floor and off under the rug.")


static func _press_tiny(g, n: int) -> void:
	var s: Dictionary = g.state
	g.sound("note", n)
	if s.hb.has(n):
		return
	s.hb.append(n)
	if s.hb.size() == 1:
		g.say("you", "A tiny button marked %d. Something lit up over on the desk." % n)
	if s.hb == [1, 2, 3, 4, 5, 6, 7]:
		g.open_in(1.4, "inorder")
	elif s.hb == [7, 6, 5, 4, 3, 2, 1]:
		g.end_in(1.4, "backwards")
	elif s.hb.size() == 7:
		g.effect("goldrise")
		g.sound("goldrise")
		g.say("you", "Something just came up out of the desk. It's gold.")


# ================================================================ THE CONSOLE

static func _console() -> void:
	spots.matrix = {name = "Lamp buttons", focus = true, verb = "Use", act = _matrix}
	spots.colour = {name = "Coloured buttons", focus = true, verb = "Use", act = _colour}
	spots.roman = {name = "Keys I, II and III", focus = true, verb = "Use", act = _roman}
	spots.year = {name = func(s, _g): return "Year counter, %d" % s.year, focus = true, verb = "Set", act = _year}
	spots.flap = {
		name = func(s, _g): return "Lid" if s.flap else "Lid with a note: DON'T",
		verb = func(s, _g): return "Close" if s.flap else "Lift",
		act = _flap,
	}
	for n: int in [1, 2, 3, 4]:
		spots["green%d" % n] = {
			name = "Green button", verb = "Press",
			when = func(s, _g): return s.flap,
			act = func(g, _a): _green(g, n),
		}
	spots.shutter = {
		name = func(s, _g): return "Eye" if s.shutter else "Steel shutter",
		verb = func(s, _g): return "Close the shutter" if s.shutter else "Open",
		act = _shutter,
		use = {pen = _pen_eye, mug_water = _water_eye},
	}
	spots.reset = {name = "RESET lever", verb = "Pull", act = _reset}
	spots.mains = {name = "Desk isolator", verb = func(s, _g): return "Turn off" if s.power.console else "Turn on", panels = true, act = _mains}


## i: 0 to 48, row by row from the top left. "C" puts them all out.
static func _matrix(g, i) -> void:
	var s: Dictionary = g.state
	if i == null or _no_power(g):
		return
	if i is String and i == "C":
		s.matrix.fill(false)
		g.sound("matrix")
		return
	var n := int(i)
	if n < 0 or n >= s.matrix.size():
		return
	s.matrix[n] = not s.matrix[n]
	g.sound("matrix")
	match _Codes.picture_of(s.matrix):
		"allon": g.end_in(1.2, "allon", "matrix")
		"drawadoor": g.open_in(1.2, "drawadoor", "matrix")
		"smile": g.open_in(1.2, "smile", "matrix")
		"xmarks": g.end_in(1.2, "xmarks", "matrix")


## c: 0 green, 1 red, 2 blue, 3 yellow. The first press only wakes it up.
static func _colour(g, c) -> void:
	var m: Dictionary = g.state.colour
	if c == null or _no_power(g) or m.playing:
		return
	if m.round == 0:
		g.sound("click")
		_play_tune(g, 1)
		return
	g.sound("tone", int(c))
	if int(c) != _Codes.TUNE[m.pos]:
		g.sound("wrong")
		m.wrong += 1
		_Panels.mistake(g)
		m.round = 0
		m.pos = 0
		if m.wrong >= 3:
			g.end("simondidnt")
			return
		g.say("door", _nth(m.wrong, ["No.", "Listen."]))
		return
	m.pos += 1
	if m.pos <= m.round:
		return
	m.playing = true # its turn: nothing you press now counts
	if m.round >= _Codes.TUNE_ROUNDS:
		g.open_in(0.7, "goodpupil", "colour")
	else:
		var next: int = m.round + 1
		g.after(0.7, func(q): _play_tune(q, next), "colour")


static func tune_seconds(notes: int) -> float:
	return 0.55 * notes + 0.6


static func _play_tune(g, n: int) -> void:
	var m: Dictionary = g.state.colour
	m.round = n
	m.pos = 0
	m.playing = true
	g.effect("tune", _Codes.TUNE.slice(0, n + 1))
	g.after(tune_seconds(n + 1), func(q): q.state.colour.playing = false, "colour")


## k: 1, 2 or 3.
static func _roman(g, k) -> void:
	var s: Dictionary = g.state
	if k == null or _no_power(g):
		return
	g.sound("clack")
	s.roman.append(int(k))
	if s.roman.size() < 3:
		return
	var order: Array = s.roman
	s.roman = []
	match order:
		[3, 2, 1]:
			g.effect("shake", 1.0)
			g.end_in(2.0, "liftoff")
		[3, 1, 2]:
			g.end_in(1.2, "drill")
		[1, 2, 3]:
			if _once(g, "roman123"):
				g.say("door", "Everyone tries that.")
		_:
			_Panels.mistake(g)
			if _once(g, "romanclunk"):
				g.say("sys", "(Three clunks, a long way down.)")


## step: -10, -1, 1 or 10.
static func _year(g, step) -> void:
	var s: Dictionary = g.state
	if step == null or _no_power(g):
		return
	s.year = clampi(s.year + int(step), _Codes.YEAR_MIN, _Codes.YEAR_MAX)
	g.sound("tick")
	g.cancel("year")
	g.after(3.0, _year_settles, "year")


static func _year_settles(g) -> void:
	var s: Dictionary = g.state
	if not s.power.console:
		return
	g.sound("clunk")
	if g.panels and _Chains.year(g, s.year):
		return
	match s.year:
		_Codes.YEAR: pass
		1900: g.end("bedrock")
		1960: g.open_door("delivery")
		1999: g.say("sys", "(Somewhere, a great many computers hold their breath.)")
		2000: g.end("rolledover")
		var y when y == int(g.now.call().year): g.end("yourtime")
		2099: g.end("museumpiece")
		_:
			if _once(g, "year"):
				g.say("you", "The clock on the wall ran for a moment. Then it changed its mind.")


static func _flap(g, _a) -> void:
	var s: Dictionary = g.state
	if _no_power(g):
		return
	s.flap = not s.flap
	g.sound("glass")
	if s.flap and _once(g, "flap"):
		g.say("you", "Four green buttons and a note. DON'T. It doesn't say which one.")


static func _green(g, n: int) -> void:
	var s: Dictionary = g.state
	if _no_power(g):
		return
	g.sound("bigbutton")
	if s.greens.has(n):
		return
	s.greens.append(n)
	match n:
		1: g.effect("face")
		2: g.effect("flicker")
		3:
			g.sound("knock")
			g.effect("doorknocks", [1])
		4: g.effect("rattle")
	if s.greens.size() == 4:
		g.end_in(1.5, "wesaid")


static func _shutter(g, _a) -> void:
	var s: Dictionary = g.state
	if _no_power(g):
		return
	s.shutter = not s.shutter
	s.eye_for = 0.0
	g.sound("shutter")
	if s.shutter and _once(g, "shutter"):
		g.say("you", "It's an eye. It's in the desk.")


static func _pen_eye(g, _i) -> void:
	if g.state.shutter:
		g.say("you", "No.")
	else:
		_shutter(g, null)


static func _water_eye(g, item) -> void:
	if not g.state.shutter:
		_shutter(g, null)
		return
	if _no_power(g):
		return
	g.swap(item, "mug")
	g.sound("pour")
	g.state.eye_for = 0.0 # it closed, so the contest starts again
	g.say("sys", "(It closes. When it opens it looks grateful.)")
	if _once(g, "eyewater"):
		g.state.trust += 1


## The same circuit as the breaker marked DESK: either one moves both.
static func _mains(g, _a) -> void:
	g.state.power.console = not g.state.power.console
	g.sound("mains")
	if _once(g, "mains"):
		g.say("sys", "(Across the room, something in the fuse box clunks to match.)")
	_desk_power_changed(g)


static func _desk_power_changed(g) -> void:
	var s: Dictionary = g.state
	if not s.power.console and s.cd != null:
		s.cd = null
		g.end("paused")
		return
	_monitor_changed(g)


static func _reset(g, _a) -> void:
	var s: Dictionary = g.state
	if _no_power(g):
		return
	s.resets += 1
	g.sound("lever")
	for tag: String in ["matrix", "colour", "year"]:
		g.cancel(tag)
	s.matrix.fill(false)
	s.kp = ""
	s.kp_msg = ""
	s.roman = []
	s.year = _Codes.YEAR
	s.colour = {round = 0, pos = 0, wrong = 0, playing = false}
	s.flap = false
	s.shutter = false
	s.eye_for = 0.0
	_Panels.put_back(g)
	if s.resets >= 3:
		g.end("resetting")
	elif _once(g, "reset"):
		g.say("you", "Everything on the desk is back where it was. I'm not.")


# ================================================================ THE DESK

static func _desk() -> void:
	spots.panic = {name = "Silent alarm", low = true, verb = "Press", act = _panic}
	spots.handbook = {
		name = "Guard's Handbook", verb = "Read",
		when = func(s, _g): return not s.got.has("handbookc"),
		act = func(g, _a): g.menu("you", "Eight pages, the last one stuck down. A coffee ring on the cover.", [
			{t = "Read it", f = func(q): q.read("handbook")},
			{t = "Take it", f = func(q): q.give("handbookc")},
			{t = "Leave it"},
		]),
	}
	_pick("p_pen", "pen", "Pen")
	spots.photo = {name = "Photograph", verb = "Look at", act = func(g, _a): g.read("photo")}
	_pick("p_mug", "mug", "Mug")
	spots.drawer1 = {
		name = "Top drawer", low = true,
		verb = func(s, _g): return "Close" if s.drawer[1] else "Open",
		act = func(g, _a): g.state.drawer[1] = not g.state.drawer[1]; g.sound("drawer"),
	}
	_pick("p_resign", "resign", "A form", func(s, _g): return s.drawer[1], {low = true})
	_pick("p_fishfood", "fishfood", "Fish food", func(s, _g): return s.drawer[1], {low = true})
	spots.kpmanual = {name = "Leaflet", verb = "Read", low = true, when = func(s, _g): return s.drawer[1], act = func(g, _a): g.read("kpmanual")}
	spots.drawer2 = {
		name = "Middle drawer", low = true,
		verb = func(s, _g): return "Try" if not s.once.has("d2") else "Close" if s.drawer[2] else "Open",
		act = _drawer2,
		use = {brasskey = _unlock_drawer2},
	}
	_pick("p_tape", "tape", "Cassette", func(s, _g): return s.drawer[2], {low = true})
	spots.doodle = {name = "Envelope", verb = "Look at", low = true, when = func(s, _g): return s.drawer[2], act = func(g, _a): g.read("doodle")}
	spots.drawer3 = {name = "Bottom drawer", low = true, verb = "Pull", act = _drawer3}
	_pick("p_duck", "duck", "Rubber duck", func(s, _g): return s.drawer[3] >= 4, {low = true})
	spots.chair = {
		name = "Chair", low = true,
		verb = func(s, _g): return "Get up" if s.sitting else "Use",
		act = _chair,
	}
	spots.kettle = {
		name = "Kettle",
		verb = func(s, _g): return "Hot" if s.kettle.hot else "Boiling" if s.kettle.boil else "Switch on",
		act = _kettle,
		use = {mug = _fill_mug, mug_water = _heat_mug},
	}


static func _panic(g, _a) -> void:
	if g.state.panic_at != null:
		g.say("you", "I've pressed it. It's silent, so who knows.")
		return
	g.state.panic_at = g.state.t
	g.sound("click")
	g.say("you", "Nothing. I suppose that's the point of a silent alarm. The sticker says RESPONSE WITHIN 45 MIN.")


static func _drawer2(g, _a) -> void:
	var s: Dictionary = g.state
	if not s.once.has("d2"):
		g.sound("locked")
		g.say("you", "Locked. Small keyhole, brass.")
		return
	s.drawer[2] = not s.drawer[2]
	g.sound("drawer")


static func _unlock_drawer2(g, _i) -> void:
	if not _once(g, "d2"):
		_drawer2(g, null)
		return
	g.state.drawer[2] = true
	g.sound("unlock")
	g.sound("drawer")


static func _drawer3(g, _a) -> void:
	var s: Dictionary = g.state
	if s.drawer[3] >= 4:
		g.say("you", "It's open. It's never going to close again, either.")
		return
	s.drawer[3] += 1
	g.sound("drawer" if s.drawer[3] >= 4 else "strain")
	if s.drawer[3] < 4:
		g.say("you", _nth(s.drawer[3], ["Stuck.", "Stuck, but it squeaked. Drawers don't squeak like that.", "Nearly."]))


static func _chair(g, _a) -> void:
	var s: Dictionary = g.state
	if s.sitting:
		s.sitting = false
		g.sound("chair")
		return
	if s.small:
		g.say("you", "It would take a rope.")
		return
	g.menu("you", "A swivel chair. The seat is still warm.", [
		{t = "Sit and wait", f = _sit},
		{t = "Spin", f = _spin},
		{t = "Check the cushion", f = _cushion},
		{t = "Leave it"},
	])


static func _sit(g) -> void:
	g.state.sitting = true
	g.state.slow = 0.0
	g.sound("chair")
	g.say("you", "You settle in. Time passes faster when nobody's using it.")


static func _spin(g) -> void:
	var s: Dictionary = g.state
	s.spins += 1
	g.break_rule(7)
	g.sound("spin")
	g.effect("spin")
	if s.spins >= 10:
		g.end("dizzy")
	elif s.spins == 4:
		g.say("control", "We can see you.")
	elif s.spins == 7:
		g.say("you", "I've lost track of the lift.")


static func _cushion(g) -> void:
	if g.state.cushions:
		g.say("you", "Crumbs.")
		return
	g.state.cushions = true
	g.give("coin")
	g.say("you", "A coin, and somebody's tooth. I'm having the coin.")


static func _kettle(g, _a) -> void:
	var k: Dictionary = g.state.kettle
	if k.hot or k.boil:
		g.say("you", "It's boiled. I need the mug." if k.hot else "It's thinking about it.")
		return
	k.boil = 6.0
	g.sound("kettle")


static func _fill_mug(g, item) -> void:
	g.sound("pour")
	if g.state.kettle.hot:
		g.swap(item, "mug_tea")
		if _once(g, "tea"):
			g.say("you", "Tea. The one thing in this room that behaves as expected.")
	else:
		g.swap(item, "mug_water")
		g.say("you", "Cold water. I could have waited for it to boil.")


static func _heat_mug(g, item) -> void:
	if g.state.kettle.hot:
		g.swap(item, "mug_tea")
		g.sound("pour")
	else:
		_kettle(g, null)


# ================================================================ TERMINAL AND MONITOR

static func _monitor() -> void:
	spots.terminal = {name = "Terminal", focus = true, verb = "Use", act = _terminal}
	spots.screen = {
		name = "Monitor switch",
		verb = func(s, _g): return "Turn off" if s.screen else "Turn on",
		act = _screen,
	}
	spots.cctv = {name = func(s, _g): return "Channel knob (channel %d)" % s.ch, verb = "Change channel", act = _channel}


static func term_prompt(g) -> String:
	var t: Dictionary = g.state.terminal
	if t.mode == "game":
		return ">"
	if t.mode == "reply":
		return "SURE?"
	if t.mode == "override":
		return "OVERRIDE WORD:"
	return "0417>" if t["in"] else "PASSWORD:"


static func term_greeting(g) -> PackedStringArray:
	if g.state.terminal["in"]:
		return ["TYPE HELP FOR HELP."]
	return ["DOOR MONITORING TERMINAL", "YOUR PASSWORD IS THE NAME OF YOUR MANAGER."]


static func _terminal(g, line) -> void:
	if line != null and not _no_power(g):
		g.term.emit(str(line), PackedStringArray(_typed(g, str(line))))


## What the terminal answers.
static func _typed(g, raw: String) -> Array:
	var t: Dictionary = g.state.terminal
	var c := " ".join(raw.to_lower().replace("\t", " ").split(" ", false))
	var mails: Array = _Texts.MAILS + _Documents.MAILS if g.panels else _Texts.MAILS
	g.sound("enter")
	if c == "":
		return []
	if not t["in"]:
		if c != _Codes.PASSWORD:
			return ["NO. HE IS DISAPPOINTED.", "HINT: HE IS IN THE ROOM WITH YOU."]
		t["in"] = true
		g.sound("chirp")
		return ["WELCOME, GUARD 0417.", "YOU HAVE %d MESSAGES." % mails.size(), "TYPE HELP FOR HELP."]
	if t.mode == "game":
		match c:
			"open", "open door", "open the door":
				if g.panels and t.get("game", 0) < 2:
					return ["IT IS LOCKED. IT WAS ALWAYS LOCKED."]
				g.open_in(1.5, "nestedgame")
				return ["YOU OPEN THE DOOR.", "INSIDE IS SOMEONE PLAYING THIS."]
			"wait":
				return ["YOU GUARD THE DOOR. +1 POINT."]
			"look":
				return ["YOU ARE IN A SMALL DARK ROOM. THERE IS A DOOR BEHIND YOU.", "THERE IS A MAT.", "THERE IS A TERMINAL HERE. IT HAS A GAME ON IT."]
			"lift mat", "look mat", "look under mat", "take mat", "move mat":
				t.game = maxi(1, t.get("game", 0))
				return ["UNDER THE MAT IS A KEY. OF COURSE THERE IS."]
			"take key", "get key", "key":
				if t.get("game", 0) < 1:
					return ["WHAT KEY?"]
				t.game = 2
				return ["YOU HAVE THE KEY. IT IS WARM."]
			"quit", "exit":
				t.mode = "shell"
				return ["FINAL SCORE: STILL A GUARD."]
		return ["YOU CAN: LOOK, LIFT, TAKE, WAIT, QUIT.", "YOU CANNOT: OPEN DOOR."] if g.panels else ["YOU CAN: LOOK, WAIT, QUIT.", "YOU CANNOT: OPEN DOOR."]
	if t.mode == "reply":
		t.mode = "shell"
		if c != "yes" and c != "y":
			return ["NOT SENT. 40,112 PEOPLE WILL NEVER KNOW."]
		g.sound("mail")
		g.end_in(2.5, "replyall")
		return ["SENDING..."]
	if t.mode == "override":
		t.mode = "shell"
		if c == _Codes.OVERRIDE:
			g.open_in(2.0, "sudo")
			return ["ACCESS GRANTED.", "W H Y   D I D N ' T   Y O U   J U S T   S A Y"]
		return ["INCORRECT. THE WORD IS KNOWN ONLY TO GUARDS WHO LEFT,", "AND WE TAPED OVER MOST OF THOSE."]
	var cmd := c.get_slice(" ", 0)
	var arg := c.substr(cmd.length() + 1)
	if g.panels and cmd == "covers":
		return _Panels.report(g)
	match cmd:
		"help":
			var known := ["MAIL            LIST MESSAGES", "READ <N>        READ ONE", "REPLYALL        TELL EVERYBODY SOMETHING", "ROSTER          WHO IS ON SHIFT", "RECORDS         WHO HAS EVER BEEN ON SHIFT", "OPEN DOOR       DO NOT", "RUN DNO         GAME", "LOGOUT"]
			if g.panels:
				known.insert(5, "COVERS          STATE OF THE DESK")
				known.insert(6, "LOAD <N>        PROGRAM FOR THE BIG TUBE")
				known.insert(7, "ROUTE <WHERE>   A LINE YOU HAVE LAID")
			return known
		"mail":
			return range(mails.size()).map(func(i): return "%d. %s - %s" % [i + 1, mails[i].from.to_upper(), mails[i].subj.to_upper()])
		"read":
			var n := arg.to_int()
			if n < 1 or n > mails.size():
				return ["READ WHICH? 1-%d" % mails.size()]
			var m: Dictionary = mails[n - 1]
			return ["FROM: " + m.from.to_upper(), "RE: " + m.subj.to_upper(), ""] + _wrap(m.body.to_upper(), 54)
		"replyall", "reply":
			if cmd == "reply" and arg != "all":
				return ["REPLIES GO TO EVERYONE. TYPE REPLYALL."]
			if g.panels:
				t.mode = "reply"
				return ["TO: ALL STAFF (40,112)", "\"is it ok if i open the door\"", "SEND TO EVERYBODY? YES OR NO."]
			g.sound("mail")
			g.end_in(2.5, "replyall")
			return ["TO: ALL STAFF (40,112)", "\"is it ok if i open the door\"", "SENDING..."]
		"load":
			if g.panels:
				return _Machine.load_number(g, arg)
		"route":
			if g.panels:
				return _Machine.route(g, arg)
		"roster":
			if arg.contains("end") or arg.contains("now"):
				g.end_in(2.0, "roster")
				return ["0417 SHIFT ENDS: 06:00 -> NOW", "SAVED. EVERYONE'S SHIFT HAS BEEN UPDATED."]
			return ["0417  STARTS 00:00  ENDS 06:00", "RELIEF: 0418", "", "TO EDIT: ROSTER END NOW"]
		"records":
			return ["0413  FIRST    REASON FOR LEAVING: DOOR", "0414  SECOND   REASON FOR LEAVING: DOOR", "0415  THIRD    REASON FOR LEAVING: CHAIR, THEN DOOR", "0416  INES     REASON FOR LEAVING: (SEE DOOR)", "0417  YOU      REASON FOR LEAVING: ________", "", "TO REMOVE A RECORD: DELETE <NUMBER>"]
		"delete":
			if arg == "0417" or arg == "me":
				g.end_in(2.0, "deleted")
				return ["DELETE GUARD 0417? YOU ALREADY SAID YES.", "DONE."]
			if arg.length() == 4 and arg.begins_with("04") and arg.is_valid_int():
				return ["THEY ARE ALREADY AS DELETED AS WE CAN MAKE THEM."]
			return ["DELETE WHO?"]
		"open":
			if not arg.contains("door"):
				return ["OPEN WHAT?"]
			t.mode = "override"
			return ["THIS ACTION NEEDS THE OVERRIDE WORD."]
		"run", "dno":
			if cmd == "run" and not arg.contains("dno"):
				return ["RUN WHAT? (DNO)"]
			t.mode = "game"
			g.sound("chirp")
			return ["D O   N O T   O P E N", "(C) 1983", "YOU ARE A GUARD. THERE IS A DOOR."]
		"xyzzy":
			g.end_in(2.0, "nothinghappens")
			return ["NOTHING HAPPENS."]
		"plugh":
			return ["NOT THAT ONE."]
		"dir", "ls":
			return ["DOOR.EXE   DNO.EXE   GUARDS.DAT   WHY.TXT"]
		"type", "cat":
			if arg.begins_with("why"):
				return ["THIS FILE IS EMPTY."]
			return ["MISO IS NOT ON THIS COMPUTER."] if cmd == "cat" else ["TYPE WHAT?"]
		"logout", "exit":
			t["in"] = false
			return ["GOODBYE, GUARD."]
	return ["\"%s\" IS NOT A THING A GUARD WOULD TYPE." % raw.strip_edges().to_upper().left(30)]


static func _wrap(text: String, width: int) -> Array:
	var lines: Array = [""]
	for word in text.split(" "):
		var longer: String = (lines[-1] + " " + word).strip_edges()
		if longer.length() > width:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines


static func _screen(g, _a) -> void:
	var s: Dictionary = g.state
	s.monitor_touched = true
	s.screen = not s.screen
	g.sound("switch")
	_monitor_changed(g)


static func _channel(g, _a) -> void:
	var s: Dictionary = g.state
	s.monitor_touched = true
	if not g.monitor_on():
		g.say("you", "It's off.")
		return
	if s.mon.view == "prog":
		s.mon.view = "cam" # the knob belongs to the cameras: it only fetches them back
		g.sound("channel")
		return
	s.ch = s.ch % (5 if s.tags.get("ch5", false) else 4) + 1
	s.ch_for = 0.0
	g.sound("channel")
	if s.ch == 5:
		_Chains.channel_five(g)
		return
	if s.ch == 2:
		g.after(1.5, func(q): if q.state.ch == 2 and q.monitor_on(): _Panels.release(q, "shape", "channel"))
	g.say("you", ["Channel one. The door. And me, from behind.", "Channel two. The lift. Empty.", "Channel three. A corridor. There isn't a corridor.", "Channel four. This room. There's a guard in it, watching the door. That isn't where I'm standing."][s.ch - 1])


# ================================================================ TELEPHONE

static func _telephone() -> void:
	spots.phone = {
		name = func(s, _g): return "Telephone (ringing)" if s.ring else "Telephone, ext. 304",
		focus = true,
		verb = func(s, _g): return "Answer" if s.ring else "Use",
		act = _phone,
		use = {screwdriver = _line("Nothing in there but wires and somebody's crumbs.")},
	}


## key: a digit, "D" to dial, "C" to clear, "H" to hang up.
static func _phone(g, key) -> void:
	var s: Dictionary = g.state
	var p: Dictionary = s.phone
	if s.ring:
		var who: String = s.ring
		s.ring = null
		g.cancel("ringstop")
		g.sound("pickupphone")
		g.ringing.emit(false)
		if who == "control":
			_control_calls(g)
		elif who == "security":
			_security_calls(g)
		elif who == "response":
			_response_calls(g)
		else:
			_pauline_calls(g)
		return
	if key == null:
		return
	key = str(key)
	if key == "H":
		g.cancel("ring")
		g.cancel("hangup")
		g.cancel("police")
		_hang(g)
		return
	if p.line != null:
		return
	if key == "C":
		p.digits = ""
		g.sound("click")
	elif key == "D" and s.line != "OUT":
		p.digits = ""
		g.sound("dial")
		_Chains.patched(g)
	elif key == "D":
		var number: String = p.digits
		p.digits = ""
		if number != "":
			g.sound("dial")
			_dial(g, number)
	elif p.digits.length() < 7:
		p.digits += key
		g.sound("dtmf", key)


static func _speak(g, who: String, text: String) -> void:
	g.state.phone.line = who
	g.say(who, text)


static func _hang(g) -> void:
	var p: Dictionary = g.state.phone
	p.line = null
	p.digits = ""
	p.hold = 0.0
	g.cancel("holdmusic")
	g.sound("hangup")


static func _say_and_hang(g, who: String, text: String) -> void:
	g.say(who, text)
	_hang(g)


## A linear conversation. Every step has a way forward and a way out.
static func _chat(g, who: String, steps: Array, ending: String, i := 0) -> void:
	if i >= steps.size():
		g.after(0.8, func(q): q.end(ending, true)) # it was talked through to the end: nothing can be missing
		return
	g.state.phone.line = who
	var choices: Array = steps[i].a.map(func(t): return {t = t, f = func(q): _chat(q, who, steps, ending, i + 1)})
	for t: String in steps[i].get("no", []): # the wrong thing to say
		choices.insert(choices.size() if t.length() % 2 else 0, {t = t, f = func(q): _say_and_hang(q, who, steps[i].bye)})
	choices.append({t = "Hang up", f = _hang})
	g.menu(who, steps[i].q, choices)


static func _dial(g, number: String) -> void:
	var s: Dictionary = g.state
	g._Journal.dialled(g, number)
	match number:
		"0":
			s.phone.hold = 0.01
			_speak(g, "operator", "Operator. Please hold.")
			g.sound("holdmusic")
			g.after(3.0, func(q): _Panels.release(q, "colour", "hold"), "holdmusic")
		"999", "911", "112":
			_police(g)
		"123":
			_speak(g, "phone", "At the third stroke it will be " + g.clock() + ", where you are. It is later where it is.")
			g.after(4.0, _hang, "hangup")
		"101":
			_dial_control(g)
		"404":
			s.phone.line = "phone"
			g.menu("phone", "The department you want cannot be found. To file a grievance anyway, state who it is against.", [
				{t = "\"The door.\"", f = _against_door},
				{t = "\"Control.\"", f = func(q): _say_and_hang(q, "phone", "Control has been told, and is hurt.")},
				{t = "Hang up", f = _hang},
			])
		"304":
			s.phone.line = "you2"
			g.say("sys", "(It should be engaged. It rings.)")
			g.after(2.5, func(q): _chat(q, "you2", [
				{q = "Hello, door room. ...Oh. Oh, it's this call.", a = ["\"Who is this?\"", "\"You sound like me.\""]},
				{q = "Say a number only one of us would know.", a = ["\"0417.\""], no = ["\"0418.\"", "\"304.\""], bye = "No. You're the other one. Put me back."},
				{q = "Which one are you? Quick. What colour are the walls?", a = ["\"Grey.\""], no = ["\"Green.\""], bye = "Then you're further along than I thought. Don't ring here again."},
			], "foryou"), "ring")
		"617":
			g.learn("ext_617")
			s.phone.line = "door"
			g.say("sys", "(You can hear it ringing. Not in the handset. Behind the door.)")
			g.sound("doorphone")
			g.after(4.0, func(q): _chat(q, "door", [
				{q = "...Who gave you this number?", a = ["\"It was on the wall.\"", "\"Who is this?\""]},
				{q = "Nobody has rung in a very long time. What do they say the weather's doing? In here, I mean.", a = ["\"Drizzle, clearing by four.\""] if not q.panels or q.save.seen.has("forecast") else [], no = ["\"I don't know.\"", "\"Snow.\""], bye = "You could find out. Somebody must say. Ring me again when you know, I'd like to hang my washing out."},
				{q = "Drizzle. I like the sound of it. Tell me about it. I'm not going anywhere.", a = ["Tell it about rain"]},
			], "longdistance"), "ring")
		"5550188":
			g.break_rule(9)
			_chat(g, "mum", [
				{q = "Hello? Is that you? It's the middle of the night! Have you eaten?", a = ["\"Yes, Mum.\""] if not g.panels or not s.eaten.is_empty() else [], no = [] if not g.panels or not s.eaten.is_empty() else ["\"Not yet.\"", "\"There's a vending machine.\""], bye = "Then go and eat something and ring me back. I'll sit here. I'm not going to sleep now, am I."},
				{q = "What are they having you do down there?", a = ["\"I guard a door.\"", "\"I'm not supposed to say.\""]},
				{q = "And what's behind it?", a = ["\"Nobody knows.\""]},
			], "mother")
		"5550142":
			_dial_pizza(g)
		"5550199":
			g.break_rule(9)
			s.phone.line = "phone"
			g.menu("phone", "News desk. You're through to the tip line. This had better not be about a door.", [
				{t = "\"It's about a door.\"", f = func(q): q.say("phone", "...Go on."); q.end_in(2.5, "press")},
				{t = "Hang up", f = _hang},
			])
		_:
			if g.panels and _Chains.dial(g, number):
				return
			if number.begins_with("555"):
				g.break_rule(9)
			g.say("phone", "Extension %s has been disconnected. So has the person." % number if number.length() == 3 else "The number you have dialled is not in service.")


static func _against_door(g) -> void:
	if not g.panels:
		g.say("phone", "Your colleague will be informed.")
		g.end_in(2.5, "grievance")
		return
	var choices: Array = [
		{t = "\"I don't know it.\"", f = func(q): q.learn("lead_grievance"); _say_and_hang(q, "phone", "We can't write to a colleague without an extension. Everybody has one. It'll be on a wall somewhere.")},
		{t = "\"304.\"", f = func(q): _say_and_hang(q, "phone", "That is you. You wish to complain about you. It's been noted. It was noted before.")},
	]
	if g.save.seen.has("uv_phone") or g.save.seen.has("ext_617"):
		choices.push_front({t = "\"617.\"", f = func(q): q.say("phone", "Your colleague will be informed."); q.end_in(2.5, "grievance")})
	g.menu("phone", "The door. And on what extension can the door be reached?", choices)


static func _security_calls(g) -> void:
	_chat(g, "phone", [
		{q = "IT Security. Somebody on this desk has just used one-two-three-four. Which guard is this?", a = ["\"0417.\""], no = ["\"0416.\"", "\"0418.\""], bye = "They're not on shift. So you're nobody, and nobody used it. Goodbye."},
		{q = "And who is your manager, 0417?", a = ["\"Gerald.\""], no = ["\"Control.\"", "\"Pauline.\""], bye = "We asked for a name, not a guess. The code has been switched off and on again."},
		{q = "Then I have to ask. Did you honestly think it would be one-two-three-four?", a = ["\"Yes.\"", "\"It's the best one we have.\""]},
	], "audit")


static func _response_calls(g) -> void:
	var choices: Array = [
		{t = "\"There's a word?\"", f = func(q): q.learn("lead_response"); _say_and_hang(q, "phone", "We can't come down without the word. Regulations. The guards all know it. The ones who left did, anyway. We'll ring again.")},
		{t = "\"False alarm.\"", f = func(q): q.state.panic_at = null; _say_and_hang(q, "phone", "Oh. Right. I'd got my hat on and everything.")},
	]
	if g.save.seen.has("marzipan"):
		choices.push_front({t = "\"Marzipan.\"", f = func(q): q.say("phone", "That's the one. We're on our way. Well, I am."); q.end_in(3.0, "response")})
	g.state.phone.line = "phone"
	g.menu("phone", "Response. We're at the top of the lift. What's the word for tonight?", choices)


static func _confess(g) -> void:
	g.say("control", "...say that again?")
	g.end_in(2.5, "confession")


static func _dial_control(g) -> void:
	var choices: Array = [
		{t = "\"What's behind the door?\"", f = func(q): _say_and_hang(q, "control", "We find it helps not to ask that. Look at the walls.")},
		{t = "\"I've opened it.\" (You haven't.)", f = _confess},
		{t = "Hang up", f = _hang},
	]
	if not g.state.letters.is_empty():
		choices.push_front({t = "\"Someone is writing to me from the other side.\"", f = func(q):
			q.say("control", "Thank you for telling us. You've done exactly the right thing.")
			q.end_in(3.0, "employee")})
	if g.panels:
		choices.push_front({t = "\"Are there any instructions?\"", f = _ask_for_instructions})
	g.state.phone.line = "control"
	g.menu("control", "Control. You are not supposed to need anything.", choices)


static func _ask_for_instructions(g) -> void:
	g.learn("ext_101")
	_say_and_hang(g, "control", "Instructions? ...Nobody has asked. One moment. There. Those are the keys. Please do not do anything instructive with them.")
	g.after(2.0, func(q): _Panels.release(q, "keys", "control"))


static func _dial_pizza(g) -> void:
	var s: Dictionary = g.state
	g.break_rule(9)
	if s.pizza_at != null or s.got.has("pizza"):
		_speak(g, "phone", "It's on its way, boss. You're a long way down.")
		g.after(3.0, _hang, "hangup")
		return
	s.phone.line = "phone"
	g.menu("phone", "Pizza. Is this the door people? You lot always want it left in the lift.", [
		{t = "\"Extra large, please.\"", f = func(q):
			q.state.pizza_at = q.state.t + 20.0
			_say_and_hang(q, "phone", "Twenty minutes. Don't open anything.")},
		{t = "Hang up", f = _hang},
	])


static func _police(g) -> void:
	var p: Dictionary = g.state.phone
	p.emergency += 1
	if p.emergency >= 2:
		_speak(g, "phone", "Right. Stay where you are.")
		g.end_in(2.5, "emergency")
		return
	_speak(g, "phone", "Emergency. Which serv... is this the door room? Is it open? Then don't ring us again.")
	g.after(4.0, _hang, "police")


static func _control_calls(g) -> void:
	g.state.phone.line = "control"
	g.menu("control", "Control. One o'clock check. What is the door doing?", [
		{t = "\"Being shut.\"", f = func(q): _say_and_hang(q, "control", "Good. Keep it doing that.")},
		{t = "\"Making noises.\"", f = func(q): _say_and_hang(q, "control", "It isn't. Those are pipes. If it does it again at two, do not count them.")},
		{t = "\"It's open.\" (It isn't.)", f = _confess},
	])


static func _pauline_calls(g) -> void:
	_chat(g, "caller", [
		{q = "Pauline? Is that Pauline?", a = ["\"Speaking.\""]},
		{q = "Oh, thank God. You sound awful. Are you still coming to the christening?", a = ["\"Wouldn't miss it.\""]},
		{q = "And you'll bring your brother? The nice one?", a = ["\"I'll bring both.\""]},
	], "pauline")


static func _ring(g, who: String) -> void:
	var s: Dictionary = g.state
	if s.phone.line != null or s.menu != null:
		return
	if s.line != "OUT":
		_Chains.missed(g, who)
		return
	s.ring = who
	g.ringing.emit(true)
	g.sound("phonering")
	g.attention(10.0)
	g.after(25.0, _ring_out, "ringstop")


static func _ring_out(g) -> void:
	if g.state.ring:
		g.state.ring = null
		g.ringing.emit(false)
		g.say("sys", "(It stops ringing. The quiet is worse.)")


# ================================================================ RADIO

const SIDE_A := [
	[1.0, "Is it going? It's going. Hello. I had this chair before you."],
	[6.0, "If you want the computer to do it for you, the override word is \"marzipan\". Don't ask."],
	[12.0, "I'm going to try the door now. I'll tell you what's in there. Just leave the tape run..."],
	[18.0, "(It runs for forty minutes. Nobody comes back to stop it.)"],
]
const SIDE_B := [
	[1.0, "(A lift. Footsteps. A drawer being pulled.)"],
	[6.0, "(A tape going into a machine. A click. A breath.)"],
	[10.0, "(The same breath you just took.)"],
]
const ON_AIR := {
	"weather": ["radio", "Dark overnight. Tomorrow, dark. In the chamber: drizzle, clearing by four."],
	"numbers": ["radio", "Six. Two. Zero. Nine. ... Six. Two. Zero. Nine."],
	"talk": ["radio", "We have a caller who says he guards a door. Sir, have you tried opening it? ...He's gone quiet, folks."],
	"music": ["radio", "♪ slow, a bit flat, quite nice"],
	"static": ["sys", "(Static. If you listen, it has a sort of rhythm to it.)"],
}


static func _radio() -> void:
	spots.radio = {
		name = func(s, _g): return "Radio, %.1f" % s.radio.f if s.radio.on else "Radio-cassette",
		focus = true, verb = "Use", act = _tune_radio,
		use = {
			tape = func(g, _i): g.menu("you", "The cassette clicks into place.", [
				{t = "Play side A", f = func(q): _play_tape(q, "A")},
				{t = "Play side B", f = func(q): _play_tape(q, "B")},
				{t = "Take it out"},
			]),
		},
	}


## a: "power", "stop", or a frequency.
static func _tune_radio(g, a) -> void:
	var r: Dictionary = g.state.radio
	if a is String:
		if a == "power":
			r.on = not r.on
			r.tape = null
			g.sound("switch")
		elif a == "stop":
			r.tape = null
			r.tape_for = 0.0
			g.sound("click")
			return
		else:
			return
	elif a is float or a is int:
		r.f = snappedf(clampf(a, 88.0, 108.0), 0.1)
		r.static_for = 0.0
	else:
		return
	if not r.on:
		return
	var id = _Codes.station_at(r.f).get("id")
	if id == null and g.panels and absf(r.f - _Documents.CANTEEN) < 0.16:
		id = "canteen"
	if id == "music":
		g.after(1.5, func(q): if q.state.radio.on and q.state.radio.last == "music": _Panels.release(q, "colour", "radio"))
	if id == "numbers":
		g.learn("radio_numbers")
	if id == "weather":
		g.learn("forecast")
	if id == "canteen" and r.last != id:
		_Chains.canteen(g)
	elif id != null and r.last != id:
		g.say(ON_AIR[id][0], ON_AIR[id][1], 6.0)
	r.last = id


static func _play_tape(g, side: String) -> void:
	var r: Dictionary = g.state.radio
	g.sound("tape")
	r.on = false
	r.tape = side
	r.tape_for = 0.0
	g.attention(12.0)


# ================================================================ LIFT, LOCKER, FUSES

static func _west_wall() -> void:
	spots.lift = {
		name = func(s, _g): return "Lift (your relief is waiting)" if s.shift_over else "Lift" if s.power.lift else "Lift (no power)",
		low = true,
		verb = func(s, _g): return "Go home" if s.shift_over else "Leave",
		act = _lift,
		use = {redcard = _lift_redcard, axe = _axe_lift},
	}
	_pick("p_pizza", "pizza", "Pizza (in the lift)", func(s, _g): return s.pizza_at != null and s.t >= s.pizza_at, {low = true})
	spots.punch = {name = "Punch clock", verb = "Punch in", act = _punch}
	spots.lightswitch = {name = "Pull cord", verb = "Pull", act = _pull_cord}
	spots.coat = {
		name = "Somebody's coat",
		verb = func(s, _g): return "Move aside" if s.coat else "Check pockets",
		act = _coat,
	}
	spots.locker = {
		name = func(s, _g): return "Locker door" if s.hiding else "Locker" if s.locker.open else "Locker (combination dial)",
		low = true, focus = "dial",
		verb = func(s, _g): return "Climb out" if s.hiding else "Hide inside" if s.locker.open else "Use",
		act = _locker,
	}
	spots.p_torch = {
		name = "Another torch", verb = "Take",
		when = func(s, _g): return s.locker.open and not s.got.has("torch_dead"),
		act = func(g, _a): g.say("you", "Not a torch. A violet lamp. No battery."); g.give("torch_dead"),
	}
	spots.mirror = {name = "Mirror", verb = "Look", act = _mirror}
	spots.fusebox = {
		name = "Fuse box", focus = true,
		verb = func(s, _g): return "Use" if s.fuse_open else "Open",
		act = _fuses,
		use = {
			mug_tea = _drown_fuses,
			mug_water = _drown_fuses,
			axe = _line("I'd like to keep my eyebrows."),
		},
	}
	spots.clock = {
		name = func(s, _g): return "Wall clock" if s.clock_battery else "Stopped clock",
		verb = "Reach for", act = _clock,
	}


static func _lift(g, _a) -> void:
	var s: Dictionary = g.state
	if s.small:
		g.say("you", "The button is a very long way up.")
	elif not s.power.lift:
		g.sound("dead")
		g.say("you", "Dead. Just two steel doors with a draught between them.")
	elif not g.has("keycard"):
		g.say("you", "It wants my keycard.")
	elif s.shift_over:
		_go_up(g)
	else:
		g.menu("you", "The sign says to leave by the lift, which is not what signs usually say." if s.alarm else "You could just go. The shift isn't over.", [
			{t = "Take the lift", f = _go_up},
			{t = "Stay"},
		])


static func _go_up(g) -> void:
	var s: Dictionary = g.state
	g.sound("ding")
	if g.has("cat"):
		g.end("stolecat")
	elif g.has("mug_fish"):
		g.end("stolefish")
	elif s.alarm:
		g.end("evacuation")
	elif s.cd != null:
		g.end("notmyproblem")
	elif not s.shift_over:
		g.end("notforme" if s.t < 15.0 else "abandoned")
	elif s.trust >= 3 and s.letters.size() >= 3:
		g.end("penpals")
	elif not s.clocked_in:
		g.end("unpaid")
	else:
		var clean: bool = not s.touched_door and s.strikes == 0 and s.presses == 0 and s.rules.is_empty() and s.hb.is_empty()
		g.end("exemplary" if clean else "endofshift")


static func _lift_redcard(g, _i) -> void:
	if not g.state.power.lift:
		_lift(g, null)
		return
	g.sound("ding")
	g.end("promotion")


static func _axe_lift(g, _i) -> void:
	if g.state.power.lift:
		g.say("you", "It's working. You don't axe a working lift.")
		return
	g.sound("axedoor")
	g.effect("shake", 0.5)
	g.end_in(0.8, "betweenfloors")


static func _punch(g, _a) -> void:
	if g.state.clocked_in:
		g.say("you", "Already in. It only goes one way.")
		return
	g.state.clocked_in = true
	g.sound("punch")
	g.say("you", "Punched in. Officially, I exist.")


static func _pull_cord(g, _a) -> void:
	var s: Dictionary = g.state
	s.light_switch = not s.light_switch
	g.sound("switch")
	s.flicks = s.flicks.filter(func(x): return s.real - x < 30.0)
	s.flicks.append(s.real)
	if s.radio.on and _Codes.station_at(s.radio.f).get("id") == "music":
		if s.flicks.size() == 4:
			g.say("sys", "(The door is tapping along.)")
		if s.flicks.size() >= 8:
			g.end("disco")
			return
	if g.lights_on() and _once(g, "bulb"):
		g.say("you", "Forty watts. The corners have moved back a bit. They haven't gone.")


static func _coat(g, _a) -> void:
	var s: Dictionary = g.state
	if not s.coat:
		s.coat = true
		g.give("coin")
		g.read("coatnote")
		return
	s.tags.coataside = not s.tags.get("coataside", false)
	g.sound("cloth")


## i: which of the three dials to turn by one, while it is locked.
static func _locker(g, i) -> void:
	var s: Dictionary = g.state
	var lock: Dictionary = s.locker
	if s.hiding:
		s.hiding = false
		s.hide_for = 0.0
		g.sound("locker")
		g.hide.emit(false)
		return
	if not lock.open:
		if i == null:
			return
		lock.dial[int(i)] = (lock.dial[int(i)] + 1) % 10
		g.sound("dialtick")
		if lock.dial == _Codes.LOCKER:
			lock.open = true
			g.sound("locker")
			g.unfocus.emit()
			g.say("you", "It opens. Room for a coat, or for a person who's had enough.")
		return
	s.hiding = true
	s.hide_for = 0.0
	s.slow = 0.0
	g.sound("locker")
	g.hide.emit(true)
	if s.real - s.bell_at < 15.0:
		g.cancel("bell")
		g.open_in(2.5, "dingdong")
		return
	g.say("you", "It's snug. You can see the room through the slats. The room can't see you.")


static func _mirror(g, _a) -> void:
	var s: Dictionary = g.state
	s.mirror += 1
	g.sound("tick")
	if s.mirror >= 5:
		g.end("afteryou")
		return
	g.say("you", _nth(s.mirror, ["I look tired.", "I look more tired than I feel.", "I didn't blink then. One of us did.", "It's looking at the door. I'm not looking at the door."]))


## k: "lights", "maglock", "lift", "vent", "console" or "mystery".
static func _fuses(g, k) -> void:
	var s: Dictionary = g.state
	if not s.fuse_open:
		s.fuse_open = true
		g.sound("locker")
	if k == null or not s.power.has(k):
		return
	if k == "mystery" and g.panels and _Machine.spare(s) < _Machine.UNMARKED:
		g.sound("breaker")
		g.sound("spark")
		g.learn("load_mystery")
		g.say("sys", _nth(_count(g, "unmarked"), ["(It won't stay down. It jumps back. Whatever is on the other end wants more than the rest of this room has left over.)", "(It jumps back. There would have to be less going on in here.)"]))
		return
	s.power[k] = not s.power[k]
	g.sound("breaker")
	var on: bool = s.power[k]
	match k:
		"mystery":
			g.end_in(0.4, "unlabelled")
		"console":
			_desk_power_changed(g)
		"maglock":
			if not on:
				g.say("sys", "(A hum you had stopped noticing stops.)")
		"vent":
			if not on:
				g.say("sys", "(The fan winds down. The air settles.)")
		"lift":
			if not on:
				g.say("sys", "(The lift gives up between floors.)")


static func _drown_fuses(g, item) -> void:
	g.swap(item, "mug")
	g.sound("spark")
	g.end_in(0.4, "conductivity")


static func _clock(g, _a) -> void:
	g.menu("you", "An ordinary wall clock. It says " + g.clock() + ". So does everything else, after a moment.", [
		{t = "Wind it forward an hour", f = _wind_clock},
		{t = "Take the battery", f = _stop_clock} if g.state.clock_battery else {t = "Put a battery back", f = _start_clock},
		{t = "Leave it"},
	])


static func _wind_clock(g) -> void:
	var s: Dictionary = g.state
	if not s.clock_battery:
		g.say("you", "It doesn't move. It's stopped caring.")
		return
	g.sound("wind")
	s.t = minf(g.SHIFT_END, floorf(s.t) + 60.0)
	if s.t >= g.SHIFT_END:
		s.shift_over = true
		g.end("fasthands")
		return
	g.say("you", "It's " + g.clock() + " now. Nobody objects.")


static func _stop_clock(g) -> void:
	g.state.clock_battery = false
	g.sound("clockstop")
	g.give("battery")
	g.say("sys", "(The clock stops. So does the rest of it.)")


static func _start_clock(g) -> void:
	if g.take("battery"):
		g.state.clock_battery = true
		g.sound("click")
	else:
		g.say("you", "I haven't got one.")


# ================================================================ SAFETY EQUIPMENT

static func _safety() -> void:
	spots.fireaxe = {
		name = "Fire axe",
		verb = func(s, _g): return "Break glass" if s.axe_glass else "Take",
		when = func(s, _g): return not s.got.has("axe"),
		act = _fire_axe,
	}
	spots.alarm = {name = "Fire alarm", verb = "Pull", act = _alarm}
	_pick("p_ext", "extinguisher", "Extinguisher", Callable(), {low = true})
	spots.camera = {
		name = func(s, _g): return "Camera (foamed)" if s.camera_blind else "Security camera",
		verb = "Wave",
		act = func(g, _a): g.say("control", "We can't see you. Are you waving?" if g.state.camera_blind else _nth(_count(g, "wave"), ["Stop waving.", "We saw it the first time.", "All right. Hello."])),
		use = {extinguisher = _foam_camera},
	}
	spots.smoke = {
		name = "Smoke detector", verb = "Take battery",
		when = func(s, _g): return not s.smoke_taken,
		act = _smoke,
	}
	spots.noticeboard = {name = "Noticeboard", focus = true, verb = "Read", act = func(_g, _a): pass}
	spots.memo = {name = "Memo", verb = func(s, _g): return "Drop" if s.memo_up else "Lift", act = _memo}


static func _fire_axe(g, _a) -> void:
	if g.state.axe_glass:
		g.state.axe_glass = false
		g.sound("glassbreak")
		g.strike("That glass was for fires.", "glass")
		return
	g.give("axe")


static func _alarm(g, _a) -> void:
	if g.state.alarm:
		g.say("you", "It doesn't un-pull.")
		return
	g.state.alarm = true
	g.sound("alarm")
	g.effect("alarm", true)
	g.after(1.0, func(q): _Panels.release(q, "keys", "drill"))
	g.say_in(2.0, "control", "There is no fire. We would know. Kindly evacuate anyway.")


static func _foam_camera(g, _i) -> void:
	var s: Dictionary = g.state
	if s.camera_blind:
		return
	s.camera_blind = true
	s.blind_at = s.t
	g.sound("foam")
	g.effect("foam", "camera")
	g.say("control", "Hello? It has gone white. Is it snowing in there?")


static func _smoke(g, _a) -> void:
	g.strike("The smoke detector is a friend.", "smoke")
	g.state.smoke_taken = true
	g.sound("chirp")
	g.give("battery")


static func _memo(g, _a) -> void:
	g.state.memo_up = not g.state.memo_up
	g.sound("paper")
	if g.state.memo_up and _once(g, "memo"):
		g.learn("seen_memo")
		g.say("you", "Someone's been doing sums under here. 7734. And \"turn it upside down\".")


# ================================================================ PORTRAIT, VENT, PLANT, GERALD

static func _east_wall() -> void:
	spots.thermostat = {name = func(s, _g): return "Thermostat, %d°" % s.thermo, focus = true, verb = "Use", act = _thermostat}
	spots.painting = {
		name = "Portrait of the Founder",
		verb = func(s, _g): return "Close" if s.painting else "Straighten",
		act = _painting,
	}
	spots.safe = {
		name = "Safe", focus = true,
		verb = func(s, _g): return "Look in" if s.safe.open else "Use",
		when = func(s, _g): return s.painting,
		act = _safe,
	}
	_pick("p_redcard", "redcard", "Red keycard", func(s, _g): return s.safe.open and s.painting)
	_pick("p_signhalf", "signhalf", "Half a sign", func(s, _g): return s.safe.open and s.painting)
	spots.vent = {
		name = "Air vent", low = true,
		verb = func(s, _g): return "Look" if not s.vent else "Crawl in" if s.small else "Look in",
		act = _vent,
		use = {screwdriver = _open_vent},
	}
	spots.window = {
		name = "Boarded-up window", verb = "Look",
		act = func(g, _a): g.say("you", _nth(_count(g, "win"), ["Boards. We are eleven floors down.", "I'd like to know what they're boarding."])),
		use = {axe = _axe_window},
	}
	spots.plant = {
		name = func(s, _g): return "Enormous plant" if s.plant.drinks.size() >= 3 else "Plant",
		low = true,
		verb = func(s, _g): return "Climb" if s.plant.drinks.size() >= 3 else "Look" if s.plant.dug else "Dig in the soil",
		act = _plant,
		use = {
			mug_water = _water_plant,
			mug_tea = _water_plant,
			cola = _line("I'm not that cruel."),
			mug_fish = _line("He says no."),
		},
	}
	spots.tank = {
		name = func(s, _g): return "Empty tank" if s.fish.out else "Gerald",
		verb = func(s, _g): return "Look" if s.fish.out else "Visit",
		act = _tank,
		use = {
			fishfood = _feed_fish,
			mug = _scoop_fish,
			mug_fish = func(g, _i): g.state.fish.out = false; g.swap("mug_fish", "mug"); g.sound("splash"),
			axe = _line("No. I'm not doing that."),
			mug_tea = _line("He does not take tea. There is a letter about it."),
		},
	}


## d: how many degrees to turn it.
static func _thermostat(g, d) -> void:
	if d == null:
		return
	var s: Dictionary = g.state
	g.break_rule(8)
	s.thermo = clampi(s.thermo + int(d), 4, 40)
	g.sound("tick")
	if s.thermo >= 38 and _once(g, "hot"):
		g.say("you", "The paper has started to curl.")
	if s.thermo <= 5 and _once(g, "cold"):
		g.say("you", "The door is ticking. Metal does that when it shrinks.")


static func _painting(g, _a) -> void:
	g.state.painting = not g.state.painting
	g.sound("hinge")
	if g.state.painting and _once(g, "paint"):
		g.say("you", "It's on a hinge. Of course it is. There's a safe.")


## n: a number to enter, or "C" to start again.
static func _safe(g, n) -> void:
	var f: Dictionary = g.state.safe
	if n == null or f.open:
		return
	if n is String and n == "C":
		f.nums = []
		return
	f.nums.append(int(n))
	g.sound("dialset")
	if f.nums.size() < 3:
		return
	if f.nums == _Codes.SAFE:
		f.open = true
		g.learn("safe_open")
		g.sound("unlock")
		g.sound("locker")
		g.say("you", "Open. A red card, half a sign and a punched card. They kept half a sign in a safe." if g.panels else "Open. A red card and half a sign. They kept half a sign in a safe.")
	else:
		f.nums = []
		g.sound("locked")
		g.say("you", "No. Three numbers. He looks like a man who would use the time.")


static func _vent(g, _a) -> void:
	var s: Dictionary = g.state
	if not s.vent:
		g.say("you", "Four screws. There's something scratched on the inside.")
	elif s.small:
		g.end("ductwork")
	else:
		g.say("you", "Too narrow for me. Scratched in the metal: \"0451. it's always 0451\".")


static func _open_vent(g, _i) -> void:
	if g.state.vent:
		_vent(g, null)
		return
	g.state.vent = true
	g.learn("seen_vent")
	g.sound("screw")
	g.say("you", "The grille comes off. Scratched in the metal: \"0451. it's always 0451\".")


static func _axe_window(g, _i) -> void:
	g.sound("axewall")
	g.effect("shake", 0.4)
	g.strike("Those boards were put up for your comfort.", "axeuse")
	if g.panels and _count(g, "boards") < 3:
		g.effect("boards", g.state.once.boards)
		g.say("you", "One board split. There's another behind it, and a line of light between them that has no business down here." if g.state.once.boards == 1 else "Grass. I can smell grass.")
		return
	g.end_in(0.8, "naturallight")


static func _plant(g, _a) -> void:
	var p: Dictionary = g.state.plant
	if p.drinks.size() >= 3:
		g.end("beanstalk")
	elif not p.dug:
		p.dug = true
		g.sound("soil")
		g.give("brasskey")
		g.say("you", "A key. And another tiny button, planted, as though it might grow.")
	else:
		g.say("you", ["Bone dry. It leans towards the kettle.", "It's perked up. It'd take another in a while.", "It has put out two leaves since I last looked. It'd take another in a while."][p.drinks.size()])


static func _water_plant(g, item) -> void:
	var s: Dictionary = g.state
	var p: Dictionary = s.plant
	if p.drinks.size() >= 3:
		_plant(g, null)
		return
	if not p.drinks.is_empty() and s.t - p.drinks[-1] < 20.0:
		g.say("you", "The soil's still wet. Give it twenty minutes.")
		return
	g.swap(item, "mug")
	p.drinks.append(s.t)
	g.sound("pour")
	g.effect("grow")
	g.say("sys", _nth(p.drinks.size(), ["(It drinks it all at once. You hear it.)", "(It creaks. It is definitely nearer the ceiling.)", "(A long crack. It has gone through the ceiling. It holds out a leaf.)"]))


static func _tank(g, _a) -> void:
	if g.state.fish.out:
		g.say("you", "A small castle. A name plate: GERALD, REGIONAL MANAGER.")
		return
	g.menu("you", "A goldfish. The plate on the tank reads GERALD, REGIONAL MANAGER. BORN 14 MARCH. DO NOT TAP. He is sitting on something iron.", [
		{t = "Tap the glass", f = _tap_glass},
		{t = "Reach in", f = _reach_in_tank},
		{t = "Salute", f = func(q): q.sound("tick"); q.say("fish", "(He seems pleased.)")},
		{t = "Leave him to it"},
	])


static func _tap_glass(g) -> void:
	g.state.fish.taps += 1
	g.break_rule(5)
	g.sound("tapglass")
	g.say("fish", _nth(g.state.fish.taps, ["...", "......", "I will remember this."]))


static func _eating(g) -> bool:
	return g.state.real - g.state.fish.fed_real < 25.0


static func _reach_in_tank(g) -> void:
	if g.state.got.has("ironkey"):
		g.say("you", "Just gravel and authority.")
		return
	g.sound("splash")
	if not _eating(g):
		g.say("you", "He bit me. I've been bitten by the Regional Manager. Perhaps if he were busy eating.")
		return
	g.give("ironkey")
	g.say("you", "Got it. He's pretending he didn't see.")


static func _feed_fish(g, _i) -> void:
	var s: Dictionary = g.state
	var f: Dictionary = s.fish
	if f.out:
		return
	var hour := floori(s.t / 60.0)
	f.fed_real = s.real
	g.sound("sprinkle")
	g.effect("feed")
	if not f.fed.has(hour):
		f.fed.append(hour)
	if f.fed.size() >= 3:
		g.end_in(1.5, "review")
		return
	g.say("you", "He's eating. He's not looking at the thing he was sitting on." if f.fed.size() == 1 else "He remembers me. He expects this to be a regular thing.")


static func _scoop_fish(g, item) -> void:
	if g.state.fish.out:
		g.say("you", "I've had enough out of there.")
		return
	if not _eating(g):
		g.say("you", "He's too quick. He'd have to be thinking about lunch.")
		return
	g.state.fish.out = true
	g.swap(item, "mug_fish")
	g.sound("splash")
	g.say("you", "He swam into the mug as if a car had come for him.")


# ================================================================ VENDING MACHINE

static func _vending() -> void:
	spots.vending = {
		name = func(s, _g): return "Vending machine (1 credit)" if s.vend.credit else "Vending machine",
		focus = true, verb = "Use", act = _vend,
		use = {
			coin = func(g, i): g.take(i); g.state.vend.credit += 1; g.sound("coin"),
			axe = _axe_vending,
		},
	}
	spots.vendtray = {
		name = func(s, _g): return _Codes.ITEMS[s.vend.slot].name if s.vend.slot else "Coin return",
		low = true,
		verb = func(s, _g): return "Take" if s.vend.slot else "Check",
		act = _vend_tray,
	}
	spots.vendkick = {name = "Vending machine (dented bit)", verb = "Kick", act = _kick}


## k: a letter A to F, then a digit 1 to 6.
static func _vend(g, k) -> void:
	var s: Dictionary = g.state
	var v: Dictionary = s.vend
	if k == null:
		return
	k = str(k)
	if k in ["A", "B", "C", "D", "E", "F"]:
		v.sel = k
		g.sound("beep", 3)
		return
	if v.sel == "":
		g.sound("beep", 1)
		return
	v.sel = v.sel[0] + k
	g.sound("beep", 6)
	var chosen: String = v.sel
	var shelf: Dictionary = _Codes.VEND.merged(_Codes.VEND_LATER) if g.panels else _Codes.VEND
	g.after(0.6, func(q): if q.state.vend.sel == chosen: q.state.vend.sel = "", "vsel")
	if chosen == "C4" and g.panels and not s.got.has("pc_signal"):
		if v.credit <= 0:
			g.say("you", "C4. The spiral behind it is empty, but something behind the spiral moved. It wants a coin.")
		elif v.slot != null:
			g.say("you", "There's something in the tray already.")
		else:
			v.credit -= 1
			v.slot = "pc_signal"
			g.sound("vend")
	elif chosen == "F6":
		g.sound("vendslide")
		g.effect("vendslide")
		g.end_in(1.2, "outofstock")
	elif not shelf.has(chosen):
		g.say("sys", "(%s is not a thing it sells.)" % chosen)
	elif s.got.has(shelf[chosen].item):
		g.say("sys", "(SOLD OUT. There was only one.)")
	elif v.slot != null:
		g.say("you", "There's something in the tray already.")
	elif v.credit <= 0:
		g.say("you", shelf[chosen].name + ". One coin.")
	else:
		v.credit -= 1
		v.slot = shelf[chosen].item
		g.save.sold = chosen
		g.sound("vend")


static func _axe_vending(g, _i) -> void:
	g.sound("glassbreak")
	g.strike("You could have used a coin.", "axeuse")
	g.end_in(0.6, "looting")


static func _vend_tray(g, _a) -> void:
	var v: Dictionary = g.state.vend
	if v.slot != null:
		var item: String = v.slot
		v.slot = null
		g.give(item)
	elif v.tray:
		v.tray = false
		g.give("coin")
		g.say("you", "Somebody's change.")
	else:
		g.say("you", "Empty.")


static func _kick(g, _a) -> void:
	var v: Dictionary = g.state.vend
	v.kicks += 1
	g.sound("kick")
	g.effect("vendrock", v.kicks)
	if v.kicks >= 5:
		g.end("likely")
	elif v.kicks == 2:
		g.after(0.5, func(q): q.give("coin"))
		g.say("you", "It paid out.")
	else:
		g.say("you", _nth(v.kicks, ["It rocked.", "", "It rocked a lot.", "It hung there for a second. I felt it decide."]))


# ================================================================ THE FLOOR

static func _floor() -> void:
	spots.rug = {name = "Rug", low = true, verb = func(s, _g): return "Put back" if s.rug else "Move", act = _rug}
	spots.hatch = {
		name = "Hatch: PLEASE OPEN", low = true, verb = "Open",
		when = func(s, _g): return s.rug,
		act = func(g, _a): g.sound("hatch"); g.end("pleaseopen"),
	}
	spots.mousehole = {
		name = "Hole in the skirting", low = true,
		verb = func(s, _g): return "Go in" if s.small else "Peer in",
		act = _mousehole,
	}
	spots.cat = {
		name = "Miso", low = true, verb = "Pick up",
		when = func(s, _g): return s.cat == "room",
		act = _pick_up_cat,
	}


static func _rug(g, _a) -> void:
	var s: Dictionary = g.state
	if s.small:
		g.say("you", "It goes on for miles.")
		return
	s.rug = not s.rug
	g.sound("cloth")
	if s.rug:
		g.break_rule(6)
		if _once(g, "rug"):
			g.say("you", "There's a hatch. There's a label on it: PLEASE OPEN.")


static func _mousehole(g, _a) -> void:
	if g.state.small:
		g.end("scalemodel")
	else:
		g.say("you", "There's a light on in there. Green. And, I think, very small wallpaper.")


static func _pick_up_cat(g, _a) -> void:
	if g.state.small:
		g.say("you", "She is the size of a bus and she has seen me.")
		return
	g.state.cat = "held"
	g.sound("purr")
	g.give("cat")
	g.say("you", "She lets me. She smells of a different room.")


# ================================================================ IN YOUR HAND, AND OUTSIDE THE ROOM

static func _global() -> void:
	spots.self = {name = "You", verb = "Use", global = true, act = _use_on_self}
	spots.flashlight = {
		name = "Torch", global = true,
		verb = func(s, _g): return "Turn off" if s.flash else "Turn on",
		act = _flashlight,
	}
	spots.quit = {name = "Quit", global = true, act = func(g, _a): g.end("donotquit")}
	spots.konami = {name = "Code", global = true, act = func(g, _a): g.end("cheater")}


static func _flashlight(g, _a) -> void:
	var s: Dictionary = g.state
	s.flash = not s.flash
	g.sound("flash")
	if s.gaze_at != "door":
		s.flash_flicks = []
		return
	s.flash_flicks = s.flash_flicks.filter(func(x): return s.real - x < 12.0)
	s.flash_flicks.append(s.real)
	if s.flash_flicks.size() >= 9:
		g.end("signal")


static func _squeak(g, _i) -> void:
	var s: Dictionary = g.state
	s.squeaks += 1
	g.sound("squeak")
	if s.squeaks >= 12:
		g.end_in(1.2, "duet")
	elif s.squeaks == 6:
		g.say("sys", "(You'd swear something breathed in, ready to join in.)")


static func _eat(g, item: String) -> void:
	var s: Dictionary = g.state
	g.take(item)
	s.eaten.append(item)
	g.sound("eat")
	if s.eaten.size() >= 3:
		g.end_in(1.5, "lunchbreak")
		return
	g.say("you", {
		crisps = "Beige.",
		chocolate = "White at the edges, like an old photograph of chocolate. Somebody has pencilled on the inside of the wrapper: C4. ASK FOR THE OTHER ONE." if g.panels else "It's gone white at the edges, like an old photograph of chocolate.",
		sandwich = "Egg. I think. I hope.",
		pizza = "I ate the whole thing. Something behind the door sighed.",
	}[item])


static func _use_on_self(g, item) -> void:
	var s: Dictionary = g.state
	if item in FOOD:
		_eat(g, item)
		return
	match item:
		"mug_tea":
			g.swap("mug_tea", "mug")
			s.teas += 1
			g.sound("sip")
			if s.teas >= 5:
				g.open_in(1.0, "fifthcup")
			else:
				g.say("you", _nth(s.teas, ["That's better.", "Second cup. Warm hands.", "Third. I can hear the monitor.", "Fourth. I can hear the paper."]))
		"mug_water":
			g.swap("mug_water", "mug")
			g.sound("sip")
			g.say("you", "Wet.")
		"mug_fish":
			g.say("fish", "We are not doing that.")
		"cola":
			g.take("cola")
			g.sound("sip")
			g.say("you", "Flat. I still feel as if I got away with something.")
		"smallcan":
			g.take("smallcan")
			s.small = true
			g.sound("shrink")
			g.effect("shrink")
			g.say("you", "It wasn't the size of the drink.")
		"coin":
			s.flips += 1
			g.sound("coinflip")
			if s.flips >= 3:
				g.end_in(1.5, "onitsedge")
			else:
				g.say_in(1.0, "you", "Heads, I open it. Tails, I don't. ...Tails." if s.flips == 1 else "Best of three. ...Heads. One more, then.")
		"duck":
			_squeak(g, item)
		"resign":
			if not g.has("pen"):
				g.say("you", "I'd need a pen.")
				return
			g.swap("resign", "resign_signed")
			g.sound("write")
			g.say("you", "Signed. \"Return by hand to the relevant door.\"")
		"resign_signed":
			g.read("resign")
		"card":
			if not g.has("pen"):
				g.read("card")
				return
			g.swap("card", "card_signed")
			g.sound("write")
			g.say("you", "I've put \"Thank you for the light under the door.\" I don't know why I've put that.")
		"signhalf":
			g.read("signhalf")
		"handbookc":
			g.read("handbook")
		"cat":
			g.sound("purr")
			g.say("sys", "(Miso allows it.)")
		"axe":
			g.sound("swing")
			g.say("you", "It has a good weight to it. That's the trouble.")
		"extinguisher":
			g.sound("foam")
			g.effect("foam", "air")
		_:
			g.say("you", _Codes.ITEMS[item].desc)


# ================================================================ LETTERS

static func _next_letter(g, id: String, wait: float) -> void:
	g.state.next_letter = {id = id, at = g.state.t + wait}


## A choice that writes back. Without a pen the letter stays where it was.
static func _reply(id: String, text: String, trust: int, then := Callable()) -> Dictionary:
	return {t = text, f = func(g):
		if not g.has("pen"):
			g.state.letter = id
			g.say("you", "I'd write back if I had a pen. There's one on the desk.")
			return
		g.state.trust += trust
		g.sound("write")
		g.after(1.0, func(q): q.sound("flap"))
		if then.is_valid():
			then.call(g)}


static func _read_letter(g) -> void:
	var s: Dictionary = g.state
	var id: String = s.letter
	var letter: Dictionary = _Texts.LETTERS[id]
	s.letter = null
	if not s.letters.has(id):
		s.letters.append(id)
	g.learn("letter_" + id)
	g.sound("paper")
	var choices: Array = []
	match id:
		"n1":
			if s.trust >= 0:
				choices.append(_reply(id, "\"Yes. Who are you?\"", 1, func(q): _next_letter(q, "n2", 12.0)))
			choices.append(_reply(id, "\"I'm not supposed to write to you.\"", 0, func(q): _next_letter(q, "n2", 25.0)))
		"n2":
			choices.append(_reply(id, "\"The same. I guard the door.\"", 1, func(q): _next_letter(q, "n3", 12.0)))
			choices.append(_reply(id, "\"I ask the questions.\"", 0, func(q): _next_letter(q, "n3", 25.0)))
		"n3":
			choices.append(_reply(id, "\"Not before breakfast.\"", 1, func(q): _next_letter(q, "n4", 12.0)))
			choices.append(_reply(id, "\"They told me the same about you.\"", 1, func(q): _next_letter(q, "n4", 12.0)))
			choices.append(_reply(id, "\"Yes.\"", -2, func(q): q.say_in(3.0, "sys", "(A chair is pushed against the other side of the door.)")))
		"n4":
			if s.knows_code:
				choices.append(_reply(id, "Write down 7258", 1, func(q): q.state.synced = true; _next_letter(q, "n5", 6.0)))
			else:
				choices.append({t = "Leave it there till you know the number", f = func(q):
					q.state.letter = "n4"
					q.say("you", "If I had a number, it would be on the keypad. Fingers leave marks.")})
			choices.append(_reply(id, "\"I can't tell you that.\"", 0))
	choices.append({t = "Fold it up and keep it" if id == "n5" else "Keep it and say nothing"})
	g.menu("other", letter.text, choices, {letter = true, art = letter.get("art", "")})


# ================================================================ TIME

static func on_start(g) -> void:
	g.say_in(1.5, "control", "Welcome to your first shift. The door is behind you. Do not open it. That is the whole job.", "intro", 6.0)
	var hello := "There is a handbook on the desk. Everything else in the room is also nothing to worry about."
	g.say_in(9.0, "control", g.state.pace.opening if g.state.pace.opening else hello, "intro", 6.0)


## True once, the first time the night gets this far.
static func _at(g, minute: int) -> bool:
	return g.state.t >= minute and _once(g, "at%d" % minute)


## Everything that happens by itself, in the order it is checked. All take (game, real seconds, game minutes).
static var _ticks: Array = [
	_tick_dark, _tick_letters, _tick_night, _tick_button, _tick_power, _tick_air, _tick_radio, _tick_phone,
	_tick_console, _tick_player, _tick_visitors, _tick_figure, _tick_covers,
]


static func on_tick(g, dt: float, minutes: float) -> void:
	for part: Callable in _ticks:
		part.call(g, dt, minutes)
		if g.state.over:
			return


static func _tick_covers(g, _dt: float, _minutes: float) -> void:
	if g.panels:
		_Panels.tick(g)
		_Machine.tick(g)
		g._Routes.tick(g)
		if g.state.ch == 5 and g.monitor_on() and g.state.mon.view == "cam" and g.panel_open("eye") and g.state.shutter and not g.save.seen.has("code_8162"):
			_Chains.channel_five(g) # it was dark there until now
		g._Pace.tick(g)
		if g._Pace.calm(g):
			g._Quiet.tick(g)


static func _tick_dark(g, dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if not g.dark():
		s.dark_for = 0.0
		return
	if _once(g, "dark"):
		g.say("you", "That's better. No. That isn't better.")
	if s.held != "torch":
		s.dark_for += dt
	if s.dark_for > 6.0 and _once(g, "stars"):
		g.learn("stars")
		g.say("you", "Someone's stuck glow stars on the ceiling. They've joined some of them up.")


static func _tick_letters(g, _dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if s.next_letter == null or s.letter or s.t < s.next_letter.at:
		return
	var id: String = s.next_letter.id
	if id == "n4" and s.trust < 3:
		g.say("sys", "(You hear pacing. No more notes. Perhaps they'd like you more if you brought something.)")
		_next_letter(g, "n4", 30.0)
		return
	s.letter = id
	s.next_letter = null
	g.sound("letter")
	g.effect("letter")
	g.attention()
	if id == "n1":
		g.say("sys", "(Something has come through the letterbox. From the inside.)")


static func _tick_night(g, _dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if _at(g, 60):
		_ring(g, "control")
	if _at(g, 120):
		g.say("sys", "(The door is knocking.)")
		g.after(1.5, _door_knocks)
		g.attention(14.0)
	if _at(g, 180):
		_ring(g, "pauline")
	if _at(g, 225):
		g.say("control", "Inspection at four. Stand up straight. Try to look as though you don't wonder." + (" And shut the desk." if g.panels else ""))
		g.attention()
	if _at(g, 240):
		_inspector(g)
	if _at(g, 300):
		s.knocked_five = true
		g.sound("knock")
		g.after(0.6, func(q): q.sound("knock"))
		g.effect("doorknocks", [2])
		g.attention(12.0)
		if s.synced:
			g.say("other", "Ready when you are.")
		else:
			g.say("sys", "(Two soft knocks. They sound like a question.)")
	if _at(g, 360):
		s.shift_over = true
		s.sitting = false
		g.sound("ding")
		g.effect("relief")
		g.attention(20.0)
		g.say("control", "Six o'clock. Your relief is in the lift. Go home.")
	if _at(g, 420) and g.panels and not s.sitting and s.idle < 15.0:
		g.say("control", "Seven. You're still here. Finish what you're doing, then. We'll leave the light on.")
	if s.t >= 420.0 and (not g.panels or s.sitting or s.hiding or s.idle >= 15.0): # nobody is sent home in the middle of something
		g.end("overtime")


static func _tick_button(g, dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if s.cd != null:
		var before := ceili(s.cd)
		s.cd -= dt
		if ceili(s.cd) != before:
			g.sound("tock", s.cd)
		if s.cd <= 0.0:
			s.cd = null
			g.end("softboiled")
			return
	if s.holding == "redbutton" and s.cover:
		s.hold_for += dt
		if s.hold_for > 3.0 and _once(g, "holdsay"):
			g.say("you", "If I let go, I think something happens.")
		if s.hold_for >= 8.0:
			g.end("deadman")
			return
	if s.panic_at != null and s.t - s.panic_at >= 45.0:
		if not g.panels:
			g.end("response")
		elif s.ring == null and s.phone.line == null and s.menu == null:
			s.panic_at += 20.0 # if nobody answers, or nobody knows the word, they ring again
			_ring(g, "response")


static func _tick_power(g, dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	s.failsafe = 0.0 if s.power.lights or s.power.maglock else s.failsafe + dt
	if s.failsafe > 3.0:
		g.open_door("failsafe")
	elif s.sitting and g.dark() and s.dark_for > 4.0:
		g.end("asleep")
	elif s.dark_for > 60.0 and not s.sitting and not s.hiding:
		g.end("eyesadjusted")


static func _tick_air(g, dt: float, minutes: float) -> void:
	var s: Dictionary = g.state
	s.stuffy = 0.0 if s.power.vent else s.stuffy + minutes
	if s.stuffy > 25.0 and _once(g, "stuffy"):
		g.say("you", "It's close in here.")
	s.hot_for = s.hot_for + minutes if s.thermo >= 38 else 0.0
	s.cold_for = s.cold_for + minutes if s.thermo <= 5 else 0.0
	if s.stuffy >= 60.0:
		g.end("stuffy")
	elif s.hot_for >= 30.0:
		g.end("freshcoat")
	elif s.cold_for >= 30.0:
		g.open_door("coldstorage")
	elif s.alarm:
		s.water = minf(1.0, s.water + dt / 60.0)
		if s.water >= 1.0:
			g.end("highwater")
	if s.kettle.boil > 0.0:
		s.kettle.boil -= dt
		if s.kettle.boil <= 0.0:
			s.kettle.boil = 0.0
			s.kettle.hot = true
			g.sound("kettleclick")


static func _tick_radio(g, dt: float, _minutes: float) -> void:
	var r: Dictionary = g.state.radio
	if r.on and _Codes.station_at(r.f).get("id") == "static":
		r.static_for += dt
		if r.static_for > 15.0 and _once(g, "st1"):
			g.say("door", "...sss... your day...?")
		if r.static_for >= 35.0:
			g.end("goodlistener")
			return
	else:
		r.static_for = 0.0
	if r.tape == null:
		return
	var before: float = r.tape_for
	r.tape_for += dt
	for cue: Array in SIDE_A if r.tape == "A" else SIDE_B:
		if before < cue[0] and r.tape_for >= cue[0]:
			g.say("tape", cue[1], 5.5)
			if cue[1].contains("marzipan"):
				g.learn("marzipan")
	if r.tape == "B" and r.tape_for > 14.0:
		g.end("sideb")
	elif r.tape == "A" and r.tape_for > 24.0:
		r.tape = null
		g.sound("click")


static func _tick_phone(g, dt: float, _minutes: float) -> void:
	var p: Dictionary = g.state.phone
	if p.hold <= 0.0:
		return
	var before: float = p.hold
	p.hold += dt
	if before < 10.0 and p.hold >= 10.0:
		g.say("operator", "You are second in the queue.")
	if before < 20.0 and p.hold >= 20.0:
		g.say("operator", "You are second in the queue. Your call is important to us.")
	if p.hold >= 30.0:
		g.end("hold")


static func _tick_console(g, dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if s.ch == 4 and g.monitor_on() and s.mon.view == "cam":
		s.ch_for += dt
		if s.ch_for > 10.0 and _once(g, "ch4"):
			g.say("you", "The guard on channel four is closer than before.")
		if s.ch_for >= 25.0:
			g.end("channelfour")
			return
	if s.shutter:
		s.eye_for += dt
		if s.eye_for >= 12.0 and _once(g, "eye"):
			g.say("you", "It hasn't blinked. I have, twice.")
		if s.eye_for >= 40.0:
			g.end("blinkfirst")


## Hiding, looking, and standing still.
static func _tick_player(g, dt: float, minutes: float) -> void:
	var s: Dictionary = g.state
	if s.hiding:
		s.hide_for += minutes
		if s.hide_for > 60.0 and _once(g, "hs1"):
			g.say("control", "...ninety-nine, a hundred.")
		if s.hide_for >= 180.0:
			g.end("hideseek")
			return
	if s.peeping:
		s.peeping += dt
		if s.peeping > 7.0 and _once(g, "peepsay"):
			g.say("you", "It hasn't blinked. I haven't blinked.")
		if s.peeping >= 14.0:
			g.end("staring")
			return
	if s.menu != null or s.reading != null or s.sitting or s.hiding or s.peeping:
		s.idle = 0.0
		s.gaze = 0.0
	else:
		s.idle += dt
		s.gaze = s.gaze + dt if s.gaze_at == "door" and s.idle > 1.0 else 0.0
		if s.gaze >= 40.0:
			g.end("watchedpot")
			return
		if s.idle >= 120.0:
			g.end("statue")
			return
	if not s.clock_battery and s.sitting:
		s.frozen += dt
		if s.frozen > 12.0 and _once(g, "frozen"):
			g.say("you", "It's %s. It was %s a while ago." % [g.clock(), g.clock()])
		if s.frozen >= 30.0:
			g.end("longestshift")


static func _tick_visitors(g, _dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if s.cat == "coming" and s.t >= s.cat_at:
		s.cat = "room"
		g.sound("meow")
		g.effect("cat")
		g.say("sys", "(The cat flap swings. A cat comes in as though it lives here, which it might.)")
		g.attention()
	if s.pizza_at != null and s.t >= s.pizza_at and _once(g, "pizza"):
		g.sound("ding")
		g.effect("pizza")
		g.say("sys", "(The lift arrives with nobody in it. There's a pizza on the floor.)")
		g.attention()
	if s.blind_at != null and s.t - s.blind_at >= 40.0:
		g.end("camerashy")


## Somebody by the door who is only on the monitor. They move while you look at something else.
static func _tick_figure(g, dt: float, _minutes: float) -> void:
	var s: Dictionary = g.state
	if s.sitting or s.hiding or s.visitor != null:
		return
	if s.figure == 0:
		# Nobody comes for a guard who has never touched the monitor.
		if g.monitor_on() and s.mon.view == "cam" and s.monitor_touched and s.t >= s.figure_at:
			_set_figure(g, 1)
			if _once(g, "figure_done"):
				g.say("sys", "(On the monitor, there is somebody standing by the door.)")
				g.attention()
	elif not g.monitor_on():
		s.off_for += dt
		if s.off_for >= 30.0:
			_set_figure(g, 0)
			g.end("offscreen")
	elif s.mon.view == "prog":
		return # nobody can see them come: they wait until somebody can
	elif s.gaze_at == "monitor":
		s.figure_watch += dt
		if s.figure_watch >= FIGURE_BACK:
			s.figure_watch = 0.0
			if s.figure > 1:
				_set_figure(g, s.figure - 1)
	else:
		s.figure_away += dt
		if s.figure_away >= FIGURE_STEP:
			_set_figure(g, s.figure + 1)
			if s.figure >= 5:
				g.end("behindme")


static func _set_figure(g, n: int) -> void:
	g.state.figure = n
	g.state.figure_away = 0.0
	g.state.figure_watch = 0.0
	g.effect("figure", n)


## Whoever is on the monitor needs the monitor. A quick off and on again shakes them loose for a while.
static func _monitor_changed(g) -> void:
	var s: Dictionary = g.state
	if not g.monitor_on():
		return
	s.off_for = 0.0
	if s.figure > 0:
		s.figure_at = s.t + 40.0
		_set_figure(g, 0)


static func _inspector(g) -> void:
	var s: Dictionary = g.state
	g.sound("ding")
	s.visitor = "inspector"
	g.effect("visitor", true)
	g.attention(30.0)
	if s.small:
		g.end_in(3.0, "underfoot")
		return
	if s.hiding:
		g.say("inspector", "Nobody here. Very tidy. I'll put \"exemplary\".")
		g.after(6.0, _inspector_leaves)
		return
	s.sitting = false
	if s.peeping:
		s.peeping = 0.0
		g.peep.emit(false)
	g.after(2.5, _inspector_asks)


static func _inspector_asks(g) -> void:
	if g.state.menu != null or g.state.reading != null:
		g.after(1.5, _inspector_asks)
		return
	g.menu("inspector", "Inspection. Anything to report, guard?", [
		{t = "\"No, sir.\"", f = _nothing_to_report},
		{t = "\"It knocks.\"", f = func(q):
			q.say("inspector", "Pipes. It has always been pipes. We had them removed in 1974.")
			q.after(5.0, _inspector_leaves)},
		{t = "\"See for yourself.\"", f = func(q):
			q.say("inspector", "...I suppose nobody would know.")
			q.open_in(3.0, "delegation")},
	])


static func _nothing_to_report(g) -> void:
	var s: Dictionary = g.state
	var mess := "Then why is the rug over there?" if s.rug else "Then why is the Founder facing the wall?" if s.painting else "Then why are you holding an axe?" if s.got.has("axe") else "Then why is the desk open?" if _Panels.any_open(g) else ""
	if mess != "":
		if mess.contains("desk"):
			g.learn("desk_inspection")
		g.say("inspector", mess)
		g.after(2.0, func(q): q.strike("You were untidy during an inspection.", "untidy"))
	else:
		g.say("inspector", "Good. That is the correct number of things.")
	g.after(5.0, _inspector_leaves)


static func _inspector_leaves(g) -> void:
	g.state.visitor = null
	g.sound("ding")
	g.effect("visitor", false)
