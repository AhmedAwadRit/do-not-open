# Known issues

What is not right yet, and what was decided to leave. Anything that is fixed leaves this list; the history has it.

## Open

| What | Where | State |
|---|---|---|
| The forearm hides the screwdriver while it is held | `hands.gd` | small |
| With the plate over RESET open, the word THRU beside it is covered | console | small |
| Five controls of the desk cannot be reached while sitting; standing up reaches all of them | console | fair, but worth another look |
| Bright dots beside the ears of the held cat, seen against the dark | `items.glb` | small |
| The inspector's grey hair looks speckled from close by | people | small |
| The shadow of the torch has steps on shoulders at Low and Medium | light | accepted at these levels |
| The card and the form look the same in your pocket before and after signing | pocket pictures | the words beside them say which one it is |
| Signal `returned` of the vending machine is never sent, so the coin that comes back has no sound of its own | `vending.gd` | small |

## Decided

| What | Why |
|---|---|
| The violet writing on the ceiling glows on for a while after the lamp has moved away | It is written with the same stuff as the stars |
| Low has no bounced light and no mirrors | It has to run on a computer without a graphics card of its own |
| The first change to a higher level takes a few seconds | The larger pictures are read from the disk only when they are wanted; that is what keeps Low small |
| `UNIFORM_BUFFER` and "leaked at exit" lines in the log | Notes of the engine without any effect on the game |
| No level chooses fourfold edges | They fill a card with 4 GB; whoever has more can switch them on by hand |
