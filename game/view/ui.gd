class_name UI
extends CanvasLayer
## The little that is on the glass and not in the room: words that were said, what you are pointing at, your pockets.
## Everything here is drawn after the picture effects. Captions are on a layer of their own above the fades, so nothing can dim or grain them.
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
const HEARD := {doorphone = ["a telephone rings behind the door", "door_leaf"], phonering = ["the telephone rings", "phone"], meow = ["miaow", ""], purr = ["purring", ""], alarm = ["alarm", ""], ding = ["the lift bell", ""], chirp = ["the smoke detector chirps", ""], creak = ["the door creaks", "door_leaf"], letter = ["paper through the letterbox", "door_leaf"], mail = ["the terminal beeps: mail", ""], clockstop = ["the clock stops", ""],
	kettleclick = ["the kettle clicks off", ""], wind = ["wind", ""], holdmusic = ["hold music", ""], shutter = ["steel leaves part", ""], glassbreak = ["glass breaks", ""], wheel = ["the wheel turns", "door_leaf"], mugdoor = ["somebody breathing", "door_leaf"], swing = ["something swings open", ""], dead = ["the line is dead", ""], chime = ["a chime", ""], steam = ["steam", ""], squeak = ["squeak", ""], tape = ["tape running", ""], rewind = ["tape rewinding", ""], axedoor = ["an axe in the door", ""], axewall = ["an axe in the wall", ""], cover_stuck = ["the cover holds", ""], unlock = ["a lock lets go", ""], locked = ["locked", ""]}
const CPS := 17.0 ## characters a second that anybody can read
const KEY := 0.665 ## how much of a key its letter takes. Keys are 32 high at 1080, so that the letter is 14 pixels at 720: nothing on the glass is smaller
const EASY := 7 ## how often a key is shown before it is taken as known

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

var lines := [] ## captions in the order they were said, a page of at most two lines each: {who, text, left, age, need, sound}
var label := {} ## {name, verb, use, far}
var label_a := 0.0
var label_old := {}
var notes := [] ## slips: {text, left, age, red}
var menu := {} ## the open choice
var menu_age := 0.0
var covered := false ## the form for a break lies over everything
var menu_rects := []
var menu_pages := []
var hover := -1
var aim := Vector2(0.5, 0.5)
var show_dot := true
var hot := 0.0 ## how much the pointer is on something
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

func build() -> void:
	layer = 5
	post = ColorRect.new(); post.set_anchors_preset(Control.PRESET_FULL_RECT); post.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx = ShaderMaterial.new(); fx.shader = load("res://shaders/post.gdshader"); post.material = fx; add_child(post)
	pad = _sheet(self, _paint); top = CanvasLayer.new(); top.layer = 22; add_child(top); cap = _sheet(top, _paint_words)
	f = face(400); fb = face(600); fi = face(400, 0.19); host = get_parent()
	for b: StyleBoxFlat in [soft, line_box]: b.anti_aliasing_size = 0.7; b.corner_detail = 6
	if host and host.get("g"):
		var g: Object = host.g; g.connect("sfx", heard); g.connect("save_changed", func(_s): _mark("Saved"))
		if g.has_signal("learned"): g.connect("learned", func(_id, e): if not e.is_empty(): _mark("Written down"))
static func _sheet(into: Node, draw: Callable) -> Control: var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.draw.connect(draw); into.add_child(c); return c
static func face(weight: int, slant := 0.0) -> FontVariation: var v := FontVariation.new(); v.base_font = load("res://assets/fonts/plex.ttf"); v.variation_opentype = {"wght": weight, "wdth": 100}; v.opentype_features = {"tnum": 1}; v.variation_transform = Transform2D(Vector2(1, 0), Vector2(slant, 1), Vector2.ZERO); return v

func options(s: Dictionary) -> void:
	sett = s; captions = s.get("captions", true)
	if not sett.has("taught"): sett.taught = {}
func taught(k: String) -> int: return int(sett.get("taught", {}).get(k, 0))
func teach(k: String, n := 1) -> void: if sett.has("taught"): sett.taught[k] = taught(k) + n
func set_fx(k: String, v) -> void: fx.set_shader_parameter(k, v)
func get_fx(k: String) -> float: var v = fx.get_shader_parameter(k); return float(v) if v is float or v is int else 0.0
func _mark(t: String) -> void:
	if t == "Saved" and saved > 1.6 and saved_text != t: return
	saved = 2.4; saved_text = t

