class_name Notebook
extends RefCounted
## Your journal: a ruled notebook of 1987, held open in front of you. What stands in it comes from the rules (core/journal.gd: SECTIONS and pages()); this lays it out, turns it over and lets you write in the back of it.
## A page has 26 lines. Everything stands on a line. Covered words are covered here too: the rules hand over only how long they are.

const TOP := 104.0 ## the first ruled line of the stock
const PITCH := 33.0
const ROWS := 26
const X := [104.0, 744.0] ## where writing begins on the left and on the right page; the red line is 12 before it
const W := [496.0, 488.0]
const PARTS := ["Objects", "Observations", "Telephone", "Codes", "Violet writing", "Equipment", "Unresolved", "Incident reports", "Personal notes"]
const PAINT := [Color(0.80, 0.70, 0.44), Color(0.56, 0.66, 0.60), Color(0.77, 0.56, 0.47), Color(0.60, 0.66, 0.74)] ## the card of the tabs
const INK := Color(0.09, 0.12, 0.33)
const WET := Color(0.03, 0.04, 0.24)
const LEAD := Color(0.22, 0.23, 0.29, 0.92) ## the pencil
const CRAYON := Color(0.68, 0.13, 0.10)
const HAND := "h_quick"
const SIZE := 33.0
const STATES := ["", "seen", "looked into", "partly known", ""]
const MOST := 4000 ## characters of your own
var main: Node
var part := -1 ## -1: the inside of the cover
var spread := 0
var data := {} ## part -> what the rules say, as it was when the book was opened
var laid := {} ## part -> pages, each a list of what to draw
var opened := false
var writing := false
var caret := 0
var blink := 0.0
var dirty := false ## something was written that is not in the file yet

func parts() -> Array: var J: Variant = GameRules._Journal; var c: Dictionary = (J as GDScript).get_script_constant_map(); return c.get("SECTIONS", PARTS)
func _g() -> GameRules: return main.g
func own() -> String: return String(_g().save.get("own_notes", ""))
func notes_part() -> int: return parts().size() - 1

# ------------------------------------------------------------------ open and shut
func open() -> void:
	data = {}; laid = {}; writing = false; var first := -1
	for i in parts().size():
		data[i] = _ask(i); if first < 0 and data[i].any(func(e): return e.get("fresh", false)): first = i
	var g := _g(); var n: int = g.save.get("seen", {}).size(); if int(g.save.get("read_upto", 0)) != n: g.save.read_upto = n; dirty = true
	if not g.save.get("book", false): g.save.book = true; part = -1; spread = 0 # the first time it is opened at the front
	elif first >= 0: part = first; spread = 0; for e: Dictionary in data[first]: if e.get("fresh", false): spread = _page_of(first, e.id) / 2; break
	part = clampi(part, -1, parts().size() - 1); spread = clampi(spread, 0, _spreads(part) - 1); opened = true
func shut() -> void:
	if not opened: return
	opened = false; stop_writing(); if dirty: dirty = false; main.keep()
func forget() -> void: part = -1; spread = 0; laid = {}; caret = 0; writing = false; dirty = false
## What the rules know about this part. A version of them that has no pages yet still has its list of single lines.
func _ask(i: int) -> Array:
	var J: GDScript = GameRules._Journal
	if J.get_script_method_list().any(func(m): return m.name == "pages"): return J.call("pages", _g(), parts()[i])
	var out := []; var seen: Dictionary = _g().save.get("seen", {}); var old := int(_g().save.get("read_upto", 0)); var group: String = {0: "", 1: "The room", 2: "Voices", 3: "Numbers", 4: "Writing", 5: "The desk"}.get(i, "")
	var n := 0; for id: String in seen: n += 1; if group and J.ENTRIES.has(id) and J.ENTRIES[id].group == group: out.append({id = id, title = "", state = 1, fresh = n > old, lines = [{t = J.ENTRIES[id].text, k = "ink"}], sketch = "", now = "", links = []})
	return out

# ------------------------------------------------------------------ laying it out
func _spreads(i: int) -> int:
	if i < 0: return 1
	if i == notes_part(): return maxi(1, ceili(_note_pages() / 2.0))
	return maxi(1, ceili(_pages(i).size() / 2.0))
func _pages(i: int) -> Array:
	if not laid.has(i): laid[i] = _lay(data.get(i, []), i)
	return laid[i]
