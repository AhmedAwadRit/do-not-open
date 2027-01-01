# Graphics pipeline

Godot 4.7.2, Forward+ (Vulkan). A PC without Vulkan falls back to the compatibility renderer: no fog in the air, no bounced light, no lens pattern in the torch, but every clue stays readable.

## From script to screen

1. `art/*.py` build each object in Blender (no scene file is edited by hand), bake colour, relief and shade/roughness/metal onto one sheet per wall or object and write a `.glb` into `game/assets/models`. Start with `bash art/run.sh SCRIPT`. `art/check_prints.py` checks the printed sheets after each export.
2. Godot imports. `python tools/textures.py fast` compresses pictures quickly for daily work, `fine` compresses them well and takes long: run it before every release. Only the pictures you look at from close by get the fine kind (`bptc`); walls of the places, prints seen from afar and flat colours stay in the light kind (`s3tc`), and the ten largest sheets of relief and roughness are halved. That took the finished game from 1.45 GB to 1.2 GB without a difference anybody has found in the pictures.
3. `Mats` (`game/view/mats.gd`) puts the game's own materials on the models by name. Fine surface structure comes from a second, repeating detail layer, so that a wall still has grain at ten centimetres.
4. `res://tests/voxels.tscn` bakes the bounced light of the room (`game/assets/light/room_voxels.res`). Run it again when walls, floor or large furniture change.
5. `main.gd _quality()` sets the level, `room.gd quality()` and `torch.gd set_quality()` set what belongs to them.

## One picture

room and places (Forward+) -> dark corners (SSAO) -> bounced light (voxels) -> fog in the air -> glow and exposure -> edges (MSAA before, SMAA after) -> scaling (FSR when drawn smaller than the screen) -> lens: grain, colour edges, sharpness, brightness -> paper and subtitles, always at full size.

Beside it, not every picture: the security camera's own view of the room and the mirror. The camera is never switched off, because puzzles need it, but while nobody can see the monitor it draws only twice a second; the moment the monitor comes into view it is up to date. The mirror draws only when somebody can see it: every picture from close by, one picture after some steps from across the room. Both were measured: the camera's picture costs 3 ms of the card on its own and shapes and shadows of the whole room, so at Low and Medium it uses coarser shapes, a smaller shadow sheet and no edge smoothing.

## Levels

| | Low | Medium | High | Ultra | own option |
|---|---|---|---|---|---|
| drawn at, at most (lines) | 720 | 1080 | 1440 | 2160 | Drawn at |
| edges | FXAA | SMAA | SMAA, 2x | SMAA, 2x (4x only by hand) | Edges |
| shadows, picture size | 1024 | 2048 | 4096 | 4096 | Shadows |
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
| surfaces in memory, widest side (prints twice that) | 1024 | 2048 | full | full | Surfaces |
| security camera, pictures a second | 10 | 12 | 20 | 25 | |

Every option can overrule its level. Choosing a level sets them all back.

## What no level may take away

Ink under the violet lamp, the mirror, the picture of the security camera, the shadow under the door, the lamps on the desk, every readable paper. These are drawn at every level; levels only change how finely.

## Choosing by itself

On the first start the menu measures its own pictures for a second and a half: above 21.5 ms it goes down one level, above 45 ms two. If Low is still slower than 26 ms the picture is drawn at 540 lines. If you start a shift before it has finished, it goes on the next time you are in the menu. After that the level never changes by itself; the player's choice is kept, and choosing a level by hand also takes the 540 lines back.

## No stop at a first door

Before the card can draw something it needs a prepared recipe for exactly this material, this kind of mesh and this kind of edges. Godot prepares them in the background while things are loaded, but only for the one kind of edges named in the project setting `rendering/anti_aliasing/quality/msaa_3d`, and it looks at that setting again in every picture. The project said fourfold, no level used fourfold, so nothing prepared was ever used: the first ending behind a door stopped the picture for up to nine seconds while the card did it all again.

