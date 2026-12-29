// Every ending in the game. Order here = number on the incident report.
// scene: how the view stages it (see src/view/stage.js). hint: shown when the player spends a hint.
const E = [];
const drawer = (name, blurb) => (id, title, text, hint, scene) =>
  E.push({ id, drawer: name, blurb, title, text, hint, scene });

/* ------------------------------------------------------------------ */
const shift = drawer('The Shift', 'Turning up, clocking in, going home.');

shift('notforme', 'Not For Me',
  'You were a guard for about as long as it takes to boil an egg. The lift goes up. Behind you, very faintly, something that had been holding its breath stops holding it.',
  'The lift works in both directions. So do new jobs.', { cam: 'lift' });
shift('abandoned', 'Abandoned Post',
  'You leave the door by itself. It has never been by itself before. By the time the lift reaches the lobby, it has already started to wonder what else it could be.',
  'Stay a while. Then don\'t.', { cam: 'lift' });
shift('exemplary', 'Exemplary',
  'You touched nothing. You opened nothing. You sat in a pink room for six hours and at no point did you become interesting. The Company has never had one of you before and is not certain it wants another.',
  'Clock in. Break no rules, press nothing, leave the door alone, and go home at six.', { cam: 'lift', fade: '#f3efe2' });
shift('endofshift', 'End of Shift',
  'Six o\'clock. The door is closed, which is the job. Everything else that happened down here is between you, the room and whoever reads the camera footage.',
  'Just get to 06:00 and take the lift. Nobody said you had to behave.', { cam: 'lift' });
shift('unpaid', 'Unpaid',
  'Payroll has no record of you. There is no card with your name punched at midnight, so nobody guarded the door last night. Payroll would like to know who the hell was in there, then.',
  'Work the whole shift. Skip the paperwork by the lift.', { cam: 'lift' });
shift('overtime', 'Overtime',
  'Your relief waits in the lift until seven, then eight. You wave them off. You have a system now. You have a chair. In the photograph they take for your fortieth year, the door is slightly out of focus, as if it moved.',
  'Six o\'clock is a suggestion. Stay put.', { cam: 'sit', fade: '#e9a0ad' });
shift('letgo', 'Let Go',
  'Three strikes. Control reads you the full list, including one you had hoped the camera missed. Two men carry you to the lift by your elbows. The door looks, if anything, sorry to see you leave.',
  'Damage enough Company property while the camera is watching.', { cam: 'lift', fx: 'alarm' });
shift('promotion', 'Promotion',
  'The red card goes to a floor that isn\'t on the panel. There is a desk with a microphone, a screen showing a pink room, and a note: SAY AS LITTLE AS POSSIBLE. On the screen, the lift opens and somebody new steps out. "Welcome," you say, "to your first shift."',
  'Management keeps its keycard somewhere with a dial on it.', { cam: 'lift', fade: '#c9a24b' });
shift('betweenfloors', 'Between Floors',
  'You kill the lift, then take an axe to its doors. Behind them is a shaft, a ladder, and forty years of guards who also did not want to use the phone. They budge up to make room.',
  'The lift is only a lift while it has power. Then it is two doors and a hole.', { cam: 'fall', fade: '#0b0d0c' });
shift('stolecat', 'Gross Misconduct (Cat)',
  'You walk out with the cat under your coat. Nobody stops you. The cat was the only thing on the other side of that door that anyone had ever been able to describe, and now it lives on your radiator.',
  'Something small lives behind the door and it is hungry. Do not go home alone.', { cam: 'lift', fade: '#e8b25a' });
shift('stolefish', 'Regional Has Left The Building',
  'You carry Gerald through the lobby in a mug. Every guard on the way stands up. By morning the Company has no Regional Manager and the river has one it did not ask for.',
  'The mug holds about three hundred millilitres of anything.', { cam: 'lift', fade: '#3f86b5' });
shift('fasthands', 'Fast Hands',
  'You wind the clock round to six and the lift opens at once. Your relief is in there, half dressed, holding toast. "Already?" they say. Nobody ever checks it against anything else. They never have.',
  'Who decides when it is six o\'clock? Reach up.', { cam: 'lift' });
shift('longestshift', 'The Longest Shift',
  'With no battery in the clock it stays the time it is. You sit. Nothing gets later. You are not hungry or tired or older. You think it has been a while, but you have no way of proving it.',
  'Take what makes the time pass, then try to pass the time.', { cam: 'sit', fade: '#d98a99' });

/* ------------------------------------------------------------------ */
const code = drawer('The Keypad', 'It is less a lock than an address book.');

code('factory', 'Factory Settings',
  'Nobody ever changed it. The door swings open on polystyrene, cable ties and a second door, still in its wrapping, with a leaflet taped on: CONGRATULATIONS ON YOUR NEW DOOR. Whatever this was meant to contain has never been delivered.',
  'There is a manual in the desk. Somebody never read it.', { door: 'boxes' });
code('audit', 'Security Audit',
  'There is a man in there on a folding chair with a clipboard. He has been waiting eleven years for somebody to try one-two-three-four. "I had a whole speech," he says, and starts to cry.',
  'No one would be that stupid. IT sent an email about it.', { door: 'audit' });
code('ribbon', 'Ribbon-Cutting',
  'The opening ceremony never finished. They are all still in there in good suits, holding their applause, with the scissors a centimetre from the ribbon. Sixty-odd years of smiling. One of them moves only her eyes, and looks at the sandwiches, and then at you: don\'t.',
  'The plaque remembers a year.', { door: 'party' });
code('geraldsroom', 'Birthday Boy',
  'The water stands up in the doorway like a wall and does not fall. Behind it is a very large, very well-kept office for something with fins. The chair is enormous. There is a mug: WORLD\'S OKAYEST BOSS.',
  'Someone in this room has a birthday, and his own tank.', { door: 'water' });
code('personal', 'Personal Effects',
  'It opens on the bedroom you had when you were nine. The bed is made. Your school bag is where you dropped it. Someone has been dusting. They filed all of this under your number long before you applied.',
  'You are wearing a four-digit number.', { door: 'bedroom' });
