# Writing under the violet lamp

## How it works now

The lamp is made of two things: the lamp in the locker and a nine-volt battery (smoke detector, wall clock or, with the covers, Stores). While it is in the hand, `game/view/ink.gd` calls `g.uv_seen(id)` for a piece of writing once all of this has been true for a quarter of a second: it is closer than 2.4 m, inside the beam, on the side that faces the lamp, with nothing solid in between, in the picture, and seen from within its `angle`. Sweeping the beam across a wall does not count as reading it. The writing in place today is listed in `EXISTING_MECHANICS.md`. Two pieces matter to the rules: `keypad` (the guard knows the number and may give it away) and `hollow` (the wall gets a name).

With `GameRules.PANELS` on, every id that is seen is also remembered for good and may have a line in the journal.

## What is new

Until now all of it was simply there, once you had the lamp. The new pieces have to be uncovered, warmed, crouched for or sat down for. `g.uv_shown(id)` says whether a piece exists at the moment; the view only draws it when that is true, and `uv_seen` ignores an id that is not shown. The angle is the view's to keep: `ink.gd` takes `angle` from `Documents.UV` and measures it between the piece's own +z axis and the line to the eye. 180 means anywhere on the lit side.

<!-- writing -->
14 pieces, on top of those already in the room.

| id | Text | Where | There when | Angle | What it is for |
|---|---|---|---|---|---|
| `corners` | (four finger marks, each fainter than the last) | corners of the blank plate on the desk. Strengths 1, .75, .5, .3 on corners 4, 1, 3, 2 (near right, far left, near left, far right) | shut: logger | any | the order that opens the tape deck |
| `under_mat` | for us. it has never needed one | floor under the doormat | mat_up: true | any | that the house key is for the door after all |
| `founder_back` | he stopped it at the moment. they say it was the right moment | back of the portrait, once it is swung open | painting: true | 60° | that the watch is worth reading |
| `locker_in` | it counts to a hundred. then it says it again. three hours and it gives up | inside of the locker door, seen from inside | hiding: true | any | how long to hide |
| `under_paper` | (an older wallpaper, and an arrow) THE REST OF THE ROOM IS THIS WAY | west wall, behind the seam that curls when it is hot; the arrow points at the hollow bit | hot: 35 | 70° | where the wall is thin |
| `from_chair` | turn everything off. stay sitting | north wall and shelf edge in one line, stretched so that it only reads from the chair; from anywhere else it is loose strokes | sitting: true | 6° | asleep |
| `skirting` | we were all this size to begin with. come in | skirting beside the hole, letters 4 mm high | small: true | any | that the hole is a door as well |
| `drawer_side` | it joins in after twelve | inside of the bottom drawer, left side | drawer3: true | any | how often to squeak |
| `array_lid` | it only opens if you give it a handle | inside of the plate over the lamps, across the pencil grid | open: array | any | which lamp of the door people forget |
| `coat_peg` | INES. i only ever wanted the chair | wall behind the coat | coataside: true | any | nothing you can use |
| `own_hand` | you wrote this one | edge of the desk where your left hand rests | found: 20 | any | nothing you can use |
| `under_axe` | one of the cards went down the air duct. i heard it land | under side of the axe's cabinet, from your heels |  | any | where the card PLAN is |
| `under_fuse` | the one with no name eats seven. starve the others first | under side of the fuse box, from your heels |  | any | what the breaker without a label draws |
| `under_shelf` | she waves six times, not very high, and she starts from nothing | under the shelf with the kettle, from your heels |  | any | the wave of 97.3 |
<!-- /writing -->

## Notes for whoever draws it

- **`corners`** must be fingerprints, with the same fading as on the keypad, and nothing else on the plate. That is the whole clue: the rule was learned somewhere else in the room.
- **`from_chair`** is stretched over the north wall and the edge of the shelf so that it closes up only from the seated eye (x and z of the chair, 1.12 m high). Within 6 degrees of that line it is a sentence; elsewhere it is loose strokes that look like cleaning marks. Do not add an arrow. Two things to get right: the piece's +z axis has to point at that eye and not straight out of the wall, or `ink.gd` measures the wrong angle; and the chair can be pushed, so "the chair" is the place it has at the start of a night, (0.12, -0.55). Six degrees is about 19 cm at 1.8 m. Somebody who has pushed it further than that has to push it back. *Asleep at the Door* has another clue besides.
- **`under_paper`** belongs to the seam that curls when the thermostat is at 35 or more. The rules only say that it is warm enough. The curl itself should be visible in ordinary light.
- **`array_lid`** crosses the pencil grid in another hand, and later. The pencil is visible without the lamp; the sentence is not.
- **`locker_in`** and **`skirting`** are read at arm's length. Letters 9 mm and 4 mm.
- **`own_hand`** uses the player's hand from the journal, not that of an earlier guard. It is on the desk from the twentieth ending. It has always been there.

## Routes round the lamp

Nothing that matters is behind the lamp alone:

| Writing | Without the lamp |
|---|---|
| fingerprints on the keypad (7258) | no other way, as before. The other guard never asks before letter four |
| the U | steam on the mirror |
| 8, 15, 61 | the watch in the portrait and the plaque |
| X on the wall | the wall sounds different when it is touched |
| 9, 3, 6, 1 | no other way, as before |
| 617 | no other way, as before. The number on the card under the telephone is crossed out |
| F6 | the machine has an F and a 6, and takes no coin |
| the corners of the plate | the cassette, or 24 tries |
| "turn everything off, stay sitting" | the dark says "That's better. No." and the chair is right there |
| twelve | the duck's sixth squeak is answered |

## What stays unexplained

*He stopped it at the moment, they say it was the right moment.* *I only ever wanted the chair.* *You wrote this one.* No document, voice or ending refers to them.
