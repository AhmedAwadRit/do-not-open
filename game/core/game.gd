class_name GameRules
extends RefCounted
## The whole game with no graphics. The view reads `state`, calls act()/hold()/choose() and so on, and listens to the signals.
##
## Anything stored for later (timers, menu choices) is a Callable that is handed the game when it runs.
## It must not capture the game, or a dropped game would keep itself alive.

# Some of these are only ever emitted by world.gd.
@warning_ignore_start("unused_signal")
signal said(who: String, text: String, dur: float) ## dur 0 = the view decides
signal sfx(name: String, arg)
signal toast(text: String)
signal fx(name: String, arg)
signal ended(id: String, is_new: bool, ending: Dictionary)
signal menu_opened(menu: Dictionary) ## {who, text, choices: [{t}], letter?: bool, art?: String}
signal menu_closed()
signal read_opened(id: String, doc: Dictionary)
signal read_closed(id: String)
signal struck(n: int)
signal ringing(on: bool)
signal term(line: String, out: PackedStringArray)
signal peep(on: bool)
signal hide(on: bool)
signal unfocus()
signal reset_done()
signal save_changed(save: Dictionary)
signal panel(id: String, to: float, how: String) ## a cover on the desk moves: 0 shut, Panels.AJAR, 1 open
signal noted(title: String) ## something new stands in the journal under this heading
signal learned(id: String, entry: Dictionary) ## {group, text} for the journal, empty if it is not worth a line
signal quiet(id: String, item: Dictionary) ## one of the small wrong things in Quiet.LIST is due
@warning_ignore_restore("unused_signal")

# Preloaded by path so that this runs before the editor has ever indexed the class names.
const _Codes := preload("res://core/codes.gd")
const _Texts := preload("res://core/texts.gd")
const _Endings := preload("res://core/endings.gd")
const _World := preload("res://core/world.gd")
const _Panels := preload("res://core/panels.gd")
const _Chains := preload("res://core/chains.gd")
const _Documents := preload("res://core/documents.gd")
const _Journal := preload("res://core/journal.gd")
const _Routes := preload("res://core/routes.gd")
const _Machine := preload("res://core/machine.gd")
const _Quiet := preload("res://core/quiet.gd")
const _Pace := preload("res://core/pace.gd")

## The desk with covers, and everything that came with it: the finds, the journal, the small wrong things.
## Rules.new({}, false) is the plain desk; the tests still play every ending on both.
const PANELS := true

const MIN_PER_SEC := 0.5 ## game minutes per real second: a shift is twelve real minutes
const WAIT_MIN_PER_SEC := 8.0 ## while sitting or hiding
const SHIFT_END := 360

var state: Dictionary = {}
var save: Dictionary = {}: set = _set_save
var now: Callable = _system_now ## returns {year, hour, minute}
var finale := false ## every other ending has been found, so the door is already ajar
var timers: Array = []
var panels := false ## this game has covers on its desk


func _init(saved: Dictionary = {}, with_panels := panels_wanted()) -> void:
	panels = with_panels
	save = saved
	reset()


static func panels_wanted() -> bool:
	return PANELS or (OS.is_debug_build() and OS.get_cmdline_user_args().has("--panels"))


