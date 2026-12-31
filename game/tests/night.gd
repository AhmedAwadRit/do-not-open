extends Node
## One whole night with the covers on, played in the real game with a mouse, two feet and the F key: night_plan.gd says what is done.
## It walks (and can get stuck), turns, points, and clicks only what the pointer says it is on. What it could not do is printed with "!!".
## bash tools/gd.sh --resolution 1280x720 --windowed res://tests/night.tscn -- --fresh [out=DIR]
const Plan := preload("res://tests/night_plan.gd")
const STEP := 0.15
var m: Node
var g: GameRules
var out := ""
var bad := 0
var clicks := 0
var feet: Array[Vector3] = []
var metres := 0.0
var talk := [] ## [when it began, how long, who, text]
var over_talk := 0

func _ready() -> void:
	Store.ephemeral = true
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(0); g = m.g; await sec(0.4)
	g.said.connect(_heard); g.save.seen_intro = true; g.reset(); m.title.leave(); m.begin(); await sec(0.5); _stand()
	var from := Time.get_ticks_msec(); var n := 0
	for part: Array in Plan.PLAN:
		print("== ", part[0], "   ", g.clock()); n += 1
		for step: String in Walkthroughs._spell(part[1], g):
			if g.state.over: break
			await _step(step)
		if part.size() > 2:
			await sec(1.5); var p: float = g.state.panels[part[2]]
			if p < 1.0: wrong(part[0], "the cover %s stands at %.2f" % [part[2], p])
			elif m.room.desk.pose.get(part[2], 0.0) < 0.98: wrong(part[0], "the cover %s is open and is drawn at %.2f" % [part[2], m.room.desk.pose.get(part[2], 0.0)])
		shot("n%02d" % n)
	await till(func() -> bool: return m.mode == m.CARD, 60.0); await sec(1.0); shot("n_end")
	print("covers open or ajar at the end: ", g.state.panels.keys().filter(func(k: String) -> bool: return g.state.panels[k] > 0.0).size(), " of 10")
	print("NIGHT %s  ended as %s at %s, %d clicks, %d metres on foot, %d strikes, %d wrong codes, %d lines spoken, %d of them over another, %d s" % ["ALL GOOD" if bad == 0 and g.state.over else "%d BAD" % bad, g.state.over, g.clock(), clicks, metres, g.state.strikes, g.state.errors, talk.size(), over_talk, (Time.get_ticks_msec() - from) / 1000])
	get_tree().quit(bad)

func _heard(who: String, text: String, dur: float) -> void:
	var now: float = g.state.real
	if not talk.is_empty() and now < talk[-1][0] + minf(talk[-1][1], 1.2) and talk[-1][2] != who: over_talk += 1; print("      over each other: ", talk[-1][3].left(50), " / ", text.left(50))
	talk.append([now, dur, who, text]); print("      %s  %s: %s" % [g.clock(), who, text.left(100).replace("\n", " ")])

# ------------------------------------------------------------------ one step of the plan
func _step(step: String) -> void:
	var verb := step.get_slice(" ", 0); var rest := step.substr(verb.length() + 1)
	if verb != "pick" and verb != "until": await _clear()
	if g.state.over: return
	match verb:
		"do": await _do(rest)
		"wait": await sec(rest.to_float())
		"pick": await _pick(rest)
		"until": await _until(rest.to_float())
		_: wrong(step, "no such word")

## Papers are put down and questions answered before the next thing is done.
func _clear() -> void:
	for i in 6:
		if g.state.reading != null: await sec(0.6); button(MOUSE_BUTTON_RIGHT); await sec(0.3)
		elif g.state.menu != null: print("      asked: ", g.state.menu.text.left(70).replace("\n", " ")); await _pick("")
		else: return

func _pick(text: String) -> void:
	await till(func() -> bool: return g.state.menu != null, 3.0)
	if g.state.menu == null: return wrong("pick " + text, "nobody asks anything")
	await sec(0.5); var list: Array = g.state.menu.choices; var i := 0
	while i < list.size() and text != "" and not list[i].t.contains(text): i += 1
	if i == list.size(): return wrong("pick " + text, "not among " + " | ".join(list.map(func(c: Dictionary) -> String: return c.t)))
	if m.ui.menu_rects.size() <= i: return wrong("pick " + text, "the answer is not on the screen")
	var sz := get_viewport().get_visible_rect().size; await _aim(m.ui.menu_rects[i].get_center() / m.ui.pad.size); await sec(0.1)
	if m.ui.hover != i: return wrong("pick " + text, "the pointer is on answer %d, not %d (%v)" % [m.ui.hover, i, sz])
	await click()

func _until(minute: float) -> void:
	while g.state.t < minute and not g.state.over: await _clear(); await sec(0.5); motion(Vector2(2, 0)); motion(Vector2(-2, 0))

