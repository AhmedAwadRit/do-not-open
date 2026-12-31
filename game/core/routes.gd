class_name Routes
extends "res://core/spots.gd"
## What an ending still wants when its last deed has been done.
##
## Every ending goes through GameRules.end(). If it is in NEEDS and ok() says no, the night goes on: something is said that points at what is missing,
## the journal keeps the question (lead_<id>), and if it can wait (arm) it happens by itself as soon as the rest is true.
##   ok(state, game, armed)  armed: how things stood when it began to wait, {} before that
##   say: [who, text]        do: func(game) instead of, or besides, a line
##   arm: "door" (what the door is set to: only one at a time), "any", or nothing: the deed has to be done again
## Nothing here is a secret handshake: each condition is something the ending's own text is about, and there is a clue for it in the room.

const _Machine := preload("res://core/machine.gd")
const _Codes := preload("res://core/codes.gd")

static var NEEDS := _needs()


static func _needs() -> Dictionary:
	var n := {}
	# ---- the keypad: a number only says where. The place has to be right as well.
	n.factory = {arm = "door", ok = func(s, _g, a): return not a.is_empty() and s.resets > a.resets,
		say = ["sys", "(The keypad shows SET? and waits. Somewhere on the desk is the lever it means.)"]}
	n.audit = {ok = func(_s, _g, _a): return false, do = func(g): g.after(3.0, func(q): q._World._ring(q, "security")),
		say = ["sys", "(1234. The keypad says ONE MOMENT PLEASE.)"]}
	n.ribbon = {arm = "door", ok = func(s, _g, _a): return s.year == 1961,
		say = ["sys", "(The keypad is delighted with 1961. Applause, muffled, holding its breath. The desk says it's 1987.)"]}
	n.geraldsroom = {arm = "door", ok = func(_s, g, _a): return g.has("mug_fish"),
		say = ["door", "Happy birthday. Is he with you? It's his party."]}
	n.personal = {arm = "door", ok = func(s, _g, _a): return s.clocked_in,
		say = ["sys", "(0417 IS NOT HERE, says the keypad. As far as the clock by the lift knows, it's right.)"]}
	n.tomorrow = {arm = "door", ok = func(s, _g, _a): return s.t >= 300.0,
		say = ["sys", "(The keypad shows 06:00, and then, politely, the time it is now. It can wait. It needs to be nearly morning.)"]}
	n.hell = {arm = "door", ok = func(s, _g, _a): return s.thermo >= 30 and s.mon.heat >= 3,
		say = ["door", "You're at the right entrance. We'd open, but it's perishing out there."]}
	n.spareKey = {arm = "door", ok = func(s, _g, _a): return not s.power.maglock,
		say = ["sys", "(It turns. The door gives by the width of a hair, and stops. Something is holding on to it, and humming.)"]}
	n.counting = {ok = func(s, _g, _a): return s.tags.has("counted"), do = _count_back,
		say = ["sys", "(The keypad goes dark. The door knocks. It wants to know if you can do it back.)"]}
	n.reunion = {arm = "door", ok = func(_s, g, _a): return _Machine.GUARDS.values().all(func(f): return g.save.seen.has(f)),
		say = ["sys", "(Four little lamps, one after the other. It has the four numbers. It would like the four names.)"]}
	n.zerodays = {arm = "door", ok = func(s, _g, _a): return s.tags.has("days0"),
		say = ["sys", "(NOT WHILE THE BOARD SAYS 8395, says the keypad.)"]}
	n.punctual = {arm = "door", ok = func(s, _g, _a): return s.clocked_in,
		say = ["sys", "(It knows that time. It isn't the time down here. NOT PUNCHED IN, it says, so it can't be your time either.)"]}
	n.rollover = {arm = "door", ok = func(s, _g, _a): return s.tags.has("one_more"),
		say = ["sys", "(9999. It holds on to the edge with all four fingers. One more would do it.)"]}
	n.numberslady = {arm = "door", ok = func(s, _g, _a): return s.mon.lock.has("numbers"),
		say = ["radio", "(Very small, inside the keypad.) That is the number. And who shall I say is calling?"]}
	# ---- shapes
	n.naproom = {arm = "door", ok = func(s, _g, _a): return not s.power.vent and not s.radio.on,
		say = ["door", "Shh. ...No. I can still hear something humming."]}
	n.itsyou = {arm = "door", ok = func(s, g, _a): return s.ch == 4 and s.mon.view == "cam" and g.monitor_on(),
		say = ["door", "Yes, but which one? Put the other one on."]}
	n.inward = {arm = "door", ok = func(s, _g, a): return s.spins - a.get("spins", s.spins) >= 3,
		say = ["door", "Round, and round, and round. You're standing very still for somebody who drew that."]}
	n.planetarium = {arm = "door", ok = func(_s, g, _a): return g.dark(),
		say = ["door", "You can't see it with the lights on. Nobody can."]}
	n.miso = {arm = "door", ok = func(s, g, _a): return s.cat == "room" or g.has("cat"),
		say = ["door", "That's her room. She isn't in, and we don't show it."]}
	n.smallest = {arm = "door", ok = func(s, _g, _a): return s.small,
		say = ["door", "That's the smallest one. It's open. You won't fit."]}
	# ---- the shift
	n.promotion = {ok = func(_s, g, _a): return _Machine.linked(g, "lift"),
		say = ["sys", "(The lift reads the red card twice. FLOOR NOT CONNECTED.)"]}
	# ---- the telephone
	n.press = {ok = func(s, g, _a): return s.mon.lock.has("talk") or g.save.seen.has("file_1964"),
		say = ["phone", "Anybody can ring a newspaper. Say it on the night talk, on the air. Or bring me a year and a file."]}
	n.confession = {ok = func(s, _g, _a): return s.camera_blind,
		say = ["control", "We are looking at it. It is shut. You are on the telephone."]}
	# ---- the machines
	n.sudo = {ok = func(_s, g, _a): return _Machine.linked(g, "door"),
		say = ["sys", "(ACCESS GRANTED, and nothing happens. The word went out, and there was no line for it to go down.)"]}
	n.deleted = {ok = func(_s, g, _a): return _Machine.linked(g, "records"),
		say = ["sys", "(DONE, it says. READ ONLY, it adds. Records hasn't heard a thing.)"]}
	n.roster = {ok = func(_s, g, _a): return _Machine.linked(g, "records"),
		say = ["sys", "(SAVED HERE, it says. NOT SENT. The terminal has nobody to tell.)"]}
	n.channelfour = {ok = func(s, _g, _a): return s.mon.sharp,
		say = ["you", "He's right up against the glass, and the picture swims too much to see what he's doing with his mouth."]}
	n.goodlistener = {ok = func(s, _g, _a): return s.mon.lock.has("static"),
		say = ["you", "There's somebody in there. It's like listening through a wall. They can't tell that I'm here."]}
	n.disco = {ok = func(s, _g, _a): return s.spins > 0,
		say = ["door", "You're not even dancing."]}
	# ---- through the slot
	n.handshake = {ok = func(s, _g, _a): return s.trust >= 1 or not s.letters.is_empty(),
		say = ["you", "Warm air. Then, very gently, somebody folds my fingers up and gives me my hand back. We haven't been introduced."]}
	n.policy = {each = true, ok = func(s, _g, _a): return s.tags.get("page8", false), do = func(g): g.give("handbookc", true),
		say = ["other", "Thank you. I read all of it that I could. The last page is stuck down. What don't they want me to see?"]}
	n.identity = {each = true, ok = func(s, _g, _a): return s.clocked_in, do = func(g): g.give("keycard", true),
		say = ["other", "This card hasn't been anywhere tonight. I can't be somebody who isn't at work."]}
	n.staring = {ok = func(s, _g, _a): return s.real - s.bell_at < 60.0,
		say = ["you", "There's nobody at the other side of it to stare at. They don't know I'm here."]}
	n.watchedpot = {ok = func(s, _g, _a): return s.kettle.hot or s.kettle.boil > 0.0,
		say = ["you", "It isn't doing anything. Things don't, while you watch. What was the other thing they say that about?"]}
	# ---- damage
	n.highwater = {ok = func(s, _g, _a): return not s.power.lift, do = func(g): g.state.water = 0.25,
		say = ["sys", "(The water finds the lift doors and goes down the shaft past the lift. It sounds like a long way.)"]}
	n.longway = {ok = func(s, _g, _a): return not s.power.lights,
		say = ["sys", "(A blue flash. The axe hums in your hands. Behind the plaster runs the cable for the light, and it's awake.)"]}
	n.asleep = {ok = func(s, _g, _a): return not s.power.vent,
		say = ["you", "Dark enough. But the fan isn't tired. It goes on, and on, about air."]}
	n.freshcoat = {arm = "any", ok = func(s, _g, _a): return s.mon.heat >= 4 and not s.power.vent and s.hot_for >= 30.0,
		say = ["you", "The dial says %d. The room doesn't. The pipes get what the rest of the desk leaves them, and the fan blows that away."]}
	n.coldstorage = {arm = "any", ok = func(s, _g, _a): return s.mon.heat >= 3 and s.power.vent and s.cold_for >= 30.0,
		say = ["you", "The dial says %d. Nothing cools. It would need the fan, and more current than the desk has left over for it."]}
	# ---- the room
	n.afteryou = {ok = func(s, g, _a): return not g.lights_on() and not s.flash,
		say = ["you", "It does everything I do. It can see me perfectly well. I think that's all that keeps it honest."]}
	n.outofstock = {ok = func(s, _g, _a): return _sold(s) >= 3,
		say = ["sys", "(The machine hums, thinks, and lights a small sign: STILL IN STOCK.)"]}
	# ---- the console
	n.allon = {arm = "any", ok = func(s, _g, _a): return s.mon.sharp and _Codes.picture_of(s.matrix) == "allon",
		say = ["you", "All forty-nine. On the tube there's a white smear where they should be. Somebody ought to set that picture."]}
	n.xmarks = {arm = "any", ok = func(s, _g, _a): return s.mon.sharp and _Codes.picture_of(s.matrix) == "xmarks",
		say = ["you", "A cross. On the monitor it's four crosses, drifting. It can't mark the spot if the spot won't keep still."]}
	n.smile = {arm = "any", ok = func(s, g, _a): return s.mon.sharp and s.ch == 1 and s.mon.view == "cam" and g.monitor_on() and _Codes.picture_of(s.matrix) == "smile",
		say = ["you", "A face. It's looking at the door. The door has no way of looking back, with the picture like that."]}
	n.drawadoor = {arm = "any", ok = func(s, _g, a): return s.mon.sharp and s.mon.prog == "cal" and not a.is_empty() and s.mon.sent > a.sent and _Codes.picture_of(s.matrix) == "drawadoor",
		say = ["you", "A door, with a handle. It's only a drawing of one as long as it stays on the desk."]}
	n.liftoff = {ok = func(s, _g, _a): return s.mon.armed,
		say = ["sys", "(Three clunks. A small lamp says INTERLOCK. The floor had already started to hum.)"]}
	n.drill = {ok = func(s, _g, _a): return s.alarm or s.mon.armed,
		say = ["sys", "(Three clunks. Nobody gets up. Nobody has told them there's a drill on.)"]}
	for y: Array in [["bedrock", 1900], ["delivery", 1960], ["rolledover", 2000], ["museumpiece", 2099], ["yourtime", 0]]:
		n[y[0]] = {arm = "any", ok = _amended.bind(y[1]), say = ["you", {
			bedrock = "1900. For a second the walls felt closer. It's only a number on a desk until somebody puts it in the files.",
			delivery = "1960. I can hear four people breathing, and nobody will put it down until it's in the files.",
			rolledover = "It went round to nought. Nothing else did. The files still think it's tonight.",
			museumpiece = "2099. It smells of floor polish. The files haven't got that far.",
			yourtime = "That year. The monitor flickered, as if it had thought of somebody. There'd be a file.",
		}[y[0]]]}
	n["signal"] = {each = true, ok = func(s, _g, _a): return s.tags.has("flashed_back"), do = _answer_flashes,
		say = ["sys", "(There's a gap under the door. In the gap, a light. It is flashing back.)"]}
	n.lookedaway = {ok = func(s, _g, _a): return s.gaze_at == "door", say = ["you", "Back again. Nothing's changed. I wasn't watching anything when I left, so how would I know."]}
	return n


