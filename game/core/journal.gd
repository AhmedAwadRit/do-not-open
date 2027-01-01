class_name Journal
extends RefCounted
## What a guard has found out, kept in save.seen as id -> the night it happened.
## An entry says what was noticed and never what to do about it. Anything can be learned without an entry; it is remembered but not shown.
## The view: group the entries by `group` in the order of GROUPS, newest last; g.learned(id, entry) says when to turn the page.

const GROUPS := ["The desk", "Numbers", "Voices", "Writing", "The room"]

const ENTRIES := {
	# The desk
	panel_shape = {group = "The desk", text = "A sheet of glass with nine dots, under slats that wait for the lift to be on the monitor."},
	panel_array = {group = "The desk", text = "Forty-nine lamps. The plate over them lets go when the desk is dead."},
	panel_colour = {group = "The desk", text = "One of the squares has another side. It likes music. They'd rather it didn't."},
	panel_keys = {group = "The desk", text = "Three keys that stay down until there's a drill, or until somebody asks."},
	panel_year = {group = "The desk", text = "A counter in a tray. It comes out if you tell the keypad what year it is."},
	panel_lid = {group = "The desk", text = "A plate that says there's nothing under it. There's a lid under it."},
	panel_eye = {group = "The desk", text = "Two steel leaves that part in the dark."},
	panel_reset = {group = "The desk", text = "A lever, for when I've got enough wrong."},
	panel_logger = {group = "The desk", text = "A tape deck behind a blank plate. It has been running the whole time."},
	panel_line = {group = "The desk", text = "A switch: OUT, WORKS, THRU."},
	desk_1977 = {group = "The desk", text = "In 1977 there were no covers."},
	desk_lamps = {group = "The desk", text = "Three lamps, one wheel. It turns with one of them lit."},
	desk_inspection = {group = "The desk", text = "The inspector looks at the desk as well."},
	channel5 = {group = "The desk", text = "The knob goes round to five, if you take the stop out. Five is what the eye sees."},
	alterations = {group = "The desk", text = "The last page of the handbook comes unstuck in steam."},
	# Numbers
	code_7258 = {group = "Numbers", text = "7258. It lights a lamp and doesn't open anything."},
	code_8162 = {group = "Numbers", text = "8162, on a label nobody was meant to read from there."},
	read_plaque = {group = "Numbers", text = "1961. The plaque is older than me. The door is older than the plaque."},
	seen_days = {group = "Numbers", text = "8395 days since it was last opened."},
	seen_memo = {group = "Numbers", text = "7734, and somebody turned it upside down."},
	seen_vent = {group = "Numbers", text = "0451, scratched where nobody looks."},
	read_kpmanual = {group = "Numbers", text = "The keypad came set to 0000. It would rather not hear 9999."},
	radio_numbers = {group = "Numbers", text = "97.3. She only ever says the one number."},
	knocks = {group = "Numbers", text = "It knocks three, one, four, two."},
	read_photo = {group = "Numbers", text = "555-0188. I should ring her."},
	read_cards = {group = "Numbers", text = "My relief has already punched in for six o'clock, and out again."},
	read_yearslip = {group = "Numbers", text = "Somebody has been checking years."},
	# Voices
	read_phonecard = {group = "Voices", text = "The list under the telephone. One line is crossed out."},
	ext_101 = {group = "Voices", text = "Control doesn't mind being asked for instructions. It isn't used to it."},
	ext_118 = {group = "Voices", text = "Works will open one cover a night. It's in the agreement."},
	ext_250 = {group = "Voices", text = "Stores will send anything if you know the number of a form."},
	ext_418 = {group = "Voices", text = "My relief says: nine flashes at the door, if there's trouble."},
	ext_617 = {group = "Voices", text = "There's a telephone behind the door."},
	thru = {group = "Voices", text = "The other guard sounds like me with a cold."},
	thru_shape = {group = "Voices", text = "Their shape: right to left, down, right, down, left."},
	mug_door = {group = "Voices", text = "You can hear them through a mug. It depends on the hour."},
	radio_canteen = {group = "Voices", text = "104.2. The canteen would like somebody to send a card."},
	logger_play = {group = "Voices", text = "The desk knows how last night ended."},
	logger_note = {group = "Voices", text = "I left myself a message. I don't remember deciding to."},
	letter_n1 = {group = "Voices", text = "Somebody on the inside writes letters."},
	letter_n4 = {group = "Voices", text = "They were given a shape to keep safe. I was given a number."},
	letter_n5 = {group = "Voices", text = "Five o'clock, together."},
	# Writing
	uv_first = {group = "Writing", text = "The first guard kept a nine."},
	uv_second = {group = "Writing", text = "The second guard kept a three."},
	uv_third = {group = "Writing", text = "The third guard kept a six, and was sorry about the chair."},
	uv_fourth = {group = "Writing", text = "The fourth guard was given a one."},
	uv_keypad = {group = "Writing", text = "Four fingers on the keypad, one after another."},
	uv_phone = {group = "Writing", text = "It answers on 617."},
	uv_safe = {group = "Writing", text = "His watch, his watch, then the year."},
	uv_hollow = {group = "Writing", text = "An X on the wallpaper."},
	uv_mirror = {group = "Writing", text = "The mirror thinks the answer is U."},
	uv_vend = {group = "Writing", text = "F6."},
	uv_corners = {group = "Writing", text = "Four fingers on a plate with nothing on it."},
	uv_under_mat = {group = "Writing", text = "Under the mat: it has never needed a key."},
	uv_founder_back = {group = "Writing", text = "The Founder stopped his watch on purpose."},
	uv_locker_in = {group = "Writing", text = "Somebody hid in the locker long enough to write on it."},
	uv_under_paper = {group = "Writing", text = "There's older paper under the paper. It says the room goes on."},
	uv_from_chair = {group = "Writing", text = "There's a sentence that only exists from the chair."},
	uv_skirting = {group = "Writing", text = "There's writing for people of seven centimetres."},
	uv_drawer_side = {group = "Writing", text = "In the bottom drawer: twelve."},
	uv_array_lid = {group = "Writing", text = "On the inside of the plate: give it a handle."},
	uv_coat_peg = {group = "Writing", text = "Ines only ever wanted the chair."},
	uv_own_hand = {group = "Writing", text = "One of them is in my handwriting."},
	uv_under_axe = {group = "Writing", text = "Under the axe: one of the cards went down the air duct."},
	uv_under_fuse = {group = "Writing", text = "Under the fuse box: the one with no name eats seven. Starve the others first."},
	uv_under_shelf = {group = "Writing", text = "Under the shelf: she waves six times, not very high, and starts from nothing."},
	# The room
	read_coatnote = {group = "The room", text = "Ines had my peg."},
	read_doodle = {group = "The room", text = "Somebody couldn't stop drawing it."},
	read_handbook = {group = "The room", text = "Ten rules, and somebody's pencil in the margins. The big screen does more than cameras. It wants a card, and one of them is where my knees go."},
	read_calendar = {group = "The room", text = "It has been the 21st for some time."},
	read_binder_61 = {group = "The room", text = "It was opened in 1964. The page is gone."},
	read_binder_71 = {group = "The room", text = "A guard drew a face on the lamps. It smiled first."},
	read_binder_81 = {group = "The room", text = "1987: see yourself."},
	read_binder_knocks = {group = "The room", text = "Never five."},
	read_binder_complaints = {group = "The room", text = "The cola is for paint."},
	read_binder_cats = {group = "The room", text = "Miso is above me on the payroll."},
	read_binder_dno = {group = "The room", text = "I read the one that said not to."},
	stars = {group = "The room", text = "Stars on the ceiling. Somebody joined five of them."},
	mirror_steam = {group = "The room", text = "The mirror was drawn on from the other side."},
	card_sent = {group = "The room", text = "I sent them a card. It came back signed."},
	screws_cola = {group = "The room", text = "The cola works."},
	# What came with the big screen
	prog_cal = {group = "The desk", text = "44. A test picture. Three knobs, and it swims until they're right."},
	prog_power = {group = "The desk", text = "17. Who gets how much: lights 1, door magnet 4, lift 3, fan 1, desk 2. Eleven in all. Heating gets the leavings."},
	prog_signal = {group = "The desk", text = "73. Shows a wave from whatever the radio is tuned to. SEND answers it, if mine looks the same."},
	prog_archive = {group = "The desk", text = "61. Files, by the year on the counter. Some of them can be amended."},
	prog_net = {group = "The desk", text = "29. A plan of the lines. Twelve relays. Records, the door and the lift are at the far side."},
	prog_over = {group = "The desk", text = "05. An interlock with three conditions, for the three keys."},
	cal_true = {group = "Numbers", text = "The picture stands still at hold 2, height 7, tilt 4. The lamps are in the middle of it."},
	yesterday = {group = "The room", text = "With my own number on the knobs it shows last night."},
	load_short = {group = "The desk", text = "The heating can only have what the rest leaves over."},
	load_mystery = {group = "The room", text = "The breaker with no label won't stay down while the rest of the room is running."},
	heating = {group = "The room", text = "There are pipes behind the paper, and now they're warm."},
	wave_static = {group = "Numbers", text = "106.6 answers to 3, 8, 5."},
	wave_numbers = {group = "Numbers", text = "97.3 answers to 6, 2, 0. It would."},
	wave_weather = {group = "Numbers", text = "93.7 answers to 2, 6, 3."},
	wave_talk = {group = "Numbers", text = "101.9 answers to 7, 4, 1. I've been on the air."},
	forecast = {group = "Voices", text = "In the chamber: drizzle, clearing by four. They do a forecast for it."},
	marzipan = {group = "Voices", text = "The word is marzipan. It's a word for getting in, or for getting somebody to come."},
	wire = {group = "The room", text = "The red button has one wire. It goes under the rug."},
	file_1961 = {group = "The desk", text = "1961: they never cut the ribbon. The desk and the door didn't agree on the date."},
	file_1964 = {group = "The desk", text = "1964: opened once, from the other side. Afterwards the three keys were locked. Form O-7."},
	file_1978 = {group = "The desk", text = "1978: his drawing looked fine on the tube. The tube was true then."},
	file_1983 = {group = "The desk", text = "1983: there's a mat in the game, as there is here."},
	file_1985 = {group = "The desk", text = "1985: nine flashes, answered. He should have given the answer back."},
	file_0413 = {group = "Voices", text = "Aldous Pell, first, a nine."},
	file_0414 = {group = "Voices", text = "Rose Tilley, second, a three."},
	file_0415 = {group = "Voices", text = "Dennis Okoro, third, a six."},
	file_0416 = {group = "Voices", text = "Ines Halloran, fourth, a one."},
	line_records = {group = "The desk", text = "A line to Records. The terminal can write as well as read."},
	line_door = {group = "The desk", text = "A line to the door. They hum the same note now."},
	line_lift = {group = "The desk", text = "A line to the lift. There's a floor that isn't on the panel."},
	keys_live = {group = "The desk", text = "The three keys are live. Control would like to know why."},
}

