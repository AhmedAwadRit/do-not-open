class_name Audio
extends Node3D
## Everything you hear. The rules ask for a sound by name; this decides which recording of it, where it is and what is in the way.
## How the files are made: art/audio/. Why it sounds like this: docs/production/AUDIO_DIRECTION.md.

signal heard(what: String, at: Vector3) ## something in the building made a noise by itself (for captions)

const DIR := "res://assets/sfx/"
const DOOR := Vector3(0, 1.1, 1.95)
const BEHIND := Vector3(0, 1.25, 2.75)
const NOWHERE := Vector3.INF
const LEADS := preload("res://view/leads.gd")
const PLAY := 2 ## main.gd: MENU 1, PLAY 2, PAUSE 3, SCENE 4, CARD 5

## Bus, and the bus it goes to. Room: what is in here with you. Beyond: what is behind the steel.
const BUSES := [
	["Voice", "Master"], ["Effects", "Master"], ["Ambience", "Master"], ["Music", "Master"], ["Interface", "Master"],
	["Room", "Effects"], ["RoomA", "Ambience"], ["RoomV", "Voice"],
	["Beyond", "Effects"], ["BeyondA", "Ambience"], ["BeyondV", "Voice"],
]
const SLIDERS := {v_voice = "Voice", v_effects = "Effects", v_ambience = "Ambience", v_music = "Music", v_ui = "Interface"}

## Measured, not guessed (docs/production/AUDIO_QA_REPORT.md): a dozen quiet machines add up to a loud room.
const CALM := -12.0 ## the room and what runs in it
const TRIM := {Voice = 4.0, Effects = -2.5}
const EASE := {slam = -3.0, smash = -2.5}

## Where things are when the room has no better answer.
const PLACE := {
	door = DOOR, behind = BEHIND, low = Vector3(0, 0.35, 1.93), slot = Vector3(0, 0.76, 1.94), phone = Vector3(2.0, 1.4, -1.05),
	lift = Vector3(-2.2, 1.4, 0.8), shaft = Vector3(-3.4, 2.6, 0.8), radio = Vector3(-1.7, 0.9, -1.8), vent = Vector3(-2.17, 0.4, -0.5),
	clock = Vector3(-0.95, 1.95, -1.9), vending = Vector3(1.75, 1.0, 0.6), fusebox = Vector3(-2.1, 1.49, -0.66), desk = Vector3(-0.05, 0.95, -1.36),
	monitor = Vector3(0, 1.45, -1.85), intercom = Vector3(0.98, 1.36, 1.9), bell = Vector3(0.98, 1.14, 1.95), alarm = Vector3(-1.09, 1.87, 1.93),
	smoke = Vector3(0.85, 2.5, 0.45), punch = Vector3(-2.08, 1.28, 0.07), locker = Vector3(-1.68, 1.0, 1.9), hatch = Vector3(0, 0.02, 0.52),
	rug = Vector3(-0.62, 0.02, 0.95), window = Vector3(1.64, 1.72, 1.9), plant = Vector3(1.8, 0.35, 1.62), bulb = Vector3(-0.1, 2.0, 0.12),
	up = Vector3(0.6, 5.5, 0.4), wall_l = Vector3(-3.2, 1.4, -1.2), wall_r = Vector3(3.2, 1.0, -0.4), drawers = Vector3(0.75, 0.6, -1.2), cat = Vector3(0.4, 0.1, 0.2),
}
## Sounds that always come from the same thing.
const FROM := {
	wheel = "door", bolt = "door", unlock = "door", groan = "door", creak = "door", slam = "door", strain = "door", rattle = "door", locked = "door", chime = "door", doorknock = "door", knock = "door",
	axedoor = "door", letter = "slot", catflap = "low", flap = "slot", shaker = "door", thud = "door", key = "door", mugdoor = "door", gasp = "door", hinge = "door",
	door_move = "behind", door_drag = "behind", door_nail = "door", door_answer = "door",
	ding = "lift", liftmove = "lift", punch = "punch", locker = "locker", locker_shut = "locker", coat = "locker", fusebox = "fusebox", breaker = "fusebox", contactor = "desk", relay = "fusebox",
	hatch = "hatch", rug = "rug", shutter = "desk", lever = "desk", mains = "mains", selector = "linebox", cover_all = "desk", rewind = "logger", bigbutton = "desk", drawer = "drawers", drawer_shut = "drawers", drawer_stuck = "drawers",
	vend = "vending", vendslide = "vending", kick = "vending", chute = "vending", solenoid = "vending", vendkey = "vending", glassbreak = "vending",
	phonering = "phone", pickupphone = "phone", hangup = "phone", dial = "phone", doorphone = "behind",
	tape = "radio", tapestop = "radio", clockstop = "clock", wind = "clock", tockl = "clock", smokechirp = "smoke", soil = "plant", kettle = "kettle", kettleclick = "kettle", steam = "kettle",
	splash = "tank", sprinkle = "tank", tapglass = "tank", spark = "fusebox", meow = "cat", purr = "cat", alarmbell = "alarm", cord = "bulb", tune = "desk", far_lift = "shaft",
}
## Never bent in pitch: they are notes, or clues.
const TUNED := ["beep", "tone", "note", "dtmf", "dial", "tune", "chime", "mail", "chirp", "holdmusic", "end_", "newending", "phonering", "doorphone", "ding", "wrong", "strike"]
## Paper and desk work outside a shift belong to the menus.
const DESKWORK := ["paper", "scrape", "drawer", "tick", "click", "stampdown", "newending"]

## The room and the building when nothing is happening: file, where, how loud.
const LOOPS := {
	bd_deep = ["", "RoomA"], bd_vent = ["", "RoomA"], bd_plant = ["", "RoomA"], bd_drone = ["", "Ambience"], bd_tension = ["", "Ambience"], bd_whine = ["", "Ambience"], lp_hush = ["", "Ambience"],
	lp_crt = ["monitor", "RoomA"], lp_maglock = ["door", "RoomA"], lp_fusebox = ["fusebox", "RoomA"], lp_lamp = ["bulb", "RoomA"], lp_fridge = ["vending", "RoomA"], lp_fan = ["vent", "RoomA"], lp_terminal = ["terminal", "RoomA"], lp_aquarium = ["tank", "RoomA"],
	lp_presence = ["behind", "BeyondA"], lp_breath = ["behind", "BeyondA"], lp_beyond = ["behind", "BeyondA"],
	lp_rain = ["", "RoomA"], lp_siren = ["alarm", "Room"], lp_static = ["radio", "Room"], lp_carrier = ["radio", "Room"], lp_music = ["radio", "Music"], lp_line = ["phone", "Room"], lp_hold = ["phone", "Music"], lp_warm = ["", "Music"], lp_disco = ["", "Music"],
}

## What the building does by itself: name, place, level, how often.
const BUILDING := [
	["far_pipe", "wall_l", 0, 3], ["far_pipe", "wall_r", -2, 2], ["far_metal", "up", 0, 2], ["far_door", "up", 0, 2], ["far_lift", "shaft", 0, 2], ["pipe_water", "wall_r", 0, 3], ["ceiling", "up", 0, 2],
	["relay", "fusebox", -3, 2], ["drip", "vent", -4, 1], ["far_steps", "up", -1, 1],
]
## What does not have a reason: name, place, level, how often, from which hour.
const ODD := [
	["far_voice", "vent", 0, 2, 1.0], ["wall_scratch", "wall_r", 0, 2, 0.6], ["door_nail", "door", -4, 3, 0.4], ["door_drag", "behind", -2, 2, 0.4], ["fig_step", "back", -9, 2, 2.0], ["whisper", "back", -8, 1, 3.0], ["far_steps", "behind", 0, 2, 1.0], ["breath", "back", -12, 1, 3.5],
]

