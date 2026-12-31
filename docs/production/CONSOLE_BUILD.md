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
| `reset` | a sprung plate; the lever lies flat under it and stands up as it opens | 12 degrees | 105 degrees |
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
