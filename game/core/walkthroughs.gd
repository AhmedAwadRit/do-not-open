class_name Walkthroughs
extends RefCounted
## SPOILERS. One solution per ending. Used by the tests, and to drive the real game by itself.
##
## A walkthrough is a string of steps, "verb argument", separated by semicolons:
##   do SPOT [ARG]          put away what you are holding (unless there is an ARG) and use the spot
##   do SPOT with ITEM      use the spot with something from your pockets ("none" = empty hands)
##   pick TEXT              the menu choice that contains TEXT
##   self ITEM              use an item on yourself
##   wait SECONDS           until MINUTE (of the night; answers any menu with its first choice)
##   term LINE   look SPOT   see SPOT (with the violet lamp)   press SPOT   away SECONDS   close
##   start (a new shift)    title (go home from the title screen)    findall    fast (no waiting first)
## Shorthand, spelled out by expand() so that every step that runs is one call to the game:
##   sit   key CODE   draw DOTS   dial NUMBER   vend SLOT   matrix PICTURE   colour ok|bad   roman KEYS   year YEAR   flash TIMES
## The big monitor and what answers (these look at how things stand when their turn comes, so they are one step each):
##   knobs A,B,C            set the three knobs     wave STATION   show the station its own wave and SEND
##   channel N              turn the big monitor to this camera
##   lay records|door|lift  turn the relays         echo knocks|flashes   wait for what the door does, and do it back
## "key NOW" and "year NOW" use the game's own now().
##
## If the desk has covers (g.panels), expand() puts the steps that open one in front of the first step that needs it.

const _Codes := preload("res://core/codes.gd")
const _World := preload("res://core/world.gd")
const _Panels := preload("res://core/panels.gd")
const _Machine := preload("res://core/machine.gd")

const LEAD_IN := 21.0 ## seconds to let pass before the first step, so that opening the door is not a speed record

const _COIN := "do chair; pick cushion"
const _FOOD := "do drawer1; do p_fishfood"
const _AXE := "do fireaxe; do fireaxe"
const _BRASS := "do plant"
const _LOCKER := "do locker 0; do locker 0; do locker 0; do locker 2; do locker 2; do locker 2; do locker 2"
const _TEA := "do p_mug; do kettle with none; wait 7; do kettle with mug"
const _SCREWDRIVER := _COIN + "; do vending with coin; vend C3; do vendtray"
const _SMALL := _COIN + "; do vending with coin; vend D4; do vendtray; self smallcan"
const _IRON := _FOOD + "; do tank with fishfood; do tank with none; pick Reach"
const _TAPE := _BRASS + "; do drawer2 with brasskey; do p_tape"
const _LAMP := _LOCKER + "; do p_torch; do smoke"
const _CAT := _COIN + "; do vending with coin; vend B1; do vendtray; do catflap with sandwich; wait 20; do cat"
const _SAFE := "do painting; do safe 8; do safe 15; do safe 61"
const _LOGIN := "term gerald"
const _S := "draw 321456987"
const _TURN := "do wheel; wait 3"
const _KEY_IN := "do keyhole with ironkey"
const _LETTERS := "do p_pen; wait 42; do letterbox with none; pick Who are; wait 25; do letterbox with none; pick The same; wait 25; do letterbox with none; pick breakfast"
const _START_CLOCK := "do redbutton; do redbutton"
const _HIDDEN := "do plant; do painting; do fusebox; do memo; " + _LOCKER
const _TOP_UP := "do plant with mug_tea; do kettle with mug"
const _CAL := "do p_pc_cal; do mu_slot with pc_cal; knobs 2,7,4"
const _POWER := "do fusebox; do p_pc_power; do mu_slot with pc_power"
const _FILE := _SAFE + "; do p_pc_archive; do mu_slot with pc_archive"
const _NET := _SCREWDRIVER + "; do vent with screwdriver; do p_pc_net; do mu_slot with pc_net"
const _WAVE := _COIN + "; do vending with coin; vend C4; do vendtray; do mu_slot with pc_signal; do radio power"
const _FISH := _FOOD + "; do p_mug; do tank with fishfood; do tank with mug"
## The way to the black card, from the four guards' numbers to a box in the lift, and the three things the interlock wants.
const _LIVE := _FILE + "; year 1964; key 9361; dial 250; pick O-7; wait 25; do p_parcel; do p_redcard; do mu_slot with pc_over; do mu_slot with redcard; do linebox WORKS; do fusebox lift; do mu_send"
const _FIGURE := "do cctv; sit; until 150; do chair; look lift; wait 1"

