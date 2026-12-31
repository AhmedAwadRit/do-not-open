# What is on the glass, and what is on paper

Two kinds of interface, never mixed.

* **On the glass** (`game/view/ui.gd`): words that were said, what you are pointing at, your pockets, the keys. One face, one white, one dark. It never pretends to be an object.
* **On paper** (`game/view/paper.gd`, `game/view/forms.gd`): everything that is read, chosen or filled in. It is an object in the room, held in front of the camera, lit by the room. It never looks like a menu.

If something new is needed: can the guard hold it? Then it is paper. Must it be read while the hands are busy? Then it is on the glass.

## On the glass

All measures are in pixels at a window height of 1080 and grow with the height (`S = height / 1080`).

| | |
|---|---|
| Face | IBM Plex Sans, 400 for words, 600 for names and keys, figures of equal width. Voices that come through a wire (telephone, radio, tape, Control) are set in slanted letters |
| White | `WARM` #F1E9DA. Quieter text is the same colour with less cover, never a grey |
| Dark | `DARK` #0B0A09, as a plate with 45 to 78 % cover, corners 5 to 7 |
| Alarm | `ALARM` #E65C45. Only a bar at the edge of a note, never text |
| Layer | captions and plain type on canvas layer 22, above the fades (20). Prompts, pockets and notes on layer 5, after the picture effects. No grain, fringe or blur reaches either |

### Captions

* `ui.say(who, text, dur)` as before. `dur` 0 lets the reading speed decide: 0.75 s + 1 s for every 17 characters, at least 1.3 s.
* At most **two lines** a voice and two voices at a time. A third voice waits. What is waiting shortens what is shown, but never below the time it takes to read it. The oldest leaves first.
* Long text becomes pages: cut at the end of a sentence, else at a comma or before a small word (and, but, because), never after "the" or "to". Two lines are balanced, the lower one longer.
* Names: small, 600, in the colour of the voice. You have no name; you know who you are.
* Sounds (off until chosen): `[knocking: three, one]`, `[the telephone rings, behind you]`. Knocks are counted in words because the count is a clue.

| Setting | Values |
|---|---|
| `captions`, `captions_sound`, `cap_names` | yes, no |
| `cap_size` | 0, 1, 2: letters of 27, 33, 41 |
| `cap_color` | 0 warm white, 1 the colour of the voice, 2 white on black |
| `cap_back` | 0 to 1, cover of the plate. At 0 the letters keep a dark edge |

### Pointing

The dot is 2 px, and gets a ring when it is on something. The ring is broken when the thing is out of reach. The name stands to the lower right of the dot, never over the thing itself; under it what pressing does. The key `E` is drawn beside it until it has been used seven times.

### Keys

`ui.keys_hint = "KEY: action     KEY: action"`. Each pair becomes a drawn key and a word. In the first row a pair goes away as soon as it has been done. A row that has been seen five times shows itself for three and a half seconds and goes. The counts are in `sett.taught`; "Show me the keys again" on form G-2 empties it.

### Pockets, notes, kept

Pockets: plates of 86, picture, number; the one in the hand stands 8 px higher with a white edge. Notes from the Company: top left, one line, 4.4 s, at most three. "Saved" and "Written down": bottom right, 2.4 s, a sheet that three lines are written on.

## On paper

* A page is **720 x 1018 units**. `Paper` draws it with as many pixels as it will cover on the screen (up to 2160 x 3054), and each letter at its true size, so it is sharp at any window height.
* `p.ground("form")` puts down the stock: one of 22 pictures in `game/assets/doc/` with a height map, drawn by `art/stocks.py`. It also sets the margins (`Paper.SAFE`): the clip, the holes, the binding and torn edges are outside them.
* Every line is measured. A line past its margin is recorded in `p.spills`; `tests/sheets.gd` lays out every text in the game and fails on the first one.
* What can be pressed is `p.hot`. A pencil ring, a tick or a red line under the words shows where the pointer is.
* **Card tabs** sticking out below ("Put it back", "Turn over") are the only parts that are not from 1987. They look the same on every paper, so they are never taken for its text.
* **Typed strips** (`p.strip`) carry what can be seen but is not written there ("The top edge is broken off"). The narrator never writes on the thing itself.

### Faces and what they mean

| Face | File | Who |
|---|---|---|
| Century Schoolbook | `schola` | the handbook |
| Times | `times` | Stationery: forms, brass |
| Helvetica | `helv` | small print, headings of forms |
| Avant Garde | `gothic` | DoorMaster, a bought product |
| TT2020 | `typed` | the office typewriter |
| Courier | `pica` | the files, and whoever types the strips |
| line printer | `line` | the computer, the time clock |
| fat face | `cooper` | cards for somebody's birthday |
| hands | `h_ines`, `h_clerk`, `h_old`, `h_neat`, `h_tall`, `h_small`, `h_quick`, `h_caps`, `h_plain` | nine people. `h_quick` is you; `h_old` in plum is the other side of the door |

One face for the thing, one for whoever wrote on it afterwards. Three is too many.

### Plain type

`T` shows the words of any paper that is up in Plex at 31 px on the dark, with the wheel to move it. It is made from the same text (`p.words`), so it can never say something else. Drawings are put into words ("Nine dots and one line: 1, 2, 3, 6, 9, 8, 7, 4, 5"), because in there they are clues.

### The forms

| Form | What it is |
|---|---|
| B-9 Request for a break | the pause menu |
| G-2 Request for adjustment | the settings, in four parts: Picture, Sound, Words, You. Part C has a specimen of the captions as they are set |
| I-7 Incident report | how it ended. Typed as you watch. "See that again" plays the last seconds once more; Space skips them |
| R-1 Resignation | a document you can find |
| Ledger of reports | the drawer: black lines have not happened yet |
| Notebook | what you have found out, in your own hand |

## Data the notebook uses

`g.save.seen` (id to the number of the night) and `Journal.ENTRIES` (id to group and text). Nothing else is stored.
