extends Node
## Plays short pieces of a night and records what comes out of the last bus, exactly as a player would get it.
## bash tools/gd.sh --headless res://tests/listen.tscn -- out=DIR calm door end:breathesin …      (no name: all of them)
## "ends" stands for all endings, "ends:20:40" for number 20 up to 39. For endings the voices are recorded a second time by themselves, and
## NAME.json says when the leading sound came, so that art/audio/listen.py can tell whether something is buried.
## Nothing is sent to the loudspeakers: --headless has no sound card.
const ENDS := ["breathesin", "smile", "throughflap", "geraldsroom", "rollover", "hell", "inorder", "ribbon", "sudo", "miso", "handshake", "endofshift", "highwater", "backwards"]
const ALL := ["title", "calm", "desk", "covers", "door", "telephone", "voices", "radio", "vending", "steps", "small", "wrong", "alarm"]
var m: Node
var rec := AudioEffectRecord.new()
var voice := AudioEffectRecord.new()
var out := "user://listening"
var note := {}

## On a busy PC the sound falls behind the picture, and what should come one after the other would be recorded on top of each other.
## So the game waits for the sound: its clock is slowed or hurried until both say the same.
var clock := AudioStreamPlayer.new() ## twenty seconds of nothing, round and round: it only ever moves with the sound
var clock_at := 0.0
var heard_t := 0.0
var game_t := -1.0
var frame := 0.03
var last_us := 0
var apart := 0.0 ## the furthest the two clocks were from each other
func _process(dt: float) -> void:
	var now := Time.get_ticks_usec(); frame = lerpf(frame, clampf((now - last_us) / 1e6, 0.002, 0.4), 0.2); last_us = now
	var at := clock.get_playback_position(); heard_t += fposmod(at - clock_at, 20.0); clock_at = at
	if m == null or m.mode == m.LOADING or m.tuning: game_t = heard_t; return
	game_t += dt; apart = maxf(apart, absf(heard_t - game_t)); Engine.time_scale = clampf(0.85 + 0.6 * (heard_t - game_t) / frame, 0.03, 3.0)

func _ready() -> void:
	Store.ephemeral = true; var todo := []; _clock(); last_us = Time.get_ticks_usec()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		elif a == "ends" or a.begins_with("ends:"):
			var c := a.split(":"); var to := int(c[2]) if c.size() > 2 else Endings.LIST.size()
			for i in range(int(c[1]) if c.size() > 1 else 0, mini(to, Endings.LIST.size())): todo.append("end:" + Endings.LIST[i].id)
		elif not a.begins_with("--"): todo.append(a)
	if todo.is_empty(): todo = ALL + ENDS.map(func(e): return "end:" + e)
	DirAccess.make_dir_recursive_absolute(out); seed(1987)
	m = load("res://main.tscn").instantiate(); m.testing = true; add_child(m)
	while m.mode == m.LOADING: await get_tree().process_frame
	m.tuning = false; AudioServer.add_bus_effect(0, rec); AudioServer.add_bus_effect(AudioServer.get_bus_index("Voice"), voice); m.snd.volumes({volume = 1.0})
	Engine.max_fps = 0
	while not m.snd.queue.is_empty(): m.snd._read_ahead(); await get_tree().process_frame
	Engine.max_fps = 60; print("ready after %.0f s" % (Time.get_ticks_msec() / 1000.0))
	for name: String in todo:
		var t0 := Time.get_ticks_msec()
		if name != "title": _night()
		if name != "title": await _s(1.5)
		apart = 0.0; note = {}; rec.set_recording_active(true); voice.set_recording_active(true)
		if name.begins_with("end:"): await _end(name.substr(4))
		else: await call("_" + name)
		await _s(0.4); rec.set_recording_active(false); voice.set_recording_active(false); var w := rec.get_recording(); var file := name.replace(":", "_")
		if w: w.save_to_wav("%s/%s.wav" % [out, file])
		var v := voice.get_recording()
		if v: v.save_to_wav("%s/%s.voice" % [out, file])
		if name.begins_with("end:"):
			FileAccess.open("%s/%s.json" % [out, file], FileAccess.WRITE).store_string(JSON.stringify(note))
		print("HEARD %s  %.1f s in %.1f s, clocks at most %.2f s apart" % [file, w.get_length() if w else 0.0, (Time.get_ticks_msec() - t0) / 1000.0, apart])
	print("NO RECORDING FOR: ", m.snd.missing.keys()); print("LISTEN done"); get_tree().quit()

