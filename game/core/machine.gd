class_name Machine
extends "res://core/spots.gd"
## The big monitor is more than a camera screen. A slot under it takes program cards; three knobs and a SEND button do whatever the program says they do.
##
## state.mon: card = what is in the slot, prog = what runs, view = "cam" or "prog", k = the three knobs (0-9), msg = the last answer on the bottom line,
##   sharp = the picture is true, last = last night is on the screen, lock = stations answered, rot = the twelve relays, heat = share of the heating,
##   page = page of the file, amend = the year somebody asked to change, red / armed = the interlock
## A card has to be found every night. Its number does not: once a program has run, LOAD <number> at the terminal starts it without the card.

const _Codes := preload("res://core/codes.gd")
const _Panels := preload("res://core/panels.gd")

const PROGRAMS := {
	cal = {card = "pc_cal", no = "44", name = "TEST PICTURE", knobs = ["HOLD", "HEIGHT", "TILT"], sends = "SHOW LAMPS"},
	power = {card = "pc_power", no = "17", name = "LOAD", knobs = ["-", "HEATING", "-"], sends = "SHARE OUT"},
	"signal" = {card = "pc_signal", no = "73", name = "WAVE", knobs = ["WAVES", "HEIGHT", "SHIFT"], sends = "ANSWER"},
	archive = {card = "pc_archive", no = "61", name = "FILE", knobs = ["PAGE", "-", "-"], sends = "AMEND"},
	net = {card = "pc_net", no = "29", name = "PLAN OF LINES", knobs = ["ACROSS", "DOWN", "-"], sends = "TURN RELAY"},
	over = {card = "pc_over", no = "05", name = "INTERLOCK", knobs = ["-", "-", "-"], sends = "RELEASE"},
}
const CARDS := {pc_cal = "cal", pc_power = "power", pc_signal = "signal", pc_archive = "archive", pc_net = "net", pc_over = "over"}
const LIMIT := {cal = [10, 10, 10], power = [1, 10, 1], "signal" = [10, 10, 10], archive = [4, 1, 1], net = [4, 3, 1], over = [1, 1, 1]}

const PICTURE := [2, 7, 4] ## where the test picture stands still
const YESTERDAY := [4, 1, 7] ## your own number
const WAVES := {"static": [3, 8, 5], "numbers": [6, 2, 0], "weather": [2, 6, 3], "talk": [7, 4, 1]} ## station -> waves, height, shift

## What the circuits draw. The desk gets SUPPLY; the unmarked breaker wants more than anything else in the room.
const LOADS := {lights = 1, maglock = 4, lift = 3, vent = 1, console = 2}
const SUPPLY := 11
const UNMARKED := 7

## Relays, three rows of four. Sides: 1 up, 2 right, 4 down, 8 left. The desk is on the left of the middle row; on the right are Records, the door and the lift.
const SHAPES := {I = 5, L = 3, T = 7}
const BOARD := ["LLIL", "ILLL", "LLLL"]
const TURNS := [[1, 3, 3, 3], [0, 2, 2, 2], [2, 2, 3, 1]]
const ENDS := ["records", "door", "lift"]


static func fresh() -> Dictionary:
	return {card = "", prog = "", view = "cam", k = [0, 0, 0], msg = "", sharp = false, last = false, lock = {}, rot = TURNS.duplicate(true), heat = 0, page = 0, amend = 0, red = false, armed = false, sent = 0}


