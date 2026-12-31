extends Node
## A puzzle of the big monitor played with nothing but a body: walk, crouch, point, click. bash tools/gd.sh --windowed --resolution 1280x720 res://tests/byhand.tscn -- --fresh [out=FOLDER]
var m: Node
var bad := 0
var out := ""
func check(what: String, ok: bool, more = "") -> void:
	if not ok: bad += 1
	print("%s  %s  %s" % ["ok  " if ok else "FAIL", what, more])
func sec(t: float) -> void: await get_tree().create_timer(t).timeout
func shot(n: String) -> void:
	if out == "": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/" + n + ".png")
## turns the head (or, leaning in, moves the pointer) to a node and says what is there
func at(node: String, off := Vector3.ZERO) -> String:
	var p: Vector3 = m.room.n[node].global_position + off; var you: Player = m.you
	if you.focus_id == "":
		var to := p - you.cam.global_position; you.yaw = atan2(-to.x, -to.z); you.pitch = atan2(to.y, Vector2(to.x, to.z).length()); m.aim = Vector2(0.5, 0.5)
	else: var c := you.cam; m.aim = c.unproject_position(p) / c.get_viewport().get_visible_rect().size
	await sec(0.35); return str(m.hover.get("id", "-")) + " " + str(m.hover.get("arg", ""))
func click(node: String, want: String, off := Vector3.ZERO) -> void:
	var got: String = await at(node, off); if not got.begins_with(want): check("pointing at " + node, false, "found " + got)
	m.primary(); await sec(0.1); m.release(); await sec(0.3)
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	Store.ephemeral = true; m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; m.title.leave(); m.begin(); await sec(1.5); var s: Dictionary = m.g.state; var you: Player = m.you
	you.place(Vector3(0.1, 0, -0.62), 0.0); m.low = true; await sec(1.0)
	await click("p_pc_cal@", "p_pc_cal"); check("the card comes off the desk", s.got.has("pc_cal"), "in hand: %s" % s.held); await shot("1_card")
	m.low = false; await sec(1.0); you.place(Vector3(-0.05, 0, -0.45), 0.0); await sec(0.4)
	await click("mu_slot", "mu_slot"); await sec(0.8); check("the card goes in", s.mon.card == "pc_cal" and s.mon.prog != "", "%s %s, lean %s" % [s.mon.card, s.mon.prog, you.focus_id]); await shot("2_in")
	if you.focus_id == "": await click("mu_a", "mu_a"); await sec(1.0)
	check("leaning in", you.focus_id.begins_with("mu_"), you.focus_id)
	for i in 3:
		var k: String = ["mu_a", "mu_b", "mu_c"][i]; var to: int = [2, 7, 4][i]; var n := 0
		while int(s.mon.k[i]) != to and n < 14: n += 1; await click(k, k, Vector3(0.007 if int(s.mon.k[i]) < to else -0.007, 0, 0))
		check("knob %s stands at %d" % [k, to], int(s.mon.k[i]) == to, "%d clicks" % n)
	await shot("3_true"); await click("mu_send", "mu_send"); await sec(1.0); check("the picture is true", s.mon.sharp, s.mon.msg); await shot("4_sent")
	m.leave_focus(); await sec(0.8); check("stepping back", you.focus_id == ""); await click("mu_slot", "mu_slot"); await sec(0.5); check("and the card comes out again", s.mon.card == "", str(s.mon.card)); await shot("5_out")
	print("BY HAND ", "PASS" if bad == 0 else "FAIL %d" % bad); get_tree().quit(bad)
