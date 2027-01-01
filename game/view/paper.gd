class_name Paper
extends Node3D
## Something printed or written, held up in front of you: a sheet, a card, a plate off the wall. Pages are drawn in units of 720 x 1018
## whatever the window is, on a stock from assets/doc (art/stocks.py), and parts of them can be pressed.
## Every line of text is checked against the margins of its stock: see `spills` and tests/sheets.gd.
## The journal is the one thing here that is bound: an open book of two pages with tabs at its edge (BOOK units), and a leaf that really turns over.

const PX := Vector2i(720, 1018)
const LEAST := 21.0 ## no type smaller than this: 14 pixels on a screen 720 high, where one unit is 0.68 of a pixel
const INK := Color(0.13, 0.12, 0.13)
const RED := Color(0.66, 0.12, 0.09)
const BLUE := Color(0.12, 0.17, 0.42)
const PENCIL := Color(0.24, 0.25, 0.30, 0.88)
const FONTS := {helv = "helv.otf", helvb = "helvb.otf", helvcb = "helvcb.otf", schola = "schola.otf", scholab = "scholab.otf", times = "times.otf", timesb = "timesb.otf", gothic = "gothic.otf", gothicb = "gothicb.otf", typed = "typed.ttf", pica = "pica.ttf", line = "line.ttf", gorton = "gorton.ttf", cooper = "cooper.ttf", swash = "swash.ttf",
	h_ines = "h_ines.ttf", h_clerk = "h_clerk.ttf", h_old = "h_old.ttf", h_neat = "h_neat.ttf", h_tall = "h_tall.ttf", h_small = "h_small.ttf", h_quick = "h_quick.ttf", h_caps = "covered.ttf", h_thin = "reenie-beanie.ttf", h_plain = "nanum-pen.ttf"}
## where words may stand on each stock: x, y, w, h. The clip, the holes, the binding and the torn edge are outside it
const SAFE := {form = [46, 34, 628, 960], book = [70, 40, 606, 940], leaflet = [40, 30, 640, 960], note = [94, 100, 600, 880], envelope = [44, 176, 632, 670], brass = [52, 300, 616, 368], sign = [0, 380, 720, 280], photo = [60, 500, 612, 500], tag = [130, 400, 566, 224], letter = [48, 110, 624, 850], report = [44, 40, 632, 950], ledger = [40, 60, 650, 930], foolscap = [62, 50, 616, 930], listing = [52, 40, 616, 940], reporter = [104, 60, 512, 930], squared = [94, 36, 596, 950], scrap = [48, 60, 624, 890], phonecard = [44, 66, 632, 880], slip = [166, 50, 388, 930], timecard = [84, 40, 540, 940], calendar = [40, 830, 640, 170], greeting = [84, 110, 552, 890], book_l = [44, 36, 574, 962], book_r = [684, 36, 560, 962]}
const BOOK := Vector2i(1400, 1018) ## both pages, 640 each, from x = 4; the fold is at 644; what is left of it on the right are the tabs
const FOLD := 644.0
const LEAF := 640.0
const MM := 0.21 / 720.0 ## one unit, in metres
const CLIPPED := ["form", "foolscap", "ledger", "listing", "squared"] ## what is on the clipboard; the rest is only held

static var faces := {}
var vp: SubViewport
var pad: Control
var board: Node3D
var card: Node3D
var clip: Array[Node3D] = []
var page_mesh: Node3D
var light: SpotLight3D
var more := 0.0 ## more of its own light, where the lamps of a scene had to be shut out
const PAGE := 1 << 14 ## visual layer of what you read: lamps that belong to a scene are told to leave it alone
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
var on_tick := func(): pass
var grabbed := -1
var tilt := Vector2.ZERO
var rest := Vector3(0, 0, -0.355)
const FRONT := 0.45 ## drawn as if this much nearer: the torch hand follows the pointer and would come through the page
var q := 1.0 ## pixels to one unit
var stock := ""
var sheet: Texture2D
var safe := Rect2(0, 0, 720, 1018)
var words := [] ## the same page as plain text: a heading, then paragraphs
var spills := [] ## lines that left the margins: must stay empty
var dry := false ## measure only, for the test
var marks := [] ## for the test: where every line of text stands, [text, rect]
var small := [] ## for the test: type under LEAST
var least := 99.0
var ruled := [] ## for the test: printed lines, [from, to]
var loose := false ## what follows may leave the margins (tabs, stamps)
var wide_view := 1.0
var px := PX ## the size of what is up
var as_book := false
var book: Node3D
var vps := [] ## two pictures: while a leaf turns, the old pages are still on one of them
var pads := []
var cur := 0
var halves := [] ## the left and the right side of the open book
var leaf: MeshInstance3D
var leaf_t := 1.0 ## 0 it lifts, 1 it lies
var leaf_d := 1
const TURN := 0.46 ## seconds

