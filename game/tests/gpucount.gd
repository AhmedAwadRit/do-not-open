extends Node
## Starts the game, leaves the menu standing, then plays, and says when. Run by tools/smallcard.sh, which counts the pieces of graphics memory meanwhile.
## q=LEVEL (none: the game chooses), menu=SECONDS, play=SECONDS, ends=id,id (endings to watch)
func say(what: String) -> void: print("AT %5.1f s  %-14s level %s  video %6.0f MB  textures %6.0f MB" % [Time.get_ticks_msec() / 1000.0, what, str(Chamber.quality), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])
func sec(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void:
	Store.ephemeral = true; var o := {q = "", menu = "28", play = "8"}
	for a in OS.get_cmdline_user_args(): if "=" in a: o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var m: Node = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	say("menu")
	if o.q != "": m.tuning = false; m._quality(int(o.q)); await sec(1.0); say("level set")
	await sec(float(o.menu)); say("menu, later"); m.title.leave(); m.begin(); await sec(float(o.play)); say("playing")
	print("GPUCOUNT finished"); get_tree().quit()
