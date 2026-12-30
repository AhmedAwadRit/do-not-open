class_name Panels
extends "res://core/spots.gd"
## The covers on the desk. Under each is something the game had all along, or one of two new things.
##
## state.panels[id]: 0 shut, AJAR once the catch has let go, 1 open. The view moves the cover; the rules only care about 1.
## A cover that was ever opened starts every later night ajar, so that one click opens it.
## The tables in docs/production/CONSOLE_DESIGN.md are written from LIST by game/tests/inventory.gd.

const AJAR := 0.12
const CODES := {"1987": "year", "8162": "line"} ## neither can be a time of day
const CORNERS := [4, 1, 3, 2] ## 1 far left, 2 far right, 3 near left, 4 near right
const MISTAKES := 3

## name: what it looks like shut      label: what is engraved on it     covers: the spots that are out of reach until it is open
## shut: said when it does not move   opened: said the first time ever  why: the Company's reason
## clue / way: the intended way in    other: a second way               shows: what opening it tells you
## well: u0, v0, u1, v1 on the desk, in metres (u to the right, v away from you)
## move: kind, axis, by (metres or degrees), sec, and words for whoever builds it
const LIST := {
	shape = {
		name = "Ribbed cover", label = "INTERLOCK: LIFT VIEW", covers = ["pattern"],
		shut = "Narrow slats, like a bread bin. INTERLOCK: LIFT VIEW. It won't be pushed.",
		opened = "It only opens when I can see the lift. So nobody walks in on whatever you do with it.",
		why = "Nobody may walk in while a guard is drawing the shape, so the cover waits until the lift is on the monitor.",
		way = "Turn the channel knob to 2.", clue = "The engraving; the knob says channel two is the lift.",
		other = "Works, extension 118.",
		shows = "The glass. Touching the knob also means that somebody will be standing by the door at half past two.",
		well = [.455, -.285, .745, .005],
		move = {kind = "slide", axis = "+v", by = .29, sec = 1.4, how = "tambour of ten slats, runs away from you into a slot at v .012"},
		sound = "cover_roll",
	},
	array = {
		name = "Hinged plate", label = "ISOLATE BEFORE LIFTING", covers = ["matrix"],
		shut = "ISOLATE BEFORE LIFTING. It's held down by something that hums.",
		opened = "Forty-nine lamps. Somebody has pencilled a grid on the inside of the lid, and shaded it in: a door, with a handle.",
		why = "Forty-nine bulbs need changing by hand, and somebody changed one with the current on.",
		way = "Switch the desk off at its own switch or at the breaker, then lift.", clue = "The engraving; the switch beside the red button is marked DESK ISOLATOR.",
		other = "Works, extension 118.",
		shows = "The picture that opens a door (drawadoor). The switch also stops a countdown (paused) and kills the monitor.",
		well = [-1.035, -.355, -.645, .015],
		move = {kind = "hinge", axis = "v, along the left edge", by = 110, sec = .8, how = "stands open on a stay; the pencil grid is on its inside"},
		sound = "cover_hinge",
	},
	colour = {
		name = "Blank square", label = "NO MUSIC AT THIS DESK", covers = ["colour"],
		shut = "A blank square with a gap all round it. Someone has stuck a label on it: NO MUSIC AT THIS DESK.",
		opened = "It turned over. There's another side to it, and it was listening.",
		why = "The panel answered whatever was on the radio, all night. It was turned face down.",
		way = "Play music: 89.1 on the radio.", clue = "The label. The handbook says of the panel: it will play to you, you may reply.",
		other = "Any other music in the room: dial 0 and be put on hold.",
		shows = "Four coloured buttons that want to be answered.",
		well = [.47, .10, .745, .34],
		move = {kind = "rotate", axis = "u, through the middle", by = 180, sec = 1.6, how = "the whole module turns over; stands 0.12 above the desk halfway"},
		sound = "cover_turn",
	},
	keys = {
		name = "Three blanks", label = "BY INSTRUCTION OF CONTROL ONLY", covers = ["roman"],
		shut = "Three square blanks, flush with the desk. BY INSTRUCTION OF CONTROL ONLY. They don't press.",
		opened = "The blanks have come up. They were keys the whole time. They were just keeping their heads down.",
		why = "The keys are for drills. Control raises them. Nobody has ever asked for an instruction.",
		way = "Ring Control on 101 and ask whether there are any instructions.", clue = "The engraving; the card under the telephone lists 101.",
		other = "Pull the fire alarm. A drill raises them by itself, and the room begins to fill with water.",
		shows = "I, II and III. The drill poster has the order.",
		well = [-.26, .205, .02, .325],
		move = {kind = "rise", axis = "+w", by = .03, sec = .7, how = "three blanks, one after the other, .15 s apart"},
		sound = "cover_rise",
	},
	year = {
		name = "Blank plate with a lip", label = "CONFIRM YEAR", covers = ["year"],
		shut = "CONFIRM YEAR. There's nowhere on it to confirm anything.",
		opened = "A tray slid out at me. There's a counter in it, and a slip of paper.",
		why = "Records asks whoever adjusts the counter to prove they know what it ought to say.",
		way = "Type 1987 on the keypad.", clue = "The engraving; the calendar on the noticeboard says December 1987.",
		other = "Works, extension 118.",
		shows = "A slip with four other years on it, ticked.",
		well = [.055, -.285, .385, -.095],
		move = {kind = "slide", axis = "-v", by = .21, sec = .9, how = "a tray: comes out from under a fixed plate, over the front edge, with the slip lying beside the counter"},
		sound = "cover_drawer",
	},
	lid = {
		name = "Screwed-down plate", label = "NOTHING UNDER HERE", covers = ["flap", "green1", "green2", "green3", "green4"],
		shut = "NOTHING UNDER HERE. Two big slotted screws. That is a lot of screw for nothing.",
		opened = "Under it is a lid. The lid has a note on it.",
		why = "The lid says DON'T. That did not work, so somebody fitted a plate that says there is nothing to not do.",
		way = "Turn the screws with a coin or the screwdriver.", clue = "The slots are the width of a coin, and one of them has been used for that: it is bright.",
		other = "The screws are painted over. Cola takes the paint off, and then they turn by hand.",
		shows = "A lid that says DON'T.",
		well = [-1.03, .07, -.70, .345],
		move = {kind = "hinge", axis = "u, along the far edge", by = 105, sec = .6, how = "both screws turn a quarter first (.3 s), then the plate leans back"},
		sound = "cover_screws",
	},
	eye = {
		name = "Two steel leaves", label = "VIEWING. LIGHTS OUT.", covers = ["shutter"],
		shut = "Two plates with a seam down the middle. VIEWING. LIGHTS OUT. The seam is slightly warm.",
		opened = "The leaves have let go of each other. There's a shutter behind them. It doesn't like the light.",
		why = "What is under it was built to look at a dark room. In a lit one it looks at the guard.",
		way = "Make it completely dark: no bulb, no torch, no monitor.", clue = "The engraving.",
		other = "The leaves are held by the same magnets as the door: switch the DOOR MAG breaker off. (With the lights' breaker off as well, so does the door.) Works refuses this one.",
		shows = "A steel shutter, and what is behind it. With it open, channel five has something to show.",
		well = [-.63, .09, -.33, .335],
		move = {kind = "slide", axis = "-u and +u, one leaf each", by = .15, sec = 1.1, how = "they part by 8 mm when they let go and stay there until they are pushed; they run under the surface"},
		sound = "cover_leaves",
	},
	reset = {
		name = "Small plate", label = "IN CASE OF ERROR", covers = ["reset"],
		shut = "IN CASE OF ERROR. It has a little keyhole, and it isn't having any of it. I haven't made any errors. Yet.",
		opened = "It has decided that I have made enough mistakes.",
		opened_key = "The key from the plant pot fits. So it was never really about mistakes.",
		why = "Guards pulled the lever for comfort. Now something has to have gone wrong first.",
		way = "Make three mistakes in a night: wrong codes, wrong shapes, wrong notes, wrong keys, strikes.", clue = "The engraving.",
		other = "The little brass key fits.",
		shows = "A lever that puts everything back, the covers as well.",
		well = [-.165, -.375, -.075, -.215],
		move = {kind = "hinge", axis = "v, along the left edge", by = 150, sec = .25, how = "springs open by 12 degrees by itself; the rest is by hand"},
		sound = "cover_pop",
	},
	logger = {
		name = "Blank plate", label = "", covers = ["logger"],
		shut = "",
		opened = "It isn't a plate. It's the door of a tape deck.",
		why = "The desk records every shift. Guards are not told, because it would have changed how they left.",
		way = "Press its corners in the right order.", clue = "Under the violet lamp, four fingers have left marks on the corners. Brightest first, like the keypad.",
		other = "Push the cassette into the seam. It is the right width.",
		shows = "The last shift, and how it ended.",
		well = [-.585, -.345, -.325, -.185],
		move = {kind = "hinge", axis = "u, along the far edge", by = 75, sec = .5, how = "damped, like the door of a cassette deck"},
		sound = "cover_latch",
	},
	line = {
		name = "Round blank", label = "LINE", covers = ["linebox"],
		shut = "A round plate that says LINE. It has the number of the desk on it and nothing to hold.",
		opened = "A switch with three positions. OUT. WORKS. THRU.",
		why = "The exchange may connect this desk to the one opposite. The guard may not.",
		way = "Type 8162 on the keypad.", clue = "A label under the monitor's shelf, where only the eye in the desk can see it: channel five, once the knob's stop is unscrewed.",
		other = "The exchange tests the line at five in the morning and the plate lets go. Or Works, extension 118.",
		shows = "A telephone line to the other side of the door.",
		well = [-.305, -.325, -.185, -.205],
		move = {kind = "rotate", axis = "w, through the middle", by = 90, sec = .8, how = "turns, then sinks 12 mm and slides under the surface to the left"},
		sound = "cover_dial",
	},
}

