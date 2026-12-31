class_name Forms
extends RefCounted
## Everything that is read or filled in. No two documents are set alike: each has its own stock, face and margins (docs/production/DOCUMENT_AND_LABEL_AUDIT.md).
## Words come from Texts and Documents and are never changed here. What can be seen on a thing but is not written on it goes on a typed strip.

const W := 720.0
const H := 1018.0
const PLUM := Color(0.42, 0.13, 0.27)
const BROWN := Color(0.20, 0.15, 0.13)
const GREEN := Color(0.10, 0.34, 0.24)
const GREY := Color(0.13, 0.12, 0.13, 0.68)
const LOOK := {handbook = "book", kpmanual = "leaflet", coatnote = "note", doodle = "envelope", resign = "resign", plaque = "brass", signhalf = "sign", photo = "photo", hatchtag = "tag", phonecard = "phonecard", alterations = "typed", yearslip = "slip", cards = "timecard", calendar = "calendar",
	binder_61 = "ledger", binder_71 = "typed", binder_81 = "listing", binder_knocks = "reporter", binder_complaints = "complaints", binder_cats = "scrap", binder_dno = "squared", card = "greeting"}
var main: Node ## the game: g, sett, snd, paper
var page := 0
var drawer := 0
var picked := ""
var sure := 0
var part := 0 ## of form G-2
var book := Notebook.new()
var asking := [] ## [what it does, 0 or 1]: the next key that is pressed is for this
var key_said := "" ## what came of it

## The wheel and the arrow keys on a paper that has leaves of its own. False: it has none, do something else.
func wheel(d: int) -> bool:
	if main == null or not main.paper.shown: return false
	match String(main.paper.draw_page.get_method()):
		"reports": _drawer(d)
		"journal": book.turn(d)
		"settings": part = wrapi(part + d, 0, PARTS.size()); sure = 0; asking = []; main.snd.one("paper", -8, 1.1); main.paper.turn()
		_: return false
	return true

# ------------------------------------------------------------------ things you find
func read(p: Paper, id: String, doc: Dictionary) -> void:
	var n: int = doc.pages.size(); page = clampi(page, 0, n - 1); var pg: Dictionary = doc.pages[page]; var look: String = LOOK.get(id, {plaque = "brass", form = "typed", print = "leaflet"}.get(doc.style, "note"))
	if id == "handbook" and page >= GameRules._Texts.DOCS.handbook.pages.size(): look = "typed" # what the Company stuck in at the back
	call("_" + look, p, pg, doc, id)
	p.words = [doc.title + (": " + pg.h if pg.has("h") and pg.h != doc.title else "")]
	if pg.get("rules", false): for i in 10: p.words.append("%d. %s%s" % [i + 1, GameRules._Texts.RULES[i], "  (Crossed out.)" if main.g.state.rules.has(i + 1) else ""])
	p.words.append_array(pg.get("p", []))
	if doc.get("art") == "spiral": p.words.append("(Nine dots and one line through all of them: 1, 2, 3, 6, 9, 8, 7, 4, 5.)")
	if pg.get("art") == "smile": p.words.append("(Forty-nine lamps in seven rows, some filled in with pencil:)\n" + "\n".join(PackedStringArray(GameRules._Codes.PICTURES.smile)).replace(".", "○ ").replace("#", "● "))
	if n > 1: p.words[0] += "  (%d of %d)" % [page + 1, n]
	_tabs(p, n)
func _tabs(p: Paper, n: int) -> void:
	p.tab(W / 2.0 if n < 2 else 170.0, "Put it back", func(): main.g.close_read())
	if n < 2: return
	if page > 0: p.tab(400.0, "Turn back", func(): turn(-1, n))
	if page < n - 1: p.tab(560.0, "Turn over", func(): turn(1, n))
func turn(d: int, n: int) -> void:
	n = maxi(n, _pages()); var to := clampi(page + d, 0, n - 1)
	if to != page: page = to; main.snd.one("paper", -4, randf_range(0.95, 1.1)); main.paper.turn()
func _pages() -> int: var id = main.g.state.get("reading"); return main.g.doc(id).pages.size() if id != null and main.g.has_method("doc") else 1
## The words on the paper that is up, for the plain type. Forms to be filled in have none.
func plain(p: Paper) -> Array: return p.words
func typing() -> bool: return book.writing or asking.size() > 0
func tick(dt: float) -> void: book.main = main; book.tick(dt)

