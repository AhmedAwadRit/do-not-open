# Sound

Script: `game/view/audio.gd`. Files: `game/assets/sfx/`. How the files are made: `art/audio/`. Where they come from: `AUDIO_ASSET_REGISTER.md`. What was measured: `AUDIO_QA_REPORT.md`.

## The idea

A guard room eleven floors down in 1987. Almost nothing happens in it, so the room has to be worth listening to. Three rules follow.

1. **Every sound is an object.** A key on the pad is a plastic cap hitting a contact in a steel box. If you cannot say what is touching what, the sound does not go in.
2. **The building does not know that you are there. The door does.** Pipes, lifts and relays keep their own time. What is behind the steel keeps yours: it comes closer when you do and stops when you look at it.
3. **Quiet is a sound.** The loudest thing in the first hour is a drawer. Before something matters, the room holds its breath.

Nothing is scored to tell you that you should be afraid. Low strings and glass come in only when something is really wrong, and leave slowly.

## What you hear when nothing happens

| Layer | What | Rule |
|---|---|---|
| The foundation | `bd_deep`, `bd_vent`, `bd_plant`: rock and concrete, air in ducts, machines floors away | 53.0, 40.8 and 66.6 seconds long, started at random places, so the same three moments meet again only after many hours |
| The room | Monitor, door magnet, breakers, lamp, drinks machine, fan, terminal, fish tank, clock | Each sits where the thing stands and stops when you switch it off. The fan winds down; it does not fade |
| The building | Pipes, a door, the lift, steps overhead, a drip, a relay | One every 15 to 65 seconds. Never the same as either of the last two, never the same place twice running, never over a voice or something you just did |
| What has no reason | Scratching, something dragged behind the door, a voice in the vent, one step behind you | Not in the first twenty minutes, some not before three o'clock. 50 to 250 seconds apart. Nearly half are announced by five seconds of silence |
| When it goes wrong | `bd_drone`, `bd_tension`, `bd_whine`, your heart, your breath | Added up from the figure, darkness, strikes, the countdown, the alarm, the water. Rises in a second, falls in ten |

None of these sounds is a knock, a note or a dialling tone. Those are clues, and a clue that plays by accident is a lie.

## The door

`lp_presence` is pressure, mostly below 60 Hz. `lp_breath` is a chest much larger than yours, heard through forty centimetres of steel. Both follow you sideways along the door. Look at it for longer than a second and they stop; look away and it waits two to four seconds before it goes on. Hitting it, or strikes, make it breathe faster.

The bus `Beyond` holds everything on the far side: a low-pass filter at 220 Hz, 9 dB down, in a much larger space than the room. As the door opens the filter opens with it, highest notes last. The letterbox and the cat flap open it a little.

## Space

| Bus | Goes to | What it does |
|---|---|---|
| Voice, Effects, Ambience, Music, Interface | Master | One slider each. The first four can be muffled: in the locker, under water |
| Room, RoomA, RoomV | Effects, Ambience, Voice | A small hard room. When you are two inches tall it becomes a hall |
| Beyond, BeyondA, BeyondV | the same | Behind the steel |
| Master | | Limiter at −0.8 dB. The setting `night` adds a compressor |

A sound in the room gets one ray from your ear. If something solid is in the way it is 5 dB quieter and dull above 1.5 kHz. While somebody speaks, the room is 3.5 dB quieter.

## How loud it may get

Measured behind the last bus, with every slider at full.

- The loudest 0.4 seconds of anything, a scare included: −12 LUFS. That is about 20 dB above the calm room: enough to make somebody jump, not enough to hurt with headphones on.
- The calm room, with everything running in it: about −33 LUFS (`CALM` in `audio.gd`). It was −22 at first, and then a drawer was one decibel louder than the silence.
- The highest sample: −0.8 dBFS, held by the limiter. It should have work to do only for a moment, never for a whole scene.
- A voice stands at least 6 dB above everything else while it speaks. A leading sound is heard as a change: at least 3 dB more than the second before it, or a silence of at least 10 dB.
- A frightening sound may start at full level once in a scene, not twice.

What was measured: `AUDIO_QA_REPORT.md`.

## How a sound is asked for