static func _amended(s: Dictionary, g, _a: Dictionary, y: int) -> bool:
	var year: int = y if y > 0 else int(g.now.call().year)
	return s.year == year and s.mon.amend == year and s.mon.prog == "archive" and _Machine.missing(g, year) == ""


static func _sold(s: Dictionary) -> int:
	var all: Dictionary = _Codes.VEND.merged(_Codes.VEND_LATER)
	return all.values().filter(func(x): return s.got.has(x.item)).size()


## True if this ending does not happen yet.
static func hold_back(g, id: String) -> bool:
	if not g.panels or not NEEDS.has(id):
		return false
	var n: Dictionary = NEEDS[id]
	var s: Dictionary = g.state
	if n.ok.call(s, g, s.armed.get(id, {})):
		s.armed.erase(id)
		return false
	var again: bool = s.real - s.refused.get(id, -99.0) > 10.0
	s.refused[id] = s.real
	if n.has("arm") and (again or not s.armed.has(id)):
		if n.arm == "door":
			for other: String in s.armed.keys():
				if NEEDS[other].get("arm") == "door":
					s.armed.erase(other)
			s.kp_msg = "..."
			g.sound("relay")
		s.armed[id] = {real = s.real, resets = s.resets, spins = s.spins, sent = s.mon.sent}
	if n.has("do") and (again or n.has("each")): # what happens by itself asks again in every step
		n.do.call(g)
	if again and n.has("say"):
		var text: String = n.say[1]
		g.say(n.say[0], text % s.thermo if text.contains("%d") else text)
	g.learn("lead_" + id)
	return true


