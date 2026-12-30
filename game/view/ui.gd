class_name UI
extends CanvasLayer
## The little that is drawn on the glass: captions like the ones on old televisions, and strips from a label maker.

const TAPE := {black = Color(0.055, 0.058, 0.065), red = Color(0.55, 0.055, 0.045), blue = Color(0.06, 0.15, 0.36), green = Color(0.05, 0.25, 0.13)}
const VOICE := {you = Color(1, 1, 1), control = Color(1.0, 0.93, 0.25), door = Color(0.35, 1.0, 0.45), sys = Color(0.72, 0.76, 0.80), other = Color(1.0, 0.62, 0.80), operator = Color(1.0, 0.93, 0.25), phone = Color(0.35, 0.95, 1.0), mum = Color(1.0, 0.75, 0.55), caller = Color(1.0, 0.62, 0.80), fish = Color(1.0, 0.66, 0.25), radio = Color(0.35, 0.95, 1.0), tape = Color(0.35, 0.95, 1.0), inspector = Color(0.95, 0.75, 0.35), you2 = Color(0.85, 0.9, 1.0)}
const NAMES := {control = "CONTROL", door = "THE DOOR", other = "THE OTHER GUARD", operator = "OPERATOR", mum = "MUM", radio = "RADIO", tape = "TAPE", inspector = "INSPECTOR", phone = "PHONE", caller = "PAULINE", fish = "GERALD"}

var post: ColorRect
var fx: ShaderMaterial
var pad: Control ## draws everything below
var f_cap: Font = load("res://assets/fonts/vt323.ttf")
var f_tape: Font = load("res://assets/fonts/archivo.ttf")
var bold: FontVariation

var lines := [] ## captions: {who, text, left, age}
var label := {} ## {name, verb, use}
var label_a := 0.0
var notes := [] ## toasts: {text, left, age, red}
var menu := {} ## the open choice
var menu_age := 0.0
var menu_rects := []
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
var captions := true
var quiet := false
var typed := {} ## the terminal: {lines, prompt, buf} while in use
var S := 1.0

func build() -> void:
	layer = 5
	post = ColorRect.new(); post.set_anchors_preset(Control.PRESET_FULL_RECT); post.mouse_filter = Control.MOUSE_FILTER_IGNORE; fx = ShaderMaterial.new(); fx.shader = load("res://shaders/post.gdshader"); post.material = fx; add_child(post)
	pad = Control.new(); pad.set_anchors_preset(Control.PRESET_FULL_RECT); pad.mouse_filter = Control.MOUSE_FILTER_IGNORE; pad.draw.connect(_paint); add_child(pad)
	bold = FontVariation.new(); bold.base_font = f_tape; bold.variation_opentype = {"wght": 720, "wdth": 104}

func set_fx(k: String, v) -> void: fx.set_shader_parameter(k, v)
func get_fx(k: String) -> float: var v = fx.get_shader_parameter(k); return float(v) if v is float or v is int else 0.0

# ------------------------------------------------------------------ what the rules say
func say(who: String, text: String, dur: float) -> void:
	if text.strip_edges() == "": return
	lines.append({who = who, text = text, left = dur if dur > 0.0 else 2.2 + text.length() * 0.058, age = 0.0})
	if lines.size() > 3: lines.pop_front()

func note(text: String, red := false) -> void:
	notes.append({text = text, left = 4.2, age = 0.0, red = red})
	if notes.size() > 4: notes.pop_front()

func open_menu(m: Dictionary) -> void:
	menu = m; menu_age = 0.0; hover = -1; menu_rects = []

func close_menu() -> void: menu = {}

func clear() -> void:
	lines.clear(); notes.clear(); menu = {}; label = {}; tray = 0.0; typed = {}

func update(dt: float) -> void:
	var busy := not menu.is_empty()
	for l: Dictionary in lines: l.age += dt; if not busy or l != lines[-1]: l.left -= dt
	lines = lines.filter(func(l): return l.left > 0.0)
	for x: Dictionary in notes: x.age += dt; x.left -= dt
	notes = notes.filter(func(x): return x.left > 0.0)
	menu_age += dt
	label_a = move_toward(label_a, 1.0 if not label.is_empty() and not busy else 0.0, dt * 9.0)
	hot = move_toward(hot, 1.0 if not label.is_empty() or hover >= 0 else 0.0, dt * 10.0)
	tray = maxf(0.0, tray - dt); tray_a = move_toward(tray_a, 1.0 if tray > 0.0 else 0.0, dt * 6.0); hint_a = move_toward(hint_a, 1.0 if keys_hint != "" else 0.0, dt * 3.0)
	hover = -1
	if busy:
		var p := aim * pad.size
		for i in menu_rects.size(): if menu_rects[i].grow(5 * S).has_point(p): hover = i
	pad.queue_redraw()

