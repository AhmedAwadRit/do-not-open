# What leads to what

Written by `game/tests/inventory.gd` from `game/tests/clues.gd`; `run.gd` checks that every ending, every object and every written clue is in there. Do not edit it by hand.

Round boxes are things to know, square ones are things to carry, six-sided ones are things that open. Several arrows into a box mean "any of these" when they carry different numbers, and "all of these" when they carry the same one.

## The room

```mermaid
flowchart LR
  handbook(["ten rules; shift ends at six; locker = extension; password = your manager"])
  plaque(["1961, and the door was already here"])
  days(["8395"])
  badge(["0417"])
  ext(["304"])
  mumnumber(["555-0188"])
  flyers(["555-0142 for pizza, 555-0199 for the news desk"])
  drillposter(["III, I, II"])
  sleepposter(["z z"])
  memo(["7734, turn it upside down"])
  tankplate(["Gerald is the Regional Manager, born 14 March"])
  flapname(["MISO, with a very large M"])
  watch(["8.15"])
  coatnote(["the locker lamp shows hidden writing; two batteries in the room; four guards kept one number each"])
  keyman(["0000 is the factory code; never enter 9999; keep away from liquids"])
  formtext(["return by hand to the relevant door"])
  numbers(["6209"])
  hiss(["static with a rhythm to it"])
  knocks(["3, 1, 4, 2"])
  stars(["a kite of stars"])
  slots(["seven tiny lights and four screws"])
  brokensign(["the bottom half of the sign is missing"])
  mails(["1234 is still active; the door keeps your time, not the clock's; 97.3"])
  commands(["OPEN DOOR, RUN DNO, REPLYALL, ROSTER, RECORDS, DELETE"])
  scratched(["0451"])
  doodle(["a square spiral that ends in the middle"])
  marzipan(["marzipan"])
  fingers(["7258, brightest first"])
  four(["9, 3, 6, 1"])
  doorext(["617"])
  safehint(["his watch, his watch, then the year"])
  uline(["a U"])
  xmark(["X on a hollow bit of wall"])
  f6(["F6"])
  shape(["an S"])
  plan(["number, shape and key at five o'clock, together"])
  letters(["somebody on the other side writes, and answers kindness"])
  drawer1{{"top drawer open"}}
  drawer2{{"middle drawer unlocked"}}
  lockeropen{{"locker open"}}
  safeopen{{"safe open"}}
  ventopen{{"air vent open"}}
  login{{"logged in"}}
  small{{"about seven centimetres tall"}}
  countdown{{"sixty seconds and counting"}}
  nolight{{"no bulb, no torch, no monitor"}}
  catroom{{"a cat in the room"}}
  keycard["your keycard"]
  pen["a pen"]
  mug["a mug"]
  mug_water["a mug of water"]
  mug_tea["a mug of tea"]
  mug_fish["Gerald in a mug"]
  resign["a resignation form"]
  resign_signed["a signed resignation"]
  fishfood["fish food"]
  brasskey["a little brass key"]
  ironkey["an iron key"]
  matkey["a house key"]
  coin["a coin"]
  tape["a cassette"]
  handbookc["the handbook"]
  torch_dead["a violet lamp without a battery"]
  battery["a nine-volt battery"]
  torch["the violet lamp"]
  axe["a fire axe"]
  extinguisher["an extinguisher"]
  screwdriver["a screwdriver"]
  crisps["crisps"]
  chocolate["chocolate"]
  sandwich["an egg sandwich"]
  cola["a cola"]
  smallcan["a can marked SMALL"]
  pizza["a pizza"]
  redcard["a red keycard"]
  signhalf["half a sign"]
  duck["a rubber duck"]
  cat["Miso"]
  login --> mails
  login --> commands
  ventopen --> scratched
  drawer2 --> doodle
  tape --> marzipan
  torch --> fingers
  torch --> four
  torch --> doorext
  torch --> safehint
  torch --> uline
  torch --> xmark
  torch --> f6
  letters --> shape
  letters --> plan
  fingers --> plan
  pen --> letters
  brasskey --> drawer2
  ext --> lockeropen
  safehint -->|1| safeopen
  watch -->|1| safeopen
  plaque -->|1| safeopen
  watch -->|2| safeopen
  plaque -->|2| safeopen
  screwdriver --> ventopen
  tankplate -->|1| login
  handbook -->|2| login
  smallcan --> small
  sandwich --> catroom
  mug --> mug_water
  mug --> mug_tea
  mug --> mug_fish
  fishfood --> mug_fish
  drawer1 --> resign
  resign --> resign_signed
  pen --> resign_signed
  drawer1 --> fishfood
  fishfood --> ironkey
  drawer2 --> tape
  lockeropen --> torch_dead
  torch_dead --> torch
  battery --> torch
  coin --> screwdriver
  coin --> crisps
  coin --> chocolate
  coin --> sandwich
  coin --> cola
  coin --> smallcan
  flyers --> pizza
  safeopen --> redcard
  safeopen --> signhalf
  catroom --> cat
```

