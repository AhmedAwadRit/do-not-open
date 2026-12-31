# Graphics pipeline

Godot 4.7.2, Forward+ (Vulkan). A PC without Vulkan falls back to the compatibility renderer: no fog in the air, no bounced light, no lens pattern in the torch, but every clue stays readable.

## From script to screen

1. `art/*.py` build each object in Blender (no scene file is edited by hand), bake colour, relief and shade/roughness/metal onto one sheet per wall or object and write a `.glb` into `game/assets/models`. Start with `bash art/run.sh SCRIPT`. `art/check_prints.py` checks the printed sheets after each export.
2. Godot imports. `python tools/textures.py fast` compresses pictures quickly for daily work, `fine` compresses them well and takes long: run it before every release.
3. `Mats` (`game/view/mats.gd`) puts the game's own materials on the models by name. Fine surface structure comes from a second, repeating detail layer, so that a wall still has grain at ten centimetres.
4. `res://tests/voxels.tscn` bakes the bounced light of the room (`game/assets/light/room_voxels.res`). Run it again when walls, floor or large furniture change.
5. `main.gd _quality()` sets the level, `room.gd quality()` and `torch.gd set_quality()` set what belongs to them.

## One picture

room and places (Forward+) -> dark corners (SSAO) -> bounced light (voxels) -> fog in the air -> glow and exposure -> edges (MSAA before, SMAA after) -> scaling (FSR when drawn smaller than the screen) -> lens: grain, colour edges, sharpness, brightness -> paper and subtitles, always at full size.

Beside it, not every picture: the security camera's own view of the room (every 0.04 to 0.10 s, never switched off, it is needed for puzzles) and the mirror (only when somebody can see it).

## Levels

| | Low | Medium | High | Ultra | own option |
|---|---|---|---|---|---|
| drawn at, at most (lines) | 720 | 1080 | 1440 | 2160 | Drawn at |
| edges | FXAA | SMAA, 2x | SMAA, 2x | SMAA, 4x | Edges |
| shadows, picture size | 1024 | 2048 | 4096 | 8192 | Shadows |
| shadow edges | hard | soft, few samples | soft, medium | soft, many | Shadows |
| torch shadow | hard | soft 14 mm | soft 18 mm | soft 22 mm | Torch |
| shadow of monitor and lift light | no | yes | yes | yes | Shadows |
| dark corners | off | low | medium | high, full size | Corners |
| bounced light | flat | flat | voxels, half size | voxels, full size | Bounced light |
| fog in the air | off | 48 x 48 | 64 x 64 | 96 x 64 | Air |
| dust and sparks | off | 40 % | 80 % | 100 % | Dust |
| mirror, pictures per metre | 460 | 700 | 1000 + 2x | 1400 + 2x | Reflections |
| reflections in the floor | no | no | no | yes | Reflections |
| surfaces | blurrier, no detail layer, 2x | 4x | full, 8x | sharper, 16x | Surfaces |
| security camera, pictures a second | 10 | 15 | 25 | 25 | |

Every option can overrule its level. Choosing a level sets them all back.

## What no level may take away

Ink under the violet lamp, the mirror, the picture of the security camera, the shadow under the door, the lamps on the desk, every readable paper. These are drawn at every level; levels only change how finely.

## Choosing by itself

On the first start the menu measures its own pictures for a second and a half: above 21.5 ms it goes down one level, above 45 ms two. If Low is still slower than 26 ms the picture is drawn at 540 lines. After that nothing changes by itself; the player's choice is kept.