func _page_of(i: int, id: String) -> int:
	var all := _pages(i); for n in all.size(): if all[n].any(func(o): return o.op == "head" and o.e.id == id or o.op == "line" and o.id == id): return n
	return 0
## Words into lines, where each line may have a width of its own (a drawing stands beside the first ones).
static func broken(f: String, size: float, s: String, wide: Callable) -> PackedStringArray:
	var out := PackedStringArray(); var row := ""
	for word in s.split(" ", false):
		var t := row + " " + word if row else word
		if row and Paper.width(f, size, t) > float(wide.call(out.size())): out.append(row); t = word
		row = t
	if row: out.append(row)
	return out
const FACE := {ink = [HAND, SIZE], gone = [HAND, SIZE], todo = [HAND, SIZE], typed = ["typed", 22.0], code = ["h_neat", 31.0], now = [HAND, 31.0]}
func _lay(list: Array, here := -1) -> Array:
	var pages := [[]]; var row := 1; var big: bool = list.size() > 4 and list.any(func(e): return e.get("sketch", "") != ""); var drawn := []
	if big: # what is in here, and where: worth it only where there is much
		for i in list.size():
			if row >= ROWS: pages.append([]); row = 1
			pages[-1].append({op = "index", row = row, e = list[i]}); row += 1
		pages.append([]); row = 0
	for e: Dictionary in list:
		var pic: bool = Sketch.has(String(e.get("sketch", ""))); var title: String = e.get("title", ""); var beside := 5 if pic else 0; var room := func(i: int) -> float: return W[1] - (168.0 if i < beside else 0.0) - 26.0
		var rows := [] # {k, t, first}
		for l: Dictionary in e.get("lines", []):
			var k: String = l.get("k", "ink")
			if k == "hidden":
				var left := maxi(3, int(l.get("t", "8"))); var first := true
				while left > 0: var n := mini(left, int(room.call(rows.size()) / 12.5)); rows.append({k = k, t = str(n), first = first}); left -= n; first = false
				continue
			var f: Array = FACE.get(k, FACE.ink); var base := rows.size(); var r := broken(f[0], f[1], String(l.t), func(i: int) -> float: return room.call(base + i)); for i in r.size(): rows.append({k = k, t = r[i], first = i == 0, last = i == r.size() - 1})
		while rows.size() < beside: rows.append({k = "", t = "", first = false})
		if e.get("now", ""): var f: Array = FACE.now; var r := broken(f[0], f[1], e.now, func(_i: int) -> float: return W[1] - 26.0); for i in r.size(): rows.append({k = "now", t = r[i], first = i == 0})
		var seen := (e.get("links", []) as Array).map(func(s): return find(String(s))).filter(func(q): return q.size() > 0 and (q[0] != here or q[1] != e.id)); if seen.size(): rows.append({k = "links", t = "", first = true, to = seen})
		var need := rows.size() + (2 if title else 0); if row + need > ROWS and row > 2: pages.append([]); row = 0
		if title: pages[-1].append({op = "head", row = row + 1, e = e, more = false})
		if pic: pages[-1].append({op = "sketch", row = row + (2 if title else 0), name = e.sketch})
		row += 2 if title else 0
		for i in rows.size():
			if row >= ROWS: pages.append([]); row = 0; if title: pages[-1].append({op = "head", row = 1, e = e, more = true}); row = 2
			var q: Dictionary = rows[i]; q.op = "line"; q.row = row; q.id = e.id; q.fresh = e.get("fresh", false); q.lone = title == ""; pages[-1].append(q); row += 1
		row += 1 if title and row > 0 else 0
	return pages
## Where something is written: [part, id, title], or nothing when it is not in the book.
func find(name: String) -> Array:
	var low := name.to_lower()
	for i: int in data: for e: Dictionary in data[i]: if String(e.id).to_lower() == low or String(e.get("title", "")).to_lower() == low: return [i, e.id, e.title if e.title else parts()[i]]
	for i in parts().size(): if String(parts()[i]).to_lower() == low and data.get(i, []).size(): return [i, "", parts()[i]]
	return []

# ------------------------------------------------------------------ turning over
func turn(d: int) -> void:
	var to := part; var sp := spread + d
	if sp < 0 or sp >= _spreads(part):
		to += d; if to < -1 or to >= parts().size(): return
		sp = 0 if d > 0 else _spreads(to) - 1
	_go(to, sp, d)
