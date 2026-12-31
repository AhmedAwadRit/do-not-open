class_name Chains
extends "res://core/spots.gd"
## What the covers brought with them: new things to touch, and new answers from old ones.
## Nothing here exists unless g.panels is true. No ending needs any of it; several are easier to find because of it.

const _Codes := preload("res://core/codes.gd")
const _Panels := preload("res://core/panels.gd")
const _Documents := preload("res://core/documents.gd")
const _Endings := preload("res://core/endings.gd")

const LINES := ["OUT", "WORKS", "THRU"]
const NOTES := ["Don't lift the lid.", "It's all right in here.", "Look behind the Founder."]
const BINDERS := {"KNOCKS": "binder_knocks", "COMPLAINTS": "binder_complaints", "CATS": "binder_cats", "DOOR 1961-70": "binder_61", "DOOR 1971-80": "binder_71", "DOOR 1981-": "binder_81", "DO NOT READ": "binder_dno"}

## What you hear with a mug against the door, by the hour.
const HEARD := [
	"(A kettle. A chair. Somebody turning pages at exactly your speed.)",
	"(Chalk on a board. Right to left. Down. Left to right. Down. Right to left.)",
	"(Somebody practising, under their breath. Three. One. Four. Two.)",
	"(Slippers, going away. They come back with a cup.)",
	"(Nothing. It is listening to you listen.)",
	"(Breathing, close. There is a mug against the other side.)",
]


## New spots, to be merged into World.spots.
static func spots() -> Dictionary:
	var out := {
		logger = {name = "Tape deck: LAST SHIFT", focus = true, verb = "Use", act = _logger},
		linebox = {name = func(s, _g): return "Line selector (%s)" % s.line, focus = true, verb = "Turn", act = _turn_line},
		phonecard = {name = "Card under the telephone", focus = true, verb = "Pull out", act = func(g, _a): g.read("phonecard")},
		yearslip = {name = "Slip of paper", focus = true, verb = "Read", when = func(_s, g): return g.panel_open("year"), act = func(g, _a): g.read("yearslip")},
		cards = {name = "Punch cards", verb = "Read", act = func(g, _a): g.read("cards")},
		calendar = {name = "Calendar", focus = true, verb = "Look at", act = func(g, _a): g.read("calendar")},
		binders = {name = "Binders", verb = "Read", act = _binders},
		p_parcel = {
			name = "Parcel (in the lift)", low = true, verb = "Take",
			when = func(s, _g): return s.parcel_at != null and s.t >= s.parcel_at and not s.once.has("parcel"),
			act = _parcel,
		},
	}
	for id: String in out:
		out[id].panels = true
	return out


## More uses for things that were there before: spot -> {item: func}. Kept apart so that the game without covers does not change.
static func uses() -> Dictionary:
	return {
		door = {mug = _listen},
		kettle = {handbookc = _steam_page},
		mirror = {mug_tea = _steam_mirror},
		cctv = {screwdriver = _unstop_knob},
		drawer3 = {cola = _free_drawer},
		letterbox = {card = _line("It's blank inside. That would be worse than nothing."), card_signed = _send_card},
	}


static func on_reset(g) -> void:
	g.state.tags.merge({ch5 = g.save.seen.has("channel5"), page8 = g.save.seen.has("alterations")})


# ---------------------------------------------------------------- the desk

## arg: "OUT", "WORKS" or "THRU"; nothing turns it by one.
static func _turn_line(g, a) -> void:
	var s: Dictionary = g.state
	s.line = a if a in LINES else LINES[(LINES.find(s.line) + 1) % LINES.size()]
	g.sound("selector")
	if s.line == "THRU" and _once(g, "thru"):
		g.say("you", "Through to what? There's a door in the way.")


static func _logger(g, _a) -> void:
	var last: Array = g.save.last
	g.menu("you", "A tape deck, built in. The label says LAST SHIFT. The tape in it is still warm.", [
		{t = "Play", f = _play_back},
		{t = "Record something for next time", f = _leave_note},
		{t = "Erase it", f = _erase} if not last.is_empty() else {t = "There is nothing on it to erase"},
		{t = "Leave it"},
	])


static func _play_back(g) -> void:
	g.sound("tape")
	g.attention(10.0)
	g.learn("logger_play")
	if g.save.note >= 0:
		g.learn("logger_note")
		g.say_in(1.0, "tape", "(Your voice.) " + NOTES[g.save.note], "", 5.0)
	var last: Array = g.save.last
	g.say_in(6.5 if g.save.note >= 0 else 1.0, "tape", "0417. Last shift ended: \"%s\". Reason given: none." % _Endings.BY_ID[last[0]].title if not last.is_empty() else "(A long quiet. Then someone sits down in your chair.)", "", 6.0)


static func _leave_note(g) -> void:
	var choices: Array = []
	for i in NOTES.size():
		choices.append({t = "\"%s\"" % NOTES[i], f = _keep_note.bind(i)})
	choices.append({t = "Breathe, and stop it", f = _keep_note.bind(-1)})
	g.menu("you", "It's recording. I should say something.", choices)


