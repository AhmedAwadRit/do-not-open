# The desk that hides itself

Built in the rules (`game/core/panels.gd`, `chains.gd`, `documents.gd`, `journal.gd`, `quiet.gd`), on since 31 December (`GameRules.PANELS := true`; `Rules.new({}, false)` is the plain desk, for the tests). What is seen of it: `view/desk.gd`, `view/finds.gd`, `view/quiet_view.gd`. `tests/night.tscn` plays one night on it with a mouse. The tables between the `<!-- … -->` lines are written from the code by `game/tests/inventory.gd`; everything else here is for people.

## What the player sees first

A plain steel desk with less on it than a desk of that size ought to have:

- the monitor, its switch and its channel knob
- a keypad with a small display
- the desk isolator: one red-handled rotary switch
- the caged red button
- three indicator lamps
- the telephone, the terminal, the handbook on its rest
- blank metal. Ten pieces of it have a gap all the way round

Nothing says "puzzle". Nine of the ten have something engraved on them that is a rule for staff, not a hint for a player: *ISOLATE BEFORE LIFTING*, *INTERLOCK: LIFT VIEW*, *IN CASE OF ERROR*. Every one of them is literally true and is the solution, once somebody believes it.

Guards were given the whole desk in 1961. In 1978 it was covered, one good reason at a time, because guards had begun to try things. The covers are the Company's idea of a kindness.

## Rules of the design

1. **Nothing was removed.** What is under a cover is the control that was there before, with the same rules. All 156 endings are played with the covers shut, from a fresh save, by legal actions only.
2. **The reason comes first.** Each cover opens because of what it was fitted for.
3. **Two ways in.** The second never depends on the first: a person, an object, a breaker, a mistake or a time.
4. **Once is enough.** A cover that has let go is written into the save, and stands ajar at the start of every later night. One click opens it, one click closes it.
5. **No waiting.** The only cover with a time (05:00) has two other ways, and the clock can be wound.
6. **Opening something is an act.** Turning the knob to the lift brings somebody to the door at half past two. The dark that parts the leaves is the dark that ends you after a minute. The alarm that raises the keys also raises the water. A desk left open at four is a strike.
7. **A covered control is dead.** It cannot be seen, pointed at or used, and it stops what it was doing.

## The covers

<!-- covers -->
| `state.panels` id | Shut it looks like | Engraved | Covers | u0, v0, u1, v1 (m) | Moves | By | Seconds | How | Sound |
|---|---|---|---|---|---|---|---|---|---|
| `shape` | Ribbed cover | INTERLOCK: LIFT VIEW | `pattern` | 0.455, -0.285, 0.745, 0.005 | slide, +v | 0.29 m | 1.40 | tambour of ten slats, runs away from you into a slot at v .012 | `cover_roll` |
| `array` | Hinged plate | ISOLATE BEFORE LIFTING | `matrix` | -1.035, -0.355, -0.645, 0.015 | hinge, v, along the left edge | 110° | 0.80 | stands open on a stay; the pencil grid is on its inside | `cover_hinge` |
| `colour` | Blank square | NO MUSIC AT THIS DESK | `colour` | 0.470, 0.100, 0.745, 0.340 | rotate, u, through the middle | 180° | 1.60 | the whole module turns over; stands 0.12 above the desk halfway | `cover_turn` |
| `keys` | Three blanks | BY INSTRUCTION OF CONTROL ONLY | `roman` | -0.260, 0.205, 0.020, 0.325 | rise, +w | 0.03 m | 0.70 | three blanks, one after the other, .15 s apart | `cover_rise` |
| `year` | Blank plate with a lip | CONFIRM YEAR | `year` | 0.055, -0.285, 0.385, -0.095 | slide, -v | 0.21 m | 0.90 | a tray: comes out from under a fixed plate, over the front edge, with the slip lying beside the counter | `cover_drawer` |
| `lid` | Screwed-down plate | NOTHING UNDER HERE | `flap`, `green1`, `green2`, `green3`, `green4` | -1.030, 0.070, -0.700, 0.345 | hinge, u, along the far edge | 105° | 0.60 | both screws turn a quarter first (.3 s), then the plate leans back | `cover_screws` |
| `eye` | Two steel leaves | VIEWING. LIGHTS OUT. | `shutter` | -0.630, 0.090, -0.330, 0.335 | slide, -u and +u, one leaf each | 0.15 m | 1.10 | they part by 8 mm when they let go and stay there until they are pushed; they run under the surface | `cover_leaves` |
| `reset` | Small plate | IN CASE OF ERROR | `reset` | -0.165, -0.375, -0.075, -0.215 | hinge, v, along the left edge | 150° | 0.25 | springs open by 12 degrees by itself; the rest is by hand | `cover_pop` |
| `logger` | Blank plate | nothing | `logger` | -0.585, -0.345, -0.325, -0.185 | hinge, u, along the far edge | 75° | 0.50 | damped, like the door of a cassette deck | `cover_latch` |
| `line` | Round blank | LINE | `linebox` | -0.305, -0.325, -0.185, -0.205 | rotate, w, through the middle | 90° | 0.80 | turns, then sinks 12 mm and slides under the surface to the left | `cover_dial` |
<!-- /covers -->

