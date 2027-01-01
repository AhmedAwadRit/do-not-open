# Known issues

What is not right yet, and what was decided to leave. Anything that is fixed leaves this list; the history has it.

## Open

| What | Where | State |
|---|---|---|
| A crash of 3.0.0 while playing on a laptop chip left no reason in its log, only one line "String formatting error: a number is required". The crash in the menu is explained and mended (3.0.1, memory pieces) and the same cause is likely, but not shown. The line was not found in 1,300 uses of things on the release engine (`tools/release_tests.sh`) | everywhere | the log of 3.0.1 says what was going on; ask for it when it happens again |
| The Mac version has never run on macOS 12, on a Mac with an AMD card or on any Mac a person sat at. It was started and played only on GitHub's rented Macs (macOS 15, a virtual Apple card) | Mac | the first thing to try; if it fails, the folder `~/Library/Application Support/DoNotOpen/logs` says more |
| The plainer picture for Macs that cannot manage the good one (`game/view/mac_start.gd`): on GitHub's Macs 3.1.0 starts again with it after a failed start and stays with it, but nobody has looked at its picture on a Mac. On a Radeon Pro 5500M under Windows it draws about 52 pictures a second at the lowest level. The endings were not all played with it | Mac, plain picture | look at `plain1.png` and `plain2.png` of `tools/mac/try.sh` |
| The ending `tomorrow` once ran on for 27 seconds instead of 14 without reaching its report, at the highest level with two games at eight times the speed on one card. Alone it ended properly both times. The cause is not known, perhaps a person who turns with very long steps of time | all | Space skips it; try it with few pictures a second |
| The Mac game is signed without a paid Apple account, so the first start needs Ctrl and a click | Mac | would cost a yearly fee |
| The forearm hides the screwdriver while it is held | `hands.gd` | small |
| With the plate over RESET open, the word THRU beside it is covered | console | small |
| Five controls of the desk cannot be reached while sitting; standing up reaches all of them | console | fair, but worth another look |
| Bright dots beside the ears of the held cat, seen against the dark | `items.glb` | small |
| The inspector's grey hair looks speckled from close by | people | small |
| The shadow of the torch has steps on shoulders at Low and Medium | light | accepted at these levels |
| The card and the form look the same in your pocket before and after signing | pocket pictures | the words beside them say which one it is |
| The new controls under the monitor, the card slot and crouching borrow existing recordings | sound | fit by name and length; nobody has listened |
| The three violet notes under furniture can be half behind the prompt of the thing above them | prompts | small; look a little to the side |
| A subtitle can cover the heading of a monitor program for as long as it is up | big monitor | small |
| The speed of 3.0.1 was only compared with 3.0.0 while another program used the same card, so the numbers swing by a factor of two to three | everywhere | no slowdown to be seen, see `PERFORMANCE_REPORT.md` |
| On a 3072 x 1920 screen with a Radeon Pro 5500M the first start chose Low, with another program using the card at the same time | first start | choose another level under Settings; it stays chosen |
| Nobody has listened to the sound: levels, lengths and loudness were measured, timing was set by script | everywhere | the first thing to do |
| Endings were judged from strips of three pictures a second, not at full speed | `VISUAL_QA.md` | the second |
| People are good, not flawless: skin and cloth do not crease where a body bends, faces show few feelings from close by | everywhere | the limit of this kind of figure |
| Seconds in which little happens: `cheater` 1.3, `accepted` 2, `failsafe` 2.5 at the end, `review` 2, `ductwork` 3 at the end, `counting` 2 at the end, `sideb` the first 4, `inorder` 5 that look alike | endings | small; found by the readers of the strips |
| Short dark moments: `twobits` 1.3 s, `abandoned` 0.6 s, `underfoot` about 2 s of dark legs | endings | small, two of them meant that way |
| `itwasthecat`: the text says forty people, 13 can be seen | ending | small |
| `simondidnt`: the strings run across the monitor | ending | small |
| `evacuation`: wet hair shines like metal | ending | small |
| `showingoff`: the face behind the visor stays dark | ending | small |
| `betweenfloors`: a rung passes in front of a forehead | ending | small |
| The leading sounds of `rolledover` and `xmarks` start in the middle | sound | small |
| One stall of up to about 3 s was measured once in `fifthcup`, the first time a place is shown after the start | loading | see `PERFORMANCE_REPORT.md` |
| Neck of the giant smile: two small dark points at the lower edge | ending `smile` | small |
| Three bright points on the frame of the door in front of the hell and the empty pink room | places | small |
| Cats far away have no fur | place `cats` | small |
| Sleepers are seen mostly as blankets | place `beds` | small |
| West wall and door carry the most surface on one sheet: soft edges of stains from very close | room | small |
| The coat is nearly black when only the bulb is on | room | small |
| The cat keeps one pose | `items.glb` | small |

## Decided

| What | Why |
|---|---|
| The violet writing on the ceiling glows on for a while after the lamp has moved away | It is written with the same stuff as the stars |
| Low has no bounced light and no mirrors | It has to run on a computer without a graphics card of its own |
| The first change to a higher level takes a few seconds | The larger pictures are read from the disk only when they are wanted; that is what keeps Low small |
| `UNIFORM_BUFFER` and "leaked at exit" lines in the log | Notes of the engine without any effect on the game |
| No level chooses fourfold edges | They fill a card with 4 GB; whoever has more can switch them on by hand |