code('tomorrow', 'Tomorrow Morning',
  'It is six o\'clock in there. You can see yourself signing out, laughing at something the relief said. You look rested. You also look straight at the open door, put a finger to your lips, and shut it from the other side.',
  'What time does the shift end? Try telling the door.', { door: 'morning' });
code('hell', 'Upside Down',
  'Reception is carpeted. A woman with very good nails asks if you have an appointment, sees that you came in through the guard\'s entrance, and says "Oh, you\'re staff," with what you will later understand was pity.',
  'Lift the memo on the noticeboard. Then stand on your head.', { door: 'hell' });
code('wronggame', 'Wrong Game',
  'It works, because it always works. Behind the door is a vent, a stack of crates, a flashlight, and a dead scientist with an audio log about how the code is always the same. None of this belongs here. You close it again, embarrassed for everybody.',
  'Someone scratched a tip inside the air vent. It has worked for them before.', { door: 'vent' });
code('counting', 'Somebody Was Counting',
  'You knock its own rhythm back at it, in numbers. The room behind is bare and its walls are covered in tally marks, floor to ceiling: every knock it ever made that no one answered. The last one is circled. It was tonight.',
  'At two in the morning, listen. Then write down what you heard.', { door: 'tally' });
code('reunion', 'The Reunion',
  'Four chairs in a circle, four guards, a fifth chair. They look up. They had each been given one digit so none of them could ever do it alone, and each of them wrote it on a wall in case. "Nine, three, six, one," says the oldest, checking you off. "Took your time."',
  'Four guards came before you. Each left one number where only the right light would find it. They were careful to say who came first.', { door: 'guards' });
code('zerodays', 'Zero Days',
  'Behind the door is a man on a stepladder with a box of number tiles. He sighs, reaches through past you to the board on the wall, and turns it to 0000. "Every time," he says. "Every single time somebody gets to about eight thousand."',
  'The Company is very proud of a number and has hung it on the wall.', { door: 'ladder' });
code('punctual', 'Punctual',
  'You gave it the time. Not the time down here: the time where you actually are, in the room with the screen in it. The door opens politely, the way you would for someone you had been watching for a while and were glad to finally be introduced to.',
  'The door doesn\'t keep the clock on the wall. It keeps yours. The real one, near you, now.', { door: 'clocks' });
code('rollover', 'Rollover',
  'The keypad adds one to 9999 and runs out of digits. The door opens on the smallest number there is. It\'s not dark or bright in there. You try to count the walls and get none, and then you try to count yourself.',
  'The manual says never to enter the maximum value.', { door: 'void' });
code('numberslady', 'The Numbers',
  'It is a radio booth. A tired woman leans into a microphone: "Six. Two. Zero. Nine." She sees you, takes her headphones off and hangs them round your neck. "Finally," she says. "It was only ever a job advert."',
  'Somewhere above ninety-seven megahertz a woman is reading out your future.', { door: 'booth' });
code('bruteforce', 'Brute Force',
  'After the tenth wrong code the keypad rearranges its keys to spell PLEASE STOP. The door unlocks, swings open two centimetres, says "Honestly," in a voice like a filing cabinet, and slams so hard you both have to sit down.',
  'There are only ten thousand combinations. Get ten of them wrong.', { door: 'slam' });
code('everynumber', 'Every Number At Once',
  'You pour your drink into the keypad. It presses everything. The door opens on every room it has: the beach, the bathroom, the fire, the birthday, stacked in one frame and flickering. You see at least two that you were hoping to find and cannot get back to.',
  'The keypad is not rated for hot drinks.', { door: 'flicker' });

/* ------------------------------------------------------------------ */
const lock = drawer('The Locks', 'Three lamps, a wheel, and some less official ways in.');

lock('smallerdoor', 'A Smaller Door',
  'With only the code, the wheel gives you this: another door, about two thirds the size, with its own little keypad and its own little sign. You find its code on the first try. There is another door behind that one. You\'ll be able to do this for a while, but not forever. You\'re not getting any smaller.',
  'Prints show under the right light. The brightest was pressed first. Then turn the wheel.', { door: 'nested' });
lock('mops', 'The Old-Fashioned Way',
  'With only the key, it\'s a broom cupboard. Mop, bucket, half a tin of pink paint. On the back of the door someone has written DO NOT OPEN: MOPS FALL OUT. The mops fall out.',
  'Gerald is sitting on a key. Be nice to him first. Then turn the wheel.', { door: 'mops' });
lock('wetpaint', 'More Wall',
  'With only the pattern, the door opens on a wall. Same pink. You press your hand to it and it comes away wet, and there is already a handprint next to yours, the same size, drying.',
  'Someone will trade you a shape for a friendship. Use only the shape, and turn the wheel.', { door: 'pinkwall' });
lock('behindyou', 'Behind You',
  'Code and key. The door opens on a pink room, seen from its door. There is a guard with their back to you, looking through an open doorway at a guard with their back to them. You raise your hand to tap the shoulder. You feel a hand settle on yours.',
  'Two lamps: the one for numbers and the one for metal.', { door: 'selfroom' });
lock('signage', 'Signage',
  'Code and pattern. It is a stockroom, floor to ceiling, and everything in it is a sign that says DO NOT OPEN. There are thousands. According to the inventory sheet they are for the other doors.',
  'Two lamps: the one for numbers and the one for shapes.', { door: 'signs' });
lock('breathesin', 'It Breathes In',
  'Key and pattern. Warm air comes out. It smells of pennies and rain. The floor in there is soft and slopes gently down, and a row of white things at the edge, which you had taken for a skirting board, lifts to let you by.',
  'Two lamps: the one for metal and the one for shapes. Not the numbers. The numbers were keeping it asleep.', { door: 'mouth' });
lock('stillwarm', 'Still Warm',
  'All three lamps, and the wheel turns like it was oiled this morning. It opens on a guard room just like yours, but blue. The chair is still turning. The tea is still warm. On the inside of the door, facing them, is a sign: DO NOT OPEN. You\'ve just done the one thing they were hired to stop.',
  'All three lamps. No appointment.', { door: 'blueempty' });