`u` runs to the right and `v` away from the guard along the desk's surface, from the origin used in `art/console.py`; `w` is out of the surface. `well` is the area the cover fills when it is shut. For seven of them that is the present well of the control; `year` reaches a little further towards the guard, over the arrows. `logger` and `line` are new holes in metal that is blank today; the isolator is suggested at u -0.262, v -0.020, 0.08 m across. Move them if they collide with something, and say so.

`state.panels[id]` is a number: **0** shut, **0.12** (`Panels.AJAR`) once the catch has let go, **1** open. The rules only ask for 1. Suggested reading for the view: move the cover to `value × by` and add a spring. At 0.12 a hinge stands a finger open, a slide shows a dark line and a rotating module is a few degrees off.

### Why, how and what for

<!-- clues -->
**`shape`: INTERLOCK: LIFT VIEW**
- The Company's reason: Nobody may walk in while a guard is drawing the shape, so the cover waits until the lift is on the monitor.
- Way in: Turn the channel knob to 2.
- Clue: The engraving; the knob says channel two is the lift.
- Second way: Works, extension 118.
- What opening it tells you: The glass. Touching the knob also means that somebody will be standing by the door at half past two.
- As the tests open it: `do cctv; wait 2`, or `do pn_shape; dial 118; pick LIFT; wait 2; do pn_shape`

**`array`: ISOLATE BEFORE LIFTING**
- The Company's reason: Forty-nine bulbs need changing by hand, and somebody changed one with the current on.
- Way in: Switch the desk off at its own switch or at the breaker, then lift.
- Clue: The engraving; the switch beside the red button is marked DESK ISOLATOR.
- Second way: Works, extension 118.
- What opening it tells you: The picture that opens a door (drawadoor). The switch also stops a countdown (paused) and kills the monitor.
- As the tests open it: `do mains; do pn_array; do mains`, or `do pn_array; dial 118; pick ISOLATE; wait 2; do pn_array`

**`colour`: NO MUSIC AT THIS DESK**
- The Company's reason: The panel answered whatever was on the radio, all night. It was turned face down.
- Way in: Play music: 89.1 on the radio.
- Clue: The label. The handbook says of the panel: it will play to you, you may reply.
- Second way: Any other music in the room: dial 0 and be put on hold.
- What opening it tells you: Four coloured buttons that want to be answered.
- As the tests open it: `do radio power; do radio 89.1; wait 2; do radio power`, or `dial 0; wait 4; do phone H`

