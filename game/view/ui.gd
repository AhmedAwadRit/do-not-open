class_name UI
extends CanvasLayer
## The little that is on the glass and not in the room: words that were said, what you are pointing at, your pockets.
## Everything here is drawn after the picture effects. Captions are on a layer of their own above the fades, so nothing can dim or grain them. The mark you point with is above everything: pointer.gd.
## Each kind of word has a place of its own and none of them stands on another:
##   what is said        lower middle, on a plate, one voice at a time (beside a page while one is up)
##   what a press does   at the mark: a key and a verb, the thing's name small under it, no plate
##   how a thing is used lower left, a short column
##   the Company's notes upper left          the journal  upper right          the program itself (saved, picture changed)  lower right
## Look and measures: docs/production/UI_DESIGN_SYSTEM.md

const WARM := Color(0.945, 0.915, 0.855) ## the one white
const DIM := Color(0.945, 0.915, 0.855, 0.62)
const DARK := Color(0.045, 0.040, 0.036)
const ALARM := Color(0.90, 0.36, 0.27)
const VOICE := {you = Color(0.93, 0.92, 0.90), control = Color(0.93, 0.80, 0.52), door = Color(0.66, 0.85, 0.66), sys = Color(0.80, 0.80, 0.78), other = Color(0.92, 0.71, 0.76), operator = Color(0.93, 0.80, 0.52), phone = Color(0.66, 0.82, 0.88), mum = Color(0.95, 0.76, 0.62), caller = Color(0.92, 0.71, 0.76), fish = Color(0.95, 0.74, 0.50), radio = Color(0.66, 0.82, 0.88), tape = Color(0.66, 0.82, 0.88), inspector = Color(0.87, 0.77, 0.60), you2 = Color(0.80, 0.84, 0.93)}
const NAMES := {control = "Control", door = "The door", other = "The other guard", operator = "Operator", mum = "Mum", radio = "Radio", tape = "Tape", inspector = "Inspector", phone = "Telephone", caller = "Pauline", fish = "Gerald"}
const WIRED := ["control", "operator", "phone", "mum", "caller", "radio", "tape"] ## not in the room: set in italics
const NUM := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
## what a sound is called when it matters. The place is where it comes from, for "behind you"
const HEARD := {doorphone = ["a telephone rings behind the door", "door_leaf"], phonering = ["the telephone rings", "phone"], meow = ["miaow", ""], purr = ["purring", ""], alarm = ["alarm", ""], ding = ["the lift bell", ""], chirp = ["the smoke detector chirps", ""], creak = ["the door creaks", "door_leaf"], letter = ["paper through the letterbox", "door_leaf"], mail = ["the terminal beeps: mail", ""], clockstop = ["the clock stops", ""], relay = ["a relay clicks", ""], clunk = ["a heavy clunk", ""], 
	kettleclick = ["the kettle clicks off", ""], wind = ["wind", ""], holdmusic = ["hold music", ""], shutter = ["steel leaves part", ""], glassbreak = ["glass breaks", ""], wheel = ["the wheel turns", "door_leaf"], mugdoor = ["somebody breathing", "door_leaf"], swing = ["something swings open", ""], dead = ["the line is dead", ""], chime = ["a chime", ""], steam = ["steam", ""], squeak = ["squeak", ""], tape = ["tape running", ""], rewind = ["tape rewinding", ""], axedoor = ["an axe in the door", ""], axewall = ["an axe in the wall", ""], cover_stuck = ["the cover holds", ""], unlock = ["a lock lets go", ""], locked = ["locked", ""]}
## What the building does by itself (audio.gd): only the ones somebody could take for a sign.
const BY_ITSELF := {far_voice = "a voice, far off", wall_scratch = "scratching in the wall", door_nail = "a nail on steel", door_drag = "something heavy is dragged", door_move = "something moves behind the door", fig_step = "a step", whisper = "whispering", far_steps = "steps, far off", breath = "breathing", far_metal = "metal, far off", far_door = "a door, far off"}
const OWN := ["you", "sys"] ## what you think and see yourself; everybody else is a voice
const CPS := 17.0 ## characters a second that anybody can read
const KEY := 0.665 ## how much of a key its letter takes. Keys are 32 high at 1080, so that the letter is 14 pixels at 720: nothing on the glass is smaller
const EASY := 7 ## how often a key is shown before it is taken as known
const SIZES := [22.0, 26.0, 31.0, 39.0] ## of captions, at a height of 1080

signal voiced(who: String, text: String) ## these words begin to stand there: now is the time to speak them

var post: ColorRect
var fx: ShaderMaterial
var pad: Control ## prompts, pockets, slips
var top: CanvasLayer
var cap: Control ## captions, and a paper's words in plain type
var host: Node ## the game, if there is one
var f: FontVariation
var fb: FontVariation
var fi: FontVariation
var soft := StyleBoxFlat.new()
var line_box := StyleBoxFlat.new()

var lines := [] ## captions in the order they will be shown, a page of at most two lines each: {who, text, key, rank, left, age, need, sound, ...}. The first voice in it is the one that is speaking
var ticking := false ## the night itself is talking, not an answer to a press (main.gd)
var tried := {} ## who|words -> when somebody last asked for them
var clock := 0.0
var mark: Pointer
var label := {} ## {name, verb, use, far}
var label_a := 0.0
var label_old := {}
var notes := [] ## slips: {text, left, age, red}
var jot := {titles = [], left = 0.0, age = 0.0} ## what went into the journal just now
var jotted := {} ## title -> when it was last told
var jots := 0
var menu := {} ## the open choice
var menu_age := 0.0
var covered := false ## the form for a break lies over everything
var menu_rects := []
var menu_pages := []
var hover := -1
var aim := Vector2(0.5, 0.5)
var show_dot := true
var free := false ## the mark moves by itself
var on_page := false ## it is on something that can be pressed on a page
var slides := false
var tray := 0.0 ## seconds the pockets stay in view
var tray_a := 0.0
var inv := []
var held := ""
var icons := {} ## item id -> Texture2D
var keys_hint := ""
var hint_a := 0.0
var hint_was := ""
var hint_t := 0.0
var captions := true
var quiet := false
var sett := {}
var S := 1.0
var saved := 0.0 ## seconds the mark stays
var saved_text := ""
var plain := false ## a paper's words in plain type
var plain_a := 0.0
var plain_at := 0.0
var plain_h := 0.0
var plain_words := []
var did := {} ## this session: what the hands have done, for the first hints
var scene_t := 0.0
var cat_a := 0.0
var key_down := 0.0 ## the key beside the mark goes down with the real one
var words_at := Rect2() ## where the caption stands now
var hints_at := Rect2()

