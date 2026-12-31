# The places behind the door

57 endings open the door on 54 places. This file lists them first and says what each should be; the last part says what was built, which picture proves it and what is still weak.

Owner: environment and set artist. Code: `game/view/chamber.gd` and `game/view/sets/`. Models: `art/sets.py`. Surfaces: `art/sets_tiles.py`, `game/shaders/place.gdshader`.

## How a place is seen

Chamber space: x to the right, y up, -z away from you, threshold at z = 0. The hole is 1.06 m wide and 2.06 m high.

| camera | where it stands (chamber space) | what that means for the place |
|---|---|---|
| stand | eye at (0, 1.55, 1.08), looking level, vertical angle 66 degrees | what counts is a nearly square window, left of the middle. At 2 m deep it shows x from -1.5 to 1.5. The open leaf covers the left edge, the torch the bottom right corner. |
| stars | as stand, but looking up at y 1.9 | upper half matters more |
| enter | walks from there to z = -1.1 | everything beside the door comes into view; no thin props within 1.2 m of the path |
| inside | stands in the place at z = -2 to -3 and looks back at the door | the wall round the door is the picture |
| flap | low, at the cat flap, then looks steeply up | floor and ceiling matter; everything is seven times too big |
| locker | from the side of the room through the locker's slots | only what steps out of the door is seen |
| vent | from above, through a grating | the room needs its fourth wall and a clean floor plan |
| crack, slam | the leaf opens 7 or 6 degrees | a slit 2 to 6 cm wide |

Rules for all of them: first read within one second, a second thing after three, one wrong detail, three layers of depth, one main light with a visible cause and real shadows, a colour that differs from its neighbours, something that moves a little, and an edge that never shows the end of the world. The jokes are lit and built as seriously as the rest.

## The list

"Now" is what the baseline pictures in `build/sets/before/` show. "Wrong" is the detail that should not be there.

