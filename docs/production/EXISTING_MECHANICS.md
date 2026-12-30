# What the game already does

Read out of `game/core/` (`game.gd`, `world.gd`, `codes.gd`, `texts.gd`) at the start of the overhaul. Spot ids are in `code`: they are the names the rules use for a thing you can touch. `run.gd` checks that every spot, item, code, telephone number, station and terminal command of the rules is mentioned in this file.

Nothing here is planned; the new desk is in `CONSOLE_DESIGN.md`.

## Time

| Rule | Value |
|---|---|
| Night | 00:00 to 06:00. At 06:00 the relief is in the lift. At 07:00 the night ends by itself (*overtime*) |
| Standing about | half a minute on the clock for each second: 12 real minutes for a whole night |
| Sitting or hiding | 8 minutes for each second: 45 seconds for a whole night. It drops back to the slow rate for 7 to 30 s whenever something happens (`attention`) |
| Reading, or an open menu | the clock stops; timers and countdowns in seconds do not |
| Clock without its battery | nothing measured in minutes moves. Everything measured in seconds still does |
| Winding the clock | one hour, never past 06:00; winding into 06:00 ends the night (*fasthands*) |
| Holding still | 120 s without touching anything: *statue*. 40 s looking at the door: *watchedpot*. Sitting, hiding, reading, menus and the peephole do not count |
| Leaving the window | 20 s in the background: *lookedaway* |

### What happens by itself

| At | What | Needs |
|---|---|---|
| 1.5 s and 9 s | Control's two welcome lines | |
| 00:20 | first letter through the letterbox | |
| 12 minutes after a friendly answer, 25 after a cool one | letters two and three | a pen; the answer |
| after letter three | letter four. If trust is under 3 it is put off by half an hour at a time, with a line that says they would like you more if you brought something | trust of 3 |
| 6 minutes after you wrote 7258 | letter five | letter four answered |
| 01:00 | Control rings | telephone free, no menu open |
| 02:00 | the door knocks 3-1-4-2 | |
| 02:30 | somebody stands by the door, on the monitor only | the monitor has been touched, and is on |
| 03:00 | somebody rings for Pauline | as at one |
| 03:45 | warning of the inspection | |
| 04:00 | the inspector | small: *underfoot*. Hiding: "Nobody here. Very tidy." |
| 05:00 | two soft knocks | with letter five they mean "ready" |
| 06:00 | relief in the lift; you are got out of the chair | |
| 07:00 | *overtime* | |

A telephone rings for 25 s.

## The door

| Thing | What it does |
|---|---|
| `door` | Knock (rule 10). From 02:00 a single knock is answered with 3-1-4-2 after 3 s. Five knocks inside 7 s: *twobits*. Axe: five blows, *ow*, the first one is a strike. Screwdriver, extinguisher: a remark. Half a sign: *restofsign*. Duck: squeaks. If everything but *nothingleft* has been found the door is ajar and this ends the game for good |
| `sign` | DO NOT OPEN, bottom half missing. Half a sign: *restofsign* |
| `peephole` | Held, 14 s: *staring*. Three remarks. Doing anything else stops it |
| `letterbox` | A note if there is one; otherwise reach in (*handshake*), say hello (rule 3), close. Post things: iron key *theirturn*, signed form *accepted*, handbook *policy*, keycard *identity*, cassette *mixtape*, violet lamp *lightreading*, crisps or chocolate (rule 4, trust once each). A coin comes back polished, the brass key comes back with a note. Unsigned form, dead lamp, sandwich, pizza, pen, axe, duck, half a sign and red card are refused with a reason |
| `catflap` | MISO. Small: *throughflap*. Sandwich (rule 4, trust): the cat comes after 8 minutes. Crisps, chocolate: as the letterbox. Pizza: *extralarge*. Tea (rule 4, trust once): the mug comes back. Cat, duck: remarks and squeaks |
| `mat`, `p_matkey` | A key under it |
| `bell` | Slippers. Hiding within 15 s: *dingdong* |
| `keypad` | Below. Tea or water: *everynumber*. Gerald and the axe are refused |
| `pattern` | Below |
| `keyhole` | Iron key turns, lights a lamp, can be taken back. Brass key snaps: *wrongkey*. Mat key: *spareKey*. Screwdriver refused |
| `wheel` | Ten pulls with no lamp lit: *upperbody*. With lamps lit it opens, and which lamps decide where to: code *smallerdoor*, key *mops*, shape *wetpaint*, code and key *behindyou*, code and shape *signage*, key and shape *breathesin*, all three *stillwarm*, or *bothsides* if you gave the other guard the number, they have knocked at five and it is 04:58 or later |
| `lamps` | Says how many are lit |
| `hinge` | Three screws: *unhinged*. The axe counts as hitting the door |
| `intercom` | A knock-knock joke (*knockknock*), "Please" three times (*please*), "What are you?" (all rule 3) |
| `plaque` | THIS PLAQUE WAS INSTALLED IN 1961. THE DOOR WAS ALREADY HERE |
| `days` | DAYS SINCE LAST OPENING: 8395 |
| `hollow` | A thin bit of the west wall. Axe, three blows: *longway*. The violet lamp marks it with an X |

