extends SceneTree
## Lays out every text in the game on its paper and fails if a line leaves the margins of the sheet, or a caption needs more than two lines.
## bash tools/gd.sh --headless --script res://tests/sheets.gd
## With a screen and out=DIR it also saves the pages as pictures: only=handbook,report q=2
class Hush extends Node: func one(_a, _b = 0, _c = 1.0, _d = null): pass
class Game extends Node:
	const CARD := 5
	const SCENE := 4
	var g: GameRules
	var sett := {}
	var snd := Hush.new()
	var ui: UI
	var paper: Paper
	var stage = null
	var mode := 0
	var ending := {}
	func keep() -> void: pass
	func level_of(_k: String, _q: int) -> int: return 2
var bad := []
var count := 0
var measured := 0
var least := 99.0
var game := Game.new()
var forms := Forms.new()
var paper := Paper.new()
var out := ""
var only := PackedStringArray()

func _initialize() -> void: go.call_deferred()
func _finalize() -> void: if not over: print("STOPPED EARLY after %d pages" % count)
var over := false
func go() -> void:
	var q := 2.0; var t0 := Time.get_ticks_msec(); print("sheets")
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		match a.get_slice("=", 0):
			"out": out = v
			"only": only = v.split(",")
			"q": q = v.to_float()
	game.g = GameRules.new(); game.g.reset(); game.g.start(); game.sett = Store.defaults(); forms.main = game; root.add_child(game); game.add_child(game.snd); var cam := Camera3D.new(); game.add_child(cam); paper.build(cam); game.paper = paper; paper.dry = out == ""; game.ui = UI.new(); game.add_child(game.ui); game.ui.build(); game.ui.options(game.sett)
	paper.visible = true; if out: paper.q = q; paper.vp.size = Vector2i(Paper.PX * q); paper.pad.scale = Vector2(q, q); DirAccess.make_dir_recursive_absolute(out)
	if paper.dry: # a page with one of each fault: the test has to see all of them, or it proves nothing
		await page("bad", func(p): p.ground("form"); p.text("helv", 14, Vector2(100, 200), "small"); p.text("helv", 24, Vector2(600, 300), "much too long for this sheet"); p.text("helv", 24, Vector2(100, 400), "one thing"); p.text("helv", 24, Vector2(120, 406), "another"); p.text("helv", 24, Vector2(100, 600), "hidden"); p.fill(Rect2(90, 580, 60, 30)); p.text("helv", 24, Vector2(100, 700), "struck"); p.line(Vector2(130, 650), Vector2(130, 750)); p.hit(Rect2(700, 500, 90, 30), func(): pass))
		var kinds := 0; for k: String in ["under 14 px", "at 600 300", "one text on another", "off the sheet", "is covered", "a line runs"]: if bad.any(func(b): return b.contains(k)): kinds += 1
		if kinds == 6 and bad.size() == 6: bad = []; print("the bad page was caught, 6 faults of 6")
		else: bad.append("THE TEST IS BLIND: %d faults of 6" % kinds)
		measured = 0; least = 99.0
	# what is found
	var docs := {}; docs.merge(GameRules._Texts.DOCS); docs.merge(Documents.DOCS)
	for id: String in docs:
		var doc: Dictionary = game.g.doc(id); for i in doc.pages.size(): await page("%s_%d" % [id, i + 1], func(p): forms.page = i; forms.read(p, id, doc))
	for i in 10: game.g.state.rules[i + 1] = true
	await page("handbook_crossed", func(p): forms.page = 2; forms.read(p, "handbook", game.g.doc("handbook")))
	for m: Dictionary in letters(): await page("letter_" + str(count), func(p): forms.letter(p, m))
	print("documents %d ms" % (Time.get_ticks_msec() - t0))
	# forms
	for i in Forms.PARTS.size(): await page("settings_%d" % i, func(p): forms.part = i; forms.settings(p))
	Keys.put("journal", 0, KEY_E); forms.asking = ["pause", 0]; await page("keys_asked", func(p): forms.part = 5; forms.settings(p)); forms.asking = []; await page("keys_twice", func(p): forms.part = 5; forms.settings(p)); Keys.take({}); forms.sure = 3; await page("clear", func(p): forms.part = 4; forms.settings(p)); forms.sure = 4; await page("cleared", func(p): forms.part = 4; forms.settings(p))
	await page("shred", func(p): forms.part = 4; forms.sure = 1; forms.settings(p)); forms.sure = 0; await page("pause", forms.pause)
	await book()
	# every ending: the report, and its line in the drawer in all four states
	var E := GameRules._Endings
	for n in E.DRAWERS.size(): await page("drawer_%d_black" % n, func(p): forms.drawer = n; forms.reports(p))
	for e: Dictionary in E.LIST: await page("report_" + e.id, func(p): p.age = 60.0; forms.report(p, e, true)); forms.drawer = E.DRAWERS.find(e.drawer); forms.picked = e.id; await page("ask_" + e.id, forms.reports); game.g.save.hinted[e.id] = true; await page("hint_" + e.id, forms.reports); game.g.save.found[e.id] = 12; await page("filed_" + e.id, forms.reports)
	print("reports %d ms" % (Time.get_ticks_msec() - t0))
	if paper.dry: speech()
	print("speech %d ms" % (Time.get_ticks_msec() - t0)); over = true; print("%s  %d pages, %d lines out of place; %d pieces of text measured, the smallest %.1f" % ["FAIL" if bad.size() else "PASS", count, bad.size(), measured, least]); for b: String in bad: print("  ", b)
	for i in 3: await process_frame
	quit(1 if bad.size() else 0)