| Thing | Kind | What | Where | Needs | Depth | Endings behind it |
|---|---|---|---|---|---|---|
| `handbook` | fact | ten rules; shift ends at six; locker = extension; password = your manager | Guard's Handbook, desk | nothing | 0 | 15 |
| `plaque` | fact | 1961, and the door was already here | brass plaque by the door | nothing | 0 | 5 |
| `days` | fact | 8395 | safety board by the door | nothing | 0 | 1 |
| `badge` | fact | 0417 | your keycard, and the terminal's prompt | nothing | 0 | 3 |
| `ext` | fact | 304 | label on the telephone | nothing | 0 | 19 |
| `mumnumber` | fact | 555-0188 | back of the photograph on the monitor | nothing | 0 | 1 |
| `flyers` | fact | 555-0142 for pizza, 555-0199 for the news desk | noticeboard | nothing | 0 | 3 |
| `drillposter` | fact | III, I, II | DRILL poster, noticeboard | nothing | 0 | 1 |
| `sleepposter` | fact | z z | SHH poster, noticeboard | nothing | 0 | 1 |
| `memo` | fact | 7734, turn it upside down | under the memo, noticeboard | nothing | 0 | 1 |
| `tankplate` | fact | Gerald is the Regional Manager, born 14 March | plate on the fish tank | nothing | 0 | 10 |
| `flapname` | fact | MISO, with a very large M | cat flap | nothing | 0 | 1 |
| `watch` | fact | 8.15 | the Founder's watch, portrait | nothing | 0 | 2 |
| `coatnote` | fact | the locker lamp shows hidden writing; two batteries in the room; four guards kept one number each | pocket of the coat | nothing | 0 | 1 |
| `keyman` | fact | 0000 is the factory code; never enter 9999; keep away from liquids | leaflet, top drawer | nothing | 0 | 4 |
| `formtext` | fact | return by hand to the relevant door | resignation form, top drawer | nothing | 0 | 1 |
| `numbers` | fact | 6209 | radio, 97.3 | nothing | 0 | 1 |
| `hiss` | fact | static with a rhythm to it | radio, 106.6 | nothing | 0 | 1 |
| `knocks` | fact | 3, 1, 4, 2 | the door at 02:00, or after it if you knock once and wait | nothing | 0 | 1 |
| `stars` | fact | a kite of stars | the ceiling, in complete dark | nothing | 0 | 1 |
| `slots` | fact | seven tiny lights and four screws | side panel under the red button | nothing | 0 | 4 |
| `brokensign` | fact | the bottom half of the sign is missing | enamel sign on the door | nothing | 0 | 1 |
| `mails` | fact | 1234 is still active; the door keeps your time, not the clock's; 97.3 | terminal, MAIL | login | 2 | 3 |
| `commands` | fact | OPEN DOOR, RUN DNO, REPLYALL, ROSTER, RECORDS, DELETE | terminal, HELP | login | 2 | 5 |
| `scratched` | fact | 0451 | inside the air vent | ventopen | 3 | 1 |
| `doodle` | fact | a square spiral that ends in the middle | envelope, middle drawer | drawer2 | 2 | 1 |
| `marzipan` | fact | marzipan | cassette, side A | tape | 3 | 1 |
| `fingers` | fact | 7258, brightest first | violet: fingerprints on the keypad | torch | 4 | 5 |
| `four` | fact | 9, 3, 6, 1 | violet: four notes from four guards | torch | 4 | 1 |
| `doorext` | fact | 617 | violet: on the wall under the telephone | torch | 4 | 1 |
| `safehint` | fact | his watch, his watch, then the year | violet: on the wall under the portrait | torch | 4 | 2 |
| `uline` | fact | a U | violet: on the mirror | torch | 4 | 1 |
| `xmark` | fact | X on a hollow bit of wall | violet: west wall | torch | 4 | 1 |
| `f6` | fact | F6 | violet: on the vending machine | torch | 4 | 1 |
| `shape` | fact | an S | the fourth letter from the other guard | letters | 2 | 5 |
| `plan` | fact | number, shape and key at five o'clock, together | the fifth letter | letters + fingers | 5 | 1 |
| `letters` | fact | somebody on the other side writes, and answers kindness | letterbox, from 00:20 | pen | 1 | 7 |
| `drawer1` | state | top drawer open | desk drawers | nothing | 0 | 9 |
| `drawer2` | state | middle drawer unlocked | desk drawers | brasskey | 1 | 4 |
| `lockeropen` | state | locker open | locker, 3-0-4 | ext | 1 | 18 |
| `safeopen` | state | safe open | behind the portrait, 8-15-61 | safehint + watch + plaque **or** watch + plaque | 1 | 2 |
| `ventopen` | state | air vent open | west wall, low | screwdriver | 2 | 2 |
| `login` | state | logged in | terminal, password GERALD | tankplate **or** handbook | 1 | 9 |
| `small` | state | about seven centimetres tall | you | smallcan | 2 | 4 |
| `countdown` | state | sixty seconds and counting | red button | nothing | 0 | 4 |
| `nolight` | state | no bulb, no torch, no monitor | the room | nothing | 0 | 3 |
| `catroom` | state | a cat in the room | cat flap, eight minutes after the sandwich | sandwich | 2 | 2 |
| `keycard` | item | your keycard | in your pocket | nothing | 0 | 11 |
| `pen` | item | a pen | pot on the drawer cabinet | nothing | 0 | 8 |
| `mug` | item | a mug | shelf by the kettle | nothing | 0 | 6 |
| `mug_water` | item | a mug of water | kettle, before it boils | mug | 1 | 3 |
| `mug_tea` | item | a mug of tea | kettle, six seconds after switching it on | mug | 1 | 5 |
| `mug_fish` | item | Gerald in a mug | tank, while he eats | mug + fishfood | 2 | 1 |
| `resign` | item | a resignation form | top drawer | drawer1 | 1 | 1 |
| `resign_signed` | item | a signed resignation | sign it with the pen | resign + pen | 2 | 1 |
| `fishfood` | item | fish food | top drawer | drawer1 | 1 | 8 |
| `brasskey` | item | a little brass key | plant pot | nothing | 0 | 5 |
| `ironkey` | item | an iron key | under Gerald, while he eats | fishfood | 2 | 6 |
| `matkey` | item | a house key | under the doormat | nothing | 0 | 1 |
| `coin` | item | a coin | chair cushion, coat, coin return, or the second kick | nothing | 0 | 12 |
| `tape` | item | a cassette | middle drawer | drawer2 | 2 | 3 |
| `handbookc` | item | the handbook | desk | nothing | 0 | 1 |
| `torch_dead` | item | a violet lamp without a battery | locker | lockeropen | 2 | 13 |
| `battery` | item | a nine-volt battery | smoke detector or wall clock | nothing | 0 | 14 |
| `torch` | item | the violet lamp | lamp and battery together | torch_dead + battery | 3 | 13 |
| `axe` | item | a fire axe | behind glass by the door | nothing | 0 | 6 |
| `extinguisher` | item | an extinguisher | by the door | nothing | 0 | 1 |
| `screwdriver` | item | a screwdriver | vending machine C3 | coin | 1 | 4 |
| `crisps` | item | crisps | vending machine A1 | coin | 1 | 2 |
| `chocolate` | item | chocolate | vending machine A2 | coin | 1 | 1 |
| `sandwich` | item | an egg sandwich | vending machine B1 | coin | 1 | 4 |
| `cola` | item | a cola | vending machine B2 | coin | 1 | 0 |
| `smallcan` | item | a can marked SMALL | vending machine D4 | coin | 1 | 4 |
| `pizza` | item | a pizza | the lift, twenty minutes after ringing | flyers | 1 | 2 |
| `redcard` | item | a red keycard | safe | safeopen | 2 | 1 |
| `signhalf` | item | half a sign | safe | safeopen | 2 | 1 |
| `duck` | item | a rubber duck | bottom drawer, fourth pull | nothing | 0 | 1 |
| `cat` | item | Miso | the floor, once she is in | catroom | 3 | 2 |

## The Shift