## One legal way to open each cover from the start of a night. OTHER is the second way of the design.
const OPEN := {
	shape = "do cctv; wait 2",
	array = "do mains; do pn_array; do mains",
	colour = "do radio power; do radio 89.1; wait 2; do radio power",
	keys = "dial 101; pick instructions; wait 3",
	year = "key 1987",
	lid = _COIN + "; do pn_lid with coin",
	eye = "do screen; do flashlight; wait 3; do flashlight; do screen; do pn_eye",
	reset = "key 8001; key 8002; key 8003; wait 3; do pn_reset",
	logger = "do pn_logger 4; do pn_logger 1; do pn_logger 3; do pn_logger 2",
	line = "key 8162",
}
const OTHER := {
	shape = "do pn_shape; dial 118; pick LIFT; wait 2; do pn_shape",
	array = "do pn_array; dial 118; pick ISOLATE; wait 2; do pn_array",
	colour = "dial 0; wait 4; do phone H",
	keys = "do alarm; wait 2",
	year = "do pn_year; dial 118; pick CONFIRM; wait 2; do pn_year",
	lid = _COIN + "; do vending with coin; vend B2; do vendtray; do pn_lid with cola; wait 3",
	eye = "do fusebox maglock; wait 1; do fusebox maglock; do pn_eye",
	reset = _BRASS + "; do pn_reset with brasskey",
	logger = _TAPE + "; do pn_logger with tape",
	line = "until 304; do pn_line",
}

static var LIST: Dictionary = _build()


static func _times(n: int, step: String) -> String:
	return "; ".join(range(n).map(func(_i): return step))


static func _hidden_buttons(order: Array) -> String:
	return _HIDDEN + "; " + "; ".join(order.map(func(n): return "do hb%d" % n)) + "; wait 2"