## What the guard is still wondering about: something was done, and something was missing. Never what.
const LEADS := {
	factory = "0000 got as far as SET? and then it waited for me.",
	audit = "1234 made somebody ring. I didn't get to the end of that conversation.",
	ribbon = "1961: they were ready to clap. The door says one year and the desk another.",
	geraldsroom = "It knew whose birthday 0314 is. It asked where he was.",
	personal = "The door doesn't think I'm here. On paper I'm not.",
	tomorrow = "0600 is the right time at the wrong time.",
	hell = "7734: right entrance. Too cold for them out here.",
	spareKey = "The house key turns. Something with a hum holds the door.",
	longway = "There's a live cable where I wanted to go through the wall.",
	asleep = "I nearly slept. The fan wouldn't have it.",
	counting = "It knocks a number and wants it back.",
	reunion = "Four numbers in order, and it still wants four names.",
	zerodays = "Two places say 8395. They can't both be right once it opens.",
	punctual = "It knows what time it is where I really am. It doesn't know I'm at work.",
	rollover = "9999, holding on to the edge.",
	numberslady = "The woman on 97.3 would like to know who's calling.",
	naproom = "It's trying to sleep. Something in here hums.",
	itsyou = "It wants to know which one of me.",
	inward = "Round and round and round. I drew it. I didn't do it.",
	planetarium = "The kite is right. There's too much light for it.",
	miso = "Her room. She wasn't in.",
	smallest = "One dot opens something I'd never get through.",
	promotion = "The red card wants a floor the lift isn't connected to.",
	response = "They'd come if I knew the word.",
	press = "The news desk wants more than a voice on a telephone.",
	grievance = "Personnel would write to the door if I had its extension.",
	confession = "Control won't believe it's open while they can see it isn't.",
	sudo = "The computer knows the word and has no line to the door.",
	deleted = "I deleted myself and nobody was told.",
	roster = "I changed the roster and nobody was told.",
	channelfour = "The guard on channel four is saying something. The picture swims.",
	goodlistener = "Someone talks in the static, and doesn't know I'm listening.",
	disco = "The door was tapping. It said I wasn't even dancing.",
	handshake = "There's a hand in there. We haven't been introduced.",
	policy = "They gave the handbook back. It's the page that's stuck.",
	identity = "My card hasn't been anywhere tonight, they said.",
	staring = "Nobody looks back through the peephole. They don't know I'm here.",
	watchedpot = "Things don't happen while you watch. What's the other thing they say that about?",
	highwater = "All that water, and it ran away down the lift shaft.",
	freshcoat = "The dial goes up. The room doesn't.",
	coldstorage = "The dial goes down. The room doesn't.",
	afteryou = "My reflection behaves as long as it can see me.",
	outofstock = "F6 would roll aside for a machine with less in it.",
	allon = "Forty-nine lamps and only a smear on the tube.",
	xmarks = "A cross that won't stay in one place.",
	smile = "I gave the lamps a face. The door can't see it.",
	drawadoor = "I drew a door. It stayed a drawing.",
	liftoff = "Three, two, one, and then a lamp said INTERLOCK.",
	drill = "I drilled. Nobody got up.",
	bedrock = "1900 wants to be in the files.",
	delivery = "1960 wants to be in the files.",
	rolledover = "2000 went round, and the files didn't.",
	museumpiece = "2099 smells of floor polish. The files don't know about it.",
	yourtime = "There's a year with somebody in it, reading.",
	"signal" = "The light under the door flashed back. It meant something by it.",
	lookedaway = "I looked away and nothing came of it. I hadn't been watching anything.",
}

