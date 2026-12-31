extends SceneTree
## Sorts every ending by what a player has to do for it: bash tools/gd.sh --headless --script res://tests/routes.gd [-- list]
## Counts the deeds of its walkthrough (the same thing done again counts once) and what has to be found out first, by the cheapest way in clues.gd.
const Walks := preload("res://core/walkthroughs.gd")
const Rules := preload("res://core/game.gd")
const Book := preload("res://core/endings.gd")
const PART_OF_IT := ["Take", "Sit", "Spin", "Wind", "cushion", "Reach", "Please", "Take the battery"] ## the menu that only asks "what with it?"
const Clues := preload("res://tests/clues.gd")
const KNOW := ["key", "draw", "dial", "matrix", "roman", "year", "colour", "vend", "term", "flash"]

static var nodes: Dictionary = Clues.NODES.merged(Clues.LATER_NODES).merged(Clues.MACHINE_NODES)


## What has to be found out, and what has to be got hold of only to find it out. Things the walkthrough does itself are not in here.
static func _learn(needs: Array, inside: bool, seen: Dictionary) -> Dictionary:
	for id: String in needs:
		if seen.has(id): continue
		var n: Array = nodes[id]; var fact: bool = n[0] == "fact"
		if fact or inside: seen[id] = true
		var best = null
		for way: Array in n[3]:
			var got := _learn(way, inside or fact, seen.duplicate())
			if best == null or got.size() < best.size(): best = got
		if best != null: seen = best
	return seen


static func _first_time(id: String) -> int:
	var ways: Array = Clues.DEEPER.get(id, Clues.ENDINGS[id][1] + (Clues.LATER[id][1] if Clues.LATER.has(id) else []))
	if Clues.ENDINGS[id][0] in ["none", "luck", "outside"] and Clues.LATER.has(id) and not Clues.DEEPER.has(id): ways = Clues.LATER[id][1]
	return ways.map(func(w): return _learn(w, false, {}).size()).min()


func _init() -> void:
	var kinds := {}; var rows := []; var shapes := {}
	for e: Dictionary in Book.LIST:
		var script: String = Walks.LIST[e.id]; var deeds := {}; var spots := {}; var know := 0; var waits := 0.0; var hours := 0; var shape := []
		for step in script.split("; ", false):
			var v := step.get_slice(" ", 0); var rest := step.substr(v.length() + 1)
			if v == "wait": waits += rest.to_float(); continue
			if v == "until": hours += 1; continue
			if v in ["fast", "close", "start"] or v == "pick" and rest in PART_OF_IT: continue
			deeds["%d %s" % [hours, step]] = true; shape.append(v) # the same thing at another hour is another deed
			if step == "colour ok": deeds.round_two = true; deeds.round_six = true
			if v in KNOW: know += 1; spots[v] = true
			elif v == "do": spots[rest.get_slice(" ", 0)] = true
		var g = Rules.new({}, true); g.start(); var covers: Array = Walks.covers(script, g); var learn := _first_time(e.id); var n := deeds.size() + covers.size() * 2 + learn
		if e.id == "nothingleft": n = 155
		var kind := "1 at once" if n <= 1 else "2 short" if n <= 3 else "3 several steps" if n <= 6 else "4 linked" if n <= 12 else "5 long"
		kinds[kind] = kinds.get(kind, 0) + 1; rows.append([kind, e.id, n, spots.size(), learn, int(waits), covers])
		var s := " ".join(shape); shapes[s] = shapes.get(s, []) + [e.id]
	for k in ["1 at once", "2 short", "3 several steps", "4 linked", "5 long"]: print("%-16s %3d  %2d%%  %s" % [k, kinds.get(k, 0), roundi(100.0 * kinds.get(k, 0) / rows.size()), " ".join(rows.filter(func(r): return r[0] == k).map(func(r): return r[1]))])
	if OS.get_cmdline_user_args().has("list"):
		for r in rows: print("%-16s %-14s deeds %2d places %2d to find out %d waits %3d covers %s" % r)
	print("same shape: ", "; ".join(shapes.keys().filter(func(s): return shapes[s].size() > 3).map(func(s): return "%s x%d" % [s, shapes[s].size()])))
	quit()