static var COVERS := _covers() ## spot -> the cover it is under


static func _covers() -> Dictionary:
	var out := {}
	for id: String in LIST:
		for spot: String in LIST[id].covers:
			out[spot] = id
	return out


## A spot for every cover, to be merged into World.spots.
static func spots() -> Dictionary:
	var out := {}
	for id: String in LIST:
		out["pn_" + id] = {
			name = LIST[id].name, focus = true, panels = true,
			verb = func(s, _g): return "Look" if s.panels.get(id, 0.0) == 0.0 else "Open" if s.panels[id] < 1.0 else "Close",
			act = func(g, a): _touch(g, id, a),
		}
	out.pn_lid.use = {coin = _screws, screwdriver = _screws, cola = _cola}
	out.pn_reset.use = {brasskey = func(g, _i): if release(g, "reset", "key"): g.sound("key")}
	out.pn_logger.use = {tape = func(g, _i): release(g, "logger", "tape")}
	return out


static func on_reset(g) -> void:
	for id: String in LIST:
		g.state.panels[id] = AJAR if g.save.seen.has("panel_" + id) else 0.0


## The catch lets go. how: what did it, for the view and for the journal. Returns false if it was open already.
static func release(g, id: String, how: String, to := 1.0) -> bool:
	if not g.panels or g.state.panels[id] >= to:
		return false
	_move(g, id, to, how)
	return true