const SECTIONS: Array[String] = ["Objects", "Observations", "Telephone", "Codes", "Violet writing", "Equipment", "Unresolved", "Incident reports", "Personal notes"]

## id -> title, sketch, note (what anybody would write at first sight), spots (touching one of these is meeting it), finds (what can be learned from it), ends (how a night can end because of it)
const OBJECTS := {
	door = {title = "The door", sketch = "door", note = "Steel, forty centimetres of it. DO NOT OPEN.", spots = ["door", "sign", "hinge", "bell", "mat", "peephole"], finds = ["knocks", "uv_under_mat", "mug_door", "wave_static"],
		ends = ["ow", "twobits", "unhinged", "restofsign", "staring", "watchedpot", "dingdong", "statue", "signal", "coat", "nothingleft"]},
	locks = {title = "Wheel and keyhole", sketch = "door", note = "Three little lamps on the desk go with it.", spots = ["wheel", "keyhole", "lamps"], finds = ["desk_lamps"],
		ends = ["smallerdoor", "mops", "wetpaint", "behindyou", "signage", "breathesin", "stillwarm", "bothsides", "upperbody", "wrongkey", "spareKey"]},
	keypad = {title = "Keypad", sketch = "keypad", note = "Ten keys, four figures.", spots = ["keypad"], finds = ["uv_keypad", "code_7258", "code_8162"],
		ends = ["factory", "audit", "ribbon", "geraldsroom", "personal", "tomorrow", "hell", "wronggame", "counting", "reunion", "zerodays", "punctual", "rollover", "numberslady", "bruteforce", "everynumber"]},
	glass = {title = "Glass with nine dots", sketch = "", note = "You draw on it. It wants a shape somebody would remember.", spots = ["pattern", "pn_shape"], finds = ["panel_shape", "thru_shape"],
		ends = ["naproom", "itsyou", "inward", "planetarium", "miso", "smallest"]},
	letterbox = {title = "Letterbox", sketch = "", note = "Brass. A little warm air comes out of it.", spots = ["letterbox"], finds = ["letter_n1", "letter_n4", "letter_n5", "card_sent"],
		ends = ["handshake", "theirturn", "accepted", "policy", "identity", "mixtape", "lightreading", "penpals"]},
	catflap = {title = "Cat flap, and Miso", sketch = "cat", note = "In a containment door. MISO, with a very large M.", spots = ["catflap", "cat"], finds = ["read_binder_cats"],
		ends = ["throughflap", "extralarge", "stolecat", "itwasthecat"]},
	intercom = {title = "Intercom", sketch = "", note = "Hold the button and talk. Something talks back.", spots = ["intercom"], finds = [], ends = ["knockknock", "please"]},
	redbutton = {title = "Red button", sketch = "", note = "Under a cage. The cage lifts.", spots = ["redbutton", "pedestal", "gold", "hb1", "hb2", "hb3", "hb4", "hb5", "hb6", "hb7"], finds = ["wire"],
		ends = ["softboiled", "showingoff", "paused", "notmyproblem", "compulsion", "deadman", "overkill", "followwire", "inorder", "backwards", "gold", "letgo"]},
	phone = {title = "Telephone", sketch = "phone", note = "Extension 304. That's me.", spots = ["phone", "phonecard", "linebox", "pn_line"], finds = ["read_phonecard", "ext_101", "ext_118", "ext_250", "ext_418", "ext_617", "uv_phone", "panel_line", "thru", "read_photo", "forecast"],
		ends = ["hold", "emergency", "longdistance", "foryou", "mother", "press", "grievance", "employee", "pauline", "confession", "audit", "extralarge"]},
	panic = {title = "Silent alarm", sketch = "", note = "RESPONSE WITHIN 45 MIN, says the sticker.", spots = ["panic"], finds = ["marzipan"], ends = ["response"]},
	monitor = {title = "The monitor", sketch = "monitor", note = "Four channels, and a slot underneath that wants a card.", spots = ["screen", "cctv", "mu_slot", "mu_a", "mu_b", "mu_c", "mu_send"], finds = ["prog_cal", "prog_power", "prog_signal", "prog_archive", "prog_net", "prog_over", "cal_true", "yesterday", "channel5"],
		ends = ["channelfour", "behindme", "offscreen", "lookedaway"]},
	terminal = {title = "Terminal", sketch = "terminal", note = "Password: the name of my manager.", spots = ["terminal"], finds = ["line_records", "line_door", "file_1983"],
		ends = ["sudo", "deleted", "nestedgame", "replyall", "roster", "nothinghappens"]},
	lamps = {title = "Forty-nine lamps", sketch = "", note = "For illumination.", spots = ["matrix", "pn_array"], finds = ["panel_array", "uv_array_lid", "file_1978"], ends = ["allon", "drawadoor", "smile", "xmarks"]},
	colours = {title = "Four colours", sketch = "", note = "It plays. It waits.", spots = ["colour", "pn_colour"], finds = ["panel_colour"], ends = ["goodpupil", "simondidnt"]},
	keys = {title = "Keys I, II and III", sketch = "", note = "For use when instructed.", spots = ["roman", "pn_keys"], finds = ["panel_keys", "keys_live"], ends = ["liftoff", "drill"]},
	year = {title = "Year counter", sketch = "", note = "It is correct. If it isn't, it will be.", spots = ["year", "pn_year", "yearslip"], finds = ["panel_year", "read_yearslip", "desk_1977", "file_1961", "file_1964"],
		ends = ["bedrock", "delivery", "rolledover", "yourtime", "museumpiece", "ribbon"]},
	lid = {title = "Lid", sketch = "", note = "NOTHING UNDER HERE, says the plate on top of it.", spots = ["flap", "pn_lid"], finds = ["panel_lid", "screws_cola"], ends = ["wesaid"]},
	eye = {title = "Eye in the desk", sketch = "", note = "Two steel leaves with a warm seam.", spots = ["shutter", "pn_eye"], finds = ["panel_eye"], ends = ["blinkfirst"]},
	lever = {title = "RESET lever", sketch = "", note = "For when enough has gone wrong.", spots = ["reset", "pn_reset"], finds = ["panel_reset"], ends = ["resetting", "factory"]},
	deck = {title = "Tape deck", sketch = "", note = "A blank plate that gives at the corners.", spots = ["logger", "pn_logger"], finds = ["panel_logger", "uv_corners", "logger_play", "logger_note"], ends = ["habit"]},
	chair = {title = "Chair", sketch = "", note = "The seat is still warm.", spots = ["chair"], finds = ["uv_from_chair"], ends = ["dizzy", "asleep", "overtime", "longestshift"]},
	drawers = {title = "Desk drawers", sketch = "", note = "Three. One locked, one stuck.", spots = ["drawer1", "drawer2", "drawer3", "kpmanual", "doodle"], finds = ["read_kpmanual", "read_doodle", "uv_drawer_side"], ends = ["accepted", "duet", "sideb", "mixtape"]},
	handbook = {title = "Handbook", sketch = "", note = "Ten rules. The last page is stuck down.", spots = ["handbook"], finds = ["read_handbook", "alterations"], ends = ["policy", "everyrule"]},
	kettle = {title = "Kettle and mug", sketch = "", note = "The one thing in this room that behaves as expected.", spots = ["kettle", "p_mug"], finds = ["mirror_steam"], ends = ["fifthcup", "everynumber", "conductivity"]},
	photo = {title = "Photograph", sketch = "", note = "Me and somebody from home, squinting.", spots = ["photo"], finds = ["read_photo"], ends = ["mother"]},
	lift = {title = "Lift", sketch = "lift", note = "The way I came. It wants my card.", spots = ["lift", "p_pizza", "p_parcel"], finds = ["line_lift"], ends = ["notforme", "abandoned", "endofshift", "exemplary", "unpaid", "promotion", "betweenfloors", "stolefish", "evacuation"]},
	punch = {title = "Punch clock", sketch = "clock", note = "If I don't punch in, I wasn't here.", spots = ["punch", "cards"], finds = ["read_cards"], ends = ["exemplary", "endofshift", "unpaid", "personal", "punctual"]},
	clock = {title = "Wall clock", sketch = "clock", note = "Runs on a nine-volt battery. So does everything else in here, somehow.", spots = ["clock"], finds = [], ends = ["fasthands", "longestshift"]},
	locker = {title = "Locker", sketch = "locker", note = "Three little wheels. Room for a coat, or for a person.", spots = ["locker"], finds = ["uv_locker_in"], ends = ["hideseek", "dingdong"]},
	mirror = {title = "Mirror", sketch = "mirror", note = "I look tired.", spots = ["mirror"], finds = ["uv_mirror", "mirror_steam"], ends = ["afteryou", "itsyou"]},
	fusebox = {title = "Fuse box", sketch = "", note = "Six breakers. Five have labels.", spots = ["fusebox"], finds = ["load_mystery", "load_short", "heating", "uv_under_fuse"], ends = ["failsafe", "unlabelled", "stuffy", "conductivity", "highwater"]},
	light = {title = "Light and dark", sketch = "", note = "A cord, a bulb, a torch.", spots = ["lightswitch"], finds = ["stars"], ends = ["eyesadjusted", "disco"]},
	coat = {title = "Somebody's coat", sketch = "", note = "On my peg.", spots = ["coat"], finds = ["read_coatnote", "uv_coat_peg"], ends = []},
	axe = {title = "Fire axe", sketch = "axe", note = "Behind glass. For fires.", spots = ["fireaxe"], finds = [], ends = ["ow", "longway", "naturallight", "looting", "overkill", "betweenfloors"]},
	alarm = {title = "Fire alarm", sketch = "", note = "It doesn't un-pull.", spots = ["alarm"], finds = [], ends = ["evacuation", "highwater", "drill"]},
	camera = {title = "Camera, and foam", sketch = "", note = "It follows me. It says it doesn't.", spots = ["camera", "p_ext"], finds = [], ends = ["camerashy", "confession"]},
	board = {title = "Noticeboard", sketch = "", note = "Everything on it is meant for somebody else.", spots = ["noticeboard", "memo", "calendar"], finds = ["seen_memo", "read_calendar"], ends = ["hell"]},
	safety = {title = "Safety board and plaque", sketch = "", note = "The Company is very proud of a number.", spots = ["days", "plaque"], finds = ["seen_days", "read_plaque"], ends = ["zerodays"]},
	thermostat = {title = "Thermostat", sketch = "", note = "Nineteen degrees. Do not touch.", spots = ["thermostat"], finds = ["uv_under_paper"], ends = ["freshcoat", "coldstorage"]},
	portrait = {title = "Portrait of the Founder", sketch = "", note = "He's holding up his watch. It hangs very slightly crooked.", spots = ["painting"], finds = ["uv_founder_back", "uv_safe"], ends = []},
	safe = {title = "Safe", sketch = "safe", note = "Safe discovered behind portrait.", spots = ["safe"], finds = ["prog_archive"], ends = ["promotion", "restofsign"]},
	vent = {title = "Air vent", sketch = "", note = "Four screws. Something is scratched on the inside.", spots = ["vent"], finds = ["seen_vent", "prog_net", "uv_under_axe"], ends = ["wronggame", "ductwork"]},
	window = {title = "Boarded-up window", sketch = "", note = "We are eleven floors down.", spots = ["window"], finds = [], ends = ["naturallight"]},
	plant = {title = "Plant", sketch = "plant", note = "Bone dry. It leans towards the kettle.", spots = ["plant"], finds = [], ends = ["beanstalk"]},
	gerald = {title = "Gerald", sketch = "fish", note = "Regional Manager. Do not tap. He's sitting on something iron.", spots = ["tank"], finds = [], ends = ["review", "geraldsroom", "stolefish"]},
	vending = {title = "Vending machine", sketch = "vending", note = "One coin each. There's change in it if you look.", spots = ["vending", "vendtray", "vendkick"], finds = ["uv_vend", "prog_signal", "radio_canteen"], ends = ["likely", "outofstock", "looting", "lunchbreak", "onitsedge"]},
	radio = {title = "Radio", sketch = "radio", note = "Takes tapes as well.", spots = ["radio"], finds = ["radio_numbers", "radio_canteen", "forecast", "wave_static", "wave_numbers", "wave_weather", "wave_talk"], ends = ["disco", "goodlistener", "sideb", "numberslady"]},
	floor = {title = "Rug and hatch", sketch = "", note = "Rule six. Do not move the rug.", spots = ["rug", "hatch"], finds = [], ends = ["pleaseopen"]},
	mousehole = {title = "Hole in the skirting", sketch = "", note = "There's a light on in there. Green.", spots = ["mousehole"], finds = ["uv_skirting"], ends = ["scalemodel", "underfoot"]},
	wall = {title = "West wall", sketch = "", note = "Paper on paper. It sounds different in one place.", spots = ["hollow"], finds = ["uv_hollow", "read_binder_61"], ends = ["longway"]},
	shelf = {title = "Binders", sketch = "", note = "Seven. Somebody has dusted the last one.", spots = ["binders"], finds = ["read_binder_61", "read_binder_71", "read_binder_81", "read_binder_knocks", "read_binder_complaints", "read_binder_cats", "read_binder_dno"], ends = []},
	visitor = {title = "People who come by", sketch = "", note = "At three, at four and at six.", spots = [], finds = ["desk_inspection"], ends = ["delegation", "pauline", "underfoot"]},
	outside = {title = "Outside the room", sketch = "", note = "", spots = [], finds = [], ends = ["instincts", "donotquit", "cheater"]},
}

