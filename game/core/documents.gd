class_name Documents
extends RefCounted
## Reading matter that came with the covers. Same form as Texts.DOCS; Texts keeps everything the first game had.
## art: "smile" and "door" are seven-by-seven pictures (Codes.PICTURES) for the view to draw in pencil.

const DOCS := {
	phonecard = {
		title = "Card under the telephone", style = "print",
		pages = [{h = "Internal", p = [
			"0 — Operator. You will be held.",
			"101 — Control. For instructions, if any.",
			"118 — Works. Covers, catches, hinges. One a night.",
			"123 — The time.",
			"250 — Stores. State the form.",
			"304 — You.",
			"404 — Personnel. Grievances. (Department not found.)",
			"418 — Your relief.",
			"One more line is crossed out so hard that the card has torn.",
		]}],
	},
	alterations = {
		title = "Alterations to Desk 11", style = "print",
		pages = [{h = "Alterations to Desk 11", p = [
			"1961. Desk delivered. Everything on it in plain sight.",
			"1977. Last year in which that was so.",
			"1978. Covers fitted, after the guard on nights drew a face on the lamps. Guards had begun to try things.",
			"A desk with nothing on it is a desk nobody presses. Each cover opens for a good reason. No guard should have more than one good reason in a night.",
			"Modules twelve and thirteen were never fitted. Do not look for them.",
		]}],
	},
	yearslip = {
		title = "Slip of paper", style = "hand1",
		pages = [{p = [
			"counter checked, all in order:",
			"1900 — solid",
			"1960 — early",
			"2000 — goes round",
			"2099 — quiet",
			"the clock on whoever's desk you're really sitting at — do not check",
			"put it back to 87 when you've finished.",
		]}],
	},
	cards = {
		title = "Punch cards", style = "form",
		pages = [{h = "Desk 11, nights", p = [
			"0413  IN 00:00  OUT",
			"0414  IN 00:00  OUT",
			"0415  IN 00:00  OUT",
			"0416  IN 00:00  OUT",
			"0417  IN  OUT",
			"0418  IN 06:00  OUT 06:00",
			"0418 is not here yet. The holes have been cut already, and both are the same hole.",
		]}],
	},
	calendar = {
		title = "Calendar", style = "print",
		pages = [{h = "December 1987", p = [
			"The days are crossed off up to the 21st, all with the same pen and, by the look of it, all on the same day.",
		]}],
	},
	binder_61 = {
		title = "DOOR, 1961–70", style = "form",
		pages = [{h = "Door, 1961–70", p = [
			"1961. Plaque put up beside it.",
			"1964. Opened. The page about it has been cut out with a ruler and a great deal of care.",
			"1965 to 1970. Nothing. In different handwriting each year, but the same nothing.",
		]}],
	},
	binder_71 = {
		title = "DOOR, 1971–80", style = "form",
		pages = [
			{h = "Door, 1971–80", p = [
				"1974. Guards report knocking. Pipes removed.",
				"1975. Guards report knocking.",
				"1978. Guard on nights drew this on the lamps of Desk 11 to cheer the place up. States that it smiled first.",
			]},
			{h = "Exhibit", art = "smile", p = ["Covers fitted. Guard replaced. Drawing kept, because nobody wanted to be the one to throw it away."]},
		],
	},
	binder_81 = {
		title = "DOOR, 1981–", style = "form",
		pages = [{h = "Door, 1981–", p = [
			"1983. A game was written about it for the terminal. In the game you cannot open the door. Players keep trying.",
			"1985. A guard flashed a torch at it nine times, as in training. It has not been established what the signal is for. It was answered.",
			"1987. See yourself.",
		]}],
	},
	binder_knocks = {
		title = "KNOCKS", style = "hand2",
		pages = [{p = [
			"02:00. three, one, four, two. same as last night. same as every night.",
			"it is a number. it isn't OUR number.",
			"if you knock once after two it does it again for you.",
			"never five. five is how you'd knock for a friend.",
		]}],
	},
	binder_complaints = {
		title = "COMPLAINTS", style = "form",
		pages = [{h = "Complaints", p = [
			"The canteen programme can be heard in the corridor. — There is no corridor. It has been moved to 104.2.",
			"The cola is flat. — It is for paint.",
			"The chair faces the wrong way. — It faces the right way.",
			"The telephone rings for Pauline. — So would you, if you were her.",
			"The air is noisy. — You will miss it when it stops.",
			"I would like to complain about the door. — Personnel, 404.",
		]}],
	},
	binder_cats = {
		title = "CATS", style = "hand4",
		pages = [{p = [
			"MISO. comes for egg. will not come for crisps, i have tried crisps",
			"does what she likes to the button. nobody has ever told her off",
			"is on the payroll. is above you on the payroll",
		]}],
	},
	binder_dno = {
		title = "DO NOT READ", style = "hand3",
		pages = [
			{p = ["You did, though."]},
			{p = [
				"Words guards have typed at the terminal in the small hours, and what it said:",
				"PLEASE — not a thing a guard would type",
				"PLUGH — not that one",
				"XYZZY — nothing happens. (it does, though. give it a second. — Ines)",
			]},
		],
	},
	card = {
		title = "Card from the machine", style = "print",
		pages = [{p = ["SORRY YOU'RE LEAVING.", "Inside it is blank. There is a great deal of room."]}],
	},
}

