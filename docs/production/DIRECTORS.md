# For whoever directs endings

You make the endings of some drawers play the way `STAGING.md` says. All of them already work: the table in `game/core/endings.gd` (camera move, effect, place) and `stage.gd dress()`/`fx_...` play a plain version. You replace the plain version by a scene of its own, ending by ending.

## Read first
`STAGING.md` (rules at the top, your drawers), `game/view/scenes/README.md`, `game/view/scenes/flesh.gd` (an example), `game/view/stage.gd` (your tools: move, cut, tw, wait, later, every, light, dim, sfx, swing, open_door, load_set, visitor, carry, note, fx, D for things you add), `SETS.md` (places), `ANIMATION_LIBRARY.md` (people, clips, walk_to), `FLESH.md` (hands, eye, mouth), `AUDIO_ASSET_REGISTER.md` (names of sounds). The text of each ending is in `game/core/endings.gd`.

## Your files
One file per drawer: `game/view/scenes/<drawer in one word>.gd`, one function per ending, named like the id. Nobody else touches your files. Do not change stage.gd, room.gd, person.gd, chamber.gd or core: if a tool is missing, write a `_helper` in your own file; if something shared is broken, tell the lead in your report. Models and Blender are not your job: use what is there (item models, setprops, sets, people).

## Every ending
1. The event of STAGING.md, with a cause in view in the first second, one event at a time, weight, and a still of at least 0.8 s as the last frame. 5 to 14 seconds.
2. No two endings of a drawer with the same camera path. The long walk to the lift with the look at its back wall may appear once per drawer.
3. Mark `reveal`, `key`, `peak`, `resolve` with `st.mark(...)`: review pictures are taken there.
4. The leading sound of STAGING.md. If there is no such sound, take the nearest that exists and write its wished name in your report.
5. Everything you change in the room goes back: `st.undo.append(...)`. Ending the scene early by a click must work at any moment: only `await` stage tools.
6. Look at the pictures of EVERY ending at 800x450, not only at a contact sheet. Ask: do I see at once what happens? Is anything floating, cut through, doubled, blown out white, black? Is the player's own hand holding the right thing? Is somebody standing in the camera? Then fix and look again.
7. The room must be readable in darkness too: if the ending is dark, one thing is lit.

## Commands
- Plain version of all endings as they were: `build/review/base/ID_1_reveal.jpg` ... `_4_resolve.jpg` (being made now, ask for missing ones with review.sh).
- `bash tools/review.sh NAME id id id ...` plays them twelve at a time, faster than real time, and makes `build/review/NAME/sheet_NN.jpg` plus single pictures. Work in groups of six to twelve; two game runs at a time is all this PC gets, so make every run count. Start it in the background and write the next scenes meanwhile.
- `GD_TIME=400 bash tools/gd.sh --headless --script res://tests/compile.gd` after writing: it says which file does not compile.
- Commit your file after each finished group: `bash tools/commit.sh "message" game/view/scenes/FILE.gd game/view/scenes/FILE.gd.uid`. No `git add`, no other git commands that change anything.

## GDScript traps
Inline `for:`/`if:` swallows everything after `;` on that line. An inline block followed by deeper-indented lines is an error. Lambdas copy local variables by value (use an array to keep state). `:=` cannot infer from untyped values. A void call has no value: `x.append(...) if a else null` stops the scene without a word.

## Report
Per ending one line in `build/review/<your name>.csv`: `id;done or what is missing;what you saw in the last pictures`. Only write "done" for an ending whose final pictures you looked at yourself. In the message to the lead: under 200 words, numbers counted from that file, wished sounds, broken shared things.
