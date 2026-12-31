extends SceneTree
## Sorts every ending by what a player has to do for it: bash tools/gd.sh --headless --script res://tests/routes.gd [-- list]
## Counts the deeds of its walkthrough (the same thing done again counts once), the places, the things carried, and whether a number, shape or word must be known.
const Walks := preload("res://core/walkthroughs.gd")
const Rules := preload("res://core/game.gd")
const Book := preload("res://core/endings.gd")
const KNOW := ["key", "draw", "dial", "matrix", "roman", "year", "colour", "vend", "term", "flash"]

func _init() -> void:
	var kinds := {}; var rows := []; var shapes := {}
	for e: Dictionary in Book.LIST:
		var script: String = Walks.LIST[e.id]; var deeds := {}; var spots := {}; var know := 0; var waits := 0.0; var shape := []
		for step in script.split("; ", false):
			var v := step.get_slice(" ", 0); var rest := step.substr(v.length() + 1)
			if v == "wait": waits += rest.to_float(); continue
			if v in ["fast", "close", "start", "until"]: continue
			deeds[step] = true; shape.append(v)
			if v in KNOW: know += 1; spots[v] = true
			elif v == "do": spots[rest.get_slice(" ", 0)] = true
		var g = Rules.new({}, true); g.start(); var covers: Array = Walks.covers(script, g); var n := deeds.size() + covers.size() * 2
		var kind := "1 at once" if n <= 1 else "2 short" if n <= 3 else "3 several steps" if n <= 6 else "4 linked" if n <= 12 else "5 long"
		kinds[kind] = kinds.get(kind, 0) + 1; rows.append([kind, e.id, n, spots.size(), know, int(waits), covers])
		var s := " ".join(shape); shapes[s] = shapes.get(s, []) + [e.id]
	for k in ["1 at once", "2 short", "3 several steps", "4 linked", "5 long"]: print("%-16s %3d  %2d%%  %s" % [k, kinds.get(k, 0), roundi(100.0 * kinds.get(k, 0) / rows.size()), " ".join(rows.filter(func(r): return r[0] == k).map(func(r): return r[1]))])
	if OS.get_cmdline_user_args().has("list"):
		for r in rows: print("%-16s %-14s deeds %2d places %2d known %d waits %3d covers %s" % r)
	print("same shape: ", "; ".join(shapes.keys().filter(func(s): return shapes[s].size() > 3).map(func(s): return "%s x%d" % [s, shapes[s].size()])))
	quit()
