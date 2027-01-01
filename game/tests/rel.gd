extends Node
## Starts another test scene: the release engine takes no scene by name. tools/release_tests.sh packs the game with its tests and uses this.   scene=NAME and what that scene wants
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("file="): var n: Node = (load(a.substr(5)) as GDScript).new(); get_tree().root.add_child.call_deferred(n); return # a script from the disk, without packing again
	for a in OS.get_cmdline_user_args(): if a.begins_with("scene="): get_tree().change_scene_to_file.call_deferred("res://tests/%s.tscn" % a.substr(6)); return
	printerr("which scene?"); get_tree().quit(2)
