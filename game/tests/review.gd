extends Node
## The review gallery: plays endings through their real walkthrough and keeps what a reviewer needs.
## godot --path game res://tests/review.tscn -- --fresh out=DIR only=a,b [size=960x540] [sound=1]
## For each ending: ID_0_before, _1_reveal, _2_key, _3_peak, _4_resolve, _5_report .jpg, ID.wav with sound=1, and one line in review.csv.
## It draws only a few frames before each picture and lets the rest of the scene run unseen, which is several times faster; every=1 draws them all (for films, or when something looks as if it had just begun).
## strip=0.33 also makes ID_strip.jpg: a picture every 0.33 s of the scene, to judge the movement.
## A film: put  --write-movie DIR/film.avi --fixed-fps 30  before the scene.
const ORDER := ["before", "reveal", "key", "peak", "resolve", "report"]
var m: Node
var out := "user://review"
var id := ""
var took := {}
var all := false ## draw every frame
var wants := 0 ## frames still to be drawn before the next picture
var due := PackedStringArray()
var strip := 0.0
var film: Array[Image] = []

func _ready() -> void:
	Store.ephemeral = true; var only := PackedStringArray(); var sound := false; var size := Vector2i(960, 540); var a := 0; var b := 0
	for x in OS.get_cmdline_user_args():
		var v := x.get_slice("=", 1)
		if x.begins_with("out="): out = v
		elif x.begins_with("only="): only = v.split(",")
		elif x.begins_with("from="): a = v.to_int()
		elif x.begins_with("to="): b = v.to_int()
		elif x.begins_with("sound="): sound = v == "1"
		elif x.begins_with("every="): all = v == "1"
		elif x.begins_with("strip="): strip = v.to_float()
		elif x.begins_with("size="): size = Vector2i(v.get_slice("x", 0).to_int(), v.get_slice("x", 1).to_int())
	DirAccess.make_dir_recursive_absolute(out); get_window().mode = Window.MODE_WINDOWED; get_window().size = size
	m = load("res://main.tscn").instantiate()
	if not "mode" in m: printerr("!! main.gd does not compile"); get_tree().quit(1); return
	m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m.sett.textures = 1 if size.y < 700 else -1; m._quality(2); await get_tree().create_timer(0.3).timeout; m.title.leave(); m.stage.moment.connect(_mark)
	var rec := AudioEffectRecord.new(); AudioServer.add_bus_effect(0, rec)
	if not sound: AudioServer.set_bus_mute(0, true)
	var log_ := FileAccess.open(out + "/review.csv", FileAccess.READ_WRITE if FileAccess.file_exists(out + "/review.csv") else FileAccess.WRITE); log_.seek_end()
	var list: Array = GameRules._Endings.LIST
	for i in list.size():
		id = list[i].id
		if (only.size() and id not in only) or (only.is_empty() and (i < a or i >= b)): continue
		took = {}; m.g.save = {}; m.g.reset(); m.begin(); await get_tree().process_frame; m.g.tick(Walkthroughs.lead_in(id)); var bad := ""
		var steps: Array = Walkthroughs.compile(id, m.g)
		_draw(all)
		for k in steps.size():
			if m.g.state.over and steps[k].verb != "start": break
			if k == steps.size() - 1: _draw(true); var gaze = m.g.state.gaze_at; await get_tree().create_timer(0.3).timeout; await _snap("before"); m.g.state.gaze_at = gaze # the crosshair has looked somewhere else meanwhile
			bad = steps[k].run.call()
			if bad: break
		_draw(true)
		if bad or not m.g.state.over or m.ending.get("id") != id: printerr("!! ", id, " was not reached: ", bad, " got ", m.ending.get("id")); log_.store_line("%s,not reached" % id); continue
		if sound: rec.set_recording_active(true)
		var spare := []; var next := 0.0; var beat := 0.0; var still := false; film.clear(); var wall := Time.get_ticks_msec()
		var gap := 1.6 if Stage.directors.get(id) else 0.8 # own scenes say themselves when a picture is due
		while m.mode == m.SCENE and Time.get_ticks_msec() - wall < 260000:
			if m.stage.T >= next: next = m.stage.T + gap; due.append(""); wants = maxi(wants, 6)
			if strip > 0.0 and m.stage.T >= beat and film.size() < 96: beat = m.stage.T + strip; still = true; wants = maxi(wants, 3)
			if wants <= 0 and not all: _draw(false); await get_tree().process_frame; continue
			_draw(true); await RenderingServer.frame_post_draw; wants -= 1
			if wants > 0: continue
			var im: Image = get_viewport().get_texture().get_image()
			if still: still = false; var f: Image = im.duplicate(); f.resize(300, 300 * im.get_height() / im.get_width(), Image.INTERPOLATE_BILINEAR); film.append(f)
			for w: String in due:
				if w: _save(w, im)
				else: spare.append(im); if spare.size() > 24: spare.remove_at(1)
			due.clear()
		_draw(true); _strip()
		if not Array(due).all(func(w: String) -> bool: return w == ""): await RenderingServer.frame_post_draw; var im: Image = get_viewport().get_texture().get_image(); for w: String in due: if w: _save(w, im) # marked in the very last moment
		due.clear(); wants = 0
		var late: bool = m.mode == m.SCENE; if late: m.stage.skip()
		var T: float = m.stage.T
		for k in 4: # moments nobody marked are taken by the clock
			var w: String = ORDER[k + 1]; if not took.has(w) and spare.size(): _save(w, spare[int((spare.size() - 1) * [0.15, 0.45, 0.75, 1.0][k])])
		_draw(all); await get_tree().create_timer(2.0).timeout; _draw(true); await get_tree().create_timer(0.2).timeout; await _snap("report")
		if sound: rec.set_recording_active(false); var w := rec.get_recording(); if w: w.save_to_wav("%s/%s.wav" % [out, id])
		log_.store_line("%s,%.1f s,%s,%s" % [id, T, "own scene" if Stage.directors.get(id) else "from the table", "never reached its report" if late else "ok"]); print("OK ", id, "  ", snappedf(T, 0.1), " s")
	print("REVIEW finished"); get_tree().quit()

func _strip() -> void:
	if film.is_empty(): return
	var c := film[0].get_size(); var o := Image.create(c.x * 8, c.y * ceili(film.size() / 8.0), false, film[0].get_format())
	for i in film.size(): o.blit_rect(film[i], Rect2i(Vector2i.ZERO, c), Vector2i(i % 8 * c.x, i / 8 * c.y))
	o.save_jpg("%s/%s_strip.jpg" % [out, id], 0.85); film.clear()
func _draw(on: bool) -> void: if RenderingServer.render_loop_enabled != on: RenderingServer.render_loop_enabled = on
func _mark(what: String) -> void: due.append(what); wants = 5 # light and fog settle, then the picture
func _snap(what: String) -> void: await RenderingServer.frame_post_draw; _save(what, get_viewport().get_texture().get_image())
func _save(what: String, im: Image) -> void: took[what] = true; im.save_jpg("%s/%s_%d_%s.jpg" % [out, id, ORDER.find(what), what], 0.86)
