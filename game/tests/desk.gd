extends Node
## Looks at the desk: every cover shut, ajar and open, and frame by frame while it moves. The real game runs around it.
## bash tools/gd.sh --resolution 1600x900 --windowed res://tests/desk.tscn -- --fresh --panels out=ABS_DIR all=0 view=calm:0,0,0,0.9,42 seq=shape:1:8:roll
## view=NAME:u,v,w,distance,pitch[,yaw[,fov]]   the camera looks at a place on the desk     player=NAME:x,z,yaw,pitch   from where somebody stands
## cover=ID:0|0.12|1   all=0|0.12|1   without movement     seq=ID:TO:FRAMES:NAME   with it, in equal steps      act=SPOT[:ARG]  set=KEY:VALUE  power=0|1  flash=0|1  light=0|1  wait=S  check
var m: Node; var out := "user://shots"; var eye := []
func _ready() -> void:
	Store.ephemeral = true; get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1280, 720)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(3); await get_tree().create_timer(0.4).timeout; m.title.leave(); m.begin(); await get_tree().create_timer(1.0).timeout
	m.ui.pad.visible = false; m.you.rig.visible = true
	if "both" in m.you: m.you.both.visible = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") or not a.contains("="):
			if a == "check": _check()
			if a == "reach": await _reach()
			continue
		var k := a.get_slice("=", 0); var v := a.substr(k.length() + 1); var p := v.split(":")
		match k:
			"out": out = v; DirAccess.make_dir_recursive_absolute(v)
			"view": eye = [p[0], p[1].split_floats(",")]; _look(); await _settle(); await _shoot(p[0])
			"player": var f := p[1].split_floats(","); m.you.place(Vector3(f[0], 0, f[1]), f[2], f[3]); await _settle(); await _shoot(p[0])
			"sit": # from the chair: the real one, with the eyes where the game puts them
				var f := p[1].split_floats(","); m.g.state.sitting = true; m.you.place(m.you.position, f[0], f[1]); await get_tree().create_timer(2.0).timeout; await _shoot(p[0]); m.g.state.sitting = false; await get_tree().create_timer(0.3).timeout
			"cover": m.g.state.panels[p[0]] = p[1].to_float(); m.room.desk.snap(); await _settle(4)
			"all":
				for id: String in Panels.LIST: m.g.state.panels[id] = v.to_float()
				m.room.desk.snap(); await _settle(4)
			"seq": await _sequence(p[0], p[1].to_float(), p[2].to_int(), p[3])
			"act": m.g.act(p[0], null if p.size() < 2 else (p[1].to_float() if p[1].is_valid_float() else p[1])); await _settle()
			"set": m.g.state[p[0]] = str_to_var(p[1]); await _settle(4)
			"ch": m.g.state.ch = v.to_int(); await _settle()
			"power": m.g.state.power.console = v == "1"; await _settle()
			"flash": m.g.state.flash = v == "1"; await _settle()
			"light":
				if (v == "1") != m.g.lights_on(): m.g.act("lightswitch", null)
				await get_tree().create_timer(1.5).timeout
			"wait": await get_tree().create_timer(v.to_float()).timeout
	print("done"); get_tree().quit()

func _look() -> void:
	var f: PackedFloat64Array = eye[1]; var at := Room.desk_at(f[0], f[1], f[2]).origin; var up := deg_to_rad(f[4]); var side := deg_to_rad(f[5]) if f.size() > 5 else 0.0
	m.you.free = true; m.you.cam.fov = f[6] if f.size() > 6 else 40.0; m.you.cam.look_at_from_position(at + Vector3(sin(side) * cos(up), sin(up), cos(side) * cos(up)) * f[3], at)