func to_part(i: int, id := "") -> void:
	if i < -1 or i >= parts().size(): return
	var sp := _page_of(i, id) / 2 if id else 0
	if i == part and sp == spread: return
	_go(i, sp, 1 if i > part or i == part and sp > spread else -1)
func _go(i: int, sp: int, d: int) -> void: stop_writing(); part = i; spread = sp; main.snd.one("paper", -9, randf_range(0.88, 0.98)); main.paper.turn_leaf(d)

# ------------------------------------------------------------------ drawing
func draw(p: Paper) -> void:
	p.ground("notebook"); var said := []
	if part < 0: _cover(p, said)
	elif part == notes_part(): _notes(p, said)
	else:
		var all := _pages(part); var none: bool = data.get(part, []).is_empty()
		for i in 2:
			p.side(i); var n := spread * 2 + i; if n == 0: _title(p, parts()[part])
			if none and i == 0: p.hand(HAND, 38, Vector2(X[0], _y(3)), "Nothing yet.", LEAD); said.append("Nothing yet.")
			if n < all.size(): for o: Dictionary in all[n]: _put(p, o, i, said)
			if not none and n < all.size(): _number(p, i, n + 1)
	_edge(p); _corners(p); said.push_front("Journal" if part < 0 else parts()[part]); p.words = said
func _number(p: Paper, i: int, n: int) -> void: p.text("times", 22, Vector2(X[i], 990), str(n), Color(0.30, 0.27, 0.22, 0.80), 2 if i else 0, W[i])
static func _y(row: float) -> float: return TOP + row * PITCH - 7.0
## A typed label, stuck on.
func _title(p: Paper, t: String) -> void:
	var w := Paper.width("typed", 30, t.to_upper()) + 40.0; var r := Rect2(X[0] - 6, 40, w, 48); p.fill(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.22)); p.fill(r, Color(0.90, 0.87, 0.78)); p.box(r.grow(-4), CRAYON, 1.6); p.text("typed", 30, Vector2(r.position.x + 20, 75), t.to_upper(), Color(0.15, 0.13, 0.14))
func _put(p: Paper, o: Dictionary, i: int, said: Array) -> void:
	var x: float = X[i]; var w: float = W[i]; var y := _y(o.row)
	match String(o.op):
		"index":
			var e: Dictionary = o.e; var t: String = e.title; var tw := Paper.width(HAND, SIZE, t); var st := int(e.get("state", 1)); var word: String = STATES[clampi(st, 0, 4)]; var sw := Paper.width(HAND, 27, word)
			if e.get("fresh", false): _new(p, i, y)
			p.hand(HAND, SIZE, Vector2(x, y), t, INK if st < 4 else Color(INK, 0.62)); if st >= 4: _strike(p, x, y, tw)
			var a := x + tw + 14.0; while a < x + w - sw - 16.0: p.disc(Vector2(a, y - 1), 1.1, Color(LEAD, 0.5)); a += 11.0
			if word: p.hand(HAND, 27, Vector2(x + w - sw - 2, y), word, LEAD)
			p.hit(Rect2(x, y - 21, w, 20), func(): to_part(part, e.id), "press", false); if p.over == p.hot.size() - 1: p.pen(Vector2(x, y + 6), Vector2(x + tw, y + 5), 2.4, CRAYON)
			said.append(t + (": all of it found" if st >= 4 else ": " + word if word else ""))
		"head":
			var e: Dictionary = o.e; var t: String = String(e.title) + (", more" if o.more else ""); var st := int(e.get("state", 1)); var word: String = "All of it found." if st >= 4 else STATES[clampi(st, 0, 4)]; if e.get("fresh", false) and not o.more: _new(p, i, y - 4)
			var big := minf(46.0, 46.0 * (w - 30.0 - (0.0 if o.more else Paper.width(HAND, 27, word))) / Paper.width(HAND, 46, t)); var tw := Paper.width(HAND, big, t); p.hand(HAND, big, Vector2(x, y), t, INK if st < 4 else Color(INK, 0.70))
			if st >= 4: _strike(p, x, y - 4, tw)
			else: p.pen(Vector2(x, y + 8), Vector2(x + tw + 6, y + 6), 2.2, Color(INK, 0.8))
			if word and not o.more: p.hand(HAND, 27, Vector2(x + tw + 22 if st >= 4 else x, y), word, CRAYON if st >= 4 else LEAD, 0 if st >= 4 else 2, w - 4)
			said.append(t + (". All of it found." if st >= 4 else ""))
		"sketch": Sketch.draw(p, o.name, Rect2(x + w - 158, TOP + o.row * PITCH - 22, 152, 158))
		"line": _line(p, o, i, x, y, w, said)
