extends SceneTree
## Only the walkthroughs, each on a new save: quick to run while the puzzles are being changed. "-- id id" for some of them.

const Rules := preload("res://core/game.gd")
const Walks := preload("res://core/walkthroughs.gd")
const Book := preload("res://core/endings.gd")


func _initialize() -> void:
	var only := OS.get_cmdline_user_args()
	var bad := 0
	var n := 0
	for e: Dictionary in Book.LIST:
		if not only.is_empty() and not e.id in only:
			continue
		var g = Rules.new({}, true)
		g.now = func(): return {year = 2026, hour = 14, minute = 37}
		var heard := []
		g.said.connect(func(who, text, _d): heard.append(who + ": " + text))
		n += 1
		var got: String = Walks.play(e.id, g)
		if got != e.id:
			bad += 1
			print("FAILED %s: %s | %s" % [e.id, got, " / ".join(heard.slice(-3))])
		elif not only.is_empty():
			print("\n".join(heard))
	print("WALKS %s %d/%d" % ["PASS" if bad == 0 else "FAIL", n - bad, n])
	quit(0 if bad == 0 else 1)