## Whatever waits happens as soon as the rest of it is true.
static func tick(g) -> void:
	var s: Dictionary = g.state
	_knocked(g)
	_flashed(g)
	if s.menu != null or s.reading != null:
		return
	for id: String in s.armed.keys():
		var a: Dictionary = s.armed[id]
		if s.real - a.real < 1.0 or not NEEDS[id].ok.call(s, g, a):
			continue
		s.armed.erase(id)
		if NEEDS[id].arm == "door":
			g.sound("unlock")
			s.touched_door = true
			g.after(1.2, func(q): q.open_door(id, true))
		else:
			g.after(1.2, func(q): q.end(id, true))
		return


# ---------------------------------------------------------------- knocking and flashing back

static func _count_back(g) -> void:
	var s: Dictionary = g.state
	if s.tags.has("count_to"):
		return
	s.tags.count_to = [3, 4, 2][int(s.real) % 3]
	s.tags.count_from = s.real + 2.0
	s.knocks = []
	g.after(2.0, func(q):
		q.sound("doorknocks", [q.state.tags.count_to])
		q.effect("doorknocks", [q.state.tags.count_to])
		q.say("door", " ".join(range(q.state.tags.count_to).map(func(_i): return "•")), 5.0))


static func _knocked(g) -> void:
	var s: Dictionary = g.state
	if not s.tags.has("count_to") or s.knocks.is_empty() or s.real < s.tags.count_from or s.real - s.knocks[-1] < 1.8:
		return
	var right: bool = s.knocks.size() == s.tags.count_to
	s.knocks = []
	g.cancel("reply")
	s.tags.erase("count_to")
	if right:
		s.tags.counted = true
		g.say("door", "Yes. That's how many.")
		g.after(1.4, func(q): q.state.touched_door = true; q.end("counting", true))
	else:
		g.say("door", "No. Listen, and then do that.")
		g.after(2.5, _count_back)