const NUMBERS := {"0": "The operator. Put me on hold.", "101": "Control.", "118": "Works.", "123": "The time.", "250": "Stores.", "304": "Me.", "404": "Personnel.", "418": "My relief.", "617": "Behind the door.",
	"999": "The emergency services.", "911": "The emergency services.", "112": "The emergency services.", "5550188": "Home.", "5550142": "Pizza.", "5550199": "The news desk."}


static var _where := _index_objects() ## find, ending and spot -> the object it belongs to first


static func _index_objects() -> Dictionary:
	var out := {}
	for id: String in OBJECTS:
		for list: String in ["spots", "finds", "ends"]:
			for x: String in OBJECTS[id][list]:
				if not out.has(list + ":" + x):
					out[list + ":" + x] = id
	return out


# ---------------------------------------------------------------- writing it down

## A click on something: the first one puts it in the book.
static func touch(g, id: String, _arg) -> void:
	if not g.panels:
		return
	var save: Dictionary = g.save
	if id == "painting" and not g.state.painting and not save.touched.has("safe"):
		_meet(g, "safe")
	if _where.has("spots:" + id) and not save.touched.has(id):
		_meet(g, id)
	var item = g.state.held
	if item != null and g.prompt(id).get("use", false):
		if not save.used.has(item):
			save.used[item] = {}
		if not save.used[item].has(id):
			save.used[item][id] = save.runs
			g.save_changed.emit(save)
			g.noted.emit(OBJECTS.axe.title if item == "axe" else _title("spots:" + id))


