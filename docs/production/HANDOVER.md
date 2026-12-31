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
| pictures from the room | `bash tools/shot.sh FOLDER start wait=2 place=x,z,yaw,pitch shot=NAME` |
| start right before an ending | `bash tools/gd.sh res://tests/jump.tscn -- to=ID` |
| hold every item once | `bash tools/gd.sh res://tests/hands.tscn -- --fresh out=FOLDER` |
| what a picture costs | `bash tools/gd.sh res://tests/cost.tscn -- --fresh q=2` |
| build one model | `bash art/run.sh art/build_all.py -- north` then `bash tools/gd.sh --headless --import` |
| bake the bounced light | `bash tools/gd.sh res://tests/voxels.tscn` |
| list of assets | `python tools/inventory.py` |
| commit | `bash tools/commit.sh "message" path...` |

## A release

1. All tests above pass; `review.sh all` has been looked at.
2. `python tools/textures.py fine`, then import (takes long the first time).
3. `config/version` in `game/project.godot`, `docs/RELEASE.md`, size on `site/index.html`.
4. Export: `timeout 580 bash tools/gd.sh --headless --export-release Windows "$PWD/build/DoNotOpen.exe"`. Start it on a real Windows PC, not only headless.
5. Push `main`, then a tag such as `v3.0.0`: GitHub builds it again, starts it on Windows and puts it on the Releases page. The page lives in the branch `gh-pages` (`site/` copied there).

## Where to look first

`STANDARDS.md` (how code, art and commits are done), `EXISTING_MECHANICS.md` (what must never break), `STAGING.md` (what each ending should show), `GRAPHICS_PIPELINE.md`, `KNOWN_ISSUES.md` (what is not right yet).
