class_name Forms
extends RefCounted
## Everything on paper: the handbook and other things to read, the settings form, the drawer of reports, the report at the end.

const W := 720.0
const H := 1018.0
const M := 62.0
var main: Node ## the game
var page := 0
var drawer := 0
var picked := ""
var sure := 0
var yy := 0.0 ## how far down the form we are; the helpers inside share it

static func _head(p: Paper, form: String, title: String, y := 84.0) -> float:
	p.text("bold", 17, Vector2(M, y - 36), "THE COMPANY", Paper.INK); p.text("body", 17, Vector2(M, y - 36), form, Paper.INK, HORIZONTAL_ALIGNMENT_RIGHT, W - M * 2)
	p.fill(Rect2(M, y - 26, W - M * 2, 4)); var s := 46; while p.width("wide", s, title) > W - M * 2: s -= 1
	p.text("wide", s, Vector2(M, y + s * 0.62), title); return y + s + 14

# ------------------------------------------------------------------ things you find
func read(p: Paper, id: String, doc: Dictionary) -> void:
	var pages: Array = doc.pages; page = clampi(page, 0, pages.size() - 1); var pg: Dictionary = pages[page]; var style: String = pg.get("hand", doc.style); var g: GameRules = main.g
	var y := 120.0
	if style == "plaque":
		p.fill(Rect2(0, 0, W, H), Color(0.36, 0.26, 0.09)); p.box(Rect2(40, 300, W - 80, 380), Color(0.10, 0.07, 0.02), 6); for c in [Vector2(70, 330), Vector2(W - 70, 330), Vector2(70, 650), Vector2(W - 70, 650)]: p.pad.draw_circle(c, 11, Color(0.10, 0.07, 0.02))
		p.para("wide", 40, Vector2(96, 440), "\n".join(pg.p), W - 192, 1.5, Color(0.08, 0.055, 0.01)); _foot(p, pages.size()); return
	var hand := style.begins_with("hand"); var f := style if hand else "body"; var fs: int = {hand1 = 36, hand2 = 54, hand3 = 46, hand4 = 38}.get(style, 27); var col: Color = {hand1 = Color(0.10, 0.12, 0.38), hand2 = Color(0.16, 0.14, 0.14), hand3 = Color(0.35, 0.09, 0.08), hand4 = Color(0.20, 0.22, 0.26)}.get(style, Paper.INK)
	if not hand: y = _head(p, "GUARD COPY" if id == "handbook" else doc.title.to_upper(), pg.get("h", doc.title)) + 44
	elif pg.has("h"): p.text(f, int(fs * 1.2), Vector2(M, y), pg.h, col); y += fs * 1.9
	else: y = 190.0
	if pg.get("rules", false):
		for i in 10:
			var broken: bool = g.state.rules.has(i + 1); p.text("bold", 25, Vector2(M, y), "%d." % (i + 1)); var y2 := p.para("body", 25, Vector2(M + 46, y), GameRules._Texts.RULES[i], W - M * 2 - 46, 1.22)
			if broken: var rows := int(roundf((y2 - y) / 30.5)); for r in rows: p.line(Vector2(M + 40, y - 8 + r * 30.5), Vector2(M + 60 + p.width("body", 25, GameRules._Texts.RULES[i]) * (1.0 / rows), y - 11 + r * 30.5), 3.2, Color(0.20, 0.22, 0.30, 0.8))
			y = y2 + 15
	else:
		for t: String in pg.p: y = p.para(f, fs, Vector2(M, y), t, W - M * 2, 1.32 if hand else 1.36, col) + fs * (0.45 if hand else 0.62)
	if doc.get("art") == "spiral": p.shape([1, 2, 3, 6, 9, 8, 7, 4, 5], Vector2(W / 2, y + 130), 95, Color(0.20, 0.22, 0.26, 0.9))
	if id == "resign": p.text("hand2", 60, Vector2(M + 150, 0), "", col)
	_foot(p, pages.size())
func _foot(p: Paper, n: int) -> void:
	p.link("bold", 22, Vector2(M, H - 44), "PUT IT BACK", func(): main.g.close_read())
	if n < 2: return
	p.text("body", 20, Vector2(M, H - 44), "%d of %d" % [page + 1, n], Paper.INK, HORIZONTAL_ALIGNMENT_CENTER, W - M * 2)
	if page < n - 1: p.link("bold", 22, Vector2(W - M, H - 44), "TURN OVER", func(): turn(1, n), Paper.INK, true)
	if page > 0: p.link("bold", 22, Vector2(W - M, H - 82), "TURN BACK", func(): turn(-1, n), Paper.INK, true)