static func fresh_state() -> Dictionary:
	return {
		t = 0.0, real = 0.0, over = null, started = false,
		inv = ["keycard"], held = null, got = {},
		strikes = 0, rules = {}, struck = {},
		small = false, sitting = false, hiding = false, peeping = 0.0, peeps = 0,
		clocked_in = false, shift_over = false, touched_door = false,
		menu = null, reading = null, slow = 0.0, idle = 0.0, gaze = 0.0, gaze_at = "",
		power = {lights = true, maglock = true, lift = true, vent = true, console = true, mystery = true},
		light_switch = false, flash = true, flash_flicks = [], screen = true,
		flicks = [], dark_for = 0.0, failsafe = 0.0, stuffy = 0.0,
		kp = "", kp_msg = "", kp_wrong = 0, lock = {code = false, key = false, pattern = false}, wheel_tugs = 0,
		pins = 3, door_hits = 0, wall_hits = 0, knocks = [], pleases = 0, bell_at = -999.0,
		sign_fixed = false, mat_up = false,
		cover = false, presses = 0, cd = null, holding = null, hold_for = 0.0, hb = [], panic_at = null,
		drawer = {1: false, 2: false, 3: 0}, terminal = {"in": false, "mode": "shell"}, ch = 1, ch_for = 0.0,
		phone = {digits = "", line = null, hold = 0.0, emergency = 0}, ring = null,
		radio = {on = false, f = 92.0, tape = null, tape_for = 0.0, static_for = 0.0, last = null},
		locker = {dial = [0, 0, 0], open = false}, hide_for = 0.0, frozen = 0.0, coat = false,
		smoke_taken = false, clock_battery = true, camera_blind = false, blind_at = null,
		axe_glass = true, alarm = false, water = 0.0, fuse_open = false,
		memo_up = false, painting = false, safe = {nums = [], open = false}, vent = false,
		plant = {drinks = [], dug = false}, kettle = {hot = false, boil = 0.0}, teas = 0, eaten = [],
		fish = {fed = [], fed_real = -999.0, taps = 0, out = false}, cat = "away", cat_at = null,
		vend = {credit = 0, sel = "", kicks = 0, tray = true, slot = null}, cushions = false, spins = 0,
		mirror = 0, rug = false, thermo = 19, hot_for = 0.0, cold_for = 0.0, flips = 0, squeaks = 0,
		letter = null, letters = [], next_letter = {id = "n1", at = 20.0}, trust = 0, synced = false, knocked_five = false,
		pizza_at = null, visitor = null, once = {}, knows_code = false, tags = {},
		# the console
		matrix = _dark_lamps(), colour = {round = 0, pos = 0, wrong = 0, playing = false}, roman = [], year = _Codes.YEAR,
		flap = false, greens = [], shutter = false, eye_for = 0.0, resets = 0,
		panels = {}, corners = [], errors = 0, line = "OUT", parcel_at = null, parcel_item = "battery", quiet = [],
		said_at = 0.0, reads = {}, pace = {hush = [], early = false, opening = ""},
		mon = _Machine.fresh(), armed = {}, refused = {},
		monitor_touched = false, figure = 0, figure_away = 0.0, figure_watch = 0.0, figure_at = 150.0, off_for = 0.0,
	}


static func _dark_lamps() -> Array:
	var out := []
	out.resize(_Codes.MATRIX_SIZE * _Codes.MATRIX_SIZE)
	out.fill(false)
	return out


static func _system_now() -> Dictionary:
	return Time.get_datetime_dict_from_system()


## A save can come from an old file or from JSON, so fill the gaps and turn the numbers back into whole ones.
func _set_save(from: Dictionary) -> void:
	var clean := {found = {}, runs = 0, hints = 3, hinted = {}, last = [], seen_intro = false, seen = {}, quiet = {}, note = -1, opening = "", sold = "", read_upto = 0,
		touched = {}, used = {}, dialled = {}, tried = {}, routes = {}, own_notes = ""}
	clean.merge(from, true)
	clean.runs = int(clean.runs)
	clean.hints = int(clean.hints)
	clean.note = int(clean.note)
	clean.read_upto = int(clean.read_upto)
	for tally: Dictionary in [clean.found, clean.hinted, clean.seen, clean.quiet, clean.touched, clean.dialled, clean.tried]:
		for id in tally:
			tally[id] = int(tally[id])
	save = clean


# ---------------------------------------------------------------- telling the view

func say(who: String, text: String, dur := 0.0) -> void:
	state.said_at = state.real
	said.emit(who, text, dur)


func sound(name: String, arg = null) -> void:
	sfx.emit(name, arg)


func effect(name: String, arg = null) -> void:
	fx.emit(name, arg)


func note(text: String) -> void:
	toast.emit(text)


# ---------------------------------------------------------------- lifecycle