lock('bothsides', 'Both Sides',
  'You turn when they knock. The door opens from both sides at once, which nobody had ever tried, and there is nothing in between: just a frame, and a guard in a blue room holding a mug, exactly as frightened as you. "So it was only ever us," one of you says. You leave it open. It turns out that was the only thing wrong with it.',
  'Answer every letter kindly. Trade your half for theirs. At five, wait for the knock.', { door: 'bluemeet' });
lock('upperbody', 'Upper Body Strength',
  'You heave on a locked wheel until it comes off in your hands. The door has not moved. You are now holding the only thing that could ever have opened it. From inside, slow applause.',
  'The wheel does not turn when it is locked. Insist.', { cam: 'fall', fx: 'thud' });
lock('wrongkey', 'Wrong Key',
  'The little drawer key goes in beautifully and then stops being a key. Half of it is in the lock for ever. The Company is delighted: nobody can open the door now. They give you a certificate and seal up the lift.',
  'A small key in a large keyhole.', { fx: 'snap', cam: 'step', fade: '#c9a24b' });
lock('spareKey', 'Under the Mat',
  'Of course it was. It opens on a hallway: coats, a bowl of keys, a light left on. It smells of toast. "You\'re late," someone calls from the kitchen, not crossly. You wipe your feet. It is, after all, what the mat is for.',
  'Where does anyone keep the spare?', { door: 'hallway' });
lock('unhinged', 'Unhinged',
  'You take out the last hinge pin and the door leans, thinks about it, and falls flat on top of you. You are standing exactly where the letterbox lands. Not a scratch. Behind it, where the door was, there is a door.',
  'A door is just a wall held up by three pins.', { fx: 'doorfall', door: 'nested', fade: '#f3efe2' });
lock('naproom', 'Do Not Disturb',
  'Zed. Rows and rows of beds with a guard tucked up in each, breathing in time. One bed is empty and turned down. The card on the pillow has your number on it and the words YOU\'VE EARNED IT.',
  'There is a poster about sleeping on duty. It sleeps in a very particular shape.', { door: 'beds' });
lock('itsyou', 'It\'s U',
  'You draw the letter and the door opens on you. It isn\'t a mirror: the other one is half a second slow. You lift your hand. So does it. You put yours down. It keeps its hand up. It would like to ask you something.',
  'The mirror has an answer written on it in the wrong sort of ink.', { door: 'mirror' });
lock('inward', 'Inward',
  'A corridor that turns left, and left, and left, and gets a little shorter each time. You walk it, then stoop, then crawl. At the middle there is a light and a door the size of a stamp. It says DO NOT OPEN. You\'d need tweezers.',
  'Someone in the locked drawer doodles in circles.', { door: 'spiral' });
lock('planetarium', 'Planetarium',
  'The door opens on the actual sky. No floor. The stars from the ceiling are in there, full size, in the same crooked kite. One of the stars notices you. You hear it get to its feet.',
  'Turn off the lights and look up. Somebody couldn\'t sleep either.', { door: 'stars' });
lock('miso', 'Miso\'s Room',
  'It\'s a warm little room with forty-one cats in it, all of them called Miso. They look up with mild annoyance. It was never the door they minded you opening. It was the draught.',
  'Whose name is on the cat flap? Draw how it starts.', { door: 'cats' });
lock('smallest', 'The Smallest Possible Secret',
  'You press one dot and lift your finger. The door opens, one time, exactly wide enough for one word to get out. It was a good one. You\'ll spend the rest of your life nearly remembering it.',
  'What is the least you can draw?', { door: 'dot' });

/* ------------------------------------------------------------------ */
const button = drawer('The Buttons', 'One is red. The others are worse because they are hidden.');

button('softboiled', 'Soft-Boiled',
  'Three. Two. One. A bell rings. A hatch opens in the pedestal and delivers two perfect eggs. The red button is a kitchen timer. It was always a kitchen timer. Someone put a cover on it because people kept ruining the eggs.',
  'You started something. Let it finish.', { fx: 'eggs', cam: 'pedestal' });
button('showingoff', 'Showing Off',
  'You stop it with less than three seconds on the clock, for no reason, with nobody watching. Except that the lift is open and the entire bomb disposal unit is standing in it, holding a cake that says SORRY.',
  'Stop the countdown. But make it look good.', { fx: 'confetti', cam: 'turn' });
button('paused', 'Paused Indefinitely',
  'You cut the power and the number stops. It\'s been stopped ever since. They\'ve built a small museum round it. Schoolchildren come. Nobody is allowed near the fuse box, and there is a guard on that now, too.',
  'A countdown needs electricity.', { fx: 'blackout', cam: 'step', fade: '#0b0d0c' });
button('notmyproblem', 'Somebody Else\'s Problem',
  'You press it, and then you get in the lift. The doors close on the number 31. Up in the lobby you hold the door for the new starter coming the other way. "Anything I should know?" they ask. "It\'s all in the handbook," you say.',
  'Start the countdown. Go home.', { cam: 'lift', fx: 'alarm' });
button('compulsion', 'Compulsion',
  'Somewhere around the twentieth press it stops being about the button. On the twenty-fifth it comes loose and rolls away under the desk. You feel nothing. You press the hole.',
  'Again. Again. Again.', { cam: 'pedestal', fade: '#c1121f' });
button('deadman', 'Dead Man\'s Switch',
  'You press it down and don\'t let go. Nothing happens. Gradually you work out that nothing is happening *because* you\'re not letting go. They bring you meals. They are very kind about it. Your arm is in the brochure.',
  'Pressing it is one thing. What about not un-pressing it?', { cam: 'pedestal', fade: '#e9a0ad' });
button('itwasthecat', 'It Was the Cat',
  'The cat sits on the button, because it is a button and the cat is a cat. The door opens wide at once. Inside, forty people in lab coats groan and hand each other money.',
  'You lift the cover. Someone else can do the pressing.', { door: 'lab' });
