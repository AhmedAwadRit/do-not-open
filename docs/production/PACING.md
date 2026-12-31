# How a night breathes

A shift is six hours on the wall and twelve minutes on yours: two seconds a minute. Sitting down makes it sixteen times faster, reading stops it. Most nights end long before six, because a guard found one of 156 ways to end them. So the pace has to work for somebody who stays two minutes and for somebody who stays twelve.

Three things share the work:

| What | Where | How sure is it |
|---|---|---|
| **Appointments**: one, two, three, four, five, six o'clock | `world.gd`, `_tick_night` | always, to the second |
| **The building**: pipes, relays, the lift, somebody upstairs | `audio.gd`, `BUILDING` and `ODD` | at random, further apart early in the night, never the same twice running |
| **What is in between**: small wrong things, silences, papers that have grown a line, a knock before yours | `pace.gd`, `quiet.gd` | now and then, never on the first night, never when you expect it |

The hours stay fixed on purpose. Dread needs an appointment: after two nights a guard knows what two o'clock is, and starts listening at ten to. Everything uncertain lives between the appointments.

## The first night

Nothing is wrong with the room yet. It is a room with too many instructions in it. The player has to believe in this one, or none of the later ones mean anything.

| Yours | Wall | What happens | What it is for |
|---|---|---|---|
| 0:00 | 00:00 | Control: this is your first shift, the door is behind you, do not open it. Then the handbook | One rule, and the only dry joke that is told at you |
| 0:20 | 00:10 | Nothing. The desk hums. Some of it is covered | The first look round. A bored player presses things, and the desk answers: a cover that will not move says why |
| 0:40 | 00:20 | A letter comes through the slot, from the inside | The first thing that cannot be explained. It is polite |
| 1:00 to 2:00 | 00:30 to 01:00 | Nothing | Time to answer it, or to try the desk |
| 2:00 | 01:00 | The telephone. Control asks if everything is still shut | Somebody is watching. That is almost a comfort |
| 2:10 to 3:50 | to 01:57 | Nothing | Longer than it was. The room makes its own noises, all of them ordinary |
| 3:55 | 01:57 | The ventilation stops | Most players will not know what changed. They will look up |
| 4:00 | 02:00 | The door knocks: three, one, four, two | The first fright, and it is a number |
| 5:00 | 02:30 | Somebody is standing by the door, on the monitor only. Only if you ever touched the monitor | The first thing that wants something from you: keep looking |
| 6:00 | 03:00 | The telephone. It is for Pauline | Relief. People laugh here |
| 7:30 | 03:45 | Control: inspection at four, and shut the desk | A quarter of an hour to tidy up. The only stretch with a clock on it |
| 8:00 | 04:00 | The inspector | The only other face. He sees nothing wrong |
| 8:30 to 10:00 | to 05:00 | Nothing | The emptiest stretch of the night, after the only company in it |
| 10:00 | 05:00 | Two soft knocks. A question | If you wrote to them, this is the appointment you made |
| 12:00 | 06:00 | The relief is in the lift | You may go home. That is one of the 156 |

On this night: no small wrong things, no changed papers, no false silence, nothing remembered.

## The third night

The player knows the appointments and has seen one or two endings. The room begins to have been here last night as well.

| Yours | Wall | What is different | What it is for |
|---|---|---|---|
| 0:09 | 00:04 | Instead of the handbook, Control has something to say about last night. Seven nights in ten, never the same line twice running | Somebody kept a record. What you did counts |
| 0:18 or 0:40 | 00:09 or 00:20 | If last night ended at the slot, the letter comes sooner | They were waiting |
| any | any | The covers you opened stand ajar. The tape deck knows how last night ended | You left traces |
| any | any | The complaints file has one more line, and it is about you. The newest door file has an entry for last night | The first time a paper changes. The old lines never do: they are clues |
| 0:20 to 11:40 | between appointments | One small wrong thing on about half of the nights: a mug the other way round, half a ring, the second hand going back | Doubt. Each is over, or already so, when you look |
| 2:30 to 3:30 or 6:30 to 7:10 | about 01:30 or 03:25 | On two nights in five the ventilation stops and *nothing follows* | It worked at two. Now it can no longer be trusted |