func _do(rest: String) -> void:
	var w := rest.split(" "); var spot := w[0]; var part := w[1] if w.size() == 2 else ""; var want: Variant = w[2] if w.size() == 3 and w[2] != "none" else null
	if spot == "flashlight": key(KEY_F); await sec(0.15); return
	if part == "": await _hold(want)
	if not g.visible(spot): await sec(1.0)
	if not g.visible(spot): return wrong(rest, "it is not there")
	match spot:
		"radio":
			if m.you.focus_id != "radio": if not await _point(spot, "", rest): return
			if m.you.focus_id != "radio": await click(); await sec(0.9)
			if part == "power": await _aim(Vector2(0.5, 0.5)); await _in_view(spot, ""); await click(); return
			for i in 400:
				if absf(g.state.radio.f - part.to_float()) < 0.05: break
				button(MOUSE_BUTTON_WHEEL_UP if g.state.radio.f < part.to_float() else MOUSE_BUTTON_WHEEL_DOWN); await get_tree().process_frame
			if absf(g.state.radio.f - part.to_float()) > 0.05: wrong(rest, "the needle stays at %.1f" % g.state.radio.f)
			return
		"pattern":
			var dots := part.split(",")
			if not await _point(spot, dots[0], rest): return
			button(MOUSE_BUTTON_LEFT); clicks += 1
			for d in dots.slice(1): await _in_view(spot, d); await sec(0.15)
			var got: Array = m.held_btn.get("dots", []); button(MOUSE_BUTTON_LEFT, false); await sec(0.3)
			if got.size() != dots.size(): wrong(rest, "drawn %s" % [got])
			return
	if await _point(spot, part, rest): await click(); await sec(0.25)

func _hold(want: Variant) -> void:
	for i in 14:
		if g.state.held == want: return
		if m.you.focus_id != "": await _leave()
		button(MOUSE_BUTTON_WHEEL_DOWN); await sec(0.05)
	wrong("hold %s" % str(want), "carrying %s, in the hand %s" % [g.state.inv, g.state.held])

# ------------------------------------------------------------------ eyes, feet and finger
## Get the pointer onto this part. From where we are if that will do, else walk.
func _point(spot: String, part: String, step: String) -> bool:
	if m.you.focus_id != "":
		if m.you.focus_id == spot or spot.begins_with("pn_"): if await _in_view(spot, part): return true
		await _leave()
	if g.state.sitting: motion(Vector2(3, 0))
	var here: Vector3 = m.you.position
	for how in 3:
		var best := _where(spot, part, here if how == 0 else Vector3.INF, how)
		if best.is_empty() and how == 0: await sec(1.2); best = _where(spot, part, here, 0) # covers take their time
		if best.is_empty(): continue
		if best.stand.distance_to(m.you.position) > 0.10:
			if not await _walk(best.stand): print("      stuck on the way to %s at %.2v" % [step, m.you.position]); here = m.you.position; continue
		await _turn(best.at); await sec(0.12)
		if _on(spot, part): return true
		for t: Vector3 in _points(spot, part): await _turn(t); await sec(0.08); if _on(spot, part): return true
	# too small from here: lean in first
	if part != "" and (Player.VIEWS.has(spot) or Player.DESK.has(spot)):
		var near := _where(spot, "", m.you.position, 1)
		if not near.is_empty() and await _walk(near.stand): await _turn(near.at); await sec(0.12); await click(); await sec(0.8); if await _in_view(spot, part): return true
	wrong(step, "cannot be pointed at; the pointer is on %s %s, standing at %.2v" % [m.hover.get("id"), m.hover.get("arg"), m.you.position]); return false

func _on(spot: String, part: String) -> bool: return m.hover.get("id") == spot and m.hover.get("near", false) and (part == "" or str(m.hover.arg) == part or part == "-1" and str(m.hover.arg) == "-1")

## Leaning in, the pointer moves over a picture that stands still.
func _in_view(spot: String, part: String) -> bool:
	if m.you.focus_id == "":
		for t: Vector3 in _points(spot, part): await _turn(t); await sec(0.08); if _on(spot, part): return true
		return false
	for t: Vector3 in _points(spot, part):
		var p: Vector2 = m.you.cam.unproject_position(t) / get_viewport().get_visible_rect().size
		if m.you.cam.is_position_behind(t) or p.x < 0.01 or p.y < 0.01 or p.x > 0.99 or p.y > 0.99: continue
		await _aim(p); await sec(0.08)
		if _on(spot, part): return true
	return false

func _areas(spot: String, part: String) -> Array: return m.room.spot_areas.get(spot, []).filter(func(a: Area3D) -> bool: return a.collision_layer != 0 and (part == "" or a.has_meta("arg") and str(a.get_meta("arg")) == part))
func _points(spot: String, part: String) -> Array[Vector3]:
	var r: Array[Vector3] = []
	for a: Area3D in _areas(spot, part):
		var cs: CollisionShape3D = a.get_child(0)
		for o: Vector3 in [Vector3.ZERO, Vector3(0.3, 0, 0), Vector3(-0.3, 0, 0), Vector3(0, 0.3, 0), Vector3(0, -0.3, 0), Vector3(0, 0, 0.3), Vector3(0, 0, -0.3)]: r.append(cs.global_transform * (cs.shape.size * o))
	return r