button('inorder', 'In Order',
  'One to seven. Each plays a note and the notes make a scale. On the seventh there is a pause where the eighth should be, and the whole building leans in. Behind the door, someone can\'t bear it any longer and sings it.',
  'Seven small white buttons, numbered. You know how to count.', { door: 'light', fx: 'notes' });
button('backwards', 'Backwards',
  'Seven to one. The scale goes down and so does the room: past the foundations, past the other basements, past a pink room where a guard is pressing buttons in order. You wave. The floor keeps going.',
  'Seven small white buttons, numbered. You know how to count down.', { cam: 'descend', fade: '#0b0d0c' });
button('gold', 'All of Them',
  'A gold button rises out of the pedestal, humming. You press it. The hidden ones all pop out of the walls together and drop on the floor like teeth. A plaque reads: THANK YOU FOR TESTING OUR BUTTONS. There is a second plaque about the first one.',
  'All seven, in any old order. Then see what the pedestal has for you.', { fx: 'confetti', cam: 'pedestal', fade: '#c9a24b' });
button('overkill', 'Overkill',
  'You press the red button with an axe. It is pressed. It is, by some distance, the most pressed a button has ever been. The countdown display reads OW and then, after a moment\'s thought, 0.',
  'Combine two things behind glass.', { fx: 'smash', cam: 'step', fade: '#c1121f' });
button('followwire', 'Follow the Wire',
  'With the side panel off you can see that the button has one wire. It goes down through the floor and up through the wall and into the back of a small brass bell on the other side of the door. Someone is woken by it every time. They\'d like it if you stopped.',
  'The pedestal has four screws and nothing to hide.', { fx: 'bell', cam: 'pedestal' });
button('response', 'Response Time',
  'Forty-five minutes after you press the silent alarm, the lift opens on the whole response team: one man, Keith, out of breath. He looks at the door. He looks at you. "Is it open?" It isn\'t. "Then why," says Keith, "am I wearing the hat?"',
  'There is a button under the desk for emergencies. Emergencies take a while.', { fx: 'visitor', cam: 'turn' });

/* ------------------------------------------------------------------ */
const phone = drawer('The Telephone', 'Dial 0 for the operator. Dial anything else for trouble.');

phone('hold', 'Your Call Is Important To Us',
  'The music is a pan-pipe version of something you almost know. You\'re moved up the queue. You\'re second. You\'re second for eleven years. When someone finally picks up it is a child, who says, "Grandad used to work the phones. What was it you wanted?"',
  'Ask the operator for help and be very, very patient.', { cam: 'sit', fade: '#7fa7a0' });
phone('emergency', 'Wasting Police Time',
  '"Is this the door again?" There is a sigh that you can feel through the handset. They send a car. It\'s for you. In the back seat there is already a door, handcuffed, looking at its feet.',
  'Ring the emergency services. When they hang up, ring them again.', { fx: 'police', cam: 'turn' });
phone('longdistance', 'Long Distance',
  'You can hear it ringing behind the door. You can hear it stop. "Who gave you this number?" says a voice, in the phone and also, slightly later, through forty centimetres of steel. You talk until morning. Neither of you mentions it afterwards.',
  'The door has an extension. Someone wrote it where the ordinary light won\'t show it.', { cam: 'doorstare', fade: '#2e4a43' });
phone('foryou', 'It\'s For You',
  'The line should be engaged. It rings. You answer, sounding older. "Oh, it\'s *this* call," you say. "Right. Don\'t open it. No, wait. Which one are you? What colour are the walls?" You tell yourself. There\'s a long silence. "Oh, no," you say.',
  'Ring the phone you are ringing from. The number is on the label.', { cam: 'step', fade: '#e9a0ad' });
phone('mother', 'Call Your Mother',
  'She picks up on the first ring. It is the middle of the night and she wants to know if you\'ve eaten. You talk about the garden. You don\'t mention the door. "Well, whatever it is," she says, "you don\'t have to be the one who sits there." You had not thought of that.',
  'You brought one personal thing to work. Turn it over.', { cam: 'sit', fade: '#e8b25a' });
phone('press', 'Press Coverage',
  'By dawn there are helicopters. By noon there\'s a gift shop. The door is on every screen in the country and forty million people are shouting at it to open. It holds out for nine days, then asks for an agent.',
  'The noticeboard has a number for people who can\'t keep quiet.', { fx: 'flashes', cam: 'step', fade: '#ffffff' });
phone('grievance', 'Grievance',
  'Human Resources can\'t be found, but your complaint can be filed, and it is, and it is upheld. The door is ordered to attend mediation. It arrives by lift, on a trolley. It has brought notes.',
  'HR is on extension 404. Complain about a colleague.', { fx: 'trolley', cam: 'turn' });
phone('employee', 'Employee of the Month',
  'You report the letters. Control thanks you in a warm new voice. An hour later there is a short noise from the other side, like a chair being put away. They hang your photograph. The letterbox has been painted over by the time you next look, and it is very quiet, and you are very good at your job.',
  'You have a friend on the other side. Control would love to hear about it.', { cam: 'doorstare', fade: '#c9a24b' });
phone('pauline', 'Pauline Speaking',
  'You say you are Pauline and it goes better than you expect. Pauline is loved. Pauline is coming to the christening. By the end of the call you know the names of her brothers. You leave by the lift in Pauline\'s coat and nobody ever finds out what happened to the guard.',
  'At three, someone rings for somebody who isn\'t you. Be polite. Be her.', { cam: 'lift', fade: '#b98bb0' });
phone('confession', 'False Confession',
  'You tell Control you\'ve opened it. You hear a chair go over. Then sirens, then boots, then a man in a rubber suit asking what you saw. You make something up. He goes grey. "How," he says, "could you possibly know that?"',
  'Tell Control you\'ve done the one thing you haven\'t done.', { fx: 'police', cam: 'turn' });