# ---------------------------------------------------------------- endings
## Words of the little score below:
##   bed:db              a long bed for as long as the scene lasts
##   ~name:db:a:b        again and again, a to b seconds apart
##   @sec name:db        once, that long after the scene began (or the door, for places)
## Where the door leads. These are behind the steel until it opens.
const BEYOND := {
	"boxes": "e_hall:-6 ~squeak:-14:2:4 ~scrape:-14:3:7", "audit": "e_office:-4 ~write:0:0.9:2.2 ~paper:-2:3:5 @1 v_other:-6", "party": "e_party:0 ~applause:-14:6:9 ~glass:-6:2:4",
	"water": "e_water:0 e_under:-6 ~bubble:-3:1.5:4 ~groan:-20:5:9", "bedroom": "e_cosy:-2 ~clockstop:-24:9:12 ~wood:-10:4:8", "morning": "e_morning:0 ~v_mum:-14:4:7", "hell": "e_hell:0 ~chirp:-10:2:4 ~chains:-10:3:6 ~v_operator:-12:3:5",
	"vent": "e_hall:-4 lp_fan:-4 ~far_metal:4:2:4", "tally": "e_tile:-3 ~write:-2:0.9:1.6 ~door_nail:0:2:4", "guards": "e_office:-6 ~chair:-3:2:4 ~v_other:-6:2:4 ~sip:-6:3:6", "ladder": "e_hall:-6 ~clunk:-6:1.6:3 ~v_other:-8:3:5",
	"clocks": "e_clocks:0 ~ding:-10:3:6", "void": "e_void:4 ~hush:-6:4:7", "booth": "e_booth:0 ~v_radio:-2:2.4:4 ~beep4:-12:1:1.6", "slam": "e_grin:-6", "flicker": "e_screens:-4", "nested": "e_hall:-6 ~creak:-12:3:6", "mops": "e_tile:-4 ~drip:-2:0.8:2 ~clink:-10:3:6",
	"pinkwall": "e_light:-6 ~soil:-10:2:4", "selfroom": "bd_deep:4 lp_crt:0 ~breath:-6:3:4 ~chair:-10:3:6", "signs": "e_hall:-6 ~swing:-12:2:4 ~paper:-6:2:4", "mouth": "e_mouth:2 ~squelch:-2:1.2:3 ~teeth:-6:2.5:5 ~growl:-8:3:6 @4.6 gulp:0",
	"blueempty": "bd_deep:4 lp_crt:0 e_light:-10 ~clockstop:-20:8:9", "bluemeet": "e_mirror:-4 ~breath:-6:2.5:4 @3 gasp_me:-2", "hallway": "e_cosy:-2 ~v_mum:-12:3:6 ~clink:-8:3:5", "beds": "e_nursery:0 ~breath:-6:1.2:2.6 ~cloth:-6:2:4", "mirror": "e_mirror:0 ~breath:-4:3:4", "spiral": "e_spiral:0 ~step_far:-4:0.7:0.9",
	"stars": "e_stars:2 e_void:-6 ~far_voice:0:5:8", "cats": "e_cats:0 ~meow:-2:0.7:2.2 ~purr:-4:2:3", "dot": "e_void:-2 ~drip:-6:3:5", "lab": "e_lab:0 ~v_other:-6:2.5:4 ~enter:-10:1:2.4", "choir": "e_choir:0", "server": "e_server:0 ~relay:-3:0.4:1.3 ~chirp:-10:2:4 ~enter:-14:2:5", "screenroom": "e_screens:0 ~channel:-10:2:4",
	"inside": "e_stone:-2 bd_deep:3 ~doorknock:-6:4:6", "bluefear": "e_mirror:-6 lp_crt:-2 ~breath:-2:1.6:2.6 ~mybreath:-6:2:3", "outside": "e_wind:0 e_morning:-8 ~far_voice:-2:6:9", "comedy": "e_stage:0 ~applause:-6:4:6 ~v_other:-8:2.5:4", "nook": "e_cosy:0 ~sip:-6:3:5 ~v_door:-8:4:6", "decorator": "e_hall:-8 ~write:-4:1.2:2 ~foam:-16:2:4 @2.4 gasp_me:-4",
	"bluegiant": "e_giant:2 ~step_heavy:2:2.4:4 ~growl:-6:4:7", "light": "e_light:0", "hallwayman": "e_cosy:-6 ~step_wood:-6:0.6:0.8 ~cloth:-8:2:4", "colours": "e_choir:-6 e_light:-4 ~chime:-14:1:2", "checklist": "e_office:-3 ~write:-1:0.8:1.4", "lampdoor": "e_light:-4 ~relay:0:0.2:0.7", "grin": "e_grin:2 ~teeth:-3:1.6:3.4 ~growl:-6:3:6 @4 stinger:-10",
	"delivery": "e_hall:-2 ~clunk:-6:1.8:3 ~v_other:-6:2:4 ~chains:-9:3:5", "devgrid": "e_grid:0 ~beep2:-14:1:2", "record": "e_wind:-12 lp_static:-4 ~screw:-8:3:5", "final": "e_light:0 e_void:-4", "dark": "e_stone:0 bd_deep:2 ~breath:-4:3.5:5 @3 door_drag:0", "cosy": "e_cosy:0 ~sip:-8:3:6", "pinkroom": "e_cosy:-4 ~breath:-10:3:5",
}
## What happens in the room itself. These are in here with you.
const EFFECTS := {
	"alarm": "lp_siren:-4", "thud": "@0.4 rumble:-10", "snap": "@0.7 keydrop:-4", "eggs": "@1.2 clunk:-6 @2.2 clink:0", "confetti": "~chime:-16:0.5:1", "blackout": "e_void:-2 ~hush:-8:4:6", "notes": "@3.2 v_low:0", "smash": "@0.5 screwdrop:-2", "bell": "@1.6 chime:-4",
	"visitor": "e_lift:-10 @2 step_concrete:0 @2.6 step_concrete:0 @3.4 v_other:-3", "police": "@0.2 ding:0 ~v_operator:-8:1.4:2.4 ~step_heavy:-8:0.7:1.1", "flashes": "e_crowd:-4 ~camera:-5:0.2:0.7", "trolley": "@0.6 rattle:-12 @1.6 rattle:-14 @2.6 clink:-2", "mail": "~chirp:-6:0.3:1.2", "static": "lp_static:0 ~sweep:-6:2:4",
	"disco": "~applause:-20:4:6", "uvdoor": "~write:-3:0.6:1.3 e_choir:-20", "locker": "~mybreath:-3:2.4:3.2 @5.5 step_far:0 @6.2 step_far:2 @6.9 step_far:3", "knocks": "", "eye": "e_giant:-8 ~squelch:-14:3:5", "hole": "e_stone:0 ~soil:-2:1:2.4", "flood": "e_water:-4 lp_rain:0 ~groan:-14:4:7", "off": "@0.2 mains:0 ~hush:-4:3:5",
	"darkguards": "e_nursery:-6 ~breath:-8:0.8:1.8 @3.4 cloth:0", "melt": "~letter:-10:1.4:2.6 ~crumple:-3:0.8:2 ~squelch:-10:1.6:3", "click": "@0.4 contactor:0 @3 hush:0", "blue": "e_mirror:-8 ~breath:-10:3:5", "frost": "e_frost:0 ~far_metal:4:1.4:3", "daylight": "e_morning:-2", "spark": "~spark:-4:0.2:0.9", "plant": "e_morning:-10 ~woodcrack:-14:1.4:2.4 ~strain:-10:1:2.2",
	"fish": "lp_aquarium:6 ~bubble:0:1.5:3", "hatch": "e_crowd:-4 e_hell:-14 @1.6 far_voice:8", "mirror": "e_mirror:0 @2.2 cloth:0 @4 step_concrete:-4", "vendslide": "@2.4 e_:0", "shake": "~heartbeat:0:0.36:0.44 ~teeth:-12:0.6:1.2 lp_hush:4", "coin": "@0.2 coinflip:0 @1.5 coinspin:0 @4.4 hush:0", "footprints": "e_stone:-6 ~breath:-8:2.6:4", "matrix": "~relay:0:0.06:0.3", "xmark": "e_grin:-14",
	"puppet": "~bones:-10:0.9:1.8 @2 gasp_me:0", "liftoff": "e_rocket:2 ~woodcrack:-8:0.7:1.6 ~groan:-8:2:4", "drill": "~step_concrete:-5:0.2:0.4 ~v_other:-9:0.8:1.8 ~chair:-8:0.6:1.6", "reader": "lp_crt:4 ~enter:-6:2:4 ~breath:-10:3:5", "reset": "e_machine:-6", "behind": "@3.2 breath:2 ~fig_step:-4:1.1:1.4", "reflection": "e_mirror:-4 @3 fig_step:0", "signal": "@6 v_low:0", "doorfall": "@2.6 rumble:-6",
}
## Where the camera goes.
const CAMERA := {
	"lift": "e_lift:-3", "sit": "", "fall": "@0.6 hush:0", "pedestal": "", "step": "", "descend": "e_lift:0 e_stone:-3 ~groan:-10:2:4 ~far_metal:4:1.2:2.6", "doorstare": "", "fadeaway": "e_void:0 @2.2 breath:-6", "cctv": "lp_crt:4 lp_static:-14", "spin": "", "spinfast": "", "letterbox": "~breath:-4:3:4.5", "peep": "", "flap": "~breath:-4:2.6:4",
	"hollow": "e_stone:2 ~soil:-6:2:4 ~door_nail:0:3:5", "float": "e_under:0 ~bubble:-2:0.8:2.2", "sleep": "e_nursery:-8 @5 breath:-6", "window": "e_wind:-8", "camera": "lp_crt:4", "ascend": "e_wind:-4 e_morning:-8", "tank": "lp_aquarium:8", "hatch": "e_wind:-10", "mirror": "", "vend": "lp_fridge:6", "vent": "lp_fan:4 @6 e_cosy:-6 ~rattle:-20:1.2:2", "mouse": "e_cosy:-8 ~squeak:-16:2:4",
	"stomp": "~step_heavy:0:0.5:0.6", "turn": "", "museum": "e_hall:-2 e_crowd:-12 ~step_concrete:-8:0.5:1.1 ~camera:-8:2:4", "statue": "e_hall:0 ~step_concrete:-10:0.6:1.3 ~far_voice:4:3:5", "console": "",
}
## And a few that want something of their own.
const SPECIAL := {
	"abandoned": "@3.6 lp_breath:2", "stolefish": "~bubble:-16:2:4", "evacuation": "lp_rain:-8 e_crowd:-14", "betweenfloors": "e_stone:0", "instincts": "e_morning:-10", "bedrock": "e_stone:3", "asleep": "~breath:-8:3.2:4", "policy": "~write:-10:0.8:1.4",
}
## The rules' names for a few things that are really another recording.
const ALIAS := {wood = "step_wood"}

