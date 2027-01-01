## Tests view/pace.gd against made-up cards: godot --headless --script res://tests/pace.gd
extends SceneTree
func _init() -> void:
	var P := preload("res://view/pace.gd"); var bad := 0
	for c: Array in [["fast card", 6.0, 1, 0], ["just right", 14.0, 1, 0], ["a bit slow", 20.0, 1, 0], ["High on a middling card", 30.0, 2, 0], ["hopeless", 90.0, 3, 0], ["thirty is enough", 24.0, 2, 30]]:
		var p = P.new(); var changes := 0; var last := 0.0; var t := 0.0; var cost := 0.0
		while t < 120.0:
			cost = float(c[1]) * (0.25 + 0.75 * p.factor() * p.factor()) # a quarter of the work does not depend on the size
			if p.judge(cost * (1.06 if int(t * 7.0) % 3 == 0 else 0.98), 1.0 / 60.0, c[2], c[3]): changes += 1; last = t
			t += 1.0 / 60.0
		var want: float = maxf(P.WANT[c[2]], 900.0 / c[3] if c[3] else 0.0); var ok: bool = (cost <= want * 1.15 or p.step == P.STEPS.size() - 1) and changes <= 5 and last < 15.0
		if c[1] < want and p.step != 0: ok = false
		if not ok: bad += 1
		print("%s  %-24s %4.0f ms -> step %d, %.1f ms, %d changes, the last after %.1f s" % ["ok  " if ok else "BAD ", c[0], c[1], p.step, cost, changes, last])
	var q = P.new(); q.step = 3; var tt := 0.0; while tt < 60.0: q.judge(5.0, 1.0 / 60.0, 1); tt += 1.0 / 60.0
	if q.step != 0: bad += 1
	# a card that tells nothing (some Macs): only the clock, which the screen rounds up to the next sixtieth
	for c: Array in [["silent, fast", 6.0, 1, 0, 0], ["silent, just right", 15.0, 1, 0, 0], ["silent, slow", 26.0, 1, 0, -1], ["silent, hopeless", 90.0, 2, 0, 4], ["silent, thirty asked for", 24.0, 2, 30, 0]]:
		var p = P.new(); var changes := 0; var t := 0.0; var up := 0; var dt := 0.0166
		while t < 600.0:
			var cost: float = float(c[1]) * (0.25 + 0.75 * p.factor() * p.factor()); dt = ceilf(cost / 16.67) / 60.0; if c[3]: dt = maxf(dt, 1.0 / c[3])
			var old: int = p.step
			if p.tick(dt, c[2], c[3]): changes += 1; up += int(p.step < old)
			t += dt
		var ok: bool = (p.step == c[4] if c[4] >= 0 else p.step in [1, 2, 3]) and up <= 6
		if not ok: bad += 1
		print("%s  %-24s %4.0f ms -> step %d, %d changes in ten minutes, %d of them up" % ["ok  " if ok else "BAD ", c[0], c[1], p.step, changes, up])
	print("%s  room again: back to full size in a minute (step %d)" % ["ok  " if q.step == 0 else "BAD ", q.step]); print("PACE %s" % ("PASS" if bad == 0 else "FAIL %d" % bad)); quit(bad)
