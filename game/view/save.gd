class_name Store
extends RefCounted
## What is kept between nights: reports, and how you like the picture.

const PATH := "user://guard0417.json"
static var ephemeral := false ## tests keep nothing

static func defaults() -> Dictionary:
	return {quality = -1, lines = 900, fullscreen = true, sens = 1.0, invert = false, volume = 0.8, bright = 1.0, captions = true, calm = false, fov = 70}

static func read() -> Dictionary:
	var out := {save = {}, set = defaults()}
	if ephemeral or not FileAccess.file_exists(PATH): return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		if d.get("save") is Dictionary: out.save = d.save
		if d.get("set") is Dictionary: out.set.merge(d.set, true)
	for k in ["quality", "lines", "fov"]: out.set[k] = int(out.set[k])
	return out

static func write(save: Dictionary, sett: Dictionary) -> void:
	if ephemeral: return
	var f := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({save = save, set = sett})); f.close()
	DirAccess.rename_absolute(PATH + ".tmp", PATH)