Opening the door in any way during the first 20 seconds is *coat*. Opening it in any way with rules 2 to 10 all broken is *everyrule*. Touching almost anything on the door side spoils *exemplary*.

### Codes on the keypad

7258 is the official one: it lights a lamp and opens nothing. Any other four digits are one wrong try; the tenth in a night is *bruteforce*.

| Code | Ending | Where it can be found |
|---|---|---|
| 7258 | (lamp) | fingerprints on the keys under the violet lamp, brightest first |
| 0000 | factory | leaflet, top drawer |
| 1234 | audit | mail 2 |
| 1961 | ribbon | brass plaque |
| 0314 | geraldsroom | plate on the tank: born 14 March |
| 0417 | personal | your number |
| 0600 | tomorrow | when the shift ends |
| 7734 | hell | under the memo |
| 0451 | wronggame | inside the air vent |
| 3142 | counting | the knocking |
| 9361 | reunion | four notes under the violet lamp, one number each |
| 8395 | zerodays | safety board |
| 9999 | rollover | leaflet: do not enter the maximum value |
| 6209 | numberslady | radio, 97.3 |
| the real time of day | punctual | mail 5. A code from this list wins if they are the same |

### Shapes on the glass

Three by three dots, numbered like a telephone. A shape counts from either end.

| Shape | Dots | Ending | Where it can be found |
|---|---|---|---|
| S | 3-2-1-4-5-6-9-8-7 | (lamp) | letter four |
| Z | 1-2-3-5-7-8-9 | naproom | SHH poster |
| U | 1-4-7-8-9-6-3 | itsyou | mirror, violet lamp |
| spiral | 1-2-3-6-9-8-7-4-5 | inward | envelope, middle drawer |
| kite | 4-2-6-8-5 | planetarium | stars on the ceiling, complete dark for 6 s |
| M | 7-4-1-5-3-6-9 | miso | the M on the cat flap |
| one dot | 5 | smallest | nowhere |

## The desk

