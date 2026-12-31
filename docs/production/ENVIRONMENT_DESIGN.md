# The room

One guard room, eleven floors down, 1987. 4.4 by 4.0 m, 2.6 m high. This file says how the room is built, why each thing looks the way it does, which parts move, what was measured and what is still weak.

Owner: environment artist. Code: `art/room.py` (papers, list of parts), `art/shop.py` (workshop: sheet metal, pipes, screws, cloth), `art/marks.py` (wear, painted by position), `art/door.py`, `art/shell.py`, `art/south.py`, `art/north.py`, `art/east.py`, `art/west.py`, `art/bits.py`, `art/props.py`. Test pictures: `game/tests/envshots.tscn`.

## The complaint

"Generic and too clean", blank papers, plain boxes. Three causes were found in the old models:

1. **Boxes with a bevel stood for everything.** A locker was a box, a door was a box with a wheel. Real things are made: sheet is folded, castings have ribs, pipes have flanges. Now each object is built the way it was made, and its edges show the thickness of the material.
2. **Dirt had no cause.** The same noise lay on all walls. Now wear is painted once per wall, by position, and every mark has a reason.
3. **Paper was filler.** Now 28 different documents hang once each, and eight torn corners show where others were. No sheet on a wall is empty.

## Before and after

![The same eight views before and after](img/room_before_after.jpg)

The camera stands in the same places. Torch, exposure and hands were changed by others in the same days, so compare the things, not the brightness.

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
| Reams of paper under the extinguisher | One delivery a year. Nobody ordered it. |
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
- After the desk was rebuilt, the bin stood up to 6 cm inside its foot. The bin moved to the left. The reams stood in the way of the locker's door, a box went through the locker's floor, two boxes cut into a pipe on the east wall. They were moved, the box in the locker is gone.

## Hidden faces

Before a wall is baked, faces that nobody can see are removed, so that the sheet is spent on the rest. The kit's own test (`Asset.cull` in `art/kit.py`) asks at the middle of a small face, from 20 places. A face that was half covered, or only seen from close by, was thrown away and left a hole. `Made.cull` in `art/shop.py` replaces it for everything in this room:

- Every corner and edge of a face is asked, from a grid of standing, sitting and bent positions, from the camera pictures and from the cameras of the endings (`STANDS`). New ending cameras in unusual places belong in that list.
- What lies behind a wall is only seen through the lift, the vent, the safe and the door (`GAPS`).
- A part that moves is asked from all around, and loses the layers inside itself.
- Flat rings, such as frames and flanges, are cut at their corners along edges they already have. As one piece they wrapped an empty middle and wasted the sheet.

- The game draws a face from its front only. Sheet metal and hollow turned parts that were one skin vanished from behind: shelf boards from below, the locker's roof, the ceiling fitting, the lamp above the door. `_sides` finds open surfaces that can be seen from behind and turns them over, or gives them an inner skin 1 mm behind the first.

On the east wall the old test had removed 3,393 faces, 0.57 square metres, that can be seen.

## Numbers

<!-- numbers -->
| Model | Triangles before | now | Limit | Sheet | Pixels per metre |
|---|---|---|---|---|---|
| `shell` | 5,507 | 53,155 | none of its own | 4096 | 330 |
| `papers` | 3,552 | 7,680 | 60,000 | 512 | documents come from the print sheets |
| `door` | 17,050 | 63,992 | 90,000 | 2048 | 290 |
| `south` | 8,322 | 43,198 | 60,000 | 2048 | 449 |
| `bulb` | 1,984 | 6,052 | 60,000 | 512 | 533 |
| `north` | 13,978 | 39,818 | 60,000 with `cabinet` | 2048 | 386 |
| `cabinet` | 6,668 | 18,934 | 60,000 with `north` | 2048 | 475 |
| `east` | 16,462 (with the vending machine) | 39,361 | 60,000 | 2048 | 610 |
| `west` | 13,278 | 53,835 | 60,000 | 2048 | 247 |
| `bits` | 12,712 | 35,502 | 60,000 | 2048 | 383 |
| together | 99,513 | 361,527 | | | |
<!-- /numbers -->

Holes were tested without the clean-up's own rule: a million random rays from eye heights all over the floor. A ray that meets the back of a face looks through a hole or at a skin with one side.

Hits from behind, final state: shell 0.00 %, door 0.03 %, south 0.13 %, north 0.11 % (21.6 % while the shelf boards had one skin), cabinet 0.06 %, east 0.04 %, west 0.05 %, bits 0.38 %. One ray of a million met nothing at all. The rule tests passed 4846 of 4846 with these models.

## Still weak

- **West wall and door are the coarsest.** They carry the most surface on one 2048 sheet, see the table. The game lays real-size detail over every sheet, so it does not look blurred at 30 cm, but stains and chips have soft edges there. Remedy: give the lift car a sheet of its own.
- **The shell's sheet is a third empty.** Long pipes and conduits pack badly. Cutting them into lengths would give the walls about a fifth more pixels.
- **The coat is nearly black** when only the bulb is on. Its folds need the torch.
- **The bar that links the three bolts passes through the key.** It slides 85 mm. When the key is in the lock, the bar crosses its shaft on the way and stands close beside it at the end, in front of the lock's plate. Remedy: a bend in the bar around the lock, and one bake of the door.
- **Things on the floor were tested for overlap only at the end**, and only for `bits`. The other models were looked at, not measured against each other.
- **Close behind objects** the torch lights very little: it is held beside the eye and its beam passes the thing you lean over. That is the torch's design, not the room's.
- **Pictures so far were taken with the fast texture compression** of daily work. It shows small blocks on dark, smooth metal. The release import (`tools/textures.py fine`) has not been looked at with these models.
- **The coat's sleeve** has its own joint, but the value for a hand in its pocket is calculated, not seen.
- References were looked at as pictures on the web. Nobody has measured a real door of this kind.

## What must stay readable

`KEEP` in `art/room.py` lists, for each wall, the rectangles where controls, clues and violet writing are. `papers()` prints a warning when a sheet covers one of them by more than 6 mm. The violet writing on the floor and ceiling is kept free by hand.

## How to change something

1. Change the wall's own file. Every part keeps its name and its pivot, because rules and pictures refer to them.
2. Look at it: `art/try.py` renders single models without the game.
3. Wear on a wall: change `art/marks.py`, run `python art/marks.py N` (or E, S, W, F, C, doorf, doorb, rug, desk), then bake that model again.
4. Bake: `BAKE_SCALE=4 bash tools/blend.sh art/build_all.py -- north cabinet`, then `python art/halve.py north cabinet`. That bakes at 4096 and keeps 2048: smoother edges, and the margins between the pieces cost half as much. Without `BAKE_SCALE` it gives 2048 at once, a little coarser. `shell` stays at 4096 and is not halved.
5. Check: `python art/check_prints.py north cabinet`. "Hidden on purpose" and "torn on purpose" are listed in that script.
6. Test in a private copy (`tools/mine.sh`), then look at the wall in the game with `tests/envshots.tscn`.

