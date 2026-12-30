# Where things come from

Everything in the game is made in this repository unless it is listed here. Raw downloads stay out of git (`art/source/`, ignored); only finished, changed work goes into the game.

## Surfaces

All from [ambientCG](https://ambientcg.com), by ambientCG (Lennart Demes), licence [CC0 1.0](https://docs.ambientcg.com/license/). No credit is required; it is given anyway. Fetched by `art/fetch_scans.py` without an account.

| Scan | Page | Used for |
|---|---|---|
| Plastic017B, PaintedPlaster017, Concrete034, Plastic018A, Plastic018B, Metal009, Metal038, Rust004, Wood058, Cardboard002, Paper001, Cork003, Fabric030, Carpet016, Leather026, Ground048 (1K) | `https://ambientcg.com/view?id=NAME` | the sixteen close-up surfaces in `detail_a.webp` and `detail_b.webp` (`art/scans.py`), reduced to relief, roughness and slight colour variation |
| PaintedMetal004, PaintedMetal013, PaintedPlaster015, Concrete036, Rust007 (2K) | same | mixed into the baked sheets by `art/kit.py`: plaster, concrete, chips and rust |

The torch pattern (`beam.png`), the monitor picture, the ink shader and all other textures are computed by scripts in `art/` and `game/shaders/`.

## Engine

Godot Engine 4.7.2, MIT. Its own third-party parts are listed inside the game under its licence text.

## Written by the other specialists

Sound, fonts, characters: each adds its own section here when it lands. Nothing may ship before its line exists.

## People

Raw files lie in `art/source/mh_system/` and `art/source/cmu/` (not in git). Steps from there to the game: `CHARACTER_PRODUCTION.md`, `ANIMATION_LIBRARY.md`.

| What | By | Page | Licence | Used for |
|---|---|---|---|---|
| MakeHuman base mesh, body and face targets, skin weights (part of the MPFB2 extension for Blender) | MakeHuman team: Data Collection AB, Joel Palmius, Jonas Hauquier | http://www.makehumancommunity.org and https://static.makehumancommunity.org/mpfb.html | CC0 for the data (the add-on's code is GPL and is not shipped) | body and heads of everybody, face shapes, weights of the shared skeleton |
| MakeHuman system assets: skins `middleage_*`, `old_*`; `eyes/materials`; `eyelashes02`; `eyebrow001`, `007`, `008`, `009`, `011`; `male_casualsuit01`, `male_casualsuit02`, `male_elegantsuit01`; `shoes04` | the same; every file says "This asset was explicitly released as CC0 in september 2020" | https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html | CC0 | mixed and repainted skins, irises, lashes, brows; the folded cloth of shirts, jackets, trousers and jumper; shoes. Collars, ties, straps, pockets, badges, belts, keys, caps, tabards and all hair are made here |
| CMU Graphics Lab Motion Capture Database, clips 16_15, 16_33, 16_35, 69_34, 69_42, 69_48, 82_08, 136_09, 136_11, in the BVH conversion by Bruce Hahne | Carnegie Mellon University; B. Hahne | http://mocap.cs.cmu.edu ; copy used: https://github.com/una-dinosauria/cmu-mocap | "This data is free for use in research and commercial projects worldwide"; the conversion adds no restrictions | walking, backwards, sideways, hurrying, crouched walking, starting and stopping |

Asked for by CMU, in the credits: *The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.*

Nobody in the game is a real person.