func build() -> void:
	layer = 5
	post = ColorRect.new(); post.set_anchors_preset(Control.PRESET_FULL_RECT); post.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx = ShaderMaterial.new(); fx.shader = load("res://shaders/post.gdshader"); post.material = fx; add_child(post)
	pad = _sheet(self, _paint); top = CanvasLayer.new(); top.layer = 22; add_child(top); cap = _sheet(top, _paint_words); mark = Pointer.new(); add_child(mark)
	f = face(400); fb = face(600); fi = face(400, 0.19); host = get_parent()
	for b: StyleBoxFlat in [soft, line_box]: b.anti_aliasing_size = 0.7; b.corner_detail = 6
	if host and host.get("g"):
		var g: Object = host.g; g.connect("sfx", heard); g.connect("save_changed", func(_s): _mark("Saved"))
		if g.has_signal("noted"): g.connect("noted", noted)
		elif g.has_signal("learned"): g.connect("learned", func(_id, e): if not e.is_empty(): noted(String(e.get("group", "The room"))))
static func _sheet(into: Node, draw: Callable) -> Control: var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.draw.connect(draw); into.add_child(c); return c
static func face(weight: int, slant := 0.0) -> FontVariation: var v := FontVariation.new(); v.base_font = load("res://assets/fonts/plex.ttf"); v.variation_opentype = {"wght": weight, "wdth": 100}; v.opentype_features = {"tnum": 1}; v.variation_transform = Transform2D(Vector2(1, 0), Vector2(slant, 1), Vector2.ZERO); return v

func options(s: Dictionary) -> void:
	sett = s; captions = s.get("captions", true); mark.sett = s
	if not sett.has("taught"): sett.taught = {}
func taught(k: String) -> int: return int(sett.get("taught", {}).get(k, 0))
func teach(k: String, n := 1) -> void: if sett.has("taught"): sett.taught[k] = taught(k) + n
func set_fx(k: String, v) -> void: fx.set_shader_parameter(k, v)
func get_fx(k: String) -> float: var v = fx.get_shader_parameter(k); return float(v) if v is float or v is int else 0.0
func _mark(t: String) -> void:
	if t == "Saved" and (saved > 1.6 and saved_text != t or clock - saved_at < 45.0): return # once in a while is enough to know that it does
	saved = 2.4; saved_text = t; if t == "Saved": saved_at = clock
var saved_at := -99.0
## The program itself has something to say: the picture was changed, a key was taken.
func system(t: String) -> void: saved = 4.0; saved_text = t
## Something went into the journal. Told once, small, in one place; what comes in the same moment joins it.
func noted(title: String) -> void:
	if title == "" or clock - float(jotted.get(title, -99.0)) < 20.0: return
	jotted[title] = clock
	if jot.left > 0.0: jot.titles.append(title); jot.left = maxf(jot.left, 2.2); return
	jot = {titles = [title], left = 3.2, age = 0.0}; jots += 1
	if host and host.get("snd"): host.snd.one("write", -17, 1.1)

# ------------------------------------------------------------------ words that were said
func cap_px() -> int: return int(SIZES[clampi(int(sett.get("cap_size", 1)), 0, 3)] * _s())
func _s() -> float: return maxf(0.4, (cap.size.y if cap and cap.size.y > 0.0 else 1080.0) / 1080.0)
func _w(t: String, px: int, font: Font = null) -> float: return (font if font else f).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

## One or two lines, broken where a reader would breathe, the lower one longer if anything. Empty: it does not fit in two.
func rows(text: String, px: int, wide: float) -> PackedStringArray:
	if _w(text, px) <= wide: return PackedStringArray([text])
	var words := text.split(" ", false); var best := -1; var cost := 1e9; var a := ""
	for i in words.size() - 1:
		a = words[i] if i == 0 else a + " " + words[i]; var b := " ".join(words.slice(i + 1)); var wa := _w(a, px); var wb := _w(b, px)
		if wa > wide or wb > wide: continue
		var c := maxf(wa, wb) + (wa - wb if wa > wb else 0.0) * 0.4; var last := words[i]
		if last[-1] in ".!?…": c -= px * 7.0
		elif last[-1] in ",;:—–)": c -= px * 4.0
		elif last.to_lower() in ["the", "a", "an", "of", "to", "in", "on", "and", "or", "but", "is", "it", "at", "for", "with", "my", "your", "no", "not", "that", "i", "—"]: c += px * 4.0
		if c < cost: cost = c; best = i
	return PackedStringArray() if best < 0 else PackedStringArray([" ".join(words.slice(0, best + 1)), " ".join(words.slice(best + 1))])

## Pages of at most two lines each. First by sentences, then at commas and small words, only then anywhere.
func pages(text: String, px: int, wide: float) -> Array:
	var bits := []; var bit := ""
	for word in text.replace("\n", " ").split(" ", false):
		bit = word if bit == "" else bit + " " + word
		var bare: String = word.rstrip("\"')”’")
		if bare != "" and bare[-1] in ".!?…": bits.append(bit); bit = ""
	if bit: bits.append(bit)
	var out := []; var now := ""
	for b: String in bits:
		var t := b if now == "" else now + " " + b
		if rows(t, px, wide).size(): now = t; continue
		if now: out.append(now); now = ""
		while rows(b, px, wide).is_empty():
			var words := b.split(" ", false); var cut := -1; var score := -1.0; var part := ""
			for i in words.size() - 1:
				part = words[i] if i == 0 else part + " " + words[i]
				if rows(part, px, wide).is_empty(): break
				var s := float(i) / words.size() + (0.55 if words[i][-1] in ",;:—–" else 0.0) + (0.25 if words[i + 1].to_lower() in ["and", "but", "because", "which", "that", "who", "when", "where", "if", "or", "so", "until"] else 0.0)
				if s > score: score = s; cut = i
			if cut < 0: break
			out.append(" ".join(words.slice(0, cut + 1))); b = " ".join(words.slice(cut + 1))
		now = b
	if now: out.append(now)
	return out
func room_for_words() -> float: return minf(cap_px() * 27.0, (cap.size.x if cap.size.x > 0.0 else 1920.0) * 0.80)
static func reading(t: String) -> float: return maxf(1.3, 0.75 + t.length() / CPS)