```mermaid
flowchart LR
  keycard["your keycard"]
  handbook(["ten rules; shift ends at six; locker = extension; password = your manager"])
  redcard["a red keycard"]
  axe["a fire axe"]
  cat["Miso"]
  mug_fish["Gerald in a mug"]
  battery["a nine-volt battery"]
  e_notforme>"001 Not For Me"]
  keycard --> e_notforme
  e_abandoned>"002 Abandoned Post"]
  keycard --> e_abandoned
  e_exemplary>"003 Exemplary"]
  handbook --> e_exemplary
  keycard --> e_exemplary
  e_endofshift>"004 End of Shift"]
  handbook --> e_endofshift
  keycard --> e_endofshift
  e_unpaid>"005 Unpaid"]
  handbook --> e_unpaid
  keycard --> e_unpaid
  e_overtime>"006 Overtime"]
  e_letgo>"007 Let Go"]
  e_promotion>"008 Promotion"]
  redcard --> e_promotion
  e_betweenfloors>"009 Between Floors"]
  axe --> e_betweenfloors
  e_stolecat>"010 Gross Misconduct (Cat)"]
  cat --> e_stolecat
  keycard --> e_stolecat
  e_stolefish>"011 Regional Has Left The Building"]
  mug_fish --> e_stolefish
  keycard --> e_stolefish
  e_fasthands>"012 Fast Hands"]
  e_longestshift>"013 The Longest Shift"]
  battery --> e_longestshift
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 001 | Not For Me | keycard | 1 | 2 | shown |
| 002 | Abandoned Post | keycard | 1 | 2 | shown |
| 003 | Exemplary | handbook + keycard | 1 | 4 | shown |
| 004 | End of Shift | handbook + keycard | 1 | 5 | shown |
| 005 | Unpaid | handbook + keycard | 1 | 3 | shown |
| 006 | Overtime | nothing | 1 | 4 | nudge |
| 007 | Let Go | nothing | 1 | 5 | shown |
| 008 | Promotion | redcard | 3 | 16 | shown |
| 009 | Between Floors | axe | 1 | 5 | nudge |
| 010 | Gross Misconduct (Cat) | cat + keycard | 4 | 10 | nudge |
| 011 | Regional Has Left The Building | mug_fish + keycard | 3 | 7 | nudge |
| 012 | Fast Hands | nothing | 1 | 12 | shown |
| 013 | The Longest Shift | battery | 1 | 4 | nudge |

## The Keypad

```mermaid
flowchart LR
  keyman(["0000 is the factory code; never enter 9999; keep away from liquids"])
  mails(["1234 is still active; the door keeps your time, not the clock's; 97.3"])
  plaque(["1961, and the door was already here"])
  tankplate(["Gerald is the Regional Manager, born 14 March"])
  badge(["0417"])
  handbook(["ten rules; shift ends at six; locker = extension; password = your manager"])
  memo(["7734, turn it upside down"])
  scratched(["0451"])
  knocks(["3, 1, 4, 2"])
  four(["9, 3, 6, 1"])
  coatnote(["the locker lamp shows hidden writing; two batteries in the room; four guards kept one number each"])
  days(["8395"])
  numbers(["6209"])
  mug_tea["a mug of tea"]
  mug_water["a mug of water"]
  e_factory>"014 Factory Settings"]
  keyman --> e_factory
  e_audit>"015 Security Audit"]
  mails --> e_audit
  e_ribbon>"016 Ribbon-Cutting"]
  plaque --> e_ribbon
  e_geraldsroom>"017 Birthday Boy"]
  tankplate --> e_geraldsroom
  e_personal>"018 Personal Effects"]
  badge --> e_personal
  e_tomorrow>"019 Tomorrow Morning"]
  handbook --> e_tomorrow
  e_hell>"020 Upside Down"]
  memo --> e_hell
  e_wronggame>"021 Wrong Game"]
  scratched --> e_wronggame
  e_counting>"022 Somebody Was Counting"]
  knocks --> e_counting
  e_reunion>"023 The Reunion"]
  four -->|1| e_reunion
  coatnote -->|1| e_reunion
  four -->|2| e_reunion
  e_zerodays>"024 Zero Days"]
  days --> e_zerodays
  e_punctual>"025 Punctual"]
  mails --> e_punctual
  e_rollover>"026 Rollover"]
  keyman --> e_rollover
  e_numberslady>"027 The Numbers"]
  numbers --> e_numberslady
  e_bruteforce>"028 Brute Force"]
  e_everynumber>"029 Every Number At Once"]
  mug_tea -->|1| e_everynumber
  keyman -->|1| e_everynumber
  mug_water -->|2| e_everynumber
  keyman -->|2| e_everynumber
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 014 | Factory Settings | keyman | 1 | 18 | shown |
| 015 | Security Audit | mails | 3 | 8 | shown |
| 016 | Ribbon-Cutting | plaque | 1 | 15 | shown |
| 017 | Birthday Boy | tankplate | 1 | 9 | nudge |
| 018 | Personal Effects | badge | 1 | 5 | nudge |
| 019 | Tomorrow Morning | handbook | 1 | 4 | nudge |
| 020 | Upside Down | memo | 1 | 21 | shown |
| 021 | Wrong Game | scratched | 4 | 4 | shown |
| 022 | Somebody Was Counting | knocks | 1 | 5 | nudge |
| 023 | The Reunion | four + coatnote **or** four | 5 | 28 | shown |
| 024 | Zero Days | days | 1 | 11 | nudge |
| 025 | Punctual | mails | 3 | 5 | nudge |
| 026 | Rollover | keyman | 1 | 8 | shown |
| 027 | The Numbers | numbers | 1 | 14 | shown |
| 028 | Brute Force | nothing | 1 | 40 | shown |
| 029 | Every Number At Once | mug_tea + keyman **or** mug_water + keyman | 2 | 4 | shown |

## The Locks