func _line(p: Paper, o: Dictionary, i: int, x: float, y: float, w: float, said: Array) -> void:
	var ink := WET if o.get("fresh", false) else INK; var t: String = o.t; x += 26.0
	if o.first and o.get("fresh", false) and o.lone: _new(p, i, y)
	match String(o.k):
		"": return
		"typed": # a strip cut from something and stuck in
			var tw := Paper.width("typed", 22, t); p.fill(Rect2(x - 8, y - 23, w - 14 if not o.get("last", true) else tw + 18, PITCH - (2 if o.get("last", true) else 0)), Color(0.90, 0.88, 0.80, 0.92)); p.text("typed", 22, Vector2(x, y - 1), t, Color(0.14, 0.13, 0.15))
		"hidden":
			var n := int(t) * 12.5; var pts := PackedVector2Array(); var a := 0.0; var rng := RandomNumberGenerator.new(); rng.seed = int(y) * 7 + int(n)
			for j in 4: p.pen(Vector2(x - rng.randf_range(0, 7), y - 17 + j * 5.4), Vector2(x + n + rng.randf_range(-4, 7), y - 17 + j * 5.4 + rng.randf_range(-1.5, 1.5)), 7.4, Color(0.075, 0.072, 0.09, 0.93), 1.2) # a broad felt pen, there and back
			while a < n - 8.0: pts.append(Vector2(x + a, y - 18 + rng.randf_range(-2, 2))); pts.append(Vector2(x + a + 9, y + 1 + rng.randf_range(-2, 1))); a += 17.0
			p.curve(pts, Color(0.03, 0.03, 0.045, 0.8), 3.4)
			said.append("(Blacked out.)"); return
		"todo":
			if o.first: p.hand("h_caps", 36, Vector2(x - 26, y + 1), "?", CRAYON)
			p.hand(HAND, SIZE, Vector2(x, y), t, LEAD)
		"code":
			p.hand("h_neat", 31, Vector2(x + 4, y), t, Color(0.10, 0.09, 0.11))
			var n := 0; while n < t.length() and t[n] in "0123456789.-": n += 1
			while n > 0 and t[n - 1] in ".-": n -= 1
			if o.first and n > 1: p.ring(Rect2(x + 6, y - 20, Paper.width("h_neat", 31, t.left(n)) - 8, 18), Color(CRAYON, 0.62), 1.8) # the figures are what one looks for
		"now":
			if o.first: p.curve(PackedVector2Array([Vector2(x - 26, y - 9), Vector2(x - 8, y - 9), Vector2(x - 14, y - 15), Vector2(x - 8, y - 9), Vector2(x - 14, y - 3)]), LEAD, 2.0)
			p.hand(HAND, 31, Vector2(x, y), t, Color(LEAD, 0.86))
		"links":
			var a := x - 26.0; p.hand(HAND, 29, Vector2(a, y), "See", LEAD); a += Paper.width(HAND, 29, "See") + 14.0; var names := []
			for q: Array in o.to:
				var tw := Paper.width(HAND, 31, q[2]); if a + tw > x + w - 26.0: break
				p.hand(HAND, 31, Vector2(a, y), q[2], INK); p.hit(Rect2(a, y - 21, tw, 22), func(): to_part(q[0], q[1]), "press", false); var on := p.over == p.hot.size() - 1; p.pen(Vector2(a, y + 6), Vector2(a + tw, y + 5), 2.4 if on else 1.4, CRAYON if on else Color(INK, 0.6)); a += tw + 22.0; names.append(q[2])
			said.append("See: " + ", ".join(names)); return
		_:
			if o.first and o.k in ["ink", "gone"]: p.pen(Vector2(x - 22, y - 9), Vector2(x - 9, y - 10), 2.2, ink)
			p.hand(HAND, SIZE, Vector2(x, y), t, ink if o.k == "ink" else Color(INK, 0.62)); if o.k == "gone": p.pen(Vector2(x - 4, y - 9), Vector2(x + Paper.width(HAND, SIZE, t) + 5, y - 12), 2.6, Color(INK, 0.9), 2.2)
	if o.first or said.is_empty(): said.append(("? " if o.k == "todo" else "Tonight: " if o.k == "now" and not t.to_lower().begins_with("tonight") else "") + t + ("  (crossed out)" if o.k == "gone" else ""))
	else: said[-1] += " " + t
