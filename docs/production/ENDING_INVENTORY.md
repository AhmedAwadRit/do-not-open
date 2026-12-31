# Ending inventory

Written by `game/tests/inventory.gd` from `game/core/endings.gd` and `game/core/walkthroughs.gd`. Do not edit it by hand: change the rules and run it again.

**156 endings in 11 drawers. 156 have a walkthrough, and 156 walkthroughs reached their ending when this file was written.**

| Drawer | Endings | What it is about |
|---|---|---|
| The Shift | 13 | Turning up, clocking in, going home. |
| The Keypad | 16 | It is less a lock than an address book. |
| The Locks | 18 | Three lamps, a wheel, and some less official ways in. |
| The Buttons | 13 | One is red. The others are worse because they are hidden. |
| The Telephone | 10 | Dial 0 for the operator. Dial anything else for trouble. |
| The Machines | 10 | Terminal, camera feed, radio, tape. |
| Through the Slot | 18 | Manners, correspondence and things posted through the door. |
| Damage to Property | 14 | Fire, flood, voltage and one axe. |
| Around the Room | 17 | Fish, chair, plant, snacks, mouse. |
| The Console | 19 | Eleven modules. The manual covers four. |
| Outside the Room | 8 | Things done by the person holding the mouse. |

How to read an entry. **Path**: one way to get there, as the tests play it. **Other ways**: what else in the rules ends the same way. **Steps**: things the player does. **Time**: seconds the rules need to pass on top of the 21 before the first step; it is not a playing time. **Fair**: whether the room itself points to it (see `PUZZLE_DEPENDENCY_GRAPH.md`). **Scene**: the data the staging gets: `cam` where the camera goes, `door` what is behind the door, `fx` the event, `fade` the colour at the end, `slow`, `enter` and `title` as in `game/view/stage.gd`.

## The Shift

### 001 Not For Me
`notforme`

- Path: lift, "Take the lift"
- Other ways: any time before 00:15
- Steps 2, time 0 s. Objects: none. Fair: shown
- Scene: `cam=lift`
- Hint: The lift works in both directions. So do new jobs.
- Report: You were a guard for about as long as it takes to boil an egg. The lift goes up. Behind you, very faintly, something that had been holding its breath stops holding it.

### 002 Abandoned Post
`abandoned`

- Path: wait 35 s, lift, "Take the lift"
- Other ways: any time from 00:15 until the shift is over
- Steps 2, time 35 s. Objects: none. Fair: shown
- Scene: `cam=lift`
- Hint: Stay a while. Then don't.
- Report: You leave the door by itself. It has never been by itself before. By the time the lift reaches the lobby, it has already started to wonder what else it could be.

### 003 Exemplary
`exemplary`

- Path: punch clock, sit down, wait until 06:00, lift (your relief is waiting)
- Other ways: wind the clock instead of waiting, as long as it is not the wind that reaches six
- Steps 4, time 309 s. Objects: none. Fair: shown
- Scene: `cam=lift fade=#f3efe2`
- Hint: Clock in. Break no rules, press nothing, leave the door alone, and go home at six.
- Report: You touched nothing. You opened nothing. You sat with your back to it for six hours and at no point did you become interesting. The Company has never had one of you before and is not certain it wants another.

### 004 End of Shift
`endofshift`

- Path: punch clock, the door, sit down, wait until 06:00, lift (your relief is waiting)
- Other ways: after punching in, any night that was not perfect
- Steps 5, time 309 s. Objects: none. Fair: shown
- Scene: `cam=lift`
- Hint: Just get to 06:00 and take the lift. Nobody said you had to behave.
- Report: Six o'clock. The door is closed, which is the job. Everything else that happened down here is between you, the room and whoever reads the camera footage.

### 005 Unpaid
`unpaid`

- Path: sit down, wait until 06:00, lift (your relief is waiting)
- Other ways: after six without punching in
- Steps 3, time 309 s. Objects: none. Fair: shown
- Scene: `cam=lift`
- Hint: Work the whole shift. Skip the paperwork by the lift.
- Report: Payroll has no record of you. There is no card with your name punched at midnight, so nobody guarded the door last night. Payroll would like to know who the hell was in there, then.

### 006 Overtime
`overtime`

- Path: sit down, wait until 06:00, sit down, wait until 07:00
- Other ways: stay until 07:00 by any means that passes the time
- Steps 4, time 317 s. Objects: none. Fair: nudge
- Scene: `cam=sit fade=#e9a0ad`
- Hint: Six o'clock is a suggestion. Stay put.
- Report: Your relief waits in the lift until seven, then eight. You wave them off. You have a system now. You have a chair. In the photograph they take for your fortieth year, the door is slightly out of focus, as if it moved.

### 007 Let Go
`letgo`

- Path: safety cage, red button ×2, fire axe, smoke detector
- Other ways: any three of: red button, breaking the axe glass, using the axe, smoke detector, being untidy at the inspection
- Steps 5, time 3 s. Objects: none. Fair: shown
- Scene: `cam=lift fx=alarm`
- Hint: Damage enough Company property while the camera is watching.
- Report: Three strikes. Control reads you the full list, including one you had hoped the camera missed. Two men carry you to the lift by your elbows. The door looks, if anything, sorry to see you leave.

### 008 Promotion
`promotion`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take red keycard, chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on air vent, take punched card, use punched card: PLAN on card slot, turn the relays until the desk is joined to the lift, use red keycard on lift
- Steps 16, time 0 s. Objects: Coin, Screwdriver, Punched card: PLAN, Red keycard. Fair: shown
- Scene: `cam=lift fade=#c9a24b`
- Hint: Management keeps its keycard somewhere with a dial on it. The floor it's for isn't connected. Lines can be laid.
- Report: The red card goes to a floor that isn't on the panel. There is a desk with a microphone, a screen showing a small dark room covered in paper, and a note: SAY AS LITTLE AS POSSIBLE. On the screen, the lift opens and somebody new steps out. "Welcome," you say, "to your first shift."

### 009 Between Floors
`betweenfloors`

- Path: fire axe ×2, fuse box, flip the breaker marked LIFT, use fire axe on lift (no power)
- Steps 5, time 1 s. Objects: Fire axe. Fair: nudge
- Scene: `cam=fall fade=#0b0d0c`
- Hint: The lift is only a lift while it has power. Then it is two doors and a hole.
- Report: You kill the lift, then take an axe to its doors. Behind them is a shaft, a ladder, and forty years of guards who also did not want to use the phone. They budge up to make room.

### 010 Gross Misconduct (Cat)
`stolecat`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine B1, sandwich, use sandwich on cat flap, wait 20 s, Miso, lift, "Take the lift"
- Other ways: at any hour
- Steps 10, time 20 s. Objects: Coin, Sandwich. Fair: nudge
- Scene: `cam=lift fade=#e8b25a`
- Hint: Something small lives behind the door and it is hungry. Do not go home alone.
- Report: You walk out with the cat under your coat. Nobody stops you. The cat was the only thing on the other side of that door that anyone had ever been able to describe, and now it lives on your radiator.

### 011 Regional Has Left The Building
`stolefish`

- Path: top drawer, take fish food, take mug, use fish food on Gerald, use mug on Gerald, lift, "Take the lift"
- Other ways: at any hour
- Steps 7, time 0 s. Objects: Fish food, Mug. Fair: nudge
- Scene: `cam=lift fade=#3f86b5`
- Hint: The mug holds about three hundred millilitres of anything.
- Report: You carry Gerald through the lobby in a mug. Every guard on the way stands up. By morning the Company has no Regional Manager and the river has one it did not ask for.

### 012 Fast Hands
`fasthands`

- Path: wall clock, "Wind it forward an hour", wall clock, "Wind it forward an hour", wall clock, "Wind it forward an hour", wall clock, "Wind it forward an hour", wall clock, "Wind it forward an hour", wall clock, "Wind it forward an hour"
- Other ways: fewer winds later in the night
- Steps 12, time 0 s. Objects: none. Fair: shown
- Scene: `cam=lift`
- Hint: Who decides when it is six o'clock? Reach up.
- Report: You wind the clock round to six and the lift opens at once. Your relief is in there, half dressed, holding toast. "Already?" they say. Nobody ever checks it against anything else. They never have.

### 013 The Longest Shift
`longestshift`

- Path: wall clock, "Take the battery", sit down, wait 50 s
- Other ways: the clock's battery, not the smoke detector's
- Steps 4, time 30 s. Objects: none. Fair: nudge
- Scene: `cam=sit fade=#d98a99`
- Hint: Take what makes the time pass, then try to pass the time.
- Report: With no battery in the clock it stays the time it is. You sit. Nothing gets later. You are not hungry or tired or older. You think it has been a while, but you have no way of proving it.

## The Keypad

### 014 Factory Settings
`factory`

- Path: keypad 0000, wait 2 s, keypad 8001, keypad 8002, keypad 8003, wait 3 s, small plate, RESET lever
- Steps 18, time 7 s. Objects: none. Fair: shown
- Scene: `door=boxes`
- Hint: There is a manual in the desk. After the code it says SET, and there's one thing on the desk that sets.
- Report: Nobody ever changed it. The door swings open on polystyrene, cable ties and a second door, still in its wrapping, with a leaflet taped on: CONGRATULATIONS ON YOUR NEW DOOR. Whatever this was meant to contain has never been delivered.

### 015 Security Audit
`audit`

- Path: keypad 1234, wait 7 s, telephone (ringing), "0417.", wait 1 s, "Gerald.", wait 1 s, "Yes."
- Other ways: a first guess
- Steps 8, time 10 s. Objects: none. Fair: shown
- Scene: `door=audit`
- Hint: No one would be that stupid. Somebody will ring to ask. Know who you are and who you work for.
- Report: There is a man in there on a folding chair with a clipboard. He has been waiting since they fitted the keypad for somebody to try one-two-three-four. "I had a whole speech," he says, and starts to cry.

### 016 Ribbon-Cutting
`ribbon`

- Path: keypad 1987, set the year to 1961, keypad 1961
- Steps 15, time 1 s. Objects: none. Fair: shown
- Scene: `door=party`
- Hint: The plaque remembers a year. Last time, the desk and the door couldn't agree on it.
- Report: The opening ceremony never finished. They are all still in there in good suits, holding their applause, with the scissors a centimetre from the ribbon. Twenty-six years of smiling. One of them moves only her eyes, and looks at the sandwiches, and then at you: don't.

### 017 Birthday Boy
`geraldsroom`

- Path: top drawer, take fish food, take mug, use fish food on Gerald, use mug on Gerald, keypad 0314
- Other ways: day and month the other way round do nothing
- Steps 9, time 1 s. Objects: Fish food, Mug. Fair: nudge
- Scene: `door=water`
- Hint: Someone in this room has a birthday, and his own tank. It would be rude to go without him.
- Report: The water stands up in the doorway like a wall and does not fall. Behind it is a very large, very well-kept office for something with fins. The chair is enormous. There is a mug: REGIONAL MANAGER OF THE MONTH (EVERY MONTH).

### 018 Personal Effects
`personal`

- Path: punch clock, keypad 0417
- Steps 5, time 1 s. Objects: none. Fair: nudge
- Scene: `door=bedroom`
- Hint: You are wearing a four-digit number. It only counts while you're officially here.
- Report: It opens on the bedroom you had when you were nine. The bed is made. Your school bag is where you dropped it. Someone has been dusting. They filed all of this under your number long before you applied.