func reset() -> void:
	state = fresh_state()
	timers = []
	finale = found_count() >= _Endings.TOTAL - 1 and not save.found.has("nothingleft")
	if panels:
		_Panels.on_reset(self)
		_Chains.on_reset(self)
	reset_done.emit()


func start() -> void:
	reset()
	state.started = true
	save.runs += 1
	_Quiet.plan(self)
	_Pace.plan(self)
	_World.on_start(self)
	save_changed.emit(save)


func found_count() -> int:
	return _Endings.LIST.filter(func(e): return save.found.has(e.id)).size()


## sure: do not ask Routes whether anything is still missing. For what has waited its turn, and for tests that only want the scene.
func end(id: String, sure := false) -> bool:
	if state.over:
		return false
	if not _Endings.BY_ID.has(id):
		push_error("No such ending: " + id)
		return false
	if not sure and _Routes.hold_back(self, id):
		return false
	var last: Array = save.last
	if last.size() >= 2 and last[0] == id and last[1] == id:
		id = "habit"
	save.last = ([id] + last).slice(0, 2)
	state.over = id
	state.menu = null
	state.reading = null
	timers = []
	var is_new: bool = not save.found.has(id)
	save.found[id] = save.found.get(id, 0) + 1
	if is_new:
		save.hints += 1
	save_changed.emit(save)
	ended.emit(id, is_new, _Endings.BY_ID[id])
	return true


## Every way of opening the door goes through here, because two endings are about opening it at all.
func open_door(id: String, sure := false) -> bool:
	state.touched_door = true
	if state.real < 20.0:
		return end("coat")
	if _all_but_the_first():
		return end("everyrule")
	return end(id, sure)


func hint(id: String) -> bool:
	if save.hinted.has(id) or save.found.has(id):
		return true
	if save.hints < 1:
		return false
	save.hints -= 1
	save.hinted[id] = 1
	save_changed.emit(save)
	return true


# ---------------------------------------------------------------- time

## f is called with the game as its only argument.
func after(sec: float, f: Callable, tag := "") -> void:
	timers.append({at = sec, fn = f, tag = tag})


func end_in(sec: float, id: String, tag := "") -> void:
	after(sec, func(g): g.end(id), tag)


func open_in(sec: float, id: String, tag := "") -> void:
	after(sec, func(g): g.open_door(id), tag)


func say_in(sec: float, who: String, text: String, tag := "", dur := 0.0) -> void:
	after(sec, func(g): g.say(who, text, dur), tag)


func cancel(tag: String) -> void:
	timers = timers.filter(func(x): return x.tag != tag)


func attention(sec := 7.0) -> void:
	state.slow = maxf(state.slow, sec)


func poke() -> void:
	state.idle = 0.0


func tick(dt: float) -> void:
	while dt > 0.0:
		var step := minf(dt, 0.25)
		_step(step)
		dt -= step


func _step(dt: float) -> void:
	var s := state
	if not s.started or s.over:
		return
	s.real += dt
	s.slow = maxf(0.0, s.slow - dt)
	var ripe := false
	for x: Dictionary in timers:
		x.at -= dt
		ripe = ripe or x.at <= 0.0
	if ripe:
		var due := timers.filter(func(x): return x.at <= 0.0)
		timers = timers.filter(func(x): return x.at > 0.0)
		for x: Dictionary in due:
			x.fn.call(self)
			if s.over:
				return
	var busy: bool = s.menu != null or s.reading != null
	var waiting: bool = (s.sitting or s.hiding) and s.slow <= 0.0 and not busy
	var rate := 0.0 if busy else WAIT_MIN_PER_SEC if waiting else MIN_PER_SEC
	var minutes: float = dt * rate if s.clock_battery else 0.0
	s.t += minutes
	_World.on_tick(self, dt, minutes)


func clock() -> String:
	var m := int(state.t)
	return "%02d:%02d" % [floori(m / 60.0), m % 60]


## The bulb.
func lights_on() -> bool:
	return state.light_switch and state.power.lights


func monitor_on() -> bool:
	return state.screen and state.power.console


