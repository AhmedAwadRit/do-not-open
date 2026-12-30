class_name Paper
extends Node3D
## A sheet on a clipboard, or a card, held up in front of you. Pages are drawn by hand, and parts of them can be pressed.

const PX := Vector2i(720, 1018)
const INK := Color(0.09, 0.09, 0.12)
const RED := Color(0.68, 0.09, 0.07)
const PENCIL := Color(0.20, 0.22, 0.30, 0.85)

var vp: SubViewport
var pad: Control
var board: Node3D
var card: Node3D
var light: SpotLight3D
var mat := StandardMaterial3D.new()
var draw_page := Callable() ## called with this paper to draw itself
var hot := [] ## {rect, f, kind}
var over := -1
var at := Vector2(-1, -1) ## the pointer, on the paper
var shown := false
var k := 0.0
var as_card := false
var age := 0.0
var dirty := true
var fonts := {}
var on_tick := func(): pass
var grabbed := -1
var tilt := Vector2.ZERO
var rest := Vector3(0, 0, -0.40)

func build(cam: Camera3D) -> void:
	vp = SubViewport.new(); vp.size = PX; vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(vp)
	pad = Control.new(); pad.size = PX; pad.draw.connect(_paint); vp.add_child(pad)
	var s: Node3D = load("res://assets/models/clipboard.glb").instantiate(); Mats.dress(s); board = Node3D.new(); card = Node3D.new(); add_child(board); add_child(card)
	mat.albedo_texture = vp.get_texture(); mat.roughness = 0.9; mat.emission_enabled = true; mat.emission_texture = vp.get_texture(); mat.emission_energy_multiplier = 0.10; mat.albedo_color = Color(0.86, 0.83, 0.78); mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	Mats.swap(s, "m_sheet", mat); Mats.swap(s, "m_card", mat)
	for c: Node3D in s.get_children():
		var n := String(c.name); var into := card if n.begins_with("card") else board; c.owner = null; s.remove_child(c); into.add_child(c); var y := 0.0024 if n == "sheet" else 0.0; c.position = Vector3(0, -0.012, y) if n == "sheet" else Vector3(0, 0, 0.0004 if n == "card_face" else 0.0)
	s.free()
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light = SpotLight3D.new(); light.spot_range = 1.2; light.spot_angle = 40; light.light_energy = 0.0; light.light_color = Color(1.0, 0.92, 0.80); light.light_volumetric_fog_energy = 0.0; light.position = Vector3(0.10, 0.12, 0.42); light.rotation = Vector3(-0.27, 0.24, 0); add_child(light)
	cam.add_child(self); visible = false; position = rest
	for spec in [["body", "archivo", 430, 100], ["bold", "archivo", 760, 102], ["wide", "archivo", 860, 122], ["thin", "archivo", 330, 90]]:
		var f := FontVariation.new(); f.base_font = load("res://assets/fonts/archivo.ttf"); f.variation_opentype = {"wght": spec[2], "wdth": spec[3]}; fonts[spec[0]] = f
	for h in [["hand1", "covered"], ["hand2", "reenie-beanie"], ["hand3", "nanum-pen"], ["hand4", "covered"], ["type", "vt323"]]: fonts[h[0]] = load("res://assets/fonts/%s.ttf" % h[1])

func open(page: Callable, card_ := false) -> void:
	draw_page = page; as_card = card_; board.visible = not card_; card.visible = card_; age = 0.0; dirty = true; over = -1; grabbed = -1
	if not shown: k = 0.0
	shown = true; visible = true

func close() -> void: shown = false; over = -1; grabbed = -1

func turn() -> void: dirty = true

func update(dt: float, aim: Vector2, cam: Camera3D) -> void:
	k = move_toward(k, 1.0 if shown else 0.0, dt * 3.6); var e := 1.0 - pow(1.0 - k, 3.0); visible = k > 0.0
	if not visible: return
	age += dt; tilt = tilt.lerp((aim - Vector2(0.5, 0.5)), 1.0 - exp(-dt * 6.0))
	var size := (cam.fov / 70.0); position = Vector3(rest.x, rest.y - 0.34 * (1.0 - e), rest.z) * Vector3(1, 1, 1.0 / maxf(0.2, tan(deg_to_rad(cam.fov * 0.5)) / tan(deg_to_rad(23.5)))); rotation = Vector3(-0.5 * (1.0 - e) + tilt.y * -0.10, tilt.x * -0.14, 0.012 - 0.06 * (1.0 - e)); light.light_energy = 0.20 * e * size
	var was := over; over = -1; at = _where(aim, cam)
	if shown and k > 0.6:
		for i in hot.size(): if (hot[i].rect as Rect2).has_point(at): over = i
	if grabbed >= 0 and grabbed < hot.size(): hot[grabbed].f.call(clampf((at.x - hot[grabbed].rect.position.x) / hot[grabbed].rect.size.x, 0, 1)); dirty = true
	if was != over: dirty = true; if over >= 0: on_tick.call()
	if dirty or age < 6.0 and as_card: pad.queue_redraw(); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; dirty = false

