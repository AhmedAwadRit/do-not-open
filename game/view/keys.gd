class_name Keys
extends RefCounted
## Which key does what. The game, the help on the glass and the settings all ask here, so a key that was changed is changed everywhere.
## A code is a physical key, or minus the number of a mouse button (the wheel button and the two at the side). 0: nothing.
## The left button always uses, the right one always leans in, Esc always stops: those three cannot be lost.

const LIST := [
	["forward", "Walk on", [KEY_W, KEY_UP]], ["back", "Walk back", [KEY_S, KEY_DOWN]], ["left", "Step left", [KEY_A, KEY_LEFT]], ["right", "Step right", [KEY_D, KEY_RIGHT]],
	["run", "Hurry", [KEY_SHIFT, 0]], ["crouch", "Crouch", [KEY_C, KEY_CTRL]], ["use", "Use, or pick up", [KEY_E, 0]], ["lean", "Lean in", [0, 0]], ["torch", "Torch", [KEY_F, 0]],
	["journal", "Journal", [KEY_J, KEY_N]], ["pockets", "Turn out your pockets", [KEY_TAB, 0]], ["next", "Next thing in hand", [KEY_Q, 0]], ["self", "Use it on yourself", [KEY_R, 0]], ["plain", "Paper in plain type", [KEY_T, 0]], ["pause", "Stop for a minute", [KEY_P, 0]]]
const WALK := ["forward", "back", "left", "right"]
const FIXED := [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_BACKSPACE, KEY_F11, KEY_META, KEY_ALT] ## and every figure: they type on the keypad and take things out of your pockets
const SHORT := {KEY_CTRL: "Ctrl", KEY_SHIFT: "Shift", KEY_TAB: "Tab", KEY_ESCAPE: "Esc", KEY_SPACE: "Space", KEY_UP: "Up", KEY_DOWN: "Down", KEY_LEFT: "Left", KEY_RIGHT: "Right", KEY_CAPSLOCK: "Caps", KEY_PAGEUP: "Page up", KEY_PAGEDOWN: "Page down", KEY_INSERT: "Ins", KEY_DELETE: "Del",
	-3: "Wheel button", -8: "Side button 1", -9: "Side button 2"}

static var mac := OS.has_feature("macos") ## Cmd belongs to the system there
static var now := standard() ## id -> [key, another key]

static func standard() -> Dictionary:
	var d := {}; for q: Array in LIST: d[q[0]] = (q[2] as Array).duplicate()
	if mac: d.crouch[1] = 0 # on a Mac, Ctrl and a click is the right button
	return d
## What a save says, on top of what is usual. Only what was changed is kept in the file.
static func take(from: Variant) -> void:
	now = standard()
	if from is Dictionary:
		for id: String in from: if now.has(id) and from[id] is Array and from[id].size() == 2: now[id] = [int(from[id][0]), int(from[id][1])]
	_walking()
static func changed() -> Dictionary:
	var std := standard(); var d := {}; for id: String in now: if now[id] != std[id]: d[id] = now[id].duplicate()
	return d
static func put(id: String, slot: int, code: int) -> void:
	now[id][slot] = code; if now[id][1 - slot] == code: now[id][1 - slot] = 0
	_walking()
static func can_have(code: int) -> bool: return code != 0 and code not in FIXED and not (code >= KEY_0 and code <= KEY_9) and not (code >= KEY_KP_0 and code <= KEY_KP_9)
## The first thing this key does, or "".
static func of(code: int) -> String:
	if code != 0:
		for q: Array in LIST: if code in now[q[0]]: return q[0]
	return ""
## Everything that wants the same key as this one.
static func rivals(id: String, slot: int) -> Array: var c: int = now[id][slot]; return [] if c == 0 else LIST.filter(func(q): return q[0] != id and c in now[q[0]]).map(func(q): return q[1])
static func held(id: String) -> bool:
	for c: int in now[id]:
		if c > 0 and Input.is_physical_key_pressed(c) or c < 0 and Input.is_mouse_button_pressed(-c): return true
	return false
static func word(code: int) -> String:
	if code == 0: return ""
	if SHORT.has(code): return SHORT[code]
	if code < 0: return "Button %d" % -code
	var shown := code; if DisplayServer.get_name() != "headless": var k := DisplayServer.keyboard_get_keycode_from_physical(code as Key); shown = k if k != 0 else code # what is printed on the key where this keyboard was made
	return OS.get_keycode_string(shown)
static func label(id: String) -> String: var a: Array = now[id]; return word(a[0] if a[0] else a[1])
static func walk() -> String: return " ".join(WALK.map(func(id): return label(id)))
## The walking itself is read by the engine's own list (player.gd): it is kept the same as this one.
static func _walking() -> void:
	for id: String in WALK + ["run"]:
		if not InputMap.has_action(id): InputMap.add_action(id)
		InputMap.action_erase_events(id)
		for c: int in now[id]:
			if c > 0: var e := InputEventKey.new(); e.physical_keycode = c as Key; InputMap.action_add_event(id, e)
			elif c < 0: var e := InputEventMouseButton.new(); e.button_index = -c as MouseButton; InputMap.action_add_event(id, e)