static func _keep_note(g, i: int) -> void:
	g.save.note = i
	g.save_changed.emit(g.save)
	g.sound("click")
	if i >= 0:
		g.say("sys", "(It keeps it.)")


static func _erase(g) -> void:
	g.save.last = []
	g.save_changed.emit(g.save)
	g.sound("rewind")
	g.say("sys", "(It takes four seconds to erase a night. As far as the desk knows, you have not been here before.)")


## A year with something to say. Returns false if it has not.
static func year(g, y: int) -> bool:
	match y:
		1961: g.say("sys", "(Four screws going into a wall, quite near the door.)")
		1964:
			g.sound("creak")
			g.say("sys", "(For a moment the room is colder on one side.)")
		1974: g.say("sys", "(Pipes, being taken out. Behind them, the knocking goes on.)")
		1977:
			g.sound("cover_all")
			_Panels.all_open(g)
			g.learn("desk_1977")
			g.say("you", "Everything on the desk is open. It looks younger.")
		1978:
			_Panels.put_back(g, "year")
			g.say("sys", "(Everything on the desk closes, one after the other, like people leaving.)")
		1983: g.say("you", "The terminal went green twice. I think it said hello.")
		_: return false
	return true


static func _unstop_knob(g, _i) -> void:
	var s: Dictionary = g.state
	if s.tags.ch5:
		g.say("you", "The stop's out already.")
		return
	s.tags.ch5 = true
	g.sound("screw")
	g.learn("channel5")
	g.say("you", "There was a screw to keep it from going past four. Now it goes to five.")


## What channel five shows depends on whether the eye can see.
static func channel_five(g) -> void:
	if not g.panel_open("eye") or not g.state.shutter:
		g.say("you", "Channel five. Black, and very close. Something is shut in front of it.")
		return
	g.learn("code_8162")
	g.say("you", "Channel five. The underside of the monitor's shelf, from below. There's a label stuck there: LINE 8162. So that's what it looks at all night.")


# ---------------------------------------------------------------- the telephone

## The new extensions. Returns false if nobody is there.
static func dial(g, number: String) -> bool:
	match number:
		"118": _works(g)
		"250": _stores(g)
		"418": _relief(g)
		_: return false
	return true


## The handset, while the line is not on OUT.
static func patched(g) -> void:
	if g.state.line == "WORKS":
		_works(g)
	else:
		_thru(g)


static func _bye(g, who: String, text: String) -> void:
	g.say(who, text)
	_hang(g)


static func _hang(g) -> void:
	g.state.phone.merge({line = null, digits = "", hold = 0.0}, true)
	g.sound("hangup")


static func _works(g) -> void:
	var s: Dictionary = g.state
	g.learn("ext_118")
	s.phone.line = "phone"
	if s.once.has("works"):
		_bye(g, "phone", "Works. One a night. It's in the agreement.")
		return
	var stuck: Array = _Panels.LIST.keys().filter(func(id): return s.panels[id] == 0.0 and s.tags.has("pn_" + id) and _Panels.LIST[id].label != "")
	if stuck.is_empty():
		_bye(g, "phone", "Works. Which cover? ...You have to have tried it first. Go and try it, then ring back.")
		return
	g.menu("phone", "Works. Covers, is it? What does it say on the one that's stuck?", stuck.slice(0, 6).map(func(id): return {t = "\"%s\"" % _Panels.LIST[id].label, f = _fix.bind(id)}) + [{t = "Hang up", f = _hang}])


static func _fix(g, id: String) -> void:
	if id == "eye":
		_bye(g, "phone", "Not that one. We don't do that one. That one does itself.")
		return
	g.state.once.works = true
	_bye(g, "phone", "There's a catch we can drop from here. Mind your fingers. ...There. Don't tell Records.")
	g.after(1.5, func(q): _Panels.release(q, id, "works", _Panels.AJAR))


static func _stores(g) -> void:
	var s: Dictionary = g.state
	s.phone.line = "phone"
	if s.parcel_at != null:
		_bye(g, "phone", "Stores. It's in the lift. Everything's always in the lift.")
		return
	var choices := [{t = "\"I only want a battery.\"", f = func(q): _bye(q, "phone", "Then you only want a form. Goodbye.")}, {t = "Hang up", f = _hang}]
	if s.got.has("resign") or g.save.seen.has("ext_250"):
		choices.push_front({t = "\"R-1.\"", f = func(q):
			q.learn("ext_250")
			q.menu("phone", "R-1. That's a resignation. It's the only form anybody has quoted this year. What shall I put it down for?", [
				{t = "\"A nine-volt battery.\"", f = func(p):
					p.state.parcel_at = p.state.t + 10.0
					_bye(p, "phone", "One battery, on a resignation. Ten minutes, in the lift.")},
				{t = "Hang up", f = _hang},
			])})
	if g.save.seen.has("file_1964"):
		choices.push_front({t = "\"O-7.\"", f = func(q):
			q.state.parcel_item = "pc_over"
			q.state.parcel_at = q.state.t + 10.0
			_bye(q, "phone", "O-7. Nobody has asked for that since sixty-four. It's black. Ten minutes, in the lift. I'd sign for it with somebody else's name.")})
	g.menu("phone", "Stores. Number of the form?", choices)


