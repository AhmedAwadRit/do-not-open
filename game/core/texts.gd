class_name Texts
extends RefCounted
## All in-world reading matter. Clues to codes live here, so keep them in step with codes.gd.

const RULES := [
	"Do not open the door.",
	"Do not press the red button.",
	"Do not talk to the door.",
	"Do not feed the door.",
	"Do not tap on Gerald's glass.",
	"Do not move the rug.",
	"Do not use the chair for recreation.",
	"Do not touch the thermostat.",
	"Do not use the telephone for personal calls.",
	"Do not knock. If it knocks, that is not an invitation.",
]

## style: print | hand1..hand4 (four previous guards) | plaque | form
const DOCS := {
	handbook = {
		title = "Guard's Handbook", style = "print",
		pages = [
			{h = "Welcome", p = [
				"You are a guard. You guard the door.",
				"The door is behind you. This is deliberate. Guards who faced it stopped blinking.",
				"Your shift begins at midnight and ends at six. To pass the time, use the chair.",
			]},
			{h = "The Rules", rules = true},
			{h = "Your Room", p = [
				"The walls are papered, and the paper is painted. It is otherwise blank.",
				"If you find that the paper is not blank, turn your light off.",
				"The room is papered again whenever a guard is replaced. It used to be a larger room.",
			]},
			{h = "Equipment", p = [
				"Punch in at the clock beside the lift. If you do not punch in, you were not here.",
				"You have been issued with a torch. Do not point it at anything you would not want to see.",
				"Your locker is set to the extension number on your telephone.",
				"The computer password is the name of your manager. You have already met him.",
			]},
			{h = "The Console", p = [
				"The console has eleven modules. Guards have asked what they do. This page covers four.",
				"ILLUMINATION ARRAY, 49 lamps. For illumination.",
				"COLOUR RESPONSE PANEL. It will play to you. You may reply. It keeps a note of how you get on.",
				"SEQUENCE KEYS I, II AND III. For use when instructed. You will not be instructed.",
				"YEAR COUNTER. It is correct. If it is not correct, it will be.",
				"Also fitted: Code Entry, Shape Entry, the Button, the Lid, the Viewing Shutter, the Reset Lever and the Monitor. These have asked not to be described.",
			]},
			{h = "If the door opens", p = [
				"It will not.",
				"If it does, note HOW it was opened. It is never the same thing twice, and we have come to believe the \"how\" is what decides.",
				"At 06:00 the door — sorry — the SHIFT ends.",
			]},
			{h = "Notes", hand = "hand2", p = [
				"three lamps, one wheel. nobody tells you that.",
				"it lets you turn it with just one lit. it doesn't go to the same place though",
				"don't trust the blank ones",
				"the big screen does more than cameras. it wants a card. there's one where your knees go",
			]},
		],
	},
	kpmanual = {
		title = "DoorMaster 4 — Quick Start", style = "print",
		pages = [
			{h = "DoorMaster 4 Keypad", p = [
				"Thank you for choosing DoorMaster.",
				"Your keypad ships with the code 0000. CHANGE THIS CODE BEFORE USE.",
				"Maximum value: 9999. Do not enter the maximum value.",
				"The DoorMaster holds up to 200 codes, each with its own destination.",
				"Keep away from liquids.",
			]},
		],
	},
	coatnote = {
		title = "Note in a coat pocket", style = "hand3",
		pages = [{p = [
			"If you're reading this you got my peg, so you got my job. sorry.",
			"the lamp in the locker shows things your torch won't. battery's dead. there are two in this room if you're willing to upset somebody.",
			"four of us before you. we each kept one number. look behind things. — Ines",
		]}],
	},
	doodle = {
		title = "Back of an envelope", style = "hand4", art = "spiral",
		pages = [{p = [
			"start in the corner go round go round go round and stop in the middle",
			"can't stop drawing it",
		]}],
	},
	resign = {
		title = "Form R-1: Resignation", style = "form",
		pages = [{h = "Form R-1", p = [
			"I, the undersigned, no longer wish to guard the door.",
			"Signed: ______________",
			"Return this form by hand to the relevant door.",
		]}],
	},
	plaque = {
		title = "Brass plaque", style = "plaque",
		pages = [{p = ["THIS PLAQUE WAS INSTALLED IN 1961.", "THE DOOR WAS ALREADY HERE."]}],
	},
	signhalf = {
		title = "Half an enamel sign", style = "plaque",
		pages = [{p = ["...UNTIL PAINT IS DRY"]}],
	},
	photo = {
		title = "Photograph", style = "hand1",
		pages = [{p = [
			"You and somebody from home, squinting, by the sea.",
			"On the back: \"New job!! Ring me when you get a minute. 555-0188. Any time. I mean it.\"",
		]}],
	},
	hatchtag = {title = "Tag", style = "hand1", pages = [{p = ["please open"]}]},
}

const LETTERS := {
	n1 = {text = "Is somebody there? I can hear a new pair of shoes. The last one stopped writing back."},
	n2 = {text = "I'm a guard. I guard the door. What do you do?"},
	n3 = {text = "They told me there is something terrible on your side. Are you terrible?"},
	n4 = {text = "Then I think we're doing the same job from two ends. They gave me a shape to keep safe. I expect they gave you a number. I'll show you mine.", art = "S"},
	n5 = {text = "Got it. You need the number, the shape and a key. All three lamps. At five o'clock I'll knock. We turn together. I've put the kettle on."},
}

const MAILS := [
	{from = "Control", subj = "Welcome", body = "Welcome to your first shift. There is nothing to know. If you find yourself wanting to know something, look at the walls until it passes."},
	{from = "IT Security", subj = "KEYPAD CODES", body = "It has come to our attention that somebody once set the door to 1234. We have left it active to catch whoever tries it. Do not be that person."},
	{from = "Facilities", subj = "The window", body = "Several guards have asked what the boards on the window are keeping out. You are eleven floors underground. They are not keeping anything out."},
	{from = "Regional", subj = "blub", body = "Blub blub. Blub. Kind regards, G."},
	{from = "Records", subj = "Clocks", body = "Reminder that the door does not keep wall-clock time. It keeps the time where the person watching actually is. We do not know what this means either."},
	{from = "Signals", subj = "Interference", body = "Guards report a woman reading numbers at 97.3 MHz. There is no transmitter at 97.3 MHz. Please stop writing them down."},
	{from = "Everyone (All Staff)", subj = "Car park", body = "Would the owner of a small grey door please move it from bay 9."},
]

const FLYER := {pizza = "555-0142", tips = "555-0199"}

## Notes only visible under the violet lamp. Where they go is the view's business.
const UV := {
	first = "I was FIRST. my number is 9",
	second = "second guard here. 3. pass it on",
	third = "6 — i was the third. sorry about the chair",
	fourth = "number four. they gave me 1",
	phone = "IT ANSWERS ON 617",
	safe = "his watch, his watch, then the year",
	hollow = "X",
	mirror = "the answer is U",
	vend = "F 6",
	door = "WHO IS THIS SIGN FOR",
	ceiling = "stop looking up here and go to sleep",
}