# ------------------------------------------------------------------ drawing
## One strip of label tape: raised white letters, one at a time, never quite even.
func tape(at: Vector2, text: String, h: float, col: Color, a := 1.0, lit := false) -> Rect2:
	text = text.to_upper(); var fs := int(h * 0.62); var pitch := fs * 0.80; var w := text.length() * pitch + h * 0.9
	var r := Rect2(at, Vector2(w, h)); var c := col.lightened(0.22) if lit else col
	pad.draw_rect(Rect2(r.position + Vector2(2, 3) * S, r.size), Color(0, 0, 0, 0.45 * a)); pad.draw_rect(r, Color(c, a)); pad.draw_rect(Rect2(r.position, Vector2(w, maxf(1, h * 0.07))), Color(1, 1, 1, 0.13 * a)); pad.draw_rect(Rect2(r.position + Vector2(0, h * 0.93), Vector2(w, h * 0.07)), Color(0, 0, 0, 0.35 * a))
	for i in 5: pad.draw_rect(Rect2(r.end.x - h * 0.10, r.position.y + h * (0.1 + 0.18 * i), h * 0.05, h * 0.09), Color(0, 0, 0, 0.4 * a)) # the snipped end
	for i in text.length():
		var ch := text[i]
		if ch == " ": continue
		var cw := bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var p := Vector2(at.x + h * 0.45 + i * pitch + (pitch - cw) / 2, at.y + h * 0.725 + sin(i * 7.3 + text.length()) * h * 0.012)
		pad.draw_rect(Rect2(at.x + h * 0.45 + i * pitch + pitch * 0.02, at.y + h * 0.17, pitch * 0.96, h * 0.66), Color(1, 1, 1, 0.035 * a)); pad.draw_string(bold, p + Vector2(1, 1.4) * S, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.5 * a)); pad.draw_string(bold, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.95, 0.95, 0.92, (0.86 + 0.14 * absf(sin(i * 3.7))) * a))
	return r

func tape_w(text: String, h: float) -> float: return text.length() * int(h * 0.62) * 0.80 + h * 0.9

func _wrap(text: String, fs: int, w: float) -> PackedStringArray:
	var out := PackedStringArray(); var row := ""
	for word in text.replace("\n", " ").split(" ", false):
		var t := (row + " " + word) if row else word
		if f_cap.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w and row: out.append(row); row = word
		else: row = t
	if row: out.append(row)
	return out