| place | ending | what the text says | now | should be | wrong | colour and main light |
|---|---|---|---|---|---|---|
| boxes | factory | polystyrene, cable ties, a second door still wrapped, a leaflet | a small door in a grey box, cartons at random | store of painted block; a wrapped door on a pallet, leaflet taped on, foam corners on the floor | behind it more wrapped doors, a whole row, into the dark | kraft and cold white, tube light |
| audit | audit | a man on a folding chair with a clipboard, eleven years, a speech | a man inside a stool, floating mugs | interview room, chair, clipboard, flip chart with the speech on it, mugs in rows | crosses on the wall, one per week, and two grooves in the floor under the chair | clinic green, one tube |
| party | ribbon | 1961 ceremony, holding applause, scissors a centimetre from the ribbon, sandwiches, one pair of eyes | a line of guards behind a red bar | function room, ribbon with bow, scissors in the air at it, long table, sandwiches | dust and cobweb on everybody; the sandwiches are fresh | old gold and burgundy, chandelier |
| water | geraldsroom | water stands like a wall, large well-kept office for something with fins, enormous chair, mug | dark blue nothing with weed | flooded office at twice human size, chair, desk, mug, files, window with light from above | the picture of the founder is a fish; bubbles come from behind the chair | teal, light from above through waves |
| bedroom | personal | your room when you were nine, bed made, school bag, somebody dusts, all filed under your number | boxes with one lamp | rocket paper, bed, bag where it was dropped, shelf, model plane, window at night | everything carries a filing tag with 0417 | navy and warm lamp |
| morning | tomorrow | six o'clock, you signing out, finger to the lips | the room twice, two guards | the same room in morning light, you and the relief, then the look at you | sun, eleven floors down | rose and orange, low sun |
| hell | hell | carpeted reception, a woman with good nails, "you're staff", pity | red box, one guard with horns | reception desk, pigeonholes, waiting chairs, ticket machine, frosted door with fire behind it | "now serving" has seven digits; the palm thrives | red and walnut |
| vent | wronggame | a joke about another kind of game: vent, crates, audio log | dark box with crates | steel bay, crates stacked as steps to a vent, grille off, dead scientist, recorder, torch on the floor | 0451 on the wall | cyan and hazard orange, torch beam |
| tally | counting | bare room, tally marks floor to ceiling, last one circled, tonight | a wall with a repeated tile | plaster scored everywhere, raking light, the circled one fresh with dust under it | a stub of chalk for the next one, and a chair turned to the wall | sepia, one bare bulb |
| guards | reunion | four chairs, four guards, a fifth chair, a digit on each wall | four people inside stools | drill hall, circle of chairs, tea urn, tall windows | the fifth chair has a cushion and your number | amber and olive |
| ladder | zerodays | man on a stepladder with a box of number tiles, sighs | a man standing in the air | board shop: rack of tiles by digit, man on real steps, tile in hand | only the pigeonhole for 0 is worn and nearly empty | mustard, one hanging lamp |
| clocks | punctual | the time where you really are; polite, introduced | clocks floating at random | walnut study full of clocks, all right, a chair turned to you | a window onto a dark room with a lit screen in it | walnut and amber |
| void | rollover | the smallest number, neither dark nor bright, no walls | flat grey | even grey floor and sky that meet without a line, one enormous 0 far off, your shadow missing | the 0 is very slightly turning to face you | one grey |
| booth | numberslady | radio booth, tired woman, microphone, headphones, job advert | foam squares, a person in a table | foam booth, desk lamp, ON AIR, tape recorder, window to an empty control room | the wall is pinned with the same advert, forty times | aubergine and red |
| slam | bruteforce | opens two centimetres, voice like a filing cabinet | black | a slit: the front of a filing cabinet right behind the door, drawer sliding | it has a face, nearly | red |
| flicker | everynumber | beach, bathroom, fire, birthday, stacked and flickering | eight places cut, ends on white | small real beach and bathroom, fire, party, and the frame settles on none | two of them are not in any other ending | all of them |
| nested | smallerdoor, unhinged | another door two thirds the size, and another | doors in grey boxes | doors and rooms shrinking away, each with its own lamp and sign | the last lamp is the brightest | dusty blue and warm lamps |
| mops | mops | broom cupboard, mop, bucket, half a tin of paste, mops fall out | mops as sticks | cupboard with shelves, bottles, brooms; mops lean, then fall | five mops, one bucket, and it is clean | buttermilk, bare bulb |
| pinkwall | wetpaint | bright pink wall, wet, a second handprint | flat pink, hand of balls | wall 14 cm behind the door, wet coat with drips and roller marks, two prints | the second print is upside down to yours: from the other side | pink |
| selfroom | behindyou | dark room seen from its door, guard with their back to you, green monitor | the room twice | same, lit only by the monitor; on it the guard from behind and somebody in a door | the clock runs backwards | green |
| signs | signage | stockroom, thousands of signs, inventory for the other doors | four rails with tiny signs | steel shelves to the ceiling, signs in stacks, bundles and boxes, clipboard | one sign in the stack says PLEASE | cold white |
| mouth | breathesin | warm air, soft floor sloping down, white things that lift | red sweet | the flesh specialist's mouth, lit from the throat, wet, breath in the air | - | blood and dark |
| blueempty | stillwarm | guard room like yours, bright and pink, chair turning, tea warm, sign on the inside | a sitting room | the guard room mirrored in pink: console, monitor, lockers, cork board, chair turning, steam | their monitor shows your room | pink and cream, daylight tubes |
| bluemeet | bothsides | a guard with a mug, as frightened as you | same with a guard | the same, guard close, mug steaming | they hold the mug in your hand position | pink |
| bluefear | theirturn | they turn a key; what were they told about you | same, guard at the back | the same with the light off, guard pressed against the far wall, key in hand | a handbook page about you on the wall | pink going to violet |
| bluegiant | throughflap | huge, warm, pink, a guard the size of a church, a saucer | pink fog | the pink room seven times larger from the floor: skirting like a wall, saucer like a pond, face high up | - | pink and warm |
| pinkroom | (air vent) | the room above the grille | sitting room | plan view of the same room | - | pink |
| hallway | spareKey | coats, bowl of keys, light left on, toast, "you're late" | corridor with a bright rectangle | hall of a small house: tiles, stairs, paper with a dado, coats, table with bowl, kitchen at the end | every coat is a guard's coat | amber |
| hallwayman | dingdong | man in slippers, every bloody night | same with a guard | same hall at night, he comes out in slippers | he wears your cap | amber and night |
| beds | naproom | rows of beds, a guard in each, one turned down, card | blue tables | ward with iron beds, sleepers under blankets, lamp by the empty bed, card on the pillow | they all breathe together | night blue, one lamp |
| mirror | itsyou | the door opens on you, half a second slow | the room twice, one guard | exact mirror of the room with you in the door; late | it does not lower its hand | the colour of your own room |
| spiral | inward | corridor that turns left and shrinks, light and a stamp-sized door | grey boxes | papered corridor with skirting and lamps, each turn smaller, small light at the end | the pattern shrinks too | teal and lamp |
| stars | planetarium | the actual sky, no floor, crooked kite, one gets to its feet | five balls and lines | deep sky with a band, colours, planet, moon; the kite; one star stands up | it has legs | midnight, starlight |
| cats | miso | warm little room, forty-one cats, all Miso, draught | brown shelf with cats | carpeted room with shelves, cushions, baskets, bowls; cats everywhere, 41 | every bowl says MISO | apricot |
| dot | smallest | exactly wide enough for one word | black | a slit, dust in a needle of light | - | white |
| lab | itwasthecat | forty people in lab coats groan and swap money | row of guards | lab, benches, blackboard with odds, people in coats with notes in hand | the odds board has CAT, crossed in for years | white and teal |
| choir | inorder, goodpupil | somebody sings the eighth note; it leans in; "for the others" | row of guards in the dark | stone chapel, stalls, candles, organ pipes, singers in robes | one robe hangs empty and sways with the rest | candle and blue |
| server | sudo | other half of the computer, same sentence since 1983 | dark aisle | aisle of racks and tape drives, printer paper, a terminal at the end writing | the paper on the floor is one sentence, for metres | blue and green |
| screenroom | nestedgame | a person at a screen, playing a game about a guard, gone very still | the room twice | a dark modern bedroom, person at a desk seen from behind, the screen shows this door | their own door behind the desk is ajar | screen blue |
| inside | nothinghappens | you are inside; second line under the sign | grey box | bare concrete back of the door, bolts, sign, small writing, scratches | a chair facing the door, worn | cold grey |
| outside | accepted | one way out, and it isn't the lift | green plane, blue ball | meadow at morning, path, gate, trees, hills, sky | a light switch on a post | real daylight |
| comedy | knockknock | "that's very good, actually", lets you in | brick wall, mug | club: brick, curtain, spot, microphone, stool, tables with candles | one seat is reserved for DOOR | deep red, one spot |
| nook | please | nothing much inside | a cupboard with a candle | alcove with a stool, a candle, a cup, a folded cloth, "thank you" | sixty scratches where somebody counted the years | plum and gold |
| decorator | restofsign | stepladder, flask, note | grey ladder | half-papered room, steps, dust sheets, trestle, flask still steaming, note | calendar decades old | cream and mint |
| light | delegation | he slips in sideways, it closes after him | white | white corridor, very long, overexposed, doors on both sides, his shadow | the doors are all this door | white |
| dark | failsafe, lookedaway | something goes past you; wet footprints | black | concrete passage in the last of your light, wet floor, hooks, footprints | they start in the middle of the floor | almost none, cold |
| cosy | coldstorage | twenty-two degrees, a blanket put out | brown box | armchair, blanket, fire, thermometer, second cup, cat | frost on the outside of the frame only | ember |
| colours | fifthcup | hear colours, vibrating, out the other side | neon rings | tunnel of tea: rings of cup marks in wet, iridescent colour, cups drifting | the clock melts by in it | all, from tea brown |
| checklist | everyrule | a checklist, WELL DONE | paper with lines | awards room: board with ten ticked rules, trophy, rosette, steps, streamers | place one is empty; places two and three are taken by dust | royal blue and gold |
| lampdoor | drawadoor | seven lamps wide, don't look down | seven green bars | the lamp matrix, huge, one metre deep, door drawn in lit lamps, a drop below | no floor | green |
| grin | smile | large, long wet creak, hasn't got the eyes right, a great deal of mouth | teeth of boxes | the flesh specialist's teeth and gums at full width in the dark, eyes in the wrong places | more teeth further in | sick green, wet |
| delivery | delivery | 1960, only a doorway, four men and a door asleep, COLLECTED FROM: here | crates | half-built: raw block, timber props, cement, worklamp, plank floor | the nail for the sign is already in | tungsten and plaster |
| devgrid | cheater | grey boxes, grid lines, a floor that stops, a note | boxes with a grid | greybox of a guard room, floor that ends, unfinished figure, note, axes | your room far below, in grey | grey, orange and blue lines |
| record | coat | job over, chair still warm, the record is yours | white with a number | finishing straight: tape, timing board, chair with a coat, one trophy | the previous record is the same name | red and white |
| final | nothingleft | small pink room, wet paint, brush, blank sign, chair facing the way you came | small pink box | the same, made with care: half-painted walls, roller, tray, drop cloth, chair | the brush is wet | pink, warm |

