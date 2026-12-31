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

