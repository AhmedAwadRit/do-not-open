class_name MacStart
## Not every Mac can draw the room the good way. Small Intel chips stay black with it (godotengine/godot, issue 120897), and a card that gives up does so before the menu is there.
## So a Mac of that kind, or one that did not get as far as the menu the last time, starts once more in the plain way (the Compatibility renderer) and keeps to it.
const PLAIN := "user://plain.cfg" ## read by the engine before anything else, see application/config/project_settings_override.macos. Without this file the good way is tried again
const TRYING := "user://starting.txt" ## there from the start until the menu has stood for a while
static var watching := false

## At the very beginning. True: this program is about to end, another one is starting.
static func leave() -> bool:
	var a := OS.get_cmdline_user_args()
	if not OS.has_feature("macos") or a.has("--fresh") or a.has("--good") or a.has("--plain") or RenderingServer.get_current_rendering_method() != "forward_plus": return false
	var card := RenderingServer.get_video_adapter_name()
	if card.containsn("intel"): return _plain("this card does not manage the good way: " + card)
	if FileAccess.file_exists(TRYING): return _plain("the last start did not get as far as the menu: " + card)
	var f := FileAccess.open(TRYING, FileAccess.WRITE); if f: f.store_line(card); f.close()
	watching = true; return false

## Once the menu has stood for a while: is there anything to see?
static func look(vp: Viewport) -> bool:
	if not watching: return false
	watching = false; var im := vp.get_texture().get_image(); var most := 0.0
	if im:
		im.resize(64, 40); for y in 40: for x in 64: most = maxf(most, im.get_pixel(x, y).get_luminance())
	well(); return most < 0.02 and _plain("the menu stayed black")
## Somebody stops it, or everything is fine.
static func well() -> void: watching = false; if FileAccess.file_exists(TRYING): DirAccess.remove_absolute(TRYING)

static func _plain(why: String) -> bool:
	print("Starting again with the plain picture: ", why); well()
	var c := ConfigFile.new(); c.set_value("rendering", "renderer/rendering_method", "gl_compatibility"); if c.save(PLAIN) != OK: return false
	if OS.create_instance(PackedStringArray(["--", "--plain"]) + OS.get_cmdline_user_args()) < 0: return false
	OS.kill(OS.get_process_id()); return true
