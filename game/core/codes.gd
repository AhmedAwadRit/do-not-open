class_name Codes
extends RefCounted
## Everything a player can type, dial, draw or tune.

const OFFICIAL_CODE := "7258"
const KEYPAD := {
	"0000": "factory", "1234": "audit", "1961": "ribbon", "0314": "geraldsroom", "0417": "personal",
	"0600": "tomorrow", "7734": "hell", "0451": "wronggame", "3142": "counting", "9361": "reunion",
	"8395": "zerodays", "9999": "rollover", "6209": "numberslady",
}

## 3x3 dots, numbered like a phone: 1 2 3 / 4 5 6 / 7 8 9
const OFFICIAL_PATTERN := "3-2-1-4-5-6-9-8-7" # S, from the other guard
const PATTERNS := {
	"1-2-3-5-7-8-9": "naproom", # Z
	"1-4-7-8-9-6-3": "itsyou", # U
	"1-2-3-6-9-8-7-4-5": "inward", # spiral
	"4-2-6-8-5": "planetarium", # the kite on the ceiling
	"7-4-1-5-3-6-9": "miso", # M
	"5": "smallest",
}

const LOCKER := [3, 0, 4]
const SAFE := [8, 15, 61]
const EXTENSION := "304"
const DOOR_EXT := "617"
const PASSWORD := "gerald"
const OVERRIDE := "marzipan"

const RADIO := [
	{f = 89.1, id = "music", name = "Slow Music"},
	{f = 93.7, id = "weather", name = "Weather"},
	{f = 97.3, id = "numbers", name = "—"},
	{f = 101.9, id = "talk", name = "Night Talk"},
	{f = 106.6, id = "static", name = "—"},
]

const VEND := {
	A1 = {item = "crisps", name = "Crisps"},
	A2 = {item = "chocolate", name = "Chocolate"},
	B1 = {item = "sandwich", name = "Sandwich"},
	B2 = {item = "cola", name = "Cola"},
	C3 = {item = "screwdriver", name = "Assorted"},
	D4 = {item = "smallcan", name = "Small"},
}

const VEND_LATER := {E5 = {item = "card", name = "Card"}} ## only with the covers