- `snd.play(name, arg)`: what the rules use. It decides which recording is meant. `switch` is a cord at the lamp, a rocker at the monitor and a knob at the radio. `unlock` is a bolt in the door, a small key in a drawer, a dial in the safe.
- `snd.one(name, db, pitch, where, delay)`: one recording, no thinking.
- Names are families. `paper` is eight files; all eight are used before one comes back, and never twice running. Notes and dialling tones are single files and are never bent in pitch.
- A new sound: write it in one of the modules in `art/audio/`, run `bash art/audio/py.sh art/audio/build.py name`, import, and ask for it by name. If it always comes from one place, add it to `FROM`.
- `bash tools/gd.sh --headless --script res://tests/sounds.gd` says which names have no recording and which endings have no score.
- A name without a recording is silent. While the game is being made it says `NO SOUND CALLED` once; in the finished game it says nothing.
- `snd.heard(what, at)` is a signal for captions: the building did something by itself.

## Things that move by themselves

Some parts of the room tell their own moments, and the sound follows them instead of guessing:

| Who tells | What | What is heard |
|---|---|---|
| `room.desk.moment` | `catch`, `start` | only when a cover goes by itself: a catch, a short rub. Otherwise the cover's own recording has them |
| | `tick` | `desk_slat` for each slat and for the round plate, `desk_key` for each key, `desk_screw` |
| | `stop`, `settle` | `desk_stop`, `desk_settle`; small covers higher, heavy ones lower |
| | `flap` | `counter`, at the figure of the year that falls |
| `room.vending` | `relay`, `motor` | `solenoid`, `vend_turn`, `vend_halt` |
| | `tipped`, `landed` | `vend_tip`, then `vend_can`, `vend_box` or `vend_bag`, by weight |
| | `coin`, `returned`, `flap`, `rattled` | `coin`, `vend_cup`, `vend_flap`, `vend_feet` by how hard the feet come down |

Because of that the rules' `vend`, and `coin` while the coin goes into the machine, play nothing in the room. In a staged scene `vend` still plays the whole purchase in one recording. The isolator (`mains`), the line switch (`selector`) and the tape deck (`tape`, `rewind`) have no moments of their own; the rules ask for them by name and they sound where they are.

## Small wrong things

Asked for as `q_` and the name in `core/quiet.gd`, at the moment it is seen. None is louder than the thing would be if it did it honestly.

| Name | What is heard |
|---|---|
| `q_clock_back` | three ticks, lower, half a second apart, from 0.02; a pause; four quick ones from 2.2 |
| `q_half_ring` | 0.4 seconds of the bell |
| `q_slippers_stop` | asked for while you walk: slippers behind the door in step with you, for up to 12 seconds, and one step more when you stop. Asked for while you stand: the one step |
| `q_kettle_click`, `q_vend_again`, `q_paper_breath`, `q_seam`, `q_fourth_lamp` | the kettle's switch; the relay and the tube, 1.5 seconds; paste letting go; a catch; a relay |
| `q_bulb_dips` | something large is switched on, floors away, and the hum of the bulb sags |

The others are silent on purpose. A chair, a mug, a sleeve or a fish that has turned while you looked away gives itself away if it makes a noise, and the camera on channel four has no microphone.

## People

Nobody says words. A voice on the telephone is a real person: a public-domain reading was cut from the middle of one vowel to the middle of the next, and the pieces were put in an order in which no two neighbours ever followed each other. Breath, consonants and melody stay; the words are gone. Then it goes through a carbon microphone, 300 to 3400 Hz, with the line's hiss and a little of your own side.

Twelve people have twelve phrases each, from 0.7 to 4.4 seconds, and four that end like a question. The game takes the one nearest in length to the line on the screen.

The door, the choir and the giant are nobody. They are calculated: a glottis, and a throat of moving resonances that is too long.

## Endings

`ending(id, scene)` and `ending_stop()`. The script also notices by itself when a scene begins and ends, so nobody has to call them. Each of the 55 places behind the door, 49 effects and 31 camera moves has a line of score in the tables at the top of `audio.gd`, and eight endings have one of their own:

- `e_water:-6` a long bed, 6 dB down
- `~drip:-2:0.8:2` again and again, 0.8 to 2 seconds apart
- `@4.6 gulp:0` once, after 4.6 seconds

If somebody has staged the ending (`game/view/scenes/`), only the long beds of that score are played; single sounds are the scene's own business. The one exception is the leading sound, table below: it comes by itself at its mark. The beds go down by about 5 dB while it is heard.

A bed behind the door starts when the place is built and is heard through the steel until the door opens.