static func _meet(g, spot: String) -> void:
	var known: bool = OBJECTS[_where["spots:" + spot]].spots.any(func(x): return g.save.touched.has(x))
	g.save.touched[spot] = g.save.runs
	g.save_changed.emit(g.save)
	if not known:
		g.noted.emit(_title("spots:" + spot))


static func dialled(g, number: String) -> void:
	if g.panels and not g.save.dialled.has(number):
		g.save.dialled[number] = g.save.runs
		g.save_changed.emit(g.save)
		if NUMBERS.has(number):
			g.noted.emit(OBJECTS.phone.title)


static func tried(g, code: String) -> void:
	if g.panels and not g.save.tried.has(code):
		g.save.tried[code] = g.save.runs
		g.save_changed.emit(g.save)


static func found_out(g, id: String) -> void:
	var title := _title("ends:" + id.trim_prefix("lead_")) if id.begins_with("lead_") else _title("finds:" + id)
	if title != "":
		g.noted.emit(title)


static func _title(key: String) -> String:
	return OBJECTS[_where[key]].title if _where.has(key) else ""


# ---------------------------------------------------------------- reading it

static func met(g, id: String) -> bool:
	var o: Dictionary = OBJECTS[id]
	return o.spots.any(func(x): return g.save.touched.has(x)) or o.finds.any(func(x): return g.save.seen.has(x)) or o.ends.any(func(x): return g.save.found.has(x))