## Groups that share parts

| group | places | parts |
|---|---|---|
| homes | bedroom hallway hallwayman cosy cats clocks screenroom nook flicker | `sethome`, papers with dado, planks, carpets |
| offices | audit party water hell guards ladder booth lab server record checklist light | `setwork`, `setprops`, tiles, carpet, parquet |
| stores | boxes vent mops signs decorator delivery dark slam final pinkwall | `setstore`, block, concrete, plate |
| this room again | morning selfroom mirror inside nested spiral blue* pink* | the room's own models, `room.item`, the door |
| elsewhere | outside stars void colours lampdoor devgrid choir comedy mouth grin tally dot | `setwild`, sky shader, stone, brick |

## How it stays fast

- **Built in small steps.** While the door is shut a place is built over several pictures (`Chamber.build_slowly`, called by `stage.load_set`). Places call `await c.rest()` between two pieces of work. `res://view/sets/slow.gd` measures every step without a window.
- **Read ahead.** `sets/warm.gd` reads models, pictures and people in the background once the menu stands.
- **Rehearsal: switched off.** The graphics card has to prepare every kind of material once. On a PC that has never run the game this stops the first door that shows a new kind, once: one to five seconds in most places, 20 and 22 seconds measured for `beach` and `selfroom`. **This is open.** `sets/rehearse.gd` collects every different material, dust system and shader text in `sets/rehearse.scn`, and `Chamber.rehearse` can draw them behind the loading screen. That removes the stops, but took three minutes when the driver had nothing prepared, so `Chamber.rehearsing` is false. The scene stays in the project so that the export can bake its shaders; what that gains has not been measured in an exported game.
- **Memory of the graphics card** at Medium: all places together keep 147 MB, the largest single one adds 108 MB (`look.tscn -- --fresh mem=1 q=1`).
- **Layers** change only through `Mats.relayer`.
- **Limits.** `res://view/sets/check.gd` counts: 250k triangles and eight lights, 120k triangles on Low. Lamps with shadows: one on Low, two on Medium, as built on High and Ultra.
- **In the real game.** `res://view/sets/look.tscn -- --fresh slow=1` builds each place behind the shut door, opens it, prints the longest picture beside what the PC needs with nothing happening, and names what was new in a long one.