static func _build() -> Dictionary:
	var w := {}

	# The Shift
	w.notforme = "do lift; pick Take"
	w.abandoned = "wait 35; do lift; pick Take"
	w.exemplary = "do punch; sit; until 360; do lift"
	w.endofshift = "do punch; do door; sit; until 360; do lift"
	w.unpaid = "sit; until 360; do lift"
	w.overtime = "sit; until 360; sit; until 420"
	w.letgo = "do redbutton; do redbutton; do redbutton; do fireaxe; do smoke; wait 4"
	w.promotion = _SAFE + "; do p_redcard; " + _NET + "; lay lift; do lift with redcard"
	w.betweenfloors = _AXE + "; do fusebox; do fusebox lift; do lift with axe; wait 2"
	w.stolecat = _CAT + "; do lift with none; pick Take"
	w.stolefish = _FOOD + "; do p_mug; do tank with fishfood; do tank with mug; do lift with none; pick Take"
	w.fasthands = _times(6, "do clock; pick Wind")
	w.longestshift = "do clock; pick Take the battery; sit; wait 50"

	# The Keypad
	for code: String in _Codes.KEYPAD:
		w[_Codes.KEYPAD[code]] = "key %s; wait 2" % code
	w.factory = "key 0000; wait 2; do reset; wait 3"
	w.audit = "key 1234; wait 7; do phone; pick 0417; wait 1; pick Gerald; wait 1; pick Yes; wait 1"
	w.ribbon = "year 1961; key 1961; wait 2"
	w.geraldsroom = _FISH + "; key 0314; wait 2"
	w.personal = "do punch; key 0417; wait 2"
	w.tomorrow = "key 0600; until 301; wait 3"
	w.hell = _POWER + "; do fusebox lift; knobs 0,3,0; do mu_send; " + _times(11, "do thermostat 1") + "; key 7734; wait 2"
	w.reunion = _FILE + "; year 1961; knobs 1,0,0; wait 1; year 1971; wait 1; year 1974; wait 1; year 1985; wait 1; key 9361; wait 2"
	w.zerodays = _SCREWDRIVER + "; key 8395; wait 2; do days with screwdriver; wait 3"
	w.rollover = "key 9999; wait 2; key 0001; wait 3"
	w.numberslady = _WAVE + "; do radio 97.3; wave numbers; key 6209; wait 2"
	w.counting = "until 120; wait 12; key 3142; echo knocks; wait 2"
	w.punctual = "do punch; key NOW; wait 2"
	w.bruteforce = "; ".join(range(1, 11).map(func(n): return "key 80%02d" % n)) + "; wait 2"
	w.everynumber = _TEA + "; do keypad with mug_tea; wait 2"

	# The Locks
	w.smallerdoor = "key 7258; " + _TURN
	w.mops = "; ".join([_IRON, _KEY_IN, _TURN])
	w.wetpaint = "; ".join([_S, _TURN])
	w.behindyou = "; ".join(["key 7258", _IRON, _KEY_IN, _TURN])
	w.signage = "; ".join(["key 7258", _S, _TURN])
	w.breathesin = "; ".join([_S, _IRON, _KEY_IN, _TURN])
	w.stillwarm = "; ".join(["key 7258", _S, _IRON, _KEY_IN, _TURN])
	w.bothsides = "; ".join([_LETTERS, _LAMP, "see keypad; wait 25; do letterbox with none; pick 7258; wait 14; do letterbox with none; pick Fold; key 7258", _S, _IRON, _KEY_IN, "look monitor; until 301", _TURN])
	w.upperbody = _times(10, "do wheel")
	w.wrongkey = _BRASS + "; do keyhole with brasskey; wait 2"
	w.spareKey = "do mat; do p_matkey; do fusebox; do fusebox maglock; do keyhole with matkey; wait 3"
	w.unhinged = _SCREWDRIVER + "; " + _times(3, "do hinge with screwdriver") + "; wait 2"
	w.naproom = "do fusebox; do fusebox vent; draw 1235789; wait 2"
	w.itsyou = "draw 1478963; wait 2; channel 4; wait 3"
	w.inward = "draw 123698745; wait 2; " + _times(3, "do chair; pick Spin") + "; wait 3"
	w.planetarium = "draw 42685; wait 2; do screen; do flashlight; wait 3"
	w.miso = _CAT + "; draw 7415369; wait 2"
	w.smallest = _COIN + "; do vending with coin; vend D4; do vendtray; draw 5; wait 2; self smallcan; wait 3"

	# The Buttons
	w.softboiled = _START_CLOCK + "; wait 61"
	w.showingoff = _START_CLOCK + "; wait 58; do redbutton"
	w.paused = _START_CLOCK + "; do fusebox console"
	w.notmyproblem = _START_CLOCK + "; do lift; pick Take"
	w.compulsion = _times(26, "do redbutton")
	w.deadman = "do redbutton; press redbutton; wait 9"
	w.itwasthecat = _CAT + "; do redbutton with none; do redbutton with cat; wait 2"
	w.inorder = _hidden_buttons([1, 2, 3, 4, 5, 6, 7])
	w.backwards = _hidden_buttons([7, 6, 5, 4, 3, 2, 1])
	w.gold = _hidden_buttons([2, 1, 3, 4, 5, 6, 7]) + "; do gold"
	w.overkill = _AXE + "; do redbutton with axe"
	w.followwire = _SCREWDRIVER + "; do pedestal with screwdriver; do rug with none; do mousehole; do fusebox; wait 4"
	w.response = _TAPE + "; do radio with tape; pick side A; wait 40; do panic; wait 95; do phone with none; pick Marzipan; wait 4"

	# The Telephone
	w.hold = "dial 0; wait 31"
	w.emergency = "dial 999; wait 5; dial 999; wait 3"
	w.longdistance = "do radio power; do radio 93.7; wait 2; do radio power; dial 617; wait 5; pick wall; wait 1; pick Drizzle; wait 1; pick rain; wait 1"
	w.foryou = "dial 304; wait 3; pick Who; wait 1; pick 0417; wait 1; pick Grey; wait 1"
	w.mother = _COIN + "; do vending with coin; vend A1; do vendtray; self crisps; dial 5550188; pick Yes; pick guard; pick knows; wait 1"
	w.press = _WAVE + "; do radio 101.9; wave talk; do radio power; dial 5550199; pick door; wait 3"
	w.grievance = "dial 617; wait 5; pick wall; pick know; wait 3; dial 404; pick The door; pick 617; wait 3"
	w.employee = "do p_pen; wait 42; do letterbox with none; pick Keep; dial 101; pick writing; wait 4"
	w.pauline = "sit; until 180; wait 1; do phone; pick Speaking; pick miss; pick both; wait 1"
	w.confession = "do p_ext; do camera with extinguisher; dial 101; pick opened; wait 3"

	# The Machines
	w.sudo = _NET + "; lay door; " + _LOGIN + "; term open door; term marzipan; wait 3"
	w.deleted = _NET + "; lay records; " + _LOGIN + "; term delete 0417; wait 3"
	w.nestedgame = _LOGIN + "; term run dno; term lift mat; term take key; term open door; wait 2"
	w.replyall = _LOGIN + "; term replyall; term yes; wait 3"
	w.roster = _NET + "; lay records; " + _LOGIN + "; term roster end now; wait 3"
	w.channelfour = _CAL + "; " + _times(4, "do cctv") + "; wait 26"
	w.nothinghappens = _LOGIN + "; term xyzzy; wait 3"
	w.disco = "do chair; pick Spin; do radio power; do radio 89.1; " + _times(8, "do lightswitch")
	w.goodlistener = _WAVE + "; do radio 106.6; wave static; wait 36"
	w.sideb = _TAPE + "; do radio with tape; pick side B; wait 15"

	# Through the Slot
	w.handshake = "do p_pen; wait 42; do letterbox with none; pick Who are; do letterbox; pick Reach"
	w.theirturn = _IRON + "; do letterbox with ironkey; wait 3"
	w.accepted = "do drawer1; do p_resign; do p_pen; self resign; do letterbox with resign_signed; wait 3"
	w.policy = "do handbook; pick Take; do kettle with none; wait 7; do kettle with handbookc; close; do letterbox with handbookc; wait 3"
	w.identity = "do punch; do letterbox with keycard; wait 3"
	w.mixtape = _TAPE + "; do letterbox with tape; wait 3"
	w.lightreading = _LAMP + "; do letterbox with torch; wait 3"
	w.penpals = _LETTERS + "; sit; until 360; do lift"
	w.dingdong = _LOCKER + "; do bell; do locker; wait 3"
	w.twobits = _times(5, "do door") + "; wait 2"
	w.knockknock = "do intercom; pick Knock; wait 1.5; pick Door; wait 1.5; pick ...; wait 2"
	w.please = _times(3, "do intercom; pick Please") + "; wait 2"
	w.staring = "do bell; wait 2; do peephole; wait 15"
	w.extralarge = "dial 5550142; pick Extra; wait 45; do p_pizza; do catflap with pizza; wait 2"
	w.restofsign = _SAFE + "; do p_signhalf; do sign with signhalf; wait 2"
	w.throughflap = _SMALL + "; do catflap"
	w.watchedpot = "do kettle; wait 7; look door; wait 42"
	w.delegation = "sit; until 240; wait 4; pick See; wait 4"

	# Damage to Property
	w.ow = _AXE + "; " + _times(5, "do door with axe")
	w.longway = _AXE + "; do fusebox; do fusebox lights; " + _times(3, "do hollow with axe")
	w.evacuation = "do alarm; do lift; pick Take"
	w.highwater = "do fusebox; do fusebox lift; do alarm; wait 61"
	w.failsafe = "do fusebox; do fusebox lights; do fusebox maglock; wait 4"
	w.unlabelled = "do fusebox; do fusebox lift; do fusebox maglock; do fusebox mystery; wait 1"
	w.eyesadjusted = "do screen; do flashlight; wait 61"
	w.freshcoat = _POWER + "; do fusebox lift; do fusebox vent; knobs 0,4,0; do mu_send; " + _times(19, "do thermostat 1") + "; wait 65"
	w.coldstorage = _POWER + "; do fusebox lift; knobs 0,3,0; do mu_send; " + _times(15, "do thermostat -1") + "; wait 65"
	w.stuffy = "do fusebox; do fusebox vent; sit; wait 60; do chair; pick Sit; wait 40"
	w.naturallight = _AXE + "; " + _times(3, "do window with axe") + "; wait 1"
	w.conductivity = _TEA + "; do fusebox with mug_tea; wait 1"
	w.looting = _AXE + "; do vending with axe; wait 1"
	w.camerashy = "do p_ext; do camera with extinguisher; wait 85"

	# Around the Room
	w.dizzy = _times(10, "do chair; pick Spin")
	w.asleep = "do fusebox; do fusebox vent; do screen; sit; do flashlight; wait 6"
	w.beanstalk = "; ".join([_TEA, _TOP_UP, "wait 45", _TOP_UP, "wait 45", _TOP_UP, "do plant"])
	w.review = _FOOD + "; do tank with fishfood; until 61; do tank with fishfood; until 121; do tank with fishfood; wait 2"
	w.pleaseopen = "do rug; do hatch"
	w.afteryou = "do flashlight; " + _times(5, "do mirror")
	w.likely = _times(5, "do vendkick")
	w.outofstock = _COIN + "; do vendtray; do coat; close; do vending with coin; vend A1; do vendtray; do vending with coin; vend A2; do vendtray; do vending with coin; vend B1; do vendtray; vend F6; wait 2"
	w.ductwork = _SCREWDRIVER + "; do vent with screwdriver; do vendtray; do vending with coin; vend D4; do vendtray; self smallcan; do vent with none"
	w.scalemodel = _SMALL + "; do mousehole"
	w.underfoot = _SMALL + "; until 240; wait 4"
	w.lunchbreak = _COIN + "; do vendtray; do coat; close; do vending with coin; vend A1; do vendtray; do vending with coin; vend A2; do vendtray; do vending with coin; vend B1; do vendtray; self crisps; self chocolate; self sandwich; wait 2"
	w.fifthcup = _TEA + "; " + _times(4, "self mug_tea; do kettle with mug") + "; self mug_tea; wait 2"
	w.hideseek = _LOCKER + "; do locker; wait 90"
	w.duet = _times(4, "do drawer3") + "; do p_duck; " + _times(12, "self duck") + "; wait 2"
	w.onitsedge = _COIN + "; " + _times(3, "self coin; wait 2")
	w.everyrule = "do redbutton; do redbutton; do redbutton; do intercom; pick What; do tank; pick Tap; do rug; do chair; pick Spin; do thermostat 1; dial 5550188; pick Hang; do door; do chair; pick cushion; do vending with coin; vend A1; do vendtray; do letterbox with crisps; key 0000; wait 2"

	# The Console
	w.allon = _CAL + "; matrix allon; wait 2"
	w.drawadoor = _CAL + "; matrix drawadoor; wait 2; do mu_send; wait 3"
	w.smile = _CAL + "; do cctv; matrix smile; wait 2"
	w.xmarks = _CAL + "; matrix xmarks; wait 2"
	w.goodpupil = "colour ok; wait 1"
	w.simondidnt = _times(3, "colour bad")
	w.liftoff = _LIVE + "; roman 321; wait 3"
	w.drill = "do alarm; wait 2; roman 312; wait 2"
	w.bedrock = _FILE + "; do fusebox lift; year 1900; wait 1; do mu_send; wait 4"
	w.delivery = "do p_pen; " + _FILE + "; year 1960; wait 1; do mu_send; wait 4"
	w.rolledover = "do clock; pick Take the battery; " + _FILE + "; year 2000; wait 1; do mu_send; wait 4"
	w.yourtime = _FILE + "; year NOW; wait 1; do mu_send; key NOW; wait 4"
	w.museumpiece = _FILE + "; year 2099; wait 1; do mu_send; sit; wait 4"
	w.wesaid = "do flap; do green1; do green2; do green3; do green4; wait 2"
	w.blinkfirst = "do shutter; wait 41"
	w.resetting = _times(3, "do reset")
	w.behindme = _FIGURE + "; wait 57"
	w.offscreen = _FIGURE + "; do screen; wait 31"
	w.signal = "look door; flash 9; echo flashes; wait 1"

	# Outside the Room
	w.instincts = "title"
	w.statue = "look lift; wait 121"
	w.lookedaway = "look door; away 25"
	w.donotquit = "do quit"
	w.cheater = "do konami"
	w.coat = "fast; key 0000; wait 2"
	w.habit = _times(2, "do quit; start; wait 21") + "; do quit"
	w.nothingleft = "findall; start; wait 21; do door"
	return w