static func _move(g, id: String, to: float, how: String) -> void:
	g.state.panels[id] = to
	g.sound(LIST[id].sound if to > AJAR else "cover_shut" if how == "hand" else "cover_catch")
	g.panel.emit(id, to, how)
	if not g.learn("panel_" + id):
		return
	if how == "works":
		g.say("sys", "(A click, somewhere under the desk. The plate has come loose.)")
	elif how != "year":
		g.say("you", LIST[id].get("opened_" + how, LIST[id].opened))


## A hand on the cover itself. arg: a corner, for the one that wants corners.
static func _touch(g, id: String, arg) -> void:
	var s: Dictionary = g.state
	if s.panels[id] >= 1.0:
		_tidy(g, id)
		_move(g, id, AJAR, "hand")
	elif s.panels[id] > 0.0:
		_move(g, id, 1.0, "hand")
	elif id == "logger":
		_corner(g, arg)
	elif id == "array" and not s.power.console:
		_move(g, id, 1.0, "hand")
	else:
		s.tags["pn_" + id] = true
		g.sound("cover_stuck")
		g.say("you", LIST[id].shut)


## Whatever is under a cover stops when it is covered.
static func _tidy(g, id: String) -> void:
	var s: Dictionary = g.state
	match id:
		"eye":
			s.shutter = false
			s.eye_for = 0.0
		"lid": s.flap = false
		"colour":
			g.cancel("colour")
			s.colour.merge({round = 0, pos = 0, playing = false}, true)