## Something new: a mark in red pencil beside the line.
func _new(p: Paper, i: int, y: float) -> void: var c := Vector2(X[i] - 29.0, y - 10); for j in 3: var a := j * PI / 3.0 + 0.2; p.pen(c - Vector2(cos(a), sin(a)) * 9.5, c + Vector2(cos(a), sin(a)) * 9.5, 2.8, CRAYON, 0.5)
func _strike(p: Paper, x: float, y: float, w: float) -> void: p.pen(Vector2(x - 8, y - 6), Vector2(x + w + 10, y - 16), 3.4, Color(INK, 0.92), 2.6); p.pen(Vector2(x - 3, y - 14), Vector2(x + w + 6, y - 8), 2.6, Color(INK, 0.80), 2.0)

## The tabs at the edge, one for each part.
func _edge(p: Paper) -> void:
	var all := parts(); var step := 940.0 / all.size(); p.loose = true
	for i in all.size():
		var on := i == part; var r := Rect2(1282.0, 40.0 + i * step, 112.0 if on else 104.0, step - 14.0); var over := p.over == p.hot.size(); var c: Color = PAINT[i % 4]; if not on: c = c.darkened(0.10 if over else 0.26); if over and not on: r.size.x += 5.0
		if not p.dry:
			var b := StyleBoxFlat.new(); b.bg_color = c; b.corner_radius_top_right = 9; b.corner_radius_bottom_right = 9; b.shadow_color = Color(0, 0, 0, 0.35); b.shadow_size = 4; b.shadow_offset = Vector2(1, 2); p.pad.draw_style_box(b, r)
			for k in 7: p.pad.draw_rect(Rect2(1282.0 + k, r.position.y, 1, r.size.y), Color(0, 0, 0, (0.10 if on else 0.30) * (1.0 - k / 7.0)))
		var rows: PackedStringArray = String("Observed" if all[i] == "Observations" else all[i]).split(" "); var y := r.get_center().y + 7.5 - (rows.size() - 1) * 12.0
		for q in rows: p.text("helvcb", minf(23.0, 23.0 * 95.0 / Paper.width("helvcb", 23, q)), Vector2(1289.0, y), q, Color(0.15, 0.11, 0.08) if on else Color(0.15, 0.11, 0.08, 0.86)); y += 24.0
		if data.get(i, []).any(func(e): return e.get("fresh", false)): p.disc(Vector2(r.end.x - 11, r.position.y + 12), 5.4, CRAYON)
		p.hit(r.grow(-6), func(): to_part(i), "press", false)
	p.loose = false
func _corners(p: Paper) -> void:
	p.tab(330, "Shut the journal", func(): main.paper_back()); if part == notes_part() - 1: p.tab(960, "The drawer of reports", func(): main.forms.back_to_book = true; main.show_reports())
	var last := part == parts().size() - 1 and spread >= _spreads(part) - 1
	for d: int in [-1, 1]:
		if d < 0 and part < 0 or d > 0 and last: continue
		var c := Vector2(6.0 if d < 0 else 1282.0, 1014.0); var on := p.over == p.hot.size(); var k := 66.0 if on else 40.0; var a := c + Vector2(-d * k, 0); var b := c + Vector2(0, -k); var tip := c + Vector2(-d * k * 0.86, -k * 0.86)
		if not p.dry: p.pad.draw_colored_polygon(PackedVector2Array([c, a, b]), Color(0.36, 0.33, 0.27)); p.pad.draw_colored_polygon(PackedVector2Array([a + Vector2(-d * 5, 0), b + Vector2(0, -5), tip + Vector2(-d * 7, -7)]), Color(0, 0, 0, 0.16)); p.pad.draw_colored_polygon(PackedVector2Array([a, b, tip]), Color(0.86, 0.82, 0.70) if on else Color(0.78, 0.74, 0.62)); p.pad.draw_polyline(PackedVector2Array([a, tip, b]), Color(0.36, 0.31, 0.22, 0.7), 1.4, true)
		p.hit(Rect2(c + Vector2(-70 if d > 0 else 6, -72), Vector2(64, 64)), func(): turn(d), "press", false)