## 0 never met, 1 discovered, 2 investigated, 3 partly resolved, 4 complete. Counted from what was found, never set by hand.
static func state_of(g, id: String) -> int:
	if not met(g, id):
		return 0
	var o: Dictionary = OBJECTS[id]
	var ends: int = o.ends.filter(func(x): return g.save.found.has(x)).size()
	var finds: int = o.finds.filter(func(x): return g.save.seen.has(x)).size()
	if ends == o.ends.size() and finds == o.finds.size():
		return 4
	return 3 if ends > 0 else 2 if finds > 0 or o.ends.any(func(x): return g.save.seen.has("lead_" + x)) else 1


static func _new(g, ids: Array) -> bool:
	var order: Array = g.save.seen.keys()
	return ids.any(func(x): return order.find(x) >= int(g.save.read_upto))


static func _line(text: String, kind := "ink") -> Dictionary:
	return {t = text, k = kind}


static func _entry(id: String, title: String, lines: Array, state := 2, extra := {}) -> Dictionary:
	var e := {id = id, title = title, state = state, fresh = false, lines = lines, sketch = "", now = "", links = []}
	e.merge(extra, true)
	return e


static func pages(g, section: String) -> Array:
	match section:
		"Objects": return OBJECTS.keys().filter(func(id): return met(g, id)).map(func(id): return _object(g, id))
		"Observations": return _group(g, ["The room", "Voices", "The desk"])
		"Telephone": return _telephone(g)
		"Codes": return _codes(g)
		"Violet writing": return _group(g, ["Writing"])
		"Equipment": return _equipment(g)
		"Unresolved": return _unresolved(g)
		"Incident reports": return _reports(g)
	return []


