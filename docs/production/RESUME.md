# Paused on 30 December 2026, about 18:00, because the PC was overloaded

Nothing of this project runs any more. Last commit before the pause: see `git log`. Uncommitted work of the specialists lies in the folder and in `build/my/NAME/game`.

## When it goes on

1. **At most three specialists at a time**, one Blender, one Godot (in `tools/gd.sh` and `tools/blend.sh` set the slots to 1).
2. The files of `north`, `cabinet`, `bits`, `south`, `west` and `bulb` are whole, but later bakes of `south`, `north` and `bits` were still in the queue: bake them once more before they are committed. Stopped in the middle, to be run again: imports in the private copies of `sets`, `room`, `vending`; the pictures of the violet ink (`build/shots/uv`).
3. Order: Room (shell, door, south, north, bits), then Vending, then East; Console; People; Flesh; Sets; Print (interface); Rules (finds); Sound (compare with STAGING.md).
4. Lines still to be joined: `JOINING.md`.
5. Free space on C fell to 21 GB: delete `build/my/*/game/.godot` of finished parts.

## Where each one stood

| Specialist | Last known step |
|---|---|
| Sound | committed (324 families); was comparing its table with STAGING.md |
| People | gesture clips built; its patch for `guard()` in chamber.gd no longer fits, look again |
| Flesh | new hands committed (34abffd); pictures in the game not looked at by the lead |
| Print | sheets committed; working on larger type for the handbook pages and on the interface |
| Rules | finished parts A to C; had just begun `finds.gd` |
| Vending | model built, not yet run in the game; writing VENDING.md |
| Room | door compiles; shell, papers, walls were in the bake queue |
| Console | desk.gd written; was about to take pictures |
| Sets | was about to rewrite chamber.gd |

## Measured: High level, 1280 x 720, Radeon Pro 5500M: about 10.5 ms a picture

Soft shadow edges 2.2, MSAA 2.1, fine bounced light 1.7 (off), bounced light 1.5, monitor's shadow 1.5, fog 1.0, surface detail 0.9 ms. Everything else under 0.5. Full table: `build/cost2.txt`.