## The inside of the cover: whose book this is, and what is in it.
func _cover(p: Paper, said: Array) -> void:
	p.side(0); var g := _g(); var card := Rect2(96, 150, 480, 300); p.fill(Rect2(card.position + Vector2(5, 7), card.size), Color(0, 0, 0, 0.25)); p.fill(card, Color(0.86, 0.84, 0.76)); p.fill(Rect2(card.position, Vector2(480, 54)), Color(0.13, 0.22, 0.20)); p.spaced("helvcb", 30, Vector2(114, 188), "THE COMPANY", 3, Color(0.90, 0.87, 0.78)); p.text("helv", 21, Vector2(96, 186), "Door security", Color(0.90, 0.87, 0.78), 2, 464); p.box(card, Color(0.30, 0.28, 0.24), 1.4)
	var ph := Rect2(116, 224, 132, 168); p.fill(ph, Color(0.66, 0.65, 0.60)); if not p.dry: p.pad.draw_circle(ph.position + Vector2(66, 66), 33, Color(0.30, 0.30, 0.29), true, -1.0, true); p.pad.draw_colored_polygon(PackedVector2Array([ph.position + Vector2(10, 168), ph.position + Vector2(22, 118), ph.position + Vector2(48, 102), ph.position + Vector2(84, 102), ph.position + Vector2(110, 118), ph.position + Vector2(122, 168)]), Color(0.27, 0.27, 0.27))
	p.box(ph, Color(0.93, 0.91, 0.85), 4.0); for i in 7: p.pen(Vector2(130 + i * 2, 262 + i * 9), Vector2(236 - i * 3, 258 + i * 9), 3.0, Color(0.10, 0.10, 0.13, 0.85), 2.0) # somebody did not like the face
	var rows := [["Guard", "0417"], ["Desk", "11"], ["Level", "-11"], ["Issued", "21 Dec 1987"]]
	for i in rows.size(): var y := 250.0 + i * 38.0; p.text("helv", 21, Vector2(272, y), rows[i][0], Color(0.30, 0.28, 0.26)); p.text("typed", 25, Vector2(358, y), rows[i][1], Color(0.13, 0.12, 0.15)); p.line(Vector2(354, y + 7), Vector2(556, y + 7), 1.0, Color(0.30, 0.28, 0.24, 0.6))
	p.text("helv", 21, Vector2(116, 430), "Signature", Color(0.30, 0.28, 0.26)); p.hand(HAND, 42, Vector2(232, 430), "Guard 0417", Paper.BLUE); p.stamp(Vector2(446, 428), "VALID", 28, -0.10, Color(Paper.RED, 0.75))
	p.hand(HAND, 40, Vector2(X[0], _y(13)), "If you find this, put it back.", INK); p.hand(HAND, 40, Vector2(X[0], _y(14) + 6), "If you find me, put me back.", INK); p.hand(HAND, 31, Vector2(X[0], _y(17)), "Shift %d. The door is behind me." % int(g.save.get("runs", 1)), LEAD)
	Sketch.draw(p, "door", Rect2(180, 700, 190, 190)); said.append_array(["The Company. Door security. Guard 0417, desk 11, level -11.", "If you find this, put it back. If you find me, put me back."])
	p.side(1); var x: float = X[1]; var w: float = W[1]; p.text("typed", 30, Vector2(x, 78), "NOTES OF THE NIGHT", Color(0.15, 0.13, 0.14)); var all := parts()
	for i in all.size():
		var y := _y(1.0 + i * 2.0); var n: int = data.get(i, []).size(); var fresh: int = data.get(i, []).filter(func(e): return e.get("fresh", false)).size(); var tw := Paper.width(HAND, 40, all[i]); p.text("line", 24, Vector2(x - 2, y), str(i + 1), Color(0.55, 0.14, 0.11)); p.hand(HAND, 40, Vector2(x + 30, y), all[i], INK)
		var word := (("%d new" % fresh) if fresh else "nothing yet" if n == 0 else str(n)) if i < notes_part() else ("mine" if own() else "empty"); var ww := Paper.width(HAND, 29, word); var a := x + 30 + tw + 14.0; while a < x + w - ww - 16.0: p.disc(Vector2(a, y - 1), 1.1, Color(LEAD, 0.5)); a += 11.0
		if word: p.hand(HAND, 29, Vector2(x + w - ww - 2, y), word, CRAYON if fresh else LEAD)
		p.hit(Rect2(x, y - 24, w, 30), func(): to_part(i), "press", false); if p.over == p.hot.size() - 1: p.pen(Vector2(x + 28, y + 8), Vector2(x + 32 + tw, y + 7), 2.4, CRAYON)
		said.append("%d  %s%s" % [i + 1, all[i], ": " + word if word else ""])
	var y1 := _y(21); for t: String in ["Turn over: the corners, the wheel, %s and %s" % [Keys.label("left"), Keys.label("right")], "The parts: the tabs, 1 to 9, Tab", "Shut it: Esc or %s" % Keys.label("journal")]: p.text("helv", 21, Vector2(x, y1), t, Color(0.30, 0.27, 0.22, 0.85)); y1 += PITCH

