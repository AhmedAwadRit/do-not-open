# The room

One guard room, eleven floors down, 1987. 4.4 by 4.0 m, 2.6 m high. This file says how the room is built, why each thing looks the way it does, which parts move, what was measured and what is still weak.

Owner: environment artist. Code: `art/room.py` (papers, list of parts), `art/shop.py` (workshop: sheet metal, pipes, screws, cloth), `art/marks.py` (wear, painted by position), `art/door.py`, `art/shell.py`, `art/south.py`, `art/north.py`, `art/east.py`, `art/west.py`, `art/bits.py`, `art/props.py`. Test pictures: `game/tests/envshots.tscn`.

## The complaint

"Generic and too clean", blank papers, plain boxes. Three causes were found in the old models:

1. **Boxes with a bevel stood for everything.** A locker was a box, a door was a box with a wheel. Real things are made: sheet is folded, castings have ribs, pipes have flanges. Now each object is built the way it was made, and its edges show the thickness of the material.
2. **Dirt had no cause.** The same noise lay on all walls. Now wear is painted once per wall, by position, and every mark has a reason.
3. **Paper was filler.** Now 28 different documents hang once each, and eight torn corners show where others were. No sheet on a wall is empty.

## Who made it look like this

| Trace | Cause |
|---|---|
| Worn path in the floor, lift to desk to door | Every shift for 26 years. The door end is worn deepest, because people stand there and listen. |
| Scratches at knee height on the door | From this side. |
| Repair weld and four shades of green on the door | It has been cut open once and closed again. Nobody painted over it with the right green. |
| Tide marks beside the door, cone in the puddle | The leak has been reported. The cone was the answer. |
| Patches of square, cleaner paint | Something hung there and was taken down. |
| Pencil notes beside the telephone | Guards who were told not to write in the log. |
| One smoke detector screw missing | It has been taken down often. |
| Boots with tied laces in the locker | The former guard left without them. |
| Coat with one button gone, thread still there | It has not been worn since. |
| Reams of paper beside the locker | One delivery a year. Nobody ordered it. |
| Tape over the cable by the desk | Somebody fell. |
| A saucer by the door | Officially there is no cat. |
| Gas bottle beside the lift | For a heater that was taken away in 1983. |
| Bricks behind the window | Eleven floors down. |

The tidy shift: binders in order, pencils in the tray, a towel folded over the radiator. The untidy shift: ashtray, crumpled paper beside the bin, a card index with a drawer that no longer shuts.

## How things are built

| Material | Thickness | Edge |
|---|---|---|
| Folded steel sheet | 1 to 2 mm | small radius, dents, turned lips |
| Cast iron and cast steel | 3 to 6 mm | 3 to 5 mm radius, ribs, bosses |
| Moulded plastic | 0.5 to 1.5 mm | soft edge, parting line |
| Timber | 7 to 25 mm | arris broken by hand, end grain |
| Cloth and leather | modelled folds | folds start where the cloth is held |

Wear lies in sheets of 480 to 560 pixels a metre, one per wall, floor and ceiling (`art/marks.py`). They are projected by world position during the bake, so a stain runs on from the wall across the pipe in front of it.

References looked at, none copied or downloaded into the project: Wikimedia Commons, category "Blast doors" (the Parukářka shelter in Prague and one blast door series), and the public picture gallery of the Kelvedon Hatch bunker. What they changed: hinges as thick as an arm, a rubber seal that has taken the paint of the frame, cable trays that carry far more cables than are in use, and signs screwed over older signs.

## Parts that move

All old names and pivots are kept. New ones:

| Part | Child of | Movement |
|---|---|---|
| `door_pin` | `door_leaf` | Empty. The leaf turns about it. |
| `crank` | `door_leaf` | +angle about `Vector3.BACK`, 0 to 1.89 rad (108 degrees). Follows the wheel. |
| `bolt_1`, `bolt_2`, `bolt_3` | `door_leaf` | Local x, 0 to −0.085 m, that is −0.045 m per radian of the crank. All three together. |
| `binder_0` to `binder_6` | body of `north` | Each turns about its bottom front edge. +0.04 rad about local `Vector3.RIGHT` tips the top out by 12 mm. |
| `coat_sleeve` | `coat` | Turns at the shoulder. |

Order for the door: wheel, crank with bolts, then the leaf about `door_pin`.

Small corrections to old faults:

- The safe's dial stuck through the Founder's portrait. The leaf now sits 45 mm behind its hinge, which has not moved.
- The seventh brass button faced into the sheet metal of the locker, so nobody could see it. It now faces into the locker.
- The tank's name plate, the door's warning label and half sign hung in the air. They now have a frame, a plate or a stud behind them.
- The binder spines were squeezed to 72 % of their width. They now have the shape they were drawn in.
- The intercom's pipe ran across the brass plaque. It now goes round it.
- The mop stood in front of the newspaper. It now leans beside it.
- Two of the thirty wall papers were empty sheets. They are gone. Square repair patches in the wall paint, which looked like paper too, now have uneven, trowelled edges.
- The door turned about its old edge when a place behind it opened. It now turns about the hinge pin everywhere.

## Hidden faces

Before a wall is baked, faces that nobody can see are removed, so that the sheet is spent on the rest. The kit's own test (`Asset.cull` in `art/kit.py`) asks at the middle of a small face, from 20 places. A face that was half covered, or only seen from close by, was thrown away and left a hole. `Made.cull` in `art/shop.py` replaces it for everything in this room:

- Every corner and edge of a face is asked, from a grid of standing, sitting and bent positions, from the camera pictures and from the cameras of the endings (`STANDS`). New ending cameras in unusual places belong in that list.
- What lies behind a wall is only seen through the lift, the vent, the safe and the door (`GAPS`).
- A part that moves is asked from all around, and loses the layers inside itself.
- Flat rings, such as frames and flanges, are cut at their corners along edges they already have. As one piece they wrapped an empty middle and wasted the sheet.

On the east wall the old test had removed 3,393 faces, 0.57 square metres, that can be seen.

## What must stay readable

`KEEP` in `art/room.py` lists, for each wall, the rectangles where controls, clues and violet writing are. `papers()` prints a warning when a sheet covers one of them by more than 6 mm. The violet writing on the floor and ceiling is kept free by hand.

## How to change something

1. Change the wall's own file. Every part keeps its name and its pivot, because rules and pictures refer to them.
2. Look at it: `art/try.py` renders single models without the game.
3. Wear on a wall: change `art/marks.py`, run `python art/marks.py N` (or E, S, W, F, C, doorf, doorb, rug, desk), then bake that model again.
4. Bake: `BAKE_SCALE=4 bash tools/blend.sh art/build_all.py -- north cabinet`, then `python art/halve.py north cabinet`. That bakes at 4096 and keeps 2048: smoother edges, and the margins between the pieces cost half as much. Without `BAKE_SCALE` it gives 2048 at once, a little coarser. `shell` stays at 4096 and is not halved.
5. Check: `python art/check_prints.py north cabinet`. "Hidden on purpose" and "torn on purpose" are listed in that script.
6. Test in a private copy (`tools/mine.sh`), then look at the wall in the game with `tests/envshots.tscn`.