## One voice at a time. Every press reaches the rules, but not every answer reaches the glass:
## the same words are never added while they stand there or wait, nor while somebody keeps hammering on the same thing; once they are gone, asking again brings them back.
## rank 2: a voice (Control, the telephone, the door). It goes before what you only think, and is never dropped. 1: something you think or see that the night itself brought. 0: the answer to a press; a newer one takes its place.
## Returns whether the words were taken.
func say(who: String, text: String, dur := 0.0) -> bool:
	text = text.strip_edges(); if text == "": return false
	var key := who + "|" + text; var press := not ticking; var rank := 2 if who not in OWN else (0 if press else 1); var last: float = tried.get(key, -99.0); var now := Engine.get_process_frames(); tried[key] = clock
	var stale := func(l: Dictionary) -> bool: return rank == 0 and l.rank == 0 and l.key != key and l.born != now # answers to an earlier press
	if lines.any(func(l: Dictionary) -> bool: return l.key == key):
		lines = lines.filter(func(l: Dictionary) -> bool: return l.age > 0.0 or not stale.call(l)); return false
	if press and clock - last < 0.7: return false
	lines = lines.filter(func(l: Dictionary) -> bool: return l.age > 0.0 or not stale.call(l))
	var p := pages(text, cap_px(), room_for_words()); var need := 0.0; for t: String in p: need += reading(t)
	var stretch := maxf(1.0, dur / need); var add := []
	for t: String in p: add.append({who = who, text = t, key = key, rank = rank, press = press, first = add.is_empty(), whole = text, left = reading(t) * stretch + 0.5, need = reading(t) * 0.8, age = 0.0, out = false, sound = false, wait = 0.0, born = now, clock = _clock()})
	var at := lines.size() # a voice stands before every thought that has not begun
	if rank == 2: while at > 0 and lines[at - 1].age <= 0.0 and (lines[at - 1].sound or lines[at - 1].rank < 2): at -= 1
	var head := _head()
	if not head.is_empty() and head.age > 0.0: # who is thinking makes room
		if rank == 0 and head.rank == 0: head.left = minf(head.left, maxf(0.12, 0.6 - head.age))
		elif rank == 2 and head.rank < 2: head.left = minf(head.left, maxf(0.2, minf(head.need, 2.5) - head.age))
	for i in add.size(): lines.insert(at + i, add[i])
	_thin(); return true

## The voice whose turn it is.
func _head() -> Dictionary:
	for l: Dictionary in lines: if not l.sound: return l
	return {}
## Never a long queue: first the oldest answers go, then what the night showed, and voices only where presses have piled them up.
func _thin() -> void:
	for most: Array in [[8, func(l): return l.rank == 0], [10, func(l): return l.rank == 1], [12, func(l): return l.rank == 2 and l.press]]:
		while lines.size() > most[0]:
			var i := 0; while i < lines.size() and not (lines[i].age <= 0.0 and not lines[i].sound and most[1].call(lines[i])): i += 1
			if i >= lines.size(): break
			var key: String = lines[i].key; lines = lines.filter(func(l): return l.key != key)

## You put the handset down: whoever was talking into it is not heard any more. (Somebody who says goodbye and rings off is: that comes in the same moment.)
func hung_up() -> bool:
	var now := Engine.get_process_frames(); if ticking or lines.any(func(l): return l.who in PHONED and l.born == now): return false
	lines = lines.filter(func(l): return l.who not in PHONED or l.age > 0.0)
	for l: Dictionary in lines: if l.who in PHONED: l.left = minf(l.left, 0.3)
	return true
const PHONED := ["operator", "phone", "mum", "caller"]

## Sounds, for those who do not hear them. How often it knocks is a number somebody may need.
func heard(what: String, arg = null) -> void:
	if not sett.get("captions_sound", false): return
	var t := ""; var from := ""
	if what == "doorknocks" and arg is Array:
		var n: Array = arg.map(func(q): return NUM[clampi(int(q), 0, 9)]); t = "knocking: " + ", ".join(n) if n.size() > 1 else ("one knock" if int(arg[0]) == 1 else n[0] + " knocks"); from = "door_leaf"
	elif HEARD.has(what): t = HEARD[what][0]; from = HEARD[what][1]
	else: return
	_sound(t + (_where_from((host.room.n[from] as Node3D).global_position) if from and host and host.get("room") and host.room.n.has(from) else ""))
## The building by itself, from audio.gd.
func heard_at(what: String, at: Vector3) -> void: if BY_ITSELF.has(what) and sett.get("captions_sound", false): _sound(BY_ITSELF[what] + _where_from(at))
func _where_from(at: Vector3) -> String:
	if host == null or not host.get("you") or not at.is_finite(): return ""
	var to: Vector3 = host.you.cam.global_transform.affine_inverse() * at; if to.length() < 0.6: return ""
	return ", behind you" if to.z > absf(to.x) * 0.7 else ", to the left" if to.x < -absf(to.z) else ", to the right" if to.x > absf(to.z) else ""
func _sound(t: String) -> void:
	t = "[" + t + "]"
	for l: Dictionary in lines: if l.sound and l.text == t: l.left = 2.2; return
	if lines.filter(func(l): return l.sound).size() >= 3: return
	lines.append({who = "", text = t, key = t, rank = 1, press = false, first = false, whole = t, left = 2.4, need = 1.2, age = 0.0, out = false, sound = true, wait = 0.0, born = Engine.get_process_frames(), clock = _clock()})

## An ending begins: what was still waiting to be said is not said any more, what stands there goes. Lines that came with the ending itself stay.
func cut_short() -> void:
	var now := Engine.get_process_frames(); var t := _clock(); var fresh := func(l: Dictionary) -> bool: return now - int(l.born) <= 2 and absf(t - float(l.clock)) < 0.25 # by the clock of the night too: hours can pass between two pictures
	lines = lines.filter(func(l: Dictionary) -> bool: return fresh.call(l) or l.age > 0.0)
	for l: Dictionary in lines: if not fresh.call(l): l.left = minf(l.left, 0.3)
func _clock() -> float: return float(host.g.state.get("t", 0.0)) if host and host.get("g") else 0.0

## What is on the glass now: one voice, and one sound.
func on_glass() -> Array:
	var out := []; for l: Dictionary in lines: if l.sound: out.append(l); break
	var head := _head(); if not head.is_empty(): out.append(head)
	return out
## Whoever asks something takes the place of the captions: the queue stands still for as long.
func _asked() -> bool: return not menu.is_empty() and String(menu.get("text", "")) != ""