static func _corner(g, arg) -> void:
	var s: Dictionary = g.state
	s.tags["pn_logger"] = true
	if arg == null:
		g.sound("cover_stuck")
		g.say("you", "A blank plate. No label, no screws. It gives a little at each corner.")
		return
	g.sound("cover_corner", int(arg))
	s.corners.append(int(arg))
	if s.corners != CORNERS.slice(0, s.corners.size()):
		s.corners = [int(arg)] if int(arg) == CORNERS[0] else []
	elif s.corners.size() == CORNERS.size():
		s.corners = []
		release(g, "logger", "corners")


static func _screws(g, item) -> void:
	if release(g, "lid", item):
		return
	_touch(g, "lid", null)


static func _cola(g, item) -> void:
	if g.state.panels.lid > 0.0:
		_touch(g, "lid", null)
		return
	g.take(item)
	g.sound("pour")
	g.say("sys", "(It fizzes. The paint comes off the screws. You decide not to think about your stomach.)")
	g.after(2.5, func(q): release(q, "lid", "cola"))


## A wrong code, shape, note or key, or a strike.
static func mistake(g) -> void:
	if not g.panels:
		return
	g.state.errors += 1
	if g.state.errors == MISTAKES:
		g.after(2.0, func(q): release(q, "reset", "error", AJAR))


## The RESET lever puts every cover back but its own, which is in your hand. 1978 puts back all of them.
static func put_back(g, how := "lever") -> void:
	for id: String in LIST:
		if g.panels and (id != "reset" or how != "lever") and g.state.panels[id] >= 1.0:
			_tidy(g, id)
			_move(g, id, AJAR, how)


static func any_open(g) -> bool:
	return g.panels and LIST.keys().any(func(id): return g.state.panels[id] >= 1.0)


static func all_open(g) -> void:
	for id: String in LIST:
		release(g, id, "year")


## Each waits a little, so that its line does not talk over what was just said.
static func tick(g) -> void:
	var s: Dictionary = g.state
	if g.dark() and s.dark_for > 2.5:
		release(g, "eye", "dark", AJAR)
	if not s.power.maglock:
		release(g, "eye", "magnet", AJAR)
	if s.t >= 303.0:
		release(g, "line", "exchange", AJAR)


## For the terminal: COVERS.
static func report(g) -> Array:
	var out := ["DESK 11"]
	for id: String in LIST:
		var v: float = g.state.panels[id]
		out.append("%d  %s  %s" % [out.size(), "SHUT" if v == 0.0 else "AJAR" if v < 1.0 else "OPEN", LIST[id].label if LIST[id].label != "" else "(NO LABEL)"])
	return out + ["IF ONE STICKS, RING WORKS ON 118."]