## How long to wait after start() before running the steps.
static func lead_in(id: String) -> float:
	return 0.0 if LIST[id].begins_with("fast") else LEAD_IN


## One dictionary per step: {label, verb, rest, run}. run() does the step at once and returns "" or what went wrong.
static func compile(id: String, g) -> Array[Dictionary]:
	var steps: Array[Dictionary] = []
	for label in expand(LIST[id], g):
		var verb := label.get_slice(" ", 0)
		var rest := label.substr(verb.length() + 1)
		steps.append({label = label, verb = verb, rest = rest, run = _run.bind(g, verb, rest)})
	return steps


## Plays a walkthrough from the start of a shift. Returns the ending it reached, or what went wrong.
static func play(id: String, g) -> String:
	g.start()
	g.tick(lead_in(id))
	for step in compile(id, g):
		if g.state.over and step.verb != "start":
			break
		var problem: String = step.run.call()
		if problem != "":
			return "at \"%s\": %s" % [step.label, problem]
	return g.state.over if g.state.over else "no ending"


## Spells out the shorthand, and uncovers what is covered.
static func expand(script: String, g) -> PackedStringArray:
	var out := _spell(script, g)
	return _uncover(out, g) if g.panels else out


## The steps that make this cover open, whatever state it is in.
static func opening(id: String, g) -> String:
	return "" if g.panel_open(id) else "do pn_" + id if g.state.panels[id] > 0.0 else OPEN[id]


