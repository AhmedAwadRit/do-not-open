# Handover

What somebody needs who takes this project over tomorrow.

## The three parts

- `game/core/` holds the rules: what can be used, what it does, all texts, all 156 endings. It knows nothing about pictures and runs without a window. `world.gd` is the room's logic, `endings.gd` the list, `panels.gd` the covers on the desk, `quiet.gd` and `pace.gd` what happens by itself.
- `game/view/` shows it: `room.gd` (the room from the models, lights, camera picture), `desk.gd`, `vending.gd`, `torch.gd`, `ink.gd` (violet writing), `player.gd` and `hands.gd` (you), `person.gd` (everybody else), `chamber.gd` and `sets/` (places behind the door), `stage.gd` and `scenes/` (how endings play), `ui.gd`, `forms.gd`, `paper.gd` (subtitles and everything on paper), `audio.gd`.
- `art/` builds every model and picture in Blender from Python. Nothing is modelled by hand in a scene file, so there is nothing that two people could overwrite.

`main.gd` ties them together: menu, input, settings, the loop.

## Everyday commands

| | |
|---|---|
| start the game | `bash tools/gd.sh` |
| do all scripts compile | `bash tools/gd.sh --headless --script res://tests/compile.gd` |
| rules, all endings, all clues | `GD_TIME=900 bash tools/gd.sh --headless --script res://tests/run.gd` |
| a save from 2.0.1 still opens | `bash tools/gd.sh --headless --script res://tests/oldsave.gd` |
| play endings and look at them | `bash tools/review.sh NAME id id ...` or `all` |
| an ending as a strip, three pictures a second | `bash tools/strips.sh NAME id id ...` |
| does anybody stand in the furniture | `GD_TIME=3000 bash tools/gd.sh --headless --fixed-fps 30 --disable-vsync --script res://tests/bodies.gd -- --fresh` (add `only=id,id`) |
| how people move, reach, point, close a hand | `bash tools/gd.sh --windowed --resolution 420x520 res://tests/people.tscn -- ABSOLUTE_FOLDER acts=guard reach=guard point=guard curl=guard` |
| pictures from the room | `bash tools/shot.sh FOLDER start wait=2 place=x,z,yaw,pitch shot=NAME` |
| start right before an ending | `bash tools/gd.sh res://tests/jump.tscn -- to=ID` |
| hold every item once | `bash tools/gd.sh res://tests/hands.tscn -- --fresh out=FOLDER` |
| what a picture costs | `bash tools/gd.sh res://tests/cost.tscn -- --fresh q=2` |
| what each line of the settings costs | `bash tools/gd.sh res://tests/options.tscn -- --fresh q=1` |
| the four levels from five places | `bash tools/alone.sh bash tools/gd.sh res://tests/levels.tscn -- --fresh out=ABSOLUTE.csv size=1920x1080` (add `paced` for the pace keeper at work) |
| what fills the memory of the card | `bash tools/gd.sh res://tests/memory.tscn -- --fresh` |
| a short film with sound | `bash tools/gd.sh --windowed --resolution 1280x720 --fixed-fps 30 --write-movie ABSOLUTE.ogv res://tests/film.tscn -- --fresh what=tour` (or `what=ID`) |
| sheets and list of all endings after a full run | `python tools/ending_sheets.py build/review/NAME`, `python tools/coverage.py build/review/NAME` |
| before and after | `bash tools/gallery.sh`, `python tools/gallery.py` |
| build one model | `bash art/run.sh art/build_all.py -- north` then `bash tools/gd.sh --headless --import` |
| bake the bounced light | `bash tools/gd.sh res://tests/voxels.tscn` |
| list of assets | `python tools/inventory.py` |
| commit | `bash tools/commit.sh "message" path...` |

## A release

1. All tests above pass; `review.sh all` has been looked at.
2. `python tools/textures.py fine`, then import (takes long the first time).
3. `config/version` in `game/project.godot`, the versions of both presets in `game/export_presets.cfg` (Windows and macOS), `docs/RELEASE.md`, size on `site/index.html`.
4. Export **with** a picture, otherwise the shaders are not compiled into the build and first doors stop the game: `GD_TIME=900 bash tools/gd.sh --windowed --resolution 640x360 --export-release Windows "$PWD/build/DoNotOpen.exe"`. The editor then writes its own version of `game/project.godot`: put the old one back (`git show HEAD:game/project.godot > game/project.godot`). Start the build on a real Windows PC, not only headless.
5. Push `main`, then a tag such as `v3.0.0`: GitHub builds it again for Windows and for the Mac, starts both and puts them on the Releases page. The page lives in the branch `gh-pages` (`site/` copied there).

**The Mac version** cannot be made or tried on Windows. Push to a branch called `try`: GitHub builds everything, `tools/mac/pack.sh` packs it, `tools/mac/try.sh` starts and plays it (`tools/mac/play.gd`) on three kinds of Mac, and pictures and logs come back as the branches `try-out-*`. Nothing is published from there. Delete the branches afterwards. GitHub's Intel Macs have no card that draws, so the Intel program is also played on an Apple processor through the translator.

## Where to look first

`STANDARDS.md` (how code, art and commits are done), `EXISTING_MECHANICS.md` (what must never break), `STAGING.md` (what each ending should show), `GRAPHICS_PIPELINE.md`, `KNOWN_ISSUES.md` (what is not right yet).

## How people move

Recorded movements (`act`, `pose`, `loop`) are the base. On top of them `person.gd` bends the skeleton in every picture, in this order: stoop, body, head, legs, arms, fingers.

- `hand_to("r", point, fingers, back)` sends a hand somewhere in the world; `Vector3.INF` lets it go again. The body follows by itself: do not add a lean of your own.
- `curl("r", 0..1)` closes a hand, `hold(thing, "r")` puts something in it, `look_at_point` turns head and eyes, `express` changes the face.
- For a hand without a person (`Arm`) that does several things one after the other, use `_perform` in `scenes/slot.gd`: a list of times, places and finger shapes, with stops where a real hand would stop.
- Your own hands: `hands.gd`; the grip of each thing is a line in its table, and `tests/hands.tscn` shows them all.

## Traps

- A new file is not in the repository until it is committed: `S_leaves_col.png` was used for a day without being tracked. After adding assets, `git status` must be empty.
- To change the layer of something lamps already shine on, use `Mats.relayer(thing, layer)`; setting `layers` directly makes the engine lose count of its lamps.
- Never more than two games at a time on a PC with 16 GB, and measure only with `tools/alone.sh`.
- Material recipes: see "No stop at a first door" in `GRAPHICS_PIPELINE.md`. A view with another kind of edges than the main picture brings the stops back.
- A picture from a second camera that was never drawn is not black, it is whatever lay in the memory of the card. Draw it once before it can be seen.
- A thing mirrored with a negative scale turns fronts into backs for shaders that draw both sides (`shaders/cloth.gdshader` shows what to do).
- `python tools/textures.py fine` before a release, `fast` afterwards; both only change the `.import` files and what is imported from them.
- Everything a scene changes in the room goes back through `st.undo`; `room.remember()` and `room.again()` bring back the moment before the ending for "see it again".