| Thing | What it does |
|---|---|
| `redbutton` | Cage first. Then: press (rule 2, a strike once a night) starts 60 s; press again stops it. Zero: *softboiled*. Stopping it with 3 s or less left: *showingoff*. 25 presses: *compulsion*. Held for 8 s: *deadman*. Axe: *overkill*. Cat on it, cage up: *itwasthecat*. Screwdriver: *followwire*. Without power it clicks. Leaving by lift while it counts: *notmyproblem*. Cutting the desk's power while it counts: *paused* |
| `pedestal` | Side panel with four screws and seven tiny lights. Screwdriver: *followwire* |
| `hb1` to `hb7` | Seven tiny buttons: under the desk; plant pot, once dug; back of the portrait; side of the vending machine; fuse box; under the memo; locker. In order up: *inorder*. Down: *backwards*. Any other order: the gold button rises |
| `gold` | *gold* |
| `matrix` | 49 lamps, seven by seven. All lit: *allon*. A door with a handle: *drawadoor*. A smile: *smile*. A cross from corner to corner: *xmarks* |
| `colour` | Green, red, blue, yellow. Plays a tune one note longer each time, six rounds: *goodpupil*. Three mistakes: *simondidnt* |
| `roman` | Three presses of I, II, III. III II I: *liftoff*. III I II: *drill*. I II III: "Everyone tries that." |
| `year` | 1987, from 1900 to 2099, in steps of 1 and 10. Settles after 3 s. 1900: *bedrock*. 1960: *delivery*. 2000: *rolledover*. The real year: *yourtime*. 2099: *museumpiece*. 1999: a line |
| `flap` | A lid that says DON'T |
| `green1` to `green4` | Under the lid: a face, a flicker, a knock, a rattle. All four, in any order: *wesaid* |
| `shutter` | An eye. Open for 40 s: *blinkfirst*. Water: it closes, the count starts again, trust once. The pen is refused |
| `reset` | Puts the desk back. Three times: *resetting* |
| `screen` | Monitor on and off |
| `cctv` | Channels 1 the door, 2 the lift, 3 a corridor that is not there, 4 this room with a guard who is not you. 25 s on channel 4: *channelfour* |
| `terminal` | Below |
| `phone` | Below |
| `handbook` | Read it or take it |
| `photo` | 555-0188 on the back |
| `p_pen` | Pen |
| `panic` | Silent alarm. 45 minutes later: *response* |
| `kettle` | Boils in 6 s, then stays hot all night. Mug: water, or tea once hot |
| `p_mug` | Mug |

The figure on the monitor comes a step closer for every 14 s nobody looks at the screen and goes back a step for every 8 s somebody does. At five steps: *behindme*. Monitor off for 30 s while they are there: *offscreen*. Off and on again: gone for 40 minutes.

### Terminal

Password GERALD. Commands: HELP, MAIL, READ n (seven mails), REPLYALL (*replyall*), ROSTER, ROSTER END NOW (*roster*), RECORDS, DELETE n (0417 or ME: *deleted*), OPEN DOOR (asks for a word; MARZIPAN: *sudo*), RUN DNO (a game: LOOK, WAIT, OPEN DOOR which is *nestedgame*, QUIT), LOGOUT or EXIT. Not in HELP: XYZZY (*nothinghappens*), PLUGH, DIR or LS, TYPE WHY, CAT.

### Telephone

Seven digits, dial, clear, hang up.

| Number | Who | What |
|---|---|---|
| 0 | operator | hold for 30 s: *hold* |
| 101 | Control | what is behind the door; "I've opened it": *confession*; once somebody has written: *employee* |
| 123 | the time | "It is later where it is" |
| 304 | yourself | *foryou* |
| 404 | the department that cannot be found | against the door: *grievance* |
| 617 | behind the door | *longdistance* |
| 999, 911, 112 | police | the second call: *emergency* |
| 555-0142 | pizza | twenty minutes later, in the lift (rule 9) |
| 555-0188 | your mother | *mother* (rule 9) |
| 555-0199 | news desk | *press* (rule 9) |
| any other 555 | not in service | rule 9 |
| any other | "disconnected. So has the person." | |

Calls that come in: Control at 01:00 (*confession* again), Pauline's caller at 03:00 (*pauline*).

## The rest of the room