static func _parcel(g, _a) -> void:
	_once(g, "parcel")
	g.give(g.state.parcel_item)


static func _relief(g) -> void:
	g.state.phone.line = "caller"
	g.menu("caller", "0418. I'm not on till six. Is that the desk? Does it really knock?", [
		{t = "\"What did they tell you in training?\"", f = func(q):
			q.learn("ext_418")
			_bye(q, "caller", "Nine flashes of the torch, at the door, if there's trouble. They never said whose.")},
		{t = "\"Come early.\"", f = func(q): _bye(q, "caller", "I am early. I'm in the lift. I've been in the lift since four.")},
		{t = "Hang up", f = _hang},
	])


static func _thru(g) -> void:
	var s: Dictionary = g.state
	s.phone.line = "other"
	g.learn("thru")
	var choices := [
		{t = "\"What shape did they give you?\"", f = func(q):
			q.learn("thru_shape")
			_bye(q, "other", "Start top right. Across to the left, down one, across to the right, down one, across to the left. Like a snake sitting up straight.")},
		{t = "\"What's on your side?\"", f = func(q): _bye(q, "other", "A door. I'm told there's something terrible behind it. I've started to think they mean the wallpaper.")},
		{t = "Hang up", f = _hang},
	]
	if s.knows_code and not s.synced:
		choices.push_front({t = "\"My number is 7258.\"", f = func(q):
			q.state.synced = true
			if _once(q, "thru_code"):
				q.state.trust += 1
			_bye(q, "other", "Got it. The number, the shape and a key. At five I'll knock, and we turn together.")})
	g.menu("other", "...Hello? You're not supposed to be able to do that. Neither am I." if _once(g, "thru_first") else "You again. Good.", choices)


## The telephone rings somewhere else while the line is not on OUT.
static func missed(g, who: String) -> void:
	g.say("sys", "(A telephone rings, but not this one.)")
	if who == "control":
		g.say_in(20.0, "control", "You did not answer. We have written down that you did not answer.")


# ---------------------------------------------------------------- the rest of the room

static func canteen(g) -> void:
	g.learn("radio_canteen")
	g.say("radio", "The canteen programme. Today's egg is yesterday's egg. There are cards in the machine, in E5. Somebody ought to send one.", 6.0)


static func _binders(g, a) -> void:
	if a != null and BINDERS.has(str(a)):
		_open_binder(g, str(a))
		return
	g.menu("you", "Seven binders. Somebody has dusted the last one.", ["KNOCKS", "COMPLAINTS", "CATS", "DO NOT READ"].map(func(n): return {t = n, f = _open_binder.bind(n)}) + [
		{t = "The three about the door", f = func(q): q.menu("you", "DOOR, in three volumes.", ["DOOR 1961-70", "DOOR 1971-80", "DOOR 1981-"].map(func(n): return {t = n, f = _open_binder.bind(n)}) + [{t = "Leave them"}])},
		{t = "Leave them"},
	])


static func _open_binder(g, name: String) -> void:
	g.read(BINDERS[name])
	if name == "DO NOT READ" and _once(g, "dno"):
		g.say_in(1.5, "control", "That one says not to.")


static func _listen(g, _i) -> void:
	g.sound("mugdoor")
	g.learn("mug_door")
	g.say("sys", HEARD[mini(floori(g.state.t / 60.0), HEARD.size() - 1)])


static func _steam_page(g, _i) -> void:
	if not g.state.kettle.hot:
		g.say("you", "The last page is stuck down. It wants steam, and the kettle isn't giving any.")
		return
	g.sound("steam")
	g.learn("alterations")
	g.state.tags.page8 = true
	g.read("alterations")


static func _steam_mirror(g, _i) -> void:
	g.sound("steam")
	g.effect("steam", "mirror")
	g.learn("mirror_steam")
	g.say("you", "It fogs up. Somebody has drawn a U on it with a finger. It's on the other side of the glass.")


static func _free_drawer(g, item) -> void:
	var s: Dictionary = g.state
	if s.drawer[3] >= 4:
		g.say("you", "It's open enough.")
		return
	g.take(item)
	s.drawer[3] = 4
	g.sound("pour")
	g.sound("drawer")
	g.learn("screws_cola")
	g.say("you", "Whatever was holding it shut has let go. I won't be drinking that again.")


static func _send_card(g, item) -> void:
	var s: Dictionary = g.state
	g.take(item)
	g.sound("flap")
	g.learn("card_sent")
	if _once(g, "card"):
		s.trust += 2
		if s.next_letter != null:
			s.next_letter.at = minf(s.next_letter.at, s.t + 1.0)
	g.say_in(3.0, "sys", "(It comes back. Under your name somebody has written the same name.)")