var at := NOWHERE ## where the next sound comes from
var disco := false
var rain := false
var hold := false
var warm := false
var t := 0.0
var last_tock := -1
var scare := 0.0
var dead_quiet := 0.0 ## seconds for which the building holds its breath
var missing := {} ## names nobody has recorded: must stay empty

var files := {} ## family -> [paths]
var cache := {} ## path -> stream
var queue := [] ## paths still to be read, a few at a time
var bag := {} ## family -> what is left before it may repeat
var pool: Array[AudioStreamPlayer] = []
var pool3: Array[AudioStreamPlayer3D] = []
var loops := {} ## name -> player
var room: Node
var stage: Node
var ears := Vector3(0, 1.6, 0)

func build() -> void:
	room = get_parent().get("room") if get_parent() else null
	stage = get_parent().get("stage") if get_parent() else null
	_mixer()
	_index()
	for i in 14:
		var p := AudioStreamPlayer.new(); p.bus = "Room"; add_child(p); pool.append(p)
	for i in 26:
		var p := AudioStreamPlayer3D.new(); _shape(p); add_child(p); pool3.append(p)
	for n: String in LOOPS: _loop(n, LOOPS[n][0], LOOPS[n][1])

func _shape(p: AudioStreamPlayer3D) -> void:
	p.unit_size = 2.6; p.max_db = 3.0; p.max_distance = 26.0; p.panning_strength = 0.85; p.attenuation_filter_cutoff_hz = 11000.0; p.attenuation_filter_db = -14.0; p.bus = "Room"

# ---------------------------------------------------------------- the desk where it is all mixed
func _mixer() -> void:
	for b: Array in BUSES:
		if AudioServer.get_bus_index(b[0]) >= 0: continue
		AudioServer.add_bus(); var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b[0]); AudioServer.set_bus_send(i, b[1])
		if b[1] == "Master":
			if b[0] != "Interface": _add(b[0], AudioEffectLowPassFilter.new()); AudioServer.set_bus_effect_enabled(i, 0, false) # a locker door, water, or somebody's hands over your ears
		elif String(b[0]).begins_with("Room"):
			var r := AudioEffectReverb.new(); r.room_size = 0.36; r.damping = 0.62; r.spread = 0.9; r.hipass = 0.12; r.predelay_msec = 9.0; r.predelay_feedback = 0.1; r.dry = 1.0; r.wet = 0.07; _add(b[0], r)
		else:
			var f := AudioEffectLowPassFilter.new(); f.cutoff_hz = 220.0; f.resonance = 0.4; f.db = AudioEffectFilter.FILTER_12DB; _add(b[0], f)
			var r := AudioEffectReverb.new(); r.room_size = 0.86; r.damping = 0.38; r.spread = 1.0; r.hipass = 0.05; r.predelay_msec = 38.0; r.predelay_feedback = 0.25; r.dry = 0.85; r.wet = 0.34; _add(b[0], r)
	if AudioServer.get_bus_effect_count(0) == 0:
		var c := AudioEffectCompressor.new(); c.threshold = -34.0; c.ratio = 3.5; c.gain = 9.0; c.attack_us = 4000.0; c.release_ms = 320.0; _add("Master", c); AudioServer.set_bus_effect_enabled(0, 0, false)
		var l := AudioEffectHardLimiter.new(); l.ceiling_db = -0.8; l.pre_gain_db = 0.0; l.release = 0.12; _add("Master", l)

func _add(bus: String, e: AudioEffect) -> void: AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), e)
func _fx(bus: String, i: int) -> AudioEffect: return AudioServer.get_bus_effect(AudioServer.get_bus_index(bus), i)

func volume(v: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, v))); AudioServer.set_bus_mute(0, v <= 0.001)

func volumes(sett: Dictionary) -> void:
	volume(sett.get("volume", 0.8))
	for k: String in SLIDERS:
		var i := AudioServer.get_bus_index(SLIDERS[k]); var v: float = sett.get(k, 1.0)
		if i > 0: AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, v)) + TRIM.get(SLIDERS[k], 0.0)); AudioServer.set_bus_mute(i, v <= 0.001)
	amb_db = linear_to_db(maxf(0.0001, float(sett.get("v_ambience", 1.0)))); AudioServer.set_bus_effect_enabled(0, 0, bool(sett.get("night", false)))
var amb_db := 0.0

# ---------------------------------------------------------------- recordings
## The folder is read once. "paper_1.wav … paper_8.wav" are one family; an exported game lists them as .import files.
func _index() -> void:
	var seen := {}
	for f in DirAccess.get_files_at(DIR):
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if seen.has(f) or f.get_extension() not in ["wav", "ogg"]: continue
		seen[f] = true; var n := f.get_basename(); var cut := n.rfind("_"); var fam := n
		if cut > 0 and n.substr(cut + 1).is_valid_int(): fam = n.left(cut)
		if not files.has(fam): files[fam] = []
		files[fam].append(DIR + f); queue.append(DIR + f)
	queue.sort_custom(func(a, b): return _weight(a) < _weight(b))
func _weight(p: String) -> int: var n := p.get_file(); return 0 if n.begins_with("bd_") or n.begins_with("lp_") else 2 if n.begins_with("e_") or n.begins_with("end_") else 1

## Does anybody know this name?
func has(n: String) -> bool: return not _family(n).is_empty()

func _family(n: String) -> Array:
	if files.has(n): return files[n]
	if n.begins_with("step"): return files.get("step_lino", [])
	return []

func _stream(path: String) -> AudioStream:
	if not cache.has(path):
		var s: AudioStream = load(path); var n := path.get_file()
		if s is AudioStreamOggVorbis and (n.begins_with("lp_") or n.begins_with("bd_") or n.begins_with("e_")): s.loop = true
		cache[path] = s
	return cache[path]

## Another one than last time: a bag is emptied before anything repeats, and a new bag never starts with the last one.
## A name nobody has recorded: silent in the finished game, said aloud while it is being made. tests/sounds.gd finds them before anybody plays.
func _none(n: String) -> void:
	missing[n] = true
	if OS.is_debug_build(): print("NO SOUND CALLED ", n)

func _pick(n: String) -> AudioStream:
	var all := _family(n)
	if all.is_empty():
		if n and not missing.has(n): _none(n)
		return null
	if all.size() == 1: return _stream(all[0])
	var b: Dictionary = bag.get_or_add(n, {left = [], last = ""})
	if b.left.is_empty():
		b.left = all.duplicate(); b.left.shuffle()
		if b.left[-1] == b.last: b.left.push_front(b.left.pop_back())
	b.last = b.left.pop_back()
	return _stream(b.last)

## A few files each frame while the title is on, so that nothing has to be read when it is needed.
func _read_ahead() -> void:
	if Chamber.reading: return
	for p: String in queue.slice(0, 8): # eight on their way at any time
		if cache.has(p): queue.erase(p); continue
		match ResourceLoader.load_threaded_get_status(p):
			ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				if ResourceLoader.load_threaded_request(p) != OK: queue.erase(p)
			ResourceLoader.THREAD_LOAD_IN_PROGRESS: pass
			_:
				queue.erase(p); var kept := ResourceLoader.load_threaded_get(p) # held, or _stream would read it a second time
				if kept: _stream(p)

# ---------------------------------------------------------------- one sound
func _mode() -> int: var m = get_parent().get("mode"); return m if m is int else PLAY
func _hover() -> Dictionary: var h = get_parent().get("hover"); return h if h is Dictionary else {}
func _spot(n: String) -> Vector3:
	if n == "": return NOWHERE
	if n == "back":
		var c := get_viewport().get_camera_3d()
		return ears + (c.global_basis.z if c else Vector3.BACK) * 1.1 + Vector3(randf_range(-0.5, 0.5), -0.3, 0)
	if room and n in ["kettle", "tank", "terminal", "cat", "plant", "clock", "radio", "mains", "linebox", "logger"]:
		var o = room.n.get(n)
		if o is Node3D and o.is_inside_tree(): return o.global_position
	return PLACE.get(n, PLACE.desk)

