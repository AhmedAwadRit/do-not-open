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