func note(text: String, red := false) -> void:
	for x: Dictionary in notes: if x.text == text: x.left = 4.4; return
	notes.append({text = text, left = 4.4, age = 0.0, red = red})
	if notes.size() > 3: notes.pop_front()

func open_menu(m: Dictionary) -> void:
	menu = m; menu_age = 0.0; hover = -1; menu_rects = []; menu_pages = []
	var from := 0.0
	for t: String in pages(String(m.get("text", "")), cap_px(), room_for_words()): menu_pages.append({text = t, from = from}); from += reading(t)

func close_menu() -> void:
	if _asked(): lines = lines.filter(func(l): return l.rank > 0 and (l.age < l.need or l.sound)) # what had been read before the question does not come back
	menu = {}

func clear() -> void:
	lines.clear(); notes.clear(); tried.clear(); menu = {}; label = {}; tray = 0.0; plain = false; jot.left = 0.0

func update(dt: float) -> void:
	S = _s(); clock += dt; var busy := not menu.is_empty()
	if not _asked() and not quiet: # nobody reads them behind a form, so they wait
		var head := _head()
		if not head.is_empty() and head.age <= 0.0 and head.first: head.first = false; voiced.emit(head.who, head.whole)
		var waits := lines.any(func(l): return l != head and not l.sound)
		for l: Dictionary in on_glass(): l.age += dt; l.left -= dt * (1.5 if waits and l.age > l.need and not l.sound else 1.0); if waits and l.age > l.need and l.left > 0.25 and not l.sound: l.left = minf(l.left, 0.9)
		for l: Dictionary in lines: if l.age <= 0.0: l.wait += dt
		lines = lines.filter(func(l): return l.left > 0.0 and not (l.rank == 0 and l.wait > 7.0)) # an answer that comes too late is no answer
	jot.age += dt; jot.left = maxf(0.0, jot.left - dt); key_down = move_toward(key_down, 0.0, dt * 6.0)
	for x: Dictionary in notes: x.age += dt; x.left -= dt
	notes = notes.filter(func(x): return x.left > 0.0)
	menu_age += dt; saved = maxf(0.0, saved - dt)
	if not label.is_empty(): label_old = label
	label_a = move_toward(label_a, 1.0 if not label.is_empty() and not busy else 0.0, dt * 10.0)
	tray = maxf(0.0, tray - dt); tray_a = move_toward(tray_a, 1.0 if tray > 0.0 else 0.0, dt * 6.0)
	if keys_hint != hint_was and keys_hint != "": hint_was = keys_hint; hint_t = 0.0; teach("see:" + keys_hint.left(18))
	hint_t += dt; hint_a = move_toward(hint_a, 1.0 if keys_hint != "" and not (taught("see:" + keys_hint.left(18)) > 4 and hint_t > 3.5) else 0.0, dt * 3.0)
	var scene: bool = host != null and host.get("mode") == 4; scene_t = scene_t + dt if scene else 0.0
	var paper_up := _words_on_paper().size() > 0
	if not paper_up: plain = false
	plain_a = move_toward(plain_a, 1.0 if plain else 0.0, dt * 7.0); cat_a = move_toward(cat_a, 1.0 if paper_up and not plain else 0.0, dt * 4.0)
	hover = -1
	if busy:
		var p := aim * pad.size
		for i in menu_rects.size(): if menu_rects[i].grow(4 * S).has_point(p): hover = i
	mark.at = aim; mark.on = show_dot and pad.visible; mark.free = free; mark.hot = hover >= 0 or on_page or not label.is_empty() and not busy; mark.far = not label.is_empty() and label.get("far", false) and not on_page; mark.slide = slides; mark.update(dt)
	pad.queue_redraw(); cap.queue_redraw()

# ------------------------------------------------------------------ keys this layer looks at itself
func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion: did["Mouse"] = did.get("Mouse", 0.0) + e.relative.length() * 0.002; return
	if e is InputEventMouseButton and e.pressed:
		if plain and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: plain_at = clampf(plain_at + (90.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -90.0) * S, 0.0, plain_h); get_viewport().set_input_as_handled(); return
		if plain and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: plain = false; get_viewport().set_input_as_handled(); return
		if e.button_index == MOUSE_BUTTON_LEFT: _used(); did["Left button"] = did.get("Left button", 0.0) + 0.5
		elif e.button_index == MOUSE_BUTTON_RIGHT: did["Right button"] = 1.0
	if not (e is InputEventKey and e.pressed) or e.echo: return
	var c: int = e.physical_keycode if e.physical_keycode else e.keycode; var act := Keys.of(c)
	if host and host.get("forms") and host.forms.typing(): return # the letters belong to the page
	if act in Keys.WALK: did[Keys.walk()] = did.get(Keys.walk(), 0.0) + 0.35
	elif act: did[Keys.label(act)] = 1.0
	if act == "use": _used()
	if act == "plain" and _words_on_paper().size(): plain = not plain; plain_at = 0.0; plain_words = _words_on_paper(); get_viewport().set_input_as_handled()
	elif plain and c == KEY_ESCAPE: plain = false; get_viewport().set_input_as_handled()
	elif plain and c in [KEY_DOWN, KEY_UP, KEY_PAGEDOWN, KEY_PAGEUP]: plain_at = clampf(plain_at + {KEY_DOWN: 60.0, KEY_UP: -60.0, KEY_PAGEDOWN: 500.0, KEY_PAGEUP: -500.0}[c] * S, 0.0, plain_h); get_viewport().set_input_as_handled()
func _used() -> void: key_down = 1.0; if not label.is_empty() and label.get("verb", "") and not label.get("far", false): teach("use")
## The words of the paper that is held up, or nothing when there is no paper or it is a form to fill in.
func _words_on_paper() -> Array:
	if host == null or not host.get("paper") or not host.paper.shown or not host.get("forms") or not host.forms.has_method("plain"): return []
	return host.forms.plain(host.paper)

# ------------------------------------------------------------------ drawing
func _plate(on: Control, r: Rect2, col: Color, a := 1.0, round_ := 5.0) -> void: soft.bg_color = Color(col, col.a * a); soft.set_corner_radius_all(int(round_ * S)); on.draw_style_box(soft, r)
func _write(on: Control, at: Vector2, t: String, px: int, col: Color, font: Font = null, shade := 0.0) -> void:
	if font == null: font = f
	if shade > 0.0: on.draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, maxi(2, int(px * 0.22)), Color(DARK, shade * col.a))
	on.draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
