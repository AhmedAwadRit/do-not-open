# Modelling

Written for everything that goes into the room or behind the door. Colours and mood: `ART_DIRECTION.md`. Tools and ownership: `STANDARDS.md`.

1. **Real sizes in metres.** Look up a drawing or measure a photograph. A telephone, a door handle and a key have sizes everyone knows.
2. **Thickness.** Every sheet, door, board and cover has two sides and an edge. If the player can open it, the inside is modelled.
3. **Edges.** No sharp machine edge in view. Folded steel 1.5 to 3 mm, castings 3 to 8 mm, wood 1 to 2 mm, with two or three segments on anything that is held or leaned into.
4. **Construction.** Show how it is held together: seams, hinges on the side where it turns, screws that could be reached with a screwdriver, a cable that ends in something.
5. **Names, pivots and axes are a contract.** Rules, hands and hotspots find parts by name. The pivot lies where the part really turns.
6. **Triangles where the outline needs them.** Round things in the hand: 32 sides or more. Round things on the ceiling: 12.
7. **Wear has a cause.** Paint goes where hands, keys, boots and trolleys touch. The rest is only old.
8. **Text is printed, not modelled**, comes from the print sheets, is whole, and is readable from where the player stands. `python art/check_prints.py` after every export.
9. **Faces nobody can see are removed** by the baker (`culled`), so model honestly and let it.
10. **Proof is a picture you have looked at**, from the player's place, with the torch on and off, and one at 30 cm.

| Asset | Triangles at most | Sheet |
|---|---|---|
| Door | 90 000 | 2048 |
| Console | 90 000 | 2048, desk top 4096 |
| One wall with its furniture | 60 000 | 2048 |
| Shell (walls, floor, ceiling, pipes) | 40 000 | 4096 |
| Vending machine | 60 000 | 2048 and the packaging sheet 4096 |
| Held thing | 12 000 | shared 2048 |
| Person | 45 000 with clothes | 2048 skin, 2048 clothes |
| A place behind the door | 250 000 in all | shared |