## The covers that are in the way of these steps, in the order they come up.
static func covers(script: String, g) -> Array:
	var out := []
	for label in _spell(script, g) if g.panels else PackedStringArray():
		var id: String = _Panels.COVERS.get(label.get_slice(" ", 1), "") if label.begins_with("do ") else ""
		if id != "" and id not in out and not g.panel_open(id):
			out.append(id)
	return out


static func _uncover(steps: PackedStringArray, g) -> PackedStringArray:
	var out: PackedStringArray = []
	var done := {}
	for label in steps:
		var id: String = _Panels.COVERS.get(label.get_slice(" ", 1), "") if label.begins_with("do ") else ""
		if id != "" and not done.has(id) and not (id == "keys" and ("do mu_slot with redcard" in steps or "do alarm" in steps)): # those open that one by themselves
			done[id] = true
			out.append_array(_spell(opening(id, g), g))
		out.append(label)
	return out


static func _spell(script: String, g) -> PackedStringArray:
	var out: PackedStringArray = []
	var year: int = g.state.get("year", _Codes.YEAR)
	for label in script.split("; ", false):
		var verb := label.get_slice(" ", 0)
		var rest := label.substr(verb.length() + 1)
		match verb:
			"sit":
				out.append_array(["do chair", "pick Sit"])
			"key":
				if rest == "NOW":
					var d: Dictionary = g.now.call()
					rest = "%02d%02d" % [d.hour, d.minute]
				for k in rest:
					out.append("do keypad " + k)
			"draw":
				out.append("do pattern " + ",".join(rest.split("")))
			"dial":
				for k in rest:
					out.append("do phone " + k)
				out.append("do phone D")
			"vend":
				for k in rest:
					out.append("do vending " + k)
				out.append("wait 0.1")
			"matrix":
				var lamps := "".join(_Codes.PICTURES[rest])
				for i in lamps.length():
					if lamps[i] == "#":
						out.append("do matrix %d" % i)
			"colour":
				_expand_colour(out, rest == "ok")
			"roman":
				for k in rest:
					out.append("do roman " + k)
			"year":
				var to: int = int(g.now.call().year) if rest == "NOW" else rest.to_int()
				_expand_year(out, year, to)
				year = to
			"flash":
				for i in rest.to_int():
					out.append("do flashlight")
			_:
				out.append(label)
	return out


