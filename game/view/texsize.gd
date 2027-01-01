class_name TexSize
extends RefCounted
## What the game asks of the graphics card's memory: how large the pictures are there, and how many pieces of memory there are.
## The sheets of the room are 4096 or 2048 wide; a small card keeps a smaller copy of them.
## A compressed picture carries its smaller sizes behind the large one in its file, so nothing is calculated and the large part is never read. Going up again reads the file once more.
## Sheets with letters on them keep twice as much as the others.
##
## Why the pieces count: a driver gives a program 4096 pieces of memory. As long as the card has room, many meshes share one piece. On a card whose own memory is full, as in most laptops without
## a separate card, every mesh and picture gets a piece of its own, and with the 4097th the game died in the menu or some minutes later (3.0.0, 1 January 2027). tools/smallcard.sh shows it on any PC.

const SURFACE := [1024, 2048, 8192, 8192] ## Low, Medium, High, Ultra
const PRINT := [2048, 4096, 8192, 8192]
const DIRS := ["res://assets/tex/", "res://assets/models/people/"]
static var kept := {} ## path -> widest side now in memory, where that is less than the file has
static var ours := {} ## path -> the picture, so that it stays and everybody who loads that file gets this one
static var held := [] ## keeps the pieces for small things open, see reserve

## New shared pieces are opened only while the card has room. So enough of them are opened before the first picture is there: for things up to 4 KB, which the engine keeps in pieces of their own kind,
## and for the meshes. The pictures come next and take pieces for themselves; then release() gives the meshes their room back, and one crumb in each part keeps it open.
static func reserve(small := 24, meshes := 176) -> void:
	var rd := RenderingServer.get_rendering_device()
	if rd == null or held: return
	_hold(rd, small * 256, 4096, 128); for i in meshes * 4: waiting.append(rd.vertex_buffer_create(262144))
static var waiting: Array[RID] = []
static func release() -> void:
	var rd := RenderingServer.get_rendering_device(); if rd == null: return
	for i in waiting.size():
		if i % 16 == 0: held.append(waiting[i])
		else: rd.free_rid(waiting[i])
	waiting.clear()
static func _hold(rd: RenderingDevice, n: int, size: int, every: int) -> void:
	var all: Array[RID] = []; for i in n: all.append(rd.vertex_buffer_create(size))
	for i in all.size():
		if i % every == 0: held.append(all[i])
		else: rd.free_rid(all[i])

## At the end.
static func drop() -> void:
	var rd := RenderingServer.get_rendering_device(); ours.clear(); kept.clear()
	if rd: for r: RID in held + waiting: rd.free_rid(r)
	held.clear(); waiting.clear()

static func most(path: String, level: int) -> int:
	var f := path.get_file(); return (PRINT if f.begins_with("pr_") or f.begins_with("print") or f.begins_with("uv") or f.begins_with("S_") else SURFACE)[level]
static func _all() -> Array[String]:
	var out: Array[String] = []
	for d: String in DIRS: for f in ResourceLoader.list_directory(d): if f.get_extension() in ["png", "jpg", "webp"]: out.append(d + f)
	return out

## Before anything is built: every picture comes in as large as the level wants it, so that a small card never has to hold the large ones at all.
static func ahead(level: int, tree: SceneTree) -> void:
	if RenderingServer.get_rendering_device() == null or DisplayServer.get_name() == "headless": return
	var t0 := Time.get_ticks_msec()
	for p in _all():
		if ResourceLoader.has_cached(p): continue
		var im := read(p, most(p, level)); if im == null: continue
		var t := ImageTexture.create_from_image(im); t.take_over_path(p); ours[p] = t; kept[p] = maxi(im.get_width(), im.get_height())
		if Time.get_ticks_msec() - t0 > 60: await tree.process_frame; t0 = Time.get_ticks_msec()

## Another level while the game runs. The old pictures leave the card two or three pictures later, so they are changed a few at a time: all at once the card held both, 2.5 GB.
static var turn := 0
static func keep(level: int, tree: SceneTree) -> void:
	if RenderingServer.get_rendering_device() == null: return # the plain renderer and tests without a picture
	turn += 1; var mine := turn; var moved := 0
	for p in _all():
		if not ResourceLoader.has_cached(p): continue
		var t := load(p) as Texture2D
		if t: moved += _one(p, t, most(p, level))
		if moved > 64 << 20:
			moved = 0; await tree.process_frame
			if turn != mine: return # somebody has chosen yet another level

## Gives back how many bytes went to the card.
static func _one(path: String, t: Texture2D, widest: int) -> int:
	var now: int = kept.get(path, maxi(t.get_width(), t.get_height()))
	if now == widest or now < widest and not kept.has(path): return 0 # all there is
	var im := read(path, widest)
	if im == null: return 0
	var w := maxi(im.get_width(), im.get_height())
	if w == now: return 0
	kept[path] = w
	if t is ImageTexture: t.set_image(im)
	else: RenderingServer.texture_replace(t.get_rid(), RenderingServer.texture_2d_create(im))
	return im.get_data_size()

## A picture from its finished file, no wider than `widest`, with all its smaller sizes.
static func read(path: String, widest: int) -> Image:
	var c := ConfigFile.new(); var at := ""
	if c.load(path + ".import") != OK: return null
	for k in c.get_section_keys("remap"): if k.begins_with("path"): at = c.get_value("remap", k)
	var f := FileAccess.open(at, FileAccess.READ) if at else null
	if f == null or f.get_length() < 60 or f.get_32() != 0x32545347: return null # "GST2"
	f.seek(36); if f.get_32() != 0: return null
	var w := f.get_16(); var h := f.get_16(); f.get_32(); var kind := f.get_32(); var from := 52
	if kind < Image.FORMAT_DXT1 or kind > Image.FORMAT_BPTC_RGBA: return null
	while maxi(w, h) > widest and mini(w, h) > 8: from += _bytes(w, h, kind); w >>= 1; h >>= 1
	var need := 0; var x := w; var y := h
	while true:
		need += _bytes(x, y, kind)
		if x == 1 and y == 1: break
		x = maxi(x >> 1, 1); y = maxi(y >> 1, 1)
	if f.get_length() - from != need: return null
	f.seek(from); return Image.create_from_data(w, h, true, kind, f.get_buffer(need))
static func _bytes(w: int, h: int, kind: int) -> int: return maxi((w + 3) >> 2, 1) * maxi((h + 3) >> 2, 1) * (8 if kind in [Image.FORMAT_DXT1, Image.FORMAT_RGTC_R] else 16)