## The journal: with nothing in it, after a few nights, after a whole career, with the back of it written full. Every part, every page.
func book() -> void:
	paper.as_book = true; paper.px = Vector2(Paper.BOOK); paper.board.visible = false; paper.book.visible = true; var b := forms.book; b.main = game; var ends: Array = GameRules._Endings.LIST.filter(func(e): return e.id != "nothingleft"); var g := GameRules.new({}, true); var was := game.g; game.g = g; var done := 0
	g.now = func(): return {year = 2026, hour = 14, minute = 37}
	for stage: Array in [["empty", 0], ["few", 9], ["many", 80], ["all", ends.size()]]:
		while done < stage[1]: Walkthroughs.play(ends[done].id, g); done += 1
		for x: String in GameRules._Journal.LEADS: if not g.save.found.has(x) and stage[0] == "many": g.save.seen["lead_" + x] = 1
		if stage[0] == "all": g.save.own_notes = "The knocks come at twenty past, Wednesdays excepted. ".repeat(76).left(Notebook.MOST)
		b.open(); b.shut(); b.open(); g.save.read_upto = maxi(0, g.save.seen.size() - 6)
		for i in range(-1, b.parts().size()):
			for sp in b._spreads(i): b.part = i; b.spread = sp; await page("journal_%s_%d_%d" % [stage[0], i + 1, sp + 1], forms.journal)
		b.shut()
	game.g = was; paper.as_book = false; paper.px = Paper.PX; paper.board.visible = true; paper.book.visible = false; paper.safe = Rect2(0, 0, 720, 1018)
func letters() -> Array:
	var all := []
	for k: String in GameRules._Texts.LETTERS: var v = GameRules._Texts.LETTERS[k]; all.append(v if v is Dictionary else {text = v})
	return all
func page(name: String, draw: Callable) -> void:
	count += 1; paper.least = 99.0; paper.spills = []; paper.draw_page = draw; paper.hot = []
	if paper.dry: draw.call(paper)
	elif only.is_empty() or Array(only).any(func(o): return name.begins_with(o)): paper.pad.queue_redraw(); paper.vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw; var im := paper.vp.get_texture().get_image(); im.save_png(out + "/" + name + ".png")
	for s: String in paper.spills: bad.append(name + "  " + s)
	for s: String in paper.small: bad.append(name + "  under 14 px at 720p: " + s)
	if not (paper.halves[0] if paper.as_book else paper.page_mesh).is_visible_in_tree(): bad.append(name + "  the sheet itself is not there")
	for m: Array in paper.marks:
		var r: Rect2 = (m[1] as Rect2).grow_individual(-2, -3, -2, -3)
		if not m[2]: for l: Array in paper.ruled: if r.intersects(Rect2(l[0], Vector2.ZERO).expand(l[1]).grow(0.4)): bad.append("%s  a line runs through \"%s\"" % [name, m[0]]); break
	measured += paper.marks.size(); least = minf(least, paper.least)
	for i in paper.marks.size():
		for j in i:
			var a: Array = paper.marks[i]; var b: Array = paper.marks[j]; if a[0] != b[0] and (a[1] as Rect2).grow(-1.5).intersects((b[1] as Rect2).grow(-1.5)): bad.append("%s  one text on another: \"%s\" and \"%s\"" % [name, a[0], b[0]])
	for h: Dictionary in paper.hot: if not Rect2(-14, 0, paper.px.x + 28, 1019).encloses(h.rect): bad.append("%s  a place to press is off the sheet: %s" % [name, h.rect])

## All that anybody says, at every size of letter: never more than two rows, never wider than the glass.
func speech() -> void:
	var texts := {}; var re := RegEx.create_from_string("\"((?:[^\"\\\\\n\t]|\\\\.){12,})\"")
	for f in ["game", "texts", "world", "panels", "documents", "machine", "terminal", "phone"]:
		var path := "res://core/%s.gd" % f; if not FileAccess.file_exists(path): continue
		for m in re.search_all(FileAccess.get_file_as_string(path)): texts[m.get_string(1).c_unescape()] = true
	for size in 4:
		game.ui.sett.cap_size = size
		for shape: Vector2 in [Vector2(1920, 1080), Vector2(1440, 1080), Vector2(3072, 1920)]:
			game.ui.cap.set_anchors_preset(Control.PRESET_TOP_LEFT); game.ui.cap.size = shape; var px := game.ui.cap_px(); var room := game.ui.room_for_words()
			for t: String in texts: for p: String in game.ui.pages(t, px, room): if game.ui.rows(p, px, room).is_empty(): bad.append("caption does not fit at size %d on %d: %s" % [size, shape.x, p])
	count += texts.size()