# ------------------------------------------------------------------ words that were said
func cap_px() -> int: return int([27.0, 33.0, 41.0][clampi(int(sett.get("cap_size", 1)), 0, 2)] * _s())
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

func say(who: String, text: String, dur := 0.0) -> void:
	if text.strip_edges() == "": return
	var p := pages(text.strip_edges(), cap_px(), room_for_words()); var need := 0.0; for t: String in p: need += reading(t)
	var stretch := maxf(1.0, dur / need)
	for t: String in p: lines.append({who = who, text = t, left = reading(t) * stretch + 0.5, need = reading(t) * 0.8, age = 0.0, out = false, sound = false, born = Engine.get_process_frames(), clock = _clock()})
	while lines.size() > 12: lines.pop_front()

## Sounds, for those who do not hear them. How often it knocks is a number somebody may need.
func heard(what: String, arg = null) -> void:
	if not sett.get("captions_sound", false): return
	var t := ""; var from := ""
	if what == "doorknocks" and arg is Array:
		var n: Array = arg.map(func(q): return NUM[clampi(int(q), 0, 9)]); t = "knocking: " + ", ".join(n) if n.size() > 1 else ("one knock" if int(arg[0]) == 1 else n[0] + " knocks"); from = "door_leaf"
	elif HEARD.has(what): t = HEARD[what][0]; from = HEARD[what][1]
	else: return
	if from and host and host.get("room") and host.room.n.has(from) and host.get("you"):
		var cam: Camera3D = host.you.cam; var to: Vector3 = cam.global_transform.affine_inverse() * (host.room.n[from] as Node3D).global_position; if to.z > 0.4: t += ", behind you"
	t = "[" + t + "]"
	for l: Dictionary in lines: if l.sound and l.text == t: l.left = 2.2; return
	lines.append({who = "", text = t, left = 2.4, need = 1.2, age = 0.0, out = false, sound = true, born = Engine.get_process_frames(), clock = _clock()})

## An ending begins: what was still waiting to be said is not said any more, what stands there goes. Lines that came with the ending itself stay.
func cut_short() -> void:
	var now := Engine.get_process_frames(); var t := _clock(); var fresh := func(l: Dictionary) -> bool: return now - int(l.born) <= 2 and absf(t - float(l.clock)) < 0.25 # by the clock of the night too: hours can pass between two pictures
	lines = lines.filter(func(l: Dictionary) -> bool: return fresh.call(l) or l.age > 0.0)
	for l: Dictionary in lines: if not fresh.call(l): l.left = minf(l.left, 0.3)
func _clock() -> float: return float(host.g.state.get("t", 0.0)) if host and host.get("g") else 0.0

## What is on the glass now: two voices and one sound at the most, the longest there first.
func on_glass() -> Array:
	var out := []; var who := {}; var sounds := 0; var voices := 0
	for l: Dictionary in lines:
		if l.sound and sounds < 1: sounds += 1; out.append(l)
		if not l.sound and not who.has(l.who) and voices < 2: who[l.who] = true; voices += 1; out.append(l)
	return out

func note(text: String, red := false) -> void:
	notes.append({text = text, left = 4.4, age = 0.0, red = red})
	if notes.size() > 3: notes.pop_front()

func open_menu(m: Dictionary) -> void:
	menu = m; menu_age = 0.0; hover = -1; menu_rects = []; menu_pages = []
	var from := 0.0
	for t: String in pages(String(m.get("text", "")), cap_px(), room_for_words()): menu_pages.append({text = t, from = from}); from += reading(t)

func close_menu() -> void: menu = {}

func clear() -> void:
	lines.clear(); notes.clear(); menu = {}; label = {}; tray = 0.0; plain = false