func _where(aim: Vector2, cam: Camera3D) -> Vector2:
	var sz := cam.get_viewport().get_visible_rect().size; var o := cam.project_ray_origin(aim * sz); var d := cam.project_ray_normal(aim * sz); var face := card if as_card else board; var inv := face.global_transform.affine_inverse(); o = inv * o; d = inv.basis * d
	if absf(d.z) < 0.0001: return Vector2(-1, -1)
	var p := o + d * (-o.z / d.z); var w := 0.212 if as_card else 0.210; var h := 0.300 if as_card else 0.297; var c := 0.0 if as_card else -0.012
	return Vector2((p.x / w + 0.5) * PX.x, (0.5 - (p.y - c) / h) * PX.y)

func press() -> bool:
	if over < 0 or over >= hot.size(): return false
	if hot[over].kind == "slide": grabbed = over; return true
	hot[over].f.call(); dirty = true
	return true

func release() -> void: grabbed = -1

# ------------------------------------------------------------------ a page is made of these
func _paint() -> void:
	hot = []; pad.draw_rect(Rect2(Vector2.ZERO, PX), Color(0.80, 0.78, 0.70)); var r := RandomNumberGenerator.new(); r.seed = 7
	for i in 260: pad.draw_rect(Rect2(r.randi() % PX.x, r.randi() % PX.y, 2, 2), Color(0.35, 0.30, 0.2, r.randf() * 0.12))
	pad.draw_circle(Vector2(560, 860), 74, Color(0.45, 0.32, 0.16, 0.05)); pad.draw_arc(Vector2(560, 860), 74, 0.4, 5.6, 40, Color(0.40, 0.27, 0.12, 0.16), 5.0)
	if draw_page.is_valid(): draw_page.call(self)

func text(f: String, size: int, pos: Vector2, s: String, col := INK, align := 0, width := -1.0) -> void: pad.draw_string(fonts[f], pos, s, align as HorizontalAlignment, width, size, col)
func width(f: String, size: int, s: String) -> float: return fonts[f].get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
## Returns the y just under the paragraph.
func para(f: String, size: int, pos: Vector2, s: String, w: float, lead := 1.25, col := INK, seen := -1) -> float:
	var y := pos.y; var left := seen if seen >= 0 else 1 << 30
	for chunk in s.split("\n"):
		var row := ""
		for word in chunk.split(" "):
			var t := (row + " " + word) if row else word
			if width(f, size, t) > w and row: text(f, size, Vector2(pos.x, y), row.substr(0, maxi(0, left)), col); left -= row.length(); y += size * lead; row = word
			else: row = t
		text(f, size, Vector2(pos.x, y), row.substr(0, maxi(0, left)), col); left -= row.length(); y += size * lead
	return y
func line(a: Vector2, b: Vector2, w := 2.0, col := INK) -> void: pad.draw_line(a, b, col, w)
func box(r: Rect2, col := INK, w := 2.0) -> void: pad.draw_rect(r, col, false, w)
func fill(r: Rect2, col := INK) -> void: pad.draw_rect(r, col)
## A ring round something, as if with a pencil.
func ring(r: Rect2, col := PENCIL, w := 3.0) -> void:
	var c := r.get_center(); var pts := PackedVector2Array(); var rx := r.size.x / 2 + 12; var ry := r.size.y / 2 + 7
	for i in 44: var a := -2.4 + i / 43.0 * (TAU + 0.5); var q := 1.0 + 0.03 * sin(a * 3.0 + r.position.y) + i * 0.0012; pts.append(c + Vector2(cos(a) * rx, sin(a) * ry) * q)
	pad.draw_polyline(pts, col, w, true)
func tick(r: Rect2, col := PENCIL) -> void: pad.draw_polyline(PackedVector2Array([r.position + Vector2(3, r.size.y * 0.5), r.position + Vector2(r.size.x * 0.4, r.size.y - 3), r.position + Vector2(r.size.x + 7, -7)]), col, 4.5, true)
## Words you can press.
func link(f: String, size: int, pos: Vector2, s: String, go: Callable, col := INK, align_right := false) -> Rect2:
	var w := width(f, size, s); if align_right: pos.x -= w
	var r := Rect2(pos - Vector2(0, size * 0.82), Vector2(w, size * 1.08)); text(f, size, pos, s, col); hit(r, go); return r
func hit(r: Rect2, go: Callable, kind := "press", mark := true) -> void:
	hot.append({rect = r.grow(8), f = go, kind = kind})
	if mark and over == hot.size() - 1: ring(r, Color(RED, 0.9))
func stamp(pos: Vector2, s: String, size: int, rot: float, col := RED) -> void:
	var w := width("wide", size, s); pad.draw_set_transform(pos, rot); pad.draw_rect(Rect2(-14, -size * 0.95, w + 28, size * 1.3), Color(col, 0.75), false, 5.0); pad.draw_string(fonts.wide, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(col, 0.78)); pad.draw_set_transform(Vector2.ZERO)
func shape(dots: Array, c: Vector2, step: float, col := INK) -> void:
	var p := func(n: int) -> Vector2: return c + Vector2(((n - 1) % 3 - 1) * step, (floorf((n - 1) / 3.0) - 1) * step)
	for i in range(1, 10): pad.draw_circle(p.call(i), 7, col)
	var pts := PackedVector2Array(); for d in dots: pts.append(p.call(d))
	if pts.size() > 1: pad.draw_polyline(pts, Color(col, 0.7), 5.0, true)