func _clock() -> void:
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_8_BITS; w.mix_rate = 8000; var d := PackedByteArray(); d.resize(160000); w.data = d
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = 160000; clock.stream = w; add_child(clock); clock.play()
func _s(t: float) -> Signal: return get_tree().create_timer(t).timeout
func _night() -> void:
	m.stage.stop(); m.snd.stop_loops(); m.title.leave(); m.begin(); m.snd.next_noise = 4.0; m.snd.next_odd = 40.0; m.snd.next_door = 7.0; m.snd.was = {}; _at(0.2, 0.0, 0.0)
func _at(x: float, z: float, yaw: float) -> void: m.you.place(Vector3(x, 0, z), yaw, 0.0)
func _go(n: String, arg = null, wait := 0.6, id := "") -> void:
	m.hover = {id = id, near = true, arg = null, point = m.snd._spot("desk")} if id else {}
	m.g.sound(n, arg); await _s(wait)

func _title() -> void: await _s(16)
func _calm() -> void:
	m.g.state.light_switch = true; await _s(45)
func _desk() -> void:
	_at(0.0, -0.7, 0.0); m.g.state.light_switch = true; await _s(1.5)
	m.g.act("drawer1", null); await _s(1.6); await _go("paper", null, 1.4); m.g.act("drawer1", null); await _s(1.5)
	for d in [6, 2, 0, 9]: await _go("beep", d, 0.42, "keypad")
	await _go("wrong", null, 1.0, "keypad")
	for i in 5: await _go("matrix", null, 0.32, "matrix")
	await _go("channel", null, 0.7, "cctv"); await _go("channel", null, 0.9, "cctv"); await _go("tick", null, 0.35, "year"); await _go("tick", null, 0.35, "year"); await _go("clunk", null, 0.9, "year")
	for c in 7: await _go("key2", null, randf_range(0.09, 0.2), "terminal")
	await _go("enter", null, 0.7, "terminal"); await _go("mail", null, 1.1, "terminal"); await _go("switch", null, 0.8, "screen"); m.g.state.screen = false; await _s(1.6); m.g.state.screen = true; await _go("switch", null, 1.4, "screen"); await _go("write", null, 1.0); await _go("sip", null, 1.2); await _go("chair", null, 1.6)
func _covers() -> void:
	_at(0.0, -0.6, 0.0)
	for id: String in Panels.LIST:
		await _go("cover_stuck" if id == "shape" else "cover_corner", null, 0.5); m.g.state.panels[id] = 1.0; await _go(Panels.LIST[id].sound, null, 2.2)
	m.g.state.panels.year = Panels.AJAR; await _s(1.6)
	await _go("cover_shut", null, 0.9); await _go("mains", null, 1.6); await _go("selector", null, 0.6); await _go("rewind", null, 4.4); await _go("cover_all", null, 3.2)
func _door() -> void:
	_at(0.2, -0.6, PI); await _s(5); _at(0.1, 1.1, PI); m.snd.next_door = 2.0; await _s(9)
	for i in 3: await _go("knock", null, 0.45)
	await _s(2.0); m.knocks([3, 1, 4, 2]); await _s(8.5); await _go("strain", null, 1.8, "wheel"); await _go("wheel", null, 3.4); m.snd.speak("door", "Do you know, nobody ever asked."); await _s(4)