## The old door in, still used by everybody: a name, louder or softer, higher or lower, somewhere, later.
func one(n: String, db := 0.0, pitch := 1.0, pos := NOWHERE, delay := 0.0, bus := "") -> Node:
	if delay > 0.0: get_tree().create_timer(delay, false).timeout.connect(func(): one(n, db, pitch, pos, 0.0, bus)); return null
	if n.begins_with("step") and n.length() == 5: n = "step_wet" if stage and stage.active and stage.id == "lookedaway" else "step_concrete"
	var lead := n.begins_with("x_")
	if lead: _scene_now()
	var mine := lead and n == "x_" + end_id
	if mine and led_auto: return null # it has been heard; once is enough
	if lead:
		var row: Array = LEADS.TABLE.get(n.substr(2), ["", "", "", ""])
		if pos == NOWHERE: pos = _lead_place(row[2])
		if bus == "": bus = row[3] if row[3] else "Room"
	db += LEADS.GAIN.get(n, 0.0) - (TRIM.Voice if bus == "RoomV" else 0.0) if lead else EASE.get(n, 0.0)
	n = ALIAS.get(n, n); var s := _pick(n); var on: Node
	if s == null: return null
	if bus == "": bus = _bus_for(n)
	if pos == NOWHERE and bus != "Interface" and FROM.has(n) and ears.z < 20.0: pos = _spot(FROM[n])
	if bus == "Room" and pos != NOWHERE and pos.z > 2.15 and pos.z < 20.0 and not lead: bus = "Beyond"
	if bus == "Interface" or pos == NOWHERE:
		var p := pool[0]
		for q in pool: if not q.playing: p = q; break
		p.stream = s; p.bus = bus; p.volume_db = db; p.pitch_scale = pitch; p.play(); on = p
	else:
		var p := pool3[0]
		for q in pool3: if not q.playing: p = q; break
		var o := 0.0 if lead else _blocked(pos); p.position = pos; p.stream = s; p.bus = bus; p.volume_db = db + 2.0 - 5.0 * o; p.max_db = p.volume_db + 1.0; p.pitch_scale = pitch; p.attenuation_filter_cutoff_hz = lerpf(11000.0, 1500.0, o); p.play(); on = p
	if mine: led = true; lead_node = on
	return on

func _bus_for(n: String) -> String:
	if n.begins_with("end_"): return "Music"
	if _mode() != PLAY and n in DESKWORK and not (stage and stage.active and not stage.done): return "Interface"
	if n.begins_with("v_") or n.begins_with("vq_"): return "RoomV"
	return "Room"

## Is something solid between you and it? One ray, and only for things more than a step away.
func _blocked(pos: Vector3) -> float:
	var d := pos - ears; var far := d.length()
	if far < 0.9 or far > 12.0 or not is_inside_tree(): return 0.0
	var w := get_world_3d()
	if w == null or w.direct_space_state == null: return 0.0
	var h := w.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ears + d / far * 0.2, pos - d / far * 0.45, Room.L_WORLD))
	return 0.0 if h.is_empty() else 1.0

func _tuned(n: String) -> bool:
	for k: String in TUNED: if n.begins_with(k): return true
	return false

## A sound by the name the rules use.
func play(n: String, arg = null) -> void:
	if n == "slam" and end_id == "bruteforce" and not led: _lead(); return # the picture's slam is the leading one
	var h := _hover(); var id: String = str(h.get("id", "")); var s := _state(); var p := at
	if n != "step": calm_for = maxf(calm_for, 2.5)
	match n:
		"beep":
			one("key_dn" if id != "vending" else "vendkey", -3, 1, p); one("beep%d" % clampi(int(arg) if arg != null else 1, 0, 11), -3, 1, p, 0.012); one("key_up", -4, 1, p, 0.13)
		"tone": one("tone%d" % int(arg), 0, 1, p)
		"note": one("note%d" % clampi(int(arg), 1, 8), 0, 1, p)
		"dtmf": one("key_dn", -10, 1.1, p); one("dtmf" + str(arg), 0, 1, _spot("phone"), 0.01); one("key_up", -11, 1.1, p, 0.17)
		"tock": one("tock%d" % (1 if arg != null and float(arg) < 10.0 else 0), 0, 1, _spot("desk"))
		"doorknocks":
			var d := 0.1
			for c in arg:
				for i in int(c): one("doorknock", -1.5, randf_range(0.97, 1.02), DOOR, d); d += 0.40
				d += 0.75
		"knock": _knock.call_deferred()
		"holdmusic": hold = true
		"hangup": hold = false; off_hook = 0.0; one("hangup")
		"pickupphone": stop_ring(); off_hook = 3600.0; one("pickupphone")
		"phonering": _ring()
		"alarm": one("breaker", 0, 1, _spot("alarm")); one("alarmbell", -4, 1, _spot("alarm"), 0.25)
		"step": _step()
		"unlock":
			if id in ["drawer2", "safe"]: _go("unlock_key" if id == "drawer2" else "unlock_safe", p)
			else: _go("unlock", NOWHERE); _go("bolt", NOWHERE, -5, 0.22)
		"drawer":
			var k := id.trim_prefix("drawer"); var shut: bool = k in ["1", "2"] and _mode() == PLAY and not s.drawer[int(k)]
			_go("drawer_shut" if shut else "drawer", p)
		"locker":
			if id == "fusebox": _go("fusebox", NOWHERE)
			elif id == "safe": _go("locker", p, -4, 0.35)
			elif s and s.hiding: _go("locker", NOWHERE); _go("locker_shut", NOWHERE, 0, 0.62); _go("coat", NOWHERE, -6, 0.3)
			else: _go("locker", NOWHERE)
		"strain":
			if id == "drawer3": _go("drawer_stuck", p)
			else: _go("strain", NOWHERE); _go("bolt", NOWHERE, -10, 0.3)
		"wheel":
			_go("wheel", NOWHERE); _go("groan", NOWHERE, -11, 0.9)
			for i in 3: _go("bolt", NOWHERE, -7 - i, 0.30 + 0.27 * i)
		"tape": _go("tape", _spot("logger") if touched == "logger" else NOWHERE)
		"bolt": # three of them on one crank
			for i in 3: _go("bolt", NOWHERE, -1.5 * i, 0.07 * i)
		"paper": _go({binders = "binder", cards = "cards", p_parcel = "parcel"}.get(id, "paper"), p)
		"switch": _go({lightswitch = "cord", screen = "rocker", radio = "knob"}.get(id, "switch"), p)
		"click": _go({panic = "bigbutton", clock = "tick", phone = "key_dn"}.get(id, "click"), p)
		"cloth": _go({rug = "rug", coat = "coat"}.get(id, "cloth"), NOWHERE)
		"flap": _go("catflap" if id == "catflap" else "flap", NOWHERE)
		"tick": _go({thermostat = "thermo", year = "counter", tank = "tapglass"}.get(id, "tick"), p)
		"clunk": _go("counterset" if id == "year" else "clunk", _spot("desk") if id == "year" else p)
		"chirp": _go("smokechirp" if id == "smoke" else "chirp", p if id == "smoke" else _spot("terminal"))
		"breaker": _go("breaker", p); _go("contactor", _spot("desk") if id == "fusebox" else NOWHERE, -9, 0.06)
		"screw": _go("screw", p); _go("screwdrop", p, -4, 0.9)
		"coin":
			if machine and _credit() > machine_credit: pass # it goes into the machine, which says so itself
			else: _go("coin", p)
		"vend":
			if machine == null or (stage and stage.active and not stage.done): _go("vend", _spot("vending"))
		"kick":
			_go("kick", _spot("vending"))
			if machine and int(_state().vend.kicks) == 2: one("vend_cup", 0, 1, _spot("vending"), 0.42) # it pays out
		"key2", "enter", "mail": _go(n, _spot("terminal"))
		"matrix": _go("matrix", p); _go("relay", _spot("desk"), -10, 0.02)
		"tape": _go("tape", _spot("desk") if id == "logger" else NOWHERE)
		"spark": _go("spark", _spot("desk") if id == "keypad" else NOWHERE)
		_:
			if n.begins_with("x_"): one(n) # it knows its place
			elif n.begins_with("q_"): _quiet(n.substr(2))
			elif n.begins_with("cover_") and n != "cover_all": cover_ms = Time.get_ticks_msec(); one(n, randf_range(-1.0, 0.6), COVER_PACE.get(n, 1.0) * randf_range(0.985, 1.015), _cover(n, h))
			else:
				if n == "cover_all": cover_ms = Time.get_ticks_msec() + 2500
				_go(n, p)

func _go(n: String, pos: Vector3, db := 0.0, delay := 0.0) -> void:
	var j := 1.0 if _tuned(n) else randf_range(0.97, 1.03)
	one(n, db + (0.0 if _tuned(n) else randf_range(-1.0, 0.6)), j, pos, delay)

## The recording is slowed until its stop meets the stop of the metal (desk.gd, MOVE).
const COVER_PACE := {cover_roll = 0.89, cover_turn = 0.88, cover_drawer = 0.84, cover_screws = 0.91, cover_leaves = 0.87, cover_dial = 0.89, cover_hinge = 0.94}
## A cover is where its well is, whether you are touching it or not.
func _cover(n: String, h: Dictionary) -> Vector3:
	if h.has("point") and str(h.get("id", "")).begins_with("pn_"): return h.point
	for id: String in Panels.LIST:
		if Panels.LIST[id].get("sound") == n: var w: Array = Panels.LIST[id].well; return Room.desk_at((w[0] + w[2]) * 0.5, (w[1] + w[3]) * 0.5, 0.0).origin
	return h.get("point", PLACE.desk)

# ---------------------------------------------------------------- your feet
var stood := 0.0
func _step() -> void:
	var s := _state(); var f := Vector2(ears.x, ears.z); var on := "step_lino"
	if s:
		if s.water > 0.03: on = "step_wet"
		elif s.rug and f.distance_to(Vector2(0, 0.52)) < 0.42: on = "step_hatch"
		elif not s.rug and f.distance_to(Vector2(PLACE.rug.x, PLACE.rug.z)) < 0.55: on = "step_rug"
		elif ears.z > 1.45: on = "step_concrete"
	var small: bool = s and s.small
	var you: Variant = get_parent().get("you"); var low: bool = you != null and you.get("crouched") == true # on your heels you put your feet down softly
	one(on, -10.0 if small else randf_range(-2.0, 0.0) - (9.0 if low else 0.0), 1.7 if small else randf_range(0.94, 1.06) * (0.94 if low else 1.0)); stood = 0.0
	if randf() < 0.45: one("cloth", -11, randf_range(0.95, 1.2))
	if follow > 0.0: one("step_rug", -3, 0.88, _behind_you(), 0.09)