func update(dt: float) -> void:
	S = _s(); var busy := not menu.is_empty(); var now := on_glass()
	for l: Dictionary in now:
		var waits := false; for o: Dictionary in lines: if o != l and not now.has(o) and (o.who == l.who or now.size() > 1): waits = true
		l.age += dt; l.left -= dt * (1.5 if waits and l.age > l.need else 1.0)
		if waits and l.age > l.need and l.left > 0.25: l.left = minf(l.left, 0.9)
	lines = lines.filter(func(l): return l.left > 0.0)
	for x: Dictionary in notes: x.age += dt; x.left -= dt
	notes = notes.filter(func(x): return x.left > 0.0)
	menu_age += dt; saved = maxf(0.0, saved - dt)
	if not label.is_empty(): label_old = label
	label_a = move_toward(label_a, 1.0 if not label.is_empty() and not busy else 0.0, dt * 10.0)
	hot = move_toward(hot, 1.0 if not label.is_empty() or hover >= 0 else 0.0, dt * 10.0)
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
	var c: int = e.physical_keycode if e.physical_keycode else e.keycode
	if c in [KEY_W, KEY_A, KEY_S, KEY_D]: did["W A S D"] = did.get("W A S D", 0.0) + 0.35
	elif c == KEY_F: did["F"] = 1.0
	elif c == KEY_E: _used()
	if c == KEY_T and _words_on_paper().size(): plain = not plain; plain_at = 0.0; plain_words = _words_on_paper(); get_viewport().set_input_as_handled()
	elif plain and c == KEY_ESCAPE: plain = false; get_viewport().set_input_as_handled()
	elif plain and c in [KEY_DOWN, KEY_UP, KEY_PAGEDOWN, KEY_PAGEUP]: plain_at = clampf(plain_at + {KEY_DOWN: 60.0, KEY_UP: -60.0, KEY_PAGEDOWN: 500.0, KEY_PAGEUP: -500.0}[c] * S, 0.0, plain_h); get_viewport().set_input_as_handled()
func _used() -> void: if not label.is_empty() and label.get("verb", "") and not label.get("far", false): teach("use")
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
## A key, as on a keyboard. Returns how wide it was.
func _key(on: Control, at: Vector2, t: String, h: float, a: float) -> float:
	var px := int(h * KEY); var w := maxf(h, _w(t, px, fb) + h * 0.56); line_box.draw_center = true; line_box.bg_color = Color(DARK, 0.55 * a); line_box.border_color = Color(WARM, 0.66 * a); line_box.set_border_width_all(maxi(1, int(1.4 * S))); line_box.border_width_bottom = maxi(2, int(2.8 * S)); line_box.set_corner_radius_all(int(h * 0.20)); on.draw_style_box(line_box, Rect2(at, Vector2(w, h)))
	_write(on, at + Vector2((w - _w(t, px, fb)) / 2.0, h * 0.70), t, px, Color(WARM, 0.95 * a), fb); return w

func _paint() -> void:
	var sz := pad.size; var ink := 25.0 * S
	if show_dot: _dot(aim * sz)
	var y := sz.y - 44.0 * S
	if tray_a > 0.0 and not inv.is_empty(): _tray(sz, tray_a); y -= 142.0 * S * tray_a
	if hint_a > 0.0: _hints(sz, y - (8.0 * S if tray_a > 0.0 else 0.0)); y -= 48.0 * S * hint_a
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
		var x: Dictionary = notes[i]; var a := clampf(x.age * 7.0, 0.0, 1.0) * clampf(x.left * 2.5, 0.0, 1.0); var px := int(ink); var w := minf(_w(x.text, px, f), sz.x * 0.6); var h := 44.0 * S; var r := Rect2(34.0 * S - (1.0 - clampf(x.age * 7.0, 0.0, 1.0)) * 12.0 * S, 34.0 * S + i * (h + 7.0 * S), w + 38.0 * S, h)
		_plate(pad, r, Color(DARK, 0.76), a); pad.draw_rect(Rect2(r.position + Vector2(0, 7.0 * S), Vector2(4.0 * S, h - 14.0 * S)), Color(ALARM if x.red else WARM, (1.0 if x.red else 0.55) * a)); pad.draw_string(f, r.position + Vector2(20.0 * S, h * 0.66), x.text, HORIZONTAL_ALIGNMENT_LEFT, w + 4.0 * S, px, Color(WARM, a))
	# kept
	if saved > 0.0 and not quiet:
		var a := clampf((2.4 - saved) * 6.0, 0.0, 1.0) * clampf(saved * 2.0, 0.0, 1.0); var px := int(22.0 * S); var w := _w(saved_text, px, f); var at := Vector2(sz.x - 40.0 * S - w, sz.y - (92.0 if scene_t > 0.0 else 40.0) * S); _write(pad, at, saved_text, px, Color(WARM, 0.8 * a), f, 0.6)
		var c := at - Vector2(26.0 * S, 17.0 * S); var draw := clampf((2.4 - saved) * 2.6 - 0.3, 0.0, 1.0); pad.draw_rect(Rect2(c, Vector2(15, 20) * S), Color(DARK, 0.5 * a)); pad.draw_rect(Rect2(c, Vector2(15, 20) * S), Color(WARM, 0.8 * a), false, 1.4 * S)
		for i in 3: pad.draw_line(c + Vector2(3.2, 5.5 + i * 4.6) * S, c + Vector2(3.2 + 8.6 * clampf(draw * 3.0 - i, 0.0, 1.0), 5.5 + i * 4.6) * S, Color(WARM, 0.8 * a), 1.3 * S)
	if scene_t > 0.9: var a := clampf((scene_t - 0.9) * 2.0, 0.0, 1.0) * clampf((5.0 - scene_t) * 1.5, 0.0, 1.0); if a > 0.0: var w := _w("Skip", int(22.0 * S), f); var kw := _w("Space", int(32.0 * S * KEY), fb) + 32.0 * S * 0.56; var at := Vector2(sz.x - 48.0 * S - w - kw, sz.y - 66.0 * S); _key(pad, at, "Space", 32.0 * S, a); _write(pad, at + Vector2(kw + 9.0 * S, 24.0 * S), "Skip", int(22.0 * S), Color(WARM, 0.85 * a), f, 0.6)