**`keys`: BY INSTRUCTION OF CONTROL ONLY**
- The Company's reason: The keys are for drills. Control raises them. Nobody has ever asked for an instruction.
- Way in: Ring Control on 101 and ask whether there are any instructions.
- Clue: The engraving; the card under the telephone lists 101.
- Second way: Pull the fire alarm. A drill raises them by itself, and the room begins to fill with water.
- What opening it tells you: I, II and III. The drill poster has the order.
- As the tests open it: `dial 101; pick instructions; wait 3`, or `do alarm; wait 2`

**`year`: CONFIRM YEAR**
- The Company's reason: Records asks whoever adjusts the counter to prove they know what it ought to say.
- Way in: Type 1987 on the keypad.
- Clue: The engraving; the calendar on the noticeboard says December 1987.
- Second way: Works, extension 118.
- What opening it tells you: A slip with four other years on it, ticked.
- As the tests open it: `key 1987`, or `do pn_year; dial 118; pick CONFIRM; wait 2; do pn_year`

**`lid`: NOTHING UNDER HERE**
- The Company's reason: The lid says DON'T. That did not work, so somebody fitted a plate that says there is nothing to not do.
- Way in: Turn the screws with a coin or the screwdriver.
- Clue: The slots are the width of a coin, and one of them has been used for that: it is bright.
- Second way: The screws are painted over. Cola takes the paint off, and then they turn by hand.
- What opening it tells you: A lid that says DON'T.
- As the tests open it: `do chair; pick cushion; do pn_lid with coin`, or `do chair; pick cushion; do vending with coin; vend B2; do vendtray; do pn_lid with cola; wait 3`