| Thing | What it does |
|---|---|
| `drawer1` | Form (`p_resign`), fish food (`p_fishfood`), leaflet (`kpmanual`) |
| `drawer2` | Locked, brass key. Cassette (`p_tape`), envelope with a spiral (`doodle`) |
| `drawer3` | Opens on the fourth pull. Duck (`p_duck`) |
| `chair` | Sit; spin (rule 7), ten times: *dizzy*; look under the cushion: a coin |
| `radio` | Below |
| `lift` | Needs power, your keycard and full size. Red card: *promotion*. Axe with the power off: *betweenfloors*. Who leaves how is decided in this order: with the cat *stolecat*, with Gerald *stolefish*, fire alarm *evacuation*, countdown *notmyproblem*, before 00:15 *notforme*, before six *abandoned*, trust of 3 and three letters *penpals*, not punched in *unpaid*, nothing touched *exemplary*, else *endofshift* |
| `p_pizza` | On the floor of the lift |
| `punch` | Punch in, once |
| `lightswitch` | Bulb on and off. Eight times inside 30 s with 89.1 on: *disco* |
| `coat` | A coin and Ines's note; after that it can be pushed aside |
| `locker` | 3-0-4. Violet lamp without a battery (`p_torch`), tiny button 7. Hide in it; three hours: *hideseek* |
| `mirror` | Five looks: *afteryou* |
| `fusebox` | Six breakers. Tea or water: *conductivity*. Axe refused |
| `clock` | Wind it, take the battery, put one back. Sitting for 30 s beside a stopped clock: *longestshift* |
| `fireaxe` | Glass (a strike), then the axe |
| `alarm` | Water rises for 60 s: *highwater*. Makes leaving *evacuation* |
| `p_ext` | Extinguisher |
| `camera` | Waving. Foam: no more strikes; 40 minutes later: *camerashy* |
| `smoke` | A battery and a strike |
| `noticeboard` | A closer look |
| `memo` | 7734 and tiny button 6 underneath |
| `thermostat` | 4 to 40 degrees (rule 8). 30 minutes at 38 or more: *freshcoat*. At 5 or less: *coldstorage* |
| `painting` | On a hinge. Safe and tiny button 3 behind it |
| `safe` | 8, 15, 61. `p_redcard`, `p_signhalf` |
| `vent` | Screwdriver. 0451 inside. Small: *ductwork* |
| `window` | Boards. Axe: *naturallight* |
| `plant` | Dig: brass key, tiny button 2. Three drinks at least 20 minutes apart, then climb: *beanstalk* |
| `tank` | Gerald. Tap (rule 5), reach in, salute. Fed (25 s of eating) you can take the iron key or scoop him into a mug. Fed in three different hours: *review* |
| `vending` | A coin and a slot. Axe: *looting* |
| `vendtray` | What you bought; once, somebody's change |
| `vendkick` | The second kick pays a coin. The fifth: *likely* |
| `rug` | Rule 6. The hatch is under it |
| `hatch` | *pleaseopen* |
| `mousehole` | A small green light. Small: *scalemodel* |
| `cat` | Miso, once she is in the room |
| `self` | Whatever is in your hand, on yourself |
| `flashlight` | Your torch. Nine switches inside 12 s at the door: *signal* |
| `quit`, `konami` | *donotquit*, *cheater* |

### Breakers

| Label | Off |
|---|---|
| `lights` | the bulb |
| `maglock` | with the lights off as well for 3 s: *failsafe* |
| `lift` | no lift |
| `vent` | air goes in 60 minutes: *stuffy* |
| `console` | desk, keypad and monitor are dead. The terminal's screen goes out, but the rules still answered typed lines (see Defects) |
| `mystery` (no label) | *unlabelled* |

### Dark

"Dark" means no bulb, no torch and no monitor. After 4 s of it in the chair: *asleep*. After 60 s on your feet: *eyesadjusted*. After 6 s the stars on the ceiling are pointed out. Holding the violet lamp stops the count.

### Vending machine

A1 crisps, A2 chocolate, B1 sandwich, B2 cola, C3 "Assorted" (a screwdriver), D4 "Small". One of each. F6 needs no coin: *outofstock*. Everything else is "not a thing it sells". There are four coins in a night: cushion, coat, coin return, second kick.

### Radio

89.1 music, 93.7 weather, 97.3 numbers, 101.9 talk, 106.6 static. Within 0.16 either side. 35 s of static: *goodlistener*. Cassette: side A gives MARZIPAN after 6 s, side B for 14 s: *sideb*.

### Things to carry