func build(cam: Camera3D) -> void:
	vp = SubViewport.new(); vp.size = PX; vp.disable_3d = true; vp.transparent_bg = true; vp.msaa_2d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(vp)
	pad = Control.new(); pad.size = PX; pad.draw.connect(_paint); vp.add_child(pad); vps = [vp]; pads = [pad]
	var s: Node3D = load("res://assets/models/clipboard.glb").instantiate(); Mats.dress(s); board = Node3D.new(); card = Node3D.new(); add_child(board); add_child(card)
	mat.albedo_texture = vp.get_texture(); mat.roughness = 0.9; mat.emission_enabled = true; mat.emission_texture = vp.get_texture(); mat.emission_energy_multiplier = 0.10; mat.albedo_color = Color(0.92, 0.89, 0.84); mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS; mat.normal_scale = 0.8; mat.use_z_clip_scale = true; mat.z_clip_scale = FRONT # from the start: a material that changes a switch after it hangs somewhere costs one more shader
	Mats.swap(s, "m_sheet", mat); Mats.swap(s, "m_card", mat)
	for c: Node3D in s.get_children():
		var n := String(c.name); var into := card if n.begins_with("card") else board; c.owner = null; s.remove_child(c); into.add_child(c); var y := 0.0024 if n == "sheet" else 0.0; c.position = Vector3(0, -0.012, y) if n == "sheet" else Vector3(0, 0, 0.0004 if n == "card_face" else 0.0)
		if n == "clipboard":
			clip.append(c) # the sheet hangs under the board in the model: it must stay when the board goes
			for q: Node3D in c.get_children(): q.owner = null; c.remove_child(q); board.add_child(q); page_mesh = q if String(q.name) == "sheet" else page_mesh
	s.free()
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = PAGE
		for i in mi.mesh.get_surface_count():
			var m := mi.get_active_material(i)
			if m is BaseMaterial3D: var o: BaseMaterial3D = m if m == mat else m.duplicate(); o.use_z_clip_scale = true; o.z_clip_scale = FRONT; mi.set_surface_override_material(i, o)
	light = SpotLight3D.new(); light.spot_range = 1.2; light.spot_angle = 40; light.light_energy = 0.0; light.light_color = Color(1.0, 0.92, 0.80); light.light_volumetric_fog_energy = 0.0; light.position = Vector3(0.10, 0.12, 0.42); light.rotation = Vector3(-0.27, 0.24, 0); add_child(light)
	_bind(); cam.add_child(self); visible = false; position = rest

func open(page: Callable, card_ := false, book_ := false) -> void:
	if as_book != book_ or not shown: _use(0); leaf_t = 1.0
	as_book = book_; px = BOOK if book_ else PX; book.visible = book_; if book_: _lay()
	draw_page = page; as_card = card_; board.visible = not card_ and not book_; card.visible = card_; age = 0.0; dirty = true; over = -1; grabbed = -1; words = []
	if not shown: k = 0.0
	shown = true; visible = true

func close() -> void: shown = false; more = 0.0; over = -1; grabbed = -1; words = []

func turn() -> void: dirty = true