/* ------------------------------------------------------------------ */
const machine = drawer('The Machines', 'Terminal, camera feed, radio, tape.');

machine('sudo', 'Asked Nicely, With Privileges',
  'ACCESS GRANTED, says the screen, and then, one letter at a time, WHY DIDN\'T YOU JUST SAY. The door opens the ordinary way, on hinges. Behind it is the other half of the computer. It has been trying to finish the same sentence since 1983.',
  'The terminal can open the door. The override word is on a tape.', { door: 'server' });
machine('deleted', 'Record Not Found',
  'You delete Guard 0417. The lights notice first: they stop bothering to light you. Then the chair. You wave at the camera and the little red lamp stays off. On the desk a new card is already printing: GUARD 0418.',
  'The terminal keeps a record of every guard. Records can be tidied.', { cam: 'fadeaway', fade: '#e9a0ad' });
machine('nestedgame', 'Nested',
  'In the game inside the terminal you type OPEN DOOR. The little door opens. Inside it is a person at a screen, playing a game about a guard, about to do something. They\'ve gone very still. Behind you, your door clicks.',
  'There\'s a game installed on the terminal. You already know how to lose it.', { door: 'screenroom' });
machine('replyall', 'Reply All',
  'Forty thousand people receive "is it ok if I open the door". The first reply arrives in nine seconds: "Please remove me from this list." By dawn the list is the only thing the Company does. The door is entirely forgotten. It opens, a bit, to see if anyone will say anything.',
  'There is a worse button than the red one, and it is in your mail.', { fx: 'mail', cam: 'step' });
machine('roster', 'Creative Accounting',
  'You edit the roster so your shift ends now. It ends now. The relief is in the lift, blinking, sure that they were asleep a second ago. You\'ve also accidentally given everyone else in the building the year 1987.',
  'If the shift ends at six because the roster says so, talk to the roster.', { cam: 'lift' });
machine('channelfour', 'Channel Four',
  'On channel four a guard stands watching a door, closer every time you look. Then the guard on the screen turns round, walks to the camera and says something with no sound. You read the lips: *it isn\'t showing you the room. It\'s showing the room to me.*',
  'The monitor has four channels. One of them is not this room. Keep watching.', { fx: 'static', cam: 'cctv' });
machine('nothinghappens', 'Nothing Happens',
  'You type an old magic word. NOTHING HAPPENS, says the terminal. You look up. You\'re on the inside. The door is shut. From this side the sign reads DO NOT OPEN too, and, under it, smaller: *they hate it when you do that.*',
  'A hollow voice says "Plugh." The other one works better.', { door: 'inside' });
machine('disco', 'Night Shift Disco',
  'The bass starts on their side. Yours answers. Between the light switch and the radio you\'ve got something going, and at two minutes past the hour the whole door is moving in its frame, on the beat. Control comes over the speaker to shut it down and stays for three songs.',
  'Find some music. Then work the lights.', { fx: 'disco', cam: 'spin' });
machine('goodlistener', 'Good Listener',
  'If you listen to static long enough you start hearing words in it. If you listen longer than that, you start hearing which words are yours. It has been talking this whole time. It mostly wanted to know what your day was like.',
  'Near the top of the dial there\'s nothing on. Give it your full attention.', { cam: 'doorstare', fx: 'static' });
machine('sideb', 'Side B',
  'Side B is a recording of this room. You hear the lift, footsteps, a drawer. You hear someone put in a tape and press play. You hear the breath you are taking now. Then the tape carries on, about four seconds ahead of you, and you hear yourself scream.',
  'The tape has another side.', { fx: 'blackout', cam: 'step', fade: '#0b0d0c' });

/* ------------------------------------------------------------------ */
const slot = drawer('Through the Slot', 'Manners, correspondence and things posted through the door.');

slot('handshake', 'Handshake',
  'You reach through. A hand takes yours. It is dry and firm and it shakes twice, like the end of an interview. "Welcome aboard," someone says. When you pull your arm out there is a lanyard round your wrist. It isn\'t for this side.',
  'It is a letterbox. You have arms.', { cam: 'letterbox', fade: '#2e4a43' });
slot('theirturn', 'Their Turn',
  'You post them the key. There\'s a long, long silence. Then, from the other side, in a lock you\'ve never seen, a key turns. You\'ve never wondered what they had been told about *you*.',
  'If you can\'t decide whether to use the key, let someone else.', { door: 'light', slow: true });
slot('accepted', 'Accepted With Immediate Effect',
  'You sign the form and post it through the only slot in the room. It comes back stamped. You\'re free to go, it says, and lists the ways: there is only one, and it isn\'t the lift.',
  'Resign. In writing. To whom, exactly?', { door: 'light', enter: true });
slot('policy', 'Company Policy',
  'They read the whole handbook in the time it takes you to sit down. Then the notes begin. *Rule 2: what red button? Rule 6: what rug?* By four they\'ve formed a union. By six you\'re both on strike.',
  'They have never been told the rules. Lend them your copy.', { cam: 'letterbox', fade: '#e8b25a' });
slot('identity', 'Identity Theft',
  'You post your keycard. A minute later, the lift arrives, and you get out of it. You look good. You nod to yourself, sit in your chair, and wait, politely, for the stranger by the door to explain what they\'re doing here.',
  'Your keycard says who you are. Give it away.', { fx: 'visitor', cam: 'turn' });
slot('mixtape', 'Mixtape',
  'You post the tape. A machine clunks. Then your own voice comes through the door, reading the handbook, badly, to a slow drum. They\'ve been sampling you. It\'s good. It\'s annoyingly good.',
  'Somebody back there owns a cassette deck.', { cam: 'doorstare', fx: 'disco' });
slot('lightreading', 'Light Reading',
  'You post the violet torch. For the first time, somebody shines it from the other side. All round the frame, through the gaps, the light picks out writing on the *edge* of the door, where neither of you could have looked: HELLO, it says, in both directions.',
  'You can see their writing. They have never seen yours.', { fx: 'uvdoor', cam: 'doorstare', fade: '#5b3df5' });