# ------------------------------------------------------------------ your own hand
const FIRST := 2 ## the lines of the first page that are taken
func _capacity(page: int) -> int: return ROWS - (FIRST if page == 0 else 0)
## Your words as lines: [where it begins, the words]. A line break stands at the end of its line.
func _rows() -> Array:
	var out := []; var s := own(); var at := 0; var w := W[1] - 6.0
	for chunk in s.split("\n"):
		var row := ""; var from := at; var i := at
		var bits := chunk.split(" ")
		for n in bits.size():
			var word := bits[n] + (" " if n < bits.size() - 1 else "")
			if row != "" and Paper.width(HAND, SIZE, (row + word).rstrip(" ")) > w: out.append([from, row]); from = i; row = ""
			while Paper.width(HAND, SIZE, word.rstrip(" ")) > w: # one word that is longer than the line
				var c := word.length() - 1; while c > 1 and Paper.width(HAND, SIZE, word.left(c)) > w: c -= 1
				out.append([from, word.left(c)]); word = word.substr(c); i += c; from = i
			row += word; i += word.length()
		out.append([from, row]); at += chunk.length() + 1
	return out
func _note_pages() -> int:
	var n := _rows().size() + (1 if writing else 0); var c := 1; while n > _capacity(c - 1): n -= _capacity(c - 1); c += 1
	return c
## Which page and which line of it a line of yours stands on.
func _place(r: int) -> Vector2i:
	var pg := 0; while r >= _capacity(pg): r -= _capacity(pg); pg += 1
	return Vector2i(pg, r + (FIRST if pg == 0 else 0))
func _caret_row(rows: Array) -> int:
	var r := 0; for i in rows.size(): if rows[i][0] <= caret: r = i
	return r
func _notes(p: Paper, said: Array) -> void:
	var rows := _rows(); var text := own(); caret = clampi(caret, 0, text.length())
	for i in 2: p.side(i); p.hit(Rect2(X[i] - 10, TOP - 20, W[i] + 6, 880), _click, "press", false)
	p.side(0); if spread == 0: _title(p, parts()[part]); var tell := "Esc: put the pencil away.   %d left" % (MOST - text.length()) if writing else "Click on the page, or press Enter, and write."; p.text("helv", 21, Vector2(X[0], _y(0.75)), tell, Color(0.30, 0.27, 0.22, 0.85))
	var here := _caret_row(rows)
	for r in rows.size():
		var at := _place(r); if at.x / 2 != spread: continue
		var i := at.x % 2; p.side(i); var y := _y(at.y); p.text(HAND, SIZE, Vector2(X[i], y), rows[r][1].rstrip(" "), INK)
		if writing and r == here and blink < 0.55: var x: float = X[i] + Paper.width(HAND, SIZE, rows[r][1].left(caret - rows[r][0])) + 1.5; p.curve(PackedVector2Array([Vector2(x, y + 5), Vector2(x + 1.5, y - 24)]), CRAYON, 2.6)
	for i in 2: if spread * 2 + i < _note_pages() or i == 0: p.side(i); _number(p, i, spread * 2 + i + 1)
	said.append_array(text.split("\n", false) if text else PackedStringArray(["Nothing yet."]))
