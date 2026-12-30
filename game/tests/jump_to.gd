extends RefCounted
## Puts a game into any state, for tests/jump.tscn. Words, in any order:
##   to=ENDING     play that ending's walkthrough and stop before=N things before the end (1 if not given; 0 plays it out)
##   do="STEPS"    steps in the language of core/walkthroughs.gd, separated by "; "
##   at=HH:MM      set the clock. What should have happened earlier counts as having happened
##   found=N       this many endings are in the cabinet already (all: every one but the last)
##   seen=all      every cover has been open before, so they stand ajar

const Walks := preload("res://core/walkthroughs.gd")
const Book := preload("res://core/endings.gd")
const Panels_ := preload("res://core/panels.gd")
const EVENTS := [60, 120, 180, 225, 240, 300, 360]
const WAITS := ["wait", "until", "look", "fast", "findall"]


## How many of the steps it takes. Some walkthroughs wait longer than they have to.
static func _length(to: String, like, words: PackedStringArray) -> int:
	var g = load("res://core/game.gd").new(save(words), like.panels)
	g.now = like.now
	g.start()
	g.tick(Walks.lead_in(to))
	var n := 0
	for step in Walks.compile(to, g):
		if g.state.over and step.verb != "start":
			break
		step.run.call()
		n += 1
	return n


static func _word(words: PackedStringArray, key: String, or_else := "") -> String:
	for w in words:
		if w.begins_with(key + "="):
			return w.substr(key.length() + 1)
	return or_else


## The save to begin with. Never the player's own.
static func save(words: PackedStringArray) -> Dictionary:
	var out := {found = {}, seen = {}, runs = 1}
	var n := _word(words, "found", "0")
	for i in Book.TOTAL - 1 if n == "all" else clampi(n.to_int(), 0, Book.TOTAL - 1):
		out.found[Book.LIST[i].id] = 1
	if _word(words, "seen") == "all":
		for id: String in Panels_.LIST:
			out.seen["panel_" + id] = 1
	return out


## Call it on a night that has just begun. Returns "" or what went wrong.
static func apply(g, words: PackedStringArray) -> String:
	var to := _word(words, "to")
	if to != "" and not Walks.LIST.has(to):
		return "there is no ending called " + to
	g.tick(Walks.lead_in(to) if to != "" else Walks.LEAD_IN)
	if to != "":
		var steps := Walks.compile(to, g)
		var stop := mini(steps.size(), _length(to, g, words))
		for i in _word(words, "before", "1").to_int():
			stop -= 1
			while stop > 0 and steps[stop].verb in WAITS and steps.slice(0, stop).any(func(x): return x.verb not in WAITS):
				stop -= 1
		for step in steps.slice(0, maxi(0, stop)):
			var bad: String = step.run.call()
			if bad != "":
				return "at \"%s\": %s" % [step.label, bad]
	var script := _word(words, "do")
	if script != "":
		for label in Walks.expand(script, g):
			var verb := label.get_slice(" ", 0)
			var bad: String = Walks._run(g, verb, label.substr(verb.length() + 1))
			if bad != "":
				return "at \"%s\": %s" % [label, bad]
	var at := _word(words, "at")
	if at != "":
		var t := at.get_slice(":", 0).to_int() * 60 + at.get_slice(":", 1).to_int()
		for minute: int in EVENTS:
			if minute < t:
				g.state.once["at%d" % minute] = true
		g.state.t = float(t)
		g.state.knocked_five = t > 300
		g.state.shift_over = t > 360
	return ""