func update(dt: float, aim: Vector2, cam: Camera3D) -> void:
	k = move_toward(k, 1.0 if shown else 0.0, dt * 3.6); var e := 1.0 - pow(1.0 - k, 3.0); visible = k > 0.0
	if not visible:
		if vps.size() > 1 and (vps[1] as SubViewport).size.x > 2: _use(0); vps[1].size = Vector2i(2, 2) # a second picture costs memory only while the book is open
		return
	# as many pixels as it will cover on the screen, and a few more
	var glass := cam.get_viewport().get_visible_rect().size; var want := clampf(ceilf(glass.y / 930.0 * 4.0) / 4.0, 1.0, 3.0); if as_book: want = minf(want, 2.0)
	if want != q or vp.size.x != roundi(px.x * want): q = want; vp.size = Vector2i(px * q); pad.scale = Vector2(q, q); pad.size = px; dirty = true
	age += dt; tilt = tilt.lerp((aim - Vector2(0.5, 0.5)), 1.0 - exp(-dt * 6.0))
	var size := (cam.fov / 70.0); position = Vector3(rest.x, rest.y + (0.0 if as_card or as_book else 0.012) - 0.34 * (1.0 - e), rest.z * _further(glass)) * Vector3(1, 1, 1.0 / maxf(0.2, tan(deg_to_rad(cam.fov * 0.5)) / tan(deg_to_rad(23.5)))); rotation = Vector3(-0.5 * (1.0 - e) + tilt.y * -0.10, tilt.x * -0.14, 0.012 - 0.06 * (1.0 - e)) if not as_book else Vector3(-0.5 * (1.0 - e) + tilt.y * -0.05, tilt.x * -0.06, 0.004 - 0.05 * (1.0 - e)); light.light_energy = (0.30 + more) * e * size
	if as_book and leaf_t < 1.0: leaf_t = minf(1.0, leaf_t + dt / TURN); _bend(leaf_t); if leaf_t >= 1.0: _lay()
	var was := over; point(aim, cam)
	if grabbed >= 0 and grabbed < hot.size(): hot[grabbed].f.call(clampf((at.x - hot[grabbed].rect.position.x - 8.0) / (hot[grabbed].rect.size.x - 16.0), 0, 1)); dirty = true
	if was != over: dirty = true; if over >= 0: on_tick.call()
	if dirty or age < 7.0 and as_card: pad.queue_redraw(); waiting = true; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; dirty = false

## What lies under the pointer right now. Also asked again at the press itself, so that a quick hand is not taken for where it was a picture ago.
func point(aim: Vector2, cam: Camera3D) -> void:
	over = -1; at = _where(aim, cam)
	if shown and k > 0.6:
		for i in hot.size(): if (hot[i].rect as Rect2).has_point(at): over = i

func _where(aim: Vector2, cam: Camera3D) -> Vector2:
	var sz := cam.get_viewport().get_visible_rect().size; var o := cam.project_ray_origin(aim * sz); var d := cam.project_ray_normal(aim * sz); var face := card if as_card else book if as_book else board; var inv := face.global_transform.affine_inverse(); o = inv * o; d = inv.basis * d
	if absf(d.z) < 0.0001: return Vector2(-1, -1)
	if as_book: # the pages are not flat: look where the line meets them, a little better each time
		var c_ := o + d * (-o.z / d.z); for i in 4: c_ = o + d * ((_rise(c_.x / MM + BOOK.x / 2.0) - o.z) / d.z)
		return Vector2(c_.x / MM + BOOK.x / 2.0, BOOK.y / 2.0 - c_.y / MM)
	var p := o + d * (-o.z / d.z); var w := 0.212 if as_card else 0.210; var h := 0.300 if as_card else 0.297; var c := 0.0 if as_card else -0.012
	return Vector2((p.x / w + 0.5) * PX.x, (0.5 - (p.y - c) / h) * PX.y)

## Where a place on the page is on the glass: the way back from _where.
func on_glass(p: Vector2, cam: Camera3D) -> Vector2:
	var face := card if as_card else board; var v := Vector3((p.x / PX.x - 0.5) * (0.212 if as_card else 0.210), (0.5 - p.y / PX.y) * (0.300 if as_card else 0.297) - (0.0 if as_card else 0.012), 0.0)
	if as_book: face = book; v = Vector3((p.x - BOOK.x / 2.0) * MM, (BOOK.y / 2.0 - p.y) * MM, _rise(p.x))
	return cam.unproject_position(face.global_transform * v)