# ---------------------------------------------------------------- the telephone
var ring_id := 0
var bell: Node
var off_hook := 0.0
func _ring() -> void:
	ring_id += 1; var id := ring_id
	for i in 8:
		if id != ring_id: return
		bell = one("phonering", 2); await get_tree().create_timer(3.2, false).timeout
func stop_ring() -> void:
	ring_id += 1
	if bell and bell.playing and _family("phonering").has(bell.stream.resource_path): _let_go(bell)
	bell = null
func stop_loops() -> void: hold = false; disco = false; rain = false; warm = false; off_hook = 0.0; stop_ring(); talk_id += 1; talk_key = ""; ending_stop()

# ---------------------------------------------------------------- people who say no words
## Whose voice it is, where it comes from, and how loud. The files are already a telephone, a wire or a throat.
const WHO := {
	control = ["intercom", 0.0], operator = ["", 0.0], phone = ["", 0.0], caller = ["", 0.0], mum = ["", 0.0], radio = ["radio", 2.0], tape = ["desk", 1.0],
	door = ["door", -1.0], other = ["face", 0.0], inspector = ["face", 1.0], fish = ["tank", 0.0], you2 = ["face", 0.0],
}
var talk_id := 0 ## goes up by one for every voice that really starts
var talk_key := "" ## who|words that are being spoken now
## The captions say when (ui.gd: voiced), so voices follow one another. The same words never start again over themselves, and somebody without a recorded voice (you) cuts nobody off.
func speak(who: String, text: String) -> void:
	if not WHO.has(who) or text.is_empty(): return
	var key := who + "|" + text; if key == talk_key: return
	hush_voice(); talk_id += 1; talk_key = key; var id := talk_id; await _talk(who, text, id); if id == talk_id: talk_key = ""
func hush_voice() -> void:
	talk_key = ""; for p in talking: if is_instance_valid(p) and p.playing: _let_go(p)
	talking = []
func _talk(who: String, text: String, id: int) -> void:
	var want := clampf(text.length() * (0.085 if who == "door" else 0.056), 0.6, 9.0); var ask := text.strip_edges().ends_with("?"); var plain := "v_" + who; var up := "vq_" + who
	if who == "door" and want > 2.0: one("v_low", -6, 1, DOOR)
	while want > 0.35:
		var last := ask and want < 2.6 and has(up); var s := _phrase(up if last else plain, want)
		if s == null: return
		talking.append(_say(s, who)); var d := s.get_length(); want -= d + 0.2
		await get_tree().create_timer(d + (randf_range(0.12, 0.34) if want > 0.35 else 0.0), false).timeout
		if id != talk_id: return
var talking := []
var said := {}
## The recording nearest in length to what is on the screen, but not the one you have just heard.
func _phrase(n: String, want: float) -> AudioStream:
	var best: AudioStream = null; var cost := INF
	for p: String in _family(n):
		var s := _stream(p); var c := absf(s.get_length() - want) + randf() * 0.35 + (2.0 if said.get(n) == p else 0.0)
		if c < cost: cost = c; best = s; said[n + "+"] = p
	said[n] = said.get(n + "+")
	if best == null and not missing.has(n): _none(n)
	return best
func _say(s: AudioStream, who: String) -> Node:
	var where: String = "logger" if who == "tape" and touched == "logger" else WHO[who][0]; var db: float = WHO[who][1]
	if where == "":
		var p := pool[0]
		for q in pool: if not q.playing: p = q; break
		p.stream = s; p.bus = "Voice"; p.volume_db = db; p.pitch_scale = 1.0; p.play(); return p
	var pos := _spot(where) if where != "face" else _face()
	var p := pool3[0]
	for q in pool3: if not q.playing: p = q; break
	p.position = pos; p.stream = s; p.bus = "RoomV"; p.volume_db = db + 3.0; p.max_db = p.volume_db; p.pitch_scale = 1.0; p.attenuation_filter_cutoff_hz = 11000.0; p.play(); return p
## Somebody in the room: the visitor if there is one, or the lift.
func _face() -> Vector3:
	var v = room.get("visitor") if room else null
	return v.global_position + Vector3(0, 1.5, 0) if v is Node3D and v.is_inside_tree() else PLACE.lift
func _let_go(p: Node) -> void: var tw := create_tween(); tw.tween_property(p, "volume_db", -60.0, 0.09); tw.tween_callback(p.stop)

# ---------------------------------------------------------------- long things
func _loop(n: String, where: String, bus: String) -> Node:
	if loops.has(n): return loops[n]
	var p: Node = AudioStreamPlayer3D.new() if where else AudioStreamPlayer.new()
	if where: _shape(p); p.position = _spot(where)
	p.bus = bus; p.volume_db = -80.0; add_child(p); loops[n] = p; return p

## Bring a loop towards a level. sp: how fast, in parts of the way per second.
func _to(n: String, v: float, dt: float, sp := 4.0) -> void:
	var p: Node = loops[n]; var k: float = p.get_meta("v", 0.0); k += (v - k) * (1.0 - exp(-dt * sp)); p.set_meta("v", k)
	if k > 0.0012:
		p.volume_db = linear_to_db(k)
		if p is AudioStreamPlayer3D: p.max_db = minf(6.0, p.volume_db + 4.0) # the ceiling moves with it, or softer is no softer close by
		if not p.playing:
			var f := _family(n)
			if f.is_empty(): missing[n] = true; return
			p.stream = _stream(f[0]); p.play(randf() * p.stream.get_length() if n.begins_with("bd_") or n.begins_with("lp_") and n not in ["lp_warm", "lp_disco"] else 0.0)
	elif p.playing: p.stop()

func hush(sec := 6.0) -> void: dead_quiet = maxf(dead_quiet, sec)

# ---------------------------------------------------------------- the night
var calm_for := 0.0 ## seconds since which something else had the floor
var next_noise := 12.0
var next_odd := 70.0
var next_breath := 0.0
var next_heart := 0.0
var next_door := 9.0
var last_noise := ["", ""]
var last_place := ""
var fear := 0.0
var open_k := 0.0
var stare := 0.0
var held := 0.0 ## the door has noticed that you are looking
var was := {}
var tune_f := 0.0
var tune_wait := 0.0
var quiet_k := 0.0

# ---------------------------------------------------------------- things nobody asks a sound for
var wired := false
var noted := false
var touched := "" ## what you last had under your hand
var follow := 0.0 ## slippers behind the door, in step with you
var peel := 0.0
func _wire() -> void:
	wired = true
	if stage: stage.moment.connect(_marked)
	var g = get_parent().get("g")
	if g is GameRules: g.fx.connect(func(n: String, a): if n == "doorknocks" and a is Array and a.size() == 1: outside_ms = Time.get_ticks_msec() + 450 * int(a[0]))
	if room and room.get("desk"): room.desk.moment.connect(_desk)
	if room and room.get("vending"): _wire_vending(room.vending)

## The rules say "knock" for your knuckles and for the one on the other side. If the door shakes with it, it was not you.
var outside_ms := -9999
func _knock() -> void:
	if Time.get_ticks_msec() < outside_ms: one("doorknock", -1.5, randf_range(0.97, 1.02), DOOR)
	else: _go("knock", _spot("door"))

## The drinks machine tells its own moments (vending.gd); "coin" and "vend" of the rules are then left to it, so that nothing is heard twice.
var machine: Vending
var machine_motor: Node
var machine_credit := 0
func _credit() -> int: return int(_state().vend.credit) if _state().has("vend") else 0
func _wire_vending(v: Vending) -> void:
	machine = v
	v.coin.connect(func(p: Vector3): machine_credit = _credit(); one("coin", 0, randf_range(0.98, 1.02), p); one("relay", -6, 1, p, 0.7))
	v.relay.connect(func(p: Vector3): one("solenoid", -7, 1, p))
	v.motor.connect(func(on: bool, p: Vector3):
		if on: machine_motor = one("vend_turn", 0, 1, p)
		else:
			if is_instance_valid(machine_motor) and machine_motor.playing and machine_motor.get_playback_position() < 0.7: _let_go(machine_motor)
			one("vend_halt", 0, 1, p))
	v.tipped.connect(func(p: Vector3): one("vend_tip", 0, randf_range(0.95, 1.05), p))
	v.landed.connect(func(p: Vector3, heavy: float): one("vend_can" if heavy > 0.55 else "vend_box" if heavy > 0.25 else "vend_bag", lerpf(-4.0, 0.0, heavy), randf_range(0.97, 1.03), p))
	v.flap.connect(func(p: Vector3, open: bool): one("vend_flap", 0 if open else -3, 1.0 if open else 0.88, p))
	v.rattled.connect(func(p: Vector3, how: float): one("vend_feet", lerpf(-14.0, 0.0, clampf(how / 0.4, 0.0, 1.0)), randf_range(0.96, 1.04), p))