## A key, as on a keyboard: a light cap with a dark letter, so that it is never taken for a word somebody says. Returns how wide it was.
func _cap(on: Control, at: Vector2, t: String, h: float, a: float, down := 0.0) -> float:
	var px := int(h * 0.66); var w := maxf(h, _w(t, px, fb) + h * 0.50); var r := h * 0.18; var skirt := h * 0.12 * (1.0 - down); at.y += h * 0.12 * down
	line_box.set_border_width_all(0); line_box.draw_center = true; line_box.set_corner_radius_all(int(r + 2.0 * S)); line_box.bg_color = Color(DARK, 0.80 * a); on.draw_style_box(line_box, Rect2(at - Vector2(2, 2) * S, Vector2(w + 4.0 * S, h + skirt + 4.0 * S)))
	line_box.set_corner_radius_all(int(r)); line_box.bg_color = Color(0.56, 0.52, 0.45, a); on.draw_style_box(line_box, Rect2(at + Vector2(0, skirt), Vector2(w, h))); line_box.bg_color = Color(WARM, a); on.draw_style_box(line_box, Rect2(at, Vector2(w, h)))
	_write(on, at + Vector2((w - _w(t, px, fb)) / 2.0, h * 0.73), t, px, Color(DARK, a), fb); return w
## The same as an outline, where it is only a reminder.
func _key(on: Control, at: Vector2, t: String, h: float, a: float) -> float:
	var px := int(h * KEY); var w := maxf(h, _w(t, px, fb) + h * 0.56); line_box.draw_center = true; line_box.bg_color = Color(DARK, 0.55 * a); line_box.border_color = Color(WARM, 0.66 * a); line_box.set_border_width_all(maxi(1, int(1.4 * S))); line_box.border_width_bottom = maxi(2, int(2.8 * S)); line_box.set_corner_radius_all(int(h * 0.20)); on.draw_style_box(line_box, Rect2(at, Vector2(w, h)))
	_write(on, at + Vector2((w - _w(t, px, fb)) / 2.0, h * 0.70), t, px, Color(WARM, 0.95 * a), fb); return w

func _paint() -> void:
	var sz := pad.size; var ink := 22.0 * S
	var y := sz.y - 44.0 * S
	if tray_a > 0.0 and not inv.is_empty(): _tray(sz, tray_a); y -= 142.0 * S * tray_a
	hints_at = Rect2(); if hint_a > 0.0: _hints(sz)
	# answers
	menu_rects = []
	if not menu.is_empty() and not covered:
		var n: int = menu.choices.size(); var h := 46.0 * S; var gap := 7.0 * S; var px := int(26.0 * S); var wide := 0.0
		for q: Dictionary in menu.choices: wide = maxf(wide, _w(q.t, px, f))
		wide = minf(wide + 84.0 * S, sz.x * 0.86); var x := (sz.x - wide) / 2.0; var from := y - n * (h + gap); var small := px
		for q: Dictionary in menu.choices: while _w(q.t, small, f) > wide - 74.0 * S and small > 10: small -= 1
		for i in n:
			var a := clampf((menu_age - 0.04 * i) * 8.0, 0.0, 1.0); var r := Rect2(x, from + i * (h + gap) + (1.0 - a) * 8.0 * S, wide, h); var on := i == hover; menu_rects.append(r)
			_plate(pad, r, Color(WARM, 0.96) if on else Color(DARK, 0.86), a, 6.0)
			_write(pad, r.position + Vector2(20.0 * S, h * 0.66), str(i + 1), int(px * 0.86), Color(DARK if on else WARM, (0.62 if on else 0.5) * a), fb); _write(pad, r.position + Vector2(52.0 * S, h * 0.66), menu.choices[i].t, small, Color(DARK if on else WARM, a), f)
		y = from
	base_y = y
	if label_a > 0.0 and not label_old.is_empty(): _label(sz, label_old, label_a)
	# slips: what the Company notes about you
	for i in notes.size():
		var x: Dictionary = notes[i]; var a := clampf(x.age * 7.0, 0.0, 1.0) * clampf(x.left * 2.5, 0.0, 1.0); var px := int(ink); var w := minf(_w(x.text, px, f), sz.x * 0.6); var h := 40.0 * S; var r := Rect2(34.0 * S - (1.0 - clampf(x.age * 7.0, 0.0, 1.0)) * 12.0 * S, 34.0 * S + i * (h + 7.0 * S), w + 38.0 * S, h)
		_plate(pad, r, Color(DARK, 0.76), a); pad.draw_rect(Rect2(r.position + Vector2(0, 7.0 * S), Vector2(4.0 * S, h - 14.0 * S)), Color(ALARM if x.red else WARM, (1.0 if x.red else 0.55) * a)); pad.draw_string(f, r.position + Vector2(20.0 * S, h * 0.66), x.text, HORIZONTAL_ALIGNMENT_LEFT, w + 4.0 * S, px, Color(WARM, a))
	if jot.left > 0.0 and not quiet: _jot(sz)
	# kept
	if saved > 0.0 and (not quiet or saved_text != "Saved"):
		var a := clampf((2.4 - saved) * 6.0 if saved_text == "Saved" else 1.0, 0.0, 1.0) * clampf(saved * 2.0, 0.0, 1.0); var px := int(22.0 * S); var w := _w(saved_text, px, f); var at := Vector2(sz.x - 40.0 * S - w, sz.y - (92.0 if scene_t > 0.0 or cat_a > 0.0 else 40.0) * S); _plate(pad, Rect2(at - Vector2(38, 27) * S, Vector2(w + 50.0 * S, 38.0 * S)), Color(DARK, 0.45), a, 8.0); _write(pad, at, saved_text, px, Color(WARM, 0.86 * a), f, 0.6)
		var c := at - Vector2(26.0 * S, 17.0 * S); var draw := clampf((2.4 - saved) * 2.6 - 0.3, 0.0, 1.0); pad.draw_rect(Rect2(c, Vector2(15, 20) * S), Color(DARK, 0.5 * a)); pad.draw_rect(Rect2(c, Vector2(15, 20) * S), Color(WARM, 0.8 * a), false, 1.4 * S)
		for i in 3: pad.draw_line(c + Vector2(3.2, 5.5 + i * 4.6) * S, c + Vector2(3.2 + 8.6 * clampf(draw * 3.0 - i, 0.0, 1.0), 5.5 + i * 4.6) * S, Color(WARM, 0.8 * a), 1.3 * S)
	if scene_t > 0.9: var a := clampf((scene_t - 0.9) * 2.0, 0.0, 1.0) * clampf((5.0 - scene_t) * 1.5, 0.0, 1.0); if a > 0.0: var w := _w("Skip", int(22.0 * S), f); var kw := _w("Space", int(32.0 * S * KEY), fb) + 32.0 * S * 0.56; var at := Vector2(sz.x - 48.0 * S - w - kw, sz.y - 66.0 * S); _key(pad, at, "Space", 32.0 * S, a); _write(pad, at + Vector2(kw + 9.0 * S, 24.0 * S), "Skip", int(22.0 * S), Color(WARM, 0.85 * a), f, 0.6)