static func spots() -> Dictionary:
	var out := {
		mu_slot = {
			name = func(s, _g): return "Card slot" if s.mon.card == "" else "Card slot (%s)" % _Codes.ITEMS[s.mon.card].name, focus = true,
			verb = func(s, _g): return "Look" if s.mon.card == "" else "Take the card out",
			act = _slot, use = {},
		},
		mu_send = {name = func(s, _g): return "SEND" if s.mon.prog == "" else "SEND: %s" % PROGRAMS[s.mon.prog].sends.to_lower(), focus = true, verb = "Press", act = _send},
	}
	for i in 3:
		out["mu_" + "abc"[i]] = {
			name = func(s, _g): return "Knob %s" % "ABC"[i] if s.mon.prog == "" or PROGRAMS[s.mon.prog].knobs[i] == "-" else "%s, %d" % [PROGRAMS[s.mon.prog].knobs[i].capitalize(), shown(s.mon, i)],
			focus = true, verb = "Turn", act = func(g, by): _knob(g, i, by),
		}
	for item: String in CARDS:
		out.mu_slot.use[item] = _insert
	out.mu_slot.use.redcard = _red
	out.mu_slot.use.keycard = _line("It reads my card, thinks, and pushes it back out. NOT A PROGRAM.")
	out.p_pc_cal = {name = "Something taped under the desk", verb = "Peel off", low = true, when = func(s, _g): return not s.got.has("pc_cal"), act = func(g, _a): g.give("pc_cal"); g.say("you", "A punched card. TEST, it says. Taped where only somebody's knees would find it.")}
	out.p_pc_power = {name = "Card in a clip", verb = "Take", when = func(s, _g): return s.fuse_open and not s.got.has("pc_power"), act = func(g, _a): g.give("pc_power")}
	out.p_pc_archive = {name = "Punched card", verb = "Take", when = func(s, _g): return s.safe.open and s.painting and not s.got.has("pc_archive"), act = func(g, _a): g.give("pc_archive")}
	out.p_pc_net = {name = "Punched card", verb = "Take", low = true, when = func(s, _g): return s.vent and not s.got.has("pc_net"), act = func(g, _a): g.give("pc_net")}
	for id: String in out:
		out[id].panels = true
	return out


# ---------------------------------------------------------------- the slot, the knobs, the button

static func _slot(g, _a) -> void:
	var m: Dictionary = g.state.mon
	if m.card == "":
		g.say("you", "A slot, as wide as a bank card. The lamp beside it is waiting for something.")
		return
	var card: String = m.card
	m.card = ""
	_run(g, "")
	g.sound("cover_pop")
	g.give(card, true)


static func _insert(g, item) -> void:
	if _no_power(g):
		return
	var m: Dictionary = g.state.mon
	var was: String = m.card
	g.take(item)
	m.card = item
	g.sound("cover_catch")
	if was != "":
		g.give(was, true)
	_run(g, CARDS[item])


static func _run(g, prog: String) -> void:
	var m: Dictionary = g.state.mon
	m.prog = prog
	m.view = "cam" if prog == "" else "prog"
	m.k = [5, 5, 5] if prog in ["cal", "signal"] else [0, 0, 0]
	m.msg = ""
	m.last = false
	m.page = 0
	if prog == "":
		return
	g.state.monitor_touched = true
	g.sound("chirp")
	g.effect("program", prog)
	g.learn("prog_" + prog)
	if not g.state.screen:
		g.say("you", "The lamp has gone green. It would help to have the monitor on.")


## For the terminal: LOAD <number>.
static func load_number(g, no: String) -> Array:
	if no == "" or no == "0":
		_run(g, "")
		return ["BIG TUBE: CAMERA.", "LOAD <NUMBER> STARTS A PROGRAM."]
	for id: String in PROGRAMS:
		if PROGRAMS[id].no == no.lpad(2, "0"):
			if not g.save.seen.has("prog_" + id):
				return ["PROGRAM %s HAS NEVER RUN ON THIS DESK." % PROGRAMS[id].no, "IT WANTS TO SEE ITS CARD ONCE."]
			_run(g, id)
			return ["BIG TUBE: %s %s." % [PROGRAMS[id].no, PROGRAMS[id].name]]
	return ["NO PROGRAM %s." % no.left(4)]


## What a knob says: pages, columns and rows are counted from one.
static func shown(m: Dictionary, i: int) -> int:
	return int(m.k[i]) + (1 if m.prog in ["archive", "net"] else 0)


