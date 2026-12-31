extends SceneTree
## A save written by version 2.0.1 must open in this one, with everything in it. bash tools/gd.sh --headless --script res://tests/oldsave.gd
const Rules := preload("res://core/game.gd")
const Book := preload("res://core/endings.gd")
func _init() -> void:
	var bad := 0
	var found := {}; for i in 40: found[Book.LIST[i * 3].id] = 1 + i % 3
	var old := {found = found, runs = 57, hints = 2, hinted = {factory = true}, last = ["factory", "smile"], seen_intro = true}
	var text := JSON.stringify({save = old, set = {quality = 1, fullscreen = false, vsync = true, fps = 60, sens = 1.4, invert = true, volume = 0.5, fov = 80, captions = false}})
	var d: Dictionary = JSON.parse_string(text)
	var g = Rules.new(d.save, Rules.new({}).panels); g.start(); g.tick(30.0)
	for id: String in found: if int(g.save.found.get(id, 0)) != found[id]: bad += 1; print("lost ", id)
	for q: Array in [["runs", 58], ["hints", 2]]: if int(g.save[q[0]]) != q[1]: bad += 1; print("wrong ", q[0], " ", g.save[q[0]])
	if not g.save.hinted.has("factory"): bad += 1; print("lost a hint")
	var before: int = g.found_count(); g.end("wetpaint"); if g.found_count() < before: bad += 1; print("count went down")
	var again = Rules.new(JSON.parse_string(JSON.stringify(g.save))); if again.found_count() != g.found_count(): bad += 1; print("does not survive a second save")
	var s: Dictionary = Store.defaults(); s.merge(d.set, true); for k: String in ["light", "ao", "aa", "torch", "fx", "v_voice", "cap_size"]: if not s.has(k): bad += 1; print("no default for ", k)
	# settings: the three old sizes of letters become four, what the player chose stays, nothing is changed a second time
	for q: Array in [[0, 1], [1, 1], [2, 3]]:
		var t: Dictionary = Store.tidy(JSON.parse_string(JSON.stringify({cap_size = q[0], sens = 1.4, taught = {use = 9}}))); if t.cap_size != q[1] or t.sens != 1.4 or t.taught.use != 9: bad += 1; print("size ", q[0], " became ", t.cap_size)
		if Store.tidy(JSON.parse_string(JSON.stringify(t))).cap_size != q[1]: bad += 1; print("changed twice")
	var k: Dictionary = Store.tidy(d.set); for q: Array in [["pt_size", 1.0], ["cross", true], ["crouch_hold", false], ["keys", {}], ["captions", false], ["fps", 60]]: if k.get(q[0]) != q[1]: bad += 1; print("setting ", q[0], " ", k.get(q[0]))
	Keys.take(JSON.parse_string(JSON.stringify({torch = [KEY_G, 0], crouch = [KEY_G, -8], nonsense = [1, 2]}))); if Keys.now.torch != [KEY_G, 0] or Keys.of(-8) != "crouch" or Keys.rivals("torch", 0).is_empty() or Keys.of(KEY_F) != "" or Keys.now.has("nonsense"): bad += 1; print("keys ", Keys.now)
	Keys.take({}); if Keys.changed().size(): bad += 1; print("keys do not go back")
	print("OLD SAVE %s  %d endings kept" % ["PASS" if bad == 0 else "FAIL", g.found_count()]); quit(bad)