```mermaid
flowchart LR
  fingers(["7258, brightest first"])
  ironkey["an iron key"]
  shape(["an S"])
  plan(["number, shape and key at five o'clock, together"])
  brasskey["a little brass key"]
  matkey["a house key"]
  screwdriver["a screwdriver"]
  sleepposter(["z z"])
  uline(["a U"])
  doodle(["a square spiral that ends in the middle"])
  stars(["a kite of stars"])
  nolight{{"no bulb, no torch, no monitor"}}
  flapname(["MISO, with a very large M"])
  e_smallerdoor>"030 A Smaller Door"]
  fingers --> e_smallerdoor
  e_mops>"031 The Old-Fashioned Way"]
  ironkey --> e_mops
  e_wetpaint>"032 More Wall"]
  shape --> e_wetpaint
  e_behindyou>"033 Behind You"]
  fingers --> e_behindyou
  ironkey --> e_behindyou
  e_signage>"034 Signage"]
  fingers --> e_signage
  shape --> e_signage
  e_breathesin>"035 It Breathes In"]
  ironkey --> e_breathesin
  shape --> e_breathesin
  e_stillwarm>"036 Still Warm"]
  fingers --> e_stillwarm
  ironkey --> e_stillwarm
  shape --> e_stillwarm
  e_bothsides>"037 Both Sides"]
  plan --> e_bothsides
  ironkey --> e_bothsides
  shape --> e_bothsides
  e_upperbody>"038 Upper Body Strength"]
  e_wrongkey>"039 Wrong Key"]
  brasskey --> e_wrongkey
  e_spareKey>"040 Under the Mat"]
  matkey --> e_spareKey
  e_unhinged>"041 Unhinged"]
  screwdriver --> e_unhinged
  e_naproom>"042 Do Not Disturb"]
  sleepposter --> e_naproom
  e_itsyou>"043 It's U"]
  uline --> e_itsyou
  e_inward>"044 Inward"]
  doodle --> e_inward
  e_planetarium>"045 Planetarium"]
  stars --> e_planetarium
  nolight --> e_planetarium
  e_miso>"046 Miso's Room"]
  flapname --> e_miso
  e_smallest>"047 The Smallest Possible Secret"]
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 030 | A Smaller Door | fingers | 5 | 5 | shown |
| 031 | The Old-Fashioned Way | ironkey | 3 | 7 | shown |
| 032 | More Wall | shape | 3 | 3 | shown |
| 033 | Behind You | fingers + ironkey | 5 | 11 | shown |
| 034 | Signage | fingers + shape | 5 | 7 | shown |
| 035 | It Breathes In | ironkey + shape | 3 | 9 | shown |
| 036 | Still Warm | fingers + ironkey + shape | 5 | 13 | shown |
| 037 | Both Sides | plan + ironkey + shape | 6 | 34 | shown |
| 038 | Upper Body Strength | nothing | 1 | 10 | shown |
| 039 | Wrong Key | brasskey | 1 | 2 | nudge |
| 040 | Under the Mat | matkey | 1 | 5 | shown |
| 041 | Unhinged | screwdriver | 2 | 9 | shown |
| 042 | Do Not Disturb | sleepposter | 1 | 4 | nudge |
| 043 | It's U | uline | 5 | 3 | shown |
| 044 | Inward | doodle | 3 | 8 | shown |
| 045 | Planetarium | stars + nolight | 1 | 4 | nudge |
| 046 | Miso's Room | flapname | 1 | 10 | nudge |
| 047 | The Smallest Possible Secret | nothing | 1 | 9 | luck |

## The Buttons

```mermaid
flowchart LR
  countdown{{"sixty seconds and counting"}}
  keycard["your keycard"]
  cat["Miso"]
  slots(["seven tiny lights and four screws"])
  lockeropen{{"locker open"}}
  axe["a fire axe"]
  screwdriver["a screwdriver"]
  e_softboiled>"048 Soft-Boiled"]
  countdown --> e_softboiled
  e_showingoff>"049 Showing Off"]
  countdown --> e_showingoff
  e_paused>"050 Paused Indefinitely"]
  countdown --> e_paused
  e_notmyproblem>"051 Somebody Else's Problem"]
  countdown --> e_notmyproblem
  keycard --> e_notmyproblem
  e_compulsion>"052 Compulsion"]
  e_deadman>"053 Dead Man's Switch"]
  e_itwasthecat>"054 It Was the Cat"]
  cat --> e_itwasthecat
  e_inorder>"055 In Order"]
  slots --> e_inorder
  lockeropen --> e_inorder
  e_backwards>"056 Backwards"]
  slots --> e_backwards
  lockeropen --> e_backwards
  e_gold>"057 All of Them"]
  slots --> e_gold
  lockeropen --> e_gold
  e_overkill>"058 Overkill"]
  axe --> e_overkill
  e_followwire>"059 Follow the Wire"]
  screwdriver --> e_followwire
  slots --> e_followwire
  e_response>"060 Response Time"]
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 048 | Soft-Boiled | countdown | 1 | 2 | shown |
| 049 | Showing Off | countdown | 1 | 3 | nudge |
| 050 | Paused Indefinitely | countdown | 1 | 3 | nudge |
| 051 | Somebody Else's Problem | countdown + keycard | 1 | 4 | nudge |
| 052 | Compulsion | nothing | 1 | 26 | nudge |
| 053 | Dead Man's Switch | nothing | 1 | 2 | nudge |
| 054 | It Was the Cat | cat | 4 | 10 | shown |
| 055 | In Order | slots + lockeropen | 2 | 18 | shown |
| 056 | Backwards | slots + lockeropen | 2 | 18 | nudge |
| 057 | All of Them | slots + lockeropen | 2 | 19 | shown |
| 058 | Overkill | axe | 1 | 3 | nudge |
| 059 | Follow the Wire | screwdriver + slots | 2 | 10 | shown |
| 060 | Response Time | nothing | 1 | 8 | shown |

## The Telephone

```mermaid
flowchart LR
  doorext(["617"])
  ext(["304"])
  mumnumber(["555-0188"])
  flyers(["555-0142 for pizza, 555-0199 for the news desk"])
  letters(["somebody on the other side writes, and answers kindness"])
  e_hold>"061 Your Call Is Important To Us"]
  e_emergency>"062 Wasting Police Time"]
  e_longdistance>"063 Long Distance"]
  doorext --> e_longdistance
  e_foryou>"064 It's For You"]
  ext --> e_foryou
  e_mother>"065 Call Your Mother"]
  mumnumber --> e_mother
  e_press>"066 Press Coverage"]
  flyers --> e_press
  e_grievance>"067 Grievance"]
  e_employee>"068 Employee of the Month"]
  letters --> e_employee
  e_pauline>"069 Pauline Speaking"]
  e_confession>"070 False Confession"]
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 061 | Your Call Is Important To Us | nothing | 1 | 2 | outside |
| 062 | Wasting Police Time | nothing | 1 | 8 | outside |
| 063 | Long Distance | doorext | 5 | 10 | shown |
| 064 | It's For You | ext | 1 | 7 | nudge |
| 065 | Call Your Mother | mumnumber | 1 | 18 | shown |
| 066 | Press Coverage | flyers | 1 | 20 | shown |
| 067 | Grievance | nothing | 1 | 12 | none |
| 068 | Employee of the Month | letters | 2 | 8 | none |
| 069 | Pauline Speaking | nothing | 1 | 6 | shown |
| 070 | False Confession | nothing | 1 | 7 | shown |

## The Machines

```mermaid
flowchart LR
  commands(["OPEN DOOR, RUN DNO, REPLYALL, ROSTER, RECORDS, DELETE"])
  marzipan(["marzipan"])
  badge(["0417"])
  login{{"logged in"}}
  hiss(["static with a rhythm to it"])
  tape["a cassette"]
  e_sudo>"071 Asked Nicely, With Privileges"]
  commands --> e_sudo
  marzipan --> e_sudo
  e_deleted>"072 Record Not Found"]
  commands --> e_deleted
  badge --> e_deleted
  e_nestedgame>"073 Nested"]
  commands --> e_nestedgame
  e_replyall>"074 Reply All"]
  commands --> e_replyall
  e_roster>"075 Creative Accounting"]
  commands --> e_roster
  e_channelfour>"076 Channel Four"]
  e_nothinghappens>"077 Nothing Happens"]
  login --> e_nothinghappens
  e_disco>"078 Night Shift Disco"]
  e_goodlistener>"079 Good Listener"]
  hiss --> e_goodlistener
  e_sideb>"080 Side B"]
  tape --> e_sideb
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 071 | Asked Nicely, With Privileges | commands + marzipan | 4 | 13 | shown |
| 072 | Record Not Found | commands + badge | 3 | 12 | shown |
| 073 | Nested | commands | 3 | 5 | shown |
| 074 | Reply All | commands | 3 | 3 | shown |
| 075 | Creative Accounting | commands | 3 | 12 | shown |
| 076 | Channel Four | nothing | 1 | 7 | nudge |
| 077 | Nothing Happens | login | 2 | 2 | outside |
| 078 | Night Shift Disco | nothing | 1 | 12 | nudge |
| 079 | Good Listener | hiss | 1 | 10 | nudge |
| 080 | Side B | tape | 3 | 5 | shown |