static func _knob(g, i: int, by) -> void:
	var m: Dictionary = g.state.mon
	g.sound("knob")
	if m.prog == "":
		return
	m.view = "prog"
	var top: int = LIMIT[m.prog][i]
	m.k[i] = posmod(m.k[i] + (int(by) if by != null else 1), top)
	m.msg = ""
	if m.prog == "cal":
		_picture(g)
	elif m.prog == "archive":
		m.page = m.k[0]


static func _send(g, _a) -> void:
	var m: Dictionary = g.state.mon
	g.sound("bigbutton")
	if _no_power(g):
		return
	if m.prog == "":
		if _once(g, "send"):
			g.say("you", "SEND. Send what? There's nothing in the slot beside it.")
		return
	m.view = "prog"
	m.sent += 1
	match m.prog:
		"cal": m.msg = "THE LAMPS ARE ON THE TUBE." if m.sharp else "PICTURE NOT TRUE."
		"power": _share(g)
		"signal": _answer(g)
		"archive": _amend(g)
		"net": _turn(g)
		"over": _release(g)


# ---------------------------------------------------------------- 44, the test picture

static func off_by(m: Dictionary) -> int:
	var sum := 0
	for i in 3:
		var d := absi(int(m.k[i]) - PICTURE[i])
		sum += mini(d, 10 - d)
	return sum


static func _picture(g) -> void:
	var m: Dictionary = g.state.mon
	m.last = m.k == YESTERDAY
	if m.last:
		g.sound("squelch")
		g.learn("yesterday")
		m.msg = "RECORDED LAST NIGHT"
		var last: Array = g.save.last
		var tip: String = g._Journal.pointer(g)
		if _once(g, "yesterday"):
			g.say("sys", "(It isn't tonight. It's this room, last night, and me in it. The tape slows down where I walked past something.)" if not last.is_empty() else "(It isn't tonight. It's this room with nobody in it, waiting for me.)")
			if tip != "":
				g.say_in(6.0, "you", tip)
		return
	if m.sharp or off_by(m) > 0:
		return
	m.sharp = true
	m.msg = "PICTURE TRUE."
	g.sound("chirp")
	g.learn("cal_true")
	g.say("you", "It's stopped swimming. For the first time I can see what the cameras see. And the forty-nine lamps have turned up in the middle of it.")


# ---------------------------------------------------------------- 17, who gets how much

static func used(s: Dictionary) -> int:
	var sum := 0
	for c: String in LOADS:
		if s.power[c]:
			sum += LOADS[c]
	return sum


static func spare(s: Dictionary) -> int:
	return SUPPLY - used(s)


static func _share(g) -> void:
	var s: Dictionary = g.state
	var m: Dictionary = s.mon
	var want: int = m.k[1]
	if want > spare(s):
		m.heat = 0
		m.msg = "ONLY %d LEFT TO SHARE." % spare(s)
		g.sound("wrong")
		g.learn("load_short")
		return
	m.heat = want
	m.msg = "HEATING HAS %d." % want
	g.sound("clunk")
	if want >= 3 and _once(g, "heat"):
		g.learn("heating")
		g.say("sys", "(Behind the paper, pipes that have been cold for years begin to tick.)")


# ---------------------------------------------------------------- 73, answering a wave

static func station(g) -> String:
	var r: Dictionary = g.state.radio
	return str(_Codes.station_at(r.f).get("id", "")) if r.on else ""


static func _answer(g) -> void:
	var m: Dictionary = g.state.mon
	var id := station(g)
	if id == "":
		m.msg = "NOTHING COMING IN. TUNE A SET."
		return
	if id == "music":
		m.msg = "IT IS ONLY MUSIC."
		return
	if m.k != WAVES[id]:
		m.msg = "NOT THE SAME WAVE."
		g.sound("wrong")
		return
	m.msg = "THEY HEAR YOU."
	m.lock[id] = true
	g.sound("dialset")
	g.learn("wave_" + id)
	if not _once(g, "wave_" + id):
		return
	match id:
		"static": g.say("door", "...oh. You can hear me. Stay on. Nobody stays on.")
		"numbers": g.say("radio", "Six. Two. Zero... Is that somebody? Say you have an appointment. Then use the number.")
		"weather": g.say("radio", "...and to the listener in the chamber: drizzle, clearing by four. Do pass it on. They never hear it in there.")
		"talk": g.say("radio", "Caller, you're on the air. A door, you say? We'll believe it when we read it in the paper.")