## The handbook, 1978: letterpress, a binding margin, justified.
func _book(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("book"); var x := 98.0; var w := 556.0
	if pg.has("hand"): # the pages left for notes
		p.text("schola", 21, Vector2(x, 80), "NOTES", Paper.INK, 1, w); for i in 16: p.line(Vector2(x, 146 + i * 50), Vector2(x + w, 146 + i * 50), 1.0, Color(0.35, 0.33, 0.28, 0.35))
		var y0 := 137.0; for i in pg.p.size(): y0 = p.para(["h_tall", "h_tall", "h_caps"][i % 3], [43, 43, 40][i % 3], Vector2(x + 8, y0), pg.p[i], w - 16, 50.0 / [43.0, 43.0, 40.0][i % 3], [Paper.BLUE, Paper.BLUE, BROWN][i % 3]) + 50.0
		return
	p.spaced("schola", 21, Vector2(x, 74), "THE GUARD'S HANDBOOK", 1.6, GREY, 1, w); p.line(Vector2(x, 88), Vector2(x + w, 88), 1.0, GREY); p.text("scholab", 44, Vector2(x, 154), pg.h)
	if pg.get("rules", false):
		var y := 206.0; var fs := Paper.fit("schola", 27.0, GameRules._Texts.RULES, w - 48, 700, 1.30, 0.62)
		for i in 10:
			p.text("scholab", fs, Vector2(x, y), str(i + 1), Paper.INK, 2, 28.0); var r := Paper.rows("schola", fs, GameRules._Texts.RULES[i], w - 48)
			for row in r:
				p.text("schola", fs, Vector2(x + 48, y), row)
				if main.g.state.rules.has(i + 1): p.pen(Vector2(x + 42, y - fs * 0.27), Vector2(x + 56 + Paper.width("schola", fs, row), y - fs * 0.36), 3.0, Color(Paper.BLUE, 0.85))
				y += fs * 1.30
			y += fs * 0.62
	else:
		var fs := Paper.fit("schola", 30.0, pg.p, w, 700, 1.46, 0.16); var y := 214.0
		for i in pg.p.size(): y = p.para("schola", fs, Vector2(x, y), pg.p[i], w, 1.46, Paper.INK, true, 0.0 if i == 0 else fs * 1.3) + fs * 0.16
	p.text("schola", 21, Vector2(x, 950), str(page * 2 + 3), GREY, 1, w)

## DoorMaster 4, 1986: a bought thing with a designer.
func _leaflet(p: Paper, pg: Dictionary, doc: Dictionary, id: String) -> void:
	p.ground("leaflet"); var white := Color(0.93, 0.92, 0.88); var t := String(doc.title).split(" — "); p.text("gothicb", 56, Vector2(50, 100), t[0], white); if t.size() > 1: p.text("gothic", 28, Vector2(52, 146), t[1], white)
	var x := 50.0; var w := 600.0; p.text("gothicb", 30, Vector2(x, 306), pg.get("h", "")); var fs := Paper.fit("gothic", 25.0, pg.p, w - 40, 560, 1.42, 0.8); var y := 366.0
	for i in pg.p.size(): p.fill(Rect2(x, y - fs * 0.62, 13, 13), Color(0.78, 0.27, 0.17)); y = p.para("gothic", fs, Vector2(x + 40, y), pg.p[i], w - 40, 1.42) + fs * 0.8
	if id == "kpmanual": p.text("gothic", 21, Vector2(x, 944), "KP4/E   1986", GREY)

## From a pad, in a coat pocket.
func _note(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void: p.ground("note"); _lined(p, pg.p, "h_ines", 100.0, 570.0, 46.0, 188.0, 18, Paper.BLUE)
## Handwriting that keeps to the lines of the sheet.
func _lined(p: Paper, list: Array, f: String, x: float, w: float, pitch: float, y: float, most: int, col: Color, size := 0.0, blank := 1) -> float:
	size = size if size > 0.0 else pitch * 0.92
	while _count(list, f, size, w, blank) > most and size > 12.0: size -= 0.5
	for t: String in list: y = p.para(f, size, Vector2(x, y - pitch * 0.14), t, w, pitch / size, col) + pitch * 0.14 + pitch * blank
	return y

static func _count(list: Array, f: String, size: float, w: float, blank: int) -> int:
	var c := -blank; for t: String in list: c += Paper.rows(f, size, t, w).size() + blank
	return c

func _envelope(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("envelope"); var c := Color(0.17, 0.15, 0.17, 0.92); p.shape([1, 2, 3, 6, 9, 8, 7, 4, 5], Vector2(W / 2, 410), 92, c, 4.4); p.para("h_small", 47, Vector2(78, 610), pg.p[0], 570, 1.02, c); p.hand("h_small", 43, Vector2(240, 800), pg.p[1], c)

## Form R-1, as Stationery prints it.
func _resign(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("form"); var x := 66.0; var w := 592.0; p.text("helvb", 30, Vector2(x, 84), pg.h); p.text("times", 22, Vector2(x, 84), "In duplicate", Paper.INK, 2, w); p.fill(Rect2(x, 100, w, 3)); p.spaced("timesb", 46, Vector2(x, 176), "RESIGNATION", 3, Paper.INK, 1, w); p.text("times", 22, Vector2(x, 210), "To be completed in ink by the person leaving", Paper.INK, 1, w)
	p.box(Rect2(x, 244, w, 158)); p.text("helv", 21, Vector2(x + 10, 270), "1. Declaration"); p.para("times", 31, Vector2(x + 24, 322), pg.p[0], w - 48, 1.3)
	p.box(Rect2(x, 402, w, 92)); p.line(Vector2(x + 380, 402), Vector2(x + 380, 494), 1.6); p.text("helv", 21, Vector2(x + 10, 428), "2. Name in full"); p.text("helv", 21, Vector2(x + 390, 428), "3. Guard number"); p.box(Rect2(x, 494, w, 124)); p.text("helv", 21, Vector2(x + 10, 520), "4. Reason (tick one)"); for i in 3: p.box(Rect2(x + 24 + i * 186, 558, 23, 23)); p.text("times", 25, Vector2(x + 58 + i * 186, 578), ["The door", "The hours", "The door"][i])
	p.text("times", 31, Vector2(x, 706), pg.p[1].get_slice("_", 0)); p.line(Vector2(x + 104, 708), Vector2(x + 400, 708), 1.6); p.text("helv", 21, Vector2(x + 104, 734), "Signature"); p.fill(Rect2(x, 800, w, 1.6)); p.para("timesb", 27, Vector2(x, 844), pg.p[2], w, 1.3); p.text("helv", 21, Vector2(x, 944), "51-1961   Gp 304   5M   11/78", GREY)

func _brass(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("brass"); var fs := 35.0; for t: String in pg.p: while Paper.width("timesb", fs, t) + t.length() * 2.0 > 540.0: fs -= 0.5
	for i in pg.p.size(): var y: float = 485.0 + (i - (pg.p.size() - 1) / 2.0) * 74.0 + fs * 0.35; p.spaced("timesb", fs, Vector2(90, y + 1.4), pg.p[i], 2.0, Color(0.93, 0.80, 0.50, 0.75), 1, 540); p.spaced("timesb", fs, Vector2(90, y), pg.p[i], 2.0, Color(0.11, 0.07, 0.025), 1, 540)
func _sign(p: Paper, _pg: Dictionary, _doc: Dictionary, _id: String) -> void: p.ground("sign") # the words are the enamel's own
func _photo(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("photo"); var t: String = pg.p[1]; var i := t.find("\""); var low := 27.0 if Paper.width("pica", Paper.LEAST, pg.p[0]) > 552.0 else 0.0; p.strip(pg.p[0], 552 + low, 74, 590); p.strip(t.left(i).strip_edges(), 628 + low, 96, 190); p.para("h_clerk", 45, Vector2(112, 706 + low), t.substr(i).trim_prefix("\"").trim_suffix("\""), 520, 1.16, Paper.BLUE)
func _tag(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void: p.ground("tag"); var fs := Paper.fit("h_tall", 106, pg.p, 520, 170, 1.0); p.hand("h_tall", fs, Vector2(150, 566), pg.p[0], Paper.BLUE, 1, 526)

## The card in the slot under the telephone.
func _phonecard(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("phonecard"); p.spaced("helvcb", 54, Vector2(58, 146), pg.h.to_upper(), 3, Color(0.88, 0.82, 0.70)); p.text("helv", 21, Vector2(58, 142), "Desk 11", Color(0.88, 0.82, 0.70), 2, 604); var y := 235.0; var rest_ := ""
	for t: String in pg.p:
		var i := t.find(" — ")
		if i < 0 or i > 4: rest_ = t; continue
		p.text("pica", 33, Vector2(58, y), t.left(i)); var say_ := t.substr(i + 3); var r := Paper.rows("typed", 21, say_, 500); var fs := 21.0; while r.size() > 2: fs -= 0.5; r = Paper.rows("typed", fs, say_, 500)
		for j in r.size(): p.text("typed", fs, Vector2(150, y - (12 if r.size() > 1 else 0) + j * 23), r[j])
		y += 66.0
	for i in 9: p.pen(Vector2(60 + i * 7, y - 26 + i % 3 * 9), Vector2(560 - i * 23, y - 20 + i * 7 % 26), 3.4, Color(0.12, 0.12, 0.22, 0.9), 3.0)
	if rest_: p.strip(rest_, 946, 120, 480)

## Typed on foolscap. A year at the start of a paragraph stands out in the margin.
func _typed(p: Paper, pg: Dictionary, _doc: Dictionary, id: String) -> void:
	if pg.get("art", "") in ["smile", "door"]: _exhibit(p, pg); return
	p.ground("foolscap"); var x := 92.0; var w := 560.0; p.text("typed", 27, Vector2(x, 122), String(pg.h).to_upper()); p.line(Vector2(x, 132), Vector2(x + Paper.width("typed", 27, String(pg.h).to_upper()), 133), 2.2, Color(0.15, 0.14, 0.15, 0.8)); var hang := 0.0
	for t: String in pg.p: if t.left(4).is_valid_int(): hang = 84.0
	p.text("typed", 21, Vector2(x, 80), "Not to be removed" if id == "alterations" or id == "handbook" else "File D/71", GREY, 2, w); var bits: Array = pg.p.map(func(t): return t.substr(t.find(".") + 2) if t.left(4).is_valid_int() else t); var fs := Paper.fit("typed", 22.5, bits, w - hang, 760, 1.42, 0.95); var y := 190.0
	for i in pg.p.size(): var t: String = pg.p[i]; var dated: bool = t.left(4).is_valid_int(); if dated: p.text("typed", fs, Vector2(x, y), t.left(t.find(".") + 1)); y = p.para("typed", fs, Vector2(x + (hang if dated else 0.0), y), bits[i] if dated else t, w - (hang if dated else 0.0), 1.42) + fs * 0.95
	if id == "binder_71": p.stamp(Vector2(430, 900), "SEEN", 40, -0.12, Color(0.18, 0.24, 0.50, 0.8))
	else: p.text("typed", 21, Vector2(x, 930), "Works/78/11", GREY)
## The drawing itself, on squared paper: lamps filled in with a pencil.
func _exhibit(p: Paper, pg: Dictionary) -> void:
	p.ground("squared"); var rows_: Array = GameRules._Codes.PICTURES["smile" if pg.art == "smile" else "drawadoor"]; var c := Vector2(162, 172); var step := 72.0; p.text("typed", 24, Vector2(112, 88), String(pg.h).to_upper() + " A"); p.line(Vector2(112, 96), Vector2(224, 97), 2.0)
	for j in 7:
		for i in 7:
			var at := c + Vector2(i, j) * step; var pts := PackedVector2Array(); for k in 20: pts.append(at + Vector2(cos(k * 0.335), sin(k * 0.335)) * (23.0 + sin(k * 1.7 + i + j) * 0.9)); p.curve(pts, Color(Paper.PENCIL, 0.6), 1.7)
			if rows_[j][i] == "#": for k in 13: p.pen(at + Vector2(-19 + k * 1.2, 15 - absf(k - 6) * 1.2 - 9 + k * 0.6), at + Vector2(-9 + k * 2.0, -17 + absf(k - 6) * 1.5 + k * 0.8), 3.0, Color(Paper.PENCIL, 0.72), 0.7)
	p.strip(pg.p[0], 896, 112, 560)

## Ten years by six people and one ledger.
func _ledger(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("ledger"); p.text("timesb", 34, Vector2(118, 112), pg.h); p.text("times", 22, Vector2(118, 141), "Entries to be made in ink and not at night", GREY); var y := 192.0; var hands := [["h_old", 36.0, Color(0.13, 0.16, 0.33)], ["h_clerk", 38.0, BROWN], ["h_neat", 28.0, Color(0.10, 0.12, 0.30)]]
	for i in pg.p.size():
		var t: String = pg.p[i]; var h: Array = hands[i % 3]; var d := t.find("."); p.hand("h_neat", 24, Vector2(44, y), t.left(4), h[2]); var body := t.substr(d + 2) if d < 5 else t; y = p.para(h[0], h[1], Vector2(116, y - 4), body, 510, 40.0 / h[1], h[2]) + 4.0 + 40.0
	if y < 760.0: p.hand("h_ines", 27, Vector2(118, 832), "why is there a gap like that in the binding", Color(0.20, 0.34, 0.26)); y = 0.0

## The computer's own account.
func _listing(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("listing"); var c := Color(0.20, 0.21, 0.27); var x := 66.0; p.text("line", 22, Vector2(x, 88), "THE COMPANY   FILE D/81   PAGE 1", c); p.text("line", 25, Vector2(x, 136), pg.h, c); p.text("line", 22, Vector2(x, 168), "-".repeat(48), c); var fs := Paper.fit("line", 24.0, pg.p, 586, 700, 32.0 / 24.0, 1.33); var y := 232.0
	for t: String in pg.p: y = p.para("line", fs, Vector2(x, y), t, 586, 32.0 / fs, c) + 32.0
	p.text("line", 22, Vector2(x, 908), "*** NO FURTHER ENTRIES ***" , c)

func _reporter(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void: p.ground("reporter"); _lined(p, pg.p, "h_tall", 116.0, 488.0, 42.0, 172.0, 19, Color(0.15, 0.15, 0.20), 40.0)
## Complaints on the left; what was done about them on the right, in red.
func _complaints(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("form"); var x := 62.0; var w := 596.0; p.text("helvb", 21, Vector2(x, 70), "FORM C-3"); p.text("helv", 21, Vector2(x, 70), "One complaint to a line", Paper.INK, 2, w); p.text("helvcb", 50, Vector2(x, 126), pg.h.to_upper()); var a := 330.0; var y := 156.0; var rh: float = (940.0 - y - 34.0) / pg.p.size()
	p.fill(Rect2(x, y, w, 34), Color(0.13, 0.12, 0.13, 0.12)); p.text("helvb", 21, Vector2(x + 12, y + 25), "Nature of complaint"); p.text("helvb", 21, Vector2(x + a + 12, y + 25), "Reply"); y += 34.0
	for i in pg.p.size(): var t: String = pg.p[i]; var d := t.find(" — "); p.box(Rect2(x, y, w, rh), Paper.INK, 1.2); p.para("typed", 22, Vector2(x + 12, y + 34), t.left(d), a - 22, 1.24); p.para("h_caps", 31, Vector2(x + a + 14, y + 44), t.substr(d + 3), w - a - 24, 1.08, Color(0.64, 0.10, 0.08)); y += rh
	p.line(Vector2(x + a, 156), Vector2(x + a, y), 1.2); p.box(Rect2(x, 156, w, y - 156), Paper.INK, 2.4)
func _scrap(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("scrap"); var y := 160.0; for t: String in pg.p: y = p.para("h_quick", 52, Vector2(78, y), t, 560, 1.12, Color(0.19, 0.17, 0.19, 0.95)) + 44.0
	if not p.dry: # and what she thinks of that
		for i in 4: var c := Vector2(150 + i * 118, y + 62 + (i % 2) * 38); p.disc(c, 17, Color(0.16, 0.13, 0.12, 0.62)); for j in 4: p.disc(c + Vector2(-19.5 + j * 13, -21 - (5 if j in [1, 2] else 0)), 6.2, Color(0.16, 0.13, 0.12, 0.62))
func _squared(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("squared")
	if pg.p.size() == 1: var fs := Paper.fit("h_caps", 96, pg.p, 540, 500, 1.2); p.para("h_caps", fs, Vector2(120, 420), pg.p[0], 540, 1.2, Color(0.55, 0.10, 0.08)); return
	_lined(p, pg.p, "h_plain", 108.0, 560.0, 36.0, 128.0, 22, Color(0.13, 0.15, 0.32), 35.0)
func _greeting(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("greeting"); var t: String = pg.p[0]; var r := Paper.rows("cooper", 74, t, 500); for i in r.size(): p.text("cooper", 74, Vector2(113, 343 + i * 84), r[i], Color(0.17, 0.30, 0.36), 1, 500); p.text("cooper", 74, Vector2(110, 340 + i * 84), r[i], Color(0.80, 0.20, 0.15), 1, 500)
	p.strip(pg.p[1], 958, 130, 460)
func _slip(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("slip"); var y := 104.0
	for t: String in pg.p:
		if t.left(4).is_valid_int() and t.find(" — ") == 4: p.hand("h_clerk", 36, Vector2(182, y), t.left(4), Color(0.12, 0.15, 0.30)); p.line(Vector2(272, y - 11), Vector2(296, y - 12), 2.0, Color(0.12, 0.15, 0.30, 0.8)); y = p.para("h_clerk", 36, Vector2(310, y), t.substr(7), 230, 1.24, Color(0.12, 0.15, 0.30)) + 12.0
		else: y = p.para("h_clerk", 35, Vector2(182, y), t, 360, 1.24, Color(0.12, 0.15, 0.30)) + 22.0
## The cards by the clock, all on one.
func _timecard(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void:
	p.ground("timecard"); var x := 98.0; var w := 510.0; var red := Color(0.55, 0.16, 0.12); p.text("timesb", 34, Vector2(x + 40, 92), pg.h, red); var y := 150.0; var cols := [0.0, 140.0, 325.0]
	for i in 3: p.text("timesb", 21, Vector2(x + cols[i] + 12, y), ["No.", "In", "Out"][i], red)
	y += 16.0; var top := y; var rest_ := ""
	for t: String in pg.p:
		if not t.contains(" IN"): rest_ = t; continue
		var a := t.get_slice("OUT", 0); p.line(Vector2(x, y), Vector2(x + w, y), 1.2, red); p.text("line", 30, Vector2(x + 14, y + 50), t.left(4)); p.text("line", 30, Vector2(x + cols[1] + 16, y + 48 + float(t.unicode_at(3) % 3)), a.get_slice("IN", 1).strip_edges(), Color(0.22, 0.20, 0.34)); p.text("line", 30, Vector2(x + cols[2] + 16, y + 48 + float(t.unicode_at(3) % 2) * 3.0), t.get_slice("OUT", 1).strip_edges(), Color(0.22, 0.20, 0.34)); y += 78.0
	p.box(Rect2(x, top, w, y - top), red, 1.6); for i in 2: p.line(Vector2(x + cols[i + 1], top), Vector2(x + cols[i + 1], y), 1.2, red)
	if rest_: p.strip(rest_, 900, 110, 480)
func _calendar(p: Paper, pg: Dictionary, _doc: Dictionary, _id: String) -> void: p.ground("calendar"); p.strip(pg.p[0], 962, 90, 540)

## A letter that came through the door.
func letter(p: Paper, m: Dictionary) -> void:
	p.ground("letter"); p.words = ["Letter", m.text]; var art: bool = m.get("art") == "S"; var fs := Paper.fit("h_old", 47, [m.text], 600, 430 if art else 720, 1.18); var y := p.para("h_old", fs, Vector2(62, 190), m.text, 600, 1.18, PLUM)
	if art: p.shape([3, 2, 1, 4, 5, 6, 9, 8, 7], Vector2(W / 2, maxf(y + 130, 660)), 96, PLUM); p.words.append("(Nine dots and one line: 3, 2, 1, 4, 5, 6, 9, 8, 7.)")

# ------------------------------------------------------------------ how you like it: form G-2, in five parts
const PARTS := ["Picture", "Detail", "Sound", "Words", "You", "Keys"]
const LEVELS := ["Low", "Medium", "High", "Ultra"]
## The nine things a level decides, and what each one is.
const SINGLES := [["Shadows", "shadows"], ["Torch shadow", "torch"], ["Bounced light", "light"], ["Dark corners", "ao"], ["Reflections", "reflections"], ["Air", "fog"], ["Dust and sparks", "fx"], ["Surfaces", "textures"], ["Edges", "aa"]]
func settings(p: Paper) -> void:
	p.ground("form"); var x := 62.0; var w := 596.0; p.text("helvb", 21, Vector2(x, 70), "FORM G-2"); p.text("helv", 21, Vector2(x, 70), "Complete all parts that apply", Paper.INK, 2, w); p.fill(Rect2(x, 80, w, 3)); p.text("timesb", 40, Vector2(x, 124), "Request for adjustment"); y_ = 144.0
	var n := PARTS.size(); for i in n:
		var r := Rect2(x + i * w / n, y_, w / n, 40); if i == part: p.fill(r, Color(0.15, 0.14, 0.15))
		p.box(r); p.text("helvb", 21, Vector2(r.position.x, y_ + 27), PARTS[i], Color(0.90, 0.88, 0.82) if i == part else Paper.INK, 1, r.size.x)
		if i != part: p.hit(r.grow(-7), func(): part = i; sure = 0; asking = []; main.snd.one("paper", -8, 1.1); p.turn(), "press", false); if p.over == p.hot.size() - 1: p.fill(Rect2(r.position + Vector2(14, 32), Vector2(r.size.x - 28, 2.4)), Paper.RED)
	y_ += 40.0; call(["_part_a", "_part_b", "_part_c", "_part_d", "_part_e", "_part_f"][part], p)
	p.box(Rect2(x, 184, w, y_ - 184.0), Paper.INK, 2.2); p.text("helv", 21, Vector2(x, 908), "Signature"); p.line(Vector2(x + 104, 910), Vector2(x + 350, 910), 1.4); p.hand("h_quick", 44, Vector2(x + 122, 904), "Guard 0417", Paper.BLUE); p.text("helv", 21, Vector2(x, 950), "10-1978   Granted at once and not discussed", GREY); p.tab(W - 170.0, "Hand it in", func(): main.paper_back())
var y_ := 0.0 ## how far down the form we are; the rows share it
## One ruled line of the form: what it asks. Returns the baseline.
func _row(p: Paper, name: String, h := 56.0, more := 0.0) -> float: var y := y_ + h * 0.5 + 7.5; y_ += h + more; p.line(Vector2(62, y_), Vector2(658, y_), 1.0, Color(0.13, 0.12, 0.13, 0.5)); p.text("helvb", 21, Vector2(74, y), name); return y
func _pick(p: Paper, x: float, y: float, label: String, on: bool, go: Callable) -> float:
	var r := Rect2(x, y - 18, 20, 20); p.box(r, Paper.INK, 1.5); if on: p.tick(r)
	var w := 27 + Paper.width("helv", 21, label); p.text("helv", 21, Vector2(x + 27, y), label); p.hit(Rect2(x, y - 20, w, 26), go, "press", false)
	if p.over == p.hot.size() - 1: p.line(Vector2(x + 27, y + 7), Vector2(x + w, y + 6), 2.0, Paper.RED)
	return x + w + 16
func _choose(p: Paper, name: String, key: String, words_: Array, values: Array, at := 246.0) -> void:
	var y := _row(p, name); var x := at; for i in words_.size(): x = _pick(p, x, y, words_[i], main.sett.get(key) == values[i], func(): main.set_opt(key, values[i]))
func _slide(p: Paper, name: String, key: String, lo: float, hi: float, a: String, b: String, more := 0.0) -> void:
	var y := _row(p, name, 56.0, more); var x := 322.0; var w := 224.0; var v: float = clampf((float(main.sett.get(key, lo)) - lo) / (hi - lo), 0.0, 1.0); p.text("helv", 21, Vector2(x - 86, y), a, GREY, 2, 74); p.text("helv", 21, Vector2(x + w + 24, y), b, GREY); y -= 7.0; p.line(Vector2(x, y), Vector2(x + w, y), 1.6)
	for i in 11: p.line(Vector2(x + w * i / 10.0, y - (8 if i % 5 == 0 else 5)), Vector2(x + w * i / 10.0, y + (8 if i % 5 == 0 else 5)), 1.2)
	p.curve(PackedVector2Array([Vector2(x + w * v - 8, y - 14), Vector2(x + w * v + 1, y + 7), Vector2(x + w * v + 4, y + 3), Vector2(x + w * v + 13, y - 19)]), Paper.BLUE, 4.2); p.hit(Rect2(x, y - 18, w, 34), func(k): main.set_opt(key, snappedf(lo + (hi - lo) * k, (hi - lo) / 100.0)), "slide", false)
func _yes(p: Paper, name: String, key: String, yes := "Yes", no := "No", at := 500.0) -> void: var y := _row(p, name); _pick(p, _pick(p, at, y, yes, bool(main.sett.get(key)), func(): main.set_opt(key, true)), y, no, not main.sett.get(key), func(): main.set_opt(key, false))
## The picture's own size in pixels, before it is spread over the window: what main._scale() makes of the level and of this slider.
func drawn() -> Vector2i:
	var win: Vector2 = Vector2(main.get_window().size) if main and main.is_inside_tree() else Vector2(1920, 1080); var cap: float = 540.0 if main.sett.get("low", false) else [720.0, 1080.0, 1440.0, 2160.0][clampi(int(main.sett.quality), 0, 3)]
	return Vector2i((win * clampf(minf(1.0, cap / maxf(1.0, win.y)) * float(main.sett.scale) * (main.pace.factor() if main.get("pace") else 1.0), 0.25, 1.0)).round())
func _part_a(p: Paper) -> void:
	_choose(p, "Level", "quality", LEVELS, [0, 1, 2, 3]); _choose(p, "Window", "fullscreen", ["Whole screen", "In a frame"], [true, false]); _choose(p, "Frames", "fps", ["No limit", "30", "60", "120", "144"], [0, 30, 60, 120, 144]); _yes(p, "Wait for the screen, so it does not tear", "vsync")
	var d := drawn(); var y := y_ + 56.0; _slide(p, "Drawn at", "scale", 0.5, 1.0, "half", "full", 32.0); p.hand("h_quick", 34, Vector2(322, y + 18), "%d x %d pixels" % [d.x, d.y], Paper.BLUE); _yes(p, "Draw it smaller when it gets slow", "auto")
	_slide(p, "Brightness", "bright", 0.6, 1.8, "darker", "brighter"); _slide(p, "Width of view", "fov", 60.0, 95.0, "narrow", "wide"); _slide(p, "Grain", "grain", 0.0, 1.0, "none", "a lot"); _slide(p, "Colour edges", "fringe", 0.0, 1.0, "none", "a lot"); _slide(p, "Sharpness", "sharp", 0.0, 1.0, "soft", "hard")
## A table: one line for each thing, one column for each level. A pencil ring shows what the level has chosen.
func _part_b(p: Paper) -> void:
	var cols := [298.0, 382.0, 458.0, 540.0, 612.0]; var level := clampi(int(main.sett.quality), 0, 3); y_ += 8.0; p.text("helv", 21, Vector2(74, y_ + 32), "Level: " + LEVELS[level], GREY)
	for i in 5: p.text("helvb", 21, Vector2(cols[i] - 45.0, y_ + 32), (["As level"] + LEVELS)[i], Paper.INK, 1, 90.0)
	y_ += 48.0; var top := y_; p.line(Vector2(62, y_), Vector2(658, y_), 1.6)
	for q: Array in SINGLES:
		var y := _row(p, q[0], 58.0); var now := int(main.sett.get(q[1], -1))
		for i in 5:
			var r := Rect2(cols[i] - 11.0, y - 19.0, 22, 22); p.box(r, Paper.INK, 1.5); if now == i - 1: p.tick(r)
			if now < 0 and i - 1 == main.level_of(q[1], level): p.ring(r.grow(-4), Color(Paper.PENCIL, 0.75), 2.0)
			p.hit(r.grow(9), func(): main.set_opt(q[1], i - 1), "press", false); if p.over == p.hot.size() - 1 and now != i - 1: p.box(r.grow(4), Paper.RED, 2.0)
	p.line(Vector2(248, top - 48), Vector2(248, y_), 1.2); p.line(Vector2(348, top - 48), Vector2(348, y_), 1.2)
	y_ = p.para("helv", 21, Vector2(74, y_ + 34), "A new level under Picture takes all of these back. The pencil shows what the level has chosen for you.", 572, 1.36, GREY) - 8.0
func _part_c(p: Paper) -> void:
	_slide(p, "Everything", "volume", 0.0, 1.0, "off", "full"); y_ += 12.0; p.line(Vector2(62, y_), Vector2(658, y_), 1.0, Color(0.13, 0.12, 0.13, 0.5))
	for q in [["Voices", "v_voice"], ["Things you touch", "v_effects"], ["The room", "v_ambience"], ["Music", "v_music"], ["Paper and clicks", "v_ui"]]: _slide(p, q[0], q[1], 0.0, 1.0, "off", "full")
	_yes(p, "Others are asleep (night mode)", "night"); y_ = p.para("helv", 21, Vector2(74, y_ + 40), "Night mode brings the quiet things up and the loud things down. Headphones are better: half of what happens here happens behind you, and it helps to know which half.", 572, 1.4, GREY)
func _part_d(p: Paper) -> void:
	_yes(p, "Show what is said", "captions"); _yes(p, "Show sounds, in brackets", "captions_sound"); _yes(p, "Say who is speaking", "cap_names"); _choose(p, "Size", "cap_size", ["Small", "Medium", "Large", "Extra large"], [0, 1, 2, 3], 150.0); _choose(p, "Colour", "cap_color", ["Warm", "By voice", "Yellow", "White on black"], [0, 1, 3, 2], 150.0); _slide(p, "Ground behind", "cap_back", 0.0, 1.0, "none", "solid")
	p.text("helv", 21, Vector2(74, y_ + 30), "Specimen", GREY); p.text("helv", 21, Vector2(74, y_ + 30), "%s shows any paper in plain type" % Keys.label("plain"), GREY, 2, 572); var r := Rect2(74, y_ + 44, 572, 268); p.fill(r, Color(0.29, 0.29, 0.27)); for i in 9: p.fill(Rect2(r.position + Vector2(i * 65, 0), Vector2(32, 268)), Color(0.33, 0.33, 0.30)); p.fill(Rect2(r.position + Vector2(218, 20), Vector2(136, 248)), Color(0.40, 0.41, 0.38)); p.box(Rect2(r.position + Vector2(218, 20), Vector2(136, 248)), Color(0.20, 0.20, 0.19), 3.0)
	if not p.dry and main.get("ui"):
		var ui: UI = main.ui; var px := [21, 25, 30, 37][clampi(int(main.sett.get("cap_size", 1)), 0, 3)] as int; var y := r.end.y - 12.0
		if main.sett.get("captions", true): y = ui.caption(p.pad, {who = "control", text = "Please do not answer it.", left = 9.0, age = 9.0, sound = false}, 360, y, px, 1.0, 540.0) - 6.0
		if main.sett.get("captions_sound", false): ui.caption(p.pad, {who = "", text = "[knocking: three, one, behind you]", left = 9.0, age = 9.0, sound = true}, 360, y, px, 1.0, 540.0)
	y_ += 324.0
func _part_e(p: Paper) -> void:
	_slide(p, "Mouse speed", "sens", 0.3, 2.5, "slow", "quick"); _yes(p, "Pull down to look up", "invert"); _yes(p, "Less shaking, and softer flashes", "calm")
	_slide(p, "Pointer, size", "pt_size", 0.6, 2.0, "small", "large"); _slide(p, "Pointer, strength", "pt_strength", 0.4, 1.0, "faint", "full"); _yes(p, "Pointer in high contrast", "pt_contrast"); _yes(p, "Mark in the middle of the view", "cross")
	if not p.dry and main.get("ui"): # as it will look, on white, on dark and on the green of the screen
		main.ui.mark.slide = false # the real one lies on a slider at this moment, these do not
		for i in 3: var r := Rect2(74 + i * 196, y_ + 12, 180, 56); p.fill(r, [Color(0.93, 0.91, 0.86), Color(0.07, 0.06, 0.05), Color(0.16, 0.52, 0.30)][i]); main.ui.mark.mark(p.pad, r.position + Vector2(56, 28), 1.0, 0.0, 1.0); main.ui.mark.mark(p.pad, r.position + Vector2(126, 28), 1.0, 1.0, 1.0)
	y_ += 80.0; p.line(Vector2(62, y_), Vector2(658, y_), 1.0, Color(0.13, 0.12, 0.13, 0.5))
	var y := _row(p, "Show me the keys again"); var known: bool = main.sett.get("taught", {}).size() > 0
	if known: p.link("helvb", 21, Vector2(500, y), "Yes, please", func(): main.sett.taught = {}; main.set_opt("taught", {}), Paper.RED)
	else: p.text("helv", 21, Vector2(440, y), "They will be shown", GREY)
	y_ += 14.0; p.text("helvb", 21, Vector2(74, y_ + 20), "RECORDS"); y_ += 54.0
	if sure == 0: p.link("helv", 24, Vector2(74, y_), "Clear the journal", func(): sure = 3; p.turn(), Paper.RED); p.link("helv", 24, Vector2(74, y_ + 38), "Shred every report and start as a new guard", func(): sure = 1; p.turn(), Paper.RED); y_ += 38.0
	elif sure == 3: var s := "Everything in it, your own notes too?"; p.text("helv", 24, Vector2(74, y_), s); var q := 94 + Paper.width("helv", 24, s); p.link("helvb", 24, Vector2(q, y_), "Clear", func(): sure = 4; clear_journal(), Paper.RED); p.link("helvb", 24, Vector2(q + 84, y_), "Keep", func(): sure = 0; p.turn())
	elif sure == 4: p.text("helv", 24, Vector2(74, y_), "Done. The reports are all still there.")
	elif sure == 1: var s := "All %d of them?" % main.g.found_count(); p.text("helv", 24, Vector2(74, y_), s); var q := 110 + Paper.width("helv", 24, s); p.link("helvb", 24, Vector2(q, y_), "Shred", func(): sure = 2; main.shred(), Paper.RED); p.link("helvb", 24, Vector2(q + 120, y_), "Keep", func(): sure = 0; p.turn())
	else: p.text("helv", 24, Vector2(74, y_), "Done. You were never here.")
	y_ = p.para("helv", 21, Vector2(74, y_ + 40), "The journal goes with the reports. Nobody keeps copies.", 572, 1.4, GREY) - 14.0
## Forgets what was found out. Reports stay.
func clear_journal() -> void:
	var g: GameRules = main.g; book.forget()
	if g.has_method("clear_journal"): g.call("clear_journal")
	else: g.save.seen = {}; g.save.read_upto = 0; g.save.own_notes = ""
	g.save.erase("book"); main.keep(); main.snd.one("scrape"); main.paper.turn()
## Which key does what. Two for each thing. A key that is wanted twice is shown in red in both places.
func _part_f(p: Paper) -> void:
	var cols := [356.0, 512.0]; var h := 37.0; p.text("helv", 21, Vector2(74, y_ + 27), "Click on a key, then press the new one.", GREY); y_ += h; p.line(Vector2(62, y_), Vector2(658, y_), 1.6); var bad := ""
	for q: Array in Keys.LIST:
		var id: String = q[0]; var y := _row(p, q[1], h) - 1.0; if id == "use": p.text("helv", 21, Vector2(74, y), "left button", GREY, 2, 262)
		if id == "lean": p.text("helv", 21, Vector2(74, y), "right button", GREY, 2, 262)
		if id == "pause": p.text("helv", 21, Vector2(74, y), "Esc", GREY, 2, 262)
		for i in 2:
			var r := Rect2(cols[i], y - 20, 138, 26); var ask: bool = asking.size() > 0 and asking[0] == id and asking[1] == i; var code: int = Keys.now[id][i]; var rivals: Array = Keys.rivals(id, i); var word := "press a key" if ask else Keys.word(code) if code else "none"
			if rivals.size(): bad = "%s: %s and %s. Only the first happens." % [Keys.word(code), Keys.LIST.filter(func(z): return z[1] in rivals or z[0] == id)[0][1], Keys.LIST.filter(func(z): return z[1] in rivals or z[0] == id)[1][1]]
			if ask: p.fill(r, Color(0.93, 0.80, 0.47))
			p.box(r, Paper.RED if rivals.size() else Color(Paper.INK, 1.0 if code or ask else 0.4), 2.4 if rivals.size() else 1.3); var fs := 21.0; while Paper.width("helvb", fs, word) > 130.0: word = word.left(-1)
			p.text("helvb" if code else "helv", fs, Vector2(r.position.x, y), word, Paper.RED if rivals.size() else Paper.INK if code or ask else GREY, 1, 138)
			p.hit(r.grow(-7), func(): asking = [id, i]; key_said = ""; main.snd.one("tick", -8); p.turn(), "press", false); if p.over == p.hot.size() - 1 and not ask: p.box(r.grow(3), Paper.RED, 2.0)
	_choose(p, "To crouch", "crouch_hold", ["press once", "hold the key down"], [false, true], 300.0)
	var tell := "Esc: leave it as it is.   Delete: no key." if asking else key_said if key_said else bad; p.text("helvb" if bad and not asking and key_said == "" else "helv", 21, Vector2(74, y_ + 30), tell, Paper.RED if (bad or key_said) and not asking else GREY)
	if tell == "" and Keys.changed().size(): p.link("helv", 21, Vector2(74, y_ + 30), "Put all keys back as they were", func(): main.set_opt("keys", {}), Paper.RED)
	y_ += 42.0
## A key was pressed while the form asked for one.
func answer(code: int) -> void:
	var q := asking; asking = []; key_said = ""
	if code == KEY_ESCAPE: main.paper.turn(); return
	if code in [KEY_DELETE, KEY_BACKSPACE]: Keys.put(q[0], q[1], 0)
	elif not Keys.can_have(code): key_said = "%s is needed for something else." % (Keys.word(code) if Keys.word(code) else "That key"); main.snd.one("tick", -6, 0.7); main.paper.turn(); return
	else: Keys.put(q[0], q[1], code)
	main.set_opt("keys", Keys.changed())

# ------------------------------------------------------------------ the drawer of reports
func reports(p: Paper) -> void:
	var E := GameRules._Endings; var g: GameRules = main.g; var n: int = E.DRAWERS.size(); drawer = wrapi(drawer, 0, n); var name: String = E.DRAWERS[drawer]; var list: Array = E.LIST.filter(func(e): return e.drawer == name); var found: Dictionary = g.save.found; var hinted: Dictionary = g.save.hinted
	p.ground("ledger"); var x := 112.0; var w := 522.0; p.text("timesb", 38, Vector2(x, 106), name); p.text("times", 22, Vector2(x, 106), "%d of %d filed" % [g.found_count(), E.TOTAL], Paper.INK, 2, w); if list and list[0].get("blurb"): p.text("times", 22, Vector2(x, 138), list[0].blurb, GREY)
	var step := 40.0 if list.size() <= 13 else 27.4 if list.size() > 18 else 29.0; var y := 190.0; var fs := 22.0 if step > 35.0 else 21.0
	if step < 40.0: y = 184.0
	for e: Dictionary in list:
		var have: bool = found.has(e.id); p.text("line", 21, Vector2(44, y), "%03d" % e.n, Color(0.30, 0.10, 0.10, 0.9)); var tw: float = Paper.width("pica", fs, e.title) if have else 80.0 + e.title.length() * 8.0; tw = minf(tw, 410.0)
		if have:
			p.text("pica", fs, Vector2(x, y), e.title); if found[e.id] > 1: p.text("line", 21, Vector2(x, y), "x%d" % found[e.id], GREY, 2, w)
		else:
			p.fill(Rect2(x, y - fs * 0.70, tw, fs * 0.94), Color(0.09, 0.085, 0.09)); if hinted.has(e.id): p.hand("h_ines", 26, Vector2(x + tw + 14, y + 1), "hint", Paper.RED)
		p.hit(Rect2(44, y - step * 0.62 + 6, 590, step - 16.0), func(): picked = "" if picked == e.id else e.id; p.turn(), "press", false)
		if picked == e.id: p.ring(Rect2(x, y - fs * 0.72, tw, fs * 0.98), Paper.RED, 2.4)
		elif p.over == p.hot.size() - 1: p.pen(Vector2(x, y + 7), Vector2(x + tw, y + 6), 2.4, Paper.PENCIL)
		y += step
	# what it says about the line that was picked, on a slip clipped over the page
	var r := Rect2(66, 704, 588, 258); p.fill(Rect2(r.position + Vector2(4, 5), r.size), Color(0, 0, 0, 0.25)); p.fill(r, Color(0.86, 0.83, 0.74)); p.box(r, Color(0.55, 0.50, 0.40, 0.6), 1.0); p.words = [name]; var a := Vector2(88, 736); var aw := 548.0
	if picked and E.BY_ID.has(picked) and E.BY_ID[picked].drawer == name:
		var e: Dictionary = E.BY_ID[picked]; p.words[0] = "%03d" % e.n
		if found.has(e.id): p.words = ["%03d  %s" % [e.n, e.title], e.text]; var z := Paper.fit("pica", 23, [e.text], aw, 236, 1.24); p.para("pica", z, a, e.text, aw, 1.24)
		elif hinted.has(e.id): p.words.append(e.hint); p.para("h_ines", Paper.fit("h_ines", 36, [e.hint], aw, 190, 1.16), a + Vector2(0, 8), e.hint, aw, 1.16, Paper.RED)
		elif g.save.hints > 0: var z := p.para("pica", 22, a, "Not filed yet. Somebody in Records could look under the black ink for you.", aw, 1.35); p.link("helvb", 21, Vector2(a.x, z + 26), "Ask them (%d favour%s left)" % [g.save.hints, "" if g.save.hints == 1 else "s"], func(): g.hint(e.id); main.snd.one("scrape", -10); p.turn(), Paper.RED)
		else: p.para("pica", 22, a, "Not filed yet, and Records owe you no favours. Every new report earns one.", aw, 1.35)
	else: p.words = []; p.para("pica", 22, a, "Pick a line. Black ones have not happened yet.", aw, 1.35, GREY)
	p.tab(150, "Close the drawer", func(): main.paper_back()); p.tab(400, "Last one", func(): _drawer(-1)); p.tab(560, "Next drawer", func(): _drawer(1))
func _drawer(d: int) -> void: drawer += d; picked = ""; main.snd.one("drawer", -6); main.paper.turn()

# ------------------------------------------------------------------ what has been found out, in the guard's own hand
## The book itself: notebook.gd. Kept as a page of this file because everything that is held up is.
func journal(p: Paper) -> void: book.main = main; book.draw(p)
func show_journal() -> void: book.main = main; back_to_book = false; book.open(); main.snd.one("paper", -4); main.paper.open(journal, false, true)
func book_key(e: InputEventKey, c: int, act: String) -> bool: return main.paper.draw_page.get_method() == "journal" and book.key(e, c, act)
func put_away() -> void: asking = []; book.shut()
var back_to_book := false ## the drawer of reports was opened out of the journal

# ------------------------------------------------------------------ stopping for a minute
func pause(p: Paper) -> void:
	p.ground("form"); var g: GameRules = main.g; var x := 62.0; var w := 596.0; p.text("helvb", 21, Vector2(x, 70), "FORM B-9"); p.text("helv", 21, Vector2(x, 70), "Shift %d    %s on the clock" % [g.save.runs, g.clock()], Paper.INK, 2, w); p.fill(Rect2(x, 80, w, 3)); p.text("timesb", 46, Vector2(x, 132), "Request for a break"); p.text("times", 22, Vector2(x, 162), "Tick one. The door will wait."); var y := 212.0
	var list := [["Back to work", func(): main.resume()], ["Read my journal", func(): show_journal()], ["Look through the reports", func(): main.show_reports()], ["Adjust something", func(): main.show_settings()], ["Start this shift again", func(): main.begin()], ["Quit", func(): main.quit_job()]]
	for q in list:
		var r := Rect2(x + 4, y - 22, 25, 25); p.box(r, Paper.INK, 1.8); p.text("times", 32, Vector2(x + 50, y), q[0]); p.hit(Rect2(x, y - 27, 50 + Paper.width("times", 32, q[0]), 33), q[1], "press", false)
		if p.over == p.hot.size() - 1: p.tick(r)
		y += 50.0
	p.fill(Rect2(x, y - 20, w, 1.6)); p.text("helvb", 21, Vector2(x, y + 12), "HOW A GUARD IS OPERATED"); y += 28.0
	var keys := [[Keys.walk(), "walk. %s to hurry, %s to crouch" % [Keys.label("run"), Keys.label("crouch")]], ["Mouse", "look, and point the torch"], ["Left button / " + Keys.label("use"), "use what you point at, or hold it"], ["Right button", "lean in, and step back from things"], [Keys.label("torch"), "torch on and off"], ["Wheel / 1-9", "take something out of your pockets"], [Keys.label("self"), "use what you hold on yourself"], [Keys.label("pockets"), "turn out your pockets"], [Keys.label("journal"), "your journal"], [Keys.label("plain"), "the words of a paper in plain type"]]
	var rh := 37.0; p.box(Rect2(x, y, w, rh * keys.size()), Paper.INK, 1.6); p.line(Vector2(x + 180, y), Vector2(x + 180, y + rh * keys.size()), 1.2)
	for i in keys.size():
		var cap: String = keys[i][0]; while Paper.width("helvb", 21, cap) > 164.0: cap = cap.left(-1)
		p.text("helvb", 21, Vector2(x + 12, y + 26), cap); p.text("helv", 21, Vector2(x + 194, y + 26), keys[i][1]); y += rh
		if i < keys.size() - 1: p.line(Vector2(x, y), Vector2(x + w, y), 0.9, Color(0.13, 0.12, 0.13, 0.45))

# ------------------------------------------------------------------ how it ended
func report(p: Paper, e: Dictionary, is_new: bool) -> void:
	var g: GameRules = main.g; var E := GameRules._Endings; var seen := int(maxf(0.0, p.age - 0.45) * 95.0) if not p.dry else -1; p.ground("report"); var x := 66.0; var w := 588.0; p.words = ["%03d  %s" % [e.n, e.title], e.text]
	p.text("helvb", 21, Vector2(x, 82), "THE COMPANY"); p.text("helv", 21, Vector2(x, 82), "Form I-7", Paper.INK, 2, w); p.fill(Rect2(x, 94, w, 3)); p.text("helvcb", 47, Vector2(x, 144), "INCIDENT REPORT"); p.text("line", 34, Vector2(x, 143), "%03d / %d" % [e.n, E.TOTAL], Color(0.55, 0.12, 0.10), 2, w)
	var boxes := [["Desk", "11"], ["Guard", "0417"], ["Shift", str(g.save.runs)], ["Time", g.clock()]]
	for i in 4: var r := Rect2(x + i * w / 4.0, 160, w / 4.0, 68); p.box(r, Paper.INK, 1.4); p.text("helv", 21, r.position + Vector2(8, 24), boxes[i][0]); p.text("typed", 26, r.position + Vector2(18, 56), boxes[i][1], Color(0.14, 0.13, 0.17))
	p.box(Rect2(x, 228, w, 116), Paper.INK, 1.4); p.text("helv", 21, Vector2(x + 8, 252), "Nature of incident"); var fs := Paper.fit("typed", 40, [e.title], w - 40, 76, 1.05); var tr := Paper.rows("typed", fs, e.title, w - 40); for i in tr.size(): p.text("typed", fs, Vector2(x + 20, 309 + (i - (tr.size() - 1) / 2.0) * fs * 1.05), tr[i], Color(0.12, 0.11, 0.15))
	p.box(Rect2(x, 344, w, 442), Paper.INK, 1.4); p.text("helv", 21, Vector2(x + 8, 368), "Account"); var fz := Paper.fit("typed", 27, [e.text], w - 40, 376, 1.42); p.para("typed", fz, Vector2(x + 20, 412), e.text, w - 40, 1.42, Color(0.13, 0.12, 0.16), false, 0.0, seen)
	p.box(Rect2(x, 786, w, 72), Paper.INK, 1.4); p.text("helv", 21, Vector2(x + 8, 812), "Records"); p.text("helvb", 21, Vector2(x + 104, 812), "%d of %d filed" % [g.found_count(), E.TOTAL]); p.text("helv", 21, Vector2(x + 104, 843), "We owe you %d favour%s" % [g.save.hints, "" if g.save.hints == 1 else "s"] if g.save.hints > 0 else "We owe you nothing")
	if p.age > 0.95: var k := clampf((p.age - 0.95) * 7.0, 0, 1); p.stamp(Vector2(486, 842) if is_new else Vector2(470, 842), "FILED" if is_new else "AGAIN", lerpf(72, 42, k), -0.10, Color(Paper.RED, k))
	var y := 906.0; p.link("helvcb", 34, Vector2(x + 4, y + 4), "START AGAIN", func(): main.begin()); p.link("helvb", 22, Vector2(x + 226, y), "See that again", func(): again()); p.link("helvb", 22, Vector2(x + 412, y), "Reports", func(): main.show_reports()); p.link("helvb", 22, Vector2(x + 522, y), "Home", func(): main.go_home())
	p.text("helv", 21, Vector2(x + 4, 954), "R  start again        Esc  home        %s  plain type" % Keys.label("plain"), GREY)
## The last seconds once more. Skipping them again brings the same report.
func again() -> void:
	if main.ending.is_empty() or main.mode != main.CARD: return
	var e: Dictionary = main.ending; main.paper.close(); main.stage.stop(); main.snd.stop_loops(); main.room.again(main.before.room); main.you.cam.global_transform = main.before.cam; main.mode = main.SCENE; main.hover = {}; main.stage.play(e, func(): main._card(e, false)); if e.id == "nothingleft": main.snd.warm = true
