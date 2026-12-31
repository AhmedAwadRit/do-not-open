class_name Endings
extends RefCounted
## Every ending in the game. The order here is the number on the incident report.
## scene: how the view stages it. hint: what the player gets for spending a hint.

static var LIST: Array = _build()
static var BY_ID: Dictionary = _index()
static var DRAWERS: Array = _drawers()
static var TOTAL: int = LIST.size()


static func _add(out: Array, drawer: String, blurb: String, id: String, title: String, text: String, hint: String, scene: Dictionary) -> void:
	out.append({id = id, n = out.size() + 1, drawer = drawer, blurb = blurb, title = title, text = text, hint = hint, scene = scene})


static func _index() -> Dictionary:
	var out := {}
	for e: Dictionary in LIST:
		out[e.id] = e
	return out


static func _drawers() -> Array:
	var out := []
	for e: Dictionary in LIST:
		if not out.has(e.drawer):
			out.append(e.drawer)
	return out


static func _build() -> Array:
	var out: Array = []
	var d: String
	var b: String

	# --------------------------------------------------------------------
	d = "The Shift"
	b = "Turning up, clocking in, going home."
	_add(out, d, b, "notforme", "Not For Me",
		"You were a guard for about as long as it takes to boil an egg. The lift goes up. Behind you, very faintly, something that had been holding its breath stops holding it.",
		"The lift works in both directions. So do new jobs.",
		{cam = "lift"})
	_add(out, d, b, "abandoned", "Abandoned Post",
		"You leave the door by itself. It has never been by itself before. By the time the lift reaches the lobby, it has already started to wonder what else it could be.",
		"Stay a while. Then don't.",
		{cam = "lift"})
	_add(out, d, b, "exemplary", "Exemplary",
		"You touched nothing. You opened nothing. You sat with your back to it for six hours and at no point did you become interesting. The Company has never had one of you before and is not certain it wants another.",
		"Clock in. Break no rules, press nothing, leave the door alone, and go home at six.",
		{cam = "lift", fade = "#f3efe2"})
	_add(out, d, b, "endofshift", "End of Shift",
		"Six o'clock. The door is closed, which is the job. Everything else that happened down here is between you, the room and whoever reads the camera footage.",
		"Just get to 06:00 and take the lift. Nobody said you had to behave.",
		{cam = "lift"})
	_add(out, d, b, "unpaid", "Unpaid",
		"Payroll has no record of you. There is no card with your name punched at midnight, so nobody guarded the door last night. Payroll would like to know who the hell was in there, then.",
		"Work the whole shift. Skip the paperwork by the lift.",
		{cam = "lift"})
	_add(out, d, b, "overtime", "Overtime",
		"Your relief waits in the lift until seven, then eight. You wave them off. You have a system now. You have a chair. In the photograph they take for your fortieth year, the door is slightly out of focus, as if it moved.",
		"Six o'clock is a suggestion. Stay put.",
		{cam = "sit", fade = "#e9a0ad"})
	_add(out, d, b, "letgo", "Let Go",
		"Three strikes. Control reads you the full list, including one you had hoped the camera missed. Two men carry you to the lift by your elbows. The door looks, if anything, sorry to see you leave.",
		"Damage enough Company property while the camera is watching.",
		{cam = "lift", fx = "alarm"})
	_add(out, d, b, "promotion", "Promotion",
		"The red card goes to a floor that isn't on the panel. There is a desk with a microphone, a screen showing a small dark room covered in paper, and a note: SAY AS LITTLE AS POSSIBLE. On the screen, the lift opens and somebody new steps out. \"Welcome,\" you say, \"to your first shift.\"",
		"Management keeps its keycard somewhere with a dial on it. The floor it's for isn't connected. Lines can be laid.",
		{cam = "lift", fade = "#c9a24b"})
	_add(out, d, b, "betweenfloors", "Between Floors",
		"You kill the lift, then take an axe to its doors. Behind them is a shaft, a ladder, and forty years of guards who also did not want to use the phone. They budge up to make room.",
		"The lift is only a lift while it has power. Then it is two doors and a hole.",
		{cam = "fall", fade = "#0b0d0c"})
	_add(out, d, b, "stolecat", "Gross Misconduct (Cat)",
		"You walk out with the cat under your coat. Nobody stops you. The cat was the only thing on the other side of that door that anyone had ever been able to describe, and now it lives on your radiator.",
		"Something small lives behind the door and it is hungry. Do not go home alone.",
		{cam = "lift", fade = "#e8b25a"})
	_add(out, d, b, "stolefish", "Regional Has Left The Building",
		"You carry Gerald through the lobby in a mug. Every guard on the way stands up. By morning the Company has no Regional Manager and the river has one it did not ask for.",
		"The mug holds about three hundred millilitres of anything.",
		{cam = "lift", fade = "#3f86b5"})
	_add(out, d, b, "fasthands", "Fast Hands",
		"You wind the clock round to six and the lift opens at once. Your relief is in there, half dressed, holding toast. \"Already?\" they say. Nobody ever checks it against anything else. They never have.",
		"Who decides when it is six o'clock? Reach up.",
		{cam = "lift"})
	_add(out, d, b, "longestshift", "The Longest Shift",
		"With no battery in the clock it stays the time it is. You sit. Nothing gets later. You are not hungry or tired or older. You think it has been a while, but you have no way of proving it.",
		"Take what makes the time pass, then try to pass the time.",
		{cam = "sit", fade = "#d98a99"})

	# --------------------------------------------------------------------
	d = "The Keypad"
	b = "It is less a lock than an address book."
	_add(out, d, b, "factory", "Factory Settings",
		"Nobody ever changed it. The door swings open on polystyrene, cable ties and a second door, still in its wrapping, with a leaflet taped on: CONGRATULATIONS ON YOUR NEW DOOR. Whatever this was meant to contain has never been delivered.",
		"There is a manual in the desk. After the code it says SET, and there's one thing on the desk that sets.",
		{door = "boxes"})
	_add(out, d, b, "audit", "Security Audit",
		"There is a man in there on a folding chair with a clipboard. He has been waiting since they fitted the keypad for somebody to try one-two-three-four. \"I had a whole speech,\" he says, and starts to cry.",
		"No one would be that stupid. Somebody will ring to ask. Know who you are and who you work for.",
		{door = "audit"})
	_add(out, d, b, "ribbon", "Ribbon-Cutting",
		"The opening ceremony never finished. They are all still in there in good suits, holding their applause, with the scissors a centimetre from the ribbon. Twenty-six years of smiling. One of them moves only her eyes, and looks at the sandwiches, and then at you: don't.",
		"The plaque remembers a year. Last time, the desk and the door couldn't agree on it.",
		{door = "party"})
	_add(out, d, b, "geraldsroom", "Birthday Boy",
		"The water stands up in the doorway like a wall and does not fall. Behind it is a very large, very well-kept office for something with fins. The chair is enormous. There is a mug: REGIONAL MANAGER OF THE MONTH (EVERY MONTH).",
		"Someone in this room has a birthday, and his own tank. It would be rude to go without him.",
		{door = "water"})
	_add(out, d, b, "personal", "Personal Effects",
		"It opens on the bedroom you had when you were nine. The bed is made. Your school bag is where you dropped it. Someone has been dusting. They filed all of this under your number long before you applied.",
		"You are wearing a four-digit number. It only counts while you're officially here.",
		{door = "bedroom"})
	_add(out, d, b, "tomorrow", "Tomorrow Morning",
		"It is six o'clock in there. You can see yourself signing out, laughing at something the relief said. You look rested. You also look straight at the open door, put a finger to your lips, and shut it from the other side.",
		"What time does the shift end? Tell the door, and give it until nearly then.",
		{door = "morning"})
	_add(out, d, b, "hell", "Upside Down",
		"Reception is carpeted. A woman with very good nails asks if you have an appointment, sees that you came in through the guard's entrance, and says \"Oh, you're staff,\" with what you will later understand was pity.",
		"Lift the memo on the noticeboard and stand on your head. Then see to the heating. Properly, from the desk.",
		{door = "hell"})
	_add(out, d, b, "wronggame", "Wrong Game",
		"It works, because it always works. Behind the door is a vent, a stack of crates, a flashlight, and a dead scientist with an audio log about how the code is always the same. None of this belongs here. You close it again, embarrassed for everybody.",
		"Someone scratched a tip inside the air vent. It has worked for them before.",
		{door = "vent"})
	_add(out, d, b, "counting", "Somebody Was Counting",
		"You knock its own rhythm back at it, in numbers. The room behind is bare and its walls are covered in tally marks, floor to ceiling: every knock it ever made that no one answered. The last one is circled. It was tonight.",
		"At two in the morning, listen. Write down what you heard. After that it's your turn to be listened to.",
		{door = "tally"})
	_add(out, d, b, "reunion", "The Reunion",
		"Four chairs in a circle, four guards, a fifth chair. They look up. They had each been given one digit so none of them could ever do it alone, and each of them wrote it on a wall in case. \"Nine, three, six, one,\" says the oldest, checking you off. \"Took your time.\"",
		"Four guards came before you. Each left one number where only the right light would find it. The files have the rest of them.",
		{door = "guards"})
	_add(out, d, b, "zerodays", "Zero Days",
		"Behind the door is a man on a stepladder with a box of number tiles. He sighs, reaches through past you to the board on the wall, and turns it to 0000. \"Every time,\" he says. \"Every single time somebody gets to about eight thousand.\"",
		"The Company is very proud of a number and has hung it on the wall. It can't stay up if you're going to do this.",
		{door = "ladder"})
	_add(out, d, b, "punctual", "Punctual",
		"You gave it the time. Not the time down here: the time where you actually are, in the room with the screen in it. The door opens politely, the way you would for someone you had been watching for a while and were glad to finally be introduced to.",
		"The door doesn't keep the clock on the wall. It keeps yours, near you, now. It needs you to be at work.",
		{door = "clocks"})
	_add(out, d, b, "rollover", "Rollover",
		"The keypad adds one to 9999 and runs out of digits. The door opens on the smallest number there is. It's not dark or bright in there. You try to count the walls and get none, and then you try to count yourself.",
		"The manual says never to enter the maximum value. Then add one.",
		{door = "void"})
	_add(out, d, b, "numberslady", "The Numbers",
		"It is a radio booth. A tired woman leans into a microphone: \"Six. Two. Zero. Nine.\" She sees you, takes her headphones off and hangs them round your neck. \"Finally,\" she says. \"It was only ever a job advert.\"",
		"Somewhere above ninety-seven megahertz a woman is reading out your future. Answer her before you use it.",
		{door = "booth"})
	_add(out, d, b, "bruteforce", "Brute Force",
		"After the tenth wrong code the keypad rearranges its keys to spell PLEASE STOP. The door unlocks, swings open two centimetres, says \"Honestly,\" in a voice like a filing cabinet, and slams so hard you both have to sit down.",
		"There are only ten thousand combinations. Get ten of them wrong.",
		{door = "slam"})
	_add(out, d, b, "everynumber", "Every Number At Once",
		"You pour your drink into the keypad. It presses everything. The door opens on every room it has: the beach, the bathroom, the fire, the birthday, stacked in one frame and flickering. You see at least two that you were hoping to find and cannot get back to.",
		"The keypad is not rated for hot drinks.",
		{door = "flicker"})

	# --------------------------------------------------------------------
	d = "The Locks"
	b = "Three lamps, a wheel, and some less official ways in."
	_add(out, d, b, "smallerdoor", "A Smaller Door",
		"With only the code, the wheel gives you this: another door, about two thirds the size, with its own little keypad and its own little sign. You find its code on the first try. There is another door behind that one. You'll be able to do this for a while, but not forever. You're not getting any smaller.",
		"Prints show under the right light. The brightest was pressed first. Then turn the wheel.",
		{door = "nested"})
	_add(out, d, b, "mops", "The Old-Fashioned Way",
		"With only the key, it's a broom cupboard. Mop, bucket, half a tin of wallpaper paste. On the back of the door someone has written DO NOT OPEN: MOPS FALL OUT. The mops fall out.",
		"Gerald is sitting on a key. Be nice to him first. Then turn the wheel.",
		{door = "mops"})
	_add(out, d, b, "wetpaint", "More Wall",
		"With only the pattern, the door opens on a wall. It is bright pink, and nothing down here is pink. You press your hand to it and it comes away wet, and there is already a handprint next to yours, the same size, drying.",
		"Someone will trade you a shape for a friendship. Use only the shape, and turn the wheel.",
		{door = "pinkwall"})
	_add(out, d, b, "behindyou", "Behind You",
		"Code and key. The door opens on a dark room, seen from its door. A guard sits with their back to you, watching a green monitor, and on the monitor there is a guard, from behind, and somebody standing in an open doorway. You raise your hand to tap the shoulder. You feel a hand settle on yours.",
		"Two lamps: the one for numbers and the one for metal.",
		{door = "selfroom"})
	_add(out, d, b, "signage", "Signage",
		"Code and pattern. It is a stockroom, floor to ceiling, and everything in it is a sign that says DO NOT OPEN. There are thousands. According to the inventory sheet they are for the other doors.",
		"Two lamps: the one for numbers and the one for shapes.",
		{door = "signs"})
	_add(out, d, b, "breathesin", "It Breathes In",
		"Key and pattern. Warm air comes out. It smells of pennies and rain. The floor in there is soft and slopes gently down, and a row of white things at the edge, which you had taken for a skirting board, lifts to let you by.",
		"Two lamps: the one for metal and the one for shapes. Not the numbers. The numbers were keeping it asleep.",
		{door = "mouth"})
	_add(out, d, b, "stillwarm", "Still Warm",
		"All three lamps, and the wheel turns like it was oiled this morning. It opens on a guard room just like yours, but bright and pink. The chair is still turning. The tea is still warm. On the inside of the door, facing them, is a sign: DO NOT OPEN. You've just done the one thing they were hired to stop.",
		"All three lamps. No appointment.",
		{door = "blueempty"})
	_add(out, d, b, "bothsides", "Both Sides",
		"You turn when they knock. The door opens from both sides at once, which nobody had ever tried, and there is nothing in between: just a frame, and a guard in a pink room holding a mug, exactly as frightened as you. \"So it was only ever us,\" one of you says. You leave it open. It turns out that was the only thing wrong with it.",
		"Answer every letter kindly. Trade your half for theirs. At five, wait for the knock.",
		{door = "bluemeet"})
	_add(out, d, b, "upperbody", "Upper Body Strength",
		"You heave on a locked wheel until it comes off in your hands. The door has not moved. You are now holding the only thing that could ever have opened it. From inside, slow applause.",
		"The wheel does not turn when it is locked. Insist.",
		{cam = "fall", fx = "thud"})
	_add(out, d, b, "wrongkey", "Wrong Key",
		"The little drawer key goes in beautifully and then stops being a key. Half of it is in the lock for ever. The Company is delighted: nobody can open the door now. They give you a certificate and seal up the lift.",
		"A small key in a large keyhole.",
		{fx = "snap", cam = "turn", fade = "#c9a24b"})
	_add(out, d, b, "spareKey", "Under the Mat",
		"Of course it was. It opens on a hallway: coats, a bowl of keys, a light left on. It smells of toast. \"You're late,\" someone calls from the kitchen, not crossly. You wipe your feet. It is, after all, what the mat is for.",
		"Where does anyone keep the spare? A key only undoes a lock. The magnet is on another circuit.",
		{door = "hallway"})
	_add(out, d, b, "unhinged", "Unhinged",
		"You take out the last hinge pin and the door leans, thinks about it, and falls flat on top of you. You are standing exactly where the letterbox lands. Not a scratch. Behind it, where the door was, there is a door.",
		"A door is just a wall held up by three pins.",
		{fx = "doorfall", door = "nested", fade = "#f3efe2"})
	_add(out, d, b, "naproom", "Do Not Disturb",
		"Zed. Rows and rows of beds with a guard tucked up in each, breathing in time. One bed is empty and turned down. The card on the pillow has your number on it and the words YOU'VE EARNED IT.",
		"There is a poster of the door asleep. Look at what it is snoring. Then turn off whatever hums.",
		{door = "beds"})
	_add(out, d, b, "itsyou", "It's U",
		"You draw the letter and the door opens on you. It isn't a mirror: the other one is half a second slow. You lift your hand. So does it. You put yours down. It keeps its hand up. It would like to ask you something.",
		"The mirror has an answer written on it in the wrong sort of ink. There are two of you, and one is on television.",
		{door = "mirror"})
	_add(out, d, b, "inward", "Inward",
		"A corridor that turns left, and left, and left, and gets a little shorter each time. You walk it, then stoop, then crawl. At the middle there is a light and a door the size of a stamp. It says DO NOT OPEN. You'd need tweezers.",
		"Someone in the locked drawer doodles in circles. Don't only draw it.",
		{door = "spiral"})
	_add(out, d, b, "planetarium", "Planetarium",
		"The door opens on the actual sky. No floor. The stars from the ceiling are in there, full size, in the same crooked kite. One of the stars notices you. You hear it get to its feet.",
		"Make it properly dark and look up. Somebody couldn't sleep either.",
		{door = "stars"})
	_add(out, d, b, "miso", "Miso's Room",
		"It's a warm little room with forty-one cats in it, all of them called Miso. They look up with mild annoyance. It was never the door they minded you opening. It was the draught.",
		"Whose name is on the cat flap? Draw how it starts. It's her room, so ask her in first.",
		{door = "cats"})
	_add(out, d, b, "smallest", "The Smallest Possible Secret",
		"You press one dot and lift your finger. The door opens, one time, exactly wide enough for one word to get out. It was a good one. You'll spend the rest of your life nearly remembering it.",
		"What is the least you can draw? Be the right size for what it opens.",
		{door = "dot"})

	# --------------------------------------------------------------------
	d = "The Buttons"
	b = "One is red. The others are worse because they are hidden."
	_add(out, d, b, "softboiled", "Soft-Boiled",
		"Three. Two. One. A bell rings. A hatch opens in the desk and delivers two perfect eggs. The red button is a kitchen timer. It was always a kitchen timer. Someone put a cage on it because people kept ruining the eggs.",
		"You started something. Let it finish.",
		{fx = "eggs", cam = "pedestal"})
	_add(out, d, b, "showingoff", "Showing Off",
		"You stop it with less than three seconds on the clock, for no reason, with nobody watching. Except that the lift is open and the entire bomb disposal unit is standing in it, holding a cake that says SORRY.",
		"Stop the countdown. But make it look good.",
		{fx = "confetti", cam = "turn"})
	_add(out, d, b, "paused", "Paused Indefinitely",
		"You cut the power and the number stops. It's been stopped ever since. They've built a small museum round it. Schoolchildren come. Nobody is allowed near the fuse box, and there is a guard on that now, too.",
		"A countdown needs electricity.",
		{fx = "click", cam = "museum"})
	_add(out, d, b, "notmyproblem", "Somebody Else's Problem",
		"You press it, and then you get in the lift. The doors close on the number 31. Up in the lobby you hold the door for the new starter coming the other way. \"Anything I should know?\" they ask. \"It's all in the handbook,\" you say.",
		"Start the countdown. Go home.",
		{cam = "lift", fx = "alarm"})
	_add(out, d, b, "compulsion", "Compulsion",
		"Somewhere around the twentieth press it stops being about the button. On the twenty-fifth it comes loose and rolls away under the desk. You feel nothing. You press the hole.",
		"Again. Again. Again.",
		{cam = "pedestal", fade = "#c1121f"})
	_add(out, d, b, "deadman", "Dead Man's Switch",
		"You press it down and don't let go. Nothing happens. Gradually you work out that nothing is happening *because* you're not letting go. They bring you meals. They are very kind about it. Your arm is in the brochure.",
		"Pressing it is one thing. What about not un-pressing it?",
		{cam = "pedestal", fade = "#e9a0ad"})
	_add(out, d, b, "itwasthecat", "It Was the Cat",
		"The cat sits on the button, because it is a button and the cat is a cat. The door opens wide at once. Inside, forty people in lab coats groan and hand each other money.",
		"You lift the cage. Someone else can do the pressing.",
		{door = "lab"})
	_add(out, d, b, "inorder", "In Order",
		"One to seven. Each plays a note and the notes make a scale. On the seventh there is a pause where the eighth should be, and the whole building leans in. Behind the door, someone can't bear it any longer and sings it.",
		"Seven small white buttons, numbered. You know how to count.",
		{door = "choir", fx = "notes"})
	_add(out, d, b, "backwards", "Backwards",
		"Seven to one. The scale goes down and so does the room: past the foundations, past the other basements, past a small dark room where a guard is pressing buttons in order. You wave. The floor keeps going.",
		"Seven small white buttons, numbered. You know how to count down.",
		{cam = "descend", fade = "#0b0d0c"})
	_add(out, d, b, "gold", "All of Them",
		"A gold button rises out of the desk, humming. You press it. The hidden ones all pop out of the walls together and drop on the floor like teeth. A plaque reads: THANK YOU FOR TESTING OUR BUTTONS. There is a second plaque about the first one.",
		"All seven, in any old order. Then see what the desk has for you.",
		{fx = "confetti", cam = "pedestal", fade = "#c9a24b"})
	_add(out, d, b, "overkill", "Overkill",
		"You press the red button with an axe. It is pressed. It is, by some distance, the most pressed a button has ever been. The countdown display reads OW and then, after a moment's thought, 0.",
		"Combine something behind glass with something under a cage.",
		{fx = "smash", cam = "pedestal", fade = "#c1121f"})
	_add(out, d, b, "followwire", "Follow the Wire",
		"With the side panel off you can see that the button has one wire. It goes down through the floor and up through the wall and into the back of a small brass bell on the other side of the door. Someone is woken by it every time. They'd like it if you stopped.",
		"The panel beside the red button has four screws and one wire behind it. The wire goes somewhere. So can you.",
		{fx = "bell", cam = "pedestal"})
	_add(out, d, b, "response", "Response Time",
		"Forty-five minutes after you press the silent alarm, the lift opens on the whole response team: one man, Keith, out of breath. He looks at the door. He looks at you. \"Is it open?\" It isn't. \"Then why,\" says Keith, \"am I wearing the hat?\"",
		"There is a button under the desk for emergencies. They take a while, and they'll want tonight's word.",
		{fx = "visitor", cam = "turn"})

	# --------------------------------------------------------------------
	d = "The Telephone"
	b = "Dial 0 for the operator. Dial anything else for trouble."
	_add(out, d, b, "hold", "Your Call Is Important To Us",
		"The music is a pan-pipe version of something you almost know. You're moved up the queue. You're second. You're second for eleven years. When someone finally picks up it is a child, who says, \"Grandad used to work the phones. What was it you wanted?\"",
		"Ask the operator for help and be very, very patient.",
		{cam = "sit", fade = "#7fa7a0"})
	_add(out, d, b, "emergency", "Wasting Police Time",
		"\"Is this the door again?\" There is a sigh that you can feel through the handset. They send a car. It's for you. In the back seat there is already a door, handcuffed, looking at its feet.",
		"Ring the emergency services. When they hang up, ring them again.",
		{fx = "police", cam = "turn"})
	_add(out, d, b, "longdistance", "Long Distance",
		"You can hear it ringing behind the door. You can hear it stop. \"Who gave you this number?\" says a voice, in the phone and also, slightly later, through forty centimetres of steel. You talk until morning. Neither of you mentions it afterwards.",
		"The door has an extension. Someone wrote it where an ordinary torch won't show it. It'll ask about the weather. So listen to the weather.",
		{cam = "doorstare", fade = "#2e4a43"})
	_add(out, d, b, "foryou", "It's For You",
		"The line should be engaged. It rings. You answer, sounding older. \"Oh, it's *this* call,\" you say. \"Right. Don't open it. No, wait. Which one are you? What colour are the walls?\" You tell yourself. There's a long silence. \"Oh, no,\" you say.",
		"Ring the phone you are ringing from. The number is on the label. Prove that it's you.",
		{fx = "blue", cam = "spin", fade = "#8fb4ea"})
	_add(out, d, b, "mother", "Call Your Mother",
		"She picks up on the first ring. It is the middle of the night and she wants to know if you've eaten. You talk about the garden. You don't mention the door. \"Well, whatever it is,\" she says, \"you don't have to be the one who sits there.\" You had not thought of that.",
		"You brought one personal thing to work. Turn it over. Don't lie to her about supper.",
		{cam = "sit", fade = "#e8b25a"})
	_add(out, d, b, "press", "Press Coverage",
		"By dawn there are helicopters. By noon there's a gift shop. The door is on every screen in the country and forty million people are shouting at it to open. It holds out for nine days, then asks for an agent.",
		"The noticeboard has a number for people who can't keep quiet. Be on the air first, or bring a file.",
		{fx = "flashes", cam = "step", fade = "#ffffff"})
	_add(out, d, b, "grievance", "Grievance",
		"Personnel can't be found, but your complaint can be filed, and it is, and it is upheld. The door is ordered to attend mediation. It arrives by lift, on a trolley. It has brought notes.",
		"Personnel is on extension 404. A complaint about a colleague needs the colleague's extension.",
		{fx = "trolley", cam = "turn"})
	_add(out, d, b, "employee", "Employee of the Month",
		"You report the letters. Control thanks you in a warm new voice. An hour later there is a short noise from the other side, like a chair being put away. They hang your photograph. The letterbox has been papered over by the time you next look, and it is very quiet, and you are very good at your job.",
		"You have a friend on the other side. Control would love to hear about it.",
		{cam = "doorstare", fade = "#c9a24b"})
	_add(out, d, b, "pauline", "Pauline Speaking",
		"You say you are Pauline and it goes better than you expect. Pauline is loved. Pauline is coming to the christening. By the end of the call you know the names of her brothers. You leave by the lift in Pauline's coat and nobody ever finds out what happened to the guard.",
		"At three, someone rings for somebody who isn't you. Be polite. Be her.",
		{cam = "lift", fade = "#b98bb0"})
	_add(out, d, b, "confession", "False Confession",
		"You tell Control you've opened it. You hear a chair go over. Then sirens, then boots, then a man in a rubber suit asking what you saw. You make something up. He goes grey. \"How,\" he says, \"could you possibly know that?\"",
		"Tell Control you've done the one thing you haven't done. They can see you, though. Something could be done about that.",
		{fx = "police", cam = "turn"})

	# --------------------------------------------------------------------
	d = "The Machines"
	b = "Terminal, camera feed, radio, tape."
	_add(out, d, b, "sudo", "Asked Nicely, With Privileges",
		"ACCESS GRANTED, says the screen, and then, one letter at a time, WHY DIDN'T YOU JUST SAY. The door opens the ordinary way, on hinges. Behind it is the other half of the computer. It has been trying to finish the same sentence since 1983.",
		"The terminal can open the door. The override word is on a tape. The word needs a wire to go down.",
		{door = "server"})
	_add(out, d, b, "deleted", "Record Not Found",
		"You delete Guard 0417. Your torch notices first: your hand stops having a shadow. Then the chair. You wave at the camera and the little red lamp stays off. On the desk a new card is already printing: GUARD 0418.",
		"The terminal keeps a record of every guard. Records can be tidied, once there's a line to Records.",
		{cam = "fadeaway", fade = "#e9a0ad"})
	_add(out, d, b, "nestedgame", "Nested",
		"In the game inside the terminal you type OPEN DOOR. The little door opens. Inside it is a person at a screen, playing a game about a guard, about to do something. They've gone very still. Behind you, your door clicks.",
		"There's a game installed on the terminal, with a door in it. People keep the spare in the same place everywhere.",
		{door = "screenroom"})
	_add(out, d, b, "replyall", "Reply All",
		"Forty thousand people receive \"is it ok if I open the door\". The first reply arrives in nine seconds: \"Please remove me from this list.\" By dawn the list is the only thing the Company does. The door is entirely forgotten. It opens, a bit, to see if anyone will say anything.",
		"There is a worse button than the red one, and it is in your mail. It will ask if you're sure.",
		{fx = "mail", cam = "step"})
	_add(out, d, b, "roster", "Creative Accounting",
		"You edit the roster so your shift ends now. It ends now. The relief is in the lift, blinking, sure that they were asleep a second ago. You've also accidentally given everyone else in the building 1987 again, from the start.",
		"If the shift ends at six because the roster says so, talk to the roster. It has to be able to hear you.",
		{cam = "lift"})
	_add(out, d, b, "channelfour", "Channel Four",
		"On channel four a guard stands watching a door, closer every time you look. Then the guard on the screen turns round, walks to the camera and says something with no sound. You read the lips: *it isn't showing you the room. It's showing the room to me.*",
		"The monitor has four channels. One of them is not this room. Get the picture to stand still, and keep watching.",
		{fx = "static", cam = "cctv"})
	_add(out, d, b, "nothinghappens", "Nothing Happens",
		"You type an old magic word. NOTHING HAPPENS, says the terminal. You look up. You're on the inside. The door is shut. From this side the sign reads DO NOT OPEN too, and, under it, smaller: *they hate it when you do that.*",
		"Guards have typed all sorts of odd words at the terminal. The binder you are not meant to read kept a list.",
		{door = "inside"})
	_add(out, d, b, "disco", "Night Shift Disco",
		"The bass starts on their side. Yours answers. Between the light cord and the radio you've got something going, and at two minutes past the hour the whole door is moving in its frame, on the beat. Control comes over the speaker to shut it down and stays for three songs.",
		"Find some music. Show it that you can dance. Then work the light.",
		{fx = "disco", cam = "spin"})
	_add(out, d, b, "goodlistener", "Good Listener",
		"If you listen to static long enough you start hearing words in it. If you listen longer than that, you start hearing which words are yours. It has been talking this whole time. It mostly wanted to know what your day was like.",
		"Near the top of the dial there's nothing on. Nothing has a shape. Make the same shape back, then give it your full attention.",
		{cam = "doorstare", fx = "static"})
	_add(out, d, b, "sideb", "Side B",
		"Side B is a recording of this room. You hear the lift, footsteps, a drawer. You hear someone put in a tape and press play. You hear the breath you are taking now. Then the tape carries on, about four seconds ahead of you, and you hear yourself scream.",
		"The tape has another side.",
		{fx = "blackout", cam = "step", fade = "#0b0d0c"})

	# --------------------------------------------------------------------
	d = "Through the Slot"
	b = "Manners, correspondence and things posted through the door."
	_add(out, d, b, "handshake", "Handshake",
		"You reach through. A hand takes yours. It is dry and firm and it shakes twice, like the end of an interview. \"Welcome aboard,\" someone says. When you pull your arm out there is a lanyard round your wrist. It isn't for this side.",
		"It is a letterbox. You have arms. Write first.",
		{cam = "letterbox", fade = "#2e4a43"})
	_add(out, d, b, "theirturn", "Their Turn",
		"You post them the key. There's a long, long silence. Then, from the other side, in a lock you've never seen, a key turns. You've never wondered what they had been told about *you*.",
		"If you can't decide whether to use the key, let someone else.",
		{door = "bluefear", slow = true})
	_add(out, d, b, "accepted", "Accepted With Immediate Effect",
		"You sign the form and post it through the only slot in the room. It comes back stamped. You're free to go, it says, and lists the ways: there is only one, and it isn't the lift.",
		"Resign. In writing. To whom, exactly?",
		{door = "outside", enter = true})
	_add(out, d, b, "policy", "Company Policy",
		"They read the whole handbook in the time it takes you to sit down. Then the notes begin. *Rule 2: what red button? Rule 6: what rug?* By four they've formed a union. By six you're both on strike.",
		"They have never been told the rules. Lend them your copy, all of it. The last page is stuck, and you have a kettle.",
		{cam = "letterbox", fade = "#e8b25a"})
	_add(out, d, b, "identity", "Identity Theft",
		"You post your keycard. A minute later, the lift arrives, and you get out of it. You look good. You nod to yourself, sit in your chair, and wait, politely, for the stranger by the door to explain what they're doing here.",
		"Your keycard says who you are. Give it away, once it has been to work.",
		{fx = "visitor", cam = "turn"})
	_add(out, d, b, "mixtape", "Mixtape",
		"You post the tape. A machine clunks. Then your own voice comes through the door, reading the handbook, badly, to a slow drum. They've been sampling you. It's good. It's annoyingly good.",
		"Somebody back there owns a cassette deck.",
		{cam = "doorstare", fx = "disco"})
	_add(out, d, b, "lightreading", "Light Reading",
		"You post the violet lamp. For the first time, somebody shines it from the other side. All round the frame, through the gaps, the light picks out writing on the *edge* of the door, where neither of you could have looked: HELLO, it says, in both directions.",
		"You can see their writing. They have never seen yours.",
		{fx = "uvdoor", cam = "doorstare", fade = "#5b3df5"})
	_add(out, d, b, "penpals", "Pen Pals",
		"You never open it. You just keep writing. Christmas, the hip operation, the year they repainted theirs. When you retire you post one last letter, and it comes back with a photograph of a very old guard in a pink room, waving at a door.",
		"Be a good correspondent all night. At six, simply go home.",
		{cam = "letterbox", fade = "#6f8fd0"})
	_add(out, d, b, "dingdong", "Ding Dong Ditch",
		"You ring and hide in the locker. The door opens. Someone in slippers steps out, looks left, looks right, says \"Every night. Every bloody night,\" and closes it again. You've seen what was in there. It was a hallway and a man who needs his sleep.",
		"Ring the bell. Be somewhere else.",
		{fx = "locker", door = "hallwayman"})
	_add(out, d, b, "twobits", "Two Bits",
		"You knock five times: shave and a haircut. The room goes quiet. The monitor stops humming. From inside, after twenty-six years with nobody finishing it for them, come two enormous, grateful knocks.",
		"Everyone knows the first five knocks. Not everyone can resist the last two.",
		{fx = "knocks", cam = "doorstare"})
	_add(out, d, b, "knockknock", "Knock Knock",
		"\"Knock knock,\" you say. \"Who's there?\" says the door. \"Door,\" you say. \"Door who?\" There's a silence in which you realise neither of you has a punchline. \"No,\" it says at last, \"that's very good, actually,\" and lets you in.",
		"The intercom has a sense of humour. Start the oldest joke there is.",
		{door = "comedy"})
	_add(out, d, b, "please", "The Magic Word",
		"You say please, and please, and please. Something heavy turns over. \"Do you know,\" says the door, opening, \"in twenty-six years, not one of you asked.\" There's nothing much inside. It was never about what was inside.",
		"Has anyone tried being polite? More than twice?",
		{door = "nook"})
	_add(out, d, b, "staring", "Staring Contest",
		"The dark in the peephole turns out to be a pupil. You don't look away. It doesn't look away. Your eyes stream. At last there is a huge wet click, and the whole door blinks. You win. You're not told what.",
		"Ring first, so that somebody comes. Then look through the peephole and don't be the first to stop.",
		{fx = "eye", cam = "peep"})
	_add(out, d, b, "extralarge", "Extra Large",
		"You slide the pizza through the flap a slice at a time. There's chewing, then a pause, then a crust comes back. You eat on your side and they eat on theirs. It isn't in the handbook. It should be the first page.",
		"Order in. Share.",
		{cam = "flap", fade = "#e8b25a"})
	_add(out, d, b, "restofsign", "The Rest of the Sign",
		"You hold the broken half up to the door and it fits. DO NOT OPEN / UNTIL PAINT IS DRY. You touch the door. It has been dry since before you were born. Behind it is a decorator's stepladder, a flask, and a note: *back in 20 mins.*",
		"The sign on the door has a snapped edge. The missing half is somewhere safe.",
		{door = "decorator"})
	_add(out, d, b, "throughflap", "Through the Flap",
		"You go in the way the cat does. On the other side everything is huge and warm and pink. A guard the size of a church looks down, says \"Aw,\" and puts out a saucer. You think about explaining. The milk is very good.",
		"There is a door in the door. Drink something that makes it reasonable.",
		{door = "bluegiant", cam = "flap"})
	_add(out, d, b, "watchedpot", "Watched Pot",
		"You turn round and watch it. You don't blink, you don't fidget, you do exactly what guards do. And as long as you're watching, it cannot open. You feel it lean on your attention like a hand on a gate. You're going to have to sneeze eventually.",
		"Guard the door. Really guard it. And put the kettle on, so that there are two of them.",
		{cam = "doorstare", fade = "#e9a0ad"})
	_add(out, d, b, "delegation", "Delegation",
		"The inspector has never actually seen it up close. \"You know,\" you say, \"you could have a look.\" He laughs. He looks at the camera. He opens it a crack and slips in sideways, and it closes after him. You wait the rest of the shift. You sign his name on the form.",
		"At four, someone important asks if there's anything to report. Invite them to see for themselves.",
		{door = "light", slow = true, fx = "visitor"})

	# --------------------------------------------------------------------
	d = "Damage to Property"
	b = "Fire, flood, voltage and one axe."
	_add(out, d, b, "ow", "Ow",
		"On the fifth swing it says \"ow\". Not loudly. It says it the way a person would if they'd been hoping you would stop on your own. You put the axe down. You look for a plaster. You look for a very big plaster.",
		"The door is very strong. Its feelings are not.",
		{cam = "doorstare", fx = "thud"})
	_add(out, d, b, "longway", "The Long Way Round",
		"You dig through the wall beside the door and come out behind it. There's no chamber. There is soil, some roots, and the back of a door standing in the dirt. You walk all the way round it. From the back there's a light under it.",
		"If a door won't open, there is wall on both sides of it. One bit is thin. X marks it, faintly. Mind the cable.",
		{fx = "hole", cam = "hollow", fade = "#4a3426"})
	_add(out, d, b, "evacuation", "Evacuation Drill",
		"Everyone is at the assembly point on the pavement, in the rain, being counted. Accounts, Legal, the canteen. Right at the end of the line, holding a clipboard over its head to keep dry, is something you've never seen before and know at once. It ticks its own name.",
		"Pull the alarm, then do what the sign says.",
		{cam = "lift", fx = "alarm"})
	_add(out, d, b, "highwater", "High Water",
		"The sprinklers don't stop. The water lifts the rug, then the chair, then you. Gerald swims out of the top of his tank, does one slow lap of the room he has managed for nineteen years, and heads for the door. For him, it opens.",
		"Pull the alarm, then ignore what the sign says. The water needs to have nowhere else to go.",
		{fx = "flood", cam = "float", fade = "#3f86b5"})
	_add(out, d, b, "failsafe", "Fail-Safe",
		"Lights off, magnets off. You'd assumed the lock held it shut. Behind you, you hear it swing open, and something goes past you, close enough to move your sleeve. It presses the lift button. It waits. It says, \"Going up?\"",
		"Two breakers: what keeps it shut, and what might have let you see it.",
		{fx = "blackout", door = "dark"})
	_add(out, d, b, "unlabelled", "Unlabelled",
		"Everyone wonders what the unlabelled breaker does.",
		"One breaker has no label. There is a reason, and you will not get to hear it.",
		{fx = "off"})
	_add(out, d, b, "eyesadjusted", "Eyes Adjusted",
		"You stand in the dark until it stops being dark. The room comes up grey and soft and much, much larger than it is with a light on. There are other guards. There are so many, standing quite still. They're all looking at the torch in your hand, hoping you won't.",
		"No bulb. No monitor. No torch. Wait for it.",
		{fx = "darkguards", cam = "spin"})
	_add(out, d, b, "freshcoat", "Loose Leaf",
		"At thirty-eight degrees the paste gives up. The paper comes off the walls in sheets, and under it is more paper: the six layers in the works order, then forty that are not, all of it written on, and each time the room is a little bigger than the last one. You end up in a hangar, ankle-deep in other people's handwriting, next to a very small door.",
		"The walls have been papered a great many times. See what real heat does to paste. The desk has it all, so take some off the desk.",
		{fx = "melt", cam = "spin", fade = "#e9a0ad"})
	_add(out, d, b, "coldstorage", "Cold Storage",
		"Steel shrinks. At five degrees there's a gap round the door you could slide a letter through, and at four there's a gap you could slide a guard through. Inside it's twenty-two degrees and somebody has put a blanket out.",
		"Metal shrinks when it's unhappy. The fan can do that, if the heating gets nothing better to do and the lift gives up its share.",
		{fx = "frost", door = "cosy"})
	_add(out, d, b, "stuffy", "Stuffy",
		"With the fan off the air gets thick and sweet. You sit down for a second. You have the best idea anyone has ever had about the door and you say it out loud so you won't forget. The tape of the room, when they play it, is eleven minutes of you snoring and one voice taking notes.",
		"You hardly notice the ventilation. Try not having any.",
		{cam = "sleep", fade = "#2b2430"})
	_add(out, d, b, "naturallight", "Natural Light",
		"You put the axe through the boards. Behind the boards is a window. Behind the window is a meadow, in the sun, and a cow, which has clearly been listening to the hammering for years. You've been on the ground floor the whole time.",
		"Somebody boarded up a window that can't be there. Get a second opinion, forcefully.",
		{fx = "daylight", cam = "window", fade = "#fff6d8"})
	_add(out, d, b, "conductivity", "Conductivity",
		"Tea, meet fuse box. There's a bang, a smell, and a moment in which you and the building are the same circuit. You know every lamp. You know the lift. You know, with total clarity, what's behind the door, and it knows you, and then the breaker does its job.",
		"A hot drink, a metal box, a bad idea.",
		{fx = "spark", cam = "fall", fade = "#ffffff"})
	_add(out, d, b, "looting", "Smash and Grab",
		"You're the first person ever to beat the machine. You sit in the glass and eat like a king. On the empty shelf at the back is a small framed photo of you, sitting in the glass, eating like a king.",
		"You have an axe, it has crisps.",
		{fx = "smash", cam = "sit", fade = "#e8b25a"})
	_add(out, d, b, "camerashy", "Camera Shy",
		"You foam the camera. An hour later a technician arrives with a cloth and a ladder. She wipes the lens, looks into it, and frowns. \"This isn't plugged in,\" she says. \"This has never been plugged in.\" She looks at the speaker. \"So who've you been talking to?\"",
		"Cover the eye in the ceiling, and wait for somebody to notice.",
		{fx = "visitor", cam = "camera"})

	# --------------------------------------------------------------------
	d = "Around the Room"
	b = "Fish, chair, plant, snacks, mouse."
	_add(out, d, b, "dizzy", "Centrifuge",
		"On the tenth spin you let go of which way is which. When the chair stops there's a door in front of you and a door behind you, and both have a sign, and you'd swear on your life one of them is the lift. You choose confidently.",
		"It is a swivel chair. You are an adult. Nobody can stop you.",
		{cam = "spinfast"})
	_add(out, d, b, "asleep", "Asleep at the Door",
		"You sleep. You dream about a warm pink room with a door in it, and in the dream you're very good at your job. You wake because someone is tucking your coat in round you. The door is closing, softly, so as not to wake you.",
		"Comfortable chair. Not one light on, not even the monitor, and nothing humming. Long night.",
		{cam = "sleep"})
	_add(out, d, b, "beanstalk", "Beanstalk",
		"Three drinks and it's through the ceiling. You climb. There are eleven floors of offices and the plant has been in all of them: it has a desk on six, and a pension. At the top there's a hatch. It says PLEASE DO NOT CLOSE.",
		"The plant is thirsty. It is thirsty more than once. Don't rush it.",
		{fx = "plant", cam = "ascend", fade = "#5f8f4e"})
	_add(out, d, b, "review", "Performance Review",
		"Three meals, evenly spaced. Gerald comes to the glass. He regards you with one eye and then, for a second opinion, the other. The terminal chimes. APPRAISAL: OUTSTANDING. RECOMMEND FOR TANK.",
		"Find out who is actually in charge, and feed him regularly. Say, three separate hours.",
		{fx = "fish", cam = "tank"})
	_add(out, d, b, "pleaseopen", "Please Open",
		"It asked so nicely. There's a ladder down and a warm draught and a great many voices saying *thank you, thank you, oh thank you* as they climb past. When the last has gone you notice nobody ever hired a guard for this one. You wonder if anyone will be asked why.",
		"One of the doors in this room wants to be opened. It's under your feet.",
		{fx = "hatch", cam = "hatch"})
	_add(out, d, b, "afteryou", "After You",
		"Your reflection straightens its collar, looks past you at the room, and seems to come to a decision. It steps to the left. You find that you step to the left as well. It turns off the light and goes home. You wait there, in the glass, for someone to need a shave.",
		"Look yourself in the eye. Keep doing it. It behaves better in good light.",
		{fx = "mirror", cam = "mirror"})
	_add(out, d, b, "likely", "Statistically Likely",
		"Vending machines kill more people each year than sharks. You've now helped with that. It comes down slowly, like a tired friend. The last thing you see is that it was going to give you the crisps.",
		"The machine wobbles when you kick it. This is feedback.",
		{cam = "fall", fx = "thud"})
	_add(out, d, b, "outofstock", "Out of Stock",
		"F6. The machine hums, thinks, and rolls aside. Behind it is a perfectly ordinary door marked OPEN, with a bell on it, and the bell rings, and a voice says, \"Sorry, love, we're closed.\"",
		"Someone found a slot on the machine that isn't on the machine. It will only move over once there is less in the way.",
		{fx = "vendslide", cam = "vend"})
	_add(out, d, b, "ductwork", "Ductwork",
		"You crawl for what your knees say is a mile. There's a grille with light behind it. You look down into a bright pink room. A guard sits facing a door. They've got the same mug. You knock on the grille, and they look at the door, and go pale.",
		"Unscrew it. Then be a more convenient size.",
		{cam = "vent", fade = "#6f8fd0"})
	_add(out, d, b, "scalemodel", "Scale Model",
		"In the wall there's a dark room the size of a shoebox, papered with stamps. A mouse in a peaked cap sits at a tiny green screen with its back to a door the size of a playing card. It sees you. It points at the sign. You've never been so sure that somebody was good at their job.",
		"Something in the skirting board is about your size, if you are about its size.",
		{cam = "mouse"})
	_add(out, d, b, "underfoot", "Underfoot",
		"The four o'clock inspection finds no guard at the post. He looks under the desk. He looks behind the plant. He takes one thoughtful step back. In his report, under Condition of Floor, he writes: \"sticky\".",
		"It's dangerous to be small when management visits.",
		{fx = "visitor", cam = "stomp"})
	_add(out, d, b, "lunchbreak", "Lunch Break",
		"You've eaten three separate meals in front of it. You didn't offer once. From behind the door there's a long, low rumble. All night you'd taken that noise for machinery.",
		"You're entitled to a break. Take all of it.",
		{cam = "doorstare", fx = "thud"})
	_add(out, d, b, "fifthcup", "Fifth Cup",
		"After the fifth tea you can hear colours and the clock has stopped being polite. You're vibrating at roughly the same speed as the door. It would be silly not to walk through it. You're out the other side before you remember to be solid.",
		"Kettle. Mug. Repeat until something gives.",
		{fx = "shake", door = "colours", enter = true})
	_add(out, d, b, "hideseek", "Hide and Seek",
		"After an hour someone on the speaker says \"...ninety-nine, a hundred.\" After two, you hear them looking. After three, you hear them give up. It's cosy in here. There are eleven other guards in here. Nobody has ever been found.",
		"The locker is roomy. Stay in it.",
		{fx = "locker", fade = "#0b0d0c"})
	_add(out, d, b, "duet", "Duet",
		"You squeak. There's a silence. And from the far side of forty centimetres of steel, slightly flat, comes a squeak. You look at the duck. You look at the door. You have so much to tell each other.",
		"The bottom drawer sticks. What's in it squeaks. Don't stop.",
		{cam = "doorstare", fade = "#f2c230"})
	_add(out, d, b, "onitsedge", "On Its Edge",
		"Heads you open it, tails you don't. It comes down on its edge and stays there. You wait for it to fall. You're still waiting. The door is, as far as anyone can say, both.",
		"Can't decide? You have change.",
		{fx = "coin", cam = "step", fade = "#c9a24b"})
	_add(out, d, b, "everyrule", "Every Single Rule",
		"You talked to it, fed it and knocked. You moved the rug and spun in the chair. You rang someone. And then, with the other nine lying in pieces around you, you did number one. Inside the back cover of the handbook, where nobody ever looks, it says: WELL DONE. IT WAS A CHECKLIST.",
		"Read the rules in the handbook. Break two to ten. Save the first for last.",
		{door = "checklist", fx = "confetti"})

	# --------------------------------------------------------------------
	d = "The Console"
	b = "Eleven modules. The manual covers four."
	_add(out, d, b, "allon", "Lit Up Like A Building",
		"Forty-nine lamps, all lit. Eleven floors up, in the rain, a woman waiting for the night bus watches forty-nine windows come on in a building that has been dark since 1961. There is somebody standing at every one of them. When the bus comes she doesn't get on.",
		"Forty-nine small lamps. Don't leave any of them out. Then have a look at them on the big screen, if it's fit to look at.",
		{cam = "console", fx = "matrix", fade = "#0b0d0c"})
	_add(out, d, b, "drawadoor", "Draughtsman",
		"You draw a door in lamps, with a handle, because a door ought to have one. Behind you, the big one copies it. The way in is seven lamps wide, which is about the width of your hand, and you fit. It's better not to look down while you're fitting.",
		"Forty-nine lamps is enough to draw with. Give it a handle. It's only a drawing until it is sent somewhere.",
		{door = "lampdoor", fx = "matrix"})
	_add(out, d, b, "smile", "It Smiled First",
		"Four lamps for the eyes and seven for the mouth. The desk smiles at you, and you smile back, because you were brought up properly. Behind you there's a long wet creak, as of something large trying out the same shape. It hasn't got the eyes right yet. It has got a great deal of the mouth.",
		"Give the lamps a face. A friendly one. See that the door can see it.",
		{door = "grin", fx = "matrix"})
	_add(out, d, b, "xmarks", "X",
		"Corner to corner, both ways. On the monitor there's now a cross on the floor of the room, drawn in light, and you're standing in the middle of it. You take a step to the left. So does the cross. Somewhere a long way up, something very heavy stops swinging.",
		"Corner to corner, then corner to corner. It can only mark a spot on a picture that stands still.",
		{cam = "cctv", fx = "xmark", fade = "#0b0d0c"})
	_add(out, d, b, "goodpupil", "Good Pupil",
		"It taught you a tune, one note at a time, and you gave it back without a mistake. On the last note there is somebody humming with you, a little flat, from the other side of forty centimetres of steel. The door opens, the way a person leans in to hear better. It would like you to do it again, from the beginning, for the others.",
		"Four coloured buttons. It plays, you play it back. There are six rounds, and it is marking you.",
		{door = "choir", fx = "notes"})
	_add(out, d, b, "simondidnt", "Not What It Played",
		"Three wrong. The desk doesn't buzz this time. The green button goes down by itself, and your left arm goes up. Red is the other arm. It has wanted somebody to practise on for years, and it is a good deal better at this than you were.",
		"Four coloured buttons and a tune. Get it wrong. Keep getting it wrong.",
		{cam = "console", fx = "puppet"})
	_add(out, d, b, "liftoff", "Three, Two, One",
		"Three, two, one. The floor pushes up against your shoes and goes on pushing. The boards drop off the window, and in the window is the night, and the ground, which is leaving. They told you that you were eleven floors under it. The room was never under anything. It was waiting for somebody to count.",
		"Three keys with numbers on. Count the way people count when something is about to leave. Somebody locked them in 1964, and Stores still has the card.",
		{cam = "window", fx = "liftoff", fade = "#0b0d0c"})
	_add(out, d, b, "drill", "This Is A Drill",
		"A bell rings, not urgently. This is a drill, says a voice, and you hear them all get up: chairs, coats, a cough, several hundred feet going past in good order. It takes eleven minutes. There's nobody on this floor but you. There has never been anybody on this floor but you. One of them has dropped a glove.",
		"Three keys with numbers on. Take the last one first, then carry on as normal. It isn't a drill until something rings.",
		{cam = "turn", fx = "drill"})
	_add(out, d, b, "bedrock", "Before The Hole",
		"It's 1900 and nobody has dug the hole yet. Where the room is going to be there is rock, and it wasn't expecting you. For about a second there is a gap in it the shape of a guard. Sixty-one years later a drill breaks through into a small hollow with its arms up, and the foreman says it'll save them a morning.",
		"The year on the desk goes down until there isn't any more down. The files say what there wasn't yet.",
		{fx = "blackout", cam = "fall", fade = "#1b1a19"})
	_add(out, d, b, "delivery", "Delivery",
		"It's 1960 and the doorway is only a doorway. Four men come out of the lift with the door between them, upright, in blankets, walking in step so that it doesn't swing. \"Mind,\" says the one in front. \"It's asleep.\" There's a docket for you to sign. Under COLLECTED FROM, somebody has written: here.",
		"The plaque went up in 1961 and says the door was already there. Somebody never signed for it.",
		{door = "delivery", fx = "trolley"})
	_add(out, d, b, "rolledover", "Rolled Over",
		"The counter goes from 99 to 00, and everything that keeps time gives up at once: the clock, the lift, the pips on the radio. Then your watch. Then the thing in your chest that had been doing it all these years without being asked. In the quiet you hear the door stop counting too. You hadn't known it was counting.",
		"There's a year that all the computers were afraid of. Two clocks in the room disagree about it. Settle that, and tell the files.",
		{fx = "off", cam = "fall", fade = "#0b0d0c"})
	_add(out, d, b, "yourtime", "Hello From Here",
		"The counter stops at the year it really is. The monitor clears, and on it is a person at a screen, lit from the front, leaning in a little to read. They've got as far as this sentence. There's a door behind them, and they haven't looked at it for a while.",
		"Every year on the counter is somewhere. Try the one you're in. No. You. The file will want to know what time it is there.",
		{cam = "cctv", fx = "reader"})
	_add(out, d, b, "museumpiece", "Please Do Not Touch The Guard",
		"It's 2099. There's a rope across the room, and a card on a stand: NIGHT GUARD, 1987. STILL WORKING. Thirty children in yellow hats look at you, and then at your shoes. One of them asks what's behind the door, and the teacher reads the card again and says it doesn't say.",
		"Wind the year on as far as it goes, put it in the files, and hold still for the visitors.",
		{cam = "museum", fade = "#f3efe2"})
	_add(out, d, b, "wesaid", "We Did Say",
		"The fourth button goes in and the note comes off the lid. There's more of it on the back, in smaller writing: DON'T PRESS ALL FOUR. THREE IS FINE. THREE WOULD HAVE BEEN LOVELY. None of them has come back up. Under the desk, something that one of them was holding shut isn't.",
		"Somebody taped a note to a lid. Lift the lid. Be thorough.",
		{cam = "console", fx = "blackout"})
	_add(out, d, b, "blinkfirst", "It Blinked First",
		"It blinks first. It takes its time about it: one lid comes down, then another behind that, then one from the side. You've won. There isn't a prize. There's a polite double tap on the underside of the desk, which you take to mean best of three, and later best of five, and later you stop asking.",
		"There's a steel shutter on the desk and it's covering something. Uncover it, and be more patient than it is.",
		{cam = "console", fx = "eye"})
	_add(out, d, b, "resetting", "From The Top",
		"The third pull puts everything back where it started: the year, the lamps, the tea, the lift. The lift opens. Somebody in new shoes gets out and looks round for whoever's in charge. \"Welcome to your first shift,\" says the speaker. It's your voice, and you can't find the button that lets go of it.",
		"The lever puts the desk back the way it was. It was only ever tested twice.",
		{cam = "lift", fx = "reset", fade = "#c9a24b"})
	_add(out, d, b, "behindme", "Don't Turn Round",
		"It isn't by the door any more. It isn't on the monitor at all, and you look carefully, in the corners, under the shelf, behind the back of your own head. It's a very clear picture. You can see the exact moment when your hair moves.",
		"Use the monitor. After half past two there's somebody on it who wasn't there before. Then take your eyes off them.",
		{cam = "cctv", fx = "behind", fade = "#0b0d0c"})
	_add(out, d, b, "offscreen", "Out Of Sight",
		"It was only ever on the monitor. So you switched the monitor off, which was clever, and stood there being pleased about it for half a minute. A thing that only exists on a screen still has to be somewhere when the screen goes dark. In the black glass you can see your own face, and another one next to it, which has just worked it out as well.",
		"There's somebody on the monitor. Turn it off, and leave it off. That ought to do it.",
		{cam = "cctv", fx = "reflection", fade = "#0b0d0c"})
	_add(out, d, b, "signal", "Signal",
		"You flash the torch at the door, on and off, nine times. There's a gap under it about as deep as a finger, and after a moment there's a light in the gap: on and off, nine times, at exactly your speed. Then once more. That one wasn't an answer.",
		"You have a torch and the torch has a button. The door has a gap under it. Keep looking at it, and be quick. If it answers, give it its answer back.",
		{cam = "doorstare", fx = "signal"})

	# --------------------------------------------------------------------
	d = "Outside the Room"
	b = "Things done by the person holding the mouse."
	_add(out, d, b, "instincts", "Good Instincts",
		"You read the sign, and you went home. Nobody has ever completed the game so thoroughly.",
		"It says so right there on the title screen.",
		{title = true})
	_add(out, d, b, "statue", "Statue",
		"You haven't moved in two minutes. Dust is interested in you. In the morning they hang a coat on you, and by spring there's a small brass sign at your feet: GUARD, 1987. MIXED MEDIA.",
		"Go and make a cup of tea. A real one. Don't pause.",
		{cam = "statue"})
	_add(out, d, b, "lookedaway", "You Looked Away",
		"You went to another window. It's all right. Everyone does. But you had one job, and it was to watch it, and the door is open now, and there are wet footprints going past your chair, toward the glass, toward the side you're on.",
		"This only works if you are guarding. Look at the door, then go and look at something else for a bit.",
		{door = "dark", fx = "footprints"})
	_add(out, d, b, "donotquit", "Do Not Quit",
		"You pressed the button that said Quit. The Company accepts. Your chair is wheeled away. This isn't the menu, it is Personnel, and they would like the lanyard back.",
		"There is a word on the pause menu that means two things.",
		{cam = "lift"})
	_add(out, d, b, "cheater", "Round the Back",
		"The walls flicker and for a moment you can see how it's all held up: grey boxes, grid lines, a floor that stops. Behind the door there's a note from whoever built this. *You weren't supposed to come round the back. Hello, though.*",
		"Ten keys, in an order your thumbs once knew.",
		{door = "devgrid"})
	_add(out, d, b, "coat", "Didn't Even Take Your Coat Off",
		"The lift hadn't closed behind you. Control was still saying \"welcome\". The door is open, the job is over, and your predecessor's chair is still warm. A new record, by some margin. The record was also yours.",
		"You know the codes by heart now. How fast are your hands?",
		{door = "record"})
	_add(out, d, b, "habit", "Creature of Habit",
		"That is three times running that you've ended it the same way. The door has begun to leave it out for you, like a favourite cup. \"The usual?\" it says.",
		"Find an ending you like. Really commit to it.",
		{cam = "doorstare", fade = "#e9a0ad"})
	_add(out, d, b, "nothingleft", "Nothing Left To Open",
		"It's ajar. It's been ajar since you came in. You've been everywhere it goes. So you go through, and there's a small pink room, warm, wet paint, a brush, a blank sign and a chair facing the way you came. You think for a while about who might come down in that lift. Then you pick up the brush and write the only thing that ever got anyone to look.",
		"Find every other ending. Then come to work once more.",
		{door = "final", enter = true})

	return out