# ---------------------------------------------------------------- 61, the files, one for each year on the counter

const FILES := {
	1900: [["NO ROOM. NO SHAFT. NO LIFT.", "", "TO AMEND: THERE MUST BE", "NO LIFT YET."]],
	1960: [["DOOR DELIVERED BY FOUR MEN.", "COLLECTED FROM: HERE.", "DOCKET NOT SIGNED.", "", "TO AMEND: BRING SOMETHING", "TO SIGN WITH."]],
	1961: [["DESK 11 FITTED. RIBBON", "BOUGHT. CODE SET TO THE YEAR.", "NEVER CUT: THE DESK AND THE", "DOOR DISAGREED ON THE DATE."], ["GUARD 0413, FIRST.", "ALDOUS PELL. KEPT A NINE.", "LEFT 1964, BY THE DOOR."]],
	1964: [["RESTRICTED.", "ENTER ON THE KEYPAD WHAT THE", "FOUR OF THEM KEPT.", "FIRST GUARD FIRST."]],
	1971: [["NOTHING, IN GOOD HANDWRITING."], ["GUARD 0414, SECOND.", "ROSE TILLEY. KEPT A THREE.", "LEFT BY THE DOOR."]],
	1974: [["PIPES TAKEN OUT.", "KNOCKING CONTINUES."], ["GUARD 0415, THIRD.", "DENNIS OKORO. KEPT A SIX.", "LEFT BY CHAIR, THEN DOOR."]],
	1978: [["COVERS FITTED TO DESK 11.", "THE GUARD SAYS HIS DRAWING", "LOOKED FINE ON THE TUBE.", "THE TUBE WAS TRUE THEN."]],
	1983: [["DNO WRITTEN. NOBODY ON THE", "STAFF WROTE IT.", "THERE IS A MAT IN IT, AS", "THERE IS HERE."]],
	1985: [["NINE FLASHES AT THE DOOR.", "ANSWERED. THE GUARD DID NOT", "COUNT THE ANSWER.", "HE SHOULD HAVE GIVEN IT BACK."], ["GUARD 0416, FOURTH.", "INES HALLORAN. KEPT A ONE.", "LEFT: SEE DOOR."]],
	1987: [["GUARD 0417.", "NOTHING YET. SEE MIRROR."]],
	1999: [["A GREAT MANY PEOPLE ARE", "HOLDING THEIR BREATH."]],
	2000: [["EVERYTHING AT NOUGHT.", "TWO CLOCKS IN THE ROOM AND", "THEY DISAGREE.", "", "TO AMEND: STOP ONE."]],
	2099: [["EXHIBIT 1: NIGHT GUARD.", "", "TO AMEND: EXHIBIT TO SIT", "DOWN AND KEEP STILL."]],
}
const OPENED_1964 := [["OPENED ONCE. FROM THE OTHER", "SIDE, BY SOMEBODY LOOKING FOR", "THE CANTEEN. SHE WAS SHOWN", "THE WAY AND WENT BACK IN."], ["SINCE THEN THE THREE KEYS ARE", "LOCKED. THE CARD FOR IT IS IN", "STORES. ASK FOR FORM O-7."]]
const NOW := [["SOMEBODY IS READING THIS.", "", "TO AMEND: GIVE THE TIME", "WHERE THEY ARE. THE KEYPAD", "WILL DO."]]
const GUARDS := {1961: "file_0413", 1971: "file_0414", 1974: "file_0415", 1985: "file_0416"}


static func file(g) -> Array:
	var y: int = g.state.year
	if y == int(g.now.call().year):
		return NOW
	if y == 1964 and g.save.seen.has("file_1964"):
		return OPENED_1964
	return FILES.get(y, [["NOTHING FILED."]])


static func shown_page(g) -> Array:
	var pages := file(g)
	return pages[mini(int(g.state.mon.page), pages.size() - 1)]