## Through the Slot

```mermaid
flowchart LR
  ironkey["an iron key"]
  resign_signed["a signed resignation"]
  formtext(["return by hand to the relevant door"])
  handbookc["the handbook"]
  keycard["your keycard"]
  tape["a cassette"]
  torch["the violet lamp"]
  letters(["somebody on the other side writes, and answers kindness"])
  lockeropen{{"locker open"}}
  pizza["a pizza"]
  signhalf["half a sign"]
  brokensign(["the bottom half of the sign is missing"])
  small{{"about seven centimetres tall"}}
  handbook(["ten rules; shift ends at six; locker = extension; password = your manager"])
  e_handshake>"081 Handshake"]
  e_theirturn>"082 Their Turn"]
  ironkey --> e_theirturn
  e_accepted>"083 Accepted With Immediate Effect"]
  resign_signed --> e_accepted
  formtext --> e_accepted
  e_policy>"084 Company Policy"]
  handbookc --> e_policy
  e_identity>"085 Identity Theft"]
  keycard --> e_identity
  e_mixtape>"086 Mixtape"]
  tape --> e_mixtape
  e_lightreading>"087 Light Reading"]
  torch --> e_lightreading
  e_penpals>"088 Pen Pals"]
  letters --> e_penpals
  keycard --> e_penpals
  e_dingdong>"089 Ding Dong Ditch"]
  lockeropen --> e_dingdong
  e_twobits>"090 Two Bits"]
  e_knockknock>"091 Knock Knock"]
  e_please>"092 The Magic Word"]
  e_staring>"093 Staring Contest"]
  e_extralarge>"094 Extra Large"]
  pizza --> e_extralarge
  e_restofsign>"095 The Rest of the Sign"]
  signhalf --> e_restofsign
  brokensign --> e_restofsign
  e_throughflap>"096 Through the Flap"]
  small --> e_throughflap
  e_watchedpot>"097 Watched Pot"]
  handbook --> e_watchedpot
  e_delegation>"098 Delegation"]
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 081 | Handshake | nothing | 1 | 5 | shown |
| 082 | Their Turn | ironkey | 3 | 6 | nudge |
| 083 | Accepted With Immediate Effect | resign_signed + formtext | 3 | 5 | shown |
| 084 | Company Policy | handbookc | 1 | 6 | nudge |
| 085 | Identity Theft | keycard | 1 | 2 | nudge |
| 086 | Mixtape | tape | 3 | 4 | nudge |
| 087 | Light Reading | torch | 4 | 10 | nudge |
| 088 | Pen Pals | letters + keycard | 2 | 10 | shown |
| 089 | Ding Dong Ditch | lockeropen | 2 | 9 | nudge |
| 090 | Two Bits | nothing | 1 | 5 | outside |
| 091 | Knock Knock | nothing | 1 | 4 | shown |
| 092 | The Magic Word | nothing | 1 | 6 | shown |
| 093 | Staring Contest | nothing | 1 | 2 | nudge |
| 094 | Extra Large | pizza | 2 | 11 | nudge |
| 095 | The Rest of the Sign | signhalf + brokensign | 3 | 6 | shown |
| 096 | Through the Flap | small | 3 | 8 | shown |
| 097 | Watched Pot | handbook | 1 | 1 | nudge |
| 098 | Delegation | nothing | 1 | 3 | shown |

## Damage to Property

```mermaid
flowchart LR
  axe["a fire axe"]
  xmark(["X on a hollow bit of wall"])
  keycard["your keycard"]
  nolight{{"no bulb, no torch, no monitor"}}
  mug_tea["a mug of tea"]
  mug_water["a mug of water"]
  extinguisher["an extinguisher"]
  e_ow>"099 Ow"]
  axe --> e_ow
  e_longway>"100 The Long Way Round"]
  axe -->|1| e_longway
  xmark -->|1| e_longway
  axe -->|2| e_longway
  e_evacuation>"101 Evacuation Drill"]
  keycard --> e_evacuation
  e_highwater>"102 High Water"]
  e_failsafe>"103 Fail-Safe"]
  e_unlabelled>"104 Unlabelled"]
  e_eyesadjusted>"105 Eyes Adjusted"]
  nolight --> e_eyesadjusted
  e_freshcoat>"106 Loose Leaf"]
  e_coldstorage>"107 Cold Storage"]
  e_stuffy>"108 Stuffy"]
  e_naturallight>"109 Natural Light"]
  axe --> e_naturallight
  e_conductivity>"110 Conductivity"]
  mug_tea -->|1| e_conductivity
  mug_water -->|2| e_conductivity
  e_looting>"111 Smash and Grab"]
  axe --> e_looting
  e_camerashy>"112 Camera Shy"]
  extinguisher --> e_camerashy
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 099 | Ow | axe | 1 | 7 | shown |
| 100 | The Long Way Round | axe + xmark **or** axe | 1 | 7 | shown |
| 101 | Evacuation Drill | keycard | 1 | 3 | shown |
| 102 | High Water | nothing | 1 | 3 | shown |
| 103 | Fail-Safe | nothing | 1 | 3 | nudge |
| 104 | Unlabelled | nothing | 1 | 4 | shown |
| 105 | Eyes Adjusted | nolight | 1 | 2 | nudge |
| 106 | Loose Leaf | nothing | 1 | 26 | nudge |
| 107 | Cold Storage | nothing | 1 | 21 | nudge |
| 108 | Stuffy | nothing | 1 | 4 | nudge |
| 109 | Natural Light | axe | 1 | 5 | shown |
| 110 | Conductivity | mug_tea **or** mug_water | 2 | 4 | nudge |
| 111 | Smash and Grab | axe | 1 | 3 | nudge |
| 112 | Camera Shy | extinguisher | 1 | 2 | nudge |

## Around the Room

