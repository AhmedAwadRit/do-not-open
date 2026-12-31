class_name Store
extends RefCounted
## What is kept between nights: reports, and how you like the picture.

const PATH := "user://guard0417.json"
static var ephemeral := false ## tests keep nothing

static func defaults() -> Dictionary:
	return {quality = -1, fullscreen = true, vsync = true, fps = 0, scale = 1.0, auto = true, bright = 1.0, fov = 70, grain = 0.4, fringe = 0.3, sharp = 0.3,
		shadows = -1, reflections = -1, fog = -1, textures = -1, light = -1, ao = -1, aa = -1, torch = -1, fx = -1, # -1: whatever the quality level says
		sens = 1.0, invert = false, calm = false,
		volume = 0.8, v_voice = 1.0, v_effects = 1.0, v_ambience = 1.0, v_music = 1.0, v_ui = 1.0, night = false,
		captions = true, captions_sound = false, cap_size = 1, cap_back = 0.45, cap_names = true, cap_color = 0}

static func read() -> Dictionary:
	var out := {save = {}, set = defaults()}
	if ephemeral or not FileAccess.file_exists(PATH): return out
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not d is Dictionary: DirAccess.copy_absolute(PATH, PATH + ".bak") # damaged: a new one is written over it in a moment, so the old one is put aside
	if d is Dictionary:
		if d.get("save") is Dictionary: out.save = d.save
		if d.get("set") is Dictionary: out.set.merge(d.set, true)
	for k in ["quality", "fov", "fps", "shadows", "reflections", "fog", "textures", "light", "ao", "aa", "torch", "fx", "cap_size", "cap_color"]: out.set[k] = int(out.set[k])
	return out

static func write(save: Dictionary, sett: Dictionary) -> void:
	if ephemeral: return
	var f := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if f == null: return
	var whole := f.store_string(JSON.stringify({save = save, set = sett})) and f.get_error() == OK; f.close()
	if whole: DirAccess.rename_absolute(PATH + ".tmp", PATH) # a full disk leaves the old file as it was