slot('penpals', 'Pen Pals',
  'You never open it. You just keep writing. Christmas, the hip operation, the year they repainted. When you retire you post one last letter, and it comes back with a photograph of a very old guard in a blue room, waving at a door.',
  'Be a good correspondent all night. At six, simply go home.', { cam: 'letterbox', fade: '#6f8fd0' });
slot('dingdong', 'Ding Dong Ditch',
  'You ring and hide in the locker. The door opens. Someone in slippers steps out, looks left, looks right, says "Every night. Every bloody night," and closes it again. You\'ve seen what was in there. It was a hallway and a man who needs his sleep.',
  'Ring the bell. Be somewhere else.', { fx: 'locker', door: 'hallwayman' });
slot('twobits', 'Two Bits',
  'You knock five times: shave and a haircut. The room goes quiet. The strip light stops buzzing. From inside, after sixty years with nobody finishing it for them, come two enormous, grateful knocks.',
  'Everyone knows the first five knocks. Not everyone can resist the last two.', { fx: 'knocks', cam: 'doorstare' });
slot('knockknock', 'Knock Knock',
  '"Knock knock," you say. "Who\'s there?" says the door. "Door," you say. "Door who?" There\'s a silence in which you realise neither of you has a punchline. "No," it says at last, "that\'s very good, actually," and lets you in.',
  'The intercom has a sense of humour. Start the oldest joke there is.', { door: 'comedy' });
slot('please', 'The Magic Word',
  'You say please, and please, and please. Something heavy turns over. "Do you know," says the door, opening, "in sixty years, not one of you asked." There\'s nothing much inside. It was never about what was inside.',
  'Has anyone tried being polite? More than twice?', { door: 'light' });
slot('staring', 'Staring Contest',
  'The dark in the peephole turns out to be a pupil. You don\'t look away. It doesn\'t look away. Your eyes stream. At last there is a huge wet click, and the whole door blinks. You win. You\'re not told what.',
  'Look through the peephole. Do not be the first to stop.', { fx: 'eye', cam: 'peep' });
slot('extralarge', 'Extra Large',
  'You slide the pizza through the flap a slice at a time. There\'s chewing, then a pause, then a crust comes back. You eat on your side and they eat on theirs. It isn\'t in the handbook. It should be the first page.',
  'Order in. Share.', { cam: 'flap', fade: '#e8b25a' });
slot('restofsign', 'The Rest of the Sign',
  'You hold the broken half up to the door and it fits. DO NOT OPEN / UNTIL PAINT IS DRY. You touch the wall. It has been dry for sixty years. Behind the door is a decorator\'s stepladder, a flask, and a note: *back in 20 mins.*',
  'The sign on the door has a snapped edge. The missing half is somewhere safe.', { door: 'decorator' });
slot('throughflap', 'Through the Flap',
  'You go in the way the cat does. On the other side everything is huge and blue. A guard the size of a church looks down, says "Aw," and puts out a saucer. You think about explaining. The milk is very good.',
  'There is a door in the door. Drink something that makes it reasonable.', { door: 'bluegiant', cam: 'flap' });
slot('watchedpot', 'Watched Pot',
  'You watch it. You don\'t blink, you don\'t fidget, you do exactly what guards do. And as long as you\'re watching, it cannot open. You feel it lean on your attention like a hand on a gate. You\'re going to have to sneeze eventually.',
  'Guard the door. Really guard it. Look at it, stand still, and do nothing else.', { cam: 'doorstare', fade: '#e9a0ad' });
slot('delegation', 'Delegation',
  'The inspector has never actually seen it up close. "You know," you say, "you could have a look." He laughs. He looks at the camera. He opens it a crack and slips in sideways, and it closes after him. You wait the rest of the shift. You sign his name on the form.',
  'At four, someone important asks if there\'s anything to report. Invite them to see for themselves.', { door: 'light', slow: true, fx: 'visitor' });

/* ------------------------------------------------------------------ */
const damage = drawer('Damage to Property', 'Fire, flood, voltage and one axe.');

damage('ow', 'Ow',
  'On the fifth swing it says "ow". Not loudly. It says it the way a person would if they\'d been hoping you would stop on your own. You put the axe down. You look for a plaster. You look for a very big plaster.',
  'The door is very strong. Its feelings are not.', { cam: 'doorstare', fx: 'thud' });
damage('longway', 'The Long Way Round',
  'You dig through the wall beside the door and come out behind it. There\'s no chamber. There is soil, some roots, and the back of a door standing in the dirt. You walk all the way round it. From the back there\'s a light under it.',
  'If a door won\'t open, there is wall on both sides of it. One bit is thin. X marks it, faintly.', { fx: 'hole', cam: 'hollow', fade: '#4a3426' });
damage('evacuation', 'Evacuation Drill',
  'Everyone is at the assembly point in the car park, in the rain, being counted. Accounts, Legal, the canteen. Right at the end of the line, holding a clipboard over its head to keep dry, is something you\'ve never seen before and know at once. It ticks its own name.',
  'Pull the alarm, then do what the sign says.', { cam: 'lift', fx: 'alarm' });
damage('highwater', 'High Water',
  'The sprinklers don\'t stop. The water lifts the rug, then the chair, then you. Gerald swims out of the top of his tank, does one slow lap of the room he has managed for nineteen years, and heads for the door. For him, it opens.',
  'Pull the alarm, then ignore what the sign says.', { fx: 'flood', cam: 'float', fade: '#3f86b5' });
damage('failsafe', 'Fail-Safe',
  'Lights off, magnets off. You\'d assumed the lock held it shut. In the dark you hear it swing open, and something goes past you, close enough to move your sleeve. It presses the lift button. It waits. It says, "Going up?"',
  'Two breakers: what keeps it shut, and what lets you see it.', { fx: 'blackout', door: 'dark' });
damage('unlabelled', 'Unlabelled',
  'Everyone wonders what the unlabelled breaker does.',
  'One breaker has no label. There is a reason, and you will not get to hear it.', { fx: 'off' });