## No bulb, no torch, no monitor.
func dark() -> bool:
	return not lights_on() and not state.flash and not monitor_on()


# ---------------------------------------------------------------- pockets

func has(item: String) -> bool:
	return state.inv.has(item)


func give(item: String, quiet := false) -> void:
	var s := state
	s.inv.append(item)
	s.got[item] = true
	s.held = item
	if not quiet:
		sound("pickup")
		note("Picked up: " + _Codes.ITEMS[item].name)
	if has("torch_dead") and has("battery"):
		take("torch_dead")
		take("battery")
		s.inv.append("torch")
		s.got["torch"] = true
		s.held = "torch"
		say("you", "The battery fits the other lamp. The light it makes is violet, and the walls turn out to have been written on.")
		sound("click")


func take(item: String) -> bool:
	var i: int = state.inv.find(item)
	if i < 0:
		return false
	state.inv.remove_at(i)
	if state.held == item and not has(item):
		state.held = null
	return true


func swap(a: String, b: String) -> void:
	var i: int = state.inv.find(a)
	if i >= 0:
		state.inv[i] = b
	if state.held == a:
		state.held = b
	state.got[b] = true


## Take something in hand. The same thing again, or "", puts it away.
func hold(item: String) -> void:
	poke()
	if item != "" and has(item) and state.held != item:
		state.held = item
	else:
		state.held = null
	sound("tick")


# ---------------------------------------------------------------- Company matters

func strike(why: String, key := "") -> void:
	var s := state
	if s.over or s.camera_blind or (key != "" and s.struck.has(key)):
		return
	if key != "":
		s.struck[key] = true
	_Panels.mistake(self)
	s.strikes += 1
	sound("strike")
	say("control", ["", "Strike one. ", "Strike two. ", "Strike three. "][mini(3, s.strikes)] + why)
	struck.emit(s.strikes)
	if s.strikes >= 3:
		end_in(2.5, "letgo")


func break_rule(n: int) -> void:
	if state.rules.has(n):
		return
	state.rules[n] = true
	note("Rule %d broken: %s" % [n, _Texts.RULES[n - 1]])
	if _all_but_the_first():
		say_in(2.0, "control", "That is every rule except one. Please do not.")


func _all_but_the_first() -> bool:
	return range(2, 11).all(func(n): return state.rules.has(n))


# ---------------------------------------------------------------- talk and text

## choices: [{t: text, f?: Callable that takes the game}]
func menu(who: String, text: String, choices: Array, extra := {}) -> void:
	var m := {who = who, text = text, choices = choices}
	m.merge(extra)
	state.menu = m
	menu_opened.emit(m)


func choose(i: int) -> void:
	if state.menu == null or i < 0 or i >= state.menu.choices.size():
		return
	var choice: Dictionary = state.menu.choices[i]
	poke()
	state.menu = null
	menu_closed.emit()
	if choice.has("f"):
		choice.f.call(self)


func read(id: String) -> void:
	state.reading = id
	state.reads[id] = state.reads.get(id, 0) + 1
	sound("paper")
	learn("read_" + id)
	read_opened.emit(id, doc(id))


## {title, style, art, pages}. The view should ask here and not in Texts, which does not know the later papers.
func doc(id: String) -> Dictionary:
	if id == "handbook" and state.tags.get("page8", false):
		var whole: Dictionary = _Texts.DOCS.handbook.duplicate()
		whole.pages = whole.pages + _Documents.DOCS.alterations.pages
		return whole
	return _Texts.DOCS[id] if _Texts.DOCS.has(id) else _Pace.alter(self, id, _Documents.DOCS[id])


func close_read() -> void:
	if state.reading == null:
		return
	var id: String = state.reading
	state.reading = null
	sound("paper")
	read_closed.emit(id)


# ---------------------------------------------------------------- doing things

func visible(id: String) -> bool:
	if not _World.spots.has(id):
		return false
	var h: Dictionary = _World.spots[id]
	if (h.has("panels") and not panels) or not panel_open(_Panels.COVERS.get(id, "")):
		return false
	return not h.has("when") or bool(h.when.call(state, self))