static func _object(g, id: String) -> Dictionary:
	var o: Dictionary = OBJECTS[id]
	var save: Dictionary = g.save
	var lines := []
	if o.note != "":
		lines.append(_line(o.note))
	if id == "axe":
		lines.append_array(_axe(g))
	else:
		var with: Array = save.used.keys().filter(func(item): return o.spots.any(func(x): return save.used[item].has(x)))
		if not with.is_empty():
			lines.append(_line("Tried on it: %s." % ", ".join(with.map(func(i): return g._Codes.ITEMS[i].name.to_lower()))))
	for f: String in o.finds:
		if save.seen.has(f) and ENTRIES.has(f):
			lines.append(_line(ENTRIES[f].text, "code" if ENTRIES[f].group == "Numbers" else "ink"))
	for e: String in o.ends:
		if save.found.has(e):
			lines.append(_line("Report %d: %s" % [g._Endings.BY_ID[e].n, g._Endings.BY_ID[e].title], "typed"))
	var covered := 0
	for e: String in o.ends:
		if not save.found.has(e):
			if save.seen.has("lead_" + e):
				lines.append(_line(LEADS[e], "todo"))
			else:
				covered += 1
	for f: String in o.finds:
		covered += 0 if save.seen.has(f) else 1
	for i in mini(covered, 4): # how much is left is no secret, up to a point
		lines.append(_line(str(14 + (id.length() * 7 + i * 11) % 19), "hidden"))
	return _entry(id, o.title, lines, state_of(g, id), {sketch = o.sketch, now = tonight(g, id), fresh = _new(g, o.finds + o.ends.map(func(e): return "lead_" + e))})


static func _axe(g) -> Array:
	var out := []
	if g.save.used.has("axe"):
		var on: Array = g.save.used.axe.keys().map(func(x): return _title("spots:" + x)).filter(func(x): return x != "")
		out.append(_line("Used it on: %s." % ", ".join(on).to_lower()))
	return out


## How it stands in this night, which can be less than what the guard knows.
static func tonight(g, id: String) -> String:
	var s: Dictionary = g.state
	if not s.started or s.over:
		return ""
	match id:
		"safe": return "Tonight: open." if s.safe.open else "Tonight: locked." if s.painting else "Tonight the portrait still covers it."
		"portrait": return "Tonight: swung open." if s.painting else ""
		"axe": return "Tonight: I have it." if s.got.has("axe") else "Tonight: behind its glass." if s.axe_glass else "Tonight: the glass is broken."
		"locker": return "Tonight: open." if s.locker.open else "Tonight: locked."
		"monitor": return "Tonight: off." if not s.screen else "Tonight: program %s." % g._Machine.PROGRAMS[s.mon.prog].no if s.mon.prog != "" else "Tonight: cameras."
		"terminal": return "Tonight: logged in." if s.terminal["in"] else ""
		"punch": return "Tonight: punched in." if s.clocked_in else "Tonight: not punched in."
		"fusebox": return "Tonight, off: %s." % ", ".join({lights = "lights", maglock = "door magnet", lift = "lift", vent = "fan", console = "desk"}.values().filter(func(w): return not s.power[{"lights": "lights", "door magnet": "maglock", "lift": "lift", "fan": "vent", "desk": "console"}[w]])) if not (s.power.lights and s.power.maglock and s.power.lift and s.power.vent and s.power.console) else ""
		"year": return "Tonight it says %d." % s.year if s.year != 1987 else ""
		"plant": return "Tonight: watered %d times." % s.plant.drinks.size() if s.plant.drinks.size() > 1 else "Tonight: watered once." if s.plant.drinks.size() == 1 else ""
		"catflap": return "Tonight: she's in the room." if s.cat == "room" else "Tonight: I'm holding her." if g.has("cat") else ""
	return ""


static func _group(g, groups: Array) -> Array:
	var out := []
	for group: String in groups:
		var ids: Array = g.save.seen.keys().filter(func(x): return ENTRIES.has(x) and ENTRIES[x].group == group)
		if not ids.is_empty():
			out.append(_entry(group, {"The room": "In the room", "Voices": "What was said", "The desk": "About the desk", "Writing": "Under the violet lamp"}[group], ids.map(func(x): return _line(ENTRIES[x].text)), 2, {fresh = _new(g, ids)}))
	return out


static func _telephone(g) -> Array:
	var known := []
	var dead := []
	for n: String in g.save.dialled:
		if NUMBERS.has(n):
			known.append(_line("%s   %s" % [_spoken(n), NUMBERS[n]], "code"))
		else:
			dead.append(_spoken(n))
	var lines := known
	if not dead.is_empty():
		lines.append(_line("Nobody there: %s" % ", ".join(dead.slice(-18)), "gone"))
	var out := [] if lines.is_empty() else [_entry("rung", "Numbers I have rung", lines)]
	var not_yet := []
	if g.save.seen.has("read_phonecard"):
		for n: String in ["0", "101", "118", "123", "250", "404", "418"]:
			if not g.save.dialled.has(n):
				not_yet.append(_line(n, "todo"))
		not_yet.append(_line("9", "hidden"))
	if g.save.seen.has("read_photo") and not g.save.dialled.has("5550188"):
		not_yet.append(_line("555-0188, on the back of the photograph", "todo"))
	if g.save.touched.has("noticeboard"):
		for n: String in ["5550142", "5550199"]:
			if not g.save.dialled.has(n):
				not_yet.append(_line(_spoken(n) + ", on the noticeboard", "todo"))
	if g.save.seen.has("uv_phone") and not g.save.dialled.has("617"):
		not_yet.append(_line("617, in violet, under the telephone", "todo"))
	if not not_yet.is_empty():
		out.append(_entry("not_rung", "Seen somewhere, not rung yet", not_yet, 1))
	var said: Array = g.save.seen.keys().filter(func(x): return x.begins_with("ext_") or x in ["thru", "thru_shape"])
	if not said.is_empty():
		out.append(_entry("said", "What they said", said.map(func(x): return _line(ENTRIES[x].text)), 2, {fresh = _new(g, said)}))
	return out