## ok: all six rounds. Otherwise: wake it up, listen, and get the first note wrong.
static func _expand_colour(out: PackedStringArray, ok: bool) -> void:
	out.append("do colour 0")
	for n in range(1, _Codes.TUNE_ROUNDS + 1 if ok else 2):
		out.append("wait %.2f" % (_World.tune_seconds(n + 1) + (0.1 if n == 1 else 0.8)))
		if not ok:
			out.append("do colour %d" % ((_Codes.TUNE[0] + 1) % 4))
			return
		for c: int in _Codes.TUNE.slice(0, n + 1):
			out.append("do colour %d" % c)


static func _expand_year(out: PackedStringArray, from: int, to: int) -> void:
	while absi(to - from) > 5:
		var step := 10 if to > from else -10
		if from + step < _Codes.YEAR_MIN or from + step > _Codes.YEAR_MAX:
			break
		from += step
		out.append("do year %d" % step)
	while from != to:
		var step := 1 if to > from else -1
		from += step
		out.append("do year %d" % step)


static func _run(g, verb: String, rest: String) -> String:
	match verb:
		"do": return _do(g, rest)
		"pick": return _pick(g, rest)
		"self":
			if not g.has(rest):
				return "not carrying " + rest
			g.state.held = rest
			g.self_use()
		"wait": g.tick(rest.to_float())
		"until": _until(g, rest.to_float())
		"term": g.act("terminal", rest)
		"close": g.close_read()
		"look": g.look_at_spot(rest)
		"see": g.uv_seen(rest)
		"press": g.press(rest)
		"away": g.was_away(rest.to_float())
		"knobs": _knobs(g, Array(rest.split(",")).map(func(n): return n.to_int()))
		"channel":
			for i in 5:
				if g.state.ch != rest.to_int() or g.state.mon.view != "cam":
					g.act("cctv")
		"wave":
			_knobs(g, _Machine.WAVES[rest])
			g.act("mu_send")
		"lay":
			for r: Array in _Machine.solve(g.state.mon, rest):
				_knobs(g, [r[1], r[0], 0])
				for i: int in r[2]:
					g.act("mu_send")
			if not _Machine.linked(g, rest):
				return "no line to " + rest
		"echo": return _echo(g, rest == "knocks")
		"start": g.start()
		"title":
			g.reset()
			g.end("instincts")
		"findall":
			for id: String in LIST:
				if id != "nothingleft":
					g.save.found[id] = 1
		"fast": pass
		_: return "no such verb"
	return ""