const MAILS := [
	{from = "Works", subj = "Covers", body = "The covers on Desk 11 are for the comfort of the desk. If one sticks, ring 118. We do one a night. It is in the agreement. Type COVERS to see which is which."},
	{from = "Canteen", subj = "E5", body = "The canteen programme has moved up the dial, past the other one. The cards are in E5. It would be nice if somebody sent one."},
]

const CANTEEN := 104.2 ## MHz

## Writing under the violet lamp, besides what game/view/ink.gd already has.
## when: what must be true for it to be there or to be legible (see shown()).
## place: for the view. angle: how far off square you may stand, in degrees. 180 is anywhere.
const UV := {
	corners = {
		text = "(four finger marks, each fainter than the last)", when = {shut = "logger"}, angle = 180,
		place = "corners of the blank plate on the desk. Strengths 1, .75, .5, .3 on corners 4, 1, 3, 2 (near right, far left, near left, far right)",
		tells = "the order that opens the tape deck",
	},
	under_mat = {
		text = "for us. it has never needed one", when = {mat_up = true}, angle = 180,
		place = "floor under the doormat", tells = "that the house key is for the door after all",
	},
	founder_back = {
		text = "he stopped it at the moment. they say it was the right moment", when = {painting = true}, angle = 60,
		place = "back of the portrait, once it is swung open", tells = "that the watch is worth reading",
	},
	locker_in = {
		text = "it counts to a hundred. then it says it again. three hours and it gives up", when = {hiding = true}, angle = 180,
		place = "inside of the locker door, seen from inside", tells = "how long to hide",
	},
	under_paper = {
		text = "(an older wallpaper, and an arrow) THE REST OF THE ROOM IS THIS WAY", when = {hot = 35}, angle = 70,
		place = "west wall, behind the seam that curls when it is hot; the arrow points at the hollow bit", tells = "where the wall is thin",
	},
	from_chair = {
		text = "turn everything off. stay sitting", when = {sitting = true}, angle = 6,
		place = "north wall and shelf edge in one line, stretched so that it only reads from the chair; from anywhere else it is loose strokes", tells = "asleep",
	},
	skirting = {
		text = "we were all this size to begin with. come in", when = {small = true}, angle = 180,
		place = "skirting beside the hole, letters 4 mm high", tells = "that the hole is a door as well",
	},
	drawer_side = {
		text = "it joins in after twelve", when = {drawer3 = true}, angle = 180,
		place = "inside of the bottom drawer, left side", tells = "how often to squeak",
	},
	array_lid = {
		text = "it only opens if you give it a handle", when = {open = "array"}, angle = 180,
		place = "inside of the plate over the lamps, across the pencil grid", tells = "which lamp of the door people forget",
	},
	coat_peg = {
		text = "INES. i only ever wanted the chair", when = {coataside = true}, angle = 180,
		place = "wall behind the coat", tells = "nothing you can use",
	},
	own_hand = {
		text = "you wrote this one", when = {found = 20}, angle = 180,
		place = "edge of the desk where your left hand rests", tells = "nothing you can use",
	},
	under_axe = {
		text = "one of the cards went down the air duct. i heard it land", when = {}, angle = 180,
		place = "under side of the axe's cabinet, from your heels", tells = "where the card PLAN is",
	},
	under_fuse = {
		text = "the one with no name eats seven. starve the others first", when = {}, angle = 180,
		place = "under side of the fuse box, from your heels", tells = "what the breaker without a label draws",
	},
	under_shelf = {
		text = "she waves six times, not very high, and she starts from nothing", when = {}, angle = 180,
		place = "under the shelf with the kettle, from your heels", tells = "the wave of 97.3",
	},
}


## Whether a piece of writing can be seen now, wherever you stand. The view adds the angle.
static func shown(g, id: String) -> bool:
	var s: Dictionary = g.state
	if not UV.has(id):
		return true # the old ones have no conditions, or the view keeps them
	if not g.panels:
		return false
	for what: String in UV[id].when:
		var want: Variant = UV[id].when[what]
		var good := false
		match what:
			"shut": good = s.panels[want] < 1.0
			"open": good = s.panels[want] >= 1.0
			"hot": good = s.thermo >= want
			"found": good = g.found_count() >= want
			"drawer3": good = s.drawer[3] >= 4
			"coataside": good = s.tags.get("coataside", false)
			_: good = s[what] == want
		if not good:
			return false
	return true