damage('eyesadjusted', 'Eyes Adjusted',
  'You stand in the dark until it stops being dark. The room comes up grey and soft and much, much larger than it is with the lights on. There are other guards. There are so many, standing quite still. They\'re all looking at the switch, hoping you won\'t.',
  'Lights off. No torch. Wait for it.', { fx: 'darkguards', cam: 'spin' });
damage('freshcoat', 'Fresh Coat',
  'At thirty-eight degrees the pink begins to run. Under it is blue. Under the blue is pink. It comes off in sheets, forty, fifty coats, each room a little bigger than the last one, until you\'re standing in a hangar in a puddle, next to a very small door.',
  'The walls have been painted a great many times. See what heat does.', { fx: 'melt', cam: 'spin', fade: '#e9a0ad' });
damage('coldstorage', 'Cold Storage',
  'Steel shrinks. At five degrees there\'s a gap round the door you could slide a letter through, and at four there\'s a gap you could slide a guard through. Inside it\'s twenty-two degrees and somebody has put a blanket out.',
  'Metal shrinks when it\'s unhappy.', { fx: 'frost', door: 'light' });
damage('stuffy', 'Stuffy',
  'With the fan off the air gets thick and sweet. You sit down for a second. You have the best idea anyone has ever had about the door and you say it out loud so you won\'t forget. The tape of the room, when they play it, is eleven minutes of you snoring and one voice taking notes.',
  'You hardly notice the ventilation. Try not having any.', { cam: 'sleep', fade: '#2b2430' });
damage('naturallight', 'Natural Light',
  'The window was a photograph of a meadow with a bulb behind it. You put the axe through it. Behind the bulb is a window. Behind the window is a meadow. You\'ve been on the ground floor the whole time.',
  'The view isn\'t real. Check behind it, forcefully.', { fx: 'daylight', cam: 'window', fade: '#fff6d8' });
damage('conductivity', 'Conductivity',
  'Tea, meet fuse box. There\'s a bang, a smell, and a moment in which you and the building are the same circuit. You know every lamp. You know the lift. You know, with total clarity, what\'s behind the door, and it knows you, and then the breaker does its job.',
  'A hot drink, a metal box, a bad idea.', { fx: 'spark', cam: 'fall', fade: '#ffffff' });
damage('looting', 'Smash and Grab',
  'You\'re the first person ever to beat the machine. You sit in the glass and eat like a king. On the empty shelf at the back is a small framed photo of you, sitting in the glass, eating like a king.',
  'You have an axe, it has crisps.', { fx: 'smash', cam: 'sit', fade: '#e8b25a' });
damage('camerashy', 'Camera Shy',
  'You foam the camera. An hour later a technician arrives with a cloth and a ladder. She wipes the lens, looks into it, and frowns. "This isn\'t plugged in," she says. "This has never been plugged in." She looks at the speaker. "So who\'ve you been talking to?"',
  'Cover the eye in the ceiling, and wait for somebody to notice.', { fx: 'visitor', cam: 'camera' });

/* ------------------------------------------------------------------ */
const room = drawer('Around the Room', 'Fish, chair, plant, snacks, mouse.');

room('dizzy', 'Centrifuge',
  'On the tenth spin you let go of which way is which. When the chair stops there\'s a door in front of you and a door behind you, and both have a sign, and you\'d swear on your life one of them is the lift. You choose confidently.',
  'It is a swivel chair. You are an adult. Nobody can stop you.', { cam: 'spinfast' });
room('asleep', 'Asleep at the Door',
  'You sleep. You dream about a pink room with a door in it, and in the dream you\'re very good at your job. You wake because someone is tucking your coat in round you. The door is closing, softly, so as not to wake you.',
  'Comfortable chair. No lights. Long night.', { cam: 'sleep' });
room('beanstalk', 'Beanstalk',
  'Three drinks and it\'s through the ceiling. You climb. There are nineteen floors of offices and the plant has been in all of them: it has a desk on six, and a pension. At the top there\'s a hatch. It says PLEASE DO NOT CLOSE.',
  'The plant is thirsty. It is thirsty more than once. Don\'t rush it.', { fx: 'plant', cam: 'ascend', fade: '#5f8f4e' });
room('review', 'Performance Review',
  'Three meals, evenly spaced. Gerald comes to the glass. He regards you with one eye and then, for a second opinion, the other. The terminal chimes. APPRAISAL: OUTSTANDING. RECOMMEND FOR TANK.',
  'Find out who is actually in charge, and feed him regularly. Say, three separate hours.', { fx: 'fish', cam: 'tank' });
room('pleaseopen', 'Please Open',
  'It asked so nicely. There\'s a ladder down and a warm draught and a great many voices saying *thank you, thank you, oh thank you* as they climb past. When the last has gone you notice nobody ever hired a guard for this one. You wonder if anyone will be asked why.',
  'One of the doors in this room wants to be opened. It\'s under your feet.', { fx: 'hatch', cam: 'hatch' });
room('afteryou', 'After You',
  'Your reflection straightens its collar, looks past you at the room, and seems to come to a decision. It steps to the left. You find that you step to the left as well. It turns off the light and goes home. You wait there, in the glass, for someone to need a shave.',
  'Look yourself in the eye. Keep doing it.', { fx: 'mirror', cam: 'mirror' });
room('likely', 'Statistically Likely',
  'Vending machines kill more people each year than sharks. You\'ve now helped with that. It comes down slowly, like a tired friend. The last thing you see is that it was going to give you the crisps.',
  'The machine wobbles when you kick it. This is feedback.', { cam: 'fall', fx: 'thud' });
room('outofstock', 'Out of Stock',
  'F6. The machine hums, thinks, and rolls aside. Behind it is a perfectly ordinary door marked OPEN, with a bell on it, and the bell rings, and a voice says, "Sorry, love, we\'re closed."',
  'Someone found a slot on the machine that isn\'t on the machine. It glows if you ask it right.', { fx: 'vendslide', cam: 'vend' });
