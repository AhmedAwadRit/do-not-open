class_name TexSize
extends RefCounted
## The level of "textures" as memory, not only as sharpness. The sheets of the room are 4096 or 2048 wide; a small card keeps a smaller copy of them.
## A compressed picture carries its smaller sizes behind the large one, so nothing is calculated: the large part is left out. Going up again reads the file once more.
## Sheets with letters on them keep twice as much as the others.

const SURFACE := [1024, 2048, 8192, 8192] ## Low, Medium, High, Ultra
const PRINT := [2048, 4096, 8192, 8192]
const DIRS := ["res://assets/tex/", "res://assets/models/people/"]
static var kept := {} ## path -> widest side now in memory

static func keep(level: int) -> void:
	if RenderingServer.get_rendering_device() == null: return # the plain renderer and tests without a picture
	for d: String in DIRS:
		for f in ResourceLoader.list_directory(d):
			if f.get_extension() not in ["png", "jpg", "webp"] or not ResourceLoader.has_cached(d + f): continue
			var t := load(d + f) as CompressedTexture2D
			if t: _one(d + f, t, (PRINT if f.begins_with("pr_") or f.begins_with("print") or f.begins_with("uv") or f.begins_with("S_") else SURFACE)[level])

static func _one(path: String, t: CompressedTexture2D, most: int) -> void:
	var full := maxi(t.get_width(), t.get_height()); var want := mini(full, most)
	if kept.get(path, full) == want: return
	if kept.has(path): t.load(t.load_path) # whole again, then cut to the size wanted now
	kept[path] = want
	if want == full: kept.erase(path); return
	var im := t.get_image()
	if im == null or not im.has_mipmaps(): kept.erase(path); return
	var skip := 0; var w := im.get_width(); var h := im.get_height()
	while maxi(w, h) > want and mini(w, h) > 8: w >>= 1; h >>= 1; skip += 1
	var small := Image.create_from_data(w, h, true, im.get_format(), im.get_data().slice(im.get_mipmap_offset(skip)))
	if small == null or small.is_empty(): kept.erase(path); return
	var r := RenderingServer.texture_2d_create(small); RenderingServer.texture_replace(t.get_rid(), r)