var base_y := 0.0 ## captions stand on this, when something lies at the lower edge

## A small sheet and a pencil in the upper right corner.
func _jot(sz: Vector2) -> void:
	var a := clampf(jot.age * 5.0, 0.0, 1.0) * clampf(jot.left * 2.5, 0.0, 1.0); var px := int(21.0 * S); var seen := []; for t: String in jot.titles: if t not in seen: seen.append(t)
	var t := "Journal updated: " + (", ".join(seen) if seen.size() < 3 else "%s and %d more" % [seen[0], seen.size() - 1]); var key := Keys.label("journal") if jots <= 3 else ""; var kh := 25.0 * S; var kw := (maxf(kh, _w(key, int(kh * 0.66), fb) + kh * 0.5) + 12.0 * S) if key else 0.0
	var w := _w(t, px, f); var at := Vector2(sz.x - 36.0 * S - w - kw, 58.0 * S - (1.0 - clampf(jot.age * 5.0, 0.0, 1.0)) * 6.0 * S); var c := at - Vector2(36.0 * S, 19.0 * S)
	pad.draw_colored_polygon(PackedVector2Array([c, c + Vector2(17, 0) * S, c + Vector2(22, 5) * S, c + Vector2(22, 26) * S, c + Vector2(0, 26) * S]), Color(0.90, 0.85, 0.72, 0.94 * a)); pad.draw_polyline(PackedVector2Array([c + Vector2(17, 0) * S, c + Vector2(17, 5) * S, c + Vector2(22, 5) * S]), Color(0.45, 0.38, 0.28, a), 1.2 * S, true)
	for i in 3: var k := clampf(jot.age * 2.6 - 0.2 - i * 0.7, 0.0, 1.0); if k > 0.0: pad.draw_line(c + Vector2(4, 9 + i * 5.5) * S, c + Vector2(4 + (13 if i < 2 else 8) * k, 9 + i * 5.5) * S, Color(0.16, 0.18, 0.36, a), 1.6 * S, true)
	var row := clampi(int(jot.age * 2.6 - 0.2), 0, 2); var tip := c + Vector2(4 + 13 * clampf(fmod(jot.age * 2.6 - 0.2, 1.0) if jot.age < 1.2 else 0.9, 0.0, 1.0), 9 + row * 5.5) * S; pad.draw_line(tip + Vector2(2.2, -2.8) * S, tip + Vector2(11, -14) * S, Color(0.83, 0.62, 0.20, a), 3.6 * S, true); pad.draw_line(tip, tip + Vector2(2.6, -3.3) * S, Color(0.20, 0.17, 0.15, a), 2.2 * S, true)
	_write(pad, at, t, px, Color(WARM, 0.92 * a), f, 0.75); if key: _cap(pad, at + Vector2(w + 12.0 * S, -kh * 0.80), key, kh, a)

## What pressing does, close to the mark: the key and the verb; under it, small, what the thing is. Its shade is thin, only enough for it to be read on white paper.
func _label(sz: Vector2, l: Dictionary, a: float) -> void:
	var px := int(25.0 * S); var small := int(21.0 * S); var far: bool = l.get("far", false); var verb: String = "" if far else l.get("verb", ""); var kh := 28.0 * S; var key := Keys.label("use"); var use: bool = (true if l.get("use") else false) and held != "" and icons.has(held); var off := (24.0 if free else 20.0) * S
	var kw := (maxf(kh, _w(key, int(kh * 0.66), fb) + kh * 0.50) + 10.0 * S) if verb else 0.0; var iw := 34.0 * S if use and verb else 0.0; var w := maxf(kw + iw + _w(verb, px, fb), _w(l.name, small, f) + kw); var h := (60.0 if verb else 26.0) * S
	# right and below; where that would lie on a caption or leave the picture, one of the other three corners
	var at := aim * sz; var best := Rect2(); var shut := [words_at, hints_at]; for r: Rect2 in menu_rects: shut.append(r)
	for c: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		best = Rect2(at + Vector2(off if c.x > 0.0 else -off - w, 6.0 * S if c.y > 0.0 else -6.0 * S - h), Vector2(w, h)); if Rect2(Vector2(16, 16) * S, sz - Vector2(32, 32) * S).encloses(best) and not shut.any(func(r: Rect2) -> bool: return r.has_area() and r.intersects(best.grow(6.0 * S))): break
	var p := best.position; p.x += (1.0 - a) * 7.0 * S
	_plate(pad, Rect2(p - Vector2(7, 5) * S, Vector2(w + 16.0 * S, h + 6.0 * S)), Color(DARK, 0.52), a, 9.0)
	if verb == "": _write(pad, p + Vector2(0, 19.0 * S), l.name, small, Color(WARM, 0.80 * a), f, 0.8); return
	_cap(pad, p, key, kh, a, key_down); var x := p.x + kw
	if use: pad.draw_texture_rect(icons[held], Rect2(Vector2(x - 3.0 * S, p.y - 2.0 * S), Vector2(31, 31) * S), false, Color(1, 1, 1, a)); x += iw
	_write(pad, Vector2(x, p.y + 23.0 * S), verb, px, Color(1.0, 0.985, 0.95, a), fb, 0.9); _write(pad, Vector2(p.x + kw, p.y + 52.0 * S), l.name, small, Color(WARM, 0.84 * a), f, 0.8)

