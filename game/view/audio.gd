class_name Audio
extends Node3D

const DIR := "res://assets/sfx/"
const VOICES := {control = ["wire", 0.92, -9.0], operator = ["wire", 1.35, -10.0], phone = ["wire", 1.05, -10.0], radio = ["wire", 0.85, -10.0], tape = ["wire", 0.75, -8.0], caller = ["wire", 1.55, -9.0], mum = ["wire", 1.45, -9.0], door = ["deep", 1.0, -3.0], other = ["say", 1.45, -9.0], inspector = ["say", 0.80, -8.0], fish = ["say", 2.3, -10.0], you2 = ["say", 1.0, -10.0]}
const QUIET := {tick = -8, step = -15, matrix = -7, paper = -5, cloth = -6, tockl = -20, tock = -8, key2 = -8, beep = -8, dead = -6, chair = -6, purr = -4, channel = -8}
var cache := {}
var loops := {}
var pool: Array[AudioStreamPlayer] = []
var pool3: Array[AudioStreamPlayer3D] = []
var at := Vector3.INF ## where the next sound comes from
var disco := false
var rain := false
var hold := false
var warm := false
var t := 0.0
var last_tock := -1
var scare := 0.0
var dead_quiet := 0.0

func build() -> void:
	_bus("Room", "Master"); _bus("Music", "Master"); _bus("Voice", "Master")
	var rv := AudioEffectReverb.new(); rv.room_size = 0.32; rv.damping = 0.7; rv.wet = 0.10; rv.dry = 1.0; rv.predelay_msec = 12; AudioServer.add_bus_effect(AudioServer.get_bus_index("Room"), rv)
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -0.6; AudioServer.add_bus_effect(0, lim)
	for i in 14: var p := AudioStreamPlayer.new(); p.bus = "Room"; add_child(p); pool.append(p)
	for i in 18: var p := AudioStreamPlayer3D.new(); p.bus = "Room"; p.unit_size = 2.4; p.max_distance = 30; p.attenuation_filter_cutoff_hz = 9000; p.panning_strength = 0.9; add_child(p); pool3.append(p)
	for spec in [["room", "Room"], ["hum", "Room", Vector3(0, 1.3, 1.9)], ["crt", "Room", Vector3(0, 1.4, -1.8)], ["fan", "Room", Vector3(-2.1, 0.4, -0.6)], ["breath", "Room", Vector3(0, 1.2, 2.2)], ["static", "Room", Vector3(-1.7, 0.9, -1.8)], ["rain", "Room"], ["siren", "Room", Vector3(0, 2.4, 1.8)], ["ringing", "Room"], ["drone", "Music"], ["music", "Music", Vector3(-1.7, 0.9, -1.8)], ["disco", "Music"], ["hold", "Music", Vector3(2.0, 1.4, -1.05)], ["warm", "Music"]]:
		var p: Node = AudioStreamPlayer3D.new() if spec.size() > 2 else AudioStreamPlayer.new(); p.stream = _wav("lp_" + spec[0]); p.bus = spec[1]; add_child(p)
		if p is AudioStreamPlayer3D: p.position = spec[2]; p.unit_size = 2.0
		p.volume_db = -80; loops[spec[0]] = p

func _bus(n: String, to: String) -> void: AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, n); AudioServer.set_bus_send(i, to)
func _wav(n: String) -> AudioStream:
	if not cache.has(n):
		var s: AudioStreamWAV = load(DIR + n + ".wav") if ResourceLoader.exists(DIR + n + ".wav") else null
		if s and n.begins_with("lp_"): s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
		cache[n] = s
	return cache[n]

func volume(v: float) -> void: AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, v))); AudioServer.set_bus_mute(0, v <= 0.001)

func one(n: String, db := 0.0, pitch := 1.0, pos := Vector3.INF, delay := 0.0) -> void:
	if delay > 0.0: get_tree().create_timer(delay, false).timeout.connect(func(): one(n, db, pitch, pos)); return
	var s := _wav(n)
	if s == null: return
	for k: String in QUIET: if n.begins_with(k): db += QUIET[k]; break
	if pos != Vector3.INF:
		var p := pool3[0]
		for q in pool3: if not q.playing: p = q; break
		p.position = pos; p.stream = s; p.volume_db = db + 2.0; p.pitch_scale = pitch; p.play()
	else:
		var p := pool[0]
		for q in pool: if not q.playing: p = q; break
		p.stream = s; p.volume_db = db; p.pitch_scale = pitch; p.play()

