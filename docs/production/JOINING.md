# Lines that join the parts

What a specialist needs in `room.gd`, `stage.gd`, `main.gd`, `save.gd`. The lead puts them in after the files they need are committed, and strikes them out here.

## Vending machine (needs vending.gd, fur.gd, vending.glb)

room.gd
1. next to `var light_vend`: `var vending := Vending.new()`
2. build(), after `g = rules`, before the PARTS loop: `Vending.paint(); Fur.paint()` (their materials must be in Mats.cache first)
3. build(), after `_mirror()`: `vending.build(self); Fur.grow(n.cat)`
4. _labels(): delete the `labels.vend = ...` line (the display is a shader)
5. reset(): `k.slot_id = null` becomes `vending.reset()`
6. sync(), light line: delete the `m_vendlogo` part, write `vending.power = dim * fl`
7. sync(): the `labels.vend.text` line and the `_turn("vendtray", ...); _vend_slot(...)` line become `vending.update(dt)`; delete `_vend_slot`
8. item(), map: add `card_signed = "card"`

2, 4, 5, 6 and 7 go together. stage.gd, fx_vendslide: `"A_east"` becomes `"A_vending"`. main.gd, "vendrock": delete `room.k.rock = 1.0`.
`vending` stands before `east` in PARTS, because `_index()` keeps the first node of a name: done.

## Door (needs the new door.glb)

`door_pin`, `bolt_1` to `bolt_3`, `crank`: movement is in room.gd (`unbolt`, `bolts`), silent while the parts are missing: done.

## Desk (desk.gd, console.glb)

`var desk := Desk.new()`, `desk.build(self)` after `_spots()`, `desk.update(dt)` at the end of sync(), the gold button's new place: the console specialist commits these.

## Hands

main.gd `use()`: `you.touch(h)`: the flesh specialist commits it with the hands.
