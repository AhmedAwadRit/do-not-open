extends SceneTree
var p: Person
var last := {}
var s := []
var rows := []
var sup := []
func look(d: float, tag: String) -> void:
	var slow := INF
	for h: String in ["l", "r"]:
		var low := INF; var sp := INF
		for b: String in ["foot_", "ball_"]:
			var w := p.bone_at(b + h); var y := w.y - (0.07 if b == "foot_" else 0.028); var kk := b + h
			if last.has(kk) and y < 0.03: sp = minf(sp, Vector2(w.x - last[kk].x, w.z - last[kk].z).length() / d)
			last[kk] = w; low = minf(low, y)
		if low < 0.012 and sp < INF: s.append(sp)
		if low < 0.02: slow = minf(slow, sp)
		rows.append("%s %s low %.3f sp %.2f" % [tag, h, low, sp if sp < INF else -1.0])
	if slow < INF: sup.append(slow)
func say(n: String) -> void:
	sup.sort(); if sup.size(): print("support %-14s mean %.3f  median %.3f  95%% %.3f  worst %.3f  (%d)" % [n, sup.reduce(func(a, b): return a + b) / sup.size(), sup[sup.size() / 2], sup[int(sup.size() * 0.95)], sup[-1], sup.size()])
	sup.clear()
	s.sort(); if s.size(): print("feet  %-14s mean %.3f  median %.3f  95%% %.3f  worst %.3f  (%d)" % [n, s.reduce(func(a, b): return a + b) / s.size(), s[s.size() / 2], s[int(s.size() * 0.95)], s[-1], s.size()])
	s.clear()
func _initialize() -> void: go()
func go() -> void:
	p = Person.new(); root.add_child(p); p.build("guard"); p.auto = false; var d := 1.0 / 60.0
	for i in 60: await process_frame
	for i in 120: p.position += Vector3(0, 0, 1.3) * d; p.drive(Vector3(0, 0, 1.3), 0.0, 0.0, d); await process_frame; if i > 30: look(d, "drive")
	say("driven 1.3"); print("\n".join(rows.slice(40, 80))); rows.clear()
	p.place(Vector3(-1.4, 0, -0.8), 0.0); p.auto = true; last.clear(); await process_frame
	for q: Array in [[Vector3(0.6, 0, -0.8), 1.2, INF, "", 0.0], [Vector3(0.6, 0, 0.7), 1.0, 0.0, "", 0.0], [Vector3(0.25, 0, 0.7), 1.0, 0.0, "", 0.0], [Vector3(0.25, 0, -0.2), 0.8, 0.0, "back", 0.0], [Vector3(-1.2, 0, 0.6), 1.0, 0.5, "", 3.0]]:
		var on := [true]; var n := 0; p.arrived.connect(func(): on[0] = false, CONNECT_ONE_SHOT); p.walk_to(q[0], q[1], q[2], q[3], q[4])
		while on[0] and n < 700: await process_frame; n += 1; look(root.get_process_delta_time(), "to")
		if q[3] == "" and q[2] == INF: print("\n".join(rows.slice(60, 140)))
		say("to %s %s" % [q[0], q[3]])
	print("feet done"); quit()