## How much of the picture's width it takes, for whatever has to stand beside it.
func across(glass: Vector2) -> float: return glass.y * 0.962 * px.x / 1018.0 / (_further(glass) if as_book else 1.0)
## The pointer is beside the paper.
func beside() -> bool: return at.x < 0 or at.x > px.x
## An open book is wide: on a narrow picture it is held a little further away.
func _further(glass: Vector2) -> float: return maxf(1.0, BOOK.x / 1018.0 * 0.962 * glass.y / maxf(1.0, glass.x * 0.985)) if as_book else 1.0

func press() -> bool:
	if over < 0 or over >= hot.size(): return false
	if hot[over].kind == "slide": grabbed = over; return true
	hot[over].f.call(); dirty = true
	return true

func release() -> void: grabbed = -1

# ------------------------------------------------------------------ a page is made of these
var waiting := false ## the page has been asked to draw itself and has not yet
func _paint() -> void:
	hot = []; waiting = false
	if draw_page.is_valid(): draw_page.call(self)

## Chooses what the words stand on. Comes first on every page.
func ground(name: String) -> void:
	if as_book: words = []; loose = false; marks = []; small = []; ruled = []; side(0); stock = name; if not dry: pad.draw_texture_rect(_bookpaper(), Rect2(Vector2.ZERO, BOOK), false)
	if as_book: return
	words = []; loose = false; marks = []; small = []; var s: Array = SAFE[name]; safe = Rect2(s[0], s[1], s[2], s[3]); ruled = []
	for c in clip: c.visible = name in CLIPPED
	if dry: stock = name; return
	if stock != name or sheet == null: stock = name; sheet = load("res://assets/doc/%s.webp" % name); mat.normal_enabled = ResourceLoader.exists("res://assets/doc/%s_n.webp" % name); mat.normal_texture = load("res://assets/doc/%s_n.webp" % name) if mat.normal_enabled else null; mat.metallic = 0.55 if name == "brass" else 0.0; mat.roughness = 0.42 if name in ["brass", "sign"] else (0.5 if name in ["photo", "leaflet", "greeting"] else 0.9)
	pad.draw_texture_rect(sheet, Rect2(Vector2.ZERO, PX), false)

static func face(f: String) -> Font:
	if not faces.has(f): faces[f] = load("res://assets/fonts/" + FONTS[f])
	return faces[f]
static func width(f: String, size: float, s: String) -> float: return face(f).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x * size / 100.0
## y is the baseline. align: 0 left, 1 centred and 2 right within `width_`.
func text(f: String, size: float, pos: Vector2, s: String, col := INK, align := 0, width_ := 0.0, rot := 0.0) -> void:
	if s.strip_edges() == "": return
	var w := width(f, size, s); if align: pos.x += (width_ - w) * (0.5 if align == 1 else 1.0)
	if not loose and rot == 0.0 and not safe.grow(1.5).encloses(Rect2(pos.x, pos.y - size * 0.72, w, size * 0.90)): spills.append("%s: \"%s\" at %.0f %.0f, %.0f wide" % [stock, s, pos.x, pos.y, w])
	if dry: _mark(size, pos, w, s); return
	pad.draw_set_transform(pos, rot, Vector2.ONE / q); pad.draw_string(face(f), Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(1, roundi(size * q)), col); pad.draw_set_transform(Vector2.ZERO)
func _mark(size: float, pos: Vector2, w: float, s: String, by_hand := false) -> void:
	marks.append([s, Rect2(pos.x, pos.y - size * 0.60, w, size * 0.62), by_hand])
	least = minf(least, size)
	if size < LEAST - 0.05: small.append("%.1f: %s" % [size, s])
## Letters with air between them, for plates and headings.
func spaced(f: String, size: float, pos: Vector2, s: String, gap: float, col := INK, align := 0, width_ := 0.0) -> void:
	var w := -gap; for c in s: w += width(f, size, c) + gap
	if align: pos.x += (width_ - w) * (0.5 if align == 1 else 1.0)
	for c in s: text(f, size, pos, c, col); pos.x += width(f, size, c) + gap
