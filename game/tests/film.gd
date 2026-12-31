extends Node
## Short films of the running game, with its sound, for looking and listening without playing. Godot writes them itself:
## bash tools/gd.sh --windowed --resolution 1280x720 --fixed-fps 30 --write-movie ABSOLUTE/tour.ogv res://tests/film.tscn -- --fresh [q=3] what=tour
## what=ENDING plays the way to that ending and its scene.
var m: Node
func _ready() -> void:
	Store.ephemeral = true; var q := 3; var what := "tour"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("q="): q = a.substr(2).to_int()
		elif a.begins_with("what="): what = a.substr(5)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(q); await sec(0.5)
	if what == "tour": await tour()
	else: await ending(what)
	print("FILM finished"); get_tree().quit()
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func turn(yaw: float, pitch: float, dur: float) -> void:
	var y: float = m.you.yaw; var p: float = m.you.pitch; var t := 0.0
	while t < dur: await get_tree().process_frame; t += get_process_delta_time(); var k := smoothstep(0.0, 1.0, minf(1.0, t / dur)); m.you.yaw = lerpf(y, yaw, k); m.you.pitch = lerpf(p, pitch, k)
func walk(dur: float) -> void: Input.action_press("forward"); await sec(dur); Input.action_release("forward")
func tour() -> void:
	await sec(5.0); m.title.leave(); m.begin(); await sec(6.0)
	await turn(0.10, -0.35, 1.6); await sec(1.6); await turn(-0.55, -0.12, 1.8); await sec(1.0) # the desk, the terminal, the board
	await turn(-1.50, -0.10, 2.0); await walk(0.8); await sec(1.6) # the machine
	await turn(-PI, -0.06, 2.2); await walk(0.6); await sec(1.2); m.g.act("knock"); await sec(3.4) # the door
	m.g.act("torch"); if m.g.state.flash: m.g.state.flash = false
	await sec(2.2); m.g.state.flash = true; await sec(1.0)
	await turn(-PI - 1.35, -0.05, 2.6); await sec(2.0) # the lift, the clock, the mirror
	m.g.act("lightswitch"); await sec(2.5); await turn(-TAU, -0.10, 2.4); await sec(3.0)
func ending(id: String) -> void:
	m.title.leave(); m.begin(); m.intro = 0.0; await sec(0.2); m.g.tick(Walkthroughs.lead_in(id)); m.black = 0.0; m.black_to = 0.0; await sec(1.2)
	for s: Dictionary in Walkthroughs.compile(id, m.g):
		if m.g.state.over: break
		var bad = s.run.call(); if bad: printerr("!! ", id, ": ", bad)
		await sec(0.7)
	while m.mode == m.SCENE: await get_tree().process_frame
	await sec(6.0)