func turn(d: int, n: int) -> void:
	var q := clampi(page + d, 0, n - 1)
	if q != page: page = q; main.snd.one("paper", -4, randf_range(0.95, 1.1)); main.paper.turn()

## A letter that came through the door.
func letter(p: Paper, m: Dictionary) -> void:
	var y := p.para("hand1", 40, Vector2(M, 190), m.text, W - M * 2, 1.4, Color(0.62, 0.16, 0.30)) + 50
	if m.get("art") == "S": p.shape([3, 2, 1, 4, 5, 6, 9, 8, 7], Vector2(W / 2, y + 150), 100, Color(0.62, 0.16, 0.30))

# ------------------------------------------------------------------ how you like it
func settings(p: Paper) -> void:
	var s: Dictionary = main.sett; yy = _head(p, "FORM G-2", "Request for adjustment") + 40
	var row := func(name: String) -> void: p.text("bold", 23, Vector2(M, yy), name)
	var pick := func(x: float, label: String, on: bool, go: Callable) -> float:
		var r := Rect2(x, yy - 19, 21, 21); p.box(r); if on: p.tick(r)
		p.text("body", 22, Vector2(x + 31, yy), label); var w := 31 + p.width("body", 22, label); p.hit(Rect2(x, yy - 21, w, 27), go); return x + w + 26
	var slide := func(name: String, key: String, lo: float, hi: float) -> void:
		row.call(name); var a := M + 250; var w := W - M - a; var v: float = (float(s[key]) - lo) / (hi - lo); p.line(Vector2(a, yy - 7), Vector2(a + w, yy - 7), 2); for i in 11: p.line(Vector2(a + w * i / 10.0, yy - 13), Vector2(a + w * i / 10.0, yy - 1), 1.5)
		p.pad.draw_polyline(PackedVector2Array([Vector2(a + w * v - 8, yy - 24), Vector2(a + w * v + 2, yy - 1), Vector2(a + w * v + 11, yy - 27)]), Paper.PENCIL, 4.5, true); p.hit(Rect2(a - 4, yy - 24, w + 8, 34), func(k): main.set_opt(key, lo + (hi - lo) * k), "slide", false); yy += 46
	p.para("body", 20, Vector2(M, yy - 14), "I find the working conditions unsatisfactory and ask that they be altered as marked.", W - M * 2, 1.3); yy += 56
	row.call("PICTURE"); var x := M + 170; for i in 4: x = pick.call(x, ["Plain", "Fair", "Good", "Best"][i], s.quality == i, func(): main.set_opt("quality", i))
	yy += 34; p.text("body", 16, Vector2(M + 170, yy), "Plain runs on nearly anything. Best wants a graphics card.", Color(0.09, 0.09, 0.12, 0.75)); yy += 44
	row.call("WINDOW"); x = M + 170; x = pick.call(x, "Whole screen", s.fullscreen, func(): main.set_opt("fullscreen", true)); pick.call(x, "In a frame", not s.fullscreen, func(): main.set_opt("fullscreen", false)); yy += 54
	slide.call("BRIGHTNESS", "bright", 0.6, 1.8); slide.call("SOUND", "volume", 0.0, 1.0); slide.call("MOUSE SPEED", "sens", 0.3, 2.5); slide.call("WIDTH OF VIEW", "fov", 60.0, 95.0); yy += 6
	for q in [["Look up by pulling down", "invert"], ["Words on the screen when somebody speaks", "captions"], ["Keep the picture still when things shake", "calm"]]:
		var r := Rect2(M, yy - 19, 21, 21); p.box(r); if s[q[1]]: p.tick(r)
		p.text("body", 22, Vector2(M + 31, yy), q[0]); p.hit(Rect2(M, yy - 21, 31 + p.width("body", 22, q[0]), 27), func(): main.set_opt(q[1], not s[q[1]])); yy += 40
	yy += 16; p.fill(Rect2(M, yy - 20, W - M * 2, 2)); yy += 14; p.text("bold", 18, Vector2(M, yy), "RECORDS"); yy += 30
	if sure == 0: p.link("body", 22, Vector2(M, yy), "Shred every report and start as a new guard", func(): sure = 1; p.turn(), Paper.RED)
	elif sure == 1: p.text("body", 22, Vector2(M, yy), "All %d of them?" % main.g.found_count()); var q := M + 30 + p.width("body", 22, "All %d of them?" % main.g.found_count()); p.link("bold", 22, Vector2(q, yy), "Shred", func(): sure = 2; main.shred(), Paper.RED); p.link("bold", 22, Vector2(q + 110, yy), "Keep", func(): sure = 0; p.turn())
	else: p.text("body", 22, Vector2(M, yy), "Done. You were never here.")
	p.link("wide", 26, Vector2(W - M, H - 50), "HAND IT IN", func(): main.paper_back(), Paper.INK, true); p.text("hand2", 58, Vector2(M, H - 46), "Guard 0417", Color(0.10, 0.12, 0.38)); p.line(Vector2(M, H - 38), Vector2(M + 230, H - 38), 1.5); p.text("body", 15, Vector2(M, H - 20), "Signature")