## What a cover does on its way, to the moment. The main sound of the cover is asked for by the rules; these lie under it.
const DESK_TICK := {shape = ["desk_slat", 1.0], keys = ["desk_key", 1.0], lid = ["desk_screw", 1.0], line = ["desk_slat", 0.72]}
const DESK_WEIGHT := {shape = 0.95, array = 0.88, colour = 0.80, keys = 1.2, year = 0.95, lid = 1.08, eye = 0.76, reset = 1.3, logger = 1.0, line = 0.85} ## small and thin is higher
var cover_ms := -9999
func _desk(id: String, what: String, p: Vector3) -> void:
	if _mode() != PLAY or (stage and stage.active and not stage.done): return
	var j: float = DESK_WEIGHT.get(id, 1.0) * randf_range(0.96, 1.04); var alone := Time.get_ticks_msec() - cover_ms > 500
	match what:
		"flap": one("counter", -4, randf_range(0.9, 1.1), p)
		"tick":
			var d: Array = DESK_TICK.get(id, ["desk_slat", 1.0]); one(d[0], randf_range(-3.0, 0.0), d[1] * randf_range(0.95, 1.05), p)
		"stop": one("desk_stop", 0, j, p)
		"settle": one("desk_settle", 0, j, p)
		"catch":
			if alone: one("cover_catch", -10, j, p) # it went by itself
		"start":
			if alone: one("desk_start", 0, j, p)

## Core/quiet.gd, asked for as "q_" and the name at the moment it is seen. Only what would really make a noise makes one, and never louder than the thing itself.
func _quiet(id: String) -> void:
	match id:
		"clock_back":
			for i in 3: one("tockl", -3, 0.82, _spot("clock"), 0.02 + i * 0.5)
			for i in 4: one("tockl", -4, 1.05, _spot("clock"), 2.2 + i * 0.16)
		"half_ring":
			var p := one("phonering", -6); get_tree().create_timer(0.42, false).timeout.connect(func(): if is_instance_valid(p) and p.playing: _let_go(p))
		"slippers_stop":
			if stood > 0.5: one("step_rug", -3, 0.86, _behind_you()) # you have stopped already: one more than you
			else: follow = 12.0
		"vend_again": one("vendglow", 0, 1, _spot("vending"))
		"kettle_click": one("kettleclick", -5, 1, _spot("kettle"))
		"bulb_dips": one("dip", -2, randf_range(0.95, 1.05), _spot("up")); lamp_dip = 1.0
		"paper_breath": one("paperbreath", 0, 1, Vector3(-2.1, 1.3, 0.1))
		"seam": one("cover_catch", -13, 0.9, _spot("desk"))
		"fourth_lamp": one("relay", -16, 1.2, _spot("desk"))
func _behind_you() -> Vector3: return Vector3(clampf(ears.x, -1.0, 1.0), 0.2, 2.6)
var lamp_dip := 0.0

func _follow(dt: float) -> void:
	if follow <= 0.0: return
	follow -= dt
	if stood > 0.95 and stood < 5.0: follow = 0.0; one("step_rug", -3, 0.86, _behind_you()) # one more than you

func _state() -> Dictionary: var g = get_parent().get("g"); return g.state if g else {}

func update(dt: float, g: GameRules, you: Vector3, menu: float) -> void:
	t += dt; ears = you; stood += dt; calm_for = maxf(0.0, calm_for - dt); dead_quiet = maxf(0.0, dead_quiet - dt); off_hook = maxf(0.0, off_hook - dt)
	_read_ahead()
	if stage == null: stage = get_parent().get("stage")
	var s := g.state; var live: bool = s.started and not s.over; var act: bool = stage != null and stage.active
	if act: _scene_now()
	elif not act and end_id != "": ending_stop()
	if not wired: _wire()
	machine_credit = mini(machine_credit, _credit())
	var book: bool = _mode() == 3 and str(get_parent().get("from_where")) == "notebook"
	if book and not noted: one("notebook", -2, 1, NOWHERE, 0.0, "Interface") # out of the pocket, the elastic, the cover
	noted = book
	if str(_hover().get("id", "")): touched = str(_hover().id)
	_doorway(dt, act)
	var far := you.z > 20.0; var q := (0.05 if dead_quiet > 0.0 else 1.0) * (0.0 if far else 1.0); var qs := 7.0 if dead_quiet > 0.0 else 0.9; var out := 0.35 if act else 1.0
	var pw: Dictionary = s.power; var vent := 1.0 if pw.vent else 0.0
	_to("bd_deep", 0.9 * q, dt, qs); _to("bd_vent", (0.18 + 0.72 * vent) * q * out, dt, qs); _to("bd_plant", 0.75 * q * out, dt, qs); _to("lp_hush", 0.9 if dead_quiet > 0.0 else 0.0, dt, 1.6)
	_to("lp_maglock", (0.75 if pw.maglock else 0.0) * q, dt, 14); _to("lp_crt", (0.62 if g.monitor_on() else 0.0) * q, dt, 16); _to("lp_terminal", (0.42 if pw.console else 0.0) * q, dt, 6); _to("lp_fusebox", 0.6 * q, dt, qs)
	lamp_dip = maxf(0.0, lamp_dip - dt * 2.2); _to("lp_lamp", (0.62 if g.lights_on() else 0.0) * q * (1.0 - 0.7 * lamp_dip), dt, 12); _to("lp_fridge", 0.7 * q, dt, qs); _to("lp_aquarium", (0.6 if pw.console else 0.25) * q, dt, 3)
	_to("lp_fan", 0.95 * vent * q, dt, 1.0); loops.lp_fan.pitch_scale = clampf(0.45 + 0.62 * float(loops.lp_fan.get_meta("v", 0.0)), 0.4, 1.0)
	_presence(dt, g, live, menu, act)
	_radio(dt, g, live)
	_to("lp_rain", 3.0 if (s.alarm and live) or rain else 0.0, dt, 3); _to("lp_siren", 0.5 if s.alarm and live else 0.0, dt, 20)
	_to("lp_hold", 0.75 if hold and live else 0.0, dt, 14); _to("lp_line", 0.55 if off_hook > 0.0 and live and not hold else 0.0, dt, 20); _to("lp_disco", 0.9 if disco else 0.0, dt, 6); _to("lp_warm", 0.8 if warm else 0.0, dt, 1.5)
	_dread(dt, g, live, menu, act)
	_muffle(dt, s, live)
	quiet_k = move_toward(quiet_k, 1.0 if talking.any(func(p): return is_instance_valid(p) and p.playing) else 0.0, dt * 2.5); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("RoomA"), CALM - 5.0 * maxf(quiet_k, lead_k)); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Room"), -4.0 * quiet_k if end_id != "" else 0.0) # the room makes way for a voice
	lead_k = move_toward(lead_k, 1.0 if is_instance_valid(lead_node) and lead_node.playing else 0.0, dt * 4.0)
	empty_k = move_toward(empty_k, 1.0 if empty and act and not stage.done else 0.0, dt * (6.0 if empty else 1.2)); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambience"), amb_db + linear_to_db(maxf(0.0001, 1.0 - empty_k)))
	if live and not act: _changes(s); _by_itself(dt, g); _follow(dt)
	if live and s.clock_battery and int(s.real) != last_tock: last_tock = int(s.real); one("tockl", 0, 1.0 if last_tock % 2 else 0.95)
	_scene(dt)

## How far the way to the other side is open: the steel lets go of the high notes first.
func _doorway(dt: float, act: bool) -> void:
	var want := 0.0
	if room:
		want = pow(clampf(float(room.door_angle) / 1.3, 0.0, 1.0), 0.55)
		if room.n.get("door_leaf") and not room.n.door_leaf.visible: want = 1.0
		want = maxf(want, 0.16 * clampf(float(room.get("letter_open")) if room.get("letter_open") != null else 0.0, 0.0, 1.0)); want = maxf(want, 0.18 * clampf(float(room.get("flap_open")) if room.get("flap_open") != null else 0.0, 0.0, 1.0))
		if act and room.n.get("door_leaf") and room.n.door_leaf.has_meta("held"): want = maxf(want, clampf(room.n.door_leaf.global_basis.y.angle_to(Vector3.UP), 0.0, 1.0))
	if ears.z > 2.05: want = 1.0
	open_k += (want - open_k) * (1.0 - exp(-dt * 14.0)); var k := open_k
	for b: String in ["Beyond", "BeyondA", "BeyondV"]:
		(_fx(b, 0) as AudioEffectLowPassFilter).cutoff_hz = 220.0 * pow(16000.0 / 220.0, k); (_fx(b, 1) as AudioEffectReverb).wet = lerpf(0.42, 0.22, k)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), lerpf(-9.0, 0.0, minf(1.0, k * 1.5)))

