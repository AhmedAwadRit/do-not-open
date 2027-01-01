# Progress

Newest first. Facts only: what is in the last commit and how it was checked.

## 1 January 2027

- **Final build of the update:** `build/DoNotOpen.exe`, 05:44. Started, played with real clicks and keys (start, journal, crouch) and closed on Windows 10. Rules 4891 of 4891, every ending within reach by hand, old saves kept, all 33 violet pieces readable. Earlier builds are in `build/previous`.

- **Movement of people:** nobody reaches with an arm alone; the whole body goes along (`person.gd`, `_body`). Hands close with the thumb across, a pointing arm shows a thing instead of trying to touch it, heads turn as far as a neck can. All 55 endings with people were recorded as strips and read again.
- **Two endings built again** after the owner saw them: the woman with the saucer (`throughflap`), the hand and the pizza (`extralarge`).
- **Held things:** each thing in your hands has a grip of its own, seen from both sides.
- **Nobody in the furniture:** `tests/bodies.gd` plays all endings and measures it: 156 of 156 clean. It found the guard who walked through the desk on the way to the lift.
- **Pacing:** about a hundred endings changed after three independent readers went through strips of all of them (`PACING.md`, `VISUAL_QA.md`).
- `tests/run.gd`: 4846 of 4846. `tests/compile.gd`: every script compiles.

## 31 December 2026

- **Room, desk, machine:** every wall, the door, the desk with ten covers, the vending machine and all things you can hold are new models in the game. A script asks from every point you or a camera can be at whether a hidden face shows; the holes it found are closed.
- **People and hands:** new people with uniforms, coats, hats and 73 motions; first-person hands with grips that close on what they hold. Feet are tested to stay on the floor.
- **Rules:** covers on, eleven more pieces of violet writing, a notebook, finds, eighteen small wrong things. `tests/run.gd`: 4846 of 4846.
- **Endings:** all 156 have their own scene and their own leading sound. Five pictures of each were looked at by the lead (`VISUAL_QA.md`), faults repaired and looked at again.
- **Places behind the door:** about sixty, built in small steps while the door is shut, so opening no longer stops the picture (longest step 50 ms, was 6.8 s).
- **Sound:** 499 families, 1426 files, measured, not listened to (`AUDIO_QA_REPORT.md`).
- **Paper and interface:** new documents, captions, menu forms, settings; an independent reader went through every text and its corrections are in.
- **Independent code review:** 11 faults found, all repaired. Its own test for "see it again" found 70 of 80 replays that began differently; now none.
- **Picture quality:** four levels, a self-test in the menu, a pace keeper while you play. Ultra no longer overflows the memory of a card with 4 GB (`PERFORMANCE_REPORT.md`).

### What went wrong and what was done

- Ultra ran at 6 to 13 pictures a second. It was not the work but the memory: fourfold edges and a shadow sheet of 8192 filled the card. No level chooses them any more.
- Changing the layer of a thing while lamps shine on it made the engine print hundreds of errors in thirteen endings. All such changes go through `Mats.relayer` now.
- With three runs at once the PC had 500 MB of memory left and everything took ten times as long. Two at a time since then.
- `S_leaves_col.png` was used by the hedge but not in the repository, so a build on another PC would have had no leaves. Found by comparing what scripts ask for with what is tracked.

## 1 January 2027

- **Endings:** each of the 156 sorted by what it asks (`game/tests/routes.gd`): at once 16, short 36, several steps 51, linked 28, long 25. The measure counts what has to be found out the first time as well as what has to be done. 64 ask for more than in the version before.
- **Big monitor:** seven programs on punched cards, controls on its foot (`core/machine.gd`, `view/tube.gd`).
- **Journal:** `core/journal.gd` keeps it, `view/notebook.gd` draws it. Checked by `tests/book.gd` through a whole career.
- **Crouching, closed lift, axe on its shelf, monitor on its foot.** `tools/overlap.py` finds things standing in each other.
- **Pointer, subtitles, keys, prompts:** `view/pointer.gd`, `view/keys.gd`, `view/ui.gd`.
- `CHANGELOG.md` has the same in the player's words.

## 30 December 2026

- **Rules:** ten covers on the desk, journal, new documents, new writing for the violet lamp, all behind `GameRules.PANELS` (off). `tests/run.gd`: 4786 of 4786.
- **Surfaces:** every model of the room baked again at 2048 (shell 4096) from scanned materials, close-up detail in the shader. Seen in the game.
- **Torch:** new light pattern, soft edge, dust, filament that warms and cools. Seen in the game.
- **Monitor:** new tube shader, 640 x 408 picture. Seen in the game.
- **Bounced light:** the room passes light on (baked voxels, live lamps). Seen in the game; too slow above Medium, being measured.
- **Violet lamp:** ink that answers to a real lamp with shadow. Compiles; not yet looked at.
- **Endings:** own scenes per ending possible, review gallery with six moments, sound and film. Compiles; not yet run.
- **Tools:** private test copies, fair queue, compile check, cost of every effect.

### Tools that were tried and left out

| Tool | Why |
|---|---|
| Rendering on the graphics card in Blender | resets the display driver on this PC; baking on the processor instead |
| Godot MCP servers | each opens its own editor; the scripts in `tools/` do the same with less memory |
| ElevenLabs, Meshy and other paid generators | cost credits; not allowed without your word |

### What went wrong and what was done

- The graphics driver was lost twice while the highest level was switched at 3072 x 1795. Heavy effects are now measured one by one in a small window.
- Six half-finished scripts stopped the game for everyone. Since then everybody tests in a private copy.
- One scan could not be read because its path was longer than 260 letters. Names are short now.