## The tenth night

The player walks straight to what they came for. The night is no longer long, so what is wrong must be where they walk, and rarer things may come out.

| Yours | Wall | What is different | What it is for |
|---|---|---|---|
| 0:00 | 00:00 | "Welcome to your first shift." Word for word, as on every night | By now this is the most unpleasant line in the game |
| 0:10 | 00:05 | Most covers are ajar: one click each | No waiting for what has been earned |
| any | any | Your own card in the rack is worn soft, and it was new last night | How long have you been here |
| any | any | The rare ones become possible with five, twelve and twenty endings found: a thirteenth module, your own face on channel one, the stars the other way round | Kept back for people who think they have seen everything |
| 4:20 to 9:40 | 02:10 to 04:50 | On a third of the nights, if you stand looking at the door and have not knocked yet: one knock, at the height of your hand | They knew what you were going to do. Once |
| 9:55 | 04:57 | On half of the nights the air stops before the soft knocks too | The question matters more than it did |
| late | late | The writing for guards who found twenty endings is there, in your hand | |

## What is quiet on purpose

- **From one to two, and from four to five.** Nothing is planned there, apart from one small thing on some nights. Do not fill these. They are why two o'clock and five o'clock work.
- **The first ten seconds after anything.** `Pace.calm` keeps small things away for 12 seconds after anybody speaks, seven minutes of the night before an appointment and five after it.
- **While you read, choose or telephone.** Nothing small happens. The clock on the wall waits as well, which is true, and which some players notice.
- **Half of all nights** have no small wrong thing at all. If there is one every night, people start collecting them.
- **No announcement, ever.** No sound sting, no caption, no line in the notebook, no remark. If a player asks "did that move?", the answer in the game is nothing.
- **The bulb, the torch and the monitor never fail to make you jump.** They fail when you switch them off, or when somebody asked for it.

## The limits, in numbers

| | |
|---|---|
| Small wrong things in a night | first night none; after that none on 50 of 100 nights, one on 42, two on 8 |
| The same one again | after 3 to 20 nights, see the table in CONSOLE_DESIGN.md |
| Silence before two o'clock | every night |
| Silence before five o'clock | from the second night, 1 in 2 |
| Silence before nothing | from the third night, 2 in 5 |
| A knock before yours | from the fourth night, 1 in 3, once |
| Control mentions last night | from the second night, 7 in 10 |

The draw is seeded with the number of the night and the endings found, so a saved game always gives the same night, and every bug can be played again.

## What the specification asked for

| Asked for | Here |
|---|---|
| The clock silently stops while you examine a document | the second hand waits as long as you read, and starts a moment after you put the paper down |
| A blank sheet contains new writing | the card from the machine: blank the first time, a thin pencil line to sign on the second |
| The machine displays a product you remember buying | `vend_again`: the number of the last thing you ever bought, for a second and a half |
| The monitor shows you facing the wrong way | `your_face`: three frames of channel one, taken from the front |
| The other guard anticipates an action | the one knock before yours; the letter that comes sooner; the nod on channel four |
| The ventilation falls silent before a discovery | before two, sometimes before five, and sometimes before nothing |
| Sounds from impossible places | half a ring, a kettle that was not on, slippers behind the door in step with you |
| Unexplained electrical activity | a fourth lamp in the blank metal; the bulb losing an eighth of its light |
| Object displacement | the mug, the chair, the sleeve of the coat |
| Subtle changes in documents | complaints, the newest door file, the punch cards, the card |
| Reactions to earlier choices | Control's second line, the same papers, the covers, the tape deck |
| Mysteries that last across nights | the Founder's watch, the thirteenth module, the card that is worn, "your first shift" |
| Calm periods | see above |

Not one of these opens, closes or solves anything. `game/tests/run.gd` checks that a paper never loses a line, that a small thing changes nothing in the rules, that all 156 endings can be reached one after another in one career with all of this running, and that the first night has none of it.