## "W A S D: walk     Mouse: look": one under the other in the lower left corner. One that has been used goes away by itself.
func _hints(sz: Vector2) -> void:
	var parts := []; var h := 27.0 * S; var px := int(21.0 * S); var text := keys_hint if keys_hint else hint_was; var step := 34.0 * S; var wide := 0.0; var full := 0.0
	for bit in text.replace("     ", "|").replace("   ", "|").split("|", false):
		var q := bit.strip_edges(); var i := q.find(": "); var key := q.left(i) if i > 0 and i < 26 else ""; var what := q.substr(i + 2) if key else q; var a := 1.0
		if did.has(key) and text.begins_with(Keys.walk()): a = clampf(2.0 - float(did[key]) * 1.0, 0.0, 1.0)
		if a <= 0.02: continue
		var w := 0.0; var caps := key.split(" ") if key.length() > 1 and key.replace(" ", "").length() * 2 - 1 == key.length() else PackedStringArray([key]) if key else PackedStringArray()
		for c in caps: w += maxf(h, _w(c, int(h * KEY), fb) + h * 0.56) + 3.0 * S
		wide = maxf(wide, w); full = maxf(full, w + (9.0 * S if key else 0.0) + _w(what, px, f)); parts.append([caps, what, w, a])
	if parts.is_empty(): return
	var y := sz.y - 34.0 * S - parts.size() * step; hints_at = Rect2(34.0 * S, y, full, parts.size() * step); _plate(pad, hints_at.grow_individual(12.0 * S, 9.0 * S, 14.0 * S, 3.0 * S), Color(DARK, 0.42), hint_a, 9.0)
	for q: Array in parts:
		var a: float = q[3] * hint_a; var x := 34.0 * S; for c: String in q[0]: x += _key(pad, Vector2(x, y), c, h, a) + 3.0 * S
		_write(pad, Vector2(34.0 * S + q[2] + (9.0 * S if q[0].size() else 0.0), y + 20.0 * S), q[1], px, Color(WARM, 0.86 * a), f, 0.75); y += step

func _tray(sz: Vector2, a: float) -> void:
	var n := inv.size(); var c := minf(86.0 * S, (sz.x * 0.94) / n - 8.0 * S); var w := n * (c + 8.0 * S) - 8.0 * S; var x := (sz.x - w) / 2.0; var y := sz.y - 34.0 * S - c + (1.0 - a) * 10.0 * S
	for i in n:
		var id: String = inv[i]; var on := id == held; var r := Rect2(x + i * (c + 8.0 * S), y - (8.0 * S if on else 0.0), c, c); _plate(pad, r, Color(0.13, 0.115, 0.10, 0.86) if on else Color(DARK, 0.72), a, 7.0)
		if on: line_box.draw_center = false; line_box.border_color = Color(WARM, 0.9 * a); line_box.set_border_width_all(maxi(1, int(2.0 * S))); line_box.set_corner_radius_all(int(7.0 * S)); pad.draw_style_box(line_box, r)
		if icons.has(id): pad.draw_texture_rect(icons[id], r.grow(-9.0 * S), false, Color(1, 1, 1, (1.0 if on else 0.86) * a))
		_write(pad, r.position + Vector2(8, 22) * S, str((i + 1) % 10), int(21.0 * S), Color(WARM, (0.95 if on else 0.6) * a), fb, 0.6)
	if held != "" and inv.has(held):
		var name: String = GameRules._Codes.ITEMS[held].name; var px := int(24.0 * S); var kw := 0.0; var key := taught("self") < EASY; var hint := "use it on yourself"; var w1 := _w(name, px, fb); if key: kw = 24.0 * S + 32.0 * S + 8.0 * S + _w(hint, int(22.0 * S), f)
		var p := Vector2((sz.x - w1 - kw) / 2.0, y - 26.0 * S); _plate(pad, Rect2(p - Vector2(14, 28) * S, Vector2(w1 + kw + 28.0 * S, 40.0 * S)), Color(DARK, 0.80), a); _write(pad, p, name, px, Color(WARM, a), fb)
		if key: p.x += w1 + 24.0 * S; _key(pad, p - Vector2(0, 24.0 * S), Keys.label("self"), 32.0 * S, a); _write(pad, p + Vector2(40.0 * S, 0), hint, int(22.0 * S), Color(WARM, 0.8 * a), f)

# ------------------------------------------------------------------ captions and plain type, above everything
func _paint_words() -> void:
	if plain_a > 0.0: _plain(plain_a)
	elif cat_a > 0.0: var kh := 32.0 * S; var px := int(22.0 * S); var t := "plain type"; var at := Vector2(cap.size.x - 44.0 * S - _w(t, px, f) - kh - 9.0 * S, cap.size.y - 66.0 * S); _plate(cap, Rect2(at - Vector2(12, 9) * S, Vector2(_w(t, px, f) + kh + 33.0 * S, 50.0 * S)), Color(DARK, 0.5), cat_a); _key(cap, at, Keys.label("plain"), kh, cat_a); _write(cap, at + Vector2(kh + 9.0 * S, 24.0 * S), t, px, Color(WARM, 0.86 * cat_a), f)
	if plain: return
	words_at = Rect2(); var show := on_glass().filter(func(l): return l.age > 0.0)
	if _asked() and menu_pages.size(): # a letter is read on its own paper: main.gd empties the text
		var i := 0; while i < menu_pages.size() - 1 and menu_age > menu_pages[i + 1].from: i += 1
		show = [{who = menu.who, text = menu_pages[i].text, left = 9.0, age = menu_age - menu_pages[i].from + 0.05, sound = false}]
	elif quiet: return
	else: show = show.filter(func(l): return l.sound or captions)
	var st := _stand(show.size()); var y: float = st[1]
	for i in range(show.size() - 1, -1, -1): var was := y; y = caption(cap, show[i], st[0], y, cap_px(), S, st[2]); words_at = Rect2(st[0] - last_w / 2.0, y, last_w, was - y) if not words_at.has_area() else words_at.merge(Rect2(st[0] - last_w / 2.0, y, last_w, was - y)); y -= 8.0 * S
## Where words stand: the middle, the lower edge, how wide at most (-1: as wide as usual). Beside a page while one is up, close to the edge while you lean in, otherwise with some air under them.
func _stand(n := 1) -> Array:
	var sz := cap.size; var low := base_y if base_y > 0.0 and (tray_a > 0.0 or not menu.is_empty()) else sz.y
	if host and host.get("paper") and host.paper.shown and menu.is_empty():
		var side: float = (sz.x - host.paper.across(sz)) / 2.0; if side > 300.0 * S: return [side / 2.0, sz.y * 0.80, minf(side - 60.0 * S, 480.0 * S)]
		return [sz.x / 2.0, sz.y - 10.0 * S, -1.0]
	if low < sz.y: return [sz.x / 2.0, low - 24.0 * S, -1.0]
	if host and host.get("you") and host.you.focus_id.begins_with("mu_"): return [sz.x / 2.0, cap_px() * (2.6 + 1.3 * (n - 1)) + (48.0 + 26.0 * (n - 1)) * S, -1.0] # the big monitor has its knobs at the bottom: words hang from the top
	if host and host.get("you") and host.you.focus_id == "keypad": var left: float = sz.x / 2.0 - sz.y * 0.482; if left > 300.0 * S: return [left / 2.0, sz.y * 0.80, left - 44.0 * S] # its lowest keys lie where words would stand
	return [sz.x / 2.0, sz.y - (24.0 if host and host.get("you") and host.you.focus_id != "" else 62.0) * S, -1.0]