# ------------------------------------------------------------------ the drawer of reports
func reports(p: Paper) -> void:
	var E := GameRules._Endings; var g: GameRules = main.g; var n: int = E.DRAWERS.size(); drawer = wrapi(drawer, 0, n); var name: String = E.DRAWERS[drawer]; var list: Array = E.LIST.filter(func(e): return e.drawer == name)
	var y := _head(p, "%d OF %d FILED" % [g.found_count(), E.TOTAL], name) + 24
	if list and list[0].get("blurb"): y = p.para("body", 19, Vector2(M, y), list[0].blurb, W - M * 2, 1.3, Color(0.09, 0.09, 0.12, 0.8)) + 12
	var room_ := H - 330 - y; var step := clampf(room_ / maxf(1.0, list.size()), 27.0, 42.0); var fs := int(clampf(step * 0.62, 18, 24))
	for e: Dictionary in list:
		var found: bool = g.save.found.has(e.id); var r := Rect2(M, y - step * 0.62, W - M * 2, step * 0.86); p.text("type", fs + 4, Vector2(M, y), "%03d" % e.n, Color(0.09, 0.09, 0.12, 0.7))
		if found:
			p.text("bold", fs, Vector2(M + 62, y), e.title); if g.save.found[e.id] > 1: p.text("body", 17, Vector2(M, y), "x%d" % g.save.found[e.id], Color(0.09, 0.09, 0.12, 0.6), HORIZONTAL_ALIGNMENT_RIGHT, W - M * 2)
		else:
			var w: float = 90.0 + fmod(e.n * 37.7, 1.0) * 40 + (e.title.length() * 9.0); p.fill(Rect2(M + 62, y - fs * 0.80, w, fs * 1.02), Color(0.05, 0.05, 0.06)); if g.save.hinted.has(e.id): p.text("hand2", fs + 16, Vector2(M + 78 + w, y + 2), "hint", Paper.RED)
		p.hit(r, func(): picked = "" if picked == e.id else e.id; p.turn(), "press", false)
		if picked == e.id: p.ring(Rect2(M + 58, y - fs * 0.85, p.width("bold", fs, e.title) + 14 if found else 100.0 + e.title.length() * 9.0, fs * 1.1), Paper.RED)
		elif p.over == p.hot.size() - 1: p.line(Vector2(M + 62, y + 7), Vector2(M + 62 + 200, y + 5), 3, Paper.PENCIL)
		y += step
	var by := H - 268; p.fill(Rect2(M, by - 26, W - M * 2, 2))
	if picked and E.BY_ID.has(picked) and E.BY_ID[picked].drawer == name:
		var e: Dictionary = E.BY_ID[picked]
		if g.save.found.has(e.id): var fz := 19; p.para("body", fz, Vector2(M, by + 6), e.text, W - M * 2, 1.27)
		elif g.save.hinted.has(e.id): p.para("hand2", 42, Vector2(M, by + 22), e.hint, W - M * 2, 1.0, Paper.RED)
		elif g.save.hints > 0: p.para("body", 21, Vector2(M, by + 6), "Not filed yet. Somebody in Records could look under the black ink for you.", W - M * 2, 1.3); p.link("bold", 23, Vector2(M, by + 96), "Ask them (%d favour%s left)" % [g.save.hints, "" if g.save.hints == 1 else "s"], func(): g.hint(e.id); main.snd.one("scrape", -10); p.turn(), Paper.RED)
		else: p.para("body", 21, Vector2(M, by + 6), "Not filed yet, and Records owe you no favours. Every new report earns one.", W - M * 2, 1.3)
	else: p.para("body", 20, Vector2(M, by + 6), "Pick a line. Black ones have not happened yet.", W - M * 2, 1.3, Color(0.09, 0.09, 0.12, 0.7))
	p.link("bold", 22, Vector2(M, H - 46), "CLOSE THE DRAWER", func(): main.paper_back())
	p.link("bold", 22, Vector2(W - M, H - 46), "NEXT DRAWER", func(): drawer += 1; picked = ""; main.snd.one("drawer", -6), Paper.INK, true); p.link("bold", 22, Vector2(W - M - 200, H - 46), "LAST ONE", func(): drawer -= 1; picked = ""; main.snd.one("drawer", -6), Paper.INK, true)