var base_y := 0.0 ## captions stand on this

func _dot(p: Vector2) -> void:
	var r := lerpf(2.0, 2.6, hot) * S; pad.draw_circle(p, r + 1.3 * S, Color(DARK, 0.5), true, -1.0, true); pad.draw_circle(p, r, Color(WARM, lerpf(0.62, 1.0, hot)), true, -1.0, true)
	if hot > 0.02:
		var far: bool = label.get("far", false); var q := 11.0 * S * lerpf(0.65, 1.0, hot); pad.draw_arc(p, q, 0, TAU, 40, Color(DARK, 0.35 * hot), 3.4 * S, true)
		for i in 4: pad.draw_arc(p, q, i * PI / 2 + (0.45 if far else 0.0), (i + 1) * PI / 2 - (0.45 if far else 0.0), 12, Color(WARM, (0.45 if far else 0.8) * hot), 1.6 * S, true)

## What it is, and what pressing does.
func _label(sz: Vector2, l: Dictionary, a: float) -> void:
	var px := int(25.0 * S); var small := int(22.0 * S); var verb: String = l.get("verb", ""); var far: bool = l.get("far", false); var kh := 32.0 * S; var key := verb != "" and not far and taught("use") < EASY; var use: bool = (true if l.get("use") else false) and held != "" and icons.has(held)
	var w1 := _w(l.name, px, fb); var lead := (kh + 9.0 * S if key else 0.0) + (34.0 * S if use else 0.0); var w := maxf(w1, (_w(verb, small, f) + lead) if verb else 0.0); var h := (76.0 if verb else 38.0) * S
	var p := aim * sz + Vector2(26, 20) * S; p.x = minf(p.x, sz.x - w - 40.0 * S); p.y = minf(p.y, sz.y - h - 40.0 * S)
	_plate(pad, Rect2(p, Vector2(w + 26.0 * S, h)), Color(DARK, 0.76), a); var at := p + Vector2(13.0 * S, 28.0 * S); _write(pad, at, l.name, px, Color(WARM, a), fb)
	if verb == "": return
	at.y += 34.0 * S; if key: _key(pad, at - Vector2(0, 24.0 * S), "E", kh, a); at.x += kh + 9.0 * S
	if use: pad.draw_texture_rect(icons[held], Rect2(at - Vector2(2.0 * S, 23.0 * S), Vector2(30, 30) * S), false, Color(1, 1, 1, a)); at.x += 34.0 * S
	_write(pad, at, verb, small, Color(WARM, (0.45 if far else 0.88) * a), f)

