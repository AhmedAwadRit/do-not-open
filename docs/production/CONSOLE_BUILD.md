# The console and its monitor: how they are built

Model: `art/console.py` (shapes), `art/console_kit.py` (folded sheet, screws, keycaps, labels), `art/console_sheet.py` (the drawn sheet `S_desk`: pencil grid, dial, slip, figures of the year, cassette, meter).
Movement: `game/view/desk.gd` (`class_name Desk`). Pictures and checks: `game/tests/desk.tscn`.

Build again:

    python art/console_sheet.py                                  the drawn sheet, about four minutes
    bash tools/blend.sh art/build_all.py -- console monitor      shapes and baked sheets
    bash tools/gd.sh --headless --import

## The desk

A guard's desk of 1961. Six bay plates of 3 mm steel lie on a dark frame with 2 mm shut lines between them; each can be unscrewed. The second bay from the left was replaced and is a slightly greener, cleaner paint: it is the one with the tape deck. The front edge is rolled over a 40 mm radius. Two pedestals with service doors, hinges, quarter-turn locks, louvres and a kick plate; end cheeks held by tie bolts; a cable tray, a junction box and a foot rail where your knees are.

Wear has causes: the lip is worn where wrists lie, there is grime round the keypad, the red button and the knob, a mug stood twice in nearly the same place, a cigarette was left on the lip, tape came off in three places.

## The covers

| Cover | What moves | Shown as `ajar` | Stops |
| --- | --- | --- | --- |
| `shape` | ten stiff slats on two bands, round a 16 mm corner, straight down behind the plate | 28 mm of dark at the near edge | the finger bar stays at the slot |
| `array` | a pan on a piano hinge; a stay whose foot runs in a rail | 4 degrees, a finger open | 110 degrees |
| `colour` | the whole module on two trunnions | 7 degrees | 180 degrees |
| `keys` | three blanks on posts, 0.15 s apart; the numerals light once they are up | 3.6 mm proud | 30 mm |
| `year` | a tray from under a fixed hood | 23 mm | 210 mm |
| `lid` | two coin screws a quarter turn, then the plate | 5 degrees | 105 degrees |
| `eye` | two leaves, each in two halves that slide into each other | 8 mm gap | 147 mm a side |
| `reset` | a sprung plate; the lever lies flat under it and stands up as it opens | 12 degrees | 105 degrees (150 in the plan: there it lies on LINE) |
| `logger` | a damped deck door | 4.5 degrees | 75 degrees |
| `line` | a round plate: a quarter turn, down 18.5 mm, away under the counter | turned a sixth | 126 mm |

`desk.gd` draws `state.panels[id]` with a remap, because 0.12 of 110 degrees is not "a finger open".

## Moments for sound

`room.desk.moment(id, what, at)`; `at` is a place in the room.

| what | when |
| --- | --- |
| `catch` | at once: the catch lets go |
| `start` | the metal begins to move, 0.03 to 0.14 s later |
| `tick` | on the way: each slat (`shape`), each key (`keys`), the first screw (`lid`), sinking and sliding (`line`) |
| `stop` | it reaches its end |
| `settle` | 0.45 s after the stop, it is still |
| `flap` | one figure of the year falls (`id` is `year`) |

## Tests of the desk

`game/tests/desk.tscn` runs the real game around the desk. `--panels` switches the covers on.

    bash tools/gd.sh --resolution 1280x720 --windowed res://tests/desk.tscn -- --fresh --panels out=DIR check reach

- `check`: for each cover shut, ajar and open: is what lies under it there, or not there; can the cover itself be touched.
- `reach`: from 13 places along the front, as near as the body gets, and from the chair, the game's own `pick()` is asked about every touch area of the desk. Shut and ajar: nothing under a cover may answer. Open: everything has to, under its own name and number. A last round has the DON'T lid up, for the four green buttons.
- `player=`, `sit=`, `view=`: pictures from standing height (1.60 m), from the chair (1.12 m), and close. `seq=ID:TO:FRAMES:NAME`: one movement, frame by frame, with the time of every sound moment.

## Things that went wrong, so that nobody does them again

- **Black lines across the steel.** `cull()` in `kit.py` looks only at the middle of a small face. A plate with rounded holes is cut into slivers a millimetre wide and 40 cm long; with the middle under a switch they were deleted. `Machine.cull` puts them back. Other models with large flat plates and rounded holes should be looked at for the same fault.
- **RESET read ESE.** The rails of the lever ran over the plate. They stop before it now.
- **Key figures sank into the caps.** The hollow of a key is made of rings, so its depth goes by the ring and not by the distance from the middle line.
- **The knob hid its own scale.** From the chair everything behind a 24 mm knob is hidden. It is 17 mm now, and the words stand further out.
- **The sheet was spent on the pedestals.** 9 of 12.6 square metres lie below the desk top. They are a node of their own, `desk_under`, with half the pixels a metre.
- **A test that passed without testing.** The first `reach` waited for physics ticks, but the room tells its areas once a picture. With all covers open it found the same 34 places as with all shut, and said PASS. It now fails when something under an open cover is missing.
- **An orange patch with no lamp.** The bounced light was recorded with the golden button glowing at its old place, which is now the tape deck. Glowing and moving parts of the desk are kept out of the recording by `desk.gd`; the recording itself has to be made again (`bash tools/gd.sh --windowed res://tests/voxels.tscn`), best once all models are in. A trial recording ran through, but nobody has looked at it in the game, so it is not committed: until then the inside of the tape deck's cover shows the patch.