| Place | What was made for it |
|---|---|
| The mouth | Wet movement in a chamber of flesh, breath 6.4 seconds long, a pulse; a swallow when you are nearly in it |
| The grin | Teeth sliding on teeth, very close and very dry, and the breath through them |
| The giant | A chest the size of the room, slowed five times, and weight on a floor |
| Water | A wall of water that stands: pressure, bubbles, steel under load |
| Nothing (the void) | Almost no sound, and the noise your own ears make |
| Hell | A waiting room. Air conditioning over a fire |
| Choir | Twenty-odd calculated throats, every one a little wrong |
| Party | People who have been polite for eleven years |
| Servers | Fans, drives, relays |
| Cats | Forty-one of them |
| The hand through the gap | A sleeve, a low voice, two shakes, and a breath let go |

## Music

Four pieces, and each comes out of something in the building: a barcarolle recorded in 1914 on the radio, slow and slightly flat; Over the Waves, recorded in 1912, down the telephone while you hold; the aria from the Goldberg Variations for the last ending; and a disco record that never existed, played through a door.

<!-- leads -->
## The leading sound of every ending

One name per ending: `st.sfx("x_mops")`, or `st.snd.one("x_mops", db, pitch, place)` if it should come from somewhere of your own. It starts at once and ends by itself; the seconds in brackets say when something happens inside it, so that the picture can meet it.

You need not call it. If your scene does not ask, it plays by itself at the mark in the third column (`st.mark("key")` and so on), from the place in the fourth, and the beds go down a little under it. If you ask for it before that mark, yours counts and the automatic one stays away. If you want it later than the mark, say `st.snd.hold_lead()` at the top of the scene and call it when you like.

Call it once. It is the whole gesture, not one hit of it: where the picture has single hits (cards, relays, steps) either let this one carry them, or hold it back and use the small families from the register.

