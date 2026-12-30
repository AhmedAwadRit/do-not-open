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

## How a sound is asked for

- `snd.play(name, arg)`: what the rules use. It decides which recording is meant. `switch` is a cord at the lamp, a rocker at the monitor and a knob at the radio. `unlock` is a bolt in the door, a small key in a drawer, a dial in the safe.
- `snd.one(name, db, pitch, where, delay)`: one recording, no thinking.
- Names are families. `paper` is eight files; all eight are used before one comes back, and never twice running. Notes and dialling tones are single files and are never bent in pitch.
- A new sound: write it in one of the modules in `art/audio/`, run `bash art/audio/py.sh art/audio/build.py name`, import, and ask for it by name. If it always comes from one place, add it to `FROM`.
- `bash tools/gd.sh --headless --script res://tests/sounds.gd` says which names have no recording and which endings have no score.
- `snd.heard(what, at)` is a signal for captions: the building did something by itself.

## People

Nobody says words. A voice on the telephone is a real person: a public-domain reading was cut from the middle of one vowel to the middle of the next, and the pieces were put in an order in which no two neighbours ever followed each other. Breath, consonants and melody stay; the words are gone. Then it goes through a carbon microphone, 300 to 3400 Hz, with the line's hiss and a little of your own side.

Twelve people have twelve phrases each, from 0.7 to 4.4 seconds, and four that end like a question. The game takes the one nearest in length to the line on the screen.

The door, the choir and the giant are nobody. They are calculated: a glottis, and a throat of moving resonances that is too long.

## Endings

`ending(id, scene)` and `ending_stop()`. The script also notices by itself when a scene begins and ends, so nobody has to call them. Each of the 55 places behind the door, 49 effects and 31 camera moves has a line of score in the tables at the top of `audio.gd`, and 42 endings have one of their own:

- `e_water:-6` a long bed, 6 dB down
- `~drip:-2:0.8:2` again and again, 0.8 to 2 seconds apart
- `@4.6 gulp:0` once, after 4.6 seconds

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
