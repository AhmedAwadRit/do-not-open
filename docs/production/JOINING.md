# Lines that join the parts

What a specialist needs in `room.gd`, `stage.gd`, `main.gd`, `save.gd`. The lead puts them in after the files they need are committed, and strikes them out here.

## Vending machine: all in (5bf798a)

Still open: the old machine stands inside the new one until the new `east.glb` is committed.

## Door (needs the new door.glb)

`door_pin`, `bolt_1` to `bolt_3`, `crank`: movement is in room.gd (`unbolt`, `bolts`), silent while the parts are missing: done.

## Desk (desk.gd, console.glb)

`var desk := Desk.new()`, `desk.build(self)` after `_spots()`, `desk.update(dt)` at the end of sync(), the gold button's new place: the console specialist commits these.

## Hands

main.gd `use()`: `you.touch(h)`: the flesh specialist commits it with the hands.