## A place to stand from which the pointer would be on it, nearest to us first. skip: how many of them did not do.
func _where(spot: String, part: String, first: Vector3, skip: int) -> Dictionary:
	var me: Vector3 = m.you.position; var was: Transform3D = m.you.cam.global_transform; var aim: Vector2 = m.aim; var found := {}
	var from := feet.duplicate(); from.sort_custom(func(p: Vector3, q: Vector3) -> bool: return p.distance_squared_to(me) < q.distance_squared_to(me))
	if first != Vector3.INF: from.push_front(first)
	m.you.aim = Vector2(0.5, 0.5); var left := skip
	for p: Vector3 in from:
		for t: Vector3 in _points(spot, part):
			var eye := p + Vector3(0, m.you.eye, 0); var d := t - eye
			if Vector2(d.x, d.z).length() > 1.7 or absf(d.normalized().y) > 0.985: continue
			m.you.cam.global_transform = Transform3D(Basis.looking_at(d), eye); var h: Dictionary = m.you.pick()
			if h.get("id") == spot and h.near and (part == "" or str(h.arg) == part): found = {stand = p, at = t}; break
		if not found.is_empty():
			if left <= 0: break
			left -= 1; found = {}
	m.you.cam.global_transform = was; m.you.aim = aim; return found

func _stand() -> void:
	var q := PhysicsShapeQueryParameters3D.new(); var c := CylinderShape3D.new(); c.radius = 0.21; c.height = 1.2; q.shape = c; q.collision_mask = Room.L_WORLD; var space: PhysicsDirectSpaceState3D = m.room.get_world_3d().direct_space_state
	for i in 27:
		for j in 26:
			var p := Vector3(-1.95 + i * STEP, 0, -1.9 + j * STEP); q.transform = Transform3D(Basis(), p + Vector3(0, 0.75, 0))
			if p.z <= 1.86 and space.intersect_shape(q, 1).is_empty(): feet.append(p)

## On foot, round what stands in the way: the shortest way over the places where one fits.
func _walk(to: Vector3) -> bool:
	if m.you.focus_id != "": await _leave()
	if to.distance_to(m.you.position) < 0.10: return true
	var net := AStar3D.new()
	for i in feet.size(): net.add_point(i, feet[i])
	for i in feet.size(): for j in range(i + 1, feet.size()): if feet[i].distance_to(feet[j]) < STEP * 1.5: net.connect_points(i, j)
	var way: Array[Vector3] = []; for p: Vector3 in net.get_point_path(net.get_closest_point(m.you.position), net.get_closest_point(to)): way.append(p)
	if way.is_empty(): return false
	way.append(to)
	while way.size() > 2 and way[0].distance_to(m.you.position) < 0.2: way.pop_front()
	for p: Vector3 in way:
		var still := 0.0; var last: Vector3 = m.you.position
		while Vector2(p.x - m.you.position.x, p.z - m.you.position.z).length() > (0.09 if p == to else 0.14):
			await _turn(Vector3(p.x, m.you.eye, p.z)); Input.action_press("forward"); await get_tree().process_frame
			var d: float = last.distance_to(m.you.position); metres += d; last = m.you.position; still = still + get_process_delta_time() if d < 0.002 else 0.0
			if still > 1.0 or g.state.over: Input.action_release("forward"); return false
	Input.action_release("forward"); await sec(0.25); return true

func _turn(at: Vector3) -> void:
	for i in 3:
		var d: Vector3 = at - m.you.cam.global_position; var yaw := atan2(-d.x, -d.z); var pitch := clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.45, 1.45); var k: float = 0.0021 * m.you.sens
		motion(Vector2(-wrapf(yaw - m.you.yaw, -PI, PI) / k, -(pitch - m.you.pitch) / k)); await get_tree().process_frame
func _aim(p: Vector2) -> void: motion((p - m.aim) * get_viewport().get_visible_rect().size / 0.9); await get_tree().process_frame; await get_tree().process_frame
func _leave() -> void: button(MOUSE_BUTTON_RIGHT); await sec(0.7)
func click() -> void: clicks += 1; button(MOUSE_BUTTON_LEFT); await sec(0.06); button(MOUSE_BUTTON_LEFT, false); await sec(0.12)

# ------------------------------------------------------------------ events, as the window would send them
func send(e: InputEvent) -> void: e.set_meta("test", true); m._input(e)
func motion(by: Vector2) -> void: var e := InputEventMouseMotion.new(); e.relative = by; send(e)
func button(which: MouseButton, down := true) -> void: var e := InputEventMouseButton.new(); e.button_index = which; e.pressed = down; send(e)
func key(c: Key) -> void: for down in [true, false]: var e := InputEventKey.new(); e.physical_keycode = c; e.keycode = c; e.pressed = down; send(e)

func wrong(what: String, why: String) -> void: bad += 1; print("  !!  ", g.clock(), "  ", what, ": ", why); shot("n_bad_%d" % bad)
func till(done: Callable, most: float) -> void:
	var t := 0.0
	while t < most and not done.call(): await sec(0.1); t += 0.1
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func shot(n: String) -> void: if out: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(out + "/" + n + ".jpg", 0.9)
