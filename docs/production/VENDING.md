# The vending machine and the things you hold

State: work in progress. Lines marked OPEN have not been checked in a running game yet.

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

## Stock

E5 holds the greeting cards. They are hidden until the covers are in the game (`g.panels`), because the rules do not sell them before that. F6 has no shelf: there is no row F.

## OPEN

- Pictures before and after, from the player's place, torch on and off.
- Triangle and texture numbers, frame time.
- What is still weak.
