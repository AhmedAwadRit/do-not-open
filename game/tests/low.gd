extends Node
## Down on your heels: godot --path game res://tests/low.tscn -- --fresh      (walks the real player about, with the keys)
var m: Node
var bad := 0
func check(what: String, ok: bool, more = "") -> void:
	if not ok: bad += 1
	print("%s  %s  %s" % ["ok  " if ok else "FAIL", what, more])
func sec(t: float) -> void: await get_tree().create_timer(t).timeout
func hold(key: String, t: float) -> void: Input.action_press(key); await sec(t); Input.action_release(key); await sec(0.15)
func _ready() -> void:
	Store.ephemeral = true; m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m.title.leave(); m.begin(); await sec(0.8)
	var you: Player = m.you; var s: Dictionary = m.g.state
	you.place(Vector3(-0.10, 0, 0.10), 0.0); await sec(0.3); var p := you.position; await hold("forward", 0.5); var walk := p.distance_to(you.position)
	you.place(Vector3(-0.10, 0, 0.10), 0.0); low(true); var step := 0.0; var last := you.eye; var up := false
	for i in 60: await get_tree().process_frame; step = maxf(step, absf(you.eye - last) / maxf(0.004, get_process_delta_time())); up = up or you.eye > last + 0.0001; last = you.eye
	await sec(0.6)
	check("eyes go down", absf(you.eye - Player.LOW) < 0.02 and you.crouched, "%.2f" % you.eye); check("in one movement", not up and step < 5.0, "fastest %.1f m/s" % step)
	p = you.position; await hold("forward", 0.5); check("slower than walking", p.distance_to(you.position) < walk * 0.7, "%.2f against %.2f m" % [p.distance_to(you.position), walk])
	low(false); await sec(0.6); room_chair(Vector2(1.1, 0.9)); you.place(Vector3(-0.07, 0, -0.70), 0.0); await hold("forward", 1.0); check("standing you stay in front of the desk", you.position.z > -0.90, "z %.2f" % you.position.z)
	low(true); await sec(0.6); await hold("forward", 1.4); check("low you get under it", you.position.z < -1.12, "z %.2f" % you.position.z); check("there is no room to stand", not you.can_stand())
	low(false); await sec(0.8); check("you stay down under the desk", you.crouched and you.eye < 0.70, "eye %.2f" % you.eye)
	await hold("back", 1.6); await sec(0.8); check("and come up by yourself outside", not you.crouched and you.eye > 1.55, "eye %.2f z %.2f" % [you.eye, you.position.z])
	var seen := {}; # the card under the desk: never from above
	for x in [-0.2, 0.0, 0.15, 0.3]:
		for z in [-0.86, -0.6]:
			for q in [0, 1]:
				you.place(Vector3(x, 0, z), 0.0); low(q == 1); await sec(0.7); m.aim = Vector2(0.5, 0.5); you.aim = m.aim
				var to: Vector3 = m.room.n["p_pc_cal@"].global_position - you.cam.global_position; you.yaw = atan2(-to.x, -to.z); you.pitch = atan2(to.y, Vector2(to.x, to.z).length()); await get_tree().process_frame; await get_tree().process_frame
				if you.pick().get("id", "") == "p_pc_cal": seen[q] = seen.get(q, 0) + 1
	check("the card under the desk cannot be found from above", not seen.has(0), str(seen)); check("it can be found from below", seen.get(1, 0) >= 4, str(seen))
	low(false); await sec(0.6); var found := {}; # the safe behind the Founder: only when he has been swung aside
	for x in [0.9, 1.3]:
		for z in [-0.9, -0.6, -0.35, -0.1, 0.2]:
			you.place(Vector3(x, 0, z), -PI / 2)
			for a in 5: for b in 5:
				var aim := Vector3(2.2, 1.40 + 0.09 * b, -0.55 + 0.1 * a) - you.cam.global_position; you.yaw = atan2(-aim.x, -aim.z); you.pitch = atan2(aim.y, Vector2(aim.x, aim.z).length()); await get_tree().process_frame; found[you.pick().get("id", "")] = true
	check("nobody finds the safe through the Founder", not found.has("safe") and found.has("painting"), str(found.keys()))
	for what in [["sitting", true, false], ["hiding", true, false], ["small", true, false]]:
		you.place(Vector3(-0.1, 0, 0.1), 0.0); low(true); await sec(0.5); s[what[0]] = what[1]; await sec(0.2); low(true); await sec(0.2); check("not while " + what[0], not you.crouched); s[what[0]] = what[2]; await sec(0.2)
	you.place(Vector3(-0.1, 0, 0.1), 0.0); low(true); await sec(0.6); m.g.end("ow"); await sec(1.0); check("not in an ending", not you.crouched, m.g.state.over)
	print("LOW ", "PASS" if bad == 0 else "FAIL %d" % bad); get_tree().quit(bad)
## the key belongs to main.gd, which remembers what was asked for
func low(on: bool) -> void:
	if "low" in m: m.low = on
	m.you.crouch(on)
func room_chair(at: Vector2) -> void: m.room.k.chair = at
