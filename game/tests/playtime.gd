extends SceneTree
## How long the endings take somebody who knows the way, from the walkthroughs. Not a measurement of a person.
## godot --headless --path game --script res://tests/playtime.gd [-- list] [-- --panels]
##
## What the rules make you wait is exact. The rest is these guesses, in seconds:
const MOVE := 3.0 ## turn, walk and point at another thing. The room is four metres across
const AGAIN := 0.6 ## the same thing once more, or the next key
const WORDS := 3.5 ## words a second, for menus you have to read before you choose and for the report at the end
const SCENE := 12.0 ## from the end of the night to the report

const Rules := preload("res://core/game.gd")
const Book := preload("res://core/endings.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Texts_ := preload("res://core/texts.gd")
const Documents_ := preload("res://core/documents.gd")

var _waited := 0.0


func _initialize() -> void:
	var rows := []
	var sum := {wait = 0.0, hands = 0.0, read = 0.0}
	for e: Dictionary in Book.LIST:
		if e.id == "nothingleft":
			continue
		var t := _time(e)
		rows.append([t.wait + t.hands + t.read + SCENE, e, t])
		for k: String in sum:
			sum[k] += t[k]
	rows.sort_custom(func(a, b): return a[0] < b[0])
	if OS.get_cmdline_user_args().has("list"):
		for r: Array in rows:
			print("%6.0f s  wait %4.0f  hands %4.0f  read %3.0f  %03d %s" % [r[0], r[2].wait, r[2].hands, r[2].read, r[1].n, r[1].title])
	var total: float = rows.reduce(func(n, r): return n + r[0], 0.0)
	print("PLAYTIME %d endings, one after the other, by somebody who knows every one (desk %s)" % [rows.size(), "with covers" if Rules.panels_wanted() else "without covers"])
	print("  shortest %.0f s, middle %.0f s, longest %.0f s (%s)" % [rows[0][0], rows[rows.size() / 2][0], rows[-1][0], rows[-1][1].title])
	print("  waiting for the rules %.1f h, hands %.1f h, reading %.1f h, last scenes %.1f h, together %.1f h" % [sum.wait / 3600, sum.hands / 3600, sum.read / 3600, SCENE * rows.size() / 3600, total / 3600])
	var words := _words(str(Texts_.DOCS)) + _words(str(Texts_.MAILS)) + _words(str(Texts_.LETTERS))
	print("  papers, mails and letters: %d words, %.0f minutes. With covers %d words more" % [words, words / WORDS / 60, _words(str(Documents_.DOCS)) + _words(str(Documents_.MAILS))])
	print("  A whole night, standing: %.0f minutes. Sitting: %.0f seconds and the interruptions" % [Rules.SHIFT_END / Rules.MIN_PER_SEC / 60, Rules.SHIFT_END / Rules.WAIT_MIN_PER_SEC])
	print("  Finding them out for yourself is not in here, and nothing in the rules can tell how long that takes.")
	quit()


static func _words(text: String) -> int:
	return text.split(" ", false).size()


func _time(e: Dictionary) -> Dictionary:
	var g = Rules.new()
	var out := {wait = 0.0, hands = 0.0, read = _words(e.text + e.title) / WORDS}
	g.start()
	g.tick(Walks.lead_in(e.id))
	out.wait = g.state.real
	var last := ""
	for step in Walks.compile(e.id, g):
		if g.state.over and step.verb != "start":
			break
		if step.verb == "pick" and g.state.menu != null:
			out.read += _words(g.state.menu.text + " " + " ".join(g.state.menu.choices.map(func(c): return c.t))) / WORDS
		var from: float = g.state.real
		var bad: String = step.run.call()
		if bad != "":
			print("  ", e.id, " at ", step.label, ": ", bad)
		out.wait += maxf(0.0, g.state.real - from) + (step.rest.to_float() if step.verb == "away" else 0.0)
		if step.verb in ["do", "self", "press", "pick", "term"]:
			var at: String = step.rest.get_slice(" ", 0) if step.verb == "do" else step.verb
			out.hands += AGAIN if at == last or step.verb == "pick" else MOVE
			last = at
			if step.verb == "term":
				out.hands += step.rest.length() * 0.2
	return out