| Item | Comes from | Used on |
|---|---|---|
| keycard | you start with it | lift, letterbox |
| pen | desk | letters, form, (eye: refused) |
| mug, mug_tea, mug_water, mug_fish | shelf, kettle, tank | keypad, fuse box, plant, cat flap, eye, yourself |
| resign, resign_signed | top drawer, pen | letterbox |
| fishfood | top drawer | tank |
| brasskey | plant pot | middle drawer (stays in your pocket), keyhole, letterbox |
| ironkey | tank | keyhole, letterbox |
| matkey | doormat | keyhole |
| coin | four places | vending machine, letterbox, yourself (third flip: *onitsedge*) |
| tape | middle drawer | radio, letterbox |
| handbookc | desk | letterbox, yourself |
| torch_dead, battery, torch | locker; smoke detector or clock | they join by themselves. The violet lamp shows writing |
| axe | glass case | door, hinges, wall, lift, window, vending machine, red button |
| extinguisher | by the door | door, camera |
| screwdriver | C3 | hinges, vent, side panel, red button |
| crisps, chocolate, sandwich, pizza | machine, telephone | yourself (any three: *lunchbreak*), door |
| cola | B2 | yourself. No ending needs it |
| smallcan | D4 | yourself: you are 7 cm tall for the rest of the night. Only low things can be reached |
| redcard, signhalf | safe | lift; sign and door |
| duck | bottom drawer | door, cat flap, yourself (twelve squeaks: *duet*) |
| cat | cat flap | red button, lift |

Five mugs of tea drunk: *fifthcup*.

## Writing under the violet lamp

Placed by `game/view/ink.gd`, drawn by `art/uvprints.py`. The rules are told by `uv_seen(id)` when the lamp is close and pointed at it; only two of them change anything: the keypad's fingerprints let you give the number to the other guard, and the X renames the hollow wall.

| Where | What |
|---|---|
| south wall, low, by the door | I was FIRST. my number is 9 |
| side of the vending machine | second guard here. 3. pass it on |
| back of the chair | 6 — i was the third. sorry about the chair |
| floor, under the rug | number four. they gave me 1 |
| keypad | fingerprints on 7, 2, 5, 8, each fainter |
| desk, by the keypad | fingers fade. brightest = first |
| wall under the telephone | IT ANSWERS ON 617 |
| wall under the portrait | his watch, his watch, then the year |
| west wall | X |
| mirror | the answer is U |
| vending machine | F 6 |
| door | WHO IS THIS SIGN FOR, and: it is a different room every time |
| ceiling | stop looking up here and go to sleep |
| lift | nobody ever comes back for their coat |
| window | knock harder than that |
| north wall | the paper is not blank |
| south wall | it stands where you stood |
| floor | bare footprints from the door to the lift |

## Company matters

**Strikes.** Red button, axe glass, using the axe, smoke detector, being untidy at the inspection (rug moved, portrait open or axe taken, in that order). Each counts once a night. The third is *letgo*. None are given while the camera is foamed.

**Rules.** The ten of the handbook. Breaking 2 to 10 in one night makes Control say so, and any way of opening the door *everyrule*.

**Trust.** Hidden. Friendly answers, food, tea and water for the eye each give one; answering "Yes" to "Are you terrible?" takes two. Three are needed for letter four and *penpals*.

## What is kept between nights

`save`, a dictionary the view writes to a file:

| Key | What |
|---|---|
| `found` | ending → how many times |
| `runs` | nights begun |
| `hints`, `hinted` | hints left (three to begin with, one more for each new ending) and the endings they were spent on |
| `last` | the last two endings; a third time running is *habit* |
| `seen_intro` | the first-night introduction has been shown |

A hint costs one and gives one line of `endings.gd`. When 155 endings are found, the door is ajar and *nothingleft* is the 156th.

Nothing else is remembered: every drawer, key and letter starts again each night.

## Defects found while reading

| What | State |
|---|---|
| The terminal answered typed lines, and shapes could be drawn on the glass, with the desk's breaker off | fixed in the rules, with a test |
| `docs/WALKTHROUGH.md` said a second of standing is a minute on the clock; it is half a minute | fixed |
| `Texts.UV` holds eleven of the violet texts and nothing reads it; the real ones are in `art/uvprints.py` | reported |
| Extension 404 and 101, XYZZY, nine flashes, the smile and the door in lamps have no clue in the room | see `PUZZLE_DEPENDENCY_GRAPH.md` and `CONSOLE_DESIGN.md` |
| The cola matters to nothing | see `CONSOLE_DESIGN.md` |
