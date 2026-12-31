extends SceneTree
## Writes the licence of the engine and of everything inside it, as the engine itself states it.
## bash tools/gd.sh --headless --script "$PWD/tools/engine_licence.gd" -- ABSOLUTE/FILE.txt
func _init() -> void:
	var t := "GODOT ENGINE\nThe game file contains the Godot Engine, https://godotengine.org\n\n" + Engine.get_license_text() + "\n\nPARTS OF THE ENGINE\n"
	for c: Dictionary in Engine.get_copyright_info():
		t += "\n" + str(c.name) + "\n"
		for p: Dictionary in c.parts: t += "  " + "\n  ".join(PackedStringArray(Array(p.copyright).map(func(x): return "Copyright " + str(x)))) + "\n  Licence: " + str(p.license) + "\n"
	t += "\n\nLICENCE TEXTS\n"
	var l := Engine.get_license_info()
	for k: String in l: t += "\n---------------- " + k + "\n\n" + str(l[k]) + "\n"
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE); f.store_string(t); f.close(); print("written ", t.length()); quit()
