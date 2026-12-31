class_name Pace
extends "res://core/spots.gd"
## How a night breathes. World keeps the appointments (one, two, three, four, five, six o'clock); this keeps the time in between.
## Nothing here opens, closes or solves anything, and nothing here is needed: a night without it is the same night, only less sure of itself.
## docs/production/PACING.md says what a first, a third and a tenth night should feel like, and what is quiet on purpose.
##
## calm(g)     is this a moment in which something small would be noticed
## plan(g)     drawn when the night begins, seeded like Quiet, so the same save gives the same night
## tick(g)     hushes and the knock that comes first
## alter(...)  papers that are not quite what they were: a line more or a line less, never a clue

const APPOINTMENTS := [60, 120, 180, 225, 240, 300, 360]
const BEFORE := 7.0 ## minutes of the night. Nothing small happens this close to something large
const AFTER := 5.0
const SILENCE := 12.0 ## seconds since anybody spoke

## What Control says instead of the line about the handbook, when it has heard about last night. By ending, or else by drawer.
const OPENING := {
	"stolefish": "There is a new fish. It is called Gerald.",
	"stolecat": "The cat came back by itself. Please don't bring it up.",
	"asleep": "The chair has been made less comfortable.",
	"looting": "There is new glass in the vending machine. It is the same thickness.",
	"coat": "You may keep your coat on, if it saves time.",
	"exemplary": "Somebody asked for you again. We didn't know there was a form for that.",
	"hideseek": "The locker has been emptied. There was somebody else's sandwich in it.",
	"The Shift": "You left on time. It was noticed. There is a handbook on the desk.",
	"The Keypad": "The keypad has been wiped. Please don't ask what off.",
	"The Locks": "The door is shut again. We didn't shut it.",
	"The Buttons": "The button has been put back up. It took two of us.",
	"The Telephone": "The telephone has been wiped. If it rings, it is for you.",
	"The Machines": "Everything has been rewound. That wasn't us either.",
	"Through the Slot": "The letterbox is for letters. Nobody here has ever sent one.",
	"Damage to Property": "The room has been put back as it was. We had a photograph.",
	"Around the Room": "There was a complaint about last night. It didn't come from upstairs.",
	"The Console": "The desk has been switched off and on again. It says it feels better.",
	"Outside the Room": "You were very quiet last night. It was noticed.",
}

## The row that turns up under the other complaints. Complaint, dash, reply.
const COMPLAINT := {
	"The Shift": "The guard on nights left on time. — Please see that it does not become a habit.",
	"The Keypad": "The keypad beeps when nobody is there. — Somebody is there.",
	"The Locks": "The door was open. — It was not. Please stop asking.",
	"The Buttons": "Somebody pressed it. — Everybody presses it.",
	"The Telephone": "The line was engaged all night. — It was for them.",
	"The Machines": "The radio was left on. — We know. We listened.",
	"Through the Slot": "There is a draught from the letterbox. — That is not a draught.",
	"Damage to Property": "The guard on nights breaks things. — They are the same things every night. It is fine.",
	"Around the Room": "The chair was facing the door again. — It likes to be ready.",
	"The Console": "The desk was still warm in the morning. — It was not the desk.",
	"Outside the Room": "The guard on nights did nothing at all. — That is the job.",
}


static func plan(g) -> void:
	if not g.panels:
		return
	var s: Dictionary = g.state
	var night: int = g.save.runs
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([night, g.save.found.size(), "pace"])
	# The air stops before the first knocking, on every night. After that it cannot be relied on.
	var hush: Array = [117.5]
	if night >= 2 and rng.randf() < 0.5:
		hush.append(297.5)
	if night >= 3 and rng.randf() < 0.4: # and then nothing comes
		hush.append(rng.randf_range(75.0, 105.0) if rng.randf() < 0.5 else rng.randf_range(195.0, 215.0))
	s.pace.hush = hush
	s.pace.early = night >= 4 and rng.randf() < 0.35
	if night >= 2 and rng.randf() < 0.7:
		s.pace.opening = _about(g, last(g), OPENING)
		if s.pace.opening == g.save.opening:
			s.pace.opening = "" # not twice running
	g.save.opening = s.pace.opening
	# Whoever is on the other side remembers that you wrote.
	if night >= 2 and drawer(g, last(g)) == "Through the Slot":
		s.next_letter.at = 9.0


static func last(g) -> String:
	return g.save.last[0] if g.save.last else ""


static func drawer(g, id: String) -> String:
	var all: Dictionary = g._Endings.BY_ID
	return all[id].drawer if all.has(id) else ""


static func _about(g, id: String, lines: Dictionary) -> String:
	return lines.get(id, lines.get(drawer(g, id), ""))


## Nobody is talking, nothing is about to happen and nothing just did.
static func calm(g) -> bool:
	var s: Dictionary = g.state
	if s.slow > 0.0 or s.ring != null or s.cd != null or s.alarm or s.kettle.boil > 0.0 or s.shift_over or s.real - s.said_at < SILENCE:
		return false
	for at: int in APPOINTMENTS:
		if s.t > at - BEFORE and s.t < at + AFTER:
			return false
	return true


static func tick(g) -> void:
	var s: Dictionary = g.state
	for at: float in s.pace.hush:
		if s.t >= at:
			s.pace.hush.erase(at)
			if s.t < at + 3.0: # not if the time went by while nobody was looking
				g.effect("hush", 7.0)
			return
	# One knock, at the height of your hand, before you have lifted it. After two, when it is known to knock.
	if s.pace.early and s.t > 130.0 and s.t < 290.0 and s.gaze_at == "door" and s.gaze > 1.5 and s.knocks.is_empty() and calm(g):
		s.pace.early = false
		g.sound("knock")
		g.effect("doorknocks", [1])


## The same paper, on another night. Clues stay as they are; see _check_pace in the tests.
static func alter(g, id: String, doc: Dictionary) -> Dictionary:
	if not g.panels:
		return doc
	var night: int = g.save.runs
	var was := last(g)
	match id:
		"card":
			if g.state.reads.get("card", 0) >= 2:
				return _with(doc, 1, "Inside there is a thin pencil line, as if to sign on. It was blank before.")
		"cards":
			if night >= 4:
				return _with(doc, -1, doc.pages[0].p[-1] + " 0417 is the softest card in the rack, and it was new last night.")
		"binder_81":
			if night >= 2 and was != "":
				var opened: bool = drawer(g, was) in ["The Keypad", "The Locks"]
				return _with(doc, 99, "Last night. Opened from this side. Closed from the other." if opened else "Last night. Not opened. It has been noted that it was not opened.")
		"binder_complaints":
			if night >= 3 and COMPLAINT.has(drawer(g, was)):
				return _with(doc, 99, COMPLAINT[drawer(g, was)])
	return doc


## A copy with line i of the first page changed, or a line more at the end.
static func _with(doc: Dictionary, i: int, line: String) -> Dictionary:
	var out: Dictionary = doc.duplicate(true)
	var p: Array = out.pages[0].p
	if i >= p.size():
		p.append(line)
	else:
		p[i] = line
	return out
