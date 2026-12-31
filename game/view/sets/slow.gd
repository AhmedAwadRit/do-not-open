extends SceneTree
## Which pieces are slow to make: every line of a place timed on its own. bash tools/gd.sh --headless --script res://view/sets/slow.gd -- kind kind
func _init() -> void: go.call_deferred()
func go() -> void:
	var g := GameRules.new(); g.reset(); var room := Room.new(); root.add_child(room); room.build(g); await process_frame
	for k: String in ["guard", "guard", "other", "relief", "auditor", "robe", "guest_1", "guest_1"]:
		var c := Chamber.new(); c.room = room; root.add_child(c); var p := Place.new(c); var t := Time.get_ticks_usec(); var o := p.who(k, Vector3.ZERO); var a := Time.get_ticks_usec() - t; t = Time.get_ticks_usec(); o = p.who(k, Vector3.ZERO, 0, "", 1.0, true); print("@ %s near %.1f ms, far %.1f ms" % [k, a / 1000.0, (Time.get_ticks_usec() - t) / 1000.0]); c.free(); await process_frame
	for n in ["shell", "papers", "console", "monitor", "north", "cabinet", "east", "west", "door"]: var t := Time.get_ticks_usec(); var d: Node = room.get_node("A_" + n).duplicate(); print("@ copy of %s %.1f ms, %d nodes" % [n, (Time.get_ticks_usec() - t) / 1000.0, d.find_children("*", "", true, false).size()]); d.free()
	for kind: String in (OS.get_cmdline_user_args() if OS.get_cmdline_user_args() else Chamber.kinds()):
		for n in 2:
			var c := Chamber.new(); c.room = room; root.add_child(c); c.steps = []; c.build_slowly(kind, room, 0.001)
			while not c.made: await process_frame
			if n: print("@@ ", kind, "  ", " ".join(c.steps.map(func(q: int) -> String: return "%.1f" % (q / 1000.0))))
			c.free(); await process_frame
	if Chamber.props: Chamber.props.free(); Chamber.props = null
	Chamber.mats.clear(); Mats.cache.clear(); room.free(); quit(0)