static func _do(g, rest: String) -> String:
	var words := rest.split(" ")
	var spot := words[0]
	var arg: Variant = null
	if words.size() == 3 and words[1] == "with":
		if words[2] == "none":
			g.state.held = null
		elif g.has(words[2]):
			g.state.held = words[2]
		else:
			return "not carrying " + words[2]
	elif words.size() == 2:
		arg = _value(spot, words[1])
	else:
		g.state.held = null
	if not g.visible(spot):
		return spot + " is not there"
	g.act(spot, arg)
	return ""


static func _knobs(g, to: Array) -> void:
	for i in 3:
		for n in 10:
			if g.state.mon.k[i] != to[i] and _Machine.LIMIT[g.state.mon.prog][i] > 1:
				g.act("mu_" + "abc"[i], 1)


## Waits for the door's knocks or flashes, and gives the same number back.
static func _echo(g, knocks: bool) -> String:
	var tags: Dictionary = g.state.tags
	var what := "count" if knocks else "flash"
	for i in 80:
		if tags.has(what + "_to") and g.state.real > tags[what + "_from"] + 0.3:
			break
		g.tick(0.25)
	if not tags.has(what + "_to"):
		return "nothing to echo"
	for i: int in tags[what + "_to"]:
		g.act("door" if knocks else "flashlight")
		g.tick(0.5)
	g.tick(3.5)
	return ""


static func _value(spot: String, word: String) -> Variant:
	if spot == "pattern":
		return Array(word.split(",")).map(func(d): return d.to_int())
	if word.is_valid_int():
		return word.to_int()
	if word.is_valid_float():
		return word.to_float()
	return word


static func _pick(g, text: String) -> String:
	if g.state.menu == null:
		return "no menu"
	var choices: Array = g.state.menu.choices
	for i in choices.size():
		if choices[i].t.contains(text):
			g.choose(i)
			return ""
	return "no such choice in " + " | ".join(choices.map(func(c): return c.t))


static func _until(g, minute: float) -> void:
	for i in 20000:
		if g.state.t >= minute or g.state.over:
			return
		g.poke()
		if g.state.menu != null:
			g.choose(0)
		g.tick(0.25)
