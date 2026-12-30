extends SceneTree
## Writes docs/WALKTHROUGH.md from the same solutions the tests play, so it cannot be out of date.
## godot --headless --path game --script res://tests/walkthrough.gd

const Walks := preload("res://core/walkthroughs.gd")
const World_ := preload("res://core/world.gd")
const Codes_ := preload("res://core/codes.gd")
const Book := preload("res://core/endings.gd")
var g
var chosen := ""


func _initialize() -> void:
	var out := "# Walkthrough\n\nAll %d endings, spoiled. This file is written by `game/tests/walkthrough.gd` from the solutions the tests play. There is usually more than one way; this is one.\n\nOne second of standing around is one minute on the wall clock. Words in quotes are answers to pick. Unless it says otherwise, let the shift start properly first: opening the door in the first 20 seconds is an ending of its own.\n" % Book.TOTAL
	var drawer := ""
	for e: Dictionary in Book.LIST:
		if e.drawer != drawer:
			drawer = e.drawer
			out += "\n## %s\n\n%s\n\n| No. | Ending | How |\n|---|---|---|\n" % [drawer, e.blurb]
		out += "| %03d | %s | %s |\n" % [e.n, e.title, how(e.id)]
	var f := FileAccess.open(ProjectSettings.globalize_path("res://") + "../docs/WALKTHROUGH.md", FileAccess.WRITE)
	f.store_string(out); f.close(); print("docs/WALKTHROUGH.md ", out.length(), " characters"); quit()


func how(id: String) -> String:
	if id == "nothingleft":
		return "find every other ending, start a shift, open the door"
	g = GameRules.new()
	g.save = {}
	g.start()
	g.tick(Walks.lead_in(id))
	var said: Array[String] = []
	for label: String in Walks.LIST[id].split("; ", false):
		if g.state.over and label != "start":
			break
		var words := say(label)
		for step in Walks.expand(label, g):
			var verb := step.get_slice(" ", 0)
			if verb == "pick" and g.state.menu != null:
				for c in g.state.menu.choices:
					if c.t.contains(step.substr(5)):
						chosen = c.t
						break
			var bad: String = Walks._run(g, verb, step.substr(verb.length() + 1))
			if bad:
				push_error(id + " at " + step + ": " + bad)
		if label.begins_with("pick"):
			words = chosen if chosen.begins_with("\"") else "\"%s\"" % chosen
		said.append(words)
	if said.size() > 1 and said[-1].begins_with("wait ") and said[-1].length() < 9:
		said.pop_back()
	var short: Array[String] = []
	var n := 1
	for i in said.size():
		if i + 1 < said.size() and said[i + 1] == said[i]:
			n += 1
			continue
		short.append(said[i] if n == 1 else "%s ×%d" % [said[i], n])
		n = 1
	return ", ".join(short).replace("|", "/")


func spot(id: String) -> String:
	var h: Dictionary = World_.spots.get(id, {})
	var n: Variant = h.get("name", id)
	if n is Callable:
		n = n.call(g.state, g)
	return low(str(n))


func low(t: String) -> String:
	return t if t.begins_with("Gerald") or t.begins_with("Miso") or t.begins_with("RESET") else t.left(1).to_lower() + t.substr(1)


func item(id: String) -> String:
	return low(Codes_.ITEMS[id].name)


func say(label: String) -> String:
	var v := label.get_slice(" ", 0)
	var r := label.substr(v.length() + 1)
	match v:
		"do":
			var w := r.split(" ")
			if w[0] == "quit": return "pause and hand in your notice"
			if w[0] == "konami": return "up up down down left right left right B A"
			if w.size() == 3: return spot(w[0]) if w[2] == "none" else "use %s on %s" % [item(w[2]), spot(w[0])]
			if w.size() == 2:
				match w[0]:
					"safe": return "dial " + w[1]
					"locker": return "turn locker wheel %d" % (w[1].to_int() + 1)
					"fusebox": return "flip the breaker marked " + {maglock = "DOOR MAG", vent = "AIR", console = "DESK"}.get(w[1], w[1].to_upper()) if w[1] != "mystery" else "flip the red breaker with no label"
					"radio": return "switch the radio on" if w[1] == "power" else "tune to " + w[1]
					"thermostat": return "warmer" if w[1].to_int() > 0 else "colder"
				return "%s: %s" % [spot(w[0]), w[1]]
			return ("take " if w[0].begins_with("p_") else "") + spot(w[0])
		"wait": return "wait %s s" % r
		"key": return "type the time on your computer's clock on the keypad" if r == "NOW" else "keypad " + r
		"draw": return "pattern " + r
		"dial": return "telephone " + r
		"vend": return "vending machine " + r
		"matrix": return {allon = "light every lamp button", drawadoor = "draw a door on the lamp buttons", smile = "draw a smile on the lamp buttons", xmarks = "draw a cross on the lamp buttons"}.get(r, r)
		"colour": return "repeat the whole tune on the coloured buttons" if r == "ok" else "start the tune, then get it wrong"
		"roman": return "turn the keys in the order " + " ".join(r.split(""))
		"year": return "set the year on your computer's calendar" if r == "NOW" else "set the year to " + r
		"flash": return "switch the torch on and off, %s clicks" % r
		"term": return "type %s on the terminal" % r.to_upper()
		"self": return "use %s on yourself" % item(r)
		"sit": return "sit down"
		"close": return "put it down"
		"see": return "violet lamp on " + spot(r)
		"look": return "look at " + spot(r)
		"press": return "hold " + spot(r)
		"away": return "leave the game's window for %s s" % r
		"start": return "start another shift"
		"title": return "choose Go home on the main menu"
		"fast": return "be quick, within 20 s of starting"
		"until": return "wait until %02d:%02d" % [r.to_int() / 60, r.to_int() % 60]
	return label