func _telephone() -> void:
	_at(1.2, -0.7, -1.2); m.snd.play("phonering"); await _s(6.6); await _go("pickupphone", null, 1.4); m.snd.speak("caller", "Is this the door again? I was told that I could ring at any time."); await _s(5.2); await _go("hangup", null, 1.2)
	await _go("pickupphone", null, 1.8)
	for d in [1, 0, 1]: await _go("dtmf", d, 0.4, "phone")
	await _go("dial", null, 3.2); m.snd.speak("operator", "Hold the line, please."); await _s(2.2); m.snd.play("holdmusic"); await _s(9); await _go("hangup", null, 1.5)
func _voices() -> void:
	m.room.visitor = null
	for w: String in Audio.WHO: m.snd.speak(w, "Good evening. We would like there to not be a number."); await _s(4.0); m.snd.speak(w, "Is it still there?"); await _s(1.9)
func _radio() -> void:
	_at(-1.0, -1.0, 0.6); await _go("switch", null, 0.1, "radio"); m.g.state.radio.on = true
	for k in 46: m.g.state.radio.f = lerpf(106.6, 93.7, k / 45.0); await _s(0.16)
	await _s(3.0); m.snd.speak("radio", "Cloud over the northern stations, later clearing."); await _s(4.0)
	for k in 26: m.g.state.radio.f = lerpf(93.7, 89.1, k / 25.0); await _s(0.16)
	await _s(12); await _go("switch", null, 1.0, "radio"); m.g.state.radio.on = false; await _s(1.0)
func _vending() -> void:
	_at(0.7, 0.5, -1.5); await _s(1); m.g.state.vend.credit += 1; await _go("coin", null, 1.5, "vending")
	var code: String = GameRules._Codes.VEND.keys().filter(func(k): return GameRules._Codes.VEND[k].item in ["cola", "smallcan"])[0]
	m.g.act("vending", code[0]); await _s(0.45); m.g.act("vending", code[1]); await _s(3.0); m.g.act("vendtray"); await _s(1.4); await _go("kick", null, 1.6); await _go("kick", null, 2.0); await _go("pour", null, 2.0)
func _steps() -> void:
	m.g.state.light_switch = true
	for s in [[0.9, -0.3, false, 0.0], [-0.62, 0.95, false, 0.0], [0.0, 0.52, true, 0.0], [0.3, 1.7, false, 0.0], [0.9, 0.0, false, 0.2]]:
		_at(s[0], s[1], 0.0); m.g.state.rug = s[2]; m.g.state.water = s[3]; await _s(0.3)
		for i in 7: m.snd.play("step"); await _s(randf_range(0.50, 0.56))
	m.g.state.water = 0.0
func _small() -> void:
	m.g.state.small = true; await _go("shrink", null, 3.0)
	for i in 8: m.snd.play("step"); await _s(0.36)
	await _go("matrix", null, 0.8); await _go("clunk", null, 1.5); m.g.state.small = false
func _wrong() -> void:
	m.g.state.light_switch = false; m.g.state.screen = false; await _s(6)
	for f in 4: m.g.state.figure = f + 1; await _s(6.5)
	m.g.state.hiding = true; m.snd.play("locker"); await _s(9); m.g.state.hiding = false; m.g.state.figure = 0; m.snd.play("locker"); await _s(5)
func _alarm() -> void:
	m.snd.play("alarm"); m.g.state.alarm = true; await _s(8); m.g.state.water = 0.6; await _s(5); m.g.state.alarm = false; m.g.state.water = 0.0; await _s(3)
func _end(id: String) -> void:
	m.g.end(id, true); var t := 0.0; note = {id = id, lead = -1.0, by_itself = false, directed = false, scene = -1.0, card = -1.0, spoken = false}; var before: int = m.snd.talk_id
	while t < 22.0 and m.mode != m.CARD:
		await get_tree().process_frame; t += get_process_delta_time()
		if m.stage.active and note.scene < 0.0: note.scene = t; note.directed = Stage.directors.get(id) != null
		if m.snd.end_id == id and note.scene >= 0.0 and m.snd.led and note.lead < 0.0: note.lead = t; note.by_itself = m.snd.led_auto
	note.card = t; note.spoken = m.snd.talk_id != before; await _s(2.5)