var last_w := 0.0 ## of the caption that was drawn last

## Draws one caption standing on y, returns its top. Also used for the sample on the settings form.
func caption(on: Control, l: Dictionary, x: float, y: float, px: int, s: float, wide := -1.0) -> float:
	var a := clampf(l.age * 12.0, 0.0, 1.0) * clampf(l.left * 5.0, 0.0, 1.0); var mode := clampi(int(sett.get("cap_color", 0)), 0, 3); var back: float = pow(clampf(sett.get("cap_back", 0.45), 0.0, 1.0), 0.40); var tint: Color = VOICE.get(l.who, WARM); var name: String = NAMES.get(l.who, "") if sett.get("cap_names", true) else ""
	var font: Font = fi if l.who in WIRED else f; var col := (Color.WHITE if mode == 2 else tint if mode == 1 else Color(1.0, 0.90, 0.36) if mode == 3 else WARM); if l.sound: px = int(px * 0.84); col = Color(WARM, 0.9)
	var r := rows(l.text, px, wide if wide > 0.0 else room_for_words() * 1.03); if r.is_empty(): r = lay(l.text, px, wide if wide > 0.0 else room_for_words() * 1.03, font) # narrow: as many lines as it takes
	var lh := px * 1.28; var np := maxi(int(px * 0.66), ceili(21.0 * s)); var nh := np * 1.45 if name else 0.0; var w := _w(name, np, fb) if name else 0.0
	for q in r: w = maxf(w, _w(q, px, font))
	var h := r.size() * lh + nh + px * 0.44; var top_ := y - h; last_w = w + px * 1.1
	if back > 0.01 or mode == 2: soft.bg_color = Color(DARK, (maxf(back, 0.88) if mode == 2 else back) * a); soft.set_corner_radius_all(int(px * 0.22)); on.draw_style_box(soft, Rect2(x - w / 2.0 - px * 0.55, top_, w + px * 1.1, h))
	var yy := top_ + px * 0.22; var shade := clampf(1.0 - back * 0.8, 0.25, 1.0) * 0.85
	if name: yy += nh; _say(on, Vector2(x - _w(name, np, fb) / 2.0, yy - np * 0.35), name, np, Color(tint, 0.95 * a), fb, shade, s)
	for q in r: yy += lh; _say(on, Vector2(roundf(x - _w(q, px, font) / 2.0), roundf(yy - lh * 0.27)), q, px, Color(col, col.a * a), font, shade, s)
	return top_
func _say(on: Control, at: Vector2, t: String, px: int, col: Color, font: Font, shade: float, s: float) -> void:
	on.draw_string_outline(font, at + Vector2(0, 1.2 * s), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, maxi(2, int(px * 0.16)), Color(DARK, shade * col.a)); on.draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)

func lay(t: String, px: int, w: float, font: Font = null) -> PackedStringArray:
	var out := PackedStringArray()
	for chunk in t.split("\n"):
		var row := ""
		for word in chunk.split(" "):
			var q := row + " " + word if row else word
			if _w(q, px, font) > w and row: out.append(row); q = word
			row = q
		out.append(row)
	return out

## The same words as on the paper, set large and plain.
func _plain(a: float) -> void:
	var sz := cap.size; cap.draw_rect(Rect2(Vector2.ZERO, sz), Color(DARK, 0.93 * a)); var w := minf(940.0 * S, sz.x * 0.86); var x := (sz.x - w) / 2.0; var y := 118.0 * S - plain_at; var px := int(31.0 * S); var lh := px * 1.5; var full := 0.0
	for i in plain_words.size():
		var t: String = plain_words[i]; var head := i == 0; var ps := int(px * 1.3) if head else px; var l := ps * 1.3 if head else lh
		for row in lay(t, ps, w, fb if head else f):
			if y > -l and y < sz.y + l: _write(cap, Vector2(x, y), row, ps, Color(WARM, a), fb if head else f)
			y += l; full += l
		y += lh * 0.5; full += lh * 0.5
	plain_h = maxf(0.0, full + 220.0 * S - sz.y)
	if plain_h > 0.0: var bar := sz.y * sz.y / (sz.y + plain_h); cap.draw_rect(Rect2(x + w + 36.0 * S, (sz.y - bar) * plain_at / plain_h, 5.0 * S, bar), Color(WARM, 0.35 * a))
	var at := Vector2(sz.x - 250.0 * S, sz.y - 66.0 * S); _key(cap, at, Keys.label("plain"), 32.0 * S, a); _write(cap, at + Vector2(41, 24) * S, "back to the paper", int(22.0 * S), Color(WARM, 0.86 * a), f)

func load_icons() -> void:
	for id: String in GameRules._Codes.ITEMS:
		var p := "res://assets/icons/%s.png" % id
		if ResourceLoader.exists(p): icons[id] = load(p)
## Small pictures of everything that fits in a pocket. Run tests/icons.tscn after changing a model.
func photograph(room: Room, from: Node) -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(320, 320); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; from.add_child(vp)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.86, 0.82, 0.76); e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_ACES; cam.environment = e
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.8, 0.7, 0); sun.light_energy = 2.0; vp.add_child(sun)
	for id: String in GameRules._Codes.ITEMS:
		var o := room.item(id); vp.add_child(o); o.rotation = Vector3(0.75, 0.6, 0) if id not in ["axe", "extinguisher", "cat", "mug", "mug_tea", "mug_water", "mug_fish", "cola", "smallcan"] else Vector3(0.35, 0.6, 0)
		var bb := AABB(); var first := true
		for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false): var a: AABB = mi.global_transform * mi.get_aabb(); bb = a if first else bb.merge(a); first = false
		cam.size = maxf(bb.size.x, bb.size.y) * 1.12; cam.position = bb.get_center() + Vector3(0, 0, 3); cam.near = 0.1
		await from.get_tree().process_frame; await RenderingServer.frame_post_draw
		icons[id] = ImageTexture.create_from_image(vp.get_texture().get_image()); o.queue_free(); await from.get_tree().process_frame
	vp.queue_free()