**`eye`: VIEWING. LIGHTS OUT.**
- The Company's reason: What is under it was built to look at a dark room. In a lit one it looks at the guard.
- Way in: Make it completely dark: no bulb, no torch, no monitor.
- Clue: The engraving.
- Second way: The leaves are held by the same magnets as the door: switch the DOOR MAG breaker off. (With the lights' breaker off as well, so does the door.) Works refuses this one.
- What opening it tells you: A steel shutter, and what is behind it. With it open, channel five has something to show.
- As the tests open it: `do screen; do flashlight; wait 3; do flashlight; do screen; do pn_eye`, or `do fusebox maglock; wait 1; do fusebox maglock; do pn_eye`

**`reset`: IN CASE OF ERROR**
- The Company's reason: Guards pulled the lever for comfort. Now something has to have gone wrong first.
- Way in: Make three mistakes in a night: wrong codes, wrong shapes, wrong notes, wrong keys, strikes.
- Clue: The engraving.
- Second way: The little brass key fits.
- What opening it tells you: A lever that puts everything back, the covers as well.
- As the tests open it: `key 8001; key 8002; key 8003; wait 3; do pn_reset`, or `do plant; do pn_reset with brasskey`

**`logger`: (no label)**
- The Company's reason: The desk records every shift. Guards are not told, because it would have changed how they left.
- Way in: Press its corners in the right order.
- Clue: Under the violet lamp, four fingers have left marks on the corners. Brightest first, like the keypad.
- Second way: Push the cassette into the seam. It is the right width.
- What opening it tells you: The last shift, and how it ended.
- As the tests open it: `do pn_logger 4; do pn_logger 1; do pn_logger 3; do pn_logger 2`, or `do plant; do drawer2 with brasskey; do p_tape; do pn_logger with tape`

**`line`: LINE**
- The Company's reason: The exchange may connect this desk to the one opposite. The guard may not.
- Way in: Type 8162 on the keypad.
- Clue: A label under the monitor, where only the eye in the desk can see it: channel five, once the knob's stop is unscrewed.
- Second way: The exchange tests the line at five in the morning and the plate lets go. Or Works, extension 118.
- What opening it tells you: A telephone line to the other side of the door.
- As the tests open it: `key 8162`, or `until 304; do pn_line`

<!-- /clues -->

### Three ways round

- **Works, extension 118.** Drops one catch a night, of a cover the guard has already touched and can name by its engraving. The number is on the card under the telephone and in a mail. They refuse the eye and cannot be asked about a plate with no label.
- **1977.** Set the year counter to the last year before the covers were fitted and all ten open. 1978 closes them again. The year is on the last page of the handbook, which has to be steamed open.
- **COVERS** on the terminal lists the ten, their engravings and their state. It is the place to look for a player who has lost count.

### What closes them

A click. The RESET lever closes all but its own. The inspector at 04:00 looks at the rug, the portrait, the axe and then the desk: one cover standing wide open is "untidy", which is a strike. Ajar is fine. Control says so at 03:45 ("And shut the desk.").

## New things to do

None of these is needed for an ending. Each changes something.

| # | What | Where the idea comes from | Consequence |
|---|---|---|---|
| 1 | `mains`: the desk isolator | marked | same circuit as the DESK breaker: kills keypad, desk and monitor, stops a countdown (*paused*), frees the plate over the lamps |
| 2 | `phonecard`: pull the card out from under the telephone | a corner of it shows | the internal numbers. Control, Personnel and Works had none before |
| 3 | 118, Works | the card, a mail | one cover a night |
| 4 | 250, Stores | the card | quote the resignation form's number and a battery comes down in the lift: a way to the violet lamp without a strike and without stopping the clock |
| 5 | 418, your relief | the card | nine flashes: the clue *Signal* never had |
| 6 | 101, "Are there any instructions?" | the engraving on the blanks | the keys come up |
| 7 | Screwdriver on the channel knob | the knob stops dead at four, with a screw beside the stop | channel five, for good: what the eye sees |
| 8 | Channel five with the eye open | | 8162, on a label nobody can read any other way |
| 9 | `linebox` on THRU | | the other guard by telephone: their shape, and a second way to agree on five o'clock. While it is not on OUT the telephone does not ring for you, and Control writes that down |
| 10 | `logger`: play | | how last night ended |
| 11 | `logger`: record | | one of three sentences, in your voice, the next night |
| 12 | `logger`: erase | | the desk forgets the last two endings, so *habit* starts counting again |
| 13 | Handbook over the hot kettle | "the last one stuck down" | one more page, from then on in every copy |
| 14 | `binders` on the shelf | their spines | seven papers: the face on the lamps, the one number, never five, what the cola is for, XYZZY |
| 15 | Mug against the door | | what they are doing in there, by the hour. At one they are drawing the shape |
| 16 | Tea in front of the mirror | | the U, without the violet lamp |
| 17 | 104.2, the canteen | COMPLAINTS, a mail | a card in E5 |
| 18 | Card: buy, sign, post | the canteen | two trust and the next letter at once |
| 19 | Cola on the bottom drawer, or on painted screws | COMPLAINTS: "It is for paint" | opens either. The cola finally matters |
| 20 | `yearslip` in the counter's tray | | the four years that used to be guesses |
| 21 | `cards` in the rack | | 0600, and a relief who has already left |
| 22 | `calendar` | | 1987 |
| 23 | Years 1961, 1964, 1974, 1983 | the binders | something is heard. No ending |

## Chains across the room

- **The eye.** coin → C3 → screwdriver → channel knob → complete dark → leaves → shutter → channel five → 8162 → line selector → the other guard → their shape, their five o'clock.
- **The card.** binder COMPLAINTS → 104.2 → coin → E5 → pen → letterbox → trust → letter four.
- **The page.** handbook → kettle → 1977 → everything open. It starts under a cover (the counter), so it is a reward and not a short cut.
- **The battery.** top drawer → form R-1 → card under the telephone → Stores → lift → locker → violet lamp → all the writing.
- **The face.** binder 1971–80 → the drawing → isolator → plate → lamps → *It Smiled First*. The lid's own pencil grid is the other drawing.

## The journal

`save.seen` is id → the night it was found. `g.learn(id)` writes it, once, and emits `learned(id, entry)`; `entry` is empty for things that are remembered but not worth a line. The guard's notes say what was noticed, never what to do about it.

Suggested form: a pocket notebook, opened with a key of its own, one spread per group, the newest line last, in the guard's own hand. No counters and no percentages; those belong to the filing cabinet.

<!-- journal -->
112 entries.

| Group | id | Text |
|---|---|---|
| The desk | `panel_shape` | A sheet of glass with nine dots, under slats that wait for the lift to be on the monitor. |
| The desk | `panel_array` | Forty-nine lamps. The plate over them lets go when the desk is dead. |
| The desk | `panel_colour` | One of the squares has another side. It likes music. They'd rather it didn't. |
| The desk | `panel_keys` | Three keys that stay down until there's a drill, or until somebody asks. |
| The desk | `panel_year` | A counter in a tray. It comes out if you tell the keypad what year it is. |
| The desk | `panel_lid` | A plate that says there's nothing under it. There's a lid under it. |
| The desk | `panel_eye` | Two steel leaves that part in the dark. |
| The desk | `panel_reset` | A lever, for when I've got enough wrong. |
| The desk | `panel_logger` | A tape deck behind a blank plate. It has been running the whole time. |
| The desk | `panel_line` | A switch: OUT, WORKS, THRU. |
| The desk | `desk_1977` | In 1977 there were no covers. |
| The desk | `desk_lamps` | Three lamps, one wheel. It turns with one of them lit. |
| The desk | `desk_inspection` | The inspector looks at the desk as well. |
| The desk | `channel5` | The knob goes round to five, if you take the stop out. Five is what the eye sees. |
| The desk | `alterations` | The last page of the handbook comes unstuck in steam. |
| The desk | `prog_cal` | 44. A test picture. Three knobs, and it swims until they're right. |
| The desk | `prog_power` | 17. Who gets how much: lights 1, door magnet 4, lift 3, fan 1, desk 2. Eleven in all. Heating gets the leavings. |
| The desk | `prog_signal` | 73. Shows a wave from whatever the radio is tuned to. SEND answers it, if mine looks the same. |
| The desk | `prog_archive` | 61. Files, by the year on the counter. Some of them can be amended. |
| The desk | `prog_net` | 29. A plan of the lines. Twelve relays. Records, the door and the lift are at the far side. |
| The desk | `prog_over` | 05. An interlock with three conditions, for the three keys. |
| The desk | `load_short` | The heating can only have what the rest leaves over. |
| The desk | `file_1961` | 1961: they never cut the ribbon. The desk and the door didn't agree on the date. |
| The desk | `file_1964` | 1964: opened once, from the other side. Afterwards the three keys were locked. Form O-7. |
| The desk | `file_1978` | 1978: his drawing looked fine on the tube. The tube was true then. |
| The desk | `file_1983` | 1983: there's a mat in the game, as there is here. |
| The desk | `file_1985` | 1985: nine flashes, answered. He should have given the answer back. |
| The desk | `line_records` | A line to Records. The terminal can write as well as read. |
| The desk | `line_door` | A line to the door. They hum the same note now. |
| The desk | `line_lift` | A line to the lift. There's a floor that isn't on the panel. |
| The desk | `keys_live` | The three keys are live. Control would like to know why. |
| Numbers | `code_7258` | 7258. It lights a lamp and doesn't open anything. |
| Numbers | `code_8162` | 8162, on a label nobody was meant to read from there. |
| Numbers | `read_plaque` | 1961. The plaque is older than me. The door is older than the plaque. |
| Numbers | `seen_days` | 8395 days since it was last opened. |
| Numbers | `seen_memo` | 7734, and somebody turned it upside down. |
| Numbers | `seen_vent` | 0451, scratched where nobody looks. |
| Numbers | `read_kpmanual` | The keypad came set to 0000. It would rather not hear 9999. |
| Numbers | `radio_numbers` | 97.3. She only ever says the one number. |
| Numbers | `knocks` | It knocks three, one, four, two. |
| Numbers | `read_photo` | 555-0188. I should ring her. |
| Numbers | `read_cards` | My relief has already punched in for six o'clock, and out again. |
| Numbers | `read_yearslip` | Somebody has been checking years. |
| Numbers | `cal_true` | The picture stands still at hold 2, height 7, tilt 4. The lamps are in the middle of it. |
| Numbers | `wave_static` | 106.6 answers to 3, 8, 5. |
| Numbers | `wave_numbers` | 97.3 answers to 6, 2, 0. It would. |
| Numbers | `wave_weather` | 93.7 answers to 2, 6, 3. |
| Numbers | `wave_talk` | 101.9 answers to 7, 4, 1. I've been on the air. |
| Voices | `read_phonecard` | The list under the telephone. One line is crossed out. |
| Voices | `ext_101` | Control doesn't mind being asked for instructions. It isn't used to it. |
| Voices | `ext_118` | Works will open one cover a night. It's in the agreement. |
| Voices | `ext_250` | Stores will send anything if you know the number of a form. |
| Voices | `ext_418` | My relief says: nine flashes at the door, if there's trouble. |
| Voices | `ext_617` | There's a telephone behind the door. |
| Voices | `thru` | The other guard sounds like me with a cold. |
| Voices | `thru_shape` | Their shape: right to left, down, right, down, left. |
| Voices | `mug_door` | You can hear them through a mug. It depends on the hour. |
| Voices | `radio_canteen` | 104.2. The canteen would like somebody to send a card. |
| Voices | `logger_play` | The desk knows how last night ended. |
| Voices | `logger_note` | I left myself a message. I don't remember deciding to. |
| Voices | `letter_n1` | Somebody on the inside writes letters. |
| Voices | `letter_n4` | They were given a shape to keep safe. I was given a number. |
| Voices | `letter_n5` | Five o'clock, together. |
| Voices | `forecast` | In the chamber: drizzle, clearing by four. They do a forecast for it. |
| Voices | `marzipan` | The word is marzipan. It's a word for getting in, or for getting somebody to come. |
| Voices | `file_0413` | Aldous Pell, first, a nine. |
| Voices | `file_0414` | Rose Tilley, second, a three. |
| Voices | `file_0415` | Dennis Okoro, third, a six. |
| Voices | `file_0416` | Ines Halloran, fourth, a one. |
| Writing | `uv_first` | The first guard kept a nine. |
| Writing | `uv_second` | The second guard kept a three. |
| Writing | `uv_third` | The third guard kept a six, and was sorry about the chair. |
| Writing | `uv_fourth` | The fourth guard was given a one. |
| Writing | `uv_keypad` | Four fingers on the keypad, one after another. |
| Writing | `uv_phone` | It answers on 617. |
| Writing | `uv_safe` | His watch, his watch, then the year. |
| Writing | `uv_hollow` | An X on the wallpaper. |
| Writing | `uv_mirror` | The mirror thinks the answer is U. |
| Writing | `uv_vend` | F6. |
| Writing | `uv_corners` | Four fingers on a plate with nothing on it. |
| Writing | `uv_under_mat` | Under the mat: it has never needed a key. |
| Writing | `uv_founder_back` | The Founder stopped his watch on purpose. |
| Writing | `uv_locker_in` | Somebody hid in the locker long enough to write on it. |
| Writing | `uv_under_paper` | There's older paper under the paper. It says the room goes on. |
| Writing | `uv_from_chair` | There's a sentence that only exists from the chair. |
| Writing | `uv_skirting` | There's writing for people of seven centimetres. |
| Writing | `uv_drawer_side` | In the bottom drawer: twelve. |
| Writing | `uv_array_lid` | On the inside of the plate: give it a handle. |
| Writing | `uv_coat_peg` | Ines only ever wanted the chair. |
| Writing | `uv_own_hand` | One of them is in my handwriting. |
| Writing | `uv_under_axe` | Under the axe: one of the cards went down the air duct. |
| Writing | `uv_under_fuse` | Under the fuse box: the one with no name eats seven. Starve the others first. |
| Writing | `uv_under_shelf` | Under the shelf: she waves six times, not very high, and starts from nothing. |
| The room | `read_coatnote` | Ines had my peg. |
| The room | `read_doodle` | Somebody couldn't stop drawing it. |
| The room | `read_handbook` | Ten rules, and somebody's pencil in the margins. The big screen does more than cameras. It wants a card, and one of them is where my knees go. |
| The room | `read_calendar` | It has been the 21st for some time. |
| The room | `read_binder_61` | It was opened in 1964. The page is gone. |
| The room | `read_binder_71` | A guard drew a face on the lamps. It smiled first. |
| The room | `read_binder_81` | 1987: see yourself. |
| The room | `read_binder_knocks` | Never five. |
| The room | `read_binder_complaints` | The cola is for paint. |
| The room | `read_binder_cats` | Miso is above me on the payroll. |
| The room | `read_binder_dno` | I read the one that said not to. |
| The room | `stars` | Stars on the ceiling. Somebody joined five of them. |
| The room | `mirror_steam` | The mirror was drawn on from the other side. |
| The room | `card_sent` | I sent them a card. It came back signed. |
| The room | `screws_cola` | The cola works. |
| The room | `yesterday` | With my own number on the knobs it shows last night. |
| The room | `load_mystery` | The breaker with no label won't stay down while the rest of the room is running. |
| The room | `heating` | There are pipes behind the paper, and now they're warm. |
| The room | `wire` | The red button has one wire. It goes under the rug. |
<!-- /journal -->

## Small wrong things

Picked when a night begins, by a generator seeded from the save, so the same save gives the same night. None on the first. After that about half the nights have none, two in five have one, and one in twelve has two. Never the same one twice in a night, and not again for as many nights as the table says. They wait until the player is looking elsewhere, they change nothing in the rules (a test compares the state before and after), and nothing in the game ever mentions them. `quiet(id, item)` says when; the view may leave any of them out.

<!-- quiet -->
18 anomalies.

| id | Weight | Nights between | When | Seconds | What the view shows |
|---|---|---|---|---|---|
| `clock_back` | 3 | 5 | 00:40 to 05:30; look away clock | 3.0 | The second hand of the wall clock goes back three ticks, waits, and catches up. |
| `chair_turned` | 2 | 8 | 01:00 to 05:30; look away chair, sitting false | stays | The empty chair faces the door. It stays like that until it is used. |
| `fourth_lamp` | 2 | 6 | 00:30 to 05:50; look away lamps | 2.5 | Beside the three lamps a fourth lights up in the blank metal, dim, and goes out. There is no lamp there. |
| `sleeve` | 3 | 6 | 00:30 to 05:50; look away coat | stays | The coat has one hand in its pocket. For the rest of the night. |
| `half_ring` | 3 | 4 | 01:10 to 02:50 | 0.4 | The telephone begins to ring and thinks better of it. Half a ring, no light. |
| `mug_turned` | 3 | 4 | 00:20 to 05:50; look away p_mug | stays | The handle of the mug on the shelf points the other way. Only if it is still there. |
| `day_more` | 2 | 10 | 02:10 to 05:50; look away days | 8.0 | The safety board says 0000. Next time you look it says 8395. |
| `watch_now` | 2 | 10 | 03:20 to 05:50; look away painting | 20.0 | The Founder's watch shows the time on the wall clock, for a while. Not between 08:00 and 08:30, which there is not. |
| `paper_breath` | 2 | 6 | 01:30 to 05:50; lit true | 5.0 | The wallpaper by the lift moves out by a centimetre, slowly, and back. Once. |
| `gerald_faces` | 3 | 5 | 00:30 to 05:50; look away tank | 30.0 | Gerald hangs in the middle of the tank, quite still, facing the door. |
| `slippers_stop` | 2 | 5 | 01:40 to 04:50 | 4.0 | Slippers behind the door, in step with the player: they stop one step after you do. |
| `four_nods` | 2 | 6 | 01:00 to 05:50; ch 4 | 2.0 | The snow on channel four thins. The guard in it nods, as if somebody had asked something. Snow. |
| `your_face` | 1 | 15 | 02:40 to 05:50; ch 1, found 12 | 0.1 | For three frames channel one is taken from the front. |
| `seam` | 1 | 20 | 01:00 to 05:50; look away handbook, found 5 | 6.0 | In the blank metal between the lamps and the book there is a seam that is not there. A thirteenth module. It closes. |
| `stars_moved` | 1 | 12 | 01:00 to 05:50; dark true, found 20 | stays | In the dark, the joined-up stars are the other way round. The next dark has them right again. |
| `vend_again` | 2 | 6 | 00:30 to 05:50; sold true | 1.6 | The display of the vending machine lights up with the number of the last thing you ever bought, and goes out. |
| `kettle_click` | 2 | 6 | 00:30 to 05:50; look away kettle | 0.1 | The kettle clicks, as it does when it has boiled. It has not been on. |
| `bulb_dips` | 3 | 3 | 00:20 to 05:50; lit true | 0.4 | The bulb loses an eighth of its light for a moment, as if something large had been switched on. Not here. |
<!-- /quiet -->

## What the view has to do

**Signals**, besides those it knows: `panel(id, to, how)`, `learned(id, entry)`, `quiet(id, item)`. `how` is what moved the cover: `hand`, `lever`, `works`, `year`, `code`, `channel`, `radio`, `hold`, `control`, `drill`, `dark`, `magnet`, `exchange`, `error`, `key`, `corners`, `tape`, `coin`, `screwdriver`, `cola`.

**Reading**: `g.panels` (build covers at all?), `g.state.panels[id]`, `g.visible(id)` (false for anything under a cover), `g.uv_shown(id)`, `g.doc(id)`.

**New spots** need an area each. They are invisible to the rules while `PANELS` is off:

| Spot | Where | Argument |
|---|---|---|
| `pn_shape` … `pn_line` (ten) | the cover itself, and its open edge so that it can be closed | `pn_logger`: 1 far left, 2 far right, 3 near left, 4 near right |
| `mains` | desk | |
| `logger`, `linebox`, `yearslip` | under their covers | `linebox`: OUT, WORKS, THRU or nothing to turn it by one |
| `phonecard` | sticks out from under the telephone | |
| `cards` | rack beside the punch clock | |
| `calendar` | noticeboard | |
| `binders` | shelf | the words on the spine, or nothing for a menu |
| `p_parcel` | floor of the lift | |

**Screens and pictures**: channel 5 (black until the eye's cover and shutter are open, then the underside of the monitor shelf with a Dymo label, LINE 8162); a seven-by-seven pencil drawing for documents with `art = "smile"`; the shaded door inside the plate over the lamps; pocket pictures and models for `card` and `card_signed`; E5 in the vending machine.

**Papers**: ask `g.doc(id)` for a document and its number of pages. `Texts.DOCS` does not know the new ones.

**Sounds** asked for by name: `cover_roll`, `cover_hinge`, `cover_turn`, `cover_rise`, `cover_drawer`, `cover_screws`, `cover_leaves`, `cover_pop`, `cover_latch`, `cover_dial`, `cover_catch` (a catch lets go), `cover_shut`, `cover_stuck`, `cover_corner` (1 to 4), `cover_all`, `mains`, `selector`, `steam`, `mugdoor`, `rewind`, `creak`. Heavy, close and dry: relays, felt, a spring. Nothing electronic.

**Effects**: `steam` with `mirror`.

## Left out on purpose

- No new endings. The filing cabinet stays at 156.
- No cover on the red button. It has a cage, and everybody should see it.
- No tally of covers found. A desk that tells you how many there are is a different desk.
- The lid says DON'T, the plate over it says NOTHING UNDER HERE, and the alterations page says there are no modules twelve and thirteen, which is what the tape deck and the line selector are. All three stay as they are.
