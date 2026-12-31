# The vending machine and the things you hold

## Files

| File | What it does |
|---|---|
| `art/packs.py` | Draws the packaging (`S_pack`) and the machine's own print (`S_vend`), and shapes the packets, cans, bottle and boxes. `python art/packs.py S_pack S_vend` draws the sheets, `--look NAME` draws one piece to `build/shots/packs`, `--glass` draws the marks on the pane, `--bags` shapes the packets. A piece that did not change is not drawn again (`art/build/packs/drawn`). |
| `art/shapes.py` | Shapes with holes, folded edges, knurling, dents, spirals. |
| `art/vending.py` | The machine. `ROW` says what stands where, how many, and which are missing. |
| `art/items.py` | What you can carry, the fish, the plant, the cat. |
| `art/cat.py` | The cat as a field of distances. `python art/cat.py look FILE.png` draws it. |
| `game/view/vending.gd` | What the machine does. |
| `game/view/fur.gd`, `game/shaders/fur.gdshader`, `cateye.gdshader` | The cat's coat and eyes. |
| `game/shaders/vend_*.gdshader` | Lit header and keys, the pane, the display. |
| `game/tests/goods.tscn` | Pictures of single things: `-- out=FOLDER [ids=coin,tape] [torch]`. |

After a change to a sheet, export the models again: the places on the sheet move.

## Who decides

The rules decide what is sold. `vending.gd` only looks at `g.state.vend` once a frame and catches up:

| Change in the state | What you see |
|---|---|
| `credit` goes up | the coin has gone in, the display says THANKS |
| `slot` gets a thing | the spiral turns once, the row moves up, the front one tips, falls, bounces and lies in the tray |
| `slot` is emptied, or `tray` is taken | a hand goes in, the flap swings |
| `kicks` goes up | the machine leans out and comes back down, what stands inside has moved a little |

A thing taken before it has landed is simply gone from the shelf. A saved night starts with the sold things already missing.

## Sound moments

All are signals of `Vending`, with the place in the room as an argument. Nothing is connected to them yet. The game still plays the one recording `vend`, and the movement is timed to it.

| Signal | When, in seconds after the key |
|---|---|
| `coin(at)` | the coin drops through the slot |
| `relay(at)` | 0.00 |
| `motor(true, at)` | 0.00 |
| `tipped(at)` | 0.40 |
| `motor(false, at)` | 0.86 |
| `landed(at, heavy)` | 0.90, `heavy` from 0.08 (card) to 0.9 (cola) |
| `flap(at, open)` | when a hand goes in, and when it comes out |
| `rattled(at, how)` | every time the feet come down |

`returned(at)` is declared for the coin cup but nothing sends it yet.

## Light

The machine lights itself: a strip light behind the right-hand frame (`tube`, no shadow, because the shadow of an area light is speckled), a bare point at the top (`point`, clean shadow), and an amber lamp in front of the display. All three reach only the visual layer `Vending.INSIDE`, so nothing leaks into the room. `power` comes from the room (`dim * fl`) and takes the header, the keys and the lamps with it.

Rule for changes: every packet must be readable from 1.5 m with the torch on. The hanging bag in A4 is the first to burn out.

## Broken glass

`break_glass()` listens to the rules' `glassbreak` sound, but only while the axe is held, because the fire glass in front of the axe uses the same sound. Cracks run out from the blow. Pieces in the frame mostly stay, the rest fall and lie on the floor. `reset()` puts the pane back.

## Stock

E5 holds the greeting cards. They are hidden until the covers are in the game (`g.panels`), because the rules do not sell them before that. F6 has no shelf: there is no row F.

## Looking for faults

`tests/goods.tscn -- out=FOLDER red` paints every surface seen from its inside red. It found the torch's neck, the iron key's ring and the fish's lower fins, all turned inside out. Use it after every change of shape. The edges of paper are red by nature.

`NOBAKE=1` is only right if no shape has changed since the last bake. Used wrongly it puts scraps of other things on the duck and the mug.

## Numbers

Triangles in the file, before and after:

| Model | Before | After | |
|---|---|---|---|
| vending | in `east` | 369,230 | about 100 packets with their spirals. Two thirds are goods, a bag of crisps alone has 26,112. The engine makes its own simpler versions for the distance. |
| items | 10,562 | 74,334 | 26,112 of them are the crisps |
| tools | 11,462 | 54,138 | 19,584 of them are the knurling of the torch |
| fish | 828 | 3,076 | |
| cat | 7,376 | 35,613 | the coat is this mesh again, 14 times |
| plantleaf | 1,202 | 4,352 | |

Pictures: `vending`, `items`, `tools`, `S_pack` and `S_vend` are 4096 x 4096, each with colour, roughness/metal and tilt. `fish` is 1024. The cat and the plant have none of their own any more.

Time for one picture, High, 1280 x 720, on the owner's PC while other work was running, so only good for comparing:

| Place | Without the machine | With it |
|---|---|---|
| 1.5 m in front of it | 8.0 ms | 12.4 ms |
| leaning in to the keys | 6.4 ms | 14.9 ms |

About 2 ms of that were two area lights. One has been taken out since, and packets from the third on cast no shadow. Not measured again. The script takes 0.1 ms.

## Before and after

Before: `build/baseline/user/5_vending.png`. After: `build/shots/vend3` (1.5 m, from the side, the keys, a finger on 3), `vend2` (a purchase, picture by picture), `vend5` (broken glass), `vend6` (tray, violet light, F6), `held` (28 things in the hand), `goods1` (every thing alone). These folders are not in the repository.

## What is still weak

- **F6**: the door behind the machine stands inside it, so OPEN can be read through the glass before the machine moves. In `stage.gd`, `fx_vendslide`, the door belongs at x 2.175 instead of 2.12.

- **Sound.** None of the machine's moments has a sound of its own. The signals are there, nobody listens to them. `returned` is never sent.
- **Weight.** The bag of crisps is far too fine for what it shows. If the machine has to become cheaper, start there: 5,000 triangles would do.
- **The falling thing is not physics.** It follows a drawn path: over the edge, down behind the glass, one bounce. Two things never touch each other.
- **Rocking** shifts what stands in the rows. It never makes anything fall, because the rules say what comes out.
- **The screwdriver and the key in the hand**: the forearm hides the screwdriver. That is the grip in `hands.gd`, not the model.
- **Pictures in the pocket** (`assets/icons`) still show the old things. `tests/icons.tscn` makes them again.
- **Bounced light** of the room was baked with the old machine.
- **The cat** has one pose. Its head and tail are parts of their own, but nothing moves them in the room.