- `main.gd _quality()` now writes the kind of edges in use into that setting, and every other view of the game (monitor, mirror, scenes) keeps to it (`Chamber.msaa`).
- `Chamber.rehearse_quietly()` puts one small piece of every material the endings use far below the room, one every tenth of a second, while you are in the menu. They are never drawn; the engine sees them and prepares the recipes. The pieces are in `view/sets/rehearse.scn`. Make them again after adding a material to an ending: `GD_TIME=900 bash tools/gd.sh --headless --fixed-fps 30 --disable-vsync --script res://view/sets/rehearse.gd -- --fresh` plays all 156 endings without a picture and collects what they put up.
- The build compiles all shaders, but only when the export itself runs with a picture. `--headless` leaves them out without a word.
- It compiles only for materials it finds in a saved scene, and this room is put together by scripts. So `view/sets/standing.scn` holds one of every kind of material the room, the models and the shader files have, at all four levels. The game never loads it. Make it again after adding a material: `bash tools/gd.sh --headless --script res://view/sets/standing.gd -- --fresh`.
- A material must get its final switches (transparency, sides, clip scale and so on) before it is hung on something. Otherwise the state in between needs a shader of its own.
- Why this matters: a missing shader is made by a worker while another thread holds the lock of the same shader. If every worker ends up waiting for such a lock, the game stands still for good. It happened at every first start on a Mac with three cores.
- `bash tools/shaders.sh GAME.exe NAME [FROM TO]` plays the packed game with an empty store and counts what it still makes itself. It must say 0; `WORKERS=3` acts like a small processor. `python tools/packlist.py GAME.exe` lists what is in a package.
- Godot remembers in `game/.godot/exported` what it has already packed and leaves the shaders out of a second export. Delete that folder before each one, as the workflow does.

## The card of a Mac

Vulkan goes through MoltenVK to Metal. macOS cancels a job on the card that waits too long for another job's signal, and then everything on the card is lost. During the first start that happened every time. The game's `Info.plist` therefore sets `MVK_CONFIG_VK_SEMAPHORE_SUPPORT_STYLE` to 0 (one queue, nobody waits). It only counts when the game is opened by a double click or `open`; started from the Terminal by its inner path it has to be given by hand, as `tools/mac/try.sh` does.

Not every Mac manages the good renderer. With Godot 4.7 small Intel chips stay black ([issue 120897](https://github.com/godotengine/godot/issues/120897)), and macOS 12 is the last system for many of the Macs that have one. `game/view/mac_start.gd` looks at the card before anything is drawn and leaves a note until the menu has stood for six seconds. With an Intel chip, after a start that left its note behind, or when the menu is black, it writes `user://plain.cfg` (`renderer/rendering_method="gl_compatibility"`), which the engine reads first thing at every start, and opens the game again. `tools/mac/try.sh` plays that through.

A shader must not set `NORMAL` to exactly `VIEW`. The engine's light then divides nothing by nothing; Nvidia's card lets that pass, Apple's does not. The point turns white-hot, the glow makes a cloud of it, and a reflection probe that sees it spoils the whole place. The sleeves did this in their deepest folds. `python tools/mac/compare.py MAC WINDOWS` compares the pictures of all endings from both systems and names those with points that are white or black on one side only.

## The pace keeper

`game/view/pace.gd`. While you play, it watches how long the card needs for one picture (main picture, security camera and mirror together) and changes only one thing: how large the picture is drawn before it is spread over the screen, in five steps from full size to 55 %. It goes down when the average is over what the level wants (14.5 ms at Low and Medium, 20 at High, 28 at Ultra) and up again only when the larger picture would fit with room to spare; it waits between changes, and longer after it had to turn back, so it does not swing to and fro. Papers in your hand keep at least 1080 lines. It rests in tests, while a paper is open and while the first start is still choosing. Part A of the settings switches it off ("Draw it smaller when it gets slow"). `game/tests/pace.gd` runs it against six imagined cards.

## Memory of the card

What broke Ultra was not work but memory. On a card with 4 GB, of which Windows and other programs hold more than 1 GB, Ultra with fourfold edges and a shadow sheet of 8192 overflowed into the memory of the PC, and one picture took between 56 and 175 ms without any pattern. Fourfold edges alone cost about 200 MB at 1080 lines and more than a gigabyte at 3072 x 1920. That is why no level chooses them now. `game/tests/memory.tscn` lists what fills the memory, `game/tests/options.tscn` what each line of the form costs.