func _click() -> void:
	var p: Paper = main.paper; var i := 0 if p.at.x < Paper.FOLD else 1; var pg := spread * 2 + i; var want := roundi((p.at.y - TOP + 7.0) / PITCH + 0.3); var rows := _rows(); var best := rows.size() - 1
	for r in rows.size(): var at := _place(r); if at.x > pg or at.x == pg and at.y >= want: best = r if at.x == pg else maxi(0, r - 1); break
	var row: String = rows[best][1]; var c := 0; while c < row.rstrip(" ").length() and X[i] + Paper.width(HAND, SIZE, row.left(c + 1)) - 5.0 < p.at.x: c += 1
	caret = rows[best][0] + c; write()
func write() -> void: writing = true; blink = 0.0; main.snd.one("write", -16, 1.2); main.paper.turn()
func stop_writing() -> void: if writing: writing = false; main.paper.turn()
func _type(t: String) -> void:
	var s := own(); if s.length() + t.length() > MOST: main.snd.one("tick", -10, 0.7); return
	_set_own(s.insert(caret, t), caret + t.length()); if blink > 0.05: main.snd.one("write", -24, randf_range(1.2, 1.5))
func _set_own(s: String, c: int) -> void: _g().save.own_notes = s; caret = clampi(c, 0, s.length()); dirty = true; _follow()
## The page with the pencil on it is the one that is open.
func _follow() -> void:
	blink = 0.0; var sp := _place(_caret_row(_rows())).x / 2; if sp != spread: var d := signi(sp - spread); spread = sp; main.paper.turn_leaf(d); main.snd.one("paper", -10)
	else: main.paper.turn()
func tick(dt: float) -> void:
	if not writing: return
	var was := blink < 0.55; blink = fmod(blink + dt, 1.1); if (blink < 0.55) != was: main.paper.turn()

## Keys while the book is open. Everything is taken except what belongs to the whole program.
func key(e: InputEventKey, c: int, act: String) -> bool:
	if c == KEY_F11 or e.alt_pressed and c == KEY_ENTER: return false
	if not e.pressed: return false
	if writing:
		var s := own(); var rows := _rows(); var r := _caret_row(rows)
		match c:
			KEY_ESCAPE: stop_writing()
			KEY_ENTER, KEY_KP_ENTER: _type("\n")
			KEY_BACKSPACE: if caret > 0: _set_own(s.left(caret - 1) + s.substr(caret), caret - 1)
			KEY_DELETE: if caret < s.length(): _set_own(s.left(caret) + s.substr(caret + 1), caret)
			KEY_LEFT: caret = maxi(0, caret - 1); _follow()
			KEY_RIGHT: caret = mini(s.length(), caret + 1); _follow()
			KEY_UP, KEY_DOWN: var to := clampi(r + (1 if c == KEY_DOWN else -1), 0, rows.size() - 1); caret = rows[to][0] + mini(caret - rows[r][0], (rows[to][1] as String).rstrip(" ").length()); _follow()
			KEY_HOME: caret = rows[r][0]; _follow()
			KEY_END: caret = rows[r][0] + (rows[r][1] as String).rstrip(" ").length(); _follow()
			KEY_PAGEUP, KEY_PAGEDOWN: turn(1 if c == KEY_PAGEDOWN else -1)
			_: if e.unicode >= 32 and e.unicode != 127 and not (e.ctrl_pressed and not e.alt_pressed): _type(char(e.unicode))
		return true
	if e.echo and c not in [KEY_LEFT, KEY_RIGHT, KEY_PAGEUP, KEY_PAGEDOWN]: return true
	var digit := c - KEY_0 if c >= KEY_0 and c <= KEY_9 else (c - KEY_KP_0 if c >= KEY_KP_0 and c <= KEY_KP_9 else -1)
	if c == KEY_ESCAPE or act == "journal": main.paper_back()
	elif digit >= 0: to_part(digit - 1)
	elif c == KEY_TAB: to_part(part - 1 if e.shift_pressed else wrapi(part + 1, 0, parts().size()))
	elif c == KEY_HOME: to_part(-1)
	elif c in [KEY_RIGHT, KEY_PAGEDOWN, KEY_DOWN, KEY_SPACE] or act == "right": turn(1)
	elif c in [KEY_LEFT, KEY_PAGEUP, KEY_UP] or act == "left": turn(-1)
	elif c in [KEY_ENTER, KEY_KP_ENTER] and part == notes_part(): caret = own().length(); _follow(); write()
	elif act == "use": main.primary(); main.release()
	return true