## A locker, a head under water. And when you are two inches tall, the room is a hall.
func _muffle(dt: float, s: Dictionary, live: bool) -> void:
	var k := 0.0
	if live and s.hiding: k = 0.72
	if live and s.water > 0.9: k = maxf(k, (s.water - 0.9) * 8.0)
	if stage and stage.active and end_id in ["highwater"] and stage.T > 5.0: k = 0.45
	if stage and stage.active and end_id in ["hideseek", "dingdong"] and stage.T < 6.0: k = 0.35
	var m := lerpf(float(get_meta("muf", 0.0)), k, 1.0 - exp(-dt * 6.0)); set_meta("muf", m)
	for b: String in ["Effects", "Ambience", "Voice", "Music"]:
		var i := AudioServer.get_bus_index(b); AudioServer.set_bus_effect_enabled(i, 0, m > 0.02); (_fx(b, 0) as AudioEffectLowPassFilter).cutoff_hz = 18000.0 * pow(420.0 / 18000.0, m)
	var small := 1.0 if live and s.small else 0.0; var w := lerpf(float(get_meta("tiny", 0.0)), small, 1.0 - exp(-dt * 1.5)); set_meta("tiny", w)
	for b: String in ["Room", "RoomA", "RoomV"]: var r := _fx(b, 0) as AudioEffectReverb; r.room_size = lerpf(0.36, 0.92, w); r.wet = lerpf(0.07, 0.30, w); r.predelay_msec = lerpf(9.0, 46.0, w)

## It listens. It comes closer when you do, and keeps very still while you are looking at it.
func _presence(dt: float, g: GameRules, live: bool, menu: float, act: bool) -> void:
	var s := g.state; var d := ears.distance_to(DOOR); var near := clampf(1.0 - (d - 0.5) / 2.9, 0.0, 1.0)
	if live and s.gaze_at == "door": stare += dt
	else:
		if stare > 1.6: held = randf_range(1.6, 4.0)
		stare = 0.0
	held = maxf(0.0, held - dt); var still := stare > 1.1 or held > 0.0; var angry := clampf(0.18 * float(s.door_hits) + 0.12 * float(s.strikes), 0.0, 0.7) if live else 0.0
	var v := 0.0
	if live and not act: v = (0.30 + 0.75 * near + 0.3 * angry + (0.25 if g.dark() else 0.0)) * (0.12 if still else 1.0)
	elif menu > 0.0: v = 0.7 * menu
	if act and ears.z < 2.0: v = 0.5
	if dead_quiet > 0.0: v *= 0.15
	_to("lp_presence", v, dt, 5.0 if still else 0.7)
	_to("lp_breath", 0.0 if still or act else (0.95 * near * near if live else 0.55 * menu), dt, 9.0 if still else 1.1)
	loops.lp_breath.pitch_scale = 1.0 + 0.10 * angry; loops.lp_presence.position.x = lerpf(loops.lp_presence.position.x, clampf(ears.x, -1.6, 1.6) if live and not still else 0.0, 1.0 - exp(-dt * 0.35)); loops.lp_breath.position = loops.lp_presence.position
	_to("lp_beyond", clampf(open_k * 1.6, 0.0, 1.0) * (0.0 if end_bed else 0.8), dt, 4)
	if not live or act: return
	next_door -= dt * (1.0 + near + angry)
	if next_door < 0.0 and not still and calm_for <= 0.0:
		next_door = randf_range(14.0, 46.0); var n := "door_move" if randf() < 0.7 else "door_drag"; _go(n, Vector3(clampf(ears.x, -1.2, 1.2), 0.8, 2.6), -2.0); heard.emit(n, DOOR)

## Between the stations it drifts and whistles; on one it only breathes a little.
func _radio(dt: float, g: GameRules, live: bool) -> void:
	var s := g.state; var on: bool = live and s.radio.on; var f: float = s.radio.f; var id: String = GameRules._Codes.station_at(f).get("id", "") if on else ""; var close := 9.0
	for st: Dictionary in GameRules._Codes.RADIO: close = minf(close, absf(st.f - f))
	if on and g.panels and absf(f - GameRules._Documents.CANTEEN) < 0.16: id = "canteen"
	if on and s.radio.get("tape"): id = "tape"
	var drift := 0.5 + 0.5 * sin(t * 0.37 + sin(t * 0.11) * 2.0)
	_to("lp_static", 0.0 if not on else 0.95 if id == "static" else 0.10 + 0.06 * drift if id == "music" else 0.07 if id == "tape" else 0.16 + 0.10 * drift if id else 0.62 + 0.2 * drift, dt, 14)
	_to("lp_carrier", 0.0 if not on or id in ["music", "tape"] else 0.5 * drift * smoothstep(1.6, 0.1, close) + 0.08, dt, 5); loops.lp_carrier.pitch_scale = clampf(0.75 + close * 0.6, 0.6, 1.9)
	_to("lp_music", (0.85 + 0.10 * drift) if on and id == "music" else (0.16 * smoothstep(0.7, 0.16, absf(f - 89.1)) if on else 0.0), dt, 12)
	tune_wait = maxf(0.0, tune_wait - dt)
	if on and absf(f - tune_f) > 0.05 and tune_wait <= 0.0: tune_wait = randf_range(0.22, 0.5); one("sweep", -5, randf_range(0.85, 1.2), _spot("radio"))
	tune_f = f

## Whatever is going wrong, added up; it comes quickly and leaves slowly.
func _dread(dt: float, g: GameRules, live: bool, menu: float, act: bool) -> void:
	var s := g.state; var w := 0.0
	if live and not act:
		w = 0.16 * clampf(s.t / 330.0, 0.0, 1.0) + 0.17 * float(s.figure) + (0.22 if g.dark() else 0.0) + 0.05 * float(s.strikes) + (0.16 if s.hiding else 0.0) + (0.25 if s.alarm else 0.0)
		if s.cd != null: w += 0.25 + 0.55 * clampf(1.0 - float(s.cd) / 60.0, 0.0, 1.0)
		if s.water > 0.4: w += s.water * 0.5
	fear += (clampf(w, 0.0, 1.0) - fear) * (1.0 - exp(-dt * (0.9 if w > fear else 0.12))); var q := 0.0 if dead_quiet > 0.0 or disco or warm else 1.0; var tune: bool = live and float(loops.lp_music.get_meta("v", 0.0)) > 0.4
	_to("bd_drone", (0.6 * menu + (0.16 + 0.7 * fear if live and not act else 0.0)) * q * (0.4 if tune else 1.0), dt, 1.2 if q else 6.0)
	_to("bd_tension", 0.9 * smoothstep(0.28, 0.85, fear) * q, dt, 1.2 if q else 6.0); _to("bd_whine", 0.7 * smoothstep(0.6, 1.0, fear) * q, dt, 0.8 if q else 6.0)
	if not live or act: return
	next_heart -= dt; next_breath -= dt
	if fear > 0.45 and next_heart < 0.0: next_heart = lerpf(1.05, 0.52, smoothstep(0.45, 1.0, fear)); one("heartbeat", lerpf(-13.0, -3.0, smoothstep(0.45, 1.0, fear)))
	if (fear > 0.4 or s.hiding or s.water > 0.5) and next_breath < 0.0: next_breath = randf_range(2.4, 3.6) - fear; one("mybreath", lerpf(-9.0, -2.0, fear), randf_range(0.97, 1.04))

## Things that switch themselves, or that you switched somewhere else.
func _changes(s: Dictionary) -> void:
	var now := {maglock = s.power.maglock, vent = s.power.vent, console = s.power.console, lights = s.power.lights, figure = int(s.figure)}
	if not was.is_empty():
		if now.maglock != was.maglock: one("contactor", 2, 0.8, _spot("door"), 0.05); one("bolt", -5, 0.92, _spot("door"), 0.12)
		if now.vent != was.vent: one("relay", 0, 0.8, _spot("vent"), 0.04)
		if now.console != was.console: one("contactor", -3, 1.0, _spot("desk"), 0.03)
		if now.lights != was.lights: one("relay", -2, 1.0, _spot("bulb"), 0.03)
		if now.figure > was.figure: hush(2.2 + now.figure); one("fig_step", -6 + 2 * now.figure, 1.0, _spot("behind") if now.figure < 3 else _spot("back"), 0.8)
	was = now
	if room and room.get("finds"): # the lining paper lets go when it is hot
		var c: float = maxf(0.0, room.finds.shape.x)
		if c > 0.04 and peel <= 0.04: one("wallpaper", 0, 1, Vector3(-2.1, 0.3, -0.03))
		peel = c

## The building, at random but with manners: never the same twice running, never over somebody's words, and further apart early in the night.
func _by_itself(dt: float, g: GameRules) -> void:
	var s := g.state
	if s.menu != null or s.alarm or disco: return
	var hour: float = s.t / 60.0; var talk := talking.any(func(p): return is_instance_valid(p) and p.playing)
	next_noise -= dt; next_odd -= dt
	if talk or calm_for > 0.0 or dead_quiet > 0.0: return
	if next_noise < 0.0:
		next_noise = randf_range(15.0, 52.0) * lerpf(1.25, 0.8, clampf(hour / 6.0, 0.0, 1.0)); var e = _draw(BUILDING, hour)
		if e: _go(e[0], _spot(e[1]), e[2]); heard.emit(e[0], _spot(e[1]))
	elif next_odd < 0.0 and hour > 0.35:
		next_odd = randf_range(75.0, 210.0) * lerpf(1.2, 0.65, clampf(hour / 6.0, 0.0, 1.0)); var e = _draw(ODD, hour)
		if e == null: return
		var d := 0.0
		if randf() < 0.45: hush(5.0); d = 3.4
		one(e[0], e[2], randf_range(0.96, 1.03), _spot(e[1]), d); next_noise = maxf(next_noise, 9.0 + d); heard.emit(e[0], _spot(e[1]))