## The files are on the screen: remember what somebody can be said to have read.
static func reading(g) -> void:
	var s: Dictionary = g.state
	if s.mon.prog != "archive" or s.mon.view != "prog" or not g.monitor_on():
		return
	var page: int = mini(int(s.mon.page), file(g).size() - 1)
	if GUARDS.has(s.year) and page == 1:
		g.learn(GUARDS[s.year])
	elif s.year in [1983, 1985, 1978, 1961]:
		g.learn("file_%d" % s.year)


static func tick(g) -> void:
	reading(g)
	var s: Dictionary = g.state
	if s.mon.heat > 0 and s.mon.heat > spare(s):
		s.mon.heat = 0
		g.sound("clunk")
		g.say("sys", "(The pipes stop ticking. Something else in the room has taken their current.)")


static func amendable(g, y: int) -> bool:
	return y in [1900, 1960, 2000, 2099] or y == int(g.now.call().year)


static func _amend(g) -> void:
	var s: Dictionary = g.state
	var m: Dictionary = s.mon
	if not amendable(g, s.year):
		m.msg = "NOT YOURS TO AMEND."
		g.sound("wrong")
		return
	var why := missing(g, s.year)
	m.amend = s.year
	g.sound("stampdown")
	m.msg = why if why != "" else "AMENDED."


## What still stands in the way of changing this year, in the words of the screen. "" if nothing does.
static func missing(g, y: int) -> String:
	var s: Dictionary = g.state
	match y:
		1900: return "THERE IS STILL A LIFT." if s.power.lift else ""
		1960: return "NOTHING TO SIGN WITH." if not g.has("pen") else ""
		2000: return "BOTH CLOCKS RUNNING." if s.clock_battery else ""
		2099: return "EXHIBIT IS NOT SITTING." if not s.sitting else ""
	return "TIME THERE NOT GIVEN." if not s.tags.has("realtime") else ""


## The keypad, while a file is waiting for it. True if the file took the number.
static func keypad(g, code: String, now: String) -> bool:
	var s: Dictionary = g.state
	if s.mon.prog != "archive" or s.mon.view != "prog":
		return false
	if s.year == 1964 and code == "9361" and not g.save.seen.has("file_1964"):
		g.learn("file_1964")
		g.sound("unlock")
		s.mon.page = 0
		s.mon.k[0] = 0
		g.say("you", "It took them. Nine, three, six, one. The file on 1964 has two pages after all.")
		return true
	if s.year == int(g.now.call().year) and code == now:
		s.tags.realtime = true
		s.mon.msg = "THANK YOU. HELLO."
		return true
	return false


# ---------------------------------------------------------------- 29, the plan of the lines

static func _turned(shape: String, by: int) -> int:
	var m: int = SHAPES[shape]
	for i in posmod(by, 4):
		m = ((m << 1) & 15) | (m >> 3)
	return m


static func relay(m: Dictionary, row: int, col: int) -> int:
	return _turned(BOARD[row][col], m.rot[row][col])


const WAYS := [[1, -1, 0, 4], [2, 0, 1, 8], [4, 1, 0, 1], [8, 0, -1, 2]] ## side, down, across, the side it arrives at


## The relays the desk's line gets to, and the ends it reaches: {seen: {[row, col]}, ends: [names]}
static func trace(m: Dictionary) -> Dictionary:
	var seen := {}
	var ends := []
	if relay(m, 1, 0) & 8:
		var open := [[1, 0]]
		seen[[1, 0]] = true
		while not open.is_empty():
			var at: Array = open.pop_back()
			for w: Array in WAYS:
				if not relay(m, at[0], at[1]) & w[0]:
					continue
				var r: int = at[0] + w[1]
				var c: int = at[1] + w[2]
				if c == 4:
					ends.append(ENDS[r])
				elif r >= 0 and r < 3 and c >= 0 and relay(m, r, c) & w[3] and not seen.has([r, c]):
					seen[[r, c]] = true
					open.append([r, c])
	return {seen = seen, ends = ends}