### 019 Tomorrow Morning
`tomorrow`

- Path: keypad 0600, wait until 05:01
- Steps 4, time 581 s. Objects: none. Fair: nudge
- Scene: `door=morning`
- Hint: What time does the shift end? Tell the door, and give it until nearly then.
- Report: It is six o'clock in there. You can see yourself signing out, laughing at something the relief said. You look rested. You also look straight at the open door, put a finger to your lips, and shut it from the other side.

### 020 Upside Down
`hell`

- Path: fuse box, take card in a clip, use punched card: LOAD on card slot, flip the breaker marked LIFT, knobs to B 3, SEND: share out, warmer ×11, keypad 7734
- Steps 21, time 1 s. Objects: Punched card: LOAD. Fair: shown
- Scene: `door=hell`
- Hint: Lift the memo on the noticeboard and stand on your head. Then see to the heating. Properly, from the desk.
- Report: Reception is carpeted. A woman with very good nails asks if you have an appointment, sees that you came in through the guard's entrance, and says "Oh, you're staff," with what you will later understand was pity.

### 021 Wrong Game
`wronggame`

- Path: keypad 0451
- Other ways: a guess by anybody who has played the others
- Steps 4, time 1 s. Objects: none. Fair: shown
- Scene: `door=vent`
- Hint: Someone scratched a tip inside the air vent. It has worked for them before.
- Report: It works, because it always works. Behind the door is a vent, a stack of crates, a flashlight, and a dead scientist with an audio log about how the code is always the same. None of this belongs here. You close it again, embarrassed for everybody.

### 022 Somebody Was Counting
`counting`

- Path: wait until 02:00, wait 12 s, keypad 3142, knock as many times as the door did
- Steps 5, time 240 s. Objects: none. Fair: nudge
- Scene: `door=tally`
- Hint: At two in the morning, listen. Write down what you heard. After that it's your turn to be listened to.
- Report: You knock its own rhythm back at it, in numbers. The room behind is bare and its walls are covered in tally marks, floor to ceiling: every knock it ever made that no one answered. The last one is circled. It was tonight.

### 023 The Reunion
`reunion`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, keypad 1987, set the year to 1961, knobs to A 2, wait 1 s, set the year to 1971, wait 1 s, set the year to 1974, wait 1 s, set the year to 1985, wait 1 s, keypad 9361
- Steps 28, time 5 s. Objects: Punched card: FILE. Fair: shown
- Scene: `door=guards`
- Hint: Four guards came before you. Each left one number where only the right light would find it. The files have the rest of them.
- Report: Four chairs in a circle, four guards, a fifth chair. They look up. They had each been given one digit so none of them could ever do it alone, and each of them wrote it on a wall in case. "Nine, three, six, one," says the oldest, checking you off. "Took your time."

### 024 Zero Days
`zerodays`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, keypad 8395, wait 2 s, use screwdriver on safety board
- Steps 11, time 4 s. Objects: Coin, Screwdriver. Fair: nudge
- Scene: `door=ladder`
- Hint: The Company is very proud of a number and has hung it on the wall. It can't stay up if you're going to do this.
- Report: Behind the door is a man on a stepladder with a box of number tiles. He sighs, reaches through past you to the board on the wall, and turns it to 0000. "Every time," he says. "Every single time somebody gets to about eight thousand."

### 025 Punctual
`punctual`

- Path: punch clock, type the time on your computer's clock on the keypad
- Other ways: except when the time is itself another code
- Steps 5, time 1 s. Objects: none. Fair: nudge
- Scene: `door=clocks`
- Hint: The door doesn't keep the clock on the wall. It keeps yours, near you, now. It needs you to be at work.
- Report: You gave it the time. Not the time down here: the time where you actually are, in the room with the screen in it. The door opens politely, the way you would for someone you had been watching for a while and were glad to finally be introduced to.

### 026 Rollover
`rollover`

- Path: keypad 9999, wait 2 s, keypad 0001
- Steps 8, time 4 s. Objects: none. Fair: shown
- Scene: `door=void`
- Hint: The manual says never to enter the maximum value. Then add one.
- Report: The keypad adds one to 9999 and runs out of digits. The door opens on the smallest number there is. It's not dark or bright in there. You try to count the walls and get none, and then you try to count yourself.

### 027 The Numbers
`numberslady`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C4, punched card: WAVE, use punched card: WAVE on card slot, switch the radio on, tune to 97.3, knobs to 6, 2, 0, SEND, keypad 6209
- Steps 14, time 1 s. Objects: Coin, Punched card: WAVE. Fair: shown
- Scene: `door=booth`
- Hint: Somewhere above ninety-seven megahertz a woman is reading out your future. Answer her before you use it.
- Report: It is a radio booth. A tired woman leans into a microphone: "Six. Two. Zero. Nine." She sees you, takes her headphones off and hangs them round your neck. "Finally," she says. "It was only ever a job advert."

### 028 Brute Force
`bruteforce`

- Path: keypad 8001, keypad 8002, keypad 8003, keypad 8004, keypad 8005, keypad 8006, keypad 8007, keypad 8008, keypad 8009, keypad 8010
- Other ways: any ten wrong codes in one night
- Steps 40, time 1 s. Objects: none. Fair: shown
- Scene: `door=slam`
- Hint: There are only ten thousand combinations. Get ten of them wrong.
- Report: After the tenth wrong code the keypad rearranges its keys to spell PLEASE STOP. The door unlocks, swings open two centimetres, says "Honestly," in a voice like a filing cabinet, and slams so hard you both have to sit down.

### 029 Every Number At Once
`everynumber`

- Path: take mug, kettle, wait 7 s, use mug on kettle, use mug of tea on keypad
- Other ways: tea or water
- Steps 4, time 9 s. Objects: Mug, Mug of tea. Fair: shown
- Scene: `door=flicker`
- Hint: The keypad is not rated for hot drinks.
- Report: You pour your drink into the keypad. It presses everything. The door opens on every room it has: the beach, the bathroom, the fire, the birthday, stacked in one frame and flickering. You see at least two that you were hoping to find and cannot get back to.

## The Locks

### 030 A Smaller Door
`smallerdoor`

- Path: keypad 7258, wheel
- Steps 5, time 2 s. Objects: none. Fair: shown
- Scene: `door=nested`
- Hint: Prints show under the right light. The brightest was pressed first. Then turn the wheel.
- Report: With only the code, the wheel gives you this: another door, about two thirds the size, with its own little keypad and its own little sign. You find its code on the first try. There is another door behind that one. You'll be able to do this for a while, but not forever. You're not getting any smaller.

### 031 The Old-Fashioned Way
`mops`

- Path: top drawer, take fish food, use fish food on Gerald, Gerald, "Reach in", use iron key on keyhole, wheel
- Steps 7, time 2 s. Objects: Fish food, Iron key. Fair: shown
- Scene: `door=mops`
- Hint: Gerald is sitting on a key. Be nice to him first. Then turn the wheel.
- Report: With only the key, it's a broom cupboard. Mop, bucket, half a tin of wallpaper paste. On the back of the door someone has written DO NOT OPEN: MOPS FALL OUT. The mops fall out.

### 032 More Wall
`wetpaint`

- Path: channel knob (channel 1), wait 2 s, pattern 321456987, wheel
- Steps 3, time 4 s. Objects: none. Fair: shown
- Scene: `door=pinkwall`
- Hint: Someone will trade you a shape for a friendship. Use only the shape, and turn the wheel.
- Report: With only the pattern, the door opens on a wall. It is bright pink, and nothing down here is pink. You press your hand to it and it comes away wet, and there is already a handprint next to yours, the same size, drying.

### 033 Behind You
`behindyou`

- Path: keypad 7258, top drawer, take fish food, use fish food on Gerald, Gerald, "Reach in", use iron key on keyhole, wheel
- Steps 11, time 2 s. Objects: Fish food, Iron key. Fair: shown
- Scene: `door=selfroom`
- Hint: Two lamps: the one for numbers and the one for metal.
- Report: Code and key. The door opens on a dark room, seen from its door. A guard sits with their back to you, watching a green monitor, and on the monitor there is a guard, from behind, and somebody standing in an open doorway. You raise your hand to tap the shoulder. You feel a hand settle on yours.

### 034 Signage
`signage`

- Path: keypad 7258, channel knob (channel 1), wait 2 s, pattern 321456987, wheel
- Steps 7, time 4 s. Objects: none. Fair: shown
- Scene: `door=signs`
- Hint: Two lamps: the one for numbers and the one for shapes.
- Report: Code and pattern. It is a stockroom, floor to ceiling, and everything in it is a sign that says DO NOT OPEN. There are thousands. According to the inventory sheet they are for the other doors.

### 035 It Breathes In
`breathesin`

- Path: channel knob (channel 1), wait 2 s, pattern 321456987, top drawer, take fish food, use fish food on Gerald, Gerald, "Reach in", use iron key on keyhole, wheel
- Steps 9, time 4 s. Objects: Fish food, Iron key. Fair: shown
- Scene: `door=mouth`
- Hint: Two lamps: the one for metal and the one for shapes. Not the numbers. The numbers were keeping it asleep.
- Report: Key and pattern. Warm air comes out. It smells of pennies and rain. The floor in there is soft and slopes gently down, and a row of white things at the edge, which you had taken for a skirting board, lifts to let you by.

### 036 Still Warm
`stillwarm`

- Path: keypad 7258, channel knob (channel 1), wait 2 s, pattern 321456987, top drawer, take fish food, use fish food on Gerald, Gerald, "Reach in", use iron key on keyhole, wheel
- Other ways: turns into Both Sides once you have traded halves and they have knocked at five
- Steps 13, time 4 s. Objects: Fish food, Iron key. Fair: shown
- Scene: `door=blueempty`
- Hint: All three lamps. No appointment.
- Report: All three lamps, and the wheel turns like it was oiled this morning. It opens on a guard room just like yours, but bright and pink. The chair is still turning. The tea is still warm. On the inside of the door, facing them, is a sign: DO NOT OPEN. You've just done the one thing they were hired to stop.

### 037 Both Sides
`bothsides`