func _draw(from: Array, hour: float) -> Variant:
	var ok := from.filter(func(e): return e[0] not in last_noise and e[1] != last_place and (e.size() < 5 or hour >= e[4])); var sum := 0.0
	for e: Array in ok: sum += e[3]
	var r := randf() * sum
	for e: Array in ok:
		r -= e[3]
		if r <= 0.0: last_noise = [last_noise[1], e[0]]; last_place = e[1]; return e
	return null

# ---------------------------------------------------------------- how it ends
var end_id := ""
var end_bed := false
var ends := [] ## what is still to come: {n, db, a, b, t, there}
var beds := {} ## bed -> {p, v, db, there}
var end_t := 0.0
var door_t := -1.0

## Called when a scene begins. Nobody has to: update() notices by itself.
const MARKS := {start = 0.2, reveal = 1.4, key = 2.4, peak = 3.4, resolve = 4.4} ## for scenes without marks: seconds
var led := false ## the leading sound of this ending has been heard
var led_auto := false ## and it was I who played it
var lead_held := false
var lead_t := -1.0
var lead_node: Node
var lead_k := 0.0
var empty := false ## nothing else is to be heard, no room, no building
var empty_t := -1.0
var empty_k := 0.0

## A scene that wants to choose the moment itself says this first, then sfx("x_" + its id) when it likes.
func hold_lead() -> void: _scene_now(); lead_held = true
## The view may be a frame ahead of me.
func _scene_now() -> void:
	if stage and stage.active and end_id != stage.id: ending(stage.id, GameRules._Endings.BY_ID[stage.id].scene if GameRules._Endings.BY_ID.has(stage.id) else {})

func _directed() -> bool: return Stage.directors.get(end_id) != null

func _marked(what: String) -> void:
	_scene_now()
	if end_id == "": return
	var now := MARKS.keys().find(what) # not every scene has every mark: a later one will do
	if now < 0: return
	if now >= MARKS.keys().find(LEADS.TABLE.get(end_id, ["", "key"])[1]): _lead()
	if LEADS.SILENT.has(end_id) and now >= MARKS.keys().find(LEADS.SILENT[end_id]): empty = true

func _lead() -> void:
	var n: String = LEADS.TABLE.get(end_id, [""])[0]
	if led or lead_held or n == "" or n.begins_with("lp_") or (_directed() and not n.begins_with("x_")): return
	lead_node = one(n, 0.0 if n.begins_with("x_") else LEADS.GAIN.get(n, 0.0), 1.0, _lead_place(LEADS.TABLE[end_id][2]), 0.0, "" if n.begins_with("x_") else "Room"); led = true; led_auto = true

## Where a leading sound comes from. Away from the room it is simply there.
func _lead_place(p: String) -> Vector3:
	if ears.z > 2.05 or p in ["", "ear", "coat", "wall"]: return _spot("back") if p == "back" else NOWHERE
	if p == "mirror" and room and room.n.get("mirror"): return room.n.mirror.global_position
	return _spot({beyond = "behind", far = "up", printer = "terminal", floor = "hatch", speaker = "intercom", lamp = "bulb", mouse = "low"}.get(p, p))

func ending(id: String, scene: Dictionary) -> void:
	ending_stop(); end_id = id; end_t = 0.0; door_t = -1.0; dead_quiet = 0.0; held = 0.0; led = false; led_auto = false; lead_held = false; lead_t = -1.0; empty = false; empty_t = -1.0
	var wait: float = 1.0 if scene.has("door") else 0.0; var own := _directed()
	if not own:
		lead_t = MARKS.get(LEADS.TABLE.get(id, ["", "key"])[1], 2.4) + wait
		if LEADS.SILENT.has(id): empty_t = MARKS[LEADS.SILENT[id]] + wait
	else: _marked("start")
	if scene.has("door"): _score(BEYOND.get(scene.door, ""), true); end_bed = true
	_score(EFFECTS.get(scene.get("fx", ""), ""), false, own)
	if not scene.has("door") or scene.get("cam", "") != "": _score(CAMERA.get(scene.get("cam", ""), ""), false, own)
	_score(SPECIAL.get(id, ""), false)

func ending_stop() -> void:
	end_id = ""; ends = []; end_bed = false; empty = false
	if is_instance_valid(lead_node) and lead_node.playing: _let_go(lead_node)
	lead_node = null
	for k: String in beds: beds[k].v = 0.0

## beds: a scene with a director of its own gets the long sounds of its place; the single ones it asks for itself.
func _score(text: String, there: bool, beds_only := false) -> void:
	var w := text.split(" ", false); var i := 0
	while i < w.size():
		var a := w[i]; i += 1
		if a.begins_with("@"):
			if i >= w.size(): return
			var p := w[i].split(":"); i += 1
			if not beds_only: ends.append({n = p[0], db = _num(p, 1), a = -1.0, b = 0.0, t = float(a.substr(1)), there = there})
		elif a.begins_with("~"):
			var p := a.substr(1).split(":"); var lo := _num(p, 2)
			if not beds_only: ends.append({n = p[0], db = _num(p, 1), a = lo, b = _num(p, 3), t = randf_range(0.3, 1.0) * lo + 0.3, there = there})
		else: _bed(a.get_slice(":", 0), _num(a.split(":"), 1), there)
func _num(p: PackedStringArray, i: int) -> float: return float(p[i]) if p.size() > i else 0.0

func _bed(n: String, db: float, there: bool) -> void:
	n = ALIAS.get(n, n); var f := _family(n)
	if f.is_empty(): _none(n); return
	var k := n + ("+" if there else ""); var p: Node = beds[k].p if beds.has(k) else null
	if p == null:
		p = AudioStreamPlayer3D.new() if there else AudioStreamPlayer.new(); p.volume_db = -80.0; add_child(p)
		if there: _shape(p); p.unit_size = 7.0; p.max_distance = 60.0; p.panning_strength = 0.5; p.position = BEHIND
		p.bus = "BeyondA" if there else "Ambience"
	beds[k] = {p = p, v = db_to_linear(db), db = db, there = there, k = beds[k].k if beds.has(k) else 0.0, n = n}

func _scene(dt: float) -> void:
	for k: String in beds.keys():
		var b: Dictionary = beds[k]; var p: Node = b.p; var ready: bool = not b.there or (stage != null and stage.ch != null) or ears.z > 20.0
		var want: float = b.v * 0.7 * (1.0 - maxf(0.7 * quiet_k, 0.6 * lead_k)) if ready and not (b.there and ears.z > 20.0 and stage.ch == null and end_id == "") else 0.0
		if stage != null and stage.active and stage.done: want *= 0.3 # the report is on the table
		b.k += (want - b.k) * (1.0 - exp(-dt * (1.6 if want > b.k else 2.6)))
		if b.there: p.position = BEHIND if ears.z < 2.0 else ears + Vector3(0, 0, 1.5)
		if b.k > 0.002:
			p.volume_db = linear_to_db(b.k)
			if b.there: p.max_db = minf(6.0, p.volume_db + 4.0)
			if not p.playing: p.stream = _stream(_family(b.n)[0]); p.play(randf() * p.stream.get_length())
		elif p.playing: p.stop()
		if b.v == 0.0 and b.k < 0.003: p.queue_free(); beds.erase(k)
	if end_id == "" or stage == null or stage.done: return
	end_t += dt; var there: bool = stage != null and stage.ch != null
	if lead_t >= 0.0 and end_t >= lead_t: lead_t = -1.0; _lead()
	if empty_t >= 0.0 and end_t >= empty_t: empty_t = -1.0; empty = true
	if empty: return
	if there: door_t = maxf(0.0, door_t) + dt
	for e: Dictionary in ends.duplicate():
		if e.there and not there: continue
		e.t -= dt
		if e.t > 0.0: continue
		if e.a < 0.0: ends.erase(e)
		else: e.t = randf_range(e.a, e.b)
		if e.n.begins_with("e_") or e.n.begins_with("lp_"):
			if e.n != "e_": _bed(e.n, e.db, false)
			continue
		var pos := NOWHERE
		if e.there: pos = (BEHIND if ears.z < 2.0 else ears) + Vector3(randf_range(-1.6, 1.6), randf_range(-0.8, 0.8), randf_range(0.4, 2.4))
		elif FROM.has(e.n) or e.n.begins_with("v_") or e.n.begins_with("vq_"): pos = DOOR if e.n in ["v_low", "v_door", "vq_door"] else _spot(FROM[e.n]) if FROM.has(e.n) and ears.z < 20.0 else NOWHERE
		elif e.n in ["breath", "fig_step", "whisper"]: pos = _spot("back")
		one(e.n, e.db + (10.0 if e.there and (e.n.begins_with("v_") or e.n.begins_with("vq_")) else 0.0), 1.0 if _tuned(e.n) else randf_range(0.96, 1.04), pos, 0.0, ("BeyondV" if e.n.begins_with("v_") or e.n.begins_with("vq_") else "Beyond") if e.there else "")