## What was built

Triangles as drawn from the door, High and Low; longest: the longest single piece of building work, in ms. From `res://view/sets/check.gd`.

| place | built | picture | triangles High / Low | longest | still weak |
|---|---|---|---|---|---|
| boxes | store of painted block with a wrapped door on a pallet, leaflet, straps, more doors behind, foam pieces | `build/sets/final/boxes.jpg` | 239k / 86k | 33 | - |
| audit | green tiled interview room, man on a folding chair, flip chart, boxes, mugs | `build/sets/final/audit.jpg` | 47k / 14k | 21 | - |
| party | function room 1961, ribbon with bow, scissors in the air, bunting, guests, table | `build/sets/final/party.jpg` | 223k / 52k | 31 | - |
| water | flooded office at twice human size: desk, name plate, mug, books, goldfish, light from above | `build/sets/final/water.jpg` | 71k / 58k | 18 | writing on the mug now runs round it; not seen close up since |
| bedroom | child's room with rocket paper, bed, lamp, desk, window at night, everything tagged | `build/sets/final/bedroom.jpg` | 32k / 15k | 22 | - |
| morning | your own room at six with a window it does not have: sun shaft, you signing out, the relief beside you | `build/sets/final/morning.jpg` | 206k / 94k | 50 | - |
| hell | carpeted reception with desk, pigeonholes, number board, ticket machine, bright door | `build/sets/final/hell.jpg` | 51k / 31k | 29 | three bright spots on the door frame |
| vent | steel bay with crates up to an open vent, somebody in a white coat on the floor, recorder, torch, 0451 | `build/sets/final/vent.jpg` | 35k / 21k | 23 | the torch on the floor is small |
| tally | bare plaster room, tally marks from floor to ceiling, one group ringed in red, bulb, chair to the wall, stool with nails | `build/sets/final/tally.jpg` | 4k / 2k | 13 | - |
| guards | drill hall with parquet, circle of chairs, guards, the fifth chair with a cushion | `build/sets/final/guards.jpg` | 128k / 27k | 33 | - |
| ladder | locker room from inside: pigeonholes with the digits, box of tiles, a guard on a stepladder | `build/sets/final/ladder.jpg` | 55k / 18k | 37 | seen straight on here; its ending shows only the counter |
| clocks | study full of clocks, long-case clocks, chair, lamp, window onto a lit screen | `build/sets/final/clocks.jpg` | 26k / 11k | 19 | a little dark from the door |
| void | even grey without walls or horizon, one counter far away | `build/sets/final/void.jpg` | 20k / 20k | 3 | as empty as the text wants it |
| booth | radio booth with microphone, tape recorder, ON AIR, the same advert many times | `build/sets/final/booth.jpg` | 55k / 26k | 50 | the speaker wears a guard's uniform |
| slam | the door opens a crack and hits back: a hall of brick, chain and lamp behind it | `build/sets/final/slam.jpg` | 2k / 2k | 1 | its ending shows the door falling, not the hall |
| flicker | places change behind the door: reception, beach, bathroom and more; here the beach | `build/sets/final/flicker.jpg` | 13k / 10k | 12 | the sand is plain |
| nested | a papered room with a smaller door, behind it another, and another | `build/sets/final/nested.jpg` | 174k / 89k | 12 | - |
| mops | broom cupboard with shelf, bucket and five mops that fall out | `build/sets/final/mops.jpg` | 31k / 24k | 11 | - |
| pinkwall | wet pink wall behind the door: runs, drips, your hand and the other one | `build/sets/final/pinkwall.jpg` | 34k / 31k | 7 | - |
| selfroom | your own room, you from behind at the desk, and on the monitor the same again | `build/sets/final/selfroom.jpg` | 208k / 103k | 31 | grain in the soft shadow on the floor; slow to appear the first time on a PC |
| signs | store of signs: shelves and a stack of DO NOT OPEN as tall as the door, which then falls out | `build/sets/final/signs.jpg` | 56k / 46k | 13 | - |
| mouth | nose, lips and teeth fill the doorway, breath in the light | `build/sets/final/mouth.jpg` | 7k / 7k | 72 | the torch burns one tooth white from close by; the flesh is the specialist's |
| blueempty | the pink room without anybody, the chair still turning, steam over the mug | `build/sets/final/blueempty.jpg` | 130k / 64k | 19 | bright spots on the door frame |
| bluemeet | the guard room in pink, somebody in the door with a mug | `build/sets/final/bluemeet.jpg` | 166k / 82k | 52 | a little haze over the face |
| bluefear | the pink room gone violet, chair overturned, the guard against the far wall with key and torch | `build/sets/final/bluefear.jpg` | 168k / 81k | 67 | - |
| bluegiant | the pink room seven times larger, seen from the floor; the guard bends down with a saucer | `build/sets/final/bluegiant.jpg` | 172k / 94k | 33 | - |
| pinkroom | the pink room as the camera in the air vent sees it; the scene adds somebody with a mug and the grille | `build/sets/final/pinkroom.jpg` | 188k / 91k | 35 | two bright reflections on the floor |
| hallway | hall of a small house: stairs, coats, lamp, tiled floor, bowl of keys | `build/sets/final/hallway.jpg` | 34k / 16k | 16 | - |
| hallwayman | the hall of the small house with somebody standing in it | `build/sets/final/hallwayman.jpg` | 67k / 24k | 53 | its ending shows only their legs through the slats of the locker |
| beds | ward with two rows of iron beds, sleepers in them, one bed turned down with its card | `build/sets/final/beds.jpg` | 154k / 71k | 30 | the sleepers are seen mostly as blankets |
| mirror | your own room mirrored with you in the door, half a second late | `build/sets/final/mirror.jpg` | 184k / 99k | 30 | - |
| spiral | papered corridor that turns and shrinks, wall lamps, panelling | `build/sets/final/spiral.jpg` | 19k / 9k | 14 | the last small door was put right by calculation; no picture of it since |
| stars | space: nebula, ringed planet, moon, small earth, the kite of round stars | `build/sets/final/stars.jpg` | 18k / 18k | 12 | - |
| cats | small warm room with 41 cats on shelves, chair and carpet, bowls marked MISO | `build/sets/final/cats.jpg` | 179k / 48k | 16 | cats far away have no fur |
| dot | a gap as wide as one word with a blade of light and dust | `build/sets/final/dot.jpg` | 0k / 0k | 28 | the room behind it is hardly seen |
| lab | laboratory with bench, board of odds, a crowd in white coats with notes in their hands | `build/sets/final/lab.jpg` | 191k / 50k | 53 | not forty people but as many as fit |
| choir | stone chapel, singers in robes on steps, candles, music stand, one robe hangs empty | `build/sets/final/choir.jpg` | 227k / 81k | 56 | - |
| server | aisle of racks and tape drives, metres of printer paper, a terminal at the end | `build/sets/final/server.jpg` | 95k / 44k | 25 | - |
| screenroom | dark bedroom of today, somebody at a desk seen from behind, your room on their screen | `build/sets/final/screenroom.jpg` | 53k / 27k | 28 | - |
| inside | the other side: bare blue concrete, your door from behind, tally marks, a lamp | `build/sets/final/inside.jpg` | 65k / 21k | 31 | - |
| outside | spring meadow with oaks, fence, pond, path, flagpole, a post with a box | `build/sets/final/outside.jpg` | 226k / 93k | 30 | seen again as a rainy yard at the end of the same ending |
| comedy | comedy club: brick, curtains, stage with microphone and stool, tables with candles, a reserved seat | `build/sets/final/comedy.jpg` | 54k / 21k | 73 | - |
| nook | alcove with stool, candles, coat, "thank you" on the wall | `build/sets/final/nook.jpg` | 9k / 4k | 20 | - |
| decorator | half-papered room, stepladder with note and flask, trestle table, dust sheet | `build/sets/final/decorator.jpg` | 12k / 4k | 16 | - |
| light | white corridor with far too many lamps and nothing but this door on both sides, somebody small in the middle | `build/sets/final/light.jpg` | 17k / 8k | 18 | - |
| dark | wet concrete passage without a lamp, coat on a peg, bare wet footprints up to you | `build/sets/final/dark.jpg` | 57k / 29k | 11 | hardly seen in its endings |
| cosy | small red sitting room with fire, armchair, blanket, books, cat in its basket | `build/sets/final/cosy.jpg` | 93k / 29k | 19 | a round hot spot over the flames in this picture; the firelight moved since |
| colours | tunnel of tea in wet, shining colours, seen past the warped door | `build/sets/final/colours.jpg` | 14k / 9k | 23 | mostly seen from the side |
| checklist | blue awards room: board WELL DONE with ten ticks, bunting, balloons, cake, podium; the director adds a man with a pen | `build/sets/final/checklist.jpg` | 14k / 5k | 38 | - |
| lampdoor | wall of lamps, the door drawn in lit ones, more far below | `build/sets/final/lampdoor.jpg` | 90k / 46k | 46 | - |
| grin | one face as large as the doorway in fog, its smile grows | `build/sets/final/grin.jpg` | 69k / 69k | 298 | the torch leaves a small bright spot under it |
| delivery | half-built room of raw block with props, planks, work lamp, the men of 1960 | `build/sets/final/delivery.jpg` | 13k / 8k | 19 | - |
| devgrid | unfinished room: measuring grid, the sticky note TODO, grey blocks | `build/sets/final/devgrid.jpg` | 137k / 86k | 64 | mostly seen close up |
| record | finish line: banner, chequered line, podium, board with the time, stop watch on the chair | `build/sets/final/record.jpg` | 14k / 6k | 12 | - |
| final | pink room with an easel and a blank sign, wet brush, small picture | `build/sets/final/final.jpg` | 16k / 7k | 20 | - |

55 of 55 places looked at in a picture. Seen straight on and not in their ending, because the ending hardly shows them or they were changed last: ladder, slam, hallwayman, selfroom, light, tally, morning, stars, boxes, hell, beds, blueempty, pinkroom, beach, spiral.