## Before and after

| | before | now |
| --- | --- | --- |
| console, triangles | 26,812 | 85,245 (limit 90,000) |
| console, nodes / surfaces | 140 / 160 | 196 / 231 |
| monitor, triangles | 3,247 | 12,777 (limit 25,000) |
| console sheet | 2048 | 4096: 0.93 pixels a millimetre on the desk top, 0.47 below it |
| monitor sheet | 2048 | 2048: 0.70 pixels a millimetre |
| own drawn sheet | none | `S_desk`, 2048, 25 pictures |
| puzzles in view when a night begins | all | none of the ten, with `--panels` |

Pictures: before `build/baseline/user/1_console_camera.png`, `build/shots/desk0/`; now `build/shots/final/`.

## Where it differs from CONSOLE_DESIGN.md

| Plan | Built | Why |
| --- | --- | --- |
| `reset` opens 150 degrees | 105 | at 150 it lies on the round plate marked LINE |
| `line` sinks 12 mm and slides left | sinks 18.5 mm and slides away from you | the tape deck's well is on the left |
| `eye`: one leaf a side, 150 mm | two halves a side that slide into each other, 147 mm | a whole leaf would run into the well of `lid` |
| `shape` travels 290 mm | 283.5 mm | the finger bar has to stay where a hand can reach it |
| golden button at (-0.44, -0.25) | (-0.010, -0.300), under a round plug | the tape deck is there now |
| DON'T lid opens 109 degrees | 86 | the plate over it leans behind it |

## Still weak

- From the middle and from the right, the open `reset` plate stands in front of THRU on the line switch. From the left it is clear.
- From the chair, low labels behind tall parts are hard to read: the channel scale, the three lamps, LOCKS.
- In daily work the pictures use the quick compression: at 40 cm small square patches show along seams. A release should import `console_*` and `monitor_*` with high quality.
- `BY INSTRUCTION OF CONTROL ONLY`, `VIEW` and the labels of the lamps are small. They read when you lean in, not from one step back.
- 231 surfaces are 71 more than before. The frame time has not been measured.
- The ticks and stops of the covers (`moment`) are not connected to a sound yet.
- Missing faces: seen from three leaning positions with the covers shut, a line 1 mm high and 5 cm long is open behind the cage of the red button, one spot of 6 mm at the right end and one of 3 mm under the desk. With the covers taken away, larger ones show deep under the desk (up to 47 mm). `Machine.cull` puts back long thin faces only; small ones are still judged by their middle, as in `kit.py`. A face missing from a small part that lies flat on a plate would not have been found this way.

## Can GameRules.PANELS be switched on?

The desk is ready. The switch is `const PANELS := true` in `game/core/game.gd`. What was missing on 31 December has been committed since: channel five on the monitor, the places for `phonecard`, `cards`, `calendar`, `binders` and `p_parcel`, and the note "Written down" for `learned`.

Not needed for it, but without anyone listening:

- `desk.moment`: the main sound of each cover plays already (`cover_*` in `audio.gd`); the small ticks, stops and flaps do not.
- `quiet`: the small wrong things. Two of them belong to this desk, the fourth lamp and the thirteenth seam, and have no picture yet.

## Lines for others

- Sound, in `audio.gd` once the room stands (not tried): `room.desk.moment.connect(func(_id, what, at): if what == "tick": one("relay", -14.0, 1.3, at))`
- `cull()` in `art/kit.py` drops very thin triangles. On large flat plates with round holes that leaves black hairlines; `Machine.cull` in `art/console_kit.py` puts them back.

## What was run, 31 December

- Rules (`tests/run.gd`): PASS 4846/4846. It plays every ending twice, without covers and with them.
- `tests/desk.tscn`, `check reach`: PASS on commit eaf8254. 34 places answer with covers shut or ajar and none of them is under a cover; 106 answer with covers open, 110 with the DON'T lid up. Five of them cannot be used from the chair. Not repeated after the last small change to `desk.gd` (which parts the light recording leaves out, and one tick too many at the end of the shutter).
- The ten movements, five frames each: looked at, nothing runs through a neighbour (`build/shots/seq/a.jpg`, `b.jpg`).
- Not run: `hands.tscn`, and a whole night played by hand with the covers on.