## Handwriting: word by word, never quite on the line. The same words always come out the same.
func hand(f: String, size: float, pos: Vector2, s: String, col := BLUE, align := 0, width_ := 0.0, wobble := 1.0) -> void:
	var w := width(f, size, s); if align: pos.x += (width_ - w) * (0.5 if align == 1 else 1.0)
	if not loose and not safe.grow(1.5).encloses(Rect2(pos.x, pos.y - size * 0.55, w, size * 0.70)): spills.append("%s: \"%s\" at %.0f %.0f, %.0f wide" % [stock, s, pos.x, pos.y, w])
	if dry: _mark(size, pos, w, s, true); return
	var r := RandomNumberGenerator.new(); r.seed = hash(s) + int(pos.y); var gap := width(f, size, " ")
	for word in s.split(" "):
		pad.draw_set_transform(pos + Vector2(0, r.randf_range(-0.022, 0.022) * size * wobble), r.randf_range(-0.012, 0.012) * wobble, Vector2.ONE / q); pad.draw_string(face(f), Vector2.ZERO, word, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(1, roundi(size * q)), Color(col, col.a * r.randf_range(0.88, 1.0))); pos.x += width(f, size, word) + gap
	pad.draw_set_transform(Vector2.ZERO)
## The lines a text makes at this width.
static func rows(f: String, size: float, s: String, w: float, first := 0.0) -> PackedStringArray:
	var out := PackedStringArray()
	for chunk in s.split("\n"):
		var row := ""; var wide := w - (first if out.is_empty() else 0.0)
		for word in chunk.split(" ", false):
			var t := row + " " + word if row else word
			if width(f, size, t) > wide and row: out.append(row); wide = w; t = word
			row = t
		out.append(row)
	return out
## The largest size, up to `size`, at which these paragraphs fit w by h.
static func fit(f: String, size: float, list: Array, w: float, h: float, lead := 1.4, gap := 0.5) -> float:
	while size > LEAST:
		var y := 0.0; for s: String in list: y += rows(f, size, s, w).size() * size * lead + size * gap
		var wide := 0.0; for s: String in list: for r in rows(f, size, s, w): wide = maxf(wide, width(f, size, r))
		if y - size * gap <= h and wide <= w + 0.5: break
		size -= 0.5
	return size
## A paragraph. Returns the baseline that comes after it. just: straight on both sides. first: how far the first line is set in. seen: letters shown so far.
func para(f: String, size: float, pos: Vector2, s: String, w: float, lead := 1.4, col := INK, just := false, first := 0.0, seen := -1) -> float:
	var left := seen if seen >= 0 else 1 << 30; var r := rows(f, size, s, w, first)
	for i in r.size():
		var x := pos.x + (first if i == 0 else 0.0); var row := r[i].substr(0, maxi(0, left)); left -= r[i].length(); var wide := w - (first if i == 0 else 0.0)
		if f.begins_with("h_"): hand(f, size, Vector2(x, pos.y), row, col)
		elif just and i < r.size() - 1 and width(f, size, r[i]) > wide * 0.72:
			var bits := r[i].split(" "); var gap := wide; for b in bits: gap -= width(f, size, b)
			for b in bits: text(f, size, Vector2(x, pos.y), b, col); x += width(f, size, b) + gap / maxf(1.0, bits.size() - 1)
		else: text(f, size, Vector2(x, pos.y), row, col)
		pos.y += size * lead
	return pos.y
func line(a: Vector2, b: Vector2, w := 2.0, col := INK) -> void:
	if dry: ruled.append([a, b])
	else: pad.draw_line(a, b, col, w, true)
func box(r: Rect2, col := INK, w := 1.6) -> void:
	if dry: var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]; for i in 4: ruled.append([c[i], c[(i + 1) % 4]])
	else: pad.draw_rect(r, col, false, w)
func fill(r: Rect2, col := INK) -> void:
	if not dry: pad.draw_rect(r, col); return
	if col.a > 0.9: for m: Array in marks: if r.intersects((m[1] as Rect2).grow(-1.5)): spills.append("%s: \"%s\" is covered by something laid over it" % [stock, m[0]])