# ------------------------------------------------------------------ stopping for a minute
func pause(p: Paper) -> void:
	var y := _head(p, "FORM B-9", "Request for a break") + 70; var g: GameRules = main.g
	for q in [["Back to work", func(): main.resume()], ["Adjust something", func(): main.show_settings()], ["Look through the reports", func(): main.show_reports()], ["Start this shift again", func(): main.begin()], ["Quit", func(): main.quit_job()]]:
		var r := Rect2(M, y - 24, 26, 26); p.box(r, Paper.INK, 2.5); p.text("bold", 32, Vector2(M + 46, y), q[0]); p.hit(Rect2(M, y - 28, 46 + p.width("bold", 32, q[0]), 36), q[1], "press", false)
		if p.over == p.hot.size() - 1: p.tick(r)
		y += 62
	y += 10; p.fill(Rect2(M, y - 26, W - M * 2, 2)); y += 10; p.text("bold", 18, Vector2(M, y), "HOW A GUARD IS OPERATED"); y += 34
	for q in [["W A S D", "walk. Shift to hurry."], ["Mouse", "look, and point the torch"], ["Left button / E", "use what you are pointing at. Hold it for things that want holding."], ["Right button", "lean in. Also steps back from things."], ["F", "torch on and off"], ["Wheel / 1-9", "take something out of your pockets"], ["R", "use what is in your hand on yourself"], ["Tab", "turn out your pockets"]]:
		p.text("bold", 20, Vector2(M, y), q[0]); y = p.para("body", 20, Vector2(M + 190, y), q[1], W - M * 2 - 190, 1.25) + 7
	p.text("body", 20, Vector2(M, H - 46), "Shift %d.  %s on the clock." % [g.save.runs, g.clock()], Color(0.09, 0.09, 0.12, 0.75))

# ------------------------------------------------------------------ how it ended
func report(p: Paper, e: Dictionary, is_new: bool) -> void:
	var g: GameRules = main.g; var s := g.state; var E := GameRules._Endings; var seen := int(maxf(0.0, p.age - 0.45) * 95.0)
	p.text("bold", 17, Vector2(M, 60), "THE COMPANY"); p.text("body", 17, Vector2(M, 60), "%s   Shift %d" % [g.clock(), g.save.runs], Paper.INK, HORIZONTAL_ALIGNMENT_RIGHT, W - M * 2); p.fill(Rect2(M, 72, W - M * 2, 5)); p.text("bold", 25, Vector2(M, 112), "INCIDENT REPORT"); p.text("type", 34, Vector2(M, 113), "No. %03d of %d" % [e.n, E.TOTAL], Paper.INK, HORIZONTAL_ALIGNMENT_RIGHT, W - M * 2)
	var fs := 62; while p.width("wide", fs, e.title) > W - M * 2 and fs > 30: fs -= 2
	var y := 206.0; p.text("wide", fs, Vector2(M, y), e.title); y += 58; p.fill(Rect2(M, y - 34, W - M * 2, 2)); p.para("type", 33, Vector2(M, y + 6), e.text, W - M * 2, 1.13, Color(0.10, 0.10, 0.16), seen)
	if p.age > 0.95: var k := clampf((p.age - 0.95) * 7.0, 0, 1); var sz := int(lerpf(74, 46, k)); p.stamp(Vector2(430, 806) if is_new else Vector2(392, 806), "FILED" if is_new else "AGAIN", sz, -0.16, Color(Paper.RED, k))
	p.fill(Rect2(M, 838, W - M * 2, 2)); p.text("body", 21, Vector2(M, 872), "%d of %d reports filed." % [g.found_count(), E.TOTAL] + (" Records owe you %d favour%s." % [g.save.hints, "" if g.save.hints == 1 else "s"] if g.save.hints > 0 else ""), Color(0.09, 0.09, 0.12, 0.85))
	p.link("wide", 31, Vector2(M, 934), "START AGAIN", func(): main.begin()); p.link("bold", 23, Vector2(M, 984), "Look through the reports", func(): main.show_reports()); p.link("bold", 23, Vector2(W - M, 984), "Go home", func(): main.go_home(), Paper.INK, true)