## {name, verb, use}, or an empty dictionary if there is no such thing.
func prompt(id: String) -> Dictionary:
	if not _World.spots.has(id):
		return {}
	var h: Dictionary = _World.spots[id]
	var use := _use_of(h)
	var verb: String = "Use " + _Codes.ITEMS[state.held].name.to_lower() if use.is_valid() else _text_of(h.get("verb", "Look"))
	return {name = _text_of(h.name), verb = verb, use = use.is_valid()}


func _text_of(v: Variant) -> String:
	return v.call(state, self) if v is Callable else v


## What the thing in your hand does to this spot, if anything.
func _use_of(h: Dictionary) -> Callable:
	if state.held == null:
		return Callable()
	if panels and h.has("more") and h.more.has(state.held):
		return h.more[state.held]
	return h.get("use", {}).get(state.held, Callable())


func can_reach(id: String) -> bool:
	return not state.small or _World.spots[id].get("low", false)


## A click. If you are holding something the target cares about, that is what happens.
## arg is for things with parts: a key, a digit, a dial. null means the thing itself.
func act(id: String, arg = null) -> void:
	if not _World.spots.has(id):
		push_error("No such hotspot: " + id)
		return
	var s := state
	var h: Dictionary = _World.spots[id]
	if s.over or not s.started:
		return
	poke()
	if h.get("global", false):
		h.act.call(self, arg)
		return
	if s.menu != null or s.reading != null or not visible(id):
		return
	if s.sitting and id != "chair":
		s.sitting = false
	if not can_reach(id):
		say("you", "It is a very long way up.")
		return
	_Journal.touch(self, id, arg)
	if _Routes.follow(self, id):
		return
	if h.get("door", false):
		s.touched_door = true
	if s.peeping and id != "peephole":
		s.peeping = 0.0
		peep.emit(false)
	if arg == null:
		var use := _use_of(h)
		if use.is_valid():
			use.call(self, s.held)
			return
	if h.has("act"):
		h.act.call(self, arg)


## Press-and-hold targets (the red button).
func press(id: String) -> void:
	if state.over:
		return
	state.holding = id
	state.hold_for = 0.0
	poke()


func release() -> void:
	state.holding = null
	state.hold_for = 0.0


## Use the thing in your hand on yourself.
func self_use() -> void:
	if state.held == null or state.menu != null or state.reading != null or state.over or not state.started:
		return
	poke()
	_World.spots.self.act.call(self, state.held)


## What the crosshair is on: a hotspot id, "monitor" for the big screen itself, or "".
func look_at_spot(id: String) -> void:
	state.gaze_at = id


## The violet lamp has found the writing at this place.
func uv_seen(id: String) -> void:
	if not uv_shown(id):
		return
	if id == "keypad":
		state.knows_code = true
	state.tags["uv_" + id] = true
	learn("uv_" + id)


## Whether the writing in Documents.UV called id is there to be found just now. Always true for the older ones.
func uv_shown(id: String) -> bool:
	return _Documents.shown(self, id)


# ---------------------------------------------------------------- covers and discoveries

## Whether this cover is out of the way. "" and a desk without covers are always open.
func panel_open(id: String) -> bool:
	return id == "" or not panels or state.panels[id] >= 1.0


## Remember something for good. True the first time ever.
func learn(id: String) -> bool:
	if not panels or save.seen.has(id):
		return false
	save.seen[id] = save.runs
	_Journal.found_out(self, id)
	learned.emit(id, _Journal.ENTRIES.get(id, {}))
	save_changed.emit(save)
	return true


## The reports stay. Everything the guard wrote down or worked out is gone.
func clear_journal() -> void:
	for page: String in ["seen", "touched", "used", "dialled", "tried", "routes"]:
		save[page] = {}
	save.own_notes = ""
	save.read_upto = 0
	save_changed.emit(save)


## The game's window was in the background for this many seconds.
func was_away(sec: float) -> void:
	if state.started and not state.over and sec >= 20.0:
		end("lookedaway")
