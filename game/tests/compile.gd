extends SceneTree
## Loads every script and shader and says which do not compile. Quick, no window: run before every commit.
## bash tools/gd.sh --headless --script res://tests/compile.gd
func _init() -> void:
	var bad := 0; var all := 0; var todo := ["res://core", "res://view", "res://tests", "res://shaders", "res://"]; var seen := {}
	while todo.size():
		var d: String = todo.pop_back()
		if seen.has(d): continue
		seen[d] = true
		if d != "res://": for x in DirAccess.get_directories_at(d): todo.append(d + "/" + x)
		for f in DirAccess.get_files_at(d):
			if not (f.ends_with(".gd") or f.ends_with(".gdshader")): continue
			var p := d.path_join(f); all += 1; var r = load(p)
			if r == null or (r is GDScript and not r.can_instantiate()): bad += 1; print("BROKEN ", p)
	print("COMPILE %s  %d files, %d broken" % ["PASS" if bad == 0 else "FAIL", all, bad]); quit(1 if bad else 0)
