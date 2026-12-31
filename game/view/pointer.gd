class_name Pointer
extends CanvasLayer
## Where you point. It has the highest layer in the game to itself, so no page, menu, fade or caption can ever lie over it, and it is drawn at the very spot that is asked about: `at` is what main.gd aims with.
## In the room it is a small mark in the middle; over anything flat (a page, a choice, a thing you lean in to) it is larger. Over something that can be used it opens a ring.

const TOP := 100
const WHITE := Color(0.985, 0.955, 0.89)
const EDGE := Color(0.03, 0.026, 0.022)
const LOUD := Color(1.0, 0.84, 0.18) ## the ring in high contrast
var pad: Control
var at := Vector2(0.5, 0.5) ## 0..1 of the picture
var on := false
var free := false ## it moves by itself: a page or a choice is up, or you lean in
var hot := false ## on something that can be used
var far := false ## which is out of reach
var slide := false ## which is pushed along a line
var sett := {}
var k := 0.0
var f := 0.0
var push := 0.0 ## 1 when a button goes down

func _init() -> void:
	layer = TOP; pad = Control.new(); pad.set_anchors_preset(Control.PRESET_FULL_RECT); pad.mouse_filter = Control.MOUSE_FILTER_IGNORE; pad.draw.connect(_paint); add_child(pad)
func seen() -> bool: return on and (free or hot or bool(sett.get("cross", true)))
func spot() -> Vector2: return at * pad.size
func update(dt: float) -> void: k = move_toward(k, 1.0 if hot else 0.0, dt * 9.0); f = move_toward(f, 1.0 if free else 0.0, dt * 12.0); push = move_toward(push, 0.0, dt * 6.0); pad.queue_redraw()
func _input(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: push = 1.0

func _paint() -> void: if seen(): mark(pad, spot(), (pad.size.y if pad.size.y > 0.0 else 1080.0) / 1080.0, k, f)
## Also drawn as the sample on the settings form.
func mark(on_: Control, p: Vector2, s: float, k_: float, f_: float) -> void:
	s *= clampf(float(sett.get("pt_size", 1.0)), 0.5, 2.5); var a := clampf(float(sett.get("pt_strength", 1.0)), 0.2, 1.0); var loud := bool(sett.get("pt_contrast", false)); var ring := LOUD if loud else WHITE
	var r := lerpf(2.7, 5.2, f_) * s * (1.0 + 0.10 * k_ - 0.18 * push); var edge := lerpf(1.7, 2.5, f_) * s * (1.5 if loud else 1.0)
	if k_ > 0.01:
		var q := lerpf(12.0, 15.5, f_) * s * lerpf(0.62, 1.0, k_) * (1.0 - 0.14 * push); var w := lerpf(1.8, 2.3, f_) * s * (1.35 if loud else 1.0); var gap := 0.42 if far else 0.0
		for i in 4 if far else 1: for z: Array in [[w + 2.0 * edge * 0.62, Color(EDGE, 0.78 * a * k_)], [w, Color(ring, (0.6 if far else 1.0) * a * k_)]]: on_.draw_arc(p, q, i * PI / 2 + gap, (i + 1) * PI / 2 - gap if far else TAU, 14 if far else 48, z[1], z[0], true)
		if slide: for d: float in [-1.0, 1.0]: for z: Array in [[w + edge, Color(EDGE, 0.78 * a * k_)], [w, Color(ring, a * k_)]]: var tip := p + Vector2(d * (q + 9.0 * s), 0); on_.draw_polyline(PackedVector2Array([tip + Vector2(-d * 4.5, -5) * s, tip, tip + Vector2(-d * 4.5, 5) * s]), z[1], z[0], true)
	if loud: on_.draw_circle(p, r + edge + 1.6 * s, Color(1, 1, 1, a), true, -1.0, true)
	on_.draw_circle(p, r + edge, Color(EDGE, (1.0 if loud else lerpf(0.72, 0.92, f_)) * a), true, -1.0, true); on_.draw_circle(p, r, Color(Color.WHITE if loud else WHITE, a), true, -1.0, true)
