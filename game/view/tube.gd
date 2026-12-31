class_name Tube
extends Control
## What the big monitor shows when a program runs instead of a camera: letters and lines in one colour, drawn the way a machine of 1987 would.
## Lives inside the monitor's own picture (640 x 408), above the camera's. All it knows it reads from the rules; nothing is decided here.

const Machine := preload("res://core/machine.gd")
const Codes_ := preload("res://core/codes.gd")

const SHOWN_BY_CAMERA := ["behindme", "offscreen", "channelfour", "lookedaway", "smile"]
const W := 640.0
const H := 408.0
const DIM := Color(1, 1, 1, 0.45)
const SOFT := Color(1, 1, 1, 0.72)
const FULL := Color(1, 1, 1, 0.95)
const FAINT := Color(1, 1, 1, 0.18)

var g
var font: Font = preload("res://assets/fonts/vt323.ttf")
var pic: Texture2D ## the camera, for last night
var _t := 0.0
var _next := 0.0
var _was := ""
var _warm := 0.0 ## seconds since this program came up


func _init() -> void:
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Returns true while a program covers the camera.
func follow(game, dt: float) -> bool:
	g = game
	var m: Dictionary = g.state.mon
	var prog: bool = m.view == "prog" and m.prog != "" and not g.state.over in SHOWN_BY_CAMERA
	visible = prog or (m.sharp and g.state.ch == 1 and not g.state.camera_blind and g.state.matrix.has(true))
	if not prog:
		_was = ""
		if visible:
			queue_redraw()
		return false
	_t += dt
	_warm += dt
	if _was != m.prog:
		_was = m.prog
		_warm = 0.0
		_next = 0.0
	_next -= dt
	if _next <= 0.0: # the tube is redrawn twelve times a second, and that is plenty
		_next = 0.08
		queue_redraw()
	return true


func _write(x: float, y: float, text: String, px := 32, col := FULL, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	draw_string(font, Vector2(x, y), text, align, width, px, col)


func _draw() -> void:
	if g == null:
		return
	var m: Dictionary = g.state.mon
	if m.view == "cam" or m.prog == "" or g.state.over in SHOWN_BY_CAMERA: # only the lamps, in the middle of what the camera sees
		for i in 49:
			if g.state.matrix[i]:
				draw_circle(Vector2(W / 2 + (i % 7 - 3) * 21.0, 196 + (floori(i / 7.0) - 3) * 21.0), 9.0, FULL)
		return
	draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.02, 0.02))
	if m.prog == "cal" and m.last and pic:
		_last_night(m)
		return
	var p: Dictionary = Machine.PROGRAMS[m.prog]
	_write(26, 40, "%s %s" % [p.no, p.name], 34)
	_write(26, 40, "DESK 11", 34, DIM, HORIZONTAL_ALIGNMENT_RIGHT, W - 52)
	draw_line(Vector2(26, 50), Vector2(W - 26, 50), DIM, 2.0)
	match m.prog:
		"cal": _picture(m)
		"power": _loads(m)
		"signal": _wave(m)
		"archive": _file(m)
		"net": _plan(m)
		"over": _interlock(m)
	# the knobs and the last answer
	draw_line(Vector2(26, 344), Vector2(W - 26, 344), DIM, 2.0)
	var x := 26.0
	for i in 3:
		if p.knobs[i] != "-":
			var words := "%s %s %d" % ["ABC"[i], p.knobs[i], Machine.shown(m, i)]
			_write(x, 370, words, 26, SOFT)
			x += font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 26.0
	_write(26, 370, "SEND: %s" % p.sends, 26, SOFT, HORIZONTAL_ALIGNMENT_RIGHT, W - 52)
	if m.msg != "":
		_write(26, 397, m.msg, 30)
	elif fmod(_t, 1.0) < 0.55:
		draw_rect(Rect2(26, 378, 14, 20), FULL)


# ---------------------------------------------------------------- 44