static func _answer_flashes(g) -> void:
	var s: Dictionary = g.state
	var n: int = [4, 3][int(s.real) % 2]
	s.tags.flash_to = n
	s.tags.flash_from = s.real + 1.5 + 0.8 * n
	s.flash_flicks = []
	g.after(1.5, func(q):
		q.effect("doorflash", n)
		for i in n:
			q.after(0.8 * i, func(r): r.sound("flash"))
		q.say("sys", "(On and off. %s times.)" % ["", "", "", "Three", "Four"][n], 5.0))


static func _flashed(g) -> void:
	var s: Dictionary = g.state
	if not s.tags.has("flash_to") or s.flash_flicks.is_empty() or s.real - s.flash_flicks[-1] < 1.8:
		return
	if s.real < s.tags.flash_from:
		s.flash_flicks = []
		return
	var right: bool = s.flash_flicks.size() in [s.tags.flash_to, 2 * s.tags.flash_to]
	s.flash_flicks = []
	s.tags.erase("flash_to")
	if right:
		s.tags.flashed_back = true
		g.end("signal")
	else:
		g.say("sys", "(It waits. Then the light in the gap goes out, the way you'd hang up on somebody. It might try again if you did.)")


# ---------------------------------------------------------------- the wire under the red button

const WIRE := {rug = 1, mousehole = 2, fusebox = 3}

## Called for every click, before it does anything. True if that was all it did.
static func follow(g, id: String) -> bool:
	var s: Dictionary = g.state
	if not g.panels or s.tags.get("wire", 0) != WIRE.get(id, -1) or s.small:
		return false
	match id:
		"rug":
			if s.rug:
				return false
			s.tags.wire = 2
			g.say_in(0.6, "you", "There it is. One wire, under the rug, straight across the floor to the hole in the skirting.")
			return false
		"mousehole":
			s.tags.wire = 3
			g.sound("tap")
			g.say("you", "It goes in here and up, inside the wall. Up behind the fuse box.")
			return true
		"fusebox":
			s.tags.wire = 4
			s.fuse_open = true
			g.sound("locker")
			g.say("you", "It comes in at the bottom of the box, goes past every breaker, and out again. Towards the door. Towards a bell.")
			g.end_in(3.0, "followwire")
			return true
	return false