| # | ending | name | at mark | from | seconds | what is heard, and when |
|---|---|---|---|---|---|---|
| 1 | notforme | `x_notforme` | key | door | 7.3 | something very large lets out a breath it has held; it takes four seconds |
| 2 | abandoned | `x_abandoned` | key | door | 9.6 | under the lift: two slow bare steps that try out the floor (0.3, 1.9), a third that dares (3.4) |
| 3 | exemplary | `punch` | key | punch | 1.2 | the punch clock, one stroke and its bell |
| 4 | endofshift | `x_endofshift` | key | vent | 8.7 | a fan starts somewhere above, a flap falls open (1.6), air arrives in the duct and stays |
| 5 | unpaid | `x_unpaid` | key | far | 4.6 | a card printer two rooms away: a burst, a burst, half a burst, and it stops for good (3.1) |
| 6 | overtime | `x_overtime` | key | back | 4.6 | a flash capacitor whining up (0 to 2.6), the shutter and the pop (2.7), and it begins to whine again |
| 7 | letgo | `x_letgo` | key | in your head | 5.6 | two pairs of boots exactly in step on concrete, nothing between them where your steps would be |
| 8 | promotion | `x_promotion` | key | in your head | 5.9 | the talk key (0.4), and the whole room is suddenly inside a small loudspeaker |
| 9 | betweenfloors | `x_betweenfloors` | key | in your head | 9.4 | forty people breathing in a shaft, close to the ladder, each at their own pace |
| 10 | stolecat | `x_stolecat` | key | coat | 9.0 | purring, against your own chest: it fills the lift |
| 11 | stolefish | `x_stolefish` | key | lift | 4.6 | heels coming together one after another along a corridor (seven), then cloth: the caps come off |
| 12 | fasthands | `x_fasthands` | key | clock | 12.2 | a wall clock that somebody turned too fast: ticks running, slower, slower, slower, one that does not come |
| 13 | longestshift | `x_longestshift` | start | in your head | 6.5 | the hum of the room loses one layer at a time: fan (1.5), fridge (3.4), tube (5.2), clock (7.0), then nothing at all |
| 14 | factory | `x_factory` | reveal | door | 5.3 | polystyrene pushed over concrete: three squeaking shoves (0, 1.2, 2.6) and crumbs |
| 15 | audit | `x_audit` | key | beyond | 3.3 | a folding chair: creak, slap as he stands (0.5); paper; creak, slap as he sits down again (2.6) |
| 16 | ribbon | `x_ribbon` | key | beyond | 6.9 | thirty people breathe in and do not breathe out (0.9); in the hush one fly, near, then on something |
| 17 | geraldsroom | `x_geraldsroom` | key | in your head | 7.5 | pressure on the ears: the room goes under, a slow body of water passes from left to right (2 to 6) |
| 18 | personal | `x_personal` | reveal | beyond | 12.2 | a music box in another room, running at two thirds of its speed |
| 19 | tomorrow | `x_tomorrow` | peak | door | 7.7 | birds and a morning; the steel shuts on them (3.0) and they are gone |
| 20 | hell | `x_hell` | reveal | beyond | 6.5 | three steps on deep carpet, then a gold bell (1.9), let to ring; very good lift music far off |
| 21 | wronggame | `x_wronggame` | key | floor | 5.5 | a recorded voice on a small machine; the batteries go: lower, slower, a groan, a click (4.6) |
| 22 | counting | `x_counting` | key | door | 7.1 | a very quiet knock for each mark: four and a stroke across, four and a stroke across, four, and one that is wet |
| 23 | reunion | `x_reunion` | key | beyond | 2.8 | one chair leg pushed out over concrete, one second, toward you; then quiet |
| 24 | zerodays | `x_zerodays` | key | back | 2.8 | four enamel tiles hung on their hooks, close behind you: 0, 0.7, 1.4, 2.3 |
| 25 | punctual | `x_punctual` | peak | in your head | 3.0 | one tick made of a hundred clocks, three times (0, 1, 2), and on the fourth they all wait |
| 26 | rollover | `x_rollover` | key | in your head | 8.1 | your own four steps, and each comes back from the dark later and lower than the last (0.6, 1.1, 1.7, 2.6 after it) |
| 27 | numberslady | `x_numberslady` | key | in your head | 6.5 | headphones close over your ears (0.3): the world goes narrow, and a level voice reads, right inside your head; pips at the end |
| 28 | bruteforce | `x_bruteforce` | peak | door | 5.3 | the slam, all of it; then only your ears, ringing, for four seconds |
| 29 | everynumber | `x_everynumber` | key | beyond | 4.6 | eight places, a slice of each, cut hard: machines, office, party, water, birds, fire, choir, and surf half a second too long |
| 30 | smallerdoor | `x_smallerdoor` | key | door | 4.8 | the same creak five times, higher and nearer each time (0, 1.5, 2.6, 3.4, 4.0) |
| 31 | mops | `x_mops` | key | beyond | 7.2 | one mop falls (0), then nine (1.1 to 2.4), then a bucket rolls in a circle until it lies (2.6 to 6) |
| 32 | wetpaint | `x_wetpaint` | key | door | 3.3 | a palm goes on to wet paint, stays, and comes off with suction (1.7) |
| 33 | behindyou | `x_behindyou` | key | in your head | 3.8 | cloth, moving very near your left ear; somebody does not breathe; the hand arrives (2.6) |
| 34 | signage | `x_signage` | key | beyond | 7.2 | one enamel sign slides (0), leans on the next (0.9), and a hundred go; one last on its edge, turning (4.6 to 6) |
| 35 | breathesin | `x_breathesin` | key | door | 5.0 | a breath drawn in by something with a chest as big as a room: four seconds in, it holds |
| 36 | stillwarm | `x_stillwarm` | reveal | beyond | 5.2 | a kettle that has just clicked off (0): the boil runs down, ticks of cooling metal |
| 37 | bothsides | `x_bothsides` | key | in your head | 8.0 | two rooms, each with its own hum, a third of a tone apart; they beat, slower, slower, and are one (6.0) |
| 38 | upperbody | `x_upperbody` | reveal | door | 4.0 | three slow claps, through a hundred millimetres of steel (0, 1.1, 2.3) |
| 39 | wrongkey | `x_wrongkey` | key | lift | 6.0 | the key snaps (0). Then, from the lift, somebody strikes an arc (1.6) and welds |
| 40 | spareKey | `x_spareKey` | key | beyond | 4.1 | toast jumps up (0); in the kitchen somebody says something kind and ordinary (1.2) |
| 41 | unhinged | `x_unhinged` | key | in your head | 9.5 | steel falling: a hinge lets go, a second of nothing, and two tonnes land flat (1.5); then the air it pushed |
| 42 | naproom | `x_naproom` | reveal | beyond | 11.0 | a hundred sleepers breathing as one: in, and out; in, and out |
| 43 | itsyou | `x_itsyou` | key | in your head | 6.2 | your own breath, in and out, in and out; and the same breath again from in front of you, a little late |
| 44 | inward | `x_inward` | key | in your head | 6.5 | your sleeves on wallpaper, on both sides, closer and closer until it is all you hear |
| 45 | planetarium | `x_planetarium` | key | beyond | 12.6 | a chair pushed back, kilometres away (0), and what stands up out of it (2.4) |
| 46 | miso | `x_miso` | key | door | 4.9 | the brush of a door on carpet, slowly; and one cat, then three, who mind |
| 47 | smallest | `x_smallest` | key | door | 1.1 | one word, whispered through a gap no wider than itself. There are four of them and it is never the same one |
| 48 | softboiled | `x_softboiled` | key | desk | 2.3 | a kitchen timer runs its last second and rings (0.5); an egg spoon turns in its cup and lies still |
| 49 | showingoff | `x_showingoff` | key | lift | 3.1 | five visors go up, one by one: a ratchet and a clack each (0, 0.6, 1.1, 1.6, 2.4) |
| 50 | paused | `x_paused` | key | in your head | 6.3 | a school class being quiet: raincoats, one sniff, shoes, a whisper that is hushed (2.9) |
| 51 | notmyproblem | `x_notmyproblem` | key | desk | 9.5 | the countdown, one pip a second, sinking away through the floors until it is somebody else's |
| 52 | compulsion | `x_compulsion` | key | desk | 3.9 | click, click, click, the button rolls off (1.7), and the finger goes on: click on nothing, on nothing |
| 53 | deadman | `x_deadman` | key | desk | 3.1 | a spoon on a plate: scrape, tap, scrape, laid down (2.6) |
| 54 | itwasthecat | `x_itwasthecat` | peak | beyond | 2.9 | forty people groan at once, falling (0 to 1.6), and one who won claps |
| 55 | inorder | `x_inorder` | key | door | 6.2 | the eighth note of the scale, sung by somebody who has been waiting for it |
| 56 | backwards | `x_backwards` | key | lift | 5.9 | the scale, going down with the floor: eight notes, each lower, slower and further below you |
| 57 | gold | `x_gold` | key | in your head | 5.4 | teeth on a floor: one (0), one (0.9), two (1.6), and then all of them (2.3) |
| 58 | overkill | `x_overkill` | key | desk | 2.8 | the axe goes through the desk (0); after it a very small electronic word (1.5) |
| 59 | followwire | `x_followwire` | key | beyond | 4.8 | you are inside the bell when it rings: brass, enormous; then a bed, and somebody feeling for slippers (3.4) |
| 60 | response | `x_response` | key | lift | 5.6 | somebody very out of breath, with a whistle in it; a radio on their chest asks for them by name (2.4) |
| 61 | hold | `x_hold` | key | ear | 11.1 | the hold music on pan pipes, and it is wearing out: thinner, slower, a wobble, half a phrase (8 s) |
| 62 | emergency | `x_emergency` | reveal | lift | 5.8 | a siren comes round its last corner, winds down and stops in front of the building (3.6) |
| 63 | longdistance | `x_longdistance` | key | door | 5.8 | a voice on the line, close; and the same voice, half a second late, from behind the steel |
| 64 | foryou | `x_foryou` | key | ear | 4.1 | your own voice on the telephone, forty years older |
| 65 | mother | `x_mother` | key | ear | 6.4 | the line, and in it a kitchen: a radio playing, a cup put down (1.8), a voice that is not in a hurry |
| 66 | press | `x_press` | reveal | lift | 6.8 | shutters like rain: first drops, a shower, and it keeps raining |
| 67 | grievance | `x_grievance` | reveal | lift | 6.2 | a trolley with one wheel that sticks: squeak, squeak, tock; squeak, squeak, tock; it stops |
| 68 | employee | `x_employee` | key | door | 4.6 | behind the steel a chair is folded and put away (0.6), and it will not be needed |
| 69 | pauline | `x_pauline` | key | lift | 5.7 | somebody hums, and you know the tune: it is the eight tones of the sound panel |
| 70 | confession | `x_confession` | key | in your head | 6.9 | breath in a rubber suit, in, out, in, out, in; and it stops (5.4) |
| 71 | sudo | `relay` | key | beyond | 0.2 | a relay for every letter: call it once per letter |
| 72 | deleted | `x_deleted` | key | in your head | 7.0 | your own breath in the room; it ends in the middle of one (3.1), and the room goes on without you |
| 73 | nestedgame | `x_nestedgame` | peak | back | 3.3 | one key pressed, exactly behind you; it is let go later (1.3) |
| 74 | replyall | `x_replyall` | key | printer | 5.5 | ding, ding, dingdingding: post arriving, and the paper it is printed on |
| 75 | roster | `x_roster` | key | in your head | 5.8 | a hundred alarm clocks through the building: one here, then every floor |
| 76 | channelfour | `x_channelfour` | key | monitor | 7.0 | only the whistle of the tube, very high and thin, with a breath of its hum; if you are over fifty, only the hum |
| 77 | nothinghappens | `x_nothinghappens` | peak | door | 8.1 | your own room, heard through the steel from the other side: its lamp, its fan, its clock, somebody shifting in your chair (3.2) |
| 78 | disco | `lp_disco` | start | door | 32.5 | their bass through steel, your treble: st.snd.disco = true starts it, stop() ends it |
| 79 | goodlistener | `x_goodlistener` | key | radio | 7.0 | noise between two stations; words come up in it, almost, and go under again |
| 80 | sideb | `x_sideb` | key | back | 8.5 | four steps, a breath and a swallow: yours, before you have done them; then the same again, as you do (4.0) |
| 81 | handshake | `x_handshake` | key | door | 3.4 | two hands meet: sleeve, a firm grip, two shakes (0.7, 1.1), a wrist turned, let go |
| 82 | theirturn | `x_theirturn` | key | door | 4.6 | the other lock: a key you do not have goes in (0), two heavy turns (0.7, 1.5), a bolt comes back on their side (2.3) |
| 83 | accepted | `x_accepted` | key | beyond | 8.0 | a road at night: a bus far away, coming, not here yet; the first drops of rain (3) |
| 84 | policy | `x_policy` | key | slot | 8.9 | papers through the slot faster than you can read (0 to 2.5); then a crowd chants, all of it in a whisper |
| 85 | identity | `x_identity` | key | lift | 4.3 | your own steps, that you know from the inside, coming in from the outside; they sit down in your chair (3.0) |
| 86 | mixtape | `x_mixtape` | key | slot | 8.3 | a drum, four bars of it, and over it your voice reading the handbook, cut to pieces |
| 87 | lightreading | `x_lightreading` | key | door | 6.7 | a violet lamp humming on the other side: the start, two blinks, and the hum gets brighter through every gap |
| 88 | penpals | `x_penpals` | start | slot | 8.9 | a pen writes a line, the flap; another pen answers; again, and each time the hand is older and slower (9 s) |
| 89 | dingdong | `x_dingdong` | key | in your head | 4.7 | slippers, left, right, left, right, past the slats; somebody says under their breath the same thing they say every night (1.0) |
| 90 | twobits | `x_twobits` | key | door | 7.8 | everything stops; two knocks that you feel in your chest (0, 0.55) |
| 91 | knockknock | `x_knockknock` | peak | beyond | 4.7 | an empty theatre; then, late, one person laughs, alone, and stops when nobody joins (0.6 to 2.4) |
| 92 | please | `x_please` | key | door | 7.9 | something heavy turns over (0) and sighs, through sixty years of steel (1.2) |
| 93 | staring | `x_staring` | key | door | 2.2 | one lid, as big as the door, comes down and goes up: a huge wet click (0, 0.28) |
| 94 | extralarge | `x_extralarge` | key | in your head | 8.1 | you chew a crust; behind the steel somebody else chews theirs, in no hurry |
| 95 | restofsign | `x_restofsign` | key | desk | 2.4 | two halves of an enamel sign meet: a slide, a touch, and they fit (1.3) |
| 96 | throughflap | `x_throughflap` | key | beyond | 9.4 | a voice as big as a cathedral says "aw", high above you |
| 97 | watchedpot | `x_watchedpot` | key | door | 5.6 | steel under tension, a tick, a long slow strain; and very near, air through your own nose (0.8, 2.9) |
| 98 | delegation | `x_delegation` | peak | door | 1.5 | the door closes behind him like the door of a fridge: a soft suck, a thump of rubber, and the hum stops (0.25) |
| 99 | ow | `x_ow` | key | door | 2.8 | the door says it, quite quietly: "ow" |
| 100 | longway | `x_longway` | key | back | 5.2 | earth falling: a run of it, clods, a stone that goes on (3.2) |
| 101 | evacuation | `x_evacuation` | reveal | in your head | 7.0 | rain on umbrellas, and, close, on a clipboard: hard flat drops; a pen makes a tick (5.0) |
| 102 | highwater | `x_highwater` | peak | in your head | 7.0 | the alarm bell, under water: it wobbles, it has no top any more; bubbles go up past your ears |
| 103 | failsafe | `x_failsafe` | resolve | lift | 2.6 | the lift bell, and somebody who is not very tall asks a question of two words (0.9) |
| 104 | unlabelled | (silence) | key | in your head | 0.0 | nothing. The view turns every loop off for this one: not even hum |
| 105 | eyesadjusted | `x_eyesadjusted` | key | in your head | 8.0 | cloth: a hundred people standing in the dark all round you, shifting their weight |
| 106 | freshcoat | `x_freshcoat` | key | in your head | 4.8 | one long tear, from the ceiling to the floor (3 s), and the sheet folds down |
| 107 | coldstorage | `x_coldstorage` | key | door | 6.0 | the steel shrinks with cold: ping (0), ping (1.7), and a deep one (3.1) |
| 108 | stuffy | `x_stuffy` | reveal | back | 9.0 | you hear yourself snore; a pen writes next to you, stops when you stop, goes on |
| 109 | naturallight | `x_naturallight` | key | wall | 9.0 | a summer meadow: larks, grass, bees; a cow (3.0); after hours of hum |
| 110 | conductivity | `x_conductivity` | key | in your head | 2.8 | fifty hertz, through everything at once, for two seconds; and then none |
| 111 | looting | `x_looting` | reveal | in your head | 5.0 | crisps: the bag, a hand in the bag, one, another, two at once, in your own head |
| 112 | camerashy | `x_camerashy` | key | speaker | 2.1 | the speaker on the wall breathes in to say something (0.3 to 1.5); the plug is out before it does (1.6) |
| 113 | dizzy | `x_dizzy` | start | ear | 9.4 | the chair's bearing: round, round, round, slower each time, and a last quarter |
| 114 | asleep | `x_asleep` | key | door | 10.2 | a lullaby (Brahms), hummed by something large that is trying to be quiet |
| 115 | beanstalk | `x_beanstalk` | key | in your head | 6.5 | a stem as thick as you creaks as it grows (0, 1.9); somewhere above it a typewriter; wind |
| 116 | review | `x_review` | key | tank | 5.0 | bubbles, one eye, bubbles, the other; and the chime of the terminal, heard through a tank (3.4) |
| 117 | pleaseopen | `x_pleaseopen` | key | hatch | 7.8 | a hundred voices, all of them saying thanks, thinning out as they pass, until it is one (7.0) |
| 118 | afteryou | `x_afteryou` | peak | mirror | 0.8 | a light switch, on the wrong side: the click comes backwards, then the hum of your lamp is gone |
| 119 | likely | `x_likely` | key | vending | 5.3 | steel leaning over, slowly: a groan that will not stop (4 s), feet leaving the floor, coins running down inside |
| 120 | outofstock | `x_outofstock` | peak | vending | 2.5 | a shop bell on a spring, still swinging: bright, then less, then only the spring |
| 121 | ductwork | `x_ductwork` | key | door | 3.7 | your own knock, three times, but now you are where it arrives |
| 122 | scalemodel | `x_scalemodel` | key | mouse | 1.4 | a squeak with authority: two short, one long, and a very small stamp (0.9) |
| 123 | underfoot | `x_underfoot` | key | in your head | 5.8 | a step the size of a house, held in the air above you (0.2), and put down, thoughtfully, further back (2.3) |
| 124 | lunchbreak | `x_lunchbreak` | key | door | 7.7 | a stomach the size of a room, asking |
| 125 | fifthcup | `x_fifthcup` | key | desk | 5.6 | a spoon in a cup, round and round, faster, faster, until it is one note; it stops (5.0) |
| 126 | hideseek | `x_hideseek` | key | in your head | 7.2 | somebody counts, further away than the room is long, the last two numbers slowly; then a silence that has begun to look |
| 127 | duet | `x_duet` | key | slot | 3.7 | your duck (0). Another duck answers through the steel, slightly flat (0.7). You (1.5). It, sure of itself (2.2) |
| 128 | onitsedge | `x_onitsedge` | key | desk | 8.0 | a coin on its edge, still singing: it does not fall, it does not stop |
| 129 | everyrule | `x_everyrule` | key | in your head | 4.2 | a page that has been stuck for years comes unstuck, a finger at a time (0 to 2.2), and turns |
| 130 | allon | `x_allon` | peak | in your head | 7.5 | rain in a street; a bus lets its air go (1.2), the doors fold (1.8), and it pulls out without anybody |
| 131 | drawadoor | `x_drawadoor` | key | back | 5.8 | steel being folded like paper: a crease (0), a crease (1.1), and one long fold in its own voice (2.0) |
| 132 | smile | `x_smile` | key | door | 3.8 | something that has not smiled for years, smiling: wet leather, a creak that spreads both ways |
| 133 | xmarks | `x_xmarks` | key | lamp | 4.6 | a pendulum: tock, tock, tock, slower, and something holds it still (3.6) |
| 134 | goodpupil | `x_goodpupil` | key | beyond | 3.7 | rows of them humming the four notes back to you, flat, all together, all a little late |
| 135 | simondidnt | `x_simondidnt` | key | in your head | 3.2 | relays like joints: a click in each shoulder, each elbow, each finger; not all at the same time |
| 136 | liftoff | `x_liftoff` | peak | in your head | 7.6 | pressure, more than the room can hold (0 to 4), and in one instant: silence |
| 137 | drill | `x_drill` | key | in your head | 4.9 | several hundred feet behind the walls, in good order: four steps, a word of command (2.6), halt (3.1) |
| 138 | bedrock | `x_bedrock` | key | in your head | 7.4 | stone, closing (0 to 2.2). Nothing. Then, sixty-one years later, a drill, coming nearer (3.6), and through (7.0) |
| 139 | delivery | `x_delivery` | key | lift | 4.3 | four men whispering directions, socks, one careful bump (2.8), and all four: shh |
| 140 | rolledover | `x_rolledover` | key | in your head | 5.7 | your heart: two, two, two; the next one is late (3.4), and the next one is not there |
| 141 | yourtime | `x_yourtime` | key | in your head | 9.0 | a fan of the kind that may be in your own room, now, next to your screen; it changes its speed a little, as they do |
| 142 | museumpiece | `x_museumpiece` | key | in your head | 6.5 | thirty raincoats, wet, at the height of your belt; a rope post; one pair of new boots squeaks |
| 143 | wesaid | `x_wesaid` | key | floor | 8.4 | a latch as big as a door lets go under the desk: draw (0), drop (0.6), and the draught that comes up |
| 144 | blinkfirst | `x_blinkfirst` | peak | floor | 1.5 | two polite taps, from below (0, 0.42) |
| 145 | resetting | `x_resetting` | resolve | speaker | 4.2 | the speaker clicks on (0), and it is your voice in it, saying what it said to you on the first evening |
| 146 | behindme | `x_behindme` | peak | back | 1.8 | nothing at all; then one breath, warm, at the back of your neck, that the picture does not have |
| 147 | offscreen | `x_offscreen` | reveal | monitor | 5.3 | the tube cools: a thump of the picture going (0), then tick, tick, tick, further apart |
| 148 | signal | `x_signal` | peak | door | 3.2 | a switch, on the other side of the steel, once more than you asked for (0, and off at 1.4) |
| 149 | instincts | `x_instincts` | key | lift | 6.3 | the lift: gate, a breath, and it goes up without you (1.2 to 6) |
| 150 | statue | `x_statue` | reveal | beyond | 7.9 | a museum guide two rooms away, telling thirty people about you; the thirty people |
| 151 | lookedaway | `x_lookedaway` | key | back | 3.7 | a drip (0), a drip nearer (1.3), a drip (2.2), and one on something hard right in front of you (3.4) |
| 152 | donotquit | `x_donotquit` | key | in your head | 3.9 | four castors on lino, past you from left to right (0 to 3), and a last quarter turn |
| 153 | cheater | `x_cheater` | key | in your head | 5.2 | a tone generator: the note they test equipment with; at each surface that goes off, one step down (1, 2, 3, 4) and out |
| 154 | coat | `x_coat` | key | beyond | 3.2 | a chair still turning; somebody begins a word of welcome, and it is cut off (1.6) |
| 155 | habit | `x_habit` | key | door | 4.1 | a cup put down on a floor (0), and a question of two words from somebody who knows the answer (0.8) |
| 156 | nothingleft | `x_nothingleft` | key | door | 12.2 | a brush, seven strokes on steel, wet, patient; and under the last of them the lift, coming down (5.5) |

Everything else goes silent, room and building too, in: unlabelled (from key), longestshift (from start), liftoff (from peak), conductivity (from key), twobits (from key), channelfour (from key), behindme (from start), rolledover (from key), geraldsroom (from key), confession (from key), bothsides (from key), numberslady (from key).
<!-- /leads -->