```mermaid
flowchart LR
  nolight{{"no bulb, no torch, no monitor"}}
  mug_tea["a mug of tea"]
  mug_water["a mug of water"]
  fishfood["fish food"]
  f6(["F6"])
  small{{"about seven centimetres tall"}}
  ventopen{{"air vent open"}}
  crisps["crisps"]
  chocolate["chocolate"]
  sandwich["an egg sandwich"]
  pizza["a pizza"]
  lockeropen{{"locker open"}}
  duck["a rubber duck"]
  coin["a coin"]
  handbook(["ten rules; shift ends at six; locker = extension; password = your manager"])
  e_dizzy>"113 Centrifuge"]
  e_asleep>"114 Asleep at the Door"]
  nolight --> e_asleep
  e_beanstalk>"115 Beanstalk"]
  mug_tea -->|1| e_beanstalk
  mug_water -->|2| e_beanstalk
  e_review>"116 Performance Review"]
  fishfood --> e_review
  e_pleaseopen>"117 Please Open"]
  e_afteryou>"118 After You"]
  e_likely>"119 Statistically Likely"]
  e_outofstock>"120 Out of Stock"]
  f6 --> e_outofstock
  e_ductwork>"121 Ductwork"]
  small --> e_ductwork
  ventopen --> e_ductwork
  e_scalemodel>"122 Scale Model"]
  small --> e_scalemodel
  e_underfoot>"123 Underfoot"]
  small --> e_underfoot
  e_lunchbreak>"124 Lunch Break"]
  crisps -->|1| e_lunchbreak
  chocolate -->|1| e_lunchbreak
  sandwich -->|1| e_lunchbreak
  pizza -->|2| e_lunchbreak
  crisps -->|2| e_lunchbreak
  chocolate -->|2| e_lunchbreak
  e_fifthcup>"125 Fifth Cup"]
  mug_tea --> e_fifthcup
  e_hideseek>"126 Hide and Seek"]
  lockeropen --> e_hideseek
  e_duet>"127 Duet"]
  duck --> e_duet
  e_onitsedge>"128 On Its Edge"]
  coin --> e_onitsedge
  e_everyrule>"129 Every Single Rule"]
  handbook -->|1| e_everyrule
  crisps -->|1| e_everyrule
  handbook -->|2| e_everyrule
  sandwich -->|2| e_everyrule
  handbook -->|3| e_everyrule
  mug_tea -->|3| e_everyrule
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 113 | Centrifuge | nothing | 1 | 20 | shown |
| 114 | Asleep at the Door | nolight | 1 | 6 | nudge |
| 115 | Beanstalk | mug_tea **or** mug_water | 2 | 10 | nudge |
| 116 | Performance Review | fishfood | 2 | 5 | nudge |
| 117 | Please Open | nothing | 1 | 2 | shown |
| 118 | After You | nothing | 1 | 6 | nudge |
| 119 | Statistically Likely | nothing | 1 | 5 | shown |
| 120 | Out of Stock | f6 | 5 | 19 | shown |
| 121 | Ductwork | small + ventopen | 3 | 14 | shown |
| 122 | Scale Model | small | 3 | 8 | shown |
| 123 | Underfoot | small | 3 | 7 | nudge |
| 124 | Lunch Break | crisps + chocolate + sandwich **or** pizza + crisps + chocolate | 2 | 20 | nudge |
| 125 | Fifth Cup | mug_tea | 2 | 12 | nudge |
| 126 | Hide and Seek | lockeropen | 2 | 8 | shown |
| 127 | Duet | duck | 1 | 17 | nudge |
| 128 | On Its Edge | coin | 1 | 5 | shown |
| 129 | Every Single Rule | handbook + crisps **or** handbook + sandwich **or** handbook + mug_tea | 2 | 32 | shown |

## The Console

```mermaid
flowchart LR
  drillposter(["III, I, II"])
  plaque(["1961, and the door was already here"])
  mails(["1234 is still active; the door keeps your time, not the clock's; 97.3"])
  e_allon>"130 Lit Up Like A Building"]
  e_drawadoor>"131 Draughtsman"]
  e_smile>"132 It Smiled First"]
  e_xmarks>"133 X"]
  e_goodpupil>"134 Good Pupil"]
  e_simondidnt>"135 Not What It Played"]
  e_liftoff>"136 Three, Two, One"]
  e_drill>"137 This Is A Drill"]
  drillposter --> e_drill
  e_bedrock>"138 Before The Hole"]
  e_delivery>"139 Delivery"]
  plaque --> e_delivery
  e_rolledover>"140 Rolled Over"]
  e_yourtime>"141 Hello From Here"]
  mails --> e_yourtime
  e_museumpiece>"142 Please Do Not Touch The Guard"]
  e_wesaid>"143 We Did Say"]
  e_blinkfirst>"144 It Blinked First"]
  e_resetting>"145 From The Top"]
  e_behindme>"146 Don't Turn Round"]
  e_offscreen>"147 Out Of Sight"]
  e_signal>"148 Signal"]
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 130 | Lit Up Like A Building | nothing | 1 | 55 | nudge |
| 131 | Draughtsman | nothing | 1 | 23 | none |
| 132 | It Smiled First | nothing | 1 | 18 | none |
| 133 | X | nothing | 1 | 19 | luck |
| 134 | Good Pupil | nothing | 1 | 31 | shown |
| 135 | Not What It Played | nothing | 1 | 9 | shown |
| 136 | Three, Two, One | nothing | 1 | 38 | nudge |
| 137 | This Is A Drill | drillposter | 1 | 4 | shown |
| 138 | Before The Hole | nothing | 1 | 27 | nudge |
| 139 | Delivery | plaque | 1 | 18 | nudge |
| 140 | Rolled Over | nothing | 1 | 17 | nudge |
| 141 | Hello From Here | mails | 3 | 19 | nudge |
| 142 | Please Do Not Touch The Guard | nothing | 1 | 26 | nudge |
| 143 | We Did Say | nothing | 1 | 8 | shown |
| 144 | It Blinked First | nothing | 1 | 6 | nudge |
| 145 | From The Top | nothing | 1 | 16 | nudge |
| 146 | Don't Turn Round | nothing | 1 | 4 | nudge |
| 147 | Out Of Sight | nothing | 1 | 5 | nudge |
| 148 | Signal | nothing | 1 | 10 | none |

## Outside the Room

```mermaid
flowchart LR
  keyman(["0000 is the factory code; never enter 9999; keep away from liquids"])
  plaque(["1961, and the door was already here"])
  badge(["0417"])
  e_instincts>"149 Good Instincts"]
  e_statue>"150 Statue"]
  e_lookedaway>"151 You Looked Away"]
  e_donotquit>"152 Do Not Quit"]
  e_cheater>"153 Round the Back"]
  e_coat>"154 Didn't Even Take Your Coat Off"]
  keyman -->|1| e_coat
  plaque -->|2| e_coat
  badge -->|3| e_coat
  e_habit>"155 Creature of Habit"]
  e_nothingleft>"156 Nothing Left To Open"]
```

