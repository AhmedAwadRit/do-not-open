extends SceneTree
## Is there a recording for every sound the game can ask for?  bash tools/gd.sh --headless --script res://tests/sounds.gd
## Reads the scripts for names, adds the ones that are put together at run time, and loads every file once.

const LETTERS := "abcdefghijklmnopqrstuvwxyz_0123456789"
const LEADS := preload("res://view/leads.gd")
const CALLS := ["sound(\"", "sfx(\"", "sfx.emit(\"", "snd.play(\"", "one(\"", "_go(\""]
const MADE := {beep = ["beep%d", 0, 11], tone = ["tone%d", 0, 3], note = ["note%d", 1, 8], dtmf = ["dtmf%d", 0, 9], tock = ["tock%d", 0, 1]}
const ELSEWHERE := ["doorknocks", "holdmusic", "alarm"] ## play() makes these out of others
const PICKED := ["vend_can", "vend_box", "vend_bag", "unlock_key", "unlock_safe", "drawer_shut", "drawer", "vendkey", "key_dn", "cord", "rocker", "knob", "switch", "bigbutton", "tick", "rug", "coat", "cloth", "catflap", "flap", "thermo", "counter", "counterset", "clunk", "tapglass", "smokechirp", "chirp", "alarmbell", "doorknock", "step_lino", "step_rug", "step_hatch", "step_concrete", "step_wet", "end_warm", "end_dark", "end_flat", "end_odd"]

func _init() -> void:
	var a := Audio.new(); a._index(); var ask := {}
	for d in ["res://core", "res://view", "res://view/scenes", "res://view/sets", "res://"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"): _read(d.path_join(f), ask)
	for n: String in MADE: for i in range(MADE[n][1], MADE[n][2] + 1): ask[MADE[n][0] % i] = "play()"
	for n: String in PICKED: ask[n] = "play()"
	for id: String in Audio.DESK_TICK: ask[Audio.DESK_TICK[id][0]] = "the desk"
	for id: String in Panels.LIST: ask[Panels.LIST[id].sound] = "panels.gd"
	for w: String in Audio.WHO: ask["v_" + w] = "speak()"
	for n: String in Audio.LOOPS: ask[n] = "a loop"
	for n: String in Audio.FROM: ask[n] = "FROM"
	for e: Array in Audio.BUILDING + Audio.ODD: ask[e[0]] = "by itself"
	for table: Dictionary in [Audio.BEYOND, Audio.EFFECTS, Audio.CAMERA, Audio.SPECIAL]:
		for k: String in table:
			a.ends = []; a.beds = {}
			var w: PackedStringArray = String(table[k]).split(" ", false)
			for i in w.size(): if not w[i].begins_with("@"): var n := w[i].trim_prefix("~").get_slice(":", 0); if n != "e_": ask[Audio.ALIAS.get(n, n)] = "an ending's score: " + k
	var bad := 0
	for e: Dictionary in Endings.LIST: # one leading sound each, or silence that is meant
		if not LEADS.TABLE.has(e.id): bad += 1; print("NO LEADING SOUND for ", e.id); continue
		var lead: String = LEADS.TABLE[e.id][0]
		if lead == "": if not LEADS.SILENT.has(e.id): bad += 1; print("NEITHER SOUND NOR SILENCE for ", e.id)
		if lead: ask[lead] = "the leading sound of " + e.id
	if a.one("no_such_sound") != null or not a.missing.has("no_such_sound"): bad += 1; print("A missing name should be silent and noted")
	for n: String in MADE.keys() + ELSEWHERE: ask.erase(n)
	for n: String in ask: if not a.has(n) and not ask[n].is_empty(): bad += 1; print("MISSING ", n, "   asked for by ", ask[n])
	for e: Dictionary in Endings.LIST:
		for q in [["door", Audio.BEYOND], ["fx", Audio.EFFECTS], ["cam", Audio.CAMERA]]: if e.scene.has(q[0]) and not q[1].has(e.scene[q[0]]): bad += 1; print("NO SCORE for ", q[0], " ", e.scene[q[0]], " (", e.id, ")")
	for id: String in Audio.SPECIAL: if not Endings.BY_ID.has(id): print("note: no ending is called ", id)
	var n_files := 0; var sec := 0.0; var idle := []
	for fam: String in a.files:
		if not ask.has(fam) and not fam.begins_with("vq_"): idle.append(fam)
		for p: String in a.files[fam]:
			var s = load(p); n_files += 1
			if not (s is AudioStream) or s.get_length() < 0.01: bad += 1; print("UNREADABLE ", p)
			else: sec += s.get_length()
	print("not asked for by name: ", ", ".join(idle))
	print("SOUNDS %s  %d names, %d families, %d files, %d minutes, %d missing" % ["PASS" if bad == 0 else "FAIL", ask.size(), a.files.size(), n_files, int(sec / 60.0), bad]); a.free(); quit(1 if bad else 0)

func _read(path: String, ask: Dictionary) -> void:
	for line in FileAccess.get_file_as_string(path).split("\n"):
		for c: String in CALLS:
			var i := line.find(c)
			while i >= 0:
				var own := i == 0 or not line[i - 1].to_lower() in LETTERS or c != "one(\"" # bone(" and zone(" are not one("
				var from := i + c.length(); var n := line.substr(from, line.find("\"", from) - from); i = line.find(c, from)
				if not own: continue
				if n == "" or n.ends_with("_") or n.begins_with("q_"): continue # "q_": small wrong things, most of them silent
				if n == "step%d": n = "step_concrete"
				elif n.contains("%d"): for k in range(MADE[n.left(-2)][1], MADE[n.left(-2)][2] + 1): ask[n % k] = path.get_file()
				if not n.contains("%d"): ask[n] = path.get_file()