const ITEMS := {
	keycard = {name = "Your keycard", desc = "GUARD 0417. The photo is of the back of your head."},
	pen = {name = "Pen", desc = "Company pen. Printed down the side: NOT FOR USE ON WALLS."},
	mug = {name = "Mug", desc = "Empty. It says YOU DON'T HAVE TO OPEN IT TO WORK HERE."},
	mug_tea = {name = "Mug of tea", desc = "Hot. Useful."},
	mug_water = {name = "Mug of water", desc = "Cold tea without the tea."},
	mug_fish = {name = "Mug of Gerald", desc = "He is being very professional about it."},
	resign = {name = "Resignation form", desc = "Unsigned. You would need a pen."},
	resign_signed = {name = "Signed resignation", desc = "Return by hand to the relevant door."},
	fishfood = {name = "Fish food", desc = "Flakes. \"For Management.\""},
	brasskey = {name = "Little brass key", desc = "Desk-drawer sized. Has soil on it."},
	ironkey = {name = "Iron key", desc = "Heavy, cold, smells of fish."},
	matkey = {name = "Key from under the mat", desc = "A house key. A bit of blue wool is tied to it."},
	coin = {name = "Coin", desc = "Heads is a door. Tails is the back of the door."},
	tape = {name = "Cassette", desc = "Side A: \"for the next one\". Side B: \"don't\"."},
	handbookc = {name = "Handbook", desc = "You could lend it to someone."},
	torch = {name = "Violet lamp", desc = "Shows what your own torch is too polite to mention."},
	torch_dead = {name = "Violet lamp (no battery)", desc = "Dead. It wants a square nine-volt battery."},
	battery = {name = "Nine-volt battery", desc = "It was doing something important a moment ago."},
	axe = {name = "Fire axe", desc = "For fires."},
	extinguisher = {name = "Extinguisher", desc = "Foam. For nearly everything."},
	screwdriver = {name = "Screwdriver", desc = "Vended."},
	crisps = {name = "Crisps", desc = "Flavour: Beige.", food = 1},
	chocolate = {name = "Chocolate", desc = "Best before a year you don't recognise.", food = 1},
	sandwich = {name = "Sandwich", desc = "Egg. Probably fish. The cat would know.", food = 1},
	cola = {name = "Cola", desc = "Flat.", drink = 1},
	smallcan = {name = "Can marked SMALL", desc = "It doesn't say whether that is the size of the drink.", drink = 1},
	pizza = {name = "Pizza", desc = "Extra large. Still hot.", food = 1},
	redcard = {name = "Red keycard", desc = "MANAGEMENT. No photo. No name. No floor."},
	signhalf = {name = "Half a sign", desc = "\"...UNTIL PAINT IS DRY\". The top edge is snapped."},
	duck = {name = "Rubber duck", desc = "It has seen things."},
	cat = {name = "Miso", desc = "A cat. Warm. Judging the wallpaper."},
	card = {name = "Card", desc = "SORRY YOU'RE LEAVING. Blank inside.", later = 1},
	pc_cal = {name = "Punched card: TEST", desc = "Number 44. \"Picture. Knobs A, B and C until it stands still.\" On the back, in pencil: \"yours shows yesterday\".", later = 1},
	pc_power = {name = "Punched card: LOAD", desc = "Number 17. \"Who gets how much.\"", later = 1},
	pc_signal = {name = "Punched card: WAVE", desc = "Number 73. \"Make yours look like theirs. Then SEND.\"", later = 1},
	pc_archive = {name = "Punched card: FILE", desc = "Number 61. \"Goes by the year on the desk.\"", later = 1},
	pc_net = {name = "Punched card: PLAN", desc = "Number 29. \"All lines out of Desk 11.\"", later = 1},
	pc_over = {name = "Black punched card", desc = "Number 05. Nothing printed on it at all.", later = 1},
	card_signed = {name = "Signed card", desc = "It has my name in it now. That might have been a mistake.", later = 1},
}

## The desk. 7x7 lamps, row by row from the top left.
const MATRIX_SIZE := 7
const PICTURES := {
	allon = [
		"#######",
		"#######",
		"#######",
		"#######",
		"#######",
		"#######",
		"#######",
	],
	drawadoor = [
		".......",
		".#####.",
		".#...#.",
		".#...#.",
		".#..##.",
		".#...#.",
		".#...#.",
	],
	smile = [
		".......",
		".#...#.",
		".#...#.",
		".......",
		"#.....#",
		".#...#.",
		"..###..",
	],
	xmarks = [
		"#.....#",
		".#...#.",
		"..#.#..",
		"...#...",
		"..#.#..",
		".#...#.",
		"#.....#",
	],
}
## 0 green, 1 red, 2 blue, 3 yellow. Round n uses the first n + 1 notes.
const TUNE := [0, 2, 1, 3, 3, 1, 0, 2]
const TUNE_ROUNDS := 6
const YEAR := 1987
const YEAR_MIN := 1900
const YEAR_MAX := 2099


## A shape is the same shape drawn from either end.
static func norm_pattern(dots: Array) -> String:
	if dots.size() == 1: return "5" # one dot is one dot, wherever it is
	var parts: Array = dots.map(func(d): return str(int(d)))
	var forward := "-".join(parts)
	parts.reverse()
	var back := "-".join(parts)
	if PATTERNS.has(forward) or forward == OFFICIAL_PATTERN:
		return forward
	return back if PATTERNS.has(back) or back == OFFICIAL_PATTERN else forward


## The station at this frequency, or an empty dictionary.
static func station_at(f: float) -> Dictionary:
	for st: Dictionary in RADIO:
		if absf(st.f - f) < 0.16:
			return st
	return {}


## Which picture these 49 lamps make: an ending id, or "".
static func picture_of(lamps: Array) -> String:
	var drawn := ""
	for on: bool in lamps:
		drawn += "#" if on else "."
	for id: String in PICTURES:
		if "".join(PICTURES[id]) == drawn:
			return id
	return ""