| No. | Ending | Needs | Depth | Steps | Fair |
|---|---|---|---|---|---|
| 149 | Good Instincts | nothing | 1 | 1 | shown |
| 150 | Statue | nothing | 1 | 0 | nudge |
| 151 | You Looked Away | nothing | 1 | 1 | nudge |
| 152 | Do Not Quit | nothing | 1 | 1 | shown |
| 153 | Round the Back | nothing | 1 | 1 | outside |
| 154 | Didn't Even Take Your Coat Off | keyman **or** plaque **or** badge | 1 | 4 | nudge |
| 155 | Creature of Habit | nothing | 1 | 5 | nudge |
| 156 | Nothing Left To Open | every other ending | 7 | 2 | shown |

## Loose ends

**How deep the endings are** (things to find first, one after the other, plus the ending itself)

| Depth | Endings |
|---|---|
| 1 | 101 |
| 2 | 18 |
| 3 | 22 |
| 4 | 5 |
| 5 | 8 |
| 6 | 1 |
| 7 | 1 |

**How fair they are**

| | Endings |
|---|---|
| shown | 78 |
| nudge | 66 |
| outside | 5 |
| luck | 2 |
| none | 5 |

**Endings nobody could plausibly find without paying for the hint**

- 067 Grievance: nothing in the room gives extension 404
- 068 Employee of the Month: nothing in the room gives Control's extension, 101
- 131 Draughtsman: one exact picture out of 2^49; nothing in the room shows it
- 132 It Smiled First: one exact picture out of 2^49; nothing in the room shows it
- 148 Signal: nothing in the room suggests nine flashes

**Endings that need something you already know from outside the game**

- 061 Your Call Is Important To Us
- 062 Wasting Police Time: 999, 911 or 112, in any mixture
- 077 Nothing Happens: nothing in the room says XYZZY
- 090 Two Bits
- 153 Round the Back

**Objects that matter to one ending only**

- Mug of Gerald: 011 Regional Has Left The Building
- Resignation form: 083 Accepted With Immediate Effect
- Signed resignation: 083 Accepted With Immediate Effect
- Key from under the mat: 040 Under the Mat
- Handbook: 084 Company Policy
- Extinguisher: 112 Camera Shy
- Chocolate: 124 Lunch Break
- Red keycard: 008 Promotion
- Half a sign: 095 The Rest of the Sign
- Rubber duck: 127 Duet

**Dead ends: things to find that no ending needs**

- `cola`: a cola (vending machine B2)

**Writing under the violet lamp that leads nowhere, on purpose:** WHO IS THIS SIGN FOR and *it is a different room every time* (door), *stop looking up here and go to sleep* (ceiling), *nobody ever comes back for their coat* (lift), *knock harder than that* (window), *the paper is not blank* (north wall), *it stands where you stood* (south wall), and one set of bare footprints from the door to the lift. *fingers fade. brightest = first* (desk) explains the keypad. These are placed in `game/view/ink.gd` and drawn in `art/uvprints.py`; only some of them are in `Texts.UV`.

## The desk with covers

What changes when `GameRules.PANELS` is on: ten covers, the clues that open them, and new clues for endings that had none. An empty way ("nothing") means it can be done straight away.

```mermaid
flowchart LR
  phonecard(["101, 118, 250, 404, 418, 0"])
  calendar(["December 1987"])
  cards(["0418: in 06:00, out 06:00"])
  binders(["seven binders: knocks, complaints, cats, the door, and one not to read"])
  from_chair(["turn everything off, stay sitting"])
  torch["the violet lamp"]
  drawer_side(["it joins in after twelve"])
  corners(["four corners, brightest first"])
  mugdoor(["chalk at one, counting at two"])
  mug["a mug"]
  steam(["a U"])
  mug_tea["a mug of tea"]
  canteen(["a card in E5"])
  relief(["nine flashes at the door"])
  stores(["a battery for a form number"])
  resign["a resignation form"]
  alterations(["1977 was before the covers"])
  handbookc["the handbook"]
  pencilgrid(["a door, with a handle"])
  panel_array{{"lamps uncovered"}}
  yearslip(["1900, 1960, 2000, 2099, and one not to check"])
  panel_year{{"year tray out"}}
  channel5{{"the knob goes round to five"}}
  screwdriver["a screwdriver"]
  label8162(["8162"])
  panel_eye{{"leaves parted"}}
  thru(["the other guard, by telephone"])
  panel_line{{"line selector uncovered"}}
  card["a card"]
  coin["a coin"]
  card_signed["a signed card"]
  pen["a pen"]
  panel_shape{{"glass uncovered"}}
  panel_colour{{"colours turned over"}}
  panel_keys{{"keys raised"}}
  panel_lid{{"plate off the lid"}}
  cola["a cola"]
  nolight{{"no bulb, no torch, no monitor"}}
  panel_reset{{"lever uncovered"}}
  brasskey["a little brass key"]
  panel_logger{{"tape deck uncovered"}}
  tape["a cassette"]
  torch --> from_chair
  torch --> drawer_side
  torch --> corners
  mug --> mugdoor
  mug_tea --> steam
  binders --> canteen
  phonecard --> relief
  phonecard --> stores
  resign --> stores
  handbookc --> alterations
  panel_array --> pencilgrid
  panel_year --> yearslip
  screwdriver --> channel5
  channel5 --> label8162
  panel_eye --> label8162
  panel_line --> thru
  coin --> card
  canteen --> card
  card --> card_signed
  pen --> card_signed
  phonecard -->|2| panel_shape
  phonecard -->|2| panel_array
  phonecard -->|1| panel_keys
  calendar -->|1| panel_year
  phonecard -->|2| panel_year
  coin -->|1| panel_lid
  screwdriver -->|2| panel_lid
  cola -->|3| panel_lid
  phonecard -->|4| panel_lid
  nolight -->|1| panel_eye
  brasskey -->|2| panel_reset
  corners -->|1| panel_logger
  tape -->|2| panel_logger
  label8162 -->|1| panel_line
  phonecard -->|3| panel_line
```

