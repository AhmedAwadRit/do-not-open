extends SceneTree
## Writes the ending inventory, the coverage table and the dependency graph from the rules themselves.
## godot --headless --path game --script res://tests/inventory.gd [-- pictures=DIR]
##   pictures=DIR  a folder that tests/endings.tscn has filled: an ending with all its three pictures there counts as played.
## ENDING_COVERAGE.csv belongs to people as well: whatever they wrote in the columns after "reached in rules test" is kept.

const Rules := preload("res://core/game.gd")
const Codes_ := preload("res://core/codes.gd")
const Book := preload("res://core/endings.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Words := preload("res://tests/words.gd")
const Clues := preload("res://tests/clues.gd")

const COLUMNS := ["number", "id", "title", "drawer", "trigger path", "scene data", "walkthrough exists", "reached in rules test", "played in picture test", "model review", "material review", "animation review", "lighting review", "audio review", "story review", "save progression", "evidence file", "remaining defects", "status"]
const PEOPLE := ["played in picture test", "model review", "material review", "animation review", "lighting review", "audio review", "story review", "save progression", "evidence file", "remaining defects", "status"]
const EMPTY := {"remaining defects": "", "evidence file": ""} ## everything else starts as "not reviewed"
const SAVED := "yes (rules test)"
const WAITS := ["wait", "until", "look", "fast", "findall"]

var _docs := ProjectSettings.globalize_path("res://") + "../docs/production/"
var _facts := {} ## ending id -> {path, steps, seconds, items, spots, reached, saved}
var _depth := {}


func _initialize() -> void:
	var words := Words.new()
	for e: Dictionary in Book.LIST:
		_facts[e.id] = _play(e.id)
		_facts[e.id].path = words.how(e.id)
	_write("ENDING_INVENTORY.md", _inventory())
	_write("ENDING_COVERAGE.csv", _coverage())
	_write("PUZZLE_DEPENDENCY_GRAPH.md", _graph())
	quit()


func _write(name: String, text: String) -> void:
	var f := FileAccess.open(_docs + name, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	print(name, " ", text.length(), " characters")


# ---------------------------------------------------------------- playing them

func _play(id: String) -> Dictionary:
	var g = Rules.new()
	var out := {steps = 0, seconds = 0.0, items = [], spots = [], reached = "no walkthrough", saved = false}
	if not Walks.LIST.has(id):
		return out
	var saves := []
	g.save_changed.connect(func(s): saves.append(JSON.stringify(s)))
	g.start()
	g.tick(Walks.lead_in(id))
	var before := 0
	for step in Walks.compile(id, g):
		if g.state.over and step.verb != "start":
			break
		before = g.save.found.get(id, 0)
		var hints: int = g.save.hints
		var from: float = g.state.real
		var bad: String = step.run.call()
		if bad != "":
			out.reached = "at \"%s\": %s" % [step.label, bad]
			return out
		if step.verb not in WAITS:
			out.steps += 1
		if step.verb != "start":
			out.seconds += g.state.real - from
		var words: PackedStringArray = step.rest.split(" ")
		if step.verb == "do" and words[0] not in out.spots:
			out.spots.append(words[0])
		var item: String = step.rest if step.verb == "self" else words[2] if words.size() == 3 and words[1] == "with" else ""
		if Codes_.ITEMS.has(item) and item not in out.items:
			out.items.append(item)
		if g.state.over == id:
			out.saved = g.save.found.get(id, 0) == before + 1 and (before > 0 or g.save.hints == hints + 1) and not saves.is_empty() and Rules.new(JSON.parse_string(saves[-1])).save == g.save
	out.reached = "yes" if g.state.over == id else "no, got %s" % g.state.over
	return out


static func _scene(e: Dictionary) -> String:
	var parts := []
	for k in e.scene:
		parts.append("%s=%s" % [k, e.scene[k]])
	return " ".join(parts)


# ---------------------------------------------------------------- the inventory

func _inventory() -> String:
	var reached := Book.LIST.filter(func(e): return _facts[e.id].reached == "yes").size()
	var out := "# Ending inventory\n\nWritten by `game/tests/inventory.gd` from `game/core/endings.gd` and `game/core/walkthroughs.gd`. Do not edit it by hand: change the rules and run it again.\n\n**%d endings in %d drawers. %d have a walkthrough, and %d walkthroughs reached their ending when this file was written.**\n\n" % [Book.TOTAL, Book.DRAWERS.size(), Walks.LIST.size(), reached]
	out += "| Drawer | Endings | What it is about |\n|---|---|---|\n"
	for d: String in Book.DRAWERS:
		var list: Array = Book.LIST.filter(func(e): return e.drawer == d)
		out += "| %s | %d | %s |\n" % [d, list.size(), list[0].blurb]
	out += "\nHow to read an entry. **Path**: one way to get there, as the tests play it. **Other ways**: what else in the rules ends the same way. **Steps**: things the player does. **Time**: seconds the rules need to pass on top of the %d before the first step; it is not a playing time. **Fair**: whether the room itself points to it (see `PUZZLE_DEPENDENCY_GRAPH.md`). **Scene**: the data the staging gets: `cam` where the camera goes, `door` what is behind the door, `fx` the event, `fade` the colour at the end, `slow`, `enter` and `title` as in `game/view/stage.gd`.\n" % int(Walks.LEAD_IN)
	var drawer := ""
	for e: Dictionary in Book.LIST:
		if e.drawer != drawer:
			drawer = e.drawer
			out += "\n## %s\n" % drawer
		var f: Dictionary = _facts[e.id]
		var c: Array = Clues.ENDINGS[e.id]
		out += "\n### %03d %s\n`%s`\n\n" % [e.n, e.title, e.id]
		out += "- Path: %s\n" % f.path
		if c[2] != "":
			out += "- Other ways: %s\n" % c[2]
		out += "- Steps %d, time %d s. Objects: %s. Fair: %s\n" % [f.steps, roundi(f.seconds), ", ".join(f.items.map(func(i): return Codes_.ITEMS[i].name)) if f.items else "none", c[0]]
		out += "- Scene: `%s`\n- Hint: %s\n- Report: %s\n" % [_scene(e), e.hint, e.text]
	return out


# ---------------------------------------------------------------- the coverage table

func _coverage() -> String:
	var old := _read_old()
	var pictures := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("pictures="):
			pictures = a.substr(9)
	var out := _line(COLUMNS)
	for e: Dictionary in Book.LIST:
		var f: Dictionary = _facts[e.id]
		var row := {"number": "%03d" % e.n, "id": e.id, "title": e.title, "drawer": e.drawer, "trigger path": f.path, "scene data": _scene(e), "walkthrough exists": "yes" if Walks.LIST.has(e.id) else "no", "reached in rules test": f.reached}
		var was: Dictionary = old.get(e.id, {})
		for k: String in PEOPLE:
			row[k] = was.get(k, EMPTY.get(k, "not reviewed"))
		if row["save progression"] in ["", "not reviewed", SAVED]: # nobody has written here
			row["save progression"] = SAVED if f.saved else "not reviewed"
		if pictures != "" and range(3).all(func(i): return FileAccess.file_exists("%s/%s_%d.png" % [pictures, e.id, i])):
			row["played in picture test"] = "yes, " + Time.get_date_string_from_system()
			if row["evidence file"] == "":
				row["evidence file"] = "%s/%s_0.png" % [pictures, e.id]
		out += _line(COLUMNS.map(func(k): return row[k]))
	for id: String in old: # an ending that was renamed or cut keeps its notes until somebody deletes the line
		if not Book.BY_ID.has(id):
			print("ENDING_COVERAGE.csv: %s is no longer in the game; its line is kept at the end" % id)
			old[id].number = "gone"
			out += _line(COLUMNS.map(func(k): return old[id].get(k, "")))
	return out


func _read_old() -> Dictionary:
	var out := {}
	var f := FileAccess.open(_docs + "ENDING_COVERAGE.csv", FileAccess.READ)
	if f == null:
		return out
	var head := f.get_csv_line()
	while not f.eof_reached():
		var cells := f.get_csv_line()
		if cells.size() < 2:
			continue
		var row := {}
		for i in mini(head.size(), cells.size()):
			row[head[i]] = cells[i]
		if row.has("id"):
			out[row.id] = row
	return out


static func _line(cells: Array) -> String:
	return ",".join(cells.map(func(c): return "\"%s\"" % str(c).replace("\"", "\"\"") if str(c).contains(",") or str(c).contains("\"") or str(c).contains("\n") else str(c))) + "\n"


# ---------------------------------------------------------------- the graph

## How many things have to be found first, one after the other. 0: it is simply there.
func _deep(id: String, trail: Array = []) -> int:
	if _depth.has(id):
		return _depth[id]
	if id in trail:
		return 999
	var ways: Array = Clues.NODES[id][3]
	var best := 0 if ways.is_empty() else 999
	for way: Array in ways:
		best = mini(best, 1 + _deepest(way, trail + [id]))
	if trail.is_empty():
		_depth[id] = best
	return best


func _deepest(way: Array, trail: Array = []) -> int:
	var worst := 0
	for need: String in way:
		worst = maxi(worst, _deep(need, trail))
	return worst


func _ending_depth(id: String) -> int:
	if id == "nothingleft":
		return 1 + Book.LIST.filter(func(e): return e.id != id).map(func(e): return _ending_depth(e.id)).max()
	return 1 + Clues.ENDINGS[id][1].map(func(way): return _deepest(way)).min()


## Everything on every way to this.
func _behind(ways: Array, into: Dictionary) -> Dictionary:
	for way: Array in ways:
		for need: String in way:
			if not into.has(need):
				into[need] = true
				_behind(Clues.NODES[need][3], into)
	return into


static func _box(id: String) -> String:
	var n: Array = Clues.NODES[id]
	var words := "\"%s\"" % n[1].replace("\"", "'")
	return id + {fact = "([%s])", item = "[%s]", state = "{{%s}}"}[n[0]] % words


func _graph() -> String:
	var out := "# What leads to what\n\nWritten by `game/tests/inventory.gd` from `game/tests/clues.gd`; `run.gd` checks that every ending, every object and every written clue is in there. Do not edit it by hand.\n\nRound boxes are things to know, square ones are things to carry, six-sided ones are things that open. Several arrows into a box mean \"any of these\" when they carry different numbers, and \"all of these\" when they carry the same one.\n"
	out += "\n## The room\n\n```mermaid\nflowchart LR\n"
	for id: String in Clues.NODES:
		out += "  %s\n" % _box(id)
	for id: String in Clues.NODES:
		out += _arrows(id, Clues.NODES[id][3])
	out += "```\n\n| Thing | Kind | What | Where | Needs | Depth | Endings behind it |\n|---|---|---|---|---|---|---|\n"
	var used := {}
	for id: String in Clues.NODES:
		used[id] = []
	for e: Dictionary in Book.LIST:
		for id: String in _behind(Clues.ENDINGS[e.id][1], {}):
			used[id].append(e.id)
	for id: String in Clues.NODES:
		var n: Array = Clues.NODES[id]
		out += "| `%s` | %s | %s | %s | %s | %d | %d |\n" % [id, n[0], n[1], n[2], _ways(n[3]), _deep(id), used[id].size()]

	for d: String in Book.DRAWERS:
		out += "\n## %s\n\n```mermaid\nflowchart LR\n" % d
		var list: Array = Book.LIST.filter(func(e): return e.drawer == d)
		var boxes := {}
		for e: Dictionary in list:
			for way: Array in Clues.ENDINGS[e.id][1]:
				for need: String in way:
					boxes[need] = true
		for id: String in boxes:
			out += "  %s\n" % _box(id)
		for e: Dictionary in list:
			out += "  e_%s>\"%03d %s\"]\n" % [e.id, e.n, e.title.replace("\"", "'")]
			out += _arrows("e_" + e.id, Clues.ENDINGS[e.id][1])
		out += "```\n\n| No. | Ending | Needs | Depth | Steps | Fair |\n|---|---|---|---|---|---|\n"
		for e: Dictionary in list:
			out += "| %03d | %s | %s | %d | %d | %s |\n" % [e.n, e.title, _ways(Clues.ENDINGS[e.id][1]) if e.id != "nothingleft" else "every other ending", _ending_depth(e.id), _facts[e.id].steps, Clues.ENDINGS[e.id][0]]
	return out + _loose_ends(used)


static func _arrows(to: String, ways: Array) -> String:
	var out := ""
	for i in ways.size():
		for need: String in ways[i]:
			out += "  %s -->%s %s\n" % [need, "|%d|" % (i + 1) if ways.size() > 1 else "", to]
	return out


static func _ways(ways: Array) -> String:
	var said: Array = ways.filter(func(w): return not w.is_empty()).map(func(w): return " + ".join(w))
	return " **or** ".join(said) if said else "nothing"


func _loose_ends(used: Dictionary) -> String:
	var name := func(id: String) -> String: return "%03d %s" % [Book.BY_ID[id].n, Book.BY_ID[id].title]
	var out := "\n## Loose ends\n\n**How deep the endings are** (things to find first, one after the other, plus the ending itself)\n\n| Depth | Endings |\n|---|---|\n"
	var by_depth := {}
	for e: Dictionary in Book.LIST:
		var n := _ending_depth(e.id)
		by_depth[n] = by_depth.get(n, 0) + 1
	var keys: Array = by_depth.keys()
	keys.sort()
	for n in keys:
		out += "| %d | %d |\n" % [n, by_depth[n]]
	out += "\n**How fair they are**\n\n| | Endings |\n|---|---|\n"
	for kind: String in ["shown", "nudge", "outside", "luck", "none"]:
		out += "| %s | %d |\n" % [kind, Clues.ENDINGS.values().filter(func(e): return e[0] == kind).size()]
	out += "\n**Endings nobody could plausibly find without paying for the hint**\n\n"
	for id: String in Clues.ENDINGS:
		if Clues.ENDINGS[id][0] == "none":
			out += "- %s: %s\n" % [name.call(id), Clues.ENDINGS[id][2]]
	out += "\n**Endings that need something you already know from outside the game**\n\n"
	for id: String in Clues.ENDINGS:
		if Clues.ENDINGS[id][0] == "outside":
			out += "- %s%s\n" % [name.call(id), ": " + Clues.ENDINGS[id][2] if Clues.ENDINGS[id][2] else ""]
	out += "\n**Objects that matter to one ending only**\n\n"
	for id: String in Clues.NODES:
		if Clues.NODES[id][0] == "item" and used[id].size() == 1:
			out += "- %s: %s\n" % [Codes_.ITEMS[id].name, name.call(used[id][0])]
	out += "\n**Dead ends: things to find that no ending needs**\n\n"
	for id: String in Clues.NODES:
		if used[id].is_empty():
			out += "- `%s`: %s (%s)\n" % [id, Clues.NODES[id][1], Clues.NODES[id][2]]
	out += "\n**Writing under the violet lamp that leads nowhere, on purpose:** WHO IS THIS SIGN FOR and *it is a different room every time* (door), *stop looking up here and go to sleep* (ceiling), *nobody ever comes back for their coat* (lift), *knock harder than that* (window), *the paper is not blank* (north wall), *it stands where you stood* (south wall), and one set of bare footprints from the door to the lift. *fingers fade. brightest = first* (desk) explains the keypad. These are placed in `game/view/ink.gd` and drawn in `art/uvprints.py`; only some of them are in `Texts.UV`.\n"
	return out