- Path: take pen, wait 42 s, letterbox (there's a note), "Yes. Who are you?", wait 25 s, letterbox (there's a note), "The same. I guard the door.", wait 25 s, letterbox (there's a note), "Not before breakfast.", turn locker wheel 1 ×3, turn locker wheel 3 ×4, take another torch, smoke detector, violet lamp on keypad, wait 25 s, letterbox (there's a note), "Write down 7258", wait 14 s, letterbox (there's a note), "Fold it up and keep it", keypad 7258, channel knob (channel 1), wait 2 s, pattern 321456987, top drawer, take fish food, use fish food on Gerald, Gerald, "Reach in", use iron key on keyhole, look at monitor, wait until 05:01, wheel
- Steps 34, time 583 s. Objects: Fish food, Iron key. Fair: shown
- Scene: `door=bluemeet`
- Hint: Answer every letter kindly. Trade your half for theirs. At five, wait for the knock.
- Report: You turn when they knock. The door opens from both sides at once, which nobody had ever tried, and there is nothing in between: just a frame, and a guard in a pink room holding a mug, exactly as frightened as you. "So it was only ever us," one of you says. You leave it open. It turns out that was the only thing wrong with it.

### 038 Upper Body Strength
`upperbody`

- Path: wheel ×10
- Steps 10, time 0 s. Objects: none. Fair: shown
- Scene: `cam=fall fx=thud`
- Hint: The wheel does not turn when it is locked. Insist.
- Report: You heave on a locked wheel until it comes off in your hands. The door has not moved. You are now holding the only thing that could ever have opened it. From inside, slow applause.

### 039 Wrong Key
`wrongkey`

- Path: plant, use little brass key on keyhole
- Steps 2, time 1 s. Objects: Little brass key. Fair: nudge
- Scene: `fx=snap cam=turn fade=#c9a24b`
- Hint: A small key in a large keyhole.
- Report: The little drawer key goes in beautifully and then stops being a key. Half of it is in the lock for ever. The Company is delighted: nobody can open the door now. They give you a certificate and seal up the lift.

### 040 Under the Mat
`spareKey`

- Path: doormat, take key, fuse box, flip the breaker marked DOOR MAG, use key from under the mat on keyhole
- Steps 5, time 1 s. Objects: Key from under the mat. Fair: shown
- Scene: `door=hallway`
- Hint: Where does anyone keep the spare? A key only undoes a lock. The magnet is on another circuit.
- Report: Of course it was. It opens on a hallway: coats, a bowl of keys, a light left on. It smells of toast. "You're late," someone calls from the kitchen, not crossly. You wipe your feet. It is, after all, what the mat is for.

### 041 Unhinged
`unhinged`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on hinges ×3
- Steps 9, time 1 s. Objects: Coin, Screwdriver. Fair: shown
- Scene: `fx=doorfall door=nested fade=#f3efe2`
- Hint: A door is just a wall held up by three pins.
- Report: You take out the last hinge pin and the door leans, thinks about it, and falls flat on top of you. You are standing exactly where the letterbox lands. Not a scratch. Behind it, where the door was, there is a door.

### 042 Do Not Disturb
`naproom`

- Path: fuse box, flip the breaker marked AIR, channel knob (channel 1), wait 2 s, pattern 1235789
- Other ways: drawn from either end
- Steps 4, time 3 s. Objects: none. Fair: nudge
- Scene: `door=beds`
- Hint: There is a poster of the door asleep. Look at what it is snoring. Then turn off whatever hums.
- Report: Zed. Rows and rows of beds with a guard tucked up in each, breathing in time. One bed is empty and turned down. The card on the pillow has your number on it and the words YOU'VE EARNED IT.

### 043 It's U
`itsyou`

- Path: channel knob (channel 1), wait 2 s, pattern 1478963, wait 2 s, monitor to camera 4
- Other ways: drawn from either end
- Steps 3, time 6 s. Objects: none. Fair: shown
- Scene: `door=mirror`
- Hint: The mirror has an answer written on it in the wrong sort of ink. There are two of you, and one is on television.
- Report: You draw the letter and the door opens on you. It isn't a mirror: the other one is half a second slow. You lift your hand. So does it. You put yours down. It keeps its hand up. It would like to ask you something.

### 044 Inward
`inward`

- Path: channel knob (channel 1), wait 2 s, pattern 123698745, wait 2 s, chair, "Spin", chair, "Spin", chair, "Spin"
- Other ways: drawn from either end
- Steps 8, time 6 s. Objects: none. Fair: shown
- Scene: `door=spiral`
- Hint: Someone in the locked drawer doodles in circles. Don't only draw it.
- Report: A corridor that turns left, and left, and left, and gets a little shorter each time. You walk it, then stoop, then crawl. At the middle there is a light and a door the size of a stamp. It says DO NOT OPEN. You'd need tweezers.

### 045 Planetarium
`planetarium`

- Path: channel knob (channel 1), wait 2 s, pattern 42685, wait 2 s, monitor switch, torch
- Other ways: drawn from either end
- Steps 4, time 6 s. Objects: none. Fair: nudge
- Scene: `door=stars`
- Hint: Make it properly dark and look up. Somebody couldn't sleep either.
- Report: The door opens on the actual sky. No floor. The stars from the ceiling are in there, full size, in the same crooked kite. One of the stars notices you. You hear it get to its feet.

### 046 Miso's Room
`miso`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine B1, sandwich, use sandwich on cat flap, wait 20 s, Miso, channel knob (channel 1), wait 2 s, pattern 7415369
- Other ways: drawn from either end
- Steps 10, time 23 s. Objects: Coin, Sandwich. Fair: nudge
- Scene: `door=cats`
- Hint: Whose name is on the cat flap? Draw how it starts. It's her room, so ask her in first.
- Report: It's a warm little room with forty-one cats in it, all of them called Miso. They look up with mild annoyance. It was never the door they minded you opening. It was the draught.

### 047 The Smallest Possible Secret
`smallest`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine D4, can marked SMALL, channel knob (channel 1), wait 2 s, pattern 5, wait 2 s, use can marked SMALL on yourself
- Other ways: any player who taps one dot in the middle and lets go
- Steps 9, time 6 s. Objects: Coin, Can marked SMALL. Fair: luck
- Scene: `door=dot`
- Hint: What is the least you can draw? Be the right size for what it opens.
- Report: You press one dot and lift your finger. The door opens, one time, exactly wide enough for one word to get out. It was a good one. You'll spend the rest of your life nearly remembering it.

## The Buttons

### 048 Soft-Boiled
`softboiled`

- Path: safety cage, red button, wait 61 s
- Steps 2, time 60 s. Objects: none. Fair: shown
- Scene: `fx=eggs cam=pedestal`
- Hint: You started something. Let it finish.
- Report: Three. Two. One. A bell rings. A hatch opens in the desk and delivers two perfect eggs. The red button is a kitchen timer. It was always a kitchen timer. Someone put a cage on it because people kept ruining the eggs.

### 049 Showing Off
`showingoff`

- Path: safety cage, red button, wait 58 s, red button
- Steps 3, time 58 s. Objects: none. Fair: nudge
- Scene: `fx=confetti cam=turn`
- Hint: Stop the countdown. But make it look good.
- Report: You stop it with less than three seconds on the clock, for no reason, with nobody watching. Except that the lift is open and the entire bomb disposal unit is standing in it, holding a cake that says SORRY.

### 050 Paused Indefinitely
`paused`

- Path: safety cage, red button, flip the breaker marked DESK
- Steps 3, time 0 s. Objects: none. Fair: nudge
- Scene: `fx=click cam=museum`
- Hint: A countdown needs electricity.
- Report: You cut the power and the number stops. It's been stopped ever since. They've built a small museum round it. Schoolchildren come. Nobody is allowed near the fuse box, and there is a guard on that now, too.

### 051 Somebody Else's Problem
`notmyproblem`

- Path: safety cage, red button, lift, "Take the lift"
- Steps 4, time 0 s. Objects: none. Fair: nudge
- Scene: `cam=lift fx=alarm`
- Hint: Start the countdown. Go home.
- Report: You press it, and then you get in the lift. The doors close on the number 31. Up in the lobby you hold the door for the new starter coming the other way. "Anything I should know?" they ask. "It's all in the handbook," you say.

### 052 Compulsion
`compulsion`

- Path: safety cage, red button ×25
- Other ways: with the desk powered, whether or not a countdown is stopped on the way
- Steps 26, time 0 s. Objects: none. Fair: nudge
- Scene: `cam=pedestal fade=#c1121f`
- Hint: Again. Again. Again.
- Report: Somewhere around the twentieth press it stops being about the button. On the twenty-fifth it comes loose and rolls away under the desk. You feel nothing. You press the hole.

### 053 Dead Man's Switch
`deadman`

- Path: safety cage, hold red button
- Steps 2, time 8 s. Objects: none. Fair: nudge
- Scene: `cam=pedestal fade=#e9a0ad`
- Hint: Pressing it is one thing. What about not un-pressing it?
- Report: You press it down and don't let go. Nothing happens. Gradually you work out that nothing is happening *because* you're not letting go. They bring you meals. They are very kind about it. Your arm is in the brochure.

### 054 It Was the Cat
`itwasthecat`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine B1, sandwich, use sandwich on cat flap, wait 20 s, Miso, safety cage, use Miso on red button
- Steps 10, time 22 s. Objects: Coin, Sandwich, Miso. Fair: shown
- Scene: `door=lab`
- Hint: You lift the cage. Someone else can do the pressing.
- Report: The cat sits on the button, because it is a button and the cat is a cat. The door opens wide at once. Inside, forty people in lab coats groan and hand each other money.

### 055 In Order
`inorder`

- Path: plant, portrait of the Founder, fuse box, memo, turn locker wheel 1 ×3, turn locker wheel 3 ×4, tiny button marked 1, tiny button marked 2, tiny button marked 3, tiny button marked 4, tiny button marked 5, tiny button marked 6, tiny button marked 7
- Steps 18, time 2 s. Objects: none. Fair: shown
- Scene: `door=choir fx=notes`
- Hint: Seven small white buttons, numbered. You know how to count.
- Report: One to seven. Each plays a note and the notes make a scale. On the seventh there is a pause where the eighth should be, and the whole building leans in. Behind the door, someone can't bear it any longer and sings it.

### 056 Backwards
`backwards`

- Path: plant, portrait of the Founder, fuse box, memo, turn locker wheel 1 ×3, turn locker wheel 3 ×4, tiny button marked 7, tiny button marked 6, tiny button marked 5, tiny button marked 4, tiny button marked 3, tiny button marked 2, tiny button marked 1
- Steps 18, time 2 s. Objects: none. Fair: nudge
- Scene: `cam=descend fade=#0b0d0c`
- Hint: Seven small white buttons, numbered. You know how to count down.
- Report: Seven to one. The scale goes down and so does the room: past the foundations, past the other basements, past a small dark room where a guard is pressing buttons in order. You wave. The floor keeps going.

### 057 All of Them
`gold`

- Path: plant, portrait of the Founder, fuse box, memo, turn locker wheel 1 ×3, turn locker wheel 3 ×4, tiny button marked 2, tiny button marked 1, tiny button marked 3, tiny button marked 4, tiny button marked 5, tiny button marked 6, tiny button marked 7, wait 2 s, gold button
- Other ways: any order except up or down
- Steps 19, time 2 s. Objects: none. Fair: shown
- Scene: `fx=confetti cam=pedestal fade=#c9a24b`
- Hint: All seven, in any old order. Then see what the desk has for you.
- Report: A gold button rises out of the desk, humming. You press it. The hidden ones all pop out of the walls together and drop on the floor like teeth. A plaque reads: THANK YOU FOR TESTING OUR BUTTONS. There is a second plaque about the first one.

### 058 Overkill
`overkill`

- Path: fire axe ×2, use fire axe on safety cage
- Other ways: cage up or down
- Steps 3, time 0 s. Objects: Fire axe. Fair: nudge
- Scene: `fx=smash cam=pedestal fade=#c1121f`
- Hint: Combine something behind glass with something under a cage.
- Report: You press the red button with an axe. It is pressed. It is, by some distance, the most pressed a button has ever been. The countdown display reads OW and then, after a moment's thought, 0.

### 059 Follow the Wire
`followwire`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on side panel, rug, hole in the skirting, fuse box
- Other ways: on the red button or on the side panel
- Steps 10, time 3 s. Objects: Coin, Screwdriver. Fair: shown
- Scene: `fx=bell cam=pedestal`
- Hint: The panel beside the red button has four screws and one wire behind it. The wire goes somewhere. So can you.
- Report: With the side panel off you can see that the button has one wire. It goes down through the floor and up through the wall and into the back of a small brass bell on the other side of the door. Someone is woken by it every time. They'd like it if you stopped.

### 060 Response Time
`response`

- Path: plant, use little brass key on middle drawer, take cassette, use cassette on radio-cassette, "Play side A", wait 40 s, silent alarm, wait 95 s, telephone (ringing), "Marzipan."
- Steps 8, time 138 s. Objects: Little brass key, Cassette. Fair: shown
- Scene: `fx=visitor cam=turn`
- Hint: There is a button under the desk for emergencies. They take a while, and they'll want tonight's word.
- Report: Forty-five minutes after you press the silent alarm, the lift opens on the whole response team: one man, Keith, out of breath. He looks at the door. He looks at you. "Is it open?" It isn't. "Then why," says Keith, "am I wearing the hat?"

## The Telephone

### 061 Your Call Is Important To Us
`hold`

- Path: telephone 0, wait 31 s
- Steps 2, time 30 s. Objects: none. Fair: outside
- Scene: `cam=sit fade=#7fa7a0`
- Hint: Ask the operator for help and be very, very patient.
- Report: The music is a pan-pipe version of something you almost know. You're moved up the queue. You're second. You're second for eleven years. When someone finally picks up it is a child, who says, "Grandad used to work the phones. What was it you wanted?"

### 062 Wasting Police Time
`emergency`

- Path: telephone 999, wait 5 s, telephone 999
- Other ways: 999, 911 or 112, in any mixture
- Steps 8, time 8 s. Objects: none. Fair: outside
- Scene: `fx=police cam=turn`
- Hint: Ring the emergency services. When they hang up, ring them again.
- Report: "Is this the door again?" There is a sigh that you can feel through the handset. They send a car. It's for you. In the back seat there is already a door, handcuffed, looking at its feet.

### 063 Long Distance
`longdistance`

- Path: switch the radio on, tune to 93.7, wait 2 s, switch the radio on, telephone 617, wait 5 s, "It was on the wall.", wait 1 s, "Drizzle, clearing by four.", wait 1 s, "Tell it about rain"
- Steps 10, time 10 s. Objects: none. Fair: shown
- Scene: `cam=doorstare fade=#2e4a43`
- Hint: The door has an extension. Someone wrote it where an ordinary torch won't show it. It'll ask about the weather. So listen to the weather.
- Report: You can hear it ringing behind the door. You can hear it stop. "Who gave you this number?" says a voice, in the phone and also, slightly later, through forty centimetres of steel. You talk until morning. Neither of you mentions it afterwards.

### 064 It's For You
`foryou`

- Path: telephone 304, wait 3 s, "Who is this?", wait 1 s, "0417.", wait 1 s, "Grey."
- Steps 7, time 6 s. Objects: none. Fair: nudge
- Scene: `fx=blue cam=spin fade=#8fb4ea`
- Hint: Ring the phone you are ringing from. The number is on the label. Prove that it's you.
- Report: The line should be engaged. It rings. You answer, sounding older. "Oh, it's *this* call," you say. "Right. Don't open it. No, wait. Which one are you? What colour are the walls?" You tell yourself. There's a long silence. "Oh, no," you say.

### 065 Call Your Mother
`mother`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine A1, crisps, use crisps on yourself, telephone 5550188, "Yes, Mum.", "I guard a door.", "Nobody knows."
- Steps 18, time 1 s. Objects: Coin, Crisps. Fair: shown
- Scene: `cam=sit fade=#e8b25a`
- Hint: You brought one personal thing to work. Turn it over. Don't lie to her about supper.
- Report: She picks up on the first ring. It is the middle of the night and she wants to know if you've eaten. You talk about the garden. You don't mention the door. "Well, whatever it is," she says, "you don't have to be the one who sits there." You had not thought of that.

### 066 Press Coverage
`press`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C4, punched card: WAVE, use punched card: WAVE on card slot, switch the radio on, tune to 101.9, knobs to 7, 4, 1, SEND, switch the radio on, telephone 5550199, "It's about a door."
- Steps 20, time 3 s. Objects: Coin, Punched card: WAVE. Fair: shown
- Scene: `fx=flashes cam=step fade=#ffffff`
- Hint: The noticeboard has a number for people who can't keep quiet. Be on the air first, or bring a file.
- Report: By dawn there are helicopters. By noon there's a gift shop. The door is on every screen in the country and forty million people are shouting at it to open. It holds out for nine days, then asks for an agent.

### 067 Grievance
`grievance`

- Path: telephone 617, wait 5 s, "It was on the wall.", "I don't know.", wait 3 s, telephone 404, "The door.", "617."
- Other ways: nothing in the room gives extension 404
- Steps 12, time 11 s. Objects: none. Fair: none
- Scene: `fx=trolley cam=turn`
- Hint: Personnel is on extension 404. A complaint about a colleague needs the colleague's extension.
- Report: Personnel can't be found, but your complaint can be filed, and it is, and it is upheld. The door is ordered to attend mediation. It arrives by lift, on a trolley. It has brought notes.

### 068 Employee of the Month
`employee`

- Path: take pen, wait 42 s, letterbox (there's a note), "Keep it and say nothing", telephone 101, "Someone is writing to me from the other side."
- Other ways: nothing in the room gives Control's extension, 101
- Steps 8, time 45 s. Objects: none. Fair: none
- Scene: `cam=doorstare fade=#c9a24b`
- Hint: You have a friend on the other side. Control would love to hear about it.
- Report: You report the letters. Control thanks you in a warm new voice. An hour later there is a short noise from the other side, like a chair being put away. They hang your photograph. The letterbox has been papered over by the time you next look, and it is very quiet, and you are very good at your job.

### 069 Pauline Speaking
`pauline`

- Path: sit down, wait until 03:00, wait 1 s, telephone (ringing), "Speaking.", "Wouldn't miss it.", "I'll bring both."
- Steps 6, time 52 s. Objects: none. Fair: shown
- Scene: `cam=lift fade=#b98bb0`
- Hint: At three, someone rings for somebody who isn't you. Be polite. Be her.
- Report: You say you are Pauline and it goes better than you expect. Pauline is loved. Pauline is coming to the christening. By the end of the call you know the names of her brothers. You leave by the lift in Pauline's coat and nobody ever finds out what happened to the guard.

### 070 False Confession
`confession`

- Path: take extinguisher, use extinguisher on security camera, telephone 101, "I've opened it." (You haven't.)
- Other ways: when Control rings at one, or by dialling 101
- Steps 7, time 3 s. Objects: Extinguisher. Fair: shown
- Scene: `fx=police cam=turn`
- Hint: Tell Control you've done the one thing you haven't done. They can see you, though. Something could be done about that.
- Report: You tell Control you've opened it. You hear a chair go over. Then sirens, then boots, then a man in a rubber suit asking what you saw. You make something up. He goes grey. "How," he says, "could you possibly know that?"

## The Machines

### 071 Asked Nicely, With Privileges
`sudo`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on air vent, take punched card, use punched card: PLAN on card slot, turn the relays until the desk is joined to the door, type GERALD on the terminal, type OPEN DOOR on the terminal, type MARZIPAN on the terminal
- Steps 13, time 2 s. Objects: Coin, Screwdriver, Punched card: PLAN. Fair: shown
- Scene: `door=server`
- Hint: The terminal can open the door. The override word is on a tape. The word needs a wire to go down.
- Report: ACCESS GRANTED, says the screen, and then, one letter at a time, WHY DIDN'T YOU JUST SAY. The door opens the ordinary way, on hinges. Behind it is the other half of the computer. It has been trying to finish the same sentence since 1983.

### 072 Record Not Found
`deleted`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on air vent, take punched card, use punched card: PLAN on card slot, turn the relays until the desk is joined to Records, type GERALD on the terminal, type DELETE 0417 on the terminal
- Other ways: DELETE 0417 or DELETE ME
- Steps 12, time 2 s. Objects: Coin, Screwdriver, Punched card: PLAN. Fair: shown
- Scene: `cam=fadeaway fade=#e9a0ad`
- Hint: The terminal keeps a record of every guard. Records can be tidied, once there's a line to Records.
- Report: You delete Guard 0417. Your torch notices first: your hand stops having a shadow. Then the chair. You wave at the camera and the little red lamp stays off. On the desk a new card is already printing: GUARD 0418.

### 073 Nested
`nestedgame`

- Path: type GERALD on the terminal, type RUN DNO on the terminal, type LIFT MAT on the terminal, type TAKE KEY on the terminal, type OPEN DOOR on the terminal
- Steps 5, time 2 s. Objects: none. Fair: shown
- Scene: `door=screenroom`
- Hint: There's a game installed on the terminal, with a door in it. People keep the spare in the same place everywhere.
- Report: In the game inside the terminal you type OPEN DOOR. The little door opens. Inside it is a person at a screen, playing a game about a guard, about to do something. They've gone very still. Behind you, your door clicks.

### 074 Reply All
`replyall`

- Path: type GERALD on the terminal, type REPLYALL on the terminal, type YES on the terminal
- Other ways: REPLYALL or REPLY ALL
- Steps 3, time 3 s. Objects: none. Fair: shown
- Scene: `fx=mail cam=step`
- Hint: There is a worse button than the red one, and it is in your mail. It will ask if you're sure.
- Report: Forty thousand people receive "is it ok if I open the door". The first reply arrives in nine seconds: "Please remove me from this list." By dawn the list is the only thing the Company does. The door is entirely forgotten. It opens, a bit, to see if anyone will say anything.

### 075 Creative Accounting
`roster`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on air vent, take punched card, use punched card: PLAN on card slot, turn the relays until the desk is joined to Records, type GERALD on the terminal, type ROSTER END NOW on the terminal
- Other ways: ROSTER END or ROSTER NOW
- Steps 12, time 2 s. Objects: Coin, Screwdriver, Punched card: PLAN. Fair: shown
- Scene: `cam=lift`
- Hint: If the shift ends at six because the roster says so, talk to the roster. It has to be able to hear you.
- Report: You edit the roster so your shift ends now. It ends now. The relief is in the lift, blinking, sure that they were asleep a second ago. You've also accidentally given everyone else in the building 1987 again, from the start.

### 076 Channel Four
`channelfour`

- Path: take something taped under the desk, use punched card: TEST on card slot, knobs to A 2, B 7, C 4, channel knob (channel 1) ×2, channel knob (channel 2), channel knob (channel 3), wait 26 s
- Steps 7, time 25 s. Objects: Punched card: TEST. Fair: nudge
- Scene: `fx=static cam=cctv`
- Hint: The monitor has four channels. One of them is not this room. Get the picture to stand still, and keep watching.
- Report: On channel four a guard stands watching a door, closer every time you look. Then the guard on the screen turns round, walks to the camera and says something with no sound. You read the lips: *it isn't showing you the room. It's showing the room to me.*

### 077 Nothing Happens
`nothinghappens`

- Path: type GERALD on the terminal, type XYZZY on the terminal
- Other ways: nothing in the room says XYZZY
- Steps 2, time 2 s. Objects: none. Fair: outside
- Scene: `door=inside`
- Hint: Guards have typed all sorts of odd words at the terminal. The binder you are not meant to read kept a list.
- Report: You type an old magic word. NOTHING HAPPENS, says the terminal. You look up. You're on the inside. The door is shut. From this side the sign reads DO NOT OPEN too, and, under it, smaller: *they hate it when you do that.*

### 078 Night Shift Disco
`disco`

- Path: chair, "Spin", switch the radio on, tune to 89.1, pull cord ×8
- Steps 12, time 0 s. Objects: none. Fair: nudge
- Scene: `fx=disco cam=spin`
- Hint: Find some music. Show it that you can dance. Then work the light.
- Report: The bass starts on their side. Yours answers. Between the light cord and the radio you've got something going, and at two minutes past the hour the whole door is moving in its frame, on the beat. Control comes over the speaker to shut it down and stays for three songs.

### 079 Good Listener
`goodlistener`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C4, punched card: WAVE, use punched card: WAVE on card slot, switch the radio on, tune to 106.6, knobs to 3, 8, 5, SEND, wait 36 s
- Steps 10, time 35 s. Objects: Coin, Punched card: WAVE. Fair: nudge
- Scene: `cam=doorstare fx=static`
- Hint: Near the top of the dial there's nothing on. Nothing has a shape. Make the same shape back, then give it your full attention.
- Report: If you listen to static long enough you start hearing words in it. If you listen longer than that, you start hearing which words are yours. It has been talking this whole time. It mostly wanted to know what your day was like.

### 080 Side B
`sideb`

- Path: plant, use little brass key on middle drawer, take cassette, use cassette on radio-cassette, "Play side B", wait 15 s
- Steps 5, time 14 s. Objects: Little brass key, Cassette. Fair: shown
- Scene: `fx=blackout cam=step fade=#0b0d0c`
- Hint: The tape has another side.
- Report: Side B is a recording of this room. You hear the lift, footsteps, a drawer. You hear someone put in a tape and press play. You hear the breath you are taking now. Then the tape carries on, about four seconds ahead of you, and you hear yourself scream.

## Through the Slot

### 081 Handshake
`handshake`

- Path: take pen, wait 42 s, letterbox (there's a note), "Yes. Who are you?", letterbox, "Reach in"
- Steps 5, time 42 s. Objects: none. Fair: shown
- Scene: `cam=letterbox fade=#2e4a43`
- Hint: It is a letterbox. You have arms. Write first.
- Report: You reach through. A hand takes yours. It is dry and firm and it shakes twice, like the end of an interview. "Welcome aboard," someone says. When you pull your arm out there is a lanyard round your wrist. It isn't for this side.

### 082 Their Turn
`theirturn`

- Path: top drawer, take fish food, use fish food on Gerald, Gerald, "Reach in", use iron key on letterbox
- Steps 6, time 2 s. Objects: Fish food, Iron key. Fair: nudge
- Scene: `door=bluefear slow=true`
- Hint: If you can't decide whether to use the key, let someone else.
- Report: You post them the key. There's a long, long silence. Then, from the other side, in a lock you've never seen, a key turns. You've never wondered what they had been told about *you*.

### 083 Accepted With Immediate Effect
`accepted`

- Path: top drawer, take a form, take pen, use resignation form on yourself, use signed resignation on letterbox
- Steps 5, time 2 s. Objects: Resignation form, Signed resignation. Fair: shown
- Scene: `door=outside enter=true`
- Hint: Resign. In writing. To whom, exactly?
- Report: You sign the form and post it through the only slot in the room. It comes back stamped. You're free to go, it says, and lists the ways: there is only one, and it isn't the lift.

### 084 Company Policy
`policy`

- Path: guard's Handbook, "Take it", kettle, wait 7 s, use handbook on kettle, put it down, use handbook on letterbox
- Steps 6, time 9 s. Objects: Handbook. Fair: nudge
- Scene: `cam=letterbox fade=#e8b25a`
- Hint: They have never been told the rules. Lend them your copy, all of it. The last page is stuck, and you have a kettle.
- Report: They read the whole handbook in the time it takes you to sit down. Then the notes begin. *Rule 2: what red button? Rule 6: what rug?* By four they've formed a union. By six you're both on strike.

### 085 Identity Theft
`identity`

- Path: punch clock, use your keycard on letterbox
- Steps 2, time 2 s. Objects: Your keycard. Fair: nudge
- Scene: `fx=visitor cam=turn`
- Hint: Your keycard says who you are. Give it away, once it has been to work.
- Report: You post your keycard. A minute later, the lift arrives, and you get out of it. You look good. You nod to yourself, sit in your chair, and wait, politely, for the stranger by the door to explain what they're doing here.

### 086 Mixtape
`mixtape`

- Path: plant, use little brass key on middle drawer, take cassette, use cassette on letterbox
- Steps 4, time 2 s. Objects: Little brass key, Cassette. Fair: nudge
- Scene: `cam=doorstare fx=disco`
- Hint: Somebody back there owns a cassette deck.
- Report: You post the tape. A machine clunks. Then your own voice comes through the door, reading the handbook, badly, to a slow drum. They've been sampling you. It's good. It's annoyingly good.

### 087 Light Reading
`lightreading`

- Path: turn locker wheel 1 ×3, turn locker wheel 3 ×4, take another torch, smoke detector, use violet lamp on letterbox
- Steps 10, time 2 s. Objects: Violet lamp. Fair: nudge
- Scene: `fx=uvdoor cam=doorstare fade=#5b3df5`
- Hint: You can see their writing. They have never seen yours.
- Report: You post the violet lamp. For the first time, somebody shines it from the other side. All round the frame, through the gaps, the light picks out writing on the *edge* of the door, where neither of you could have looked: HELLO, it says, in both directions.

### 088 Pen Pals
`penpals`

- Path: take pen, wait 42 s, letterbox (there's a note), "Yes. Who are you?", wait 25 s, letterbox (there's a note), "The same. I guard the door.", wait 25 s, letterbox (there's a note), "Not before breakfast.", sit down, wait until 06:00, lift (your relief is waiting)
- Steps 10, time 396 s. Objects: none. Fair: shown
- Scene: `cam=letterbox fade=#6f8fd0`
- Hint: Be a good correspondent all night. At six, simply go home.
- Report: You never open it. You just keep writing. Christmas, the hip operation, the year they repainted theirs. When you retire you post one last letter, and it comes back with a photograph of a very old guard in a pink room, waving at a door.

### 089 Ding Dong Ditch
`dingdong`

- Path: turn locker wheel 1 ×3, turn locker wheel 3 ×4, doorbell, locker
- Other ways: within fifteen seconds of the bell
- Steps 9, time 3 s. Objects: none. Fair: nudge
- Scene: `fx=locker door=hallwayman`
- Hint: Ring the bell. Be somewhere else.
- Report: You ring and hide in the locker. The door opens. Someone in slippers steps out, looks left, looks right, says "Every night. Every bloody night," and closes it again. You've seen what was in there. It was a hallway and a man who needs his sleep.

### 090 Two Bits
`twobits`

- Path: the door ×5
- Steps 5, time 2 s. Objects: none. Fair: outside
- Scene: `fx=knocks cam=doorstare`
- Hint: Everyone knows the first five knocks. Not everyone can resist the last two.
- Report: You knock five times: shave and a haircut. The room goes quiet. The monitor stops humming. From inside, after twenty-six years with nobody finishing it for them, come two enormous, grateful knocks.

### 091 Knock Knock
`knockknock`

- Path: intercom, "Knock knock.", wait 1.5 s, "Door.", wait 1.5 s, "..."
- Steps 4, time 5 s. Objects: none. Fair: shown
- Scene: `door=comedy`
- Hint: The intercom has a sense of humour. Start the oldest joke there is.
- Report: "Knock knock," you say. "Who's there?" says the door. "Door," you say. "Door who?" There's a silence in which you realise neither of you has a punchline. "No," it says at last, "that's very good, actually," and lets you in.

### 092 The Magic Word
`please`

- Path: intercom, "Please.", intercom, "Please.", intercom, "Please."
- Steps 6, time 2 s. Objects: none. Fair: shown
- Scene: `door=nook`
- Hint: Has anyone tried being polite? More than twice?
- Report: You say please, and please, and please. Something heavy turns over. "Do you know," says the door, opening, "in twenty-six years, not one of you asked." There's nothing much inside. It was never about what was inside.

### 093 Staring Contest
`staring`

- Path: doorbell, wait 2 s, peephole, wait 15 s
- Steps 2, time 16 s. Objects: none. Fair: nudge
- Scene: `fx=eye cam=peep`
- Hint: Ring first, so that somebody comes. Then look through the peephole and don't be the first to stop.
- Report: The dark in the peephole turns out to be a pupil. You don't look away. It doesn't look away. Your eyes stream. At last there is a huge wet click, and the whole door blinks. You win. You're not told what.

### 094 Extra Large
`extralarge`

- Path: telephone 5550142, "Extra large, please.", wait 45 s, take pizza (in the lift), use pizza on cat flap
- Steps 11, time 47 s. Objects: Pizza. Fair: nudge
- Scene: `cam=flap fade=#e8b25a`
- Hint: Order in. Share.
- Report: You slide the pizza through the flap a slice at a time. There's chewing, then a pause, then a crust comes back. You eat on your side and they eat on theirs. It isn't in the handbook. It should be the first page.

### 095 The Rest of the Sign
`restofsign`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take half a sign, use half a sign on enamel sign
- Other ways: on the sign or on the door
- Steps 6, time 2 s. Objects: Half a sign. Fair: shown
- Scene: `door=decorator`
- Hint: The sign on the door has a snapped edge. The missing half is somewhere safe.
- Report: You hold the broken half up to the door and it fits. DO NOT OPEN / UNTIL PAINT IS DRY. You touch the door. It has been dry since before you were born. Behind it is a decorator's stepladder, a flask, and a note: *back in 20 mins.*

### 096 Through the Flap
`throughflap`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine D4, can marked SMALL, use can marked SMALL on yourself, cat flap
- Steps 8, time 0 s. Objects: Coin, Can marked SMALL. Fair: shown
- Scene: `door=bluegiant cam=flap`
- Hint: There is a door in the door. Drink something that makes it reasonable.
- Report: You go in the way the cat does. On the other side everything is huge and warm and pink. A guard the size of a church looks down, says "Aw," and puts out a saucer. You think about explaining. The milk is very good.

### 097 Watched Pot
`watchedpot`

- Path: kettle, wait 7 s, look at the door, wait 42 s
- Steps 1, time 47 s. Objects: none. Fair: nudge
- Scene: `cam=doorstare fade=#e9a0ad`
- Hint: Guard the door. Really guard it. And put the kettle on, so that there are two of them.
- Report: You turn round and watch it. You don't blink, you don't fidget, you do exactly what guards do. And as long as you're watching, it cannot open. You feel it lean on your attention like a hand on a gate. You're going to have to sneeze eventually.

### 098 Delegation
`delegation`

- Path: sit down, wait until 04:00, wait 4 s, "See for yourself."
- Steps 3, time 80 s. Objects: none. Fair: shown
- Scene: `door=light slow=true fx=visitor`
- Hint: At four, someone important asks if there's anything to report. Invite them to see for themselves.
- Report: The inspector has never actually seen it up close. "You know," you say, "you could have a look." He laughs. He looks at the camera. He opens it a crack and slips in sideways, and it closes after him. You wait the rest of the shift. You sign his name on the form.

## Damage to Property

### 099 Ow
`ow`

- Path: fire axe ×2, use fire axe on the door ×5
- Other ways: door and hinges count together
- Steps 7, time 0 s. Objects: Fire axe. Fair: shown
- Scene: `cam=doorstare fx=thud`
- Hint: The door is very strong. Its feelings are not.
- Report: On the fifth swing it says "ow". Not loudly. It says it the way a person would if they'd been hoping you would stop on your own. You put the axe down. You look for a plaster. You look for a very big plaster.

### 100 The Long Way Round
`longway`

- Path: fire axe ×2, fuse box, flip the breaker marked LIGHTS, use fire axe on wall ×3
- Other ways: touching the wall there also sounds different
- Steps 7, time 0 s. Objects: Fire axe. Fair: shown
- Scene: `fx=hole cam=hollow fade=#4a3426`
- Hint: If a door won't open, there is wall on both sides of it. One bit is thin. X marks it, faintly. Mind the cable.
- Report: You dig through the wall beside the door and come out behind it. There's no chamber. There is soil, some roots, and the back of a door standing in the dirt. You walk all the way round it. From the back there's a light under it.

### 101 Evacuation Drill
`evacuation`

- Path: fire alarm, lift, "Take the lift"
- Steps 3, time 0 s. Objects: none. Fair: shown
- Scene: `cam=lift fx=alarm`
- Hint: Pull the alarm, then do what the sign says.
- Report: Everyone is at the assembly point on the pavement, in the rain, being counted. Accounts, Legal, the canteen. Right at the end of the line, holding a clipboard over its head to keep dry, is something you've never seen before and know at once. It ticks its own name.

### 102 High Water
`highwater`

- Path: fuse box, flip the breaker marked LIFT, fire alarm, wait 61 s
- Steps 3, time 60 s. Objects: none. Fair: shown
- Scene: `fx=flood cam=float fade=#3f86b5`
- Hint: Pull the alarm, then ignore what the sign says. The water needs to have nowhere else to go.
- Report: The sprinklers don't stop. The water lifts the rug, then the chair, then you. Gerald swims out of the top of his tank, does one slow lap of the room he has managed for nineteen years, and heads for the door. For him, it opens.

### 103 Fail-Safe
`failsafe`

- Path: fuse box, flip the breaker marked LIGHTS, flip the breaker marked DOOR MAG
- Steps 3, time 3 s. Objects: none. Fair: nudge
- Scene: `fx=blackout door=dark`
- Hint: Two breakers: what keeps it shut, and what might have let you see it.
- Report: Lights off, magnets off. You'd assumed the lock held it shut. Behind you, you hear it swing open, and something goes past you, close enough to move your sleeve. It presses the lift button. It waits. It says, "Going up?"

### 104 Unlabelled
`unlabelled`

- Path: fuse box, flip the breaker marked LIFT, flip the breaker marked DOOR MAG, flip the red breaker with no label
- Steps 4, time 1 s. Objects: none. Fair: shown
- Scene: `fx=off`
- Hint: One breaker has no label. There is a reason, and you will not get to hear it.
- Report: Everyone wonders what the unlabelled breaker does.

### 105 Eyes Adjusted
`eyesadjusted`

- Path: monitor switch, torch, wait 61 s
- Other ways: the desk's breaker does for the monitor too
- Steps 2, time 60 s. Objects: none. Fair: nudge
- Scene: `fx=darkguards cam=spin`
- Hint: No bulb. No monitor. No torch. Wait for it.
- Report: You stand in the dark until it stops being dark. The room comes up grey and soft and much, much larger than it is with a light on. There are other guards. There are so many, standing quite still. They're all looking at the torch in your hand, hoping you won't.

### 106 Loose Leaf
`freshcoat`

- Path: fuse box, take card in a clip, use punched card: LOAD on card slot, flip the breaker marked LIFT, flip the breaker marked AIR, knobs to B 4, SEND: share out, warmer ×19, wait 65 s
- Steps 26, time 60 s. Objects: Punched card: LOAD. Fair: nudge
- Scene: `fx=melt cam=spin fade=#e9a0ad`
- Hint: The walls have been papered a great many times. See what real heat does to paste. The desk has it all, so take some off the desk.
- Report: At thirty-eight degrees the paste gives up. The paper comes off the walls in sheets, and under it is more paper: the six layers in the works order, then forty that are not, all of it written on, and each time the room is a little bigger than the last one. You end up in a hangar, ankle-deep in other people's handwriting, next to a very small door.

### 107 Cold Storage
`coldstorage`

- Path: fuse box, take card in a clip, use punched card: LOAD on card slot, flip the breaker marked LIFT, knobs to B 3, SEND: share out, colder ×15, wait 65 s
- Steps 21, time 60 s. Objects: Punched card: LOAD. Fair: nudge
- Scene: `fx=frost door=cosy`
- Hint: Metal shrinks when it's unhappy. The fan can do that, if the heating gets nothing better to do and the lift gives up its share.
- Report: Steel shrinks. At five degrees there's a gap round the door you could slide a letter through, and at four there's a gap you could slide a guard through. Inside it's twenty-two degrees and somebody has put a blanket out.

### 108 Stuffy
`stuffy`

- Path: fuse box, flip the breaker marked AIR, sit down, wait 60 s
- Steps 4, time 23 s. Objects: none. Fair: nudge
- Scene: `cam=sleep fade=#2b2430`
- Hint: You hardly notice the ventilation. Try not having any.
- Report: With the fan off the air gets thick and sweet. You sit down for a second. You have the best idea anyone has ever had about the door and you say it out loud so you won't forget. The tape of the room, when they play it, is eleven minutes of you snoring and one voice taking notes.

### 109 Natural Light
`naturallight`

- Path: fire axe ×2, use fire axe on boarded-up window ×3
- Steps 5, time 1 s. Objects: Fire axe. Fair: shown
- Scene: `fx=daylight cam=window fade=#fff6d8`
- Hint: Somebody boarded up a window that can't be there. Get a second opinion, forcefully.
- Report: You put the axe through the boards. Behind the boards is a window. Behind the window is a meadow, in the sun, and a cow, which has clearly been listening to the hammering for years. You've been on the ground floor the whole time.

### 110 Conductivity
`conductivity`

- Path: take mug, kettle, wait 7 s, use mug on kettle, use mug of tea on fuse box
- Other ways: tea or water
- Steps 4, time 8 s. Objects: Mug, Mug of tea. Fair: nudge
- Scene: `fx=spark cam=fall fade=#ffffff`
- Hint: A hot drink, a metal box, a bad idea.
- Report: Tea, meet fuse box. There's a bang, a smell, and a moment in which you and the building are the same circuit. You know every lamp. You know the lift. You know, with total clarity, what's behind the door, and it knows you, and then the breaker does its job.

### 111 Smash and Grab
`looting`

- Path: fire axe ×2, use fire axe on vending machine
- Steps 3, time 1 s. Objects: Fire axe. Fair: nudge
- Scene: `fx=smash cam=sit fade=#e8b25a`
- Hint: You have an axe, it has crisps.
- Report: You're the first person ever to beat the machine. You sit in the glass and eat like a king. On the empty shelf at the back is a small framed photo of you, sitting in the glass, eating like a king.

### 112 Camera Shy
`camerashy`

- Path: take extinguisher, use extinguisher on security camera, wait 85 s
- Steps 2, time 80 s. Objects: Extinguisher. Fair: nudge
- Scene: `fx=visitor cam=camera`
- Hint: Cover the eye in the ceiling, and wait for somebody to notice.
- Report: You foam the camera. An hour later a technician arrives with a cloth and a ladder. She wipes the lens, looks into it, and frowns. "This isn't plugged in," she says. "This has never been plugged in." She looks at the speaker. "So who've you been talking to?"

## Around the Room

### 113 Centrifuge
`dizzy`

- Path: chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin", chair, "Spin"
- Steps 20, time 0 s. Objects: none. Fair: shown
- Scene: `cam=spinfast`
- Hint: It is a swivel chair. You are an adult. Nobody can stop you.
- Report: On the tenth spin you let go of which way is which. When the chair stops there's a door in front of you and a door behind you, and both have a sign, and you'd swear on your life one of them is the lift. You choose confidently.

### 114 Asleep at the Door
`asleep`

- Path: fuse box, flip the breaker marked AIR, monitor switch, sit down, torch
- Steps 6, time 4 s. Objects: none. Fair: nudge
- Scene: `cam=sleep`
- Hint: Comfortable chair. Not one light on, not even the monitor, and nothing humming. Long night.
- Report: You sleep. You dream about a warm pink room with a door in it, and in the dream you're very good at your job. You wake because someone is tucking your coat in round you. The door is closing, softly, so as not to wake you.

### 115 Beanstalk
`beanstalk`

- Path: take mug, kettle, wait 7 s, use mug on kettle, use mug of tea on plant, use mug on kettle, wait 45 s, use mug of tea on plant, use mug on kettle, wait 45 s, use mug of tea on plant, use mug on kettle, enormous plant
- Other ways: tea, water or both
- Steps 10, time 97 s. Objects: Mug, Mug of tea. Fair: nudge
- Scene: `fx=plant cam=ascend fade=#5f8f4e`
- Hint: The plant is thirsty. It is thirsty more than once. Don't rush it.
- Report: Three drinks and it's through the ceiling. You climb. There are eleven floors of offices and the plant has been in all of them: it has a desk on six, and a pension. At the top there's a hatch. It says PLEASE DO NOT CLOSE.

### 116 Performance Review
`review`

- Path: top drawer, take fish food, use fish food on Gerald, wait until 01:01, use fish food on Gerald, wait until 02:01, use fish food on Gerald
- Other ways: any three different hours
- Steps 5, time 223 s. Objects: Fish food. Fair: nudge
- Scene: `fx=fish cam=tank`
- Hint: Find out who is actually in charge, and feed him regularly. Say, three separate hours.
- Report: Three meals, evenly spaced. Gerald comes to the glass. He regards you with one eye and then, for a second opinion, the other. The terminal chimes. APPRAISAL: OUTSTANDING. RECOMMEND FOR TANK.

### 117 Please Open
`pleaseopen`

- Path: rug, hatch: PLEASE OPEN
- Steps 2, time 0 s. Objects: none. Fair: shown
- Scene: `fx=hatch cam=hatch`
- Hint: One of the doors in this room wants to be opened. It's under your feet.
- Report: It asked so nicely. There's a ladder down and a warm draught and a great many voices saying *thank you, thank you, oh thank you* as they climb past. When the last has gone you notice nobody ever hired a guard for this one. You wonder if anyone will be asked why.

### 118 After You
`afteryou`

- Path: torch, mirror ×5
- Steps 6, time 0 s. Objects: none. Fair: nudge
- Scene: `fx=mirror cam=mirror`
- Hint: Look yourself in the eye. Keep doing it. It behaves better in good light.
- Report: Your reflection straightens its collar, looks past you at the room, and seems to come to a decision. It steps to the left. You find that you step to the left as well. It turns off the light and goes home. You wait there, in the glass, for someone to need a shave.

### 119 Statistically Likely
`likely`

- Path: vending machine (dented bit) ×5
- Steps 5, time 0 s. Objects: none. Fair: shown
- Scene: `cam=fall fx=thud`
- Hint: The machine wobbles when you kick it. This is feedback.
- Report: Vending machines kill more people each year than sharks. You've now helped with that. It comes down slowly, like a tired friend. The last thing you see is that it was going to give you the crisps.

### 120 Out of Stock
`outofstock`

- Path: chair, "Check the cushion", coin return, somebody's coat, put it down, use coin on vending machine, vending machine A1, crisps, use coin on vending machine, vending machine A2, chocolate, use coin on vending machine, vending machine B1, sandwich, vending machine F6
- Other ways: no coin needed
- Steps 19, time 2 s. Objects: Coin. Fair: shown
- Scene: `fx=vendslide cam=vend`
- Hint: Someone found a slot on the machine that isn't on the machine. It will only move over once there is less in the way.
- Report: F6. The machine hums, thinks, and rolls aside. Behind it is a perfectly ordinary door marked OPEN, with a bell on it, and the bell rings, and a voice says, "Sorry, love, we're closed."

### 121 Ductwork
`ductwork`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine C3, screwdriver, use screwdriver on air vent, coin return, use coin on vending machine, vending machine D4, can marked SMALL, use can marked SMALL on yourself, air vent
- Other ways: needs two coins
- Steps 14, time 0 s. Objects: Coin, Screwdriver, Can marked SMALL. Fair: shown
- Scene: `cam=vent fade=#6f8fd0`
- Hint: Unscrew it. Then be a more convenient size.
- Report: You crawl for what your knees say is a mile. There's a grille with light behind it. You look down into a bright pink room. A guard sits facing a door. They've got the same mug. You knock on the grille, and they look at the door, and go pale.

### 122 Scale Model
`scalemodel`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine D4, can marked SMALL, use can marked SMALL on yourself, hole in the skirting
- Steps 8, time 0 s. Objects: Coin, Can marked SMALL. Fair: shown
- Scene: `cam=mouse`
- Hint: Something in the skirting board is about your size, if you are about its size.
- Report: In the wall there's a dark room the size of a shoebox, papered with stamps. A mouse in a peaked cap sits at a tiny green screen with its back to a door the size of a playing card. It sees you. It points at the sign. You've never been so sure that somebody was good at their job.

### 123 Underfoot
`underfoot`

- Path: chair, "Check the cushion", use coin on vending machine, vending machine D4, can marked SMALL, use can marked SMALL on yourself, wait until 04:00
- Steps 7, time 462 s. Objects: Coin, Can marked SMALL. Fair: nudge
- Scene: `fx=visitor cam=stomp`
- Hint: It's dangerous to be small when management visits.
- Report: The four o'clock inspection finds no guard at the post. He looks under the desk. He looks behind the plant. He takes one thoughtful step back. In his report, under Condition of Floor, he writes: "sticky".

### 124 Lunch Break
`lunchbreak`

- Path: chair, "Check the cushion", coin return, somebody's coat, put it down, use coin on vending machine, vending machine A1, crisps, use coin on vending machine, vending machine A2, chocolate, use coin on vending machine, vending machine B1, sandwich, use crisps on yourself, use chocolate on yourself, use sandwich on yourself
- Other ways: any three of crisps, chocolate, sandwich and pizza
- Steps 20, time 2 s. Objects: Coin, Crisps, Chocolate, Sandwich. Fair: nudge
- Scene: `cam=doorstare fx=thud`
- Hint: You're entitled to a break. Take all of it.
- Report: You've eaten three separate meals in front of it. You didn't offer once. From behind the door there's a long, low rumble. All night you'd taken that noise for machinery.

### 125 Fifth Cup
`fifthcup`

- Path: take mug, kettle, wait 7 s, use mug on kettle, use mug of tea on yourself, use mug on kettle, use mug of tea on yourself, use mug on kettle, use mug of tea on yourself, use mug on kettle, use mug of tea on yourself, use mug on kettle, use mug of tea on yourself
- Steps 12, time 8 s. Objects: Mug, Mug of tea. Fair: nudge
- Scene: `fx=shake door=colours enter=true`
- Hint: Kettle. Mug. Repeat until something gives.
- Report: After the fifth tea you can hear colours and the clock has stopped being polite. You're vibrating at roughly the same speed as the door. It would be silly not to walk through it. You're out the other side before you remember to be solid.

### 126 Hide and Seek
`hideseek`

- Path: turn locker wheel 1 ×3, turn locker wheel 3 ×4, locker, wait 90 s
- Steps 8, time 60 s. Objects: none. Fair: shown
- Scene: `fx=locker fade=#0b0d0c`
- Hint: The locker is roomy. Stay in it.
- Report: After an hour someone on the speaker says "...ninety-nine, a hundred." After two, you hear them looking. After three, you hear them give up. It's cosy in here. There are eleven other guards in here. Nobody has ever been found.

### 127 Duet
`duet`

- Path: bottom drawer ×4, take rubber duck, use rubber duck on yourself ×12
- Other ways: at yourself, at the door or at the cat flap
- Steps 17, time 1 s. Objects: Rubber duck. Fair: nudge
- Scene: `cam=doorstare fade=#f2c230`
- Hint: The bottom drawer sticks. What's in it squeaks. Don't stop.
- Report: You squeak. There's a silence. And from the far side of forty centimetres of steel, slightly flat, comes a squeak. You look at the duck. You look at the door. You have so much to tell each other.

### 128 On Its Edge
`onitsedge`

- Path: chair, "Check the cushion", use coin on yourself, wait 2 s, use coin on yourself, wait 2 s, use coin on yourself
- Steps 5, time 6 s. Objects: Coin. Fair: shown
- Scene: `fx=coin cam=step fade=#c9a24b`
- Hint: Can't decide? You have change.
- Report: Heads you open it, tails you don't. It comes down on its edge and stays there. You wait for it to fall. You're still waiting. The door is, as far as anyone can say, both.

### 129 Every Single Rule
`everyrule`

- Path: safety cage, red button ×2, intercom, "What are you?", Gerald, "Tap the glass", rug, chair, "Spin", warmer, telephone 5550188, "Hang up", the door, chair, "Check the cushion", use coin on vending machine, vending machine A1, crisps, use crisps on letterbox, keypad 0000
- Other ways: any code or any other way of opening the door, once rules 2 to 10 are broken
- Steps 32, time 1 s. Objects: Coin, Crisps. Fair: shown
- Scene: `door=checklist fx=confetti`
- Hint: Read the rules in the handbook. Break two to ten. Save the first for last.
- Report: You talked to it, fed it and knocked. You moved the rug and spun in the chair. You rang someone. And then, with the other nine lying in pieces around you, you did number one. Inside the back cover of the handbook, where nobody ever looks, it says: WELL DONE. IT WAS A CHECKLIST.

## The Console

### 130 Lit Up Like A Building
`allon`

- Path: take something taped under the desk, use punched card: TEST on card slot, knobs to A 2, B 7, C 4, desk isolator, hinged plate, desk isolator, light every lamp button
- Steps 55, time 1 s. Objects: Punched card: TEST. Fair: nudge
- Scene: `cam=console fx=matrix fade=#0b0d0c`
- Hint: Forty-nine small lamps. Don't leave any of them out. Then have a look at them on the big screen, if it's fit to look at.
- Report: Forty-nine lamps, all lit. Eleven floors up, in the rain, a woman waiting for the night bus watches forty-nine windows come on in a building that has been dark since 1961. There is somebody standing at every one of them. When the bus comes she doesn't get on.

### 131 Draughtsman
`drawadoor`

- Path: take something taped under the desk, use punched card: TEST on card slot, knobs to A 2, B 7, C 4, desk isolator, hinged plate, desk isolator, draw a door on the lamp buttons, wait 2 s, SEND: show lamps
- Other ways: one exact picture out of 2^49; nothing in the room shows it
- Steps 23, time 4 s. Objects: Punched card: TEST. Fair: none
- Scene: `door=lampdoor fx=matrix`
- Hint: Forty-nine lamps is enough to draw with. Give it a handle. It's only a drawing until it is sent somewhere.
- Report: You draw a door in lamps, with a handle, because a door ought to have one. Behind you, the big one copies it. The way in is seven lamps wide, which is about the width of your hand, and you fit. It's better not to look down while you're fitting.

### 132 It Smiled First
`smile`

- Path: take something taped under the desk, use punched card: TEST on card slot, knobs to A 2, B 7, C 4, channel knob (channel 1), desk isolator, hinged plate, desk isolator, draw a smile on the lamp buttons
- Other ways: one exact picture out of 2^49; nothing in the room shows it
- Steps 18, time 1 s. Objects: Punched card: TEST. Fair: none
- Scene: `door=grin fx=matrix`
- Hint: Give the lamps a face. A friendly one. See that the door can see it.
- Report: Four lamps for the eyes and seven for the mouth. The desk smiles at you, and you smile back, because you were brought up properly. Behind you there's a long wet creak, as of something large trying out the same shape. It hasn't got the eyes right yet. It has got a great deal of the mouth.

### 133 X
`xmarks`

- Path: take something taped under the desk, use punched card: TEST on card slot, knobs to A 2, B 7, C 4, desk isolator, hinged plate, desk isolator, draw a cross on the lamp buttons
- Other ways: the only picture people try unasked
- Steps 19, time 1 s. Objects: Punched card: TEST. Fair: luck
- Scene: `cam=cctv fx=xmark fade=#0b0d0c`
- Hint: Corner to corner, then corner to corner. It can only mark a spot on a picture that stands still.
- Report: Corner to corner, both ways. On the monitor there's now a cross on the floor of the room, drawn in light, and you're standing in the middle of it. You take a step to the left. So does the cross. Somewhere a long way up, something very heavy stops swinging.

### 134 Good Pupil
`goodpupil`

- Path: switch the radio on, tune to 89.1, wait 2 s, switch the radio on, repeat the whole tune on the coloured buttons
- Steps 31, time 25 s. Objects: none. Fair: shown
- Scene: `door=choir fx=notes`
- Hint: Four coloured buttons. It plays, you play it back. There are six rounds, and it is marking you.
- Report: It taught you a tune, one note at a time, and you gave it back without a mistake. On the last note there is somebody humming with you, a little flat, from the other side of forty centimetres of steel. The door opens, the way a person leans in to hear better. It would like you to do it again, from the beginning, for the others.

### 135 Not What It Played
`simondidnt`

- Path: switch the radio on, tune to 89.1, wait 2 s, switch the radio on, start the tune, then get it wrong ×3
- Steps 9, time 7 s. Objects: none. Fair: shown
- Scene: `cam=console fx=puppet`
- Hint: Four coloured buttons and a tune. Get it wrong. Keep getting it wrong.
- Report: Three wrong. The desk doesn't buzz this time. The green button goes down by itself, and your left arm goes up. Red is the other arm. It has wanted somebody to practise on for years, and it is a good deal better at this than you were.

### 136 Three, Two, One
`liftoff`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, keypad 1987, set the year to 1964, keypad 9361, telephone 250, "O-7.", wait 25 s, take parcel (in the lift), take red keycard, use black punched card on card slot (Punched card: FILE), use red keycard on card slot (Black punched card), keypad 8162, line selector (OUT): WORKS, flip the breaker marked LIFT, SEND: release, turn the keys in the order 3 2 1
- Steps 38, time 27 s. Objects: Punched card: FILE, Black punched card, Red keycard. Fair: nudge
- Scene: `cam=window fx=liftoff fade=#0b0d0c`
- Hint: Three keys with numbers on. Count the way people count when something is about to leave. Somebody locked them in 1964, and Stores still has the card.
- Report: Three, two, one. The floor pushes up against your shoes and goes on pushing. The boards drop off the window, and in the window is the night, and the ground, which is leaving. They told you that you were eleven floors under it. The room was never under anything. It was waiting for somebody to count.

### 137 This Is A Drill
`drill`

- Path: fire alarm, wait 2 s, turn the keys in the order 3 1 2
- Steps 4, time 3 s. Objects: none. Fair: shown
- Scene: `cam=turn fx=drill`
- Hint: Three keys with numbers on. Take the last one first, then carry on as normal. It isn't a drill until something rings.
- Report: A bell rings, not urgently. This is a drill, says a voice, and you hear them all get up: chairs, coats, a cough, several hundred feet going past in good order. It takes eleven minutes. There's nobody on this floor but you. There has never been anybody on this floor but you. One of them has dropped a glove.

### 138 Before The Hole
`bedrock`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, flip the breaker marked LIFT, keypad 1987, set the year to 1900, wait 1 s, SEND: amend
- Steps 27, time 3 s. Objects: Punched card: FILE. Fair: nudge
- Scene: `fx=blackout cam=fall fade=#1b1a19`
- Hint: The year on the desk goes down until there isn't any more down. The files say what there wasn't yet.
- Report: It's 1900 and nobody has dug the hole yet. Where the room is going to be there is rock, and it wasn't expecting you. For about a second there is a gap in it the shape of a guard. Sixty-one years later a drill breaks through into a small hollow with its arms up, and the foreman says it'll save them a morning.

### 139 Delivery
`delivery`

- Path: take pen, portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, keypad 1987, set the year to 1960, wait 1 s, SEND: amend
- Steps 18, time 3 s. Objects: Punched card: FILE. Fair: nudge
- Scene: `door=delivery fx=trolley`
- Hint: The plaque went up in 1961 and says the door was already there. Somebody never signed for it.
- Report: It's 1960 and the doorway is only a doorway. Four men come out of the lift with the door between them, upright, in blankets, walking in step so that it doesn't swing. "Mind," says the one in front. "It's asleep." There's a docket for you to sign. Under COLLECTED FROM, somebody has written: here.

### 140 Rolled Over
`rolledover`

- Path: wall clock, "Take the battery", portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, keypad 1987, set the year to 2000, wait 1 s, SEND: amend
- Other ways: 1999 says something first
- Steps 17, time 3 s. Objects: Punched card: FILE. Fair: nudge
- Scene: `fx=off cam=fall fade=#0b0d0c`
- Hint: There's a year that all the computers were afraid of. Two clocks in the room disagree about it. Settle that, and tell the files.
- Report: The counter goes from 99 to 00, and everything that keeps time gives up at once: the clock, the lift, the pips on the radio. Then your watch. Then the thing in your chest that had been doing it all these years without being asked. In the quiet you hear the door stop counting too. You hadn't known it was counting.

### 141 Hello From Here
`yourtime`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, keypad 1987, set the year on your computer's calendar, wait 1 s, SEND: amend, type the time on your computer's clock on the keypad
- Steps 19, time 3 s. Objects: Punched card: FILE. Fair: nudge
- Scene: `cam=cctv fx=reader`
- Hint: Every year on the counter is somewhere. Try the one you're in. No. You. The file will want to know what time it is there.
- Report: The counter stops at the year it really is. The monitor clears, and on it is a person at a screen, lit from the front, leaning in a little to read. They've got as far as this sentence. There's a door behind them, and they haven't looked at it for a while.

### 142 Please Do Not Touch The Guard
`museumpiece`

- Path: portrait of the Founder, dial 8, dial 15, dial 61, take punched card, use punched card: FILE on card slot, keypad 1987, set the year to 2099, wait 1 s, SEND: amend, sit down
- Steps 26, time 3 s. Objects: Punched card: FILE. Fair: nudge
- Scene: `cam=museum fade=#f3efe2`
- Hint: Wind the year on as far as it goes, put it in the files, and hold still for the visitors.
- Report: It's 2099. There's a rope across the room, and a card on a stand: NIGHT GUARD, 1987. STILL WORKING. Thirty children in yellow hats look at you, and then at your shoes. One of them asks what's behind the door, and the teacher reads the card again and says it doesn't say.

### 143 We Did Say
`wesaid`

- Path: chair, pick cushion, use coin on screwed-down plate, lid with a note: DON'T, green button ×4
- Other ways: in any order
- Steps 8, time 2 s. Objects: Coin. Fair: shown
- Scene: `cam=console fx=blackout`
- Hint: Somebody taped a note to a lid. Lift the lid. Be thorough.
- Report: The fourth button goes in and the note comes off the lid. There's more of it on the back, in smaller writing: DON'T PRESS ALL FOUR. THREE IS FINE. THREE WOULD HAVE BEEN LOVELY. None of them has come back up. Under the desk, something that one of them was holding shut isn't.

### 144 It Blinked First
`blinkfirst`

- Path: monitor switch, torch, wait 3 s, torch, monitor switch, two steel leaves, steel shutter, wait 41 s
- Steps 6, time 43 s. Objects: none. Fair: nudge
- Scene: `cam=console fx=eye`
- Hint: There's a steel shutter on the desk and it's covering something. Uncover it, and be more patient than it is.
- Report: It blinks first. It takes its time about it: one lid comes down, then another behind that, then one from the side. You've won. There isn't a prize. There's a polite double tap on the underside of the desk, which you take to mean best of three, and later best of five, and later you stop asking.

### 145 From The Top
`resetting`

- Path: keypad 8001, keypad 8002, keypad 8003, wait 3 s, small plate, RESET lever ×3
- Steps 16, time 3 s. Objects: none. Fair: nudge
- Scene: `cam=lift fx=reset fade=#c9a24b`
- Hint: The lever puts the desk back the way it was. It was only ever tested twice.
- Report: The third pull puts everything back where it started: the year, the lamps, the tea, the lift. The lift opens. Somebody in new shoes gets out and looks round for whoever's in charge. "Welcome to your first shift," says the speaker. It's your voice, and you can't find the button that lets go of it.

### 146 Don't Turn Round
`behindme`

- Path: channel knob (channel 1), sit down, wait until 02:30, chair, look at lift, wait 1 s, wait 57 s
- Other ways: only for a guard who has touched the monitor; from 02:30
- Steps 4, time 102 s. Objects: none. Fair: nudge
- Scene: `cam=cctv fx=behind fade=#0b0d0c`
- Hint: Use the monitor. After half past two there's somebody on it who wasn't there before. Then take your eyes off them.
- Report: It isn't by the door any more. It isn't on the monitor at all, and you look carefully, in the corners, under the shelf, behind the back of your own head. It's a very clear picture. You can see the exact moment when your hair moves.

### 147 Out Of Sight
`offscreen`

- Path: channel knob (channel 1), sit down, wait until 02:30, chair, look at lift, wait 1 s, monitor switch, wait 31 s
- Other ways: the switch or the desk's breaker
- Steps 5, time 77 s. Objects: none. Fair: nudge
- Scene: `cam=cctv fx=reflection fade=#0b0d0c`
- Hint: There's somebody on the monitor. Turn it off, and leave it off. That ought to do it.
- Report: It was only ever on the monitor. So you switched the monitor off, which was clever, and stood there being pleased about it for half a minute. A thing that only exists on a screen still has to be somewhere when the screen goes dark. In the black glass you can see your own face, and another one next to it, which has just worked it out as well.

### 148 Signal
`signal`

- Path: look at the door, switch the torch on and off, 9 clicks, flash as many times as the light under the door did
- Other ways: nothing in the room suggests nine flashes
- Steps 10, time 7 s. Objects: none. Fair: none
- Scene: `cam=doorstare fx=signal`
- Hint: You have a torch and the torch has a button. The door has a gap under it. Keep looking at it, and be quick. If it answers, give it its answer back.
- Report: You flash the torch at the door, on and off, nine times. There's a gap under it about as deep as a finger, and after a moment there's a light in the gap: on and off, nine times, at exactly your speed. Then once more. That one wasn't an answer.

## Outside the Room

### 149 Good Instincts
`instincts`

- Path: choose Go home on the main menu
- Steps 1, time -21 s. Objects: none. Fair: shown
- Scene: `title=true`
- Hint: It says so right there on the title screen.
- Report: You read the sign, and you went home. Nobody has ever completed the game so thoroughly.

### 150 Statue
`statue`

- Path: look at lift, wait 121 s
- Steps 0, time 99 s. Objects: none. Fair: nudge
- Scene: `cam=statue`
- Hint: Go and make a cup of tea. A real one. Don't pause.
- Report: You haven't moved in two minutes. Dust is interested in you. In the morning they hang a coat on you, and by spring there's a small brass sign at your feet: GUARD, 1987. MIXED MEDIA.

### 151 You Looked Away
`lookedaway`

- Path: look at the door, leave the game's window for 25 s
- Steps 1, time 0 s. Objects: none. Fair: nudge
- Scene: `door=dark fx=footprints`
- Hint: This only works if you are guarding. Look at the door, then go and look at something else for a bit.
- Report: You went to another window. It's all right. Everyone does. But you had one job, and it was to watch it, and the door is open now, and there are wet footprints going past your chair, toward the glass, toward the side you're on.

### 152 Do Not Quit
`donotquit`

- Path: pause and hand in your notice
- Steps 1, time 0 s. Objects: none. Fair: shown
- Scene: `cam=lift`
- Hint: There is a word on the pause menu that means two things.
- Report: You pressed the button that said Quit. The Company accepts. Your chair is wheeled away. This isn't the menu, it is Personnel, and they would like the lanyard back.

### 153 Round the Back
`cheater`

- Path: up up down down left right left right B A
- Steps 1, time 0 s. Objects: none. Fair: outside
- Scene: `door=devgrid`
- Hint: Ten keys, in an order your thumbs once knew.
- Report: The walls flicker and for a moment you can see how it's all held up: grey boxes, grid lines, a floor that stops. Behind the door there's a note from whoever built this. *You weren't supposed to come round the back. Hello, though.*

### 154 Didn't Even Take Your Coat Off
`coat`

- Path: be quick, within 20 s of starting, keypad 0000
- Other ways: any way of opening the door in the first twenty seconds
- Steps 4, time 1 s. Objects: none. Fair: nudge
- Scene: `door=record`
- Hint: You know the codes by heart now. How fast are your hands?
- Report: The lift hadn't closed behind you. Control was still saying "welcome". The door is open, the job is over, and your predecessor's chair is still warm. A new record, by some margin. The record was also yours.

### 155 Creature of Habit
`habit`

- Path: pause and hand in your notice, start another shift, wait 21 s, pause and hand in your notice, start another shift, wait 21 s, pause and hand in your notice
- Other ways: any ending, three times running
- Steps 5, time 42 s. Objects: none. Fair: nudge
- Scene: `cam=doorstare fade=#e9a0ad`
- Hint: Find an ending you like. Really commit to it.
- Report: That is three times running that you've ended it the same way. The door has begun to leave it out for you, like a favourite cup. "The usual?" it says.

### 156 Nothing Left To Open
`nothingleft`

- Path: find every other ending, start a shift, open the door
- Other ways: needs the other 155
- Steps 2, time 21 s. Objects: none. Fair: shown
- Scene: `door=final enter=true`
- Hint: Find every other ending. Then come to work once more.
- Report: It's ajar. It's been ajar since you came in. You've been everywhere it goes. So you go through, and there's a small pink room, warm, wet paint, a brush, a blank sign and a chair facing the way you came. You think for a while about who might come down in that lift. Then you pick up the brush and write the only thing that ever got anyone to look.