const DOOR := Vector3(0, 1.1, 1.95)
## A sound by the name the rules use.
func play(n: String, arg = null) -> void:
	var j := randf_range(0.965, 1.035)
	match n:
		"beep": one("beep%d" % clampi(int(arg) if arg != null else 1, 0, 11), 0, 1, at)
		"tone": one("tone%d" % int(arg), 0, 1, at)
		"note": one("note%d" % clampi(int(arg), 1, 8), 0, 1, at)
		"dtmf": one("dtmf" + str(arg), -8)
		"tock": one("tock%d" % (1 if arg != null and float(arg) < 10.0 else 0), 0, 1, Vector3(-0.1, 1, -1.4))
		"doorknocks":
			var d := 0.1
			for c in arg:
				for i in int(c): one("doorknock", 2, randf_range(0.94, 1.03), DOOR, d); d += 0.40
				d += 0.75
		"holdmusic": hold = true
		"hangup": hold = false; one("hangup", 0, j, at)
		"pickupphone": stop_ring(); one("pickupphone", 0, 1, at)
		"phonering": _ring()
		"step": one("step%d" % (randi() % 5), 0, randf_range(0.92, 1.08))
		"alarm": one("breaker", 0, 1, at)
		"letter", "chime", "wheel", "unlock": one(n, 0, 1, DOOR)
		_: one(n, 0, j, at)

var ring_id := 0
func _ring() -> void:
	ring_id += 1; var id := ring_id
	for i in 8:
		if id != ring_id: return
		one("phonering", 2, 1, Vector3(2.0, 1.4, -1.05)); await get_tree().create_timer(3.2, false).timeout
func stop_ring() -> void: ring_id += 1
func stop_loops() -> void: hold = false; disco = false; rain = false; warm = false; stop_ring()

## Nobody says words. It is mumbling, one syllable every three letters or so.
var talk_id := 0
func speak(who: String, text: String) -> void:
	talk_id += 1; var id := talk_id
	if not VOICES.has(who): return
	var v: Array = VOICES[who]; var n := clampi(ceili(text.length() / (6.0 if who == "door" else 3.6)), 1, 9 if who == "door" else 22)
	for i in n:
		if id != talk_id: return
		var c := text.unicode_at((i * 5) % text.length()); one("%s%d" % [v[0], c % 8], v[2], v[1] * (0.93 + (c % 7) * 0.022) * (1.0 - 0.10 * i / n), DOOR if who == "door" else Vector3.INF)
		await get_tree().create_timer(0.30 if who == "door" else 0.098 + 0.05 * float(text[mini(text.length() - 1, i * 4)] in [".", ",", "?"]), false).timeout

func _to(n: String, v: float, dt: float, sp := 4.0) -> void:
	var p: Node = loops[n]; var k: float = p.get_meta("v", 0.0); k += (v - k) * (1.0 - exp(-dt * sp)); p.set_meta("v", k)
	if k > 0.0008:
		p.volume_db = linear_to_db(k); if not p.playing: p.play()
	elif p.playing and v <= 0.0: p.stop()

func update(dt: float, g: GameRules, you: Vector3, menu: float) -> void:
	t += dt; var s := g.state; var live: bool = s.started and not s.over; dead_quiet = maxf(0.0, dead_quiet - dt); var q := 0.12 if dead_quiet > 0.0 else 1.0
	_to("room", 0.55 * q, dt); _to("hum", (0.10 if s.power.maglock else 0.0) * q, dt, 9); _to("crt", (0.10 if g.monitor_on() else 0.0) * q, dt, 20); _to("fan", (0.16 if s.power.vent else 0.0) * q, dt, 1.2)
	var near := clampf(1.0 - you.distance_to(DOOR) / 2.6, 0, 1); _to("breath", (0.55 * near * near if live else 0.35 * menu), dt, 2.0)
	_to("rain", 0.45 if (s.alarm and live) or rain else 0.0, dt); _to("siren", 0.22 if s.alarm and live else 0.0, dt, 20)
	var st := {} if not s.radio.on else GameRules._Codes.station_at(s.radio.f); var id: String = st.get("id", ""); var music: bool = live and s.radio.on and id == "music"
	_to("static", 0.0 if not s.radio.on or not live else (0.34 + 0.12 * sin(t * 3.1) if id == "static" else (0.05 if id else 0.22)), dt, 12); _to("music", 0.55 if music else 0.0, dt, 12); _to("disco", 0.6 if disco else 0.0, dt, 6); _to("hold", 0.30 if hold and live else 0.0, dt, 14); _to("warm", 0.34 if warm else 0.0, dt, 1.5)
	var dread := 0.34 * menu + (0.0 if not live else (0.05 + 0.07 * minf(1.0, s.t / 240.0) + 0.10 * clampf(s.figure / 4.0, 0, 1) + (0.10 if g.dark() else 0.0))); _to("drone", dread * (0.0 if music or disco or warm else 1.0), dt, 0.8)
	if live and s.clock_battery and int(s.real) != last_tock: last_tock = int(s.real); one("tockl", 0, 1.0 if last_tock % 2 else 0.93, Vector3(-0.95, 1.95, -1.9))
	if live and s.figure >= 3 and int(t * 1.1) != int((t - dt) * 1.1): one("heartbeat", -16 + 5 * (s.figure - 3))