func _paint() -> void:
	var sz := pad.size; S = sz.y / 900.0
	if show_dot:
		var p := aim * sz; var r := lerpf(1.6, 2.4, hot) * S
		pad.draw_circle(p, r + 1.2 * S, Color(0, 0, 0, 0.45)); pad.draw_circle(p, r, Color(1, 1, 1, lerpf(0.55, 0.95, hot)))
		if hot > 0.02: pad.draw_arc(p, 9.0 * S * lerpf(0.5, 1.0, hot), 0, TAU, 28, Color(1, 1, 1, 0.55 * hot), 1.4 * S, true)
	var y := sz.y - 46 * S
	if hint_a > 0.0: var hs := int(22 * S); var w := f_cap.get_string_size(keys_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x; pad.draw_string(f_cap, Vector2((sz.x - w) / 2, sz.y - 16 * S), keys_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, Color(0.75, 0.8, 0.85, 0.75 * hint_a))
	if tray_a > 0.0 and not inv.is_empty(): _tray(sz, tray_a); y -= 120 * S * tray_a
	# answers
	menu_rects = []
	if not menu.is_empty():
		var h := 34.0 * S; var n: int = menu.choices.size(); var top := y - n * (h + 9 * S)
		for i in n:
			var txt := "%d  %s" % [i + 1, menu.choices[i].t]; var hh := h; var w := tape_w(txt, hh)
			if w > sz.x * 0.86: hh = h * sz.x * 0.86 / w; w = tape_w(txt, hh)
			var a := clampf((menu_age - 0.05 * i) * 7.0, 0, 1); menu_rects.append(tape(Vector2((sz.x - w) / 2 + (8 * S if i == hover else 0.0), top + i * (h + 9 * S) + (1.0 - a) * 10 * S), txt, hh, TAPE.red if i == hover else TAPE.black, a, false))
		y = top - 14 * S
	# captions: black boxes, one colour for each voice
	var shown := lines.duplicate()
	if not menu.is_empty() and menu.get("text", ""): shown = [{who = menu.who, text = menu.text, left = 9.0, age = menu_age + 9.0}]
	if (captions or not menu.is_empty()) and not quiet:
		var fs := int(31 * S)
		for k in range(shown.size() - 1, -1, -1):
			var l: Dictionary = shown[k]; var a := clampf(l.left * 4.0, 0, 1); var who: String = NAMES.get(l.who, ""); var txt: String = l.text; var rows := _wrap((who + ": " if who else "") + txt, fs, sz.x * 0.62); var rh := fs * 1.02; var seen := int(l.age * 62.0) + 3
			y -= rows.size() * rh
			for i in rows.size():
				var row := rows[i]; var part := row.substr(0, clampi(seen, 0, row.length())); seen -= row.length() + 1; var full := f_cap.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var w := f_cap.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var x := roundf((sz.x - full) / 2)
				if part == "": continue
				pad.draw_rect(Rect2(x - 9 * S, y + i * rh, w + 18 * S, rh), Color(0, 0, 0, 0.88 * a)); pad.draw_string(f_cap, Vector2(x, y + i * rh + fs * 0.79), part, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(VOICE.get(l.who, Color.WHITE), a))
			y -= 7 * S
	# what you are pointing at
	if label_a > 0.0 and not label.is_empty():
		var p := aim * sz + Vector2(20, 14) * S; var h := 25.0 * S; var w1 := tape_w(label.name, h); var w2 := tape_w(label.verb, h) if label.verb else 0.0
		p.x = minf(p.x, sz.x - maxf(w1, w2) - 14 * S); p.y = minf(p.y, sz.y - 70 * S)
		tape(p, label.name, h, TAPE.black, label_a)
		if label.verb: tape(p + Vector2(0, h + 4 * S), label.verb, h, TAPE.blue if label.get("use") else TAPE.red, label_a * (0.45 if label.get("far") else 1.0))
	# slips
	for i in notes.size():
		var x: Dictionary = notes[i]; var a := clampf(x.age * 8.0, 0, 1) * clampf(x.left * 3.0, 0, 1); var h := 25.0 * S
		var txt: String = x.text; var w := tape_w(txt, h); if w > sz.x * 0.8: h *= sz.x * 0.8 / w
		tape(Vector2(26 * S - (1.0 - clampf(x.age * 6.0, 0, 1)) * 60 * S, 26 * S + i * 33 * S), txt, h, TAPE.red if x.red else TAPE.black, a)

func _tray(sz: Vector2, a: float) -> void:
	var c := 74.0 * S; var n := inv.size(); var w := n * (c + 8 * S); var x := (sz.x - w) / 2; var y := sz.y - 34 * S - c
	for i in n:
		var id: String = inv[i]; var r := Rect2(x + i * (c + 8 * S), y - (10 * S if id == held else 0.0), c, c); var on := id == held
		pad.draw_rect(r, Color(0.02, 0.024, 0.03, 0.80 * a)); pad.draw_rect(r, Color(0.95, 0.30, 0.22, a) if on else Color(0.5, 0.56, 0.62, 0.35 * a), false, 1.5 * S)
		if icons.has(id): pad.draw_texture_rect(icons[id], r.grow(-4 * S), false, Color(1, 1, 1, a))
		pad.draw_string(f_cap, r.position + Vector2(5, 17) * S, str((i + 1) % 10), HORIZONTAL_ALIGNMENT_LEFT, -1, int(20 * S), Color(1, 1, 1, 0.6 * a))
	if held != "" and inv.has(held):
		var it: Dictionary = GameRules._Codes.ITEMS[held]; var h := 25.0 * S; var tw := tape_w(it.name, h); tape(Vector2((sz.x - tw) / 2, y - 50 * S), it.name, h, TAPE.black, a)

func load_icons() -> void:
	for id: String in GameRules._Codes.ITEMS:
		var p := "res://assets/icons/%s.png" % id
		if ResourceLoader.exists(p): icons[id] = load(p)
## Small pictures of everything that fits in a pocket. Run tests/icons.tscn after changing a model.
func photograph(room: Room, host: Node) -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(128, 128); vp.own_world_3d = true; vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; host.add_child(vp)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.6, 0.7, 0.9); e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_ACES; cam.environment = e
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.8, 0.7, 0); sun.light_energy = 2.0; vp.add_child(sun)
	for id: String in GameRules._Codes.ITEMS:
		var o := room.item(id); vp.add_child(o); o.rotation = Vector3(0.75, 0.6, 0) if id not in ["axe", "extinguisher", "cat", "mug", "mug_tea", "mug_water", "mug_fish", "cola", "smallcan"] else Vector3(0.35, 0.6, 0)
		var bb := AABB(); var first := true
		for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false): var a: AABB = mi.global_transform * mi.get_aabb(); bb = a if first else bb.merge(a); first = false
		cam.size = maxf(bb.size.x, bb.size.y) * 1.12; cam.position = bb.get_center() + Vector3(0, 0, 3); cam.near = 0.1
		await host.get_tree().process_frame; await RenderingServer.frame_post_draw
		icons[id] = ImageTexture.create_from_image(vp.get_texture().get_image()); o.queue_free(); await host.get_tree().process_frame
	vp.queue_free()