func curve(pts: PackedVector2Array, col := PENCIL, w := 3.0) -> void: if not dry and pts.size() > 1: pad.draw_polyline(pts, col, w, true)
func disc(c: Vector2, r: float, col := INK) -> void: if not dry: pad.draw_circle(c, r, col, true, -1.0, true)
## One line of a pen: it starts light, drifts and ends where it likes.
func pen(a: Vector2, b: Vector2, w := 2.4, col := PENCIL, drift := 1.6) -> void:
	var pts := PackedVector2Array(); var n := maxi(3, int(a.distance_to(b) / 22.0)); var o := (b - a).orthogonal().normalized(); for i in n + 1: var t := float(i) / n; pts.append(a.lerp(b, t) + o * sin(t * 5.0 + a.x * 0.7 + a.y) * drift)
	curve(pts, col, w)
## A ring round something, as if with a pencil.
func ring(r: Rect2, col := PENCIL, w := 2.6) -> void:
	var c := r.get_center(); var pts := PackedVector2Array(); var rx := r.size.x / 2 + 11; var ry := r.size.y / 2 + 7
	for i in 57: var a := -2.4 + i / 56.0 * (TAU + 0.5); var o := 1.0 + 0.03 * sin(a * 3.0 + r.position.y) + i * 0.001; pts.append(c + Vector2(cos(a) * rx, sin(a) * ry) * o)
	curve(pts, col, w)
func tick(r: Rect2, col := BLUE) -> void: curve(PackedVector2Array([r.position + Vector2(2, r.size.y * 0.50), r.position + Vector2(r.size.x * 0.22, r.size.y * 0.72), r.position + Vector2(r.size.x * 0.40, r.size.y - 2), r.position + Vector2(r.size.x * 0.70, r.size.y * 0.38), r.position + Vector2(r.size.x + 6, -8)]), col, 3.6)
## A strip of paper with typed words, stuck on by whoever keeps the files. For what can be seen but is not written there. `base` is its lower edge.
func strip(s: String, base: float, x := 110.0, w := 500.0) -> float:
	var size := LEAST; var r := rows("pica", size, s, w - 36.0); var h := r.size() * size * 1.3 + 20.0; var was := loose; loose = false; fill(Rect2(x + 2, base - h + 3, w, h), Color(0, 0, 0, 0.28)); fill(Rect2(x, base - h, w, h), Color(0.87, 0.85, 0.79)); fill(Rect2(x, base - h, w, 1.2), Color(1, 1, 1, 0.5)); para("pica", size, Vector2(x + 18, base - h + 10 + size * 0.92), s, w - 36.0, 1.3, Color(0.17, 0.16, 0.18)); loose = was; return base - h
## A tab of card sticking out below: always the same, whatever the sheet is, so that it is never taken for part of the text. x is its middle.
func tab(x: float, s: String, go: Callable) -> void:
	var w := width("helvb", LEAST, s) + 32.0; var r := Rect2(x - w / 2.0, 973, w, 38); var on := over == hot.size(); var was := loose; loose = true
	if not dry: var b := StyleBoxFlat.new(); b.bg_color = Color(0.93, 0.80, 0.47) if on else Color(0.80, 0.68, 0.40); b.set_corner_radius_all(5); b.shadow_color = Color(0, 0, 0, 0.35); b.shadow_size = 4; b.shadow_offset = Vector2(1, 2); pad.draw_style_box(b, r)
	text("helvb", LEAST, Vector2(r.position.x + 16, r.position.y + 26.5), s, Color(0.16, 0.12, 0.07)); hot.append({rect = r.grow(6), f = go, kind = "press"}); loose = was
## Words you can press.
func link(f: String, size: float, pos: Vector2, s: String, go: Callable, col := INK, right := false) -> Rect2:
	var w := width(f, size, s); if right: pos.x -= w
	var r := Rect2(pos - Vector2(0, size * 0.80), Vector2(w, size * 1.04)); text(f, size, pos, s, col); hit(r, go); return r