## Rings, a grid and a cross. Each knob that is wrong bends it its own way, so each can be put right on its own.
func _picture(m: Dictionary) -> void:
	var off: Array = []
	for i in 3:
		var d: int = int(m.k[i]) - Machine.PICTURE[i]
		off.append(float(d) if absi(d) <= 5 else float(d - 10 * signi(d)))
	var c := Vector2(W / 2, 198)
	var at := func(p: Vector2) -> Vector2:
		var q := p
		q.y *= 1.0 + off[1] * 0.13 # height
		q.x += q.y * off[2] * 0.12 # tilt
		q.x += sin(q.y * 0.045 + _t * 3.0) * off[0] * 7.0 # hold
		return c + q
	for i in range(-5, 6):
		_bent(at, Vector2(i * 34.0, -120), Vector2(i * 34.0, 120), FAINT if i else DIM)
	for i in range(-3, 4):
		_bent(at, Vector2(-190, i * 38.0), Vector2(190, i * 38.0), FAINT if i else DIM)
	for r: float in [118.0, 78.0]:
		var ring := PackedVector2Array()
		for i in 49:
			ring.append(at.call(Vector2.from_angle(TAU * i / 48.0) * r).clamp(Vector2(10, 56), Vector2(W - 10, 338)))
		draw_polyline(ring, FULL if r > 100.0 else DIM, 3.0)
	if m.sharp or g.state.matrix.count(true) > 0: # the forty-nine lamps are on the tube as well
		for i in 49:
			var where: Vector2 = at.call(Vector2((i % 7 - 3) * 19.0, (floori(i / 7.0) - 3) * 19.0))
			if g.state.matrix[i]:
				draw_circle(where, 8.0, FULL)
			elif m.sharp:
				draw_circle(where, 2.0, DIM)


func _bent(at: Callable, a: Vector2, b: Vector2, col: Color) -> void:
	var line := PackedVector2Array()
	for i in 13:
		line.append(at.call(a.lerp(b, i / 12.0)).clamp(Vector2(10, 56), Vector2(W - 10, 338)))
	draw_polyline(line, col, 2.0)


## The camera, a night late: torn sideways, with the date gone.
func _last_night(m: Dictionary) -> void:
	for i in 17:
		var y := i * 24.0
		var tear := sin(i * 12.9 + floorf(_t * 6.0) * 3.7) * (26.0 if i == int(_t * 5.0) % 17 else 5.0)
		draw_texture_rect_region(pic, Rect2(tear, y, W, 24), Rect2(0, y, W, 24), Color(1, 1, 1, 0.8))
	_write(26, 40, "CAM 1  LAST NIGHT", 32)
	_write(26, 388, "--:--:--  --------", 32)
	_write(26, 388, "PLAYBACK", 32, FULL if fmod(_t, 1.0) < 0.6 else FAINT, HORIZONTAL_ALIGNMENT_RIGHT, W - 52)


# ---------------------------------------------------------------- 17

func _loads(m: Dictionary) -> void:
	var s: Dictionary = g.state
	var names := {lights = "LIGHTS", maglock = "DOOR MAG", lift = "LIFT", vent = "FAN", console = "DESK 11"}
	var y := 82.0
	for c: String in names:
		var on: bool = s.power[c]
		_write(40, y, names[c], 30, FULL if on else DIM)
		_blocks(210, y, Machine.LOADS[c], on)
		_write(420, y, "ON" if on else "OFF", 30, FULL if on else DIM)
		y += 31.0
	_write(40, y, "(NO LABEL)", 30, DIM)
	_blocks(210, y, Machine.UNMARKED, false)
	_write(420, y, "WANTS %d" % Machine.UNMARKED, 30, DIM)
	y += 31.0
	_write(40, y, "HEATING", 30, FULL if m.heat > 0 else DIM)
	_blocks(210, y, m.k[1], false)
	_blocks(210, y, m.heat, true)
	y += 36.0
	_write(40, y, "SUPPLY %d   DRAWN %d   LEFT %d" % [Machine.SUPPLY, Machine.used(s) + m.heat, Machine.spare(s) - m.heat], 30)


func _blocks(x: float, y: float, n: int, full: bool) -> void:
	for i in n:
		draw_rect(Rect2(x + i * 26.0, y - 18, 20, 18), FULL if full else DIM, full, -1.0 if full else 2.0)


# ---------------------------------------------------------------- 73

func _wave(m: Dictionary) -> void:
	var id := Machine.station(g)
	_scope(Rect2(40, 66, W - 80, 116))
	_scope(Rect2(40, 212, W - 80, 116))
	_write(48, 88, "THEIRS  %.1f" % g.state.radio.f if g.state.radio.on else "THEIRS", 24, DIM)
	_write(48, 234, "YOURS", 24, DIM)
	if id == "" or id == "music":
		var noise := PackedVector2Array()
		for i in 90:
			var loud := (0.5 if id == "music" else 0.12) * (sin(i * 0.9 + _t * 5.0) * 0.6 + sin(i * 2.3 - _t * 9.0) * 0.4)
			noise.append(Vector2(40 + i * (W - 80) / 89.0, 124 - loud * 48.0))
		draw_polyline(noise, FULL, 3.0)
	else:
		_curve(124, Machine.WAVES[id])
	_curve(270, m.k)
	if m.lock.has(id):
		_write(26, 88, "HEARD", 24, FULL, HORIZONTAL_ALIGNMENT_RIGHT, W - 74)


