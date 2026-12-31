extends SceneTree
## The journal after one career: every page is built at every stage, nothing found is missing, nothing unfound is named.

const Rules := preload("res://core/game.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Book := preload("res://core/endings.gd")
const J := preload("res://core/journal.gd")

var _bad := 0


func _initialize() -> void:
	var g = Rules.new({}, true)
	g.now = func(): return {year = 2026, hour = 14, minute = 37}
	_look(g, "at the start")
	var n := 0
	for e: Dictionary in Book.LIST:
		if e.id == "nothingleft":
			continue
		Walks.play(e.id, g)
		n += 1
		g.save = JSON.parse_string(JSON.stringify(g.save))
		if n % 12 == 0 or n < 6:
			_look(g, "after " + e.id)
	g.start()
	_look(g, "at the end")
	for id: String in J.OBJECTS:
		if J.state_of(g, id) != 4:
			var o: Dictionary = J.OBJECTS[id]
			print("left on %s: %s" % [id, o.finds.filter(func(x): return not g.save.seen.has(x)) + o.ends.filter(func(x): return not g.save.found.has(x))])
	if OS.get_cmdline_user_args().has("print"):
		for section in J.SECTIONS:
			print("==== ", section)
			for p: Dictionary in J.pages(g, section).slice(0, 6):
				print("-- %s [%d] %s" % [p.title, p.state, p.now])
				for l: Dictionary in p.lines.slice(0, 7):
					print("   (%s) %s" % [l.k, l.t])
	for id: String in Book.BY_ID:
		if not J._where.has("ends:" + id):
			_fail("%s belongs to no object" % id)
		if J.LEADS.has(id) != g._Routes.NEEDS.has(id) and not id in ["grievance", "response", "nestedgame"]:
			_fail("%s: a lead without a need, or the other way round" % id)
	for o: String in J.OBJECTS:
		for s: String in J.OBJECTS[o].spots:
			if not g._World.spots.has(s):
				_fail("%s: no such spot: %s" % [o, s])
		for f: String in J.OBJECTS[o].finds:
			if not J.ENTRIES.has(f):
				_fail("%s: no such entry: %s" % [o, f])
		for x: String in J.OBJECTS[o].ends:
			if not Book.BY_ID.has(x):
				_fail("%s: no such ending: %s" % [o, x])
	print("BOOK %s" % ("PASS" if _bad == 0 else "FAIL %d" % _bad))
	quit(0 if _bad == 0 else 1)


func _look(g, when: String) -> void:
	for section in J.SECTIONS:
		for p: Dictionary in J.pages(g, section):
			for l: Dictionary in p.lines:
				if l.k == "hidden" and not str(l.t).is_valid_int():
					_fail("%s, %s: a hidden line says something: %s" % [when, p.title, l.t])
				for e: Dictionary in Book.LIST:
					if l.k != "hidden" and e.title.length() > 9 and l.t.contains(e.title) and not g.save.found.has(e.id):
						_fail("%s, %s names %s" % [when, p.title, e.title])


func _fail(what: String) -> void:
	_bad += 1
	print("FAILED: ", what)