static func linked(g, to: String) -> bool:
	return g.state.power.console and to in trace(g.state.mon).ends


static func _turn(g) -> void:
	var m: Dictionary = g.state.mon
	m.rot[m.k[1]][m.k[0]] = (m.rot[m.k[1]][m.k[0]] + 1) % 4
	g.sound("relay")
	_joined(g)


static func _joined(g) -> void:
	var m: Dictionary = g.state.mon
	for to: String in trace(m).ends:
		m.msg = {records = "THROUGH TO RECORDS.", door = "THROUGH TO THE DOOR.", lift = "THROUGH TO THE LIFT."}[to]
		if not _once(g, "line_" + to):
			continue
		g.sound("dialset")
		g.learn("line_" + to)
		g.save.routes[to] = m.rot.duplicate(true)
		match to:
			"records": g.say("sys", "(The terminal clears its throat. It can write to Records now, and not only read.)")
			"door": g.say("sys", "(Something behind the door hums the same note as the desk.)")
			"lift": g.say("sys", "(Over the lift, for a moment, a floor lights up that isn't on the panel.)")


## For the terminal: ROUTE <where> puts back a line you have laid before.
static func route(g, to: String) -> Array:
	if not g.save.routes.has(to):
		return ["ROUTE WHERE? I ONLY KNOW LINES", "YOU HAVE LAID YOURSELF."] if g.save.routes.is_empty() else ["LINES YOU HAVE LAID: %s." % ", ".join(g.save.routes.keys()).to_upper()]
	g.state.mon.rot = g.save.routes[to].map(func(row): return row.map(func(x): return int(x)))
	_joined(g)
	return ["LINE TO %s: UP." % to.to_upper()]


## The fewest turns that join the desk to an end: a list of [row, col, turns]. For the tests and for tests/routes.gd.
static func solve(m: Dictionary, to: String) -> Array:
	var best := {cost = 99, way = []}
	_seek(m, ENDS.find(to), 1, 0, 8, {}, [], 0, best)
	return best.way


static func _seek(m: Dictionary, target: int, r: int, c: int, came: int, used_: Dictionary, way: Array, cost: int, best: Dictionary) -> void:
	for turns in 4:
		if cost + turns >= best.cost:
			return
		var sides := _turned(BOARD[r][c], m.rot[r][c] + turns)
		if not sides & came:
			continue
		for w: Array in WAYS:
			if w[0] == came or not sides & w[0]:
				continue
			var a: int = r + w[1]
			var b: int = c + w[2]
			var further := way + [[r, c, turns]]
			if b == 4:
				if a == target:
					best.cost = cost + turns
					best.way = further
			elif a >= 0 and a < 3 and b >= 0 and not used_.has([a, b]):
				var been := used_.duplicate()
				been[[r, c]] = true
				_seek(m, target, a, b, w[3], been, further, cost + turns, best)


# ---------------------------------------------------------------- 05, the interlock on the three keys

static func locks(g) -> Array:
	var s: Dictionary = g.state
	return [["MANAGEMENT CARD READ", s.mon.red], ["LINE SELECTOR ON WORKS", s.line == "WORKS"], ["LIFT MOTOR AT REST", not s.power.lift]]


static func _red(g, _i) -> void:
	var m: Dictionary = g.state.mon
	if m.prog != "over":
		g.sound("wrong")
		g.say("you", "It hums at the red card with great respect, and gives it back. It isn't a program.")
		return
	m.red = true
	m.msg = "GOOD EVENING, SIR."
	g.sound("cover_catch")


static func _release(g) -> void:
	var m: Dictionary = g.state.mon
	if not locks(g).all(func(x): return x[1]):
		m.msg = "%d OF 3." % locks(g).filter(func(x): return x[1]).size()
		g.sound("wrong")
		return
	m.armed = true
	m.msg = "KEYS ARE LIVE."
	g.sound("unlock")
	g.learn("keys_live")
	_Panels.release(g, "keys", "control")
	if _once(g, "live"):
		g.say("control", "Desk eleven, your keys are live. Why are your keys live?")
