extends Node
## Opens the real game in any state and hands it to you. Development only: tests/ is left out of every exported build.
## godot --path game res://tests/jump.tscn -- to=wetpaint
## godot --path game res://tests/jump.tscn -- --panels at=03:40 found=20 do="do rug; do coat; close"
## The words are described in jump_to.gd. Your own save is neither read nor written. "check" prints the state and quits.
const To := preload("res://tests/jump_to.gd")


func _ready() -> void:
	Store.ephemeral = true
	var words := OS.get_cmdline_user_args()
	var main: Node = load("res://main.tscn").instantiate()
	if not "mode" in main: # a script of the game does not compile: say so and let go of the shared slot
		printerr("JUMP main.gd does not compile, see the errors above")
		get_tree().quit(1)
		return
	main.testing = words.has("check")
	add_child(main)
	while main.mode == main.LOADING:
		await get_tree().process_frame
	main.tuning = false
	main.g.save = To.save(words)
	main.g.reset()
	main.title.leave()
	main.begin()
	await get_tree().process_frame
	var bad := To.apply(main.g, words)
	var s: Dictionary = main.g.state
	print("JUMP ", bad if bad else "ok", "  clock ", main.g.clock(), "  carrying ", s.inv, "  ended ", s.over, "  covers ", s.panels)
	if words.has("check"):
		get_tree().quit(1 if bad else 0)