| Thing | What | Where | Needs | Depth |
|---|---|---|---|---|
| `phonecard` | 101, 118, 250, 404, 418, 0 | card under the telephone | nothing | 0 |
| `calendar` | December 1987 | noticeboard | nothing | 0 |
| `cards` | 0418: in 06:00, out 06:00 | punch card rack | nothing | 0 |
| `binders` | seven binders: knocks, complaints, cats, the door, and one not to read | shelf | nothing | 0 |
| `from_chair` | turn everything off, stay sitting | violet: only legible from the chair | torch | 4 |
| `drawer_side` | it joins in after twelve | violet: inside the bottom drawer | torch | 4 |
| `corners` | four corners, brightest first | violet: a blank plate on the desk | torch | 4 |
| `mugdoor` | chalk at one, counting at two | a mug against the door | mug | 1 |
| `steam` | a U | a hot mug in front of the mirror | mug_tea | 2 |
| `canteen` | a card in E5 | radio, 104.2 | binders | 1 |
| `relief` | nine flashes at the door | extension 418 | phonecard | 1 |
| `stores` | a battery for a form number | extension 250 | phonecard + resign | 2 |
| `alterations` | 1977 was before the covers | last page of the handbook, steamed open | handbookc | 1 |
| `pencilgrid` | a door, with a handle | inside of the plate over the lamps | panel_array | 2 |
| `yearslip` | 1900, 1960, 2000, 2099, and one not to check | tray of the year counter | panel_year | 2 |
| `channel5` | the knob goes round to five | stop screw of the channel knob | screwdriver | 2 |
| `label8162` | 8162 | channel five, with the eye open | channel5 + panel_eye | 3 |
| `thru` | the other guard, by telephone | line selector on THRU | panel_line | 2 |
| `card` | a card | vending machine E5 | coin + canteen | 2 |
| `card_signed` | a signed card | sign it with the pen | card + pen | 3 |
| `panel_shape` | glass uncovered | channel two, or Works | nothing **or** phonecard | 1 |
| `panel_array` | lamps uncovered | with the desk switched off, or Works | nothing **or** phonecard | 1 |
| `panel_colour` | colours turned over | music on the radio, or on hold | nothing | 1 |
| `panel_keys` | keys raised | ask Control, or pull the alarm | phonecard **or** nothing | 1 |
| `panel_year` | year tray out | 1987 on the keypad, or Works | calendar **or** phonecard | 1 |
| `panel_lid` | plate off the lid | a coin, the screwdriver, cola, or Works | coin **or** screwdriver **or** cola **or** phonecard | 1 |
| `panel_eye` | leaves parted | complete dark, or the DOOR MAG breaker | nolight **or** nothing | 1 |
| `panel_reset` | lever uncovered | three mistakes, or the brass key | nothing **or** brasskey | 1 |
| `panel_logger` | tape deck uncovered | four corners in order, or the cassette | corners **or** tape | 3 |
| `panel_line` | line selector uncovered | 8162, five o'clock, or Works | label8162 **or** nothing **or** phonecard | 1 |

**Endings that change**

| No. | Ending | Ways | Depth | Fair |
|---|---|---|---|---|
| 014 | Factory Settings | keyman + panel_reset | 1 → 2 | shown |
| 016 | Ribbon-Cutting | plaque + panel_year | 1 → 2 | shown |
| 019 | Tomorrow Morning | handbook **or** cards | 1 → 1 | nudge → shown |
| 022 | Somebody Was Counting | knocks **or** mugdoor **or** binders | 1 → 1 | nudge → shown |
| 023 | The Reunion | four + names + panel_year | 5 → 5 | shown |
| 032 | More Wall | shape + panel_shape **or** thru + panel_shape **or** mugdoor + panel_shape | 3 → 2 | shown |
| 034 | Signage | fingers + shape + panel_shape | 5 → 5 | shown |
| 035 | It Breathes In | ironkey + shape + panel_shape | 3 → 3 | shown |
| 036 | Still Warm | fingers + ironkey + shape + panel_shape | 5 → 5 | shown |
| 037 | Both Sides | plan + ironkey + shape + panel_shape **or** thru + fingers + ironkey + panel_shape | 6 → 5 | shown |
| 042 | Do Not Disturb | sleepposter + panel_shape | 1 → 2 | nudge |
| 043 | It's U | uline + panel_shape **or** steam + panel_shape | 5 → 3 | shown |
| 044 | Inward | doodle + panel_shape | 3 → 3 | shown |
| 045 | Planetarium | stars + nolight + panel_shape | 1 → 2 | nudge |
| 046 | Miso's Room | flapname + cat + panel_shape | 1 → 4 | nudge |
| 047 | The Smallest Possible Secret | smallcan + panel_shape | 1 → 2 | luck |
| 061 | Your Call Is Important To Us | phonecard | 1 → 1 | outside → shown |
| 067 | Grievance | phonecard + doorext | 1 → 5 | none → shown |
| 068 | Employee of the Month | letters + phonecard | 2 → 2 | none → shown |
| 070 | False Confession | phonecard + extinguisher | 1 → 1 | shown |
| 077 | Nothing Happens | login + binders | 2 → 2 | outside → shown |
| 090 | Two Bits | binders | 1 → 1 | outside → nudge |
| 114 | Asleep at the Door | from_chair + nolight **or** nolight | 1 → 1 | nudge → shown |
| 127 | Duet | duck **or** duck + drawer_side | 1 → 1 | nudge → shown |
| 130 | Lit Up Like A Building | picture + panel_array | 1 → 2 | nudge |
| 131 | Draughtsman | pencilgrid + picture + panel_array | 1 → 3 | none → shown |
| 132 | It Smiled First | binders + picture + panel_array | 1 → 2 | none → shown |
| 133 | X | picture + panel_array | 1 → 2 | luck |
| 134 | Good Pupil | panel_colour | 1 → 2 | shown |
| 135 | Not What It Played | panel_colour | 1 → 2 | shown |
| 136 | Three, Two, One | live + panel_year + panel_line + panel_keys | 1 → 7 | nudge |
| 137 | This Is A Drill | drillposter + panel_keys | 1 → 2 | shown |
| 138 | Before The Hole | yearslip + files + panel_year | 1 → 4 | nudge → shown |
| 139 | Delivery | yearslip + files + pen + panel_year | 1 → 4 | nudge → shown |
| 140 | Rolled Over | yearslip + files + battery + panel_year | 1 → 4 | nudge → shown |
| 141 | Hello From Here | yearslip + files + panel_year | 3 → 4 | nudge |
| 142 | Please Do Not Touch The Guard | yearslip + files + panel_year | 1 → 4 | nudge → shown |
| 143 | We Did Say | panel_lid | 1 → 2 | shown |
| 144 | It Blinked First | panel_eye | 1 → 2 | nudge |
| 145 | From The Top | panel_reset | 1 → 2 | nudge |
| 148 | Signal | relief **or** binders | 1 → 1 | none → shown |

| Depth | Endings (without the last one) |
|---|---|
| 1 | 67 |
| 2 | 41 |
| 3 | 22 |
| 4 | 11 |
| 5 | 13 |
| 7 | 1 |

| Fair | Endings (without the last one) |
|---|---|
| shown | 92 |
| nudge | 59 |
| outside | 2 |
| luck | 2 |
| none | 0 |

**New things that no ending needs:** `corners`, `canteen`, `stores`, `card`, `card_signed`, `panel_logger`. They lead to other clues, to trust, to the tape deck or to nothing.