func _settle(n := 26) -> void: for i in n: await get_tree().process_frame
func _shoot(name_: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/" + name_ + ".png"); print("shot ", name_)

## The game stands still and only the desk goes on, a sixtieth at a time, so that every picture is a moment of the real movement.
func _sequence(id: String, to: float, n: int, name_: String) -> void:
	var d: Desk = m.room.desk; var said := []; var clock := [0.0]; var hear := func(i: String, what: String, _at: Vector3) -> void: said.append("%s %s %.2f" % [i, what, clock[0]])
	d.moment.connect(hear); m.set_process(false); m.g.state.panels[id] = to; d.move(id, to, "hand"); var j: Dictionary = d.jobs.get(id, {T = 0.5, lag = 0.1}); var long: float = j.T + j.lag + (Desk.SCREW_TIME if id == "lid" and to > 0.5 and d.screws < 1.0 else 0.0) * 0.0 + 0.10; var steps := ceili(long * 60.0); var next := 0
	for s in steps + 1:
		if s >= roundi(float(steps) * next / maxf(1.0, n - 1)) and next < n: await _still(); await _shoot("%s_%02d" % [name_, next]); next += 1
		clock[0] += 1.0 / 60.0; m.room.sync(1.0 / 60.0, m.you.cam)
	for s in 60: clock[0] += 1.0 / 60.0; m.room.sync(1.0 / 60.0, m.you.cam)
	m.set_process(true); d.moment.disconnect(hear); print("@ ", name_, "  ", "  ".join(PackedStringArray(said)))
func _still() -> void: for i in 6: await get_tree().process_frame

## Does the desk agree with the rules: every spot has a place, every cover ends where it should, nothing under a shut cover can be touched.
func _check() -> void:
	var r: Room = m.room; var d: Desk = r.desk; var g: GameRules = m.g; var bad := 0; var on := func(id: String) -> int: return (r.spot_areas.get(id, []) as Array).filter(func(a: Area3D) -> bool: return a.collision_layer != 0).size()
	for id: String in Panels.LIST:
		if not r.spot_areas.has("pn_" + id): bad += 1; print("@ no place for pn_", id)
		for v: float in [0.0, Panels.AJAR, 1.0]:
			g.state.panels[id] = v; d.snap(); r.sync(0.0, m.you.cam)
			for c: String in Panels.LIST[id].covers:
				var want: bool = v >= 1.0 and g.visible(c)
				if (on.call(c) > 0) != want: bad += 1; print("@ ", c, " at ", v, ": ", on.call(c), " areas, wanted ", want)
			if on.call("pn_" + id) < 1: bad += 1; print("@ pn_", id, " cannot be touched at ", v)
		g.state.panels[id] = 0.0
	for id: String in ["mains", "logger", "linebox", "yearslip"]: if not r.spot_areas.has(id): bad += 1; print("@ no place for ", id)
	d.snap(); print("@ CHECK ", "PASS" if bad == 0 else "FAIL %d" % bad)


## Every button of the desk from where a person can be: 13 places along the front, as near as the body gets, and the chair. The game's own pick() says what is under the pointer.
## Shut: nothing under a cover may answer. Open: every place, every argument has to answer to itself from somewhere, and near enough.
func _reach() -> void:
	var r: Room = m.room; var g: GameRules = m.g; var you: Player = m.you; var bad := 0; var under := {}; var eyes := []
	for id: String in Panels.LIST:
		for c: String in Panels.LIST[id].covers: under[c] = id
	you.free = true; var was := you.position
	for i in 13:
		you.position = Vector3(-1.2 + i * 0.2, 0, -0.2); await get_tree().physics_frame
		var hit := you.move_and_collide(Vector3(0, 0, -1.6), true); eyes.append(you.position + (hit.get_travel() if hit else Vector3(0, 0, -1.6)) + Vector3(0, you.EYE, 0))
	var c2: Vector2 = r.k.chair; eyes.append(Vector3(c2.x, 1.12, c2.y - 0.02)); you.position = was
	print("@ eyes: standing z %.2f to %.2f, sitting %s" % [eyes.slice(0, 13).map(func(e: Vector3) -> float: return e.z).min(), eyes.slice(0, 13).map(func(e: Vector3) -> float: return e.z).max(), eyes[13]])
	for v: float in [0.0, Panels.AJAR, 1.0, 2.0]: # 2: covers open, and the lid that says DON'T and the shutter as well
		for id: String in Panels.LIST: g.state.panels[id] = minf(v, 1.0)
		g.state.flap = v > 1.5; r.desk.snap()
		for i in 90: await get_tree().process_frame # the lid needs its time. The room tells the areas once a picture, not once a tick
		r.sync(0.0, you.cam)
		for i in 3: await get_tree().physics_frame
		var seen := 0; var absent := {}; var far := []; var stood := []
		for id: String in r.spot_areas:
			for a: Area3D in r.spot_areas[id]:
				var box: CollisionShape3D = a.get_child(0); var at := box.global_position
				if at.y < 0.72 or at.y > 1.50 or at.z > -1.02 or absf(at.x) > 1.25: continue
				var arg = a.get_meta("arg") if a.has_meta("arg") else null; var name_ := id if arg == null else "%s %s" % [id, arg]; var n := 0; var near := 0; var sat := false; var instead := {}
				if a.collision_layer == 0 and not under.has(id): absent[name_] = 1; continue
				for e in eyes.size():
					var ok := false; var close := false
					for q in [Vector3.ZERO, Vector3(0.3, 0.45, 0), Vector3(-0.3, 0.45, 0), Vector3(0, 0.45, 0.3), Vector3(0, 0.45, -0.3)]:
						var to: Vector3 = box.global_transform * (q * box.shape.size); you.cam.look_at_from_position(eyes[e], to); you.aim = Vector2(0.5, 0.5); var h := you.pick()
						if h.is_empty(): continue
						if h.id == id and (arg == null or str(h.arg) == str(arg)): ok = true; close = close or h.near
						else: instead[h.id] = 1
					if ok: n += 1
					if close: near += 1; sat = sat or e == 13
				if under.has(id) and v < 1.0:
					if n > 0: bad += 1; print("@ !! ", name_, " answers under a shut cover (", under[id], " at ", v, ")")
				elif a.collision_layer == 0:
					absent[name_] = 1
					if under.has(id) and v >= 1.0 and not (id.begins_with("green") and v < 1.5): bad += 1; print("@ !! ", name_, " is not there although its cover is open")
				else:
					seen += 1
					if n == 0: bad += 1; print("@ !! ", name_, " cannot be pointed at; instead: ", instead.keys())
					elif near == 0: far.append(name_)
					elif near < 3: stood.append("%s (%d)" % [name_, near])
					if near > 0 and not sat: absent["not from the chair: " + name_] = 1
		if not far.is_empty(): bad += far.size(); print("@ !! too far away from everywhere: ", ", ".join(far))
		print("@ covers at ", v, ": ", seen, " places answer. Only from one or two places: ", ", ".join(stood) if not stood.is_empty() else "none")
		print("@    not there now: ", ", ".join(absent.keys().filter(func(q: String) -> bool: return not q.begins_with("not from")))); print("@    not from the chair: ", ", ".join(absent.keys().filter(func(q: String) -> bool: return q.begins_with("not from")).map(func(q: String) -> String: return q.substr(20))))
	for id: String in Panels.LIST: g.state.panels[id] = 0.0
	g.state.flap = false; r.desk.snap(); print("@ REACH ", "PASS" if bad == 0 else "FAIL %d" % bad)