room('ductwork', 'Ductwork',
  'You crawl for what your knees say is a mile. There\'s a grille with light behind it. You look down into a blue room. A guard sits facing a door. They\'ve got the same mug. You knock on the grille, and they look at the door, and go pale.',
  'Unscrew it. Then be a more convenient size.', { cam: 'vent', fade: '#6f8fd0' });
room('scalemodel', 'Scale Model',
  'In the wall there\'s a pink room the size of a shoebox. A mouse in a peaked cap stands very straight before a door the size of a playing card. It sees you. It points at the sign. You\'ve never been so sure that somebody was good at their job.',
  'Something in the skirting board is about your size, if you are about its size.', { cam: 'mouse' });
room('underfoot', 'Underfoot',
  'The four o\'clock inspection finds no guard at the post. He looks under the desk. He looks behind the plant. He takes one thoughtful step back. In his report, under Condition of Floor, he writes: "sticky".',
  'It\'s dangerous to be small when management visits.', { fx: 'visitor', cam: 'stomp' });
room('lunchbreak', 'Lunch Break',
  'You\'ve eaten three separate meals in front of it. You didn\'t offer once. From behind the door there\'s a long, low rumble. All night you\'d taken that noise for machinery.',
  'You\'re entitled to a break. Take all of it.', { cam: 'doorstare', fx: 'thud' });
room('fifthcup', 'Fifth Cup',
  'After the fifth tea you can hear colours and the clock has stopped being polite. You\'re vibrating at roughly the same speed as the door. It would be silly not to walk through it. You\'re out the other side before you remember to be solid.',
  'Kettle. Mug. Repeat until something gives.', { fx: 'shake', door: 'light', enter: true });
room('hideseek', 'Hide and Seek',
  'After an hour someone on the speaker says "...ninety-nine, a hundred." After two, you hear them looking. After three, you hear them give up. It\'s cosy in here. There are eleven other guards in here. Nobody has ever been found.',
  'The locker is roomy. Stay in it.', { fx: 'locker', fade: '#0b0d0c' });
room('duet', 'Duet',
  'You squeak. There\'s a silence. And from the far side of forty centimetres of steel, slightly flat, comes a squeak. You look at the duck. You look at the door. You have so much to tell each other.',
  'The bottom drawer sticks. What\'s in it squeaks. Don\'t stop.', { cam: 'doorstare', fade: '#f2c230' });
room('onitsedge', 'On Its Edge',
  'Heads you open it, tails you don\'t. It comes down on its edge and stays there. You wait for it to fall. You\'re still waiting. The door is, as far as anyone can say, both.',
  'Can\'t decide? You have change.', { fx: 'coin', cam: 'step', fade: '#c9a24b' });
room('everyrule', 'Every Single Rule',
  'You talked to it, fed it and knocked. You moved the rug and spun in the chair. You rang someone. And then, with the other nine lying in pieces around you, you did number one. The handbook\'s last page, which had always been stuck, comes unstuck: WELL DONE. IT WAS A CHECKLIST.',
  'Read the rules in the handbook. Break two to ten. Save the first for last.', { door: 'light', fx: 'confetti' });

/* ------------------------------------------------------------------ */
const outside = drawer('Outside the Room', 'Things done by the person holding the mouse.');

outside('instincts', 'Good Instincts',
  'You read the sign, and you went home. Nobody has ever completed the game so thoroughly.',
  'It says so right there on the title screen.', { title: true });
outside('statue', 'Statue',
  'You haven\'t moved in two minutes. Dust is interested in you. In the morning they hang a coat on you, and by spring there\'s a small brass sign at your feet: GUARD, c. 2026. PLEASE DO NOT TOUCH.',
  'Go and make a cup of tea. A real one. Don\'t pause.', { cam: 'step', fade: '#c9c4b4' });
outside('lookedaway', 'You Looked Away',
  'You went to another window. It\'s all right. Everyone does. But you had one job, and it was to watch it, and the door is open now, and there are wet footprints going past your chair, toward the glass, toward the side you\'re on.',
  'This only works if you are guarding. Go and look at something else for a bit.', { door: 'dark', fx: 'footprints' });
outside('donotquit', 'Do Not Quit',
  'You pressed the button that said Quit. The Company accepts. Your chair is wheeled away. This isn\'t the menu, it is Human Resources, and they would like the lanyard back.',
  'There is a word on the pause menu that means two things.', { cam: 'lift' });
outside('cheater', 'Up Up Down Down',
  'The walls flicker and for a moment you can see how it\'s all held up: grey boxes, grid lines, a floor that stops. Behind the door there\'s a note from whoever built this. *You weren\'t supposed to come round the back. Hello, though.*',
  'An old code. Ten inputs. Your thumbs know it.', { door: 'devgrid' });
outside('coat', 'Didn\'t Even Take Your Coat Off',
  'The lift hadn\'t closed behind you. Control was still saying "welcome". The door is open, the job is over, and your predecessor\'s chair is still warm. A new record, by some margin. The record was also yours.',
  'You know the codes by heart now. How fast are your hands?', { door: 'light' });
outside('habit', 'Creature of Habit',
  'That is three times running that you\'ve ended it the same way. The door has begun to leave it out for you, like a favourite cup. "The usual?" it says.',
  'Find an ending you like. Really commit to it.', { cam: 'doorstare', fade: '#e9a0ad' });
outside('nothingleft', 'Nothing Left To Open',
  'It\'s ajar. It\'s been ajar since you came in. You\'ve been everywhere it goes. So you go through, and there\'s a small pink room, wet paint, a brush, a blank sign and a chair facing the way you came. You think for a while about who might come down in that lift. Then you pick up the brush and write the only thing that ever got anyone to look.',
  'Find every other ending. Then come to work once more.', { door: 'final', enter: true });

export const ENDINGS = E.map((e, i) => ({ ...e, n: i + 1 }));
export const BY_ID = Object.fromEntries(ENDINGS.map(e => [e.id, e]));
export const DRAWERS = [...new Set(ENDINGS.map(e => e.drawer))];
export const TOTAL = ENDINGS.length;
