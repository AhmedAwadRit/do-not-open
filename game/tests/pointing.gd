extends Node
## The pointer and what it hits, at several shapes of picture: the mark is drawn where the page is asked, and a click on a page never reaches the room.
## bash tools/gd.sh --resolution 1280x720 --windowed res://tests/pointing.tscn -- --fresh [out=FOLDER]
var m: Node
var bad := 0
var out := ""
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4); DirAccess.make_dir_recursive_absolute(out)
	Store.ephemeral = true; get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1280, 720); m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m); var t0 := Time.get_ticks_msec()
	while m.mode == m.LOADING:
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > 200000: print("ERROR the game does not load"); get_tree().quit(1); return
	m.tuning = false; m._quality(0); m.title.leave(); m.begin(); m.intro = 0.0; m.black = 0.0; await wait(0.5); var acts := [0]; m.g.poked.connect(func(): acts[0] += 1) if m.g.has_signal("poked") else null
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1536, 960), Vector2i(1024, 768)]:
		get_window().size = size; await wait(0.4)
		for page: String in ["settings", "journal"]:
			m.mode = m.PLAY; m.pause(); await wait(0.3); if page == "settings": m.forms.part = 4; m.show_settings()
			else: m.forms.show_journal(); m.forms.book.to_part(-1)
			await wait(1.0); var p: Paper = m.paper; var far := 0.0; var wrong := 0; var tried := 0; var off := 0.0
			for i in p.hot.size(): # to the middle of everything that can be pressed
				if i % (1 if p.hot.size() < 14 else 3): continue
				var c: Vector2 = (p.hot[i].rect as Rect2).get_center(); for k in 24: move(p.on_glass(c, m.you.cam)); await get_tree().process_frame # the page leans after the pointer
				far = maxf(far, p.at.distance_to(c)); tried += 1; off = maxf(off, m.ui.mark.spot().distance_to(m.aim * get_viewport().get_visible_rect().size)); if p.over < 0 or not (p.hot[p.over].rect as Rect2).has_point(c): wrong += 1
			ok("%dx%d %s: %d places, %d missed, at most %.2f units off, the mark %.3f points" % [size.x, size.y, page, tried, wrong, far, off], wrong == 0 and far < 1.5 and off < 0.01)
			# the mark as it is in the picture
			var want := Vector2(p.on_glass(Vector2(330, 700), m.you.cam)); move(want); await wait(0.5); move(p.on_glass(Vector2(330, 700), m.you.cam)); m.ui.sett.pt_contrast = true; m.ui.mark.sett = m.ui.sett; await wait(0.2); await RenderingServer.frame_post_draw
			var got := find(get_viewport().get_texture().get_image(), m.aim); ok("    in the picture it is %.2f pixels away" % got, got < 1.5); if out: get_viewport().get_texture().get_image().save_jpg("%s/pt_%d_%s.jpg" % [out, size.x, page])
			# a click on the page, where the room has something behind it
			var before := JSON.stringify(m.g.save.get("touched", {})); var t_was: String = var_to_str(m.g.state.log if m.g.state.has("log") else m.g.state.presses); click(m.aim); await wait(0.1); ok("    a click stays on the page", before == JSON.stringify(m.g.save.get("touched", {})) and t_was == var_to_str(m.g.state.log if m.g.state.has("log") else m.g.state.presses))
			m.ui.sett.pt_contrast = false; m.resume(); await wait(0.4)
	# a paper that is being read, held in front of the telephone
	m.g.act("handbook"); await wait(0.3); if m.g.state.menu: m.g.choose(0)
	await wait(0.8); var said := [0]; m.g.said.connect(func(_a, _b, _c): said[0] += 1); m.aim = Vector2(0.5, 0.4); click(m.aim); await wait(0.2); ok("a click on what you read does nothing in the room", said[0] == 0 and m.g.state.reading != null)
	print("POINTING %s" % ("PASS" if bad == 0 else "FAIL %d" % bad)); get_tree().quit(bad)
func move(to: Vector2) -> void: var e := InputEventMouseMotion.new(); e.position = to; e.set_meta("test", true); m._input(e)
func click(at: Vector2) -> void: for d: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = d; e.position = at * get_viewport().get_visible_rect().size; e.set_meta("test", true); m._input(e)
## How far the middle of the bright disc is from where it should be, in pixels.
func find(img: Image, aim: Vector2) -> float:
	var c := aim * Vector2(img.get_size()); var sum := Vector2.ZERO; var n := 0.0; var r := int(img.get_height() * 0.006)
	for y in range(-r, r + 1): for x in range(-r, r + 1): var q := Vector2i(c) + Vector2i(x, y); var v := img.get_pixelv(q.clamp(Vector2i.ZERO, img.get_size() - Vector2i.ONE)); var w := clampf((v.get_luminance() - 0.86) * 10.0, 0.0, 1.0); sum += (Vector2(q) + Vector2(0.5, 0.5)) * w; n += w
	return (sum / n).distance_to(c) if n > 0.0 else 99.0
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func ok(what: String, yes: bool) -> void: print("  %s  %s" % ["ok  " if yes else "BAD ", what]); bad += 0 if yes else 1