## "W A S D: walk     Mouse: look" is a row of keys. One that has been used goes away by itself.
func _hints(sz: Vector2, y: float) -> void:
	var parts := []; var h := 32.0 * S; var px := int(23.0 * S); var text := keys_hint if keys_hint else hint_was; var total := 0.0
	for bit in text.replace("     ", "|").replace("   ", "|").split("|", false):
		var q := bit.strip_edges(); var i := q.find(": "); var key := q.left(i) if i > 0 and i < 26 else ""; var what := q.substr(i + 2) if key else q; var a := 1.0
		if did.has(key) and text.begins_with("W A S D"): a = clampf(2.0 - float(did[key]) * 1.0, 0.0, 1.0)
		if a <= 0.02: continue
		var w := 0.0; var caps := key.split(" ") if key.length() > 1 and key.replace(" ", "").length() * 2 - 1 == key.length() else PackedStringArray([key]) if key else PackedStringArray()
		for c in caps: w += maxf(h, _w(c, int(h * KEY), fb) + h * 0.56) + 3.0 * S
		w += (6.0 * S if key else 0.0) + _w(what, px, f); parts.append([caps, what, w, a]); total += w + 28.0 * S
	var x := (sz.x - total + 28.0 * S) / 2.0; if parts.is_empty(): return
	_plate(pad, Rect2(x - 18.0 * S, y - 39.0 * S, total + 8.0 * S, 48.0 * S), Color(DARK, 0.66), hint_a, 7.0)
	for q: Array in parts:
		var a: float = q[3] * hint_a; for c: String in q[0]: x += _key(pad, Vector2(x, y - 31.0 * S), c, h, a) + 3.0 * S
		if q[0].size(): x += 6.0 * S
		_write(pad, Vector2(x, y - 7.0 * S), q[1], px, Color(WARM, 0.88 * a), f); x += _w(q[1], px, f) + 28.0 * S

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
		if key: p.x += w1 + 24.0 * S; _key(pad, p - Vector2(0, 24.0 * S), "R", 32.0 * S, a); _write(pad, p + Vector2(40.0 * S, 0), hint, int(22.0 * S), Color(WARM, 0.8 * a), f)

# ------------------------------------------------------------------ captions and plain type, above everything
func _paint_words() -> void:
	if plain_a > 0.0: _plain(plain_a)
	elif cat_a > 0.0: var kh := 32.0 * S; var px := int(22.0 * S); var t := "plain type"; var at := Vector2(cap.size.x - 44.0 * S - _w(t, px, f) - kh - 9.0 * S, cap.size.y - 66.0 * S); _plate(cap, Rect2(at - Vector2(12, 9) * S, Vector2(_w(t, px, f) + kh + 33.0 * S, 50.0 * S)), Color(DARK, 0.5), cat_a); _key(cap, at, "T", kh, cat_a); _write(cap, at + Vector2(kh + 9.0 * S, 24.0 * S), t, px, Color(WARM, 0.86 * cat_a), f)
	if plain: return
	var show := on_glass()
	if not menu.is_empty() and menu_pages.size() and String(menu.get("text", "")) != "": # a letter is read on its own paper: main.gd empties the text
		var i := 0; while i < menu_pages.size() - 1 and menu_age > menu_pages[i + 1].from: i += 1
		show = [{who = menu.who, text = menu_pages[i].text, left = 9.0, age = menu_age - menu_pages[i].from + 0.05, sound = false}]
	elif quiet: return
	if menu.is_empty() or String(menu.get("text", "")) == "": show = show.filter(func(l): return l.sound or captions)
	var y := (base_y if base_y > 0.0 else cap.size.y - 44.0 * S) - 30.0 * S; if menu.is_empty() and hint_a <= 0.0 and tray_a <= 0.0: y -= 22.0 * S
	for i in range(show.size() - 1, -1, -1): y = caption(cap, show[i], cap.size.x / 2.0, y, cap_px(), S) - 9.0 * S

## Draws one caption standing on y, returns its top. Also used for the sample on the settings form.
func caption(on: Control, l: Dictionary, x: float, y: float, px: int, s: float, wide := -1.0) -> float:
	var a := clampf(l.age * 12.0, 0.0, 1.0) * clampf(l.left * 5.0, 0.0, 1.0); var mode := clampi(int(sett.get("cap_color", 0)), 0, 2); var back: float = pow(clampf(sett.get("cap_back", 0.45), 0.0, 1.0), 0.40); var tint: Color = VOICE.get(l.who, WARM); var name: String = NAMES.get(l.who, "") if sett.get("cap_names", true) else ""
	var font: Font = fi if l.who in WIRED else f; var col := (Color.WHITE if mode == 2 else tint if mode == 1 else WARM); if l.sound: px = int(px * 0.84); col = Color(WARM, 0.9)
	var r := rows(l.text, px, wide if wide > 0.0 else room_for_words() * 1.03); if r.is_empty(): r = PackedStringArray([l.text])
	var lh := px * 1.28; var np := maxi(int(px * 0.66), ceili(21.0 * s)); var nh := np * 1.45 if name else 0.0; var w := _w(name, np, fb) if name else 0.0
	for q in r: w = maxf(w, _w(q, px, font))
	var h := r.size() * lh + nh + px * 0.44; var top_ := y - h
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
	var at := Vector2(sz.x - 250.0 * S, sz.y - 66.0 * S); _key(cap, at, "T", 32.0 * S, a); _write(cap, at + Vector2(41, 24) * S, "back to the paper", int(22.0 * S), Color(WARM, 0.86 * a), f)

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
