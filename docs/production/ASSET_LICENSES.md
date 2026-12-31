# Where things come from

Everything in the game is made in this repository unless it is listed here. Raw downloads stay out of git (`art/source/`, ignored); only finished, changed work goes into the game.

## Surfaces

All from [ambientCG](https://ambientcg.com), by ambientCG (Lennart Demes), licence [CC0 1.0](https://docs.ambientcg.com/license/). No credit is required; it is given anyway. Fetched by `art/fetch_scans.py` without an account.

| Scan | Page | Used for |
|---|---|---|
| Plastic017B, PaintedPlaster017, Concrete034, Plastic018A, Plastic018B, Metal009, Metal038, Rust004, Wood058, Cardboard002, Paper001, Cork003, Fabric030, Carpet016, Leather026, Ground048 (1K) | `https://ambientcg.com/view?id=NAME` | the sixteen close-up surfaces in `detail_a.webp` and `detail_b.webp` (`art/scans.py`), reduced to relief, roughness and slight colour variation |
| PaintedMetal004, PaintedMetal013, PaintedPlaster015, Concrete036, Rust007 (2K) | same | mixed into the baked sheets by `art/kit.py`: plaster, concrete, chips and rust |
| Tiles133C, Tiles131, Tiles040, Tiles074, Terrazzo013, Bricks097, Bricks066, Bricks076A, PaintedBricks004, Wallpaper001C, WoodFloor041, WoodFloor043, WoodFloor070, CorrugatedSteel005, DiamondPlate008C, MetalPlates006, AcousticFoam001, Styrofoam004, Rock030, Bark014, Ground037, Grass004 (1K) | same | walls, floors, ceilings and ground of the places behind the door: `w_NAME_a.webp`, `w_NAME_b.webp`, made by `art/sets_tiles.py` |

The torch pattern (`beam.png`), the monitor picture, the ink shader and all other textures are computed by scripts in `art/` and `game/shaders/`.

## Engine

Godot Engine 4.7.2, MIT. Its own third-party parts are listed inside the game under its licence text.

## Written by the other specialists

Fonts, characters: each adds its own section here when it lands. Nothing may ship before its line exists.

## Sound

Raw recordings lie in `art/source/audio/` (not in git) and are fetched by `art/audio/fetch*.py`. Which recording is in which sound, one by one: `AUDIO_ASSET_REGISTER.md`. Everything else in `game/assets/sfx/` was calculated by the scripts in `art/audio/` and belongs to the game. `register.py` stops if a sound uses a recording that is not listed; 1426 files, none without a line. Each page was read before anything on it was used.

| What | By | Page | Licence | Used for |
|---|---|---|---|---|
| The Designer's Choice, complete library (189 of its recordings) | Nicholas A. Judy | https://archive.org/details/designers-choice-complete | CC0 1.0 | most of what is touched, opened, dropped or worn |
| 100 CC0 metal and wood SFX; 100 CC0 SFX #2; 75 CC0 breaking, falling, hit SFX; 80 CC0 creature SFX; 40 CC0 water, splash, slime SFX; 30 CC0 SFX loops (75 of their files) | rubberduck | https://opengameart.org/content/100-cc0-metal-and-wood-sfx, https://opengameart.org/content/100-cc0-sfx-2, https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx, https://opengameart.org/content/80-cc0-creature-sfx, https://opengameart.org/content/40-cc0-water-splash-slime-sfx, https://opengameart.org/content/30-cc0-sfx-loops | CC0 1.0 | impacts, wood, wet things, pumps |
| 43 single recordings on Wikimedia Commons | many people, each named in the register | https://commons.wikimedia.org, each file's page is in the register | public domain, checked for each file | machines, telephone, radio, knocks, bells, rooms |
| Ten readings of books | LibriVox volunteers, each named in the register | https://archive.org, each page is in the register | public domain (Public Domain Mark 1.0) | the wordless voices |
| Barcarolle (Offenbach), 1914 | Victor Military Band; Library of Congress National Jukebox | https://archive.org/details/loc-jukebox-135104-barcarolle | public domain (Public Domain Mark 1.0) | the music on 89.1 |
| Over the Waves (Rosas), 1912 | Sousa's Band; Library of Congress National Jukebox | https://archive.org/details/loc-jukebox-118300-over-the-waves | public domain (Public Domain Mark 1.0) | the music while you hold |
| Goldberg Variations, Aria (Bach) | Kimiko Ishizaka, Open Goldberg Variations | https://archive.org/details/J.S.-Bach-Open-Goldberg-Variations-BWV-988-Piano | CC0 1.0 | the last ending |

Not used: BBC Sound Effects (licence), Freesound (needs an account), Kenney and BigSoundBank (their sites ask automatic programs to stay away), Work With Sounds (CC BY).

## People

Raw files lie in `art/source/mh_system/` and `art/source/cmu/` (not in git). Steps from there to the game: `CHARACTER_PRODUCTION.md`, `ANIMATION_LIBRARY.md`.

| What | By | Page | Licence | Used for |
|---|---|---|---|---|
| MakeHuman base mesh, body and face targets, skin weights (part of the MPFB2 extension for Blender) | MakeHuman team: Data Collection AB, Joel Palmius, Jonas Hauquier | http://www.makehumancommunity.org and https://static.makehumancommunity.org/mpfb.html | CC0 for the data (the add-on's code is GPL and is not shipped) | body and heads of everybody, face shapes, weights of the shared skeleton |
| MakeHuman system assets: skins `middleage_*`, `old_*`; `eyes/materials`; `eyelashes02`; `eyebrow001`, `007`, `008`, `009`, `011`; `male_casualsuit01`, `male_casualsuit02`, `male_elegantsuit01`; `shoes04` | the same; every file says "This asset was explicitly released as CC0 in september 2020" | https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html | CC0 | mixed and repainted skins, irises, lashes, brows; the folded cloth of shirts, jackets, trousers and jumper; shoes. Collars, ties, straps, pockets, badges, belts, keys, caps, tabards and all hair are made here |
| CMU Graphics Lab Motion Capture Database, clips 16_15, 16_33, 16_35, 69_34, 69_42, 69_48, 82_08, 136_09, 136_11, in the BVH conversion by Bruce Hahne | Carnegie Mellon University; B. Hahne | http://mocap.cs.cmu.edu ; copy used: https://github.com/una-dinosauria/cmu-mocap | "This data is free for use in research and commercial projects worldwide"; the conversion adds no restrictions | walking, backwards, sideways, hurrying, crouched walking, starting and stopping |

Asked for by CMU, in the credits: *The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.*

Nobody in the game is a real person.

## Letters

Every printed or written thing is set in one of these. The files used by the sheets lie in `art/fonts/`, the files used while reading in `game/assets/fonts/` (renamed after what they stand for). Licence texts: `art/fonts/licences/`, and all of those in the game together in `game/assets/fonts/OFL.txt`.

OFL is the [SIL Open Font License 1.1](https://openfontlicense.org). "Google" is the repository [google/fonts](https://github.com/google/fonts), folder `ofl/NAME` or `apache/NAME`.

| Face | By | From | Licence | Stands for |
|---|---|---|---|---|
| IBM Plex Sans | IBM Corp. | Google, `ibmplexsans` | OFL | everything on the glass: captions, prompts, plain type (`plex.ttf`) |
| TT2020 Style E, Base | Fredrick R. Brennan | https://github.com/ctrlcctrlv/TT2020 | OFL | the office typewriter, with its faults (`typed.ttf`) |
| Special Elite | Astigmatic | Google, `specialelite` | Apache 2.0 | an older typewriter |
| Courier Prime | Quote-Unquote Apps | Google, `courierprime` | OFL | pica typewriter, files (`pica.ttf`) |
| Cutive Mono | Vernon Adams | Google, `cutivemono` | OFL | telex |
| Share Tech Mono | Carrois Type Design | Google, `sharetechmono` | OFL | line printer, time clock (`line.ttf`) |
| IBM Plex Mono | IBM Corp. | Google, `ibmplexmono` | OFL | computer forms |
| Routed Gothic (3 widths) | Darren Embry | https://github.com/dse/routed-gothic | OFL | routed plates, drawings (`gorton.ttf`) |
| TeX Gyre Heros, Heros Cn, Adventor, Schola, Termes, Bonum | B. Jackowski, J. M. Nowacki, P. Strzelczyk | https://ctan.org/pkg/tex-gyre | [GUST Font License](https://www.gust.org.pl/projects/e-foundry/licenses) | the printer's Helvetica, Avant Garde, Century Schoolbook, Times and Bookman (`helv*`, `gothic*`, `schola*`, `times*`) |
| Archivo | Omnibus-Type | Google, `archivo` | OFL | enamel signs |
| Libre Franklin | Impallari Type | Google, `librefranklin` | OFL | packets, tickets |
| League Gothic | The League of Moveable Type | Google, `leaguegothic` | OFL | posters |
| Bowlby One | Vernon Adams | Google, `bowlbyone` | OFL | posters |
| Stardos Stencil, Allerta Stencil | Vernon Adams; Matt McInerney | Google, `stardosstencil`, `allertastencil` | OFL | stencils |
| Caprasimo | The Caprasimo Project Authors | Google, `caprasimo` | OFL | 1970s fat face (`cooper.ttf`) |
| Shrikhand | Jonny Pinhorn | Google, `shrikhand` | OFL | writing paper heading, sweets (`swash.ttf`) |
| Varela Round | Joe Prince | Google, `varelaround` | OFL | moulded plastic |
| Kalam Light | Indian Type Foundry | Google, `kalam` | OFL | neat hand (`h_neat.ttf`) |
| Nothing You Could Do, Cedarville Cursive, La Belle Aurore, Waiting for the Sunrise, Zeyada, Just Me Again Down Here, Dawning of a New Day, Over the Rainbow, Covered By Your Grace | Kimberly Geswein | Google, same names | OFL | nine people's handwriting (`h_*.ttf`, `covered.ttf`) |
| Homemade Apple | Font Diner | Google, `homemadeapple` | Apache 2.0 | a tenth |
| Mrs Saint Delafield, Herr Von Muellerhoff | Sudtipos | Google, same names | OFL | signatures |
| Reenie Beanie, Nanum Pen Script, VT323 | James Grieshaber; NHN/Sandoll; Peter Hull | Google, same names | OFL | thin pen, plain pen, terminal |

Papers, folds, stains, stamps, printing faults and pictures on the sheets are computed by `art/ink.py`, `art/prints.py`, `art/walls.py`, `art/stocks.py` and `art/uvprints.py`. Nothing is copied from a photograph.

Looked at while drawing, not used: from [Wikimedia Commons](https://commons.wikimedia.org), Fuel Ration book 1974 (CC BY-SA 4.0), 1403 printout green-bar (CC BY 2.0), Bound computer printout (CC BY-SA 3.0), Xerox 1200 printouts (CC BY-SA 4.0), Dymo output (public domain), Dymo tape message (CC BY 2.0), Dymo tape (CC BY 2.0), ARPANET IMP log (public domain), Entiat hatchery logbook (public domain), Graphite Reactor log (public domain), Telex 192-2-002 (CC BY-SA 4.0), Siemens T100 (CC BY-SA 3.0), WACs teletype (public domain).
