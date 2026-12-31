extends Node
## The pictures of the web page and of the read-me, taken in the running game.
## bash tools/gd.sh --windowed --resolution 1600x935 res://tests/site.tscn -- --fresh out=ABSOLUTE/FOLDER [q=3] [only=room,lift]
## The pairs (dark and lit, dark and violet) are the same view to the pixel: the page lays one over the other.
var m: Node
var out := ""
var only := PackedStringArray()

func _ready() -> void:
	Store.ephemeral = true; var q := 3
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		elif a.begins_with("q="): q = a.substr(2).to_int()
		elif a.begins_with("only="): only = a.substr(5).split(",")
	DirAccess.make_dir_recursive_absolute(out); get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(1600, 935)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m._quality(q); m.sett.grain = 0.15; m.sett.fringe = 0.0; m.set_opt("grain", 0.15); await sec(1.0)
	m.title.still = 0.0; m.you.torch.visible = false; m.aim = Vector2(0.62, 0.92); await sec(2.0); await shot("menu-dark")
	var wide := lamp(Color(1.0, 0.95, 0.86), 2.9, 62.0); await sec(0.8); await shot("menu-lit"); m.title.still = 1.0; await sec(0.8); await shot("menu-open"); wide.queue_free(); m.you.torch.visible = true; m.ui.pad.visible = false; m.ui.cap.visible = false
	m.title.leave(); m.begin(); m.intro = 0.0; await sec(0.5); m.stage.skip(); m.black = 0.0; m.black_to = 0.0; m.g.state.flash = true
	for v: Array in [["room", 0.05, 1.05, 0.0, -0.10], ["lift", 1.55, 0.85, 1.02, -0.04], ["corner", -1.35, 1.20, -0.72, -0.05], ["machine", 0.55, 0.55, -1.42, -0.06]]:
		m.you.place(Vector3(v[1], 0, v[2]), v[3], v[4]); quiet(); await sec(1.6); quiet(); await shot(v[0])
	m.you.place(Vector3(0.02, 0, 0.12), PI, -0.05); m.g.state.flash = false; m.you.rig.visible = false; quiet(); await sec(1.4); quiet(); await shot("wall-dark")
	wide = lamp(Color(0.46, 0.13, 1.0), 6.0, 64.0); quiet(); await sec(0.8); quiet(); await shot("wall-violet"); wide.queue_free()
	print("SITE finished"); get_tree().quit()
## A lamp as wide as the picture, held where the eye is: it throws no shadow that could be seen.
func lamp(c: Color, e: float, angle: float) -> SpotLight3D:
	var l := SpotLight3D.new(); l.light_color = c; l.light_energy = e; l.spot_angle = angle; l.spot_range = 9.0; l.spot_attenuation = 0.9; l.spot_angle_attenuation = 0.4; l.light_specular = 0.25; l.shadow_enabled = true; l.shadow_bias = 0.02; m.you.cam.add_child(l); l.position = Vector3(-0.12, 0.10, 0.0); return l
func quiet() -> void: m.ui.clear(); m.ui.keys_hint = ""; m.hint_left = 0.0
func shot(n: String) -> void:
	if only.size() and n not in only: return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/" + n + ".png"); print("shot ", n)
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
