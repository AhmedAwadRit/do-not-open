# Material library

Written by `tools/material_doc.py` from `art/kit.py`. Do not edit by hand.

A part is painted with a **role**. The baker turns roles into one sheet per model (colour, roughness, metal, dents, shadow in the corners). The game adds real-size detail on top from sixteen scanned surfaces (`detail_a.webp`, `detail_b.webp`, shader `surface.gdshader`), so a wall still has grain at 20 cm.

| Role | Kind | Main colour | Worn edge | Rough | Metal | Close-up detail (surface, amount, repeats per metre) | Used in |
|---|---|---|---|---|---|---|---|
| `console` | paint | #7f92bd | #aeb6c6 | 0.48 | 0.0 | (PAINT, 0.55, 2.6) | build_all.py, console.py, props.py |
| `console2` | paint | #5b6c97 | #9aa3b6 | 0.50 | 0.0 | (PAINT, 0.6, 2.6) | console.py, props.py |
| `navy` | paint | #2f3a57 | #7d879d | 0.50 | 0.0 | (PAINT, 0.7, 2.2) | console.py, items.py, props.py, room.py, sets.py |
| `dark` | paint | #23272f | #5d646f | 0.50 | 0.2 | (PAINT, 0.55, 3) | console.py, flesh_hands.py, items.py, people.py, props.py, room.py, sets.py |
| `steel` | metal | #7d838d | #b9bfc8 | 0.36 | 0.9 | (BRUSHED, 0.8, 4) | console.py, items.py, people.py, props.py, room.py, sets.py |
| `iron` | metal | #3d4148 | #7f868f | 0.50 | 0.8 | (CAST, 1, 3) | console.py, items.py, props.py, room.py, sets.py |
| `chrome` | metal | #aab0b8 | #dfe3e8 | 0.20 | 1.0 | (BRUSHED, 0.35, 5) | items.py, props.py, sets.py |
| `brass` | metal | #a07c35 | #dcb865 | 0.34 | 0.9 | (CAST, 0.8, 5) | items.py, people.py, props.py, room.py, sets.py |
| `rust` | metal | #6b4430 | #8a8580 | 0.80 | 0.3 | (RUST, 0.8, 2.5) | props.py, room.py |
| `door` | paint | #2f4a4a | #8d9698 | 0.50 | 0.1 | (PAINT, 0.8, 1.4) | build_all.py, room.py, uvprints.py |
| `door2` | paint | #243a3c | #7c8587 | 0.52 | 0.1 | (PAINT, 0.8, 1.4) | room.py, uvprints.py |
| `rubber` | plain | #16181c | #3a3e45 | 0.85 | 0.0 | (LEATHER, 0.6, 8) | console.py, items.py, people.py, props.py, room.py, sets.py |
| `black` | plain | #121317 | #3d4149 | 0.35 | 0.0 | (PLASTIC, 0.8, 5) | console.py, items.py, people.py, props.py, room.py, sets.py |
| `cream` | plain | #b3ab90 | #d6cfb8 | 0.55 | 0.0 | (PLASTIC, 0.9, 4) | items.py, props.py, sets.py |
| `grey` | plain | #7b818b | #a4abb5 | 0.55 | 0.0 | (PLASTIC, 0.9, 4) | people_head.py, props.py, room.py |
| `white` | plain | #c7cad0 | #e9ebee | 0.45 | 0.0 | (SCUFFED, 0.35, 4) | console.py, items.py, people.py, props.py, room.py, sets.py |
| `red` | paint | #a8231d | #d8725f | 0.40 | 0.0 | (PAINT, 0.6, 3) | flesh_hands.py, items.py, people.py, people_head.py, props.py, room.py, sets.py |
| `redgloss` | plain | #b5201a | #e06a55 | 0.18 | 0.0 | (PLASTIC, 0.5, 6) | console.py, items.py, props.py, room.py, sets.py |
| `green` | plain | #23764a | #5aa67c | 0.40 | 0.0 | (PLASTIC, 0.6, 6) | console.py, items.py, props.py, sets.py |
| `blue` | plain | #2550b0 | #6a8bd8 | 0.38 | 0.0 | (PLASTIC, 0.6, 6) | console.py, flesh_hands.py, items.py, people.py, people_head.py, props.py, sets.py |
| `yellow` | plain | #c6a51e | #e6d06a | 0.40 | 0.0 | (PLASTIC, 0.6, 6) | console.py, items.py, props.py, sets.py |
| `orange` | cloth | #a4522a | #cf8b62 | 0.70 | 0.0 | (WEAVE, 0.3, 10) | items.py, props.py, sets.py |
| `wood` | wood | #5b4230 | #8b6d50 | 0.65 | 0.0 | (GRAIN, 0.75, 2) | items.py, props.py, room.py, sets.py |
| `woodlt` | wood | #8a6b48 | #b3926a | 0.70 | 0.0 | (GRAIN, 0.65, 2) | props.py, room.py, sets.py |
| `plaster` | plaster | #4a5168 | #6f778e | 0.90 | 0.0 | (WALL, 0.9, 1.3) | room.py, tiles.py |
| `concrete` | concrete | #454a55 | #6a707c | 0.92 | 0.0 | (CONCRETE, 1, 0.8) | props.py, room.py, sets.py, tiles.py |
| `lino` | lino | #39434a | #5a666d | 0.55 | 0.0 | (SCUFFED, 0.7, 1.1) | room.py |
| `card` | plain | #8c6f4c | #a98d69 | 0.90 | 0.0 | (CARD, 0.9, 5) | items.py, props.py, sets.py |
| `paper` | plain | #aeb4c2 | #c5cad6 | 0.90 | 0.0 | (PAPER, 1, 6) | items.py, props.py, room.py, sets.py, uvprints.py |
| `cork` | concrete | #7b5a3a | #99774f | 0.95 | 0.0 | (CORK, 0.75, 4) | props.py |
| `cloth` | cloth | #39455c | #54627c | 0.95 | 0.0 | (WEAVE, 0.3, 10) | items.py, props.py, room.py, sets.py |
| `rug` | cloth | #5a2a2c | #7d4a48 | 0.98 | 0.0 | (PILE, 1, 4) | room.py, sets.py |
| `coir` | cloth | #5f4a30 | #7d6547 | 1.00 | 0.0 | (EARTH, 0.7, 6) | room.py |
| `skin` | plain | #a07c66 | #b9957d | 0.60 | 0.0 | (LEATHER, 0.22, 10) | console.py, flesh.py, flesh_kit.py, items.py, people.py, people_head.py |
| `uniform` | cloth | #2c3646 | #465268 | 0.90 | 0.0 | (WEAVE, 0.3, 10) | people.py, props.py |
| `pink` | plaster | #d98c9c | #e7a9b5 | 0.80 | 0.0 | (WALL, 0.8, 1.3) | props.py, sets.py |
| `leaf` | plain | #2e5a35 | #54855a | 0.60 | 0.0 | none | items.py, props.py, sets.py |
| `soil` | concrete | #2b211a | #3f3228 | 1.00 | 0.0 | (EARTH, 0.9, 4) | props.py, room.py |
| `terra` | concrete | #8b4a31 | #ad6b50 | 0.80 | 0.0 | (CONCRETE, 0.8, 4) | room.py |
| `gold` | metal | #c8952c | #f3cf6e | 0.22 | 1.0 | (CAST, 0.5, 5) | console.py, items.py, people.py, props.py, room.py |
| `bone` | concrete | #b5a88c | #d3c9b2 | 0.70 | 0.0 | (CONCRETE, 0.8, 4) | props.py, sets.py |
| `fur` | cloth | #6a5138 | #8a7050 | 0.95 | 0.0 | (EARTH, 0.3, 10) | items.py |
| `hair` | wood | #2a1e17 | #4a382c | 0.70 | 0.0 | none | people.py, people_head.py |
| `hairgrey` | wood | #8d8f92 | #b5b7ba | 0.70 | 0.0 | none | people.py |
| `lip` | plain | #8a5148 | #a56a5f | 0.50 | 0.0 | none | people.py |
| `shirt` | cloth | #6f84a8 | #93a5c2 | 0.90 | 0.0 | (WEAVE, 0.25, 12) | people.py, sets.py |
| `trouser` | cloth | #262d3a | #3f4858 | 0.90 | 0.0 | (WEAVE, 0.3, 10) | people.py |
| `suit` | cloth | #2a2422 | #4a403c | 0.90 | 0.0 | (WEAVE, 0.3, 12) | people.py |
| `pale` | plaster | #9a978f | #b9b6ae | 0.55 | 0.0 | (LEATHER, 0.3, 9) | people.py |
| `rot` | cloth | #17161a | #2d2b30 | 0.95 | 0.0 | (WEAVE, 0.4, 8) | people.py |
| `glove` | cloth | #3a3f3a | #5c625b | 0.85 | 0.0 | (LEATHER, 0.8, 8) | people.py |
| `flesh` | plaster | #7a2f33 | #a5545a | 0.25 | 0.0 | (LEATHER, 0.3, 8) | flesh.py, flesh_base.py, flesh_eye.py, flesh_hands.py, flesh_kit.py, sets.py |
| `yellow2` | paint | #b5861c | #8a8f98 | 0.50 | 0.0 | (PAINT, 0.8, 2) | sets.py |
| `orangefish` | plain | #d0671c | #f0a04a | 0.30 | 0.0 | none | items.py |

## Outside the roles

- `print`, `pr_*`: printed sheets from `art/prints.py`.
- `S_*`: sheets drawn for one thing only, such as the packaging.
- `glass`, `water`, `m_*`, `g_*`: made in `game/view/mats.gd` (lamps, screens, lenses, things that change while you play).
- Ink for the violet lamp: `game/shaders/uv.gdshader`. It answers to one lamp only.
- The monitor tube: `game/shaders/screen.gdshader`.
- Skin, eyes and gums: see the character and flesh documents.

## Rules

- Paint chips where edges get knocked: colour, then primer, then metal, with rust at the heart. Never an even bright line round every edge.
- Dust lies on top faces only. Dirt runs down from screws and seams.
- Nothing in the room is pure black or pure white: 0.02 to 0.80.
- Roughness decides whether a thing looks real under the torch. Change it before the colour.