static func _spoken(n: String) -> String:
	return n.left(3) + "-" + n.substr(3) if n.length() == 7 else n


static func _codes(g) -> Array:
	var out := []
	var ids: Array = g.save.seen.keys().filter(func(x): return ENTRIES.has(x) and ENTRIES[x].group == "Numbers")
	if not ids.is_empty():
		out.append(_entry("numbers", "Numbers I have come across", ids.map(func(x): return _line(ENTRIES[x].text, "code")), 2, {fresh = _new(g, ids)}))
	var went := []
	var waits := []
	var no := []
	for c: String in g.save.tried:
		var id: String = g._Codes.KEYPAD.get(c, "")
		if id != "" and g.save.found.has(id):
			went.append(_line("%s   %s" % [c, g._Endings.BY_ID[id].title], "code"))
		elif id != "" and g.save.seen.has("lead_" + id):
			waits.append(_line("%s   %s" % [c, LEADS[id]], "todo"))
		elif c == g._Codes.OFFICIAL_CODE:
			went.append(_line("7258   Lights a lamp.", "code"))
		elif g._Panels.CODES.has(c):
			went.append(_line("%s   Opens something on the desk." % c, "code"))
		elif id == "":
			no.append(c)
	if not waits.is_empty() or not went.is_empty():
		out.append(_entry("went", "On the keypad", went + waits))
	if not no.is_empty():
		out.append(_entry("no", "Not these", [_line(", ".join(no.slice(-40)), "gone")], 1))
	var progs: Array = g._Machine.PROGRAMS.keys().filter(func(p): return g.save.seen.has("prog_" + p))
	if not progs.is_empty():
		out.append(_entry("progs", "LOAD, at the terminal", progs.map(func(p): return _line("%s   %s" % [g._Machine.PROGRAMS[p].no, g._Machine.PROGRAMS[p].name.capitalize()], "code"))))
	if g.save.touched.has("safe"):
		out.append(_entry("safe", "The safe", [_line("8, 15, 61. It opened.", "code")] if g.save.seen.has("safe_open") else [_line("Combination unknown. Safe remains locked.", "todo")], 2 if g.save.seen.has("safe_open") else 1))
	return out


static func _equipment(g) -> Array:
	var out := []
	var progs := ["prog_cal", "prog_power", "prog_signal", "prog_archive", "prog_net", "prog_over"].filter(func(x): return g.save.seen.has(x))
	if g.save.touched.has("mu_slot") or not progs.is_empty():
		var lines: Array = progs.map(func(x): return _line(ENTRIES[x].text))
		for i in 6 - progs.size():
			lines.append(_line(str(16 + i * 3), "hidden"))
		out.append(_entry("cards", "Cards for the big screen", lines, 4 if progs.size() == 6 else 3 if progs.size() > 0 else 1, {sketch = "monitor", fresh = _new(g, progs)}))
	var covers: Array = g.save.seen.keys().filter(func(x): return x.begins_with("panel_"))
	if not covers.is_empty():
		var lines: Array = covers.map(func(x): return _line(ENTRIES[x].text))
		for i in mini(4, 10 - covers.size()):
			lines.append(_line(str(12 + i * 5), "hidden"))
		out.append(_entry("covers", "Covers on the desk", lines, 4 if covers.size() == 10 else 3, {fresh = _new(g, covers)}))
	return out


static func _unresolved(g) -> Array:
	var by := {}
	for x: String in g.save.seen:
		if x.begins_with("lead_") and not g.save.found.has(x.trim_prefix("lead_")):
			var o: String = _where.get("ends:" + x.trim_prefix("lead_"), "outside")
			by[o] = by.get(o, []) + [x]
	return by.keys().map(func(o): return _entry(o, OBJECTS[o].title, by[o].map(func(x): return _line(LEADS[x.trim_prefix("lead_")], "todo")), 2, {fresh = _new(g, by[o]), links = [o]}))


static func _reports(g) -> Array:
	var out := []
	for drawer: String in g._Endings.DRAWERS:
		var all: Array = g._Endings.LIST.filter(func(e): return e.drawer == drawer)
		var have: Array = all.filter(func(e): return g.save.found.has(e.id))
		var lines: Array = all.map(func(e): return _line("%d   %s" % [e.n, e.title], "typed") if g.save.found.has(e.id) else _line(str(8 + (e.n * 7) % 15), "hidden"))
		out.append(_entry(drawer, "%s   %d of %d" % [drawer, have.size(), all.size()], lines, 4 if have.size() == all.size() else 3 if not have.is_empty() else 1))
	return out


## One nudge for a guard who is stuck: something they began and did not finish. Never how.
static func pointer(g) -> String:
	var open: Array = g.save.seen.keys().filter(func(x): return x.begins_with("lead_") and not g.save.found.has(x.trim_prefix("lead_")))
	if not open.is_empty():
		return "I'm standing there, looking puzzled. " + LEADS[open[int(g.save.runs) % open.size()].trim_prefix("lead_")]
	var begun: Array = OBJECTS.keys().filter(func(id): return id != "outside" and state_of(g, id) in [1, 2])
	return "" if begun.is_empty() else "I keep going back to one thing: %s. I never finish there." % OBJECTS[begun[int(g.save.runs) % begun.size()]].title.to_lower()