func _scope(r: Rect2) -> void:
	draw_rect(r, DIM, false, 2.0)
	for i in range(1, 10):
		draw_line(Vector2(r.position.x + r.size.x * i / 10.0, r.position.y), Vector2(r.position.x + r.size.x * i / 10.0, r.end.y), FAINT, 1.0)
	draw_line(Vector2(r.position.x, r.get_center().y), Vector2(r.end.x, r.get_center().y), FAINT, 1.0)


## k: how many waves, how high, how far along. One step of any knob can be seen.
func _curve(y: float, k: Array) -> void:
	var line := PackedVector2Array()
	for i in 161:
		var x := i / 160.0
		line.append(Vector2(40 + x * (W - 80), y - sin(TAU * (x * (k[0] + 1) * 0.5 - k[2] * 0.1)) * (3.0 + k[1] * 5.2)))
	draw_polyline(line, FULL, 3.0)


# ---------------------------------------------------------------- 61

func _file(m: Dictionary) -> void:
	var pages: Array = Machine.file(g)
	var page: int = mini(int(m.page), pages.size() - 1)
	_write(40, 92, "YEAR %d" % g.state.year, 44)
	_write(40, 92, "PAGE %d OF %d" % [page + 1, pages.size()], 30, DIM, HORIZONTAL_ALIGNMENT_RIGHT, W - 80)
	var left := int(_warm * 60.0) # it comes up letter by letter
	var y := 134.0
	for line: String in pages[page]:
		_write(40, y, line.left(maxi(0, left)), 36)
		left -= line.length()
		y += 36.0
	if m.amend == g.state.year and Machine.amendable(g, g.state.year):
		var why := Machine.missing(g, g.state.year)
		_write(26, 330, "AMENDED" if why == "" else "WAITING", 30, FULL if fmod(_t, 0.8) < 0.5 else DIM, HORIZONTAL_ALIGNMENT_RIGHT, W - 66)


# ---------------------------------------------------------------- 29

func _plan(m: Dictionary) -> void:
	var lit: Dictionary = Machine.trace(m)
	var o := Vector2(196, 104)
	var gap := Vector2(76, 88)
	var names := {records = "RECORDS", door = "DOOR", lift = "LIFT"}
	var reach := 26.0
	_write(26, o.y + gap.y + 10, "DESK 11", 30)
	draw_line(Vector2(114, o.y + gap.y), Vector2(o.x - 40, o.y + gap.y), FULL, 5.0)
	for r in 3:
		for c in 4:
			var at := o + Vector2(c, r) * gap
			var on: bool = lit.seen.has([r, c])
			var here: bool = m.k[0] == c and m.k[1] == r
			draw_rect(Rect2(at - Vector2(34, 34), Vector2(68, 68)), FULL if here and fmod(_t, 0.7) < 0.45 else FAINT, false, 3.0 if here else 2.0)
			var sides := Machine.relay(m, r, c)
			for d: Array in [[1, Vector2.UP], [2, Vector2.RIGHT], [4, Vector2.DOWN], [8, Vector2.LEFT]]:
				if sides & d[0]:
					draw_line(at, at + d[1] * (reach + 8.0), FULL if on else DIM, 7.0 if on else 5.0)
			draw_circle(at, 6.0, FULL if on else DIM)
		var end: String = Machine.ENDS[r]
		var up: bool = end in lit.ends
		draw_line(o + Vector2(3, r) * gap + Vector2(40, 0), o + Vector2(3, r) * gap + Vector2(64, 0), FULL if up else DIM, 7.0 if up else 5.0)
		_write(o.x + 3 * gap.x + 72, o.y + r * gap.y + 10, names[end], 30, FULL if up else DIM)


# ---------------------------------------------------------------- 05

func _interlock(m: Dictionary) -> void:
	var y := 118.0
	for x: Array in Machine.locks(g):
		draw_rect(Rect2(60, y - 24, 26, 26), FULL if x[1] else DIM, x[1], -1.0 if x[1] else 3.0)
		_write(108, y, x[0], 34, FULL if x[1] else DIM)
		y += 52.0
	_write(26, 306, "KEYS  I  II  III" if not m.armed else "KEYS  I  II  III  LIVE", 44, FULL if m.armed and fmod(_t, 0.6) < 0.4 else DIM, HORIZONTAL_ALIGNMENT_CENTER, W - 52)