func hit(r: Rect2, go: Callable, kind := "press", mark := true) -> void:
	hot.append({rect = r.grow(8), f = go, kind = kind})
	if mark and over == hot.size() - 1: ring(r, Color(RED, 0.9))
## A rubber stamp: heavier at the edges, thin where the pad was dry.
func stamp(pos: Vector2, s: String, size: float, rot: float, col := RED) -> void:
	if dry: return
	var w := width("helvcb", size, s); pad.draw_set_transform(pos, rot); pad.draw_rect(Rect2(-16, -size * 0.98, w + 32, size * 1.28), Color(col, col.a * 0.78), false, 5.0)
	pad.draw_set_transform(pos, rot, Vector2.ONE / q); pad.draw_string(face("helvcb"), Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size * q), Color(col, col.a * 0.80)); pad.draw_set_transform(pos, rot); var r := RandomNumberGenerator.new(); r.seed = hash(s); var tone := Color(0.80, 0.74, 0.57)
	for i in 90: var c := Vector2(r.randf_range(-18, w + 18), r.randf_range(-size, size * 0.3)); pad.draw_circle(c, r.randf_range(0.5, 2.1) * (1.6 if r.randf() < 0.12 else 1.0), Color(tone, 0.55 * col.a), true, -1.0, true)
	pad.draw_set_transform(Vector2.ZERO)
func shape(dots: Array, c: Vector2, step: float, col := INK, w := 5.0) -> void:
	var p := func(n: int) -> Vector2: return c + Vector2(((n - 1) % 3 - 1) * step, (floorf((n - 1) / 3.0) - 1) * step)
	for i in range(1, 10): disc(p.call(i), 7, col)
	for i in dots.size() - 1: pen(p.call(dots[i]), p.call(dots[i + 1]), w, Color(col, col.a * 0.85), 1.8)

# ------------------------------------------------------------------ the open book
## Which page is written on: 0 left, 1 right. Only the margins change.
func side(i: int) -> void: var s: Array = SAFE["book_r" if i else "book_l"]; safe = Rect2(s[0], s[1], s[2], s[3])
func _bookpaper() -> Texture2D:
	if booked == null: booked = load("res://assets/doc/notebook.webp")
	return booked
var booked: Texture2D
## How high the paper stands at x: down in the fold, up beside it, falling off to the edge.
static func _rise(x: float) -> float: var d := absf(x - FOLD); return 0.0062 * (1.0 - exp(-d / 46.0)) * (1.0 - 0.62 * smoothstep(60.0, 640.0, d))
func _bind() -> void:
	book = Node3D.new(); book.visible = false; add_child(book); book.position.z = -0.004
	for i in 2:
		var mi := MeshInstance3D.new(); var x0 := 0.0 if i == 0 else FOLD; var x1 := FOLD if i == 0 else float(BOOK.x); mi.mesh = _sheet_of(func(k: float) -> Array: var x := lerpf(x0, x1, k); return [Vector2((x - BOOK.x / 2.0) * MM, _rise(x)), x / BOOK.x], 28); mi.material_override = _copy(); book.add_child(mi); halves.append(mi)
	leaf = MeshInstance3D.new(); leaf.visible = false; book.add_child(leaf); leaf.set_meta("m", [_copy(), _copy()])
	# the cover under it, and the pages that are not open
	for q: Array in [[Vector3(LEAF * 2 + 26, 1018 + 20, 0.0030), -0.0052, Color(0.050, 0.062, 0.055), 0.0], [Vector3(LEAF * 2 + 4, 1016, 0.0034), -0.0022, Color(0.60, 0.55, 0.43), 0.0]]:
		var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(q[0].x * MM, q[0].y * MM, q[0].z); mi.mesh = b; mi.position = Vector3((FOLD - BOOK.x / 2.0) * MM, 0, q[1]); var m := StandardMaterial3D.new(); m.albedo_color = q[2]; m.roughness = 0.72; m.use_z_clip_scale = true; m.z_clip_scale = FRONT; mi.material_override = m; book.add_child(mi)
	for mi: MeshInstance3D in book.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers = PAGE
func _copy() -> StandardMaterial3D: var m: StandardMaterial3D = mat.duplicate(); m.use_z_clip_scale = true; m.z_clip_scale = FRONT; m.normal_enabled = false; return m
## A strip of paper from the fold outwards. at_ gives for 0..1 the place [across, up] and the place in the picture; back: seen from below.
static func _sheet_of(at_: Callable, n: int, back := false) -> ArrayMesh:
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var uv := PackedVector2Array(); var idx := PackedInt32Array(); var tg := PackedFloat32Array(); var h := BOOK.y * MM / 2.0; var pts := []; for i in n + 1: pts.append(at_.call(float(i) / n))
	for i in n + 1:
		var a: Vector2 = pts[maxi(0, i - 1)][0]; var b: Vector2 = pts[mini(n, i + 1)][0]; var t := (b - a).normalized(); var up := Vector3(-t.y, 0, t.x) * (-1.0 if back else 1.0)
		for j in 2: v.append(Vector3(pts[i][0].x, h if j == 0 else -h, pts[i][0].y)); nn.append(up); uv.append(Vector2(pts[i][1], float(j))); tg.append_array([t.x, 0.0, t.y, 1.0])
		if i < n: var k := i * 2; idx.append_array([k, k + 2, k + 1, k + 1, k + 2, k + 3] if not back else [k, k + 1, k + 2, k + 1, k + 3, k + 2])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_TANGENT] = tg; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
func _show(m: StandardMaterial3D, i: int) -> void: var t: Texture2D = (vps[i] as SubViewport).get_texture(); m.albedo_texture = t; m.emission_texture = t
func _lay() -> void: leaf.visible = false; for h: MeshInstance3D in halves: _show(h.material_override, cur)
func _use(i: int) -> void:
	while vps.size() <= i: var v := SubViewport.new(); v.size = Vector2i(2, 2); v.disable_3d = true; v.transparent_bg = true; v.msaa_2d = Viewport.MSAA_2X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); var c := Control.new(); c.draw.connect(func(): if c == pad: _paint()); v.add_child(c); vps.append(v); pads.append(c)
	cur = i; vp = vps[i]; pad = pads[i]
## The next pages (1) or the ones before (-1): they are drawn on the other picture, and the leaf between them goes over.
func turn_leaf(d: int) -> void:
	dirty = true; if not as_book or dry or waiting: return # a page that is not there yet cannot turn
	var old := cur; _use(1 - cur); vp.size = Vector2i(px * q); pad.size = px; pad.scale = Vector2(q, q); leaf_t = 0.0; leaf_d = d; over = -1; grabbed = -1; hot = []
	_show(halves[0].material_override, old if d > 0 else cur); _show(halves[1].material_override, cur if d > 0 else old)
	var m: Array = leaf.get_meta("m"); _show(m[0], old if d > 0 else cur); _show(m[1], cur if d > 0 else old); _bend(0.0); leaf.visible = true
## The leaf at this moment. Its outer edge goes first, the fold follows.
func _bend(t: float) -> void:
	if leaf_d < 0: t = 1.0 - t
	var n := 18; var at_ := Vector2.ZERO; var pts := [Vector2((FOLD - BOOK.x / 2.0) * MM, 0.0008)]; at_ = pts[0]
	for i in n: var s := (i + 0.5) / n; var lead := (1.0 - s) if leaf_d > 0 else s; var a := PI * smoothstep(0.0, 1.0, clampf(t * 1.42 - 0.42 * lead, 0.0, 1.0)); at_ += Vector2(cos(a), sin(a)) * LEAF * MM / n; pts.append(at_)
	var lift := func(k: float) -> Vector2: var i := roundi(k * n); var p: Vector2 = pts[i]; return Vector2(p.x, p.y + _rise(FOLD + k * LEAF) + 0.0006)
	var front := _sheet_of(func(k: float) -> Array: return [lift.call(k), (FOLD + k * LEAF) / BOOK.x], n); var back := _sheet_of(func(k: float) -> Array: return [lift.call(k), (FOLD - k * LEAF) / BOOK.x], n, true)
	front.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, back.surface_get_arrays(0)); leaf.mesh = front; var m: Array = leaf.get_meta("m"); for i in 2: leaf.set_surface_override_material(i, m[i])
