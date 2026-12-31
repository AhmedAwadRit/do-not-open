# Every text in the game: where it stands and what state it is in

Three kinds: **sheets** (printed on models), **papers** (read close up), **glass** (captions and prompts; see `UI_DESIGN_SYSTEM.md`).

## How it is checked

| Check | Command | Fails when |
|---|---|---|
| a print fits its own label | `python art/prints.py` | a word leaves the margin of its print: nothing is written then |
| a print lies right on its model | `python art/check_prints.py` | a model uses a place on the sheet where that print no longer is (STALE) or shows it reversed (MIRRORED). It also names what is stretched, buried, hanging over an edge or floating |
| every paper, form, report and caption | `bash tools/gd.sh --headless --script res://tests/sheets.gd` | one line passes the margin of its paper, is under 14 px at 720p, stands on another, is covered or has a ruled line through it, when the sheet itself is hidden, or a caption needs more than two lines. It has to find six planted faults first |

Last results are at the end of this file.

## What was wrong

1. **One sheet of 1024 x 1024 for everything**, read without smoothing, with letters 7 to 12 pixels high and a hard edge. That is why the labels under the console looked cut in half (owner's picture `1_console_camera.png`): the strokes were thinner than a pixel, and nearest filtering dropped rows of them. The geometry and the sheet agreed; it was not a stale atlas.
2. **Prints pressed into other shapes.** The binder spines are squeezed to 0.72 of their width, the sandwich label is stretched to 1.95. Still so in the models that have not been exported again; `check_prints.py` lists them.
3. **Blank sheets** as wall paper (`2_room.png`). There are now thirty different documents; two of them are blank on purpose, a folded form and a sheet that was once a ball.
4. **Pages without a margin rule.** Text on the clipboard was set in one face at one size and ran under the clip or off the edge when it was long. Each paper now has its margins, and the size is chosen so that the text fits, never below 14 px at 720p.
5. **Captions** in yellow, any number of lines, three on top of each other (`6_pink_room_guard.png`). See the design system.

## Papers you hold

Each is set on its own stock from `game/assets/doc/`. "Lines" is how the hand or machine behaves.

| Document | Stock | Set in | How it is made |
|---|---|---|---|
| Handbook, 7 pages | book page, binding shadow, folio | Century Schoolbook, justified, running head | rules crossed out in biro when they are broken; page 7 is ruled for notes and has three hands |
| Handbook, what was stuck in later | foolscap | typewriter | "Not to be removed" |
| DoorMaster leaflet | glossy, blue band | Avant Garde, red squares | 1986, imported |
| Note in the coat | torn off a wire pad | hand (Ines) on the lines | biro |
| Drawing on the envelope | brown envelope, tea ring | pencil | one line through nine dots, words below |
| Form R-1 | HMSO form, two holes | Times, Helvetica captions, ruled boxes | tick one: the door, the hours, the door |
| Plaque | brass plate, four screws | Times, spaced, filled black | light edge under each letter |
| Half a sign | torn enamel | Archivo, on the plate itself | broken along the top |
| Photograph | colour print, and its back | hand | what is in the picture is on a typed strip |
| Tag | luggage tag, eyelet | hand | |
| Card under the telephone | buff card, red head | Courier numbers, typed names | last line scribbled out |
| Alterations to Desk 11 | foolscap, punched | typewriter, years in the margin | carbon grain |
| Year slip | till roll, torn | clerk's hand | |
| Time cards | buff, corner cut | line printer in red boxes, each stamp a little off | |
| Calendar | hinge maker's gift | printed picture | days crossed off |
| Binder 1961 to 1970 | ledger, red margin | three hands in turn | a question in green about the gap |
| Binder 1971 to 1980 | foolscap, then squared paper | typewriter; pencil lamps | SEEN |
| Binder 1981 | green-bar listing | line printer | `*** NO FURTHER ENTRIES ***` |
| Binder of knocks | reporter's pad | tall hand | |
| Complaints | form C-3, two columns | typed on the left, red marker on the right | |
| Cats | scrap, stained | quick hand | paw marks |
| Do not open list | squared paper | plain hand; one page in red capitals | |
| Birthday card | yellow card, printed door | fat face in two inks out of register | |
| Letters from the other side | thin blue paper, folded small | old hand, plum ink | a line through nine dots on one of them |
| Break, B-9 | form | Times, Helvetica | ticks |
| Adjustment, G-2 | form, five parts | Times, Helvetica | ticks, pen marks on scales, a specimen of the captions |
| Incident report, I-7 | buff card, hole | condensed heading, typewriter | typed as you watch, stamped FILED or AGAIN |
| Drawer of reports | ledger | Courier | black lines; a slip clipped over the page |
| Notebook | squared paper | your hand | new lines are still wet |

`T` shows the words of any of them in plain type.

## Sheets

Eight pages, listed with every print below. Every print keeps its name, its shape and, once placed, its place (`art/print_layout.json`): a change to one never moves another. Around each there are at least 8 pixels of its own edge colour.

### pr_ink

Straight on the surface: screened, stencilled, written. No ground, only ink.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `key_0`, `key_1`, `key_2`, `key_3`, `key_4`, `key_5`, `key_6`, `key_7`, `key_8`, `key_9`, `key_C`, `key_star` | 36 x 36 | 7.2 | keypad legend, screened, green |
| `roman_1`, `roman_2`, `roman_3` | 36 x 36 | 7.2 | drill button, slab serif, red |
| `n_1`, `n_2`, `n_3`, `n_4`, `n_5`, `n_6`, `n_7` | 12 x 13 | 19.2 | hidden button, routed figure, red |
| `arrow_left`, `arrow_right` | 59 x 29 | 5.7 | year buttons, red |
| `scratch` | 300 x 42 | 5.0 | biro on steel: DON'T TURN ROUND |
| `scratch2` | 156 x 28 | 6.7 | biro: is it still there |
| `tally` | 120 x 34 | 7.7 | biro: twenty-four strokes |
| `miso` | 91 x 46 | 5.8 | paint marker on the bowl: MISO |
| `post` | 100 x 20 | 9.8 | embossed: LETTERS |
| `push` | 55 x 20 | 8.6 | PULL, on a lever that is pushed |
| `mat` | 495 x 218 | 2.4 | worn mat pile: NO |
| `intercom` | 60 x 18 | 9.1 | engraved: SPEAK |
| `v_A`, `v_B`, `v_C`, `v_D`, `v_E`, `v_F`, `v_1`, `v_2`, `v_3`, `v_4`, `v_5`, `v_6` | 19 x 19 | 11.7 | vending key legend, white |
| `punch` | 100 x 22 | 9.1 | engraved: PUNCH IN |
| `box_a` | 197 x 29 | 5.7 | stencil on cardboard |
| `box_b` | 220 x 29 | 5.7 | stencil on cardboard |
| `up` | 59 x 70 | 5.2 | stencil arrow |
| `d4` | 55 x 31 | 9.0 | stencil, half sprayed: D4 |
| `lift11` | 72 x 38 | 6.0 | -11, red |
| `smiley` | 51 x 51 | 8.2 | felt pen, on the back of the eye poster |
| `i_mug` | 63 x 25 | 16.9 | on a thing you can carry |
| `keys` | 150 x 52 | 4.0 | keyboard legends of the old terminal |

### pr_label

Engraved plates, Dymo, small cards.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `l_reset`, `l_shape`, `l_locks` | 65 x 16 | 11.4 | desk plate, engraved black over white |
| `l_number` | 82 x 16 | 11.4 | desk plate, engraved black over white |
| `l_metal` | 67 x 16 | 11.4 | desk plate, engraved black over white |
| `l_year` | 55 x 16 | 11.4 | desk plate, engraved black over white |
| `l_channel` | 90 x 16 | 11.4 | desk plate, engraved black over white |
| `l_picture` | 83 x 16 | 11.4 | desk plate, engraved black over white |
| `l_onoff`, `l_order` | 89 x 16 | 11.4 | desk plate, engraved black over white |
| `l_nopress` | 138 x 16 | 11.4 | desk plate, engraved black over white |
| `l_repeat` | 172 x 16 | 11.4 | desk plate, engraved black over white |
| `l_view` | 49 x 16 | 11.4 | desk plate, engraved black over white |
| `l_sec` | 91 x 16 | 11.4 | desk plate, engraved black over white |
| `l_desk11` | 76 x 16 | 11.4 | desk plate, engraved black over white |
| `menu_settings` | 74 x 12 | 15.0 | title box, engraved |
| `menu_reports` | 70 x 12 | 15.0 | title box, engraved |
| `menu_exit` | 36 x 12 | 15.0 | title box, engraved |
| `p_shape` | 158 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_array` | 172 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_keys` | 226 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_year` | 104 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_lid` | 146 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_eye` | 154 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_reset` | 78 x 30 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_line` | 58 x 18 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_isolator` | 112 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_out` | 34 x 13 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_works` | 48 x 13 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_thru` | 40 x 13 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_colour` | 196 x 12 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `p_logger` | 84 x 16 | 11.0 | panel engraving, white in a coloured plate, corner screws on the long ones |
| `f_lights`, `f_maglock`, `f_lift`, `f_vent`, `f_console`, `f_mystery` | 80 x 21 | 11.6 | fuse name, Dymo, one colour a circuit |
| `gerald` | 150 x 42 | 8.6 | engraved brass: REGIONAL MANAGER |
| `fireaxe` | 261 x 64 | 4.1 | BREAK GLASS |
| `firealarm` | 95 x 73 | 7.7 | cast red box |
| `extlabel` | 85 x 120 | 8.0 | extinguisher, instructions |
| `danger` | 119 x 95 | 8.2 | triangle and words |
| `ext304` | 85 x 22 | 11.5 | desk telephone number card |
| `therm` | 130 x 56 | 7.4 | thermometer scale |
| `boxlabel` | 180 x 102 | 4.7 | carton label, HINGES |
| `hatchtag` | 148 x 52 | 6.0 | luggage tag, please open |
| `dy_notyours`, `dy_stairs` | 65 x 9 | 15.2 | Dymo tape, letters stretched white |
| `dy_kettle` | 46 x 9 | 15.2 | Dymo tape, letters stretched white |
| `dy_music` | 59 x 9 | 15.2 | Dymo tape, letters stretched white |
| `dy_order` | 84 x 9 | 15.2 | Dymo tape, letters stretched white |
| `dy_lamp` | 71 x 9 | 15.2 | Dymo tape, letters stretched white |
| `dy_listen` | 78 x 9 | 15.2 | Dymo tape, letters stretched white |

### pr_plate

Enamel, brass, dials, spines.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `sign` | 700 x 271 | 3.3 | vitreous enamel, chipped to rust at the screws: DO NOT OPEN |
| `signhalf` | 700 x 157 | 3.3 | the lower half of an older sign |
| `plaque` | 250 x 108 | 5.8 | brass, engraved and filled: IN MEMORY OF YOUR PATIENCE |
| `days` | 601 x 240 | 2.8 | enamel board with a slot: DAYS SINCE LAST INCIDENT |
| `stripes` | 400 x 40 | 4.8 | hazard paint |
| `clock` | 286 x 286 | 3.3 | dial: the 11 is where 11 is, the maker is Tock & Son |
| `spine_0`, `spine_1`, `spine_2`, `spine_3`, `spine_4`, `spine_5`, `spine_6` | 62 x 250 | 4.2 | ring binder spine, typed or written slip behind film |
| `handbook` | 162 x 218 | 5.7 | cloth board, blocked in gold |
| `vendtop` | 720 x 194 | 2.8 | lit from behind: an acrylic panel, screened from the back in 1979 |
| `eye` | 96 x 96 | 4.0 | artwork of the eye |
| `cards` | 90 x 60 | 8.0 | punched cards by the clock |

### pr_wall

Wall papers 0 to 19.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `paper_0` | 210 x 284 | 3.5 | a works order, typed on a form that was made for something else |
| `paper_1` | 210 x 284 | 3.5 | ruled with a ruler by somebody who cares |
| `paper_2` | 210 x 284 | 3.5 | torn out of the evening paper |
| `paper_3` | 210 x 284 | 3.5 | what the poster on the noticeboard is a poster of |
| `paper_4` | 210 x 284 | 3.5 | telephone exchange engineer's card, buff, ruled in red and blue |
| `paper_5` | 210 x 284 | 3.5 | letterpress, whatever type was in the case |
| `paper_6` | 210 x 284 | 3.5 | nine-pin printer, paper with the strips still on |
| `paper_7` | 210 x 284 | 3.5 | drawn in crayon, copied, put up everywhere. There is only one everywhere |
| `paper_8` | 210 x 284 | 3.5 | violet, stencil cut on a typewriter with a script ball |
| `paper_9` | 210 x 284 | 3.5 | a card from the lift makers, 1934, deco, moved from another building |
| `paper_10` | 210 x 284 | 3.5 | white on blue: the drawing the door was not made from |
| `paper_11` | 210 x 284 | 3.5 | optician's chart. Read it from the chair |
| `paper_12` | 210 x 284 | 3.5 | back of a brown envelope: somebody has been up and down the dial |
| `paper_13` | 210 x 284 | 3.5 | engraved letterhead, electric typewriter, a very important secretary |
| `paper_14` | 210 x 284 | 3.5 | stencilled onto the back of a carton |
| `paper_15` | 210 x 284 | 3.5 | somebody's child was asked to draw where they work |
| `paper_16` | 210 x 284 | 3.5 | from a magazine: the night sky over a place that has one |
| `paper_17` | 210 x 284 | 3.5 | Welfare, 1974: a two-colour poster about sitting |
| `paper_18` | 210 x 284 | 3.5 | guard 0416's card. It was not collected |
| `paper_19` | 210 x 284 | 3.5 | carbon copy, third sheet down |

### pr_paper

Wall papers 20 to 29, forms, telex.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `paper_20` | 210 x 284 | 3.5 | a very soft letter about leave |
| `paper_21` | 210 x 284 | 3.5 | pink copy of a job sheet: one cover a night |
| `paper_22` | 210 x 284 | 3.5 | sweepstake, in everybody's handwriting |
| `paper_23` | 210 x 284 | 3.5 | printed by the government, corrected by a guard |
| `paper_24` | 210 x 284 | 3.5 | mimeographed typescript under a rubber stamp |
| `paper_25` | 210 x 284 | 3.5 | the evening paper, 1964: the page the binder has lost |
| `paper_26` | 210 x 284 | 3.5 | a page of music. Somebody has coloured the notes in |
| `paper_27` | 210 x 284 | 3.5 | Quality, 1986: a poster with a graph on it |
| `paper_28` | 210 x 284 | 3.5 | a blank form, folded in three, faint |
| `paper_29` | 210 x 284 | 3.5 | a blank sheet, once a ball |
| `form_0` | 210 x 284 | 4.2 | a printed return, as the Stationery Office would have set it |
| `form_1` | 210 x 284 | 4.2 | the shift log: one ruled sheet, four people |
| `form_2` | 210 x 284 | 4.2 | run off on a spirit duplicator: violet, damp, smells of pear drops |
| `form_3` | 210 x 284 | 4.2 | line printer on tractor paper, green bars, half an inch of holes down each side |
| `telex` | 210 x 176 | 4.2 | five-unit tape machine, all capitals |

### pr_board

Noticeboard and cabinet.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `po_eye` | 300 x 390 | 2.7 | a security poster in three inks: the pupil is a lens, and you are in it |
| `po_drill` | 206 x 206 | 4.9 | the numerals sit well clear of the pin and the fold: somebody will need them |
| `po_asleep` | 176 x 244 | 4.8 | two-colour lino, printed by somebody in Welfare |
| `po_mush` | 165 x 73 | 7.3 | a picture postcard. Somebody up there has weather |
| `po_cal` | 175 x 205 | 5.8 | the year a hinge maker gave away. The first of December 1987 was a Tuesday |
| `po_pizza` | 160 x 202 | 5.2 | two inks on yellow stock, badly lined up |
| `po_tips` | 155 x 193 | 5.2 | copied from a copy of a copy, with the number to tear off along the bottom |
| `po_memo` | 175 x 230 | 5.2 | an Imperial with a tired ribbon |
| `leaflet` | 110 x 145 | 6.2 | DoorMaster: 1986, imported, very proud |
| `po_map` | 176 x 211 | 5.0 | an ammonia print from the drawing office: blue lines on a blue-grey ground |
| `photo` | 120 x 92 | 7.5 | a colour snap, 1987: you and your mother, squinting, by the sea |
| `dont` | 130 x 109 | 6.8 | card, felt pen, taped on: do not |
| `i_form` | 156 x 208 | 4.6 | on a thing you can carry |

### pr_goods

Packets, tickets, things you carry.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `po_busy` | 85 x 107 | 9.8 | a sticker |
| `pk_0` | 84 x 109 | 8.6 |  |
| `pk_1` | 84 x 109 | 8.6 |  |
| `pk_2` | 84 x 109 | 8.6 |  |
| `pk_3` | 84 x 109 | 8.6 |  |
| `pk_4` | 84 x 109 | 8.6 |  |
| `pk_5` | 84 x 109 | 8.6 |  |
| `i_cola`, `i_small` | 46 x 34 | 18.0 | on a thing you can carry |
| `i_guard` | 84 x 52 | 16.6 | the photograph is of the back of your head |
| `i_red` | 84 x 52 | 13.8 | on a thing you can carry |
| `i_food` | 46 x 41 | 17.4 | on a thing you can carry |
| `i_tape` | 92 x 58 | 13.1 | on a thing you can carry |
| `i_batt` | 26 x 40 | 22.0 | on a thing you can carry |
| `i_pizza` | 326 x 326 | 4.1 | on a thing you can carry |
| `tick_1`, `tick_2`, `tick_3`, `tick_4` | 38 x 26 | 13.8 | price ticket, marker |

### pr_room

Fittings.

| Print | Real size, mm | Pixels per mm | What it is |
|---|---|---|---|
| `maker` | 190 x 72 | 8.0 | cast, so the letters stand up out of a pitted ground |
| `tag_1`, `tag_2`, `tag_3`, `tag_4` | 44 x 44 | 11.0 | valve tag, stamped brass |
| `kbd` | 330 x 118 | 7.0 | keyboard legends, worn where fingers go |
| `badge` | 60 x 11 | 16.0 | chrome script: Monologue 22 |
| `dl_1`, `dl_2`, `dl_3` | 78 x 28 | 11.0 | door label |
| `loadplate` | 150 x 60 | 8.0 | cast plate, load of the hatch |
| `fusechart` | 210 x 150 | 8.0 | typed chart inside the fuse box door |
| `gascap` | 90 x 70 | 9.0 | HIGHLY FLAMMABLE, propane |
| `toolbox` | 160 x 32 | 8.0 | stencil: WORKS, DESK 11 |
| `exttag` | 50 x 90 | 11.0 | inspection tag, dates stop in 1985 |
| `radiobadge` | 60 x 10 | 16.0 | Murmur |
| `fanbadge` | 26 x 26 | 16.0 | LULL |
| `kettlebadge` | 30 x 14 | 16.0 | Boyle |
| `swept` | 120 x 60 | 6.0 | chalk: SWEPT 4/3 |
| `parcel` | 90 x 58 | 10.0 | Stores' label on a small parcel: buff gum paper, a box to a line, filled in by somebody in a hurry |
| `phoneedge` | 60 x 14 | 14.0 | what shows of the card under the telephone: its last line, which somebody has crossed out hard |
| `dy_line` | 64 x 11 | 16.0 | Dymo tape, letters stretched white |
| `formwork` | 260 x 60 | 5.0 | carpenter's pencil, upside down |

## Violet-lamp writing

36 pieces on one sheet of 4096 (`uv.png`, `uv.json`), drawn by `art/uvprints.py` with fingers, brushes, chalk and pens at 1,600 to 3,000 pixels a metre. Where they are: `UV_PUZZLE_SYSTEM.md`.

## Prints on the models

Written by `python art/check_prints.py --table FILE`. "print" is the old sheet: those models take the new pages when they are exported again.

| Model | Part | Print | Size, mm | Pixels per mm | Sheet | Measured |
|---|---|---|---|---|---|---|
| bits | bits | `box_a` | 200 × 30 | 5.6 | pr_ink | ok |
| bits | bits | `up` | 55 × 65 | 5.6 | pr_ink | GAP 8 mm |
| bits | bits | `box_b` | 190 × 25 | 6.6 | pr_ink | ok |
| bits | bits | `boxlabel` | 140 × 79 | 6.0 | pr_label | ok |
| bits | bits | `toolbox` | 160 × 32 | 8.0 | pr_room | ok |
| bits | bits | `gascap` | 95 × 74 | 8.5 | pr_room | ok |
| bits | bits and 1 more | `form_0` | 205 × 277 | 4.3 | pr_paper | ok |
| bits | bits | `telex` | 201 × 169 | 4.4 | pr_paper | ok |
| bits | bits | `form_3` | 205 × 277 | 4.3 | pr_paper | ok |
| bits | bits | `form_1` | 205 × 277 | 4.3 | pr_paper | ok |
| bits | bits | `form_2` | 205 × 277 | 4.3 | pr_paper | ok |
| cabinet | cabinet | `d4` | 55 × 31 | 8.9 | pr_ink | ok |
| cabinet | cabinet | `badge` | 60 × 11 | 16.0 | pr_room | ok |
| cabinet | cabinet | `kbd` | 330 × 118 | 7.0 | pr_room | GAP 8 mm |
| cabinet | cabinet | `po_drill` | 200 × 200 | 5.0 | pr_board | GAP 5 mm |
| cabinet | cabinet | `po_tips` | 150 × 187 | 5.4 | pr_board | GAP 17 mm |
| cabinet | cabinet | `po_pizza` | 141 × 178 | 5.9 | pr_board | COVERED 3%, GAP 21 mm |
| cabinet | cabinet | `po_map` | 170 × 204 | 5.2 | pr_board | GAP 8 mm |
| cabinet | cabinet | `po_mush` | 201 × 88 | 6.0 | pr_board | GAP 16 mm |
| cabinet | cabinet | `po_asleep` | 150 × 208 | 5.6 | pr_board | GAP 14 mm |
| cabinet | cabinet | `po_cal` | 165 × 194 | 6.1 | pr_board | GAP 13 mm |
| cabinet | cabinet | `photo` | 108 × 83 | 8.3 | pr_board | COVERED 3%, GAP 12 mm |
| cabinet | cabinet | `form_1` | 150 × 203 | 5.9 | pr_paper | GAP 13 mm |
| cabinet | drawer1 | `dl_1` | 78 × 28 | 11.0 | pr_room | ok |
| cabinet | drawer2 | `dl_2` | 78 × 28 | 11.0 | pr_room | ok |
| cabinet | drawer3 | `dl_3` | 78 × 28 | 11.0 | pr_room | ok |
| cabinet | hb6 | `n_6` | 12 × 13 | 20.0 | pr_ink | GAP 7 mm |
| cabinet | memo | `po_memo` | 175 × 231 | 5.2 | pr_board | GAP 22 mm |
| console | console and 1 more | `l_desk11` | 121 × 25 | 7.1 | pr_label | ok |
| console | console | `danger` | 78 × 62 | 12.6 | pr_label | ok |
| console | console | `p_shape` | 158 × 16 | 11.0 | pr_label | ok |
| console | console | `p_array` | 172 × 16 | 11.0 | pr_label | ok |
| console | console | `p_keys` | 226 × 16 | 11.0 | pr_label | ok |
| console | console | `p_eye` | 154 × 16 | 11.0 | pr_label | ok |
| console | console | `p_isolator` | 112 × 16 | 11.0 | pr_label | ok |
| console | console | `l_nopress` | 131 × 15 | 12.0 | pr_label | ok |
| console | console | `l_sec` | 84 × 14 | 12.4 | pr_label | ok |
| console | console | `l_locks` | 62 × 15 | 12.0 | pr_label | ok |
| console | console | `l_number` | 69 × 13 | 13.6 | pr_label | ok |
| console | console | `l_metal` | 56 × 13 | 13.6 | pr_label | ok |
| console | console | `l_shape` | 55 × 13 | 13.6 | pr_label | ok |
| console | console | `l_onoff` | 82 × 14 | 12.4 | pr_label | ok |
| console | console | `l_channel` | 81 × 14 | 12.7 | pr_label | ok |
| console | console | `p_out` | 31 × 12 | 12.0 | pr_label | ok |
| console | console | `p_works` | 44 × 12 | 12.0 | pr_label | ok |
| console | console | `p_thru` | 35 × 11 | 12.5 | pr_label | ok |
| console | console | `p_year` | 104 × 16 | 11.0 | pr_label | ok |
| console | console | `l_reset` | 64 × 15 | 11.7 | pr_label | ok |
| console | console | `smiley` | 42 × 42 | 10.0 | pr_ink | ok |
| console | console | `scratch` | 150 × 21 | 10.0 | pr_ink | ok |
| console | console | `tally` | 92 × 26 | 10.0 | pr_ink | ok |
| console | console | `scratch2` | 104 × 19 | 10.0 | pr_ink | ok |
| console | flap | `dont` | 105 × 88 | 8.5 | pr_board | COVERED 100% |
| console | hb1 | `n_1` | 13 × 14 | 17.7 | pr_ink | ok |
| console | key_0 | `key_0` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_1 | `key_1` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_2 | `key_2` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_3 | `key_3` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_4 | `key_4` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_5 | `key_5` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_6 | `key_6` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_7 | `key_7` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_8 | `key_8` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_9 | `key_9` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_C | `key_C` | 43 × 43 | 6.0 | pr_ink | ok |
| console | key_star | `key_star` | 43 × 43 | 6.0 | pr_ink | ok |
| console | logger | `p_logger` | 82 × 16 | 11.2 | pr_label | ok |
| console | pn_colour | `p_colour` | 192 × 12 | 11.2 | pr_label | ok |
| console | pn_colour | `l_repeat` | 165 × 15 | 11.9 | pr_label | ok |
| console | roman_1 | `roman_1` | 23 × 23 | 11.1 | pr_ink | COVERED 100% |
| console | roman_2 | `roman_2` | 23 × 23 | 11.1 | pr_ink | COVERED 100% |
| console | roman_3 | `roman_3` | 23 × 23 | 11.1 | pr_ink | COVERED 100% |
| console | pn_lid | `p_lid` | 146 × 16 | 11.0 | pr_label | ok |
| console | pn_line | `p_line` | 58 × 18 | 11.0 | pr_label | ok |
| console | pn_reset | `p_reset` | 78 × 30 | 11.0 | pr_label | ok |
| console | pn_year | `l_year` | 52 × 15 | 12.0 | pr_label | ok |
| console | year_left | `arrow_left` | 40 × 20 | 8.4 | pr_ink | COVERED 100% |
| console | year_right | `arrow_right` | 40 × 20 | 8.4 | pr_ink | COVERED 100% |
| door | door and 3 more | `stripes` | 205 × 21 | 9.4 | pr_plate | ok |
| door | door | `danger` | 120 × 96 | 8.2 | pr_label | ok |
| door | door | `tally` | 110 × 31 | 8.4 | pr_ink | ok |
| door | door_leaf | `post` | 92 × 18 | 10.7 | pr_ink | ok |
| door | door_leaf | `miso` | 68 × 34 | 7.8 | pr_ink | ok |
| door | door_leaf | `maker` | 168 × 62 | 9.0 | pr_room | COVERED 4% |
| door | sign | `sign` | 700 × 272 | 3.3 | pr_plate | ok |
| door | sign_half | `signhalf` | 700 × 157 | 3.3 | pr_plate | ok |
| east | east | `key_1` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_2` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_3` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_4` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_5` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_6` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_7` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_8` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_9` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_C` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_0` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `key_star` | 13 × 13 | 20.0 | pr_ink | ok |
| east | east | `ext304` | 85 × 22 | 11.4 | pr_label | ok |
| east | east | `dy_listen` | 105 × 13 | 11.3 | pr_label | COVERED 6% |
| east | east | `form_2` | 150 × 203 | 5.9 | pr_paper | GAP 8 mm |
| east | hb3 | `n_3` | 12 × 13 | 19.2 | pr_ink | OVERHANG 5% |
| items | i_battery and 1 more | `i_batt` | 24 × 40 | 24.2 | pr_goods | STRETCHED x0.91 |
| items | i_fishfood | `i_food` | 62 × 55 | 12.9 | pr_goods | ok |
| items | i_form | `i_form` | 155 × 210 | 4.6 | pr_board | ok |
| items | i_handbook | `handbook` | 156 × 211 | 5.9 | pr_plate | ok |
| items | i_keycard | `i_guard` | 84 × 52 | 16.5 | pr_goods | ok |
| items | i_leaflet | `po_memo` | 100 × 132 | 9.1 | pr_board | ok |
| items | i_mug | `i_mug` | 76 × 30 | 14.0 | pr_ink | ok |
| items | i_pizza | `i_pizza` | 330 × 330 | 4.1 | pr_goods | ok |
| items | i_redcard | `i_red` | 84 × 52 | 13.7 | pr_goods | ok |
| items | i_signhalf | `signhalf` | 340 × 76 | 6.8 | pr_plate | ok |
| items | i_tape | `i_tape` | 89 × 56 | 13.5 | pr_goods | COVERED 9% |
| monitor | monitor | `l_view` | 47 × 15 | 12.0 | pr_label | ok |
| monitor | monitor | `photo` | 79 × 61 | 11.4 | pr_board | ok |
| monitor | monitor | `po_busy` | 66 × 83 | 12.5 | pr_goods | ok |
| monitor | monitor | `smiley` | 30 × 30 | 14.0 | pr_ink | ok |
| north | binder_0 | `spine_0` | 52 × 208 | 5.0 | pr_plate | ok |
| north | binder_1 | `spine_1` | 52 × 208 | 5.0 | pr_plate | ok |
| north | binder_2 | `spine_2` | 52 × 208 | 5.0 | pr_plate | ok |
| north | binder_3 | `spine_3` | 52 × 208 | 5.0 | pr_plate | ok |
| north | binder_4 | `spine_4` | 52 × 208 | 5.0 | pr_plate | ok |
| north | binder_5 | `spine_5` | 52 × 208 | 5.0 | pr_plate | ok |
| north | binder_6 | `spine_6` | 52 × 208 | 5.0 | pr_plate | ok |
| north | clock | `clock` | 286 × 286 | 3.3 | pr_plate | COVERED 4%, OVERHANG 14%, GAP 12 mm |
| north | kettle | `kettlebadge` | 30 × 14 | 16.0 | pr_room | ok |
| north | north | `boxlabel` | 150 × 85 | 5.6 | pr_label | ok |
| north | north | `dy_kettle` | 95 × 19 | 7.4 | pr_label | ok |
| north | north | `dy_notyours` | 105 × 15 | 9.4 | pr_label | ok |
| north | north | `dy_music` | 100 × 16 | 9.0 | pr_label | ok |
| north | north | `box_a` | 160 × 24 | 7.1 | pr_ink | ok |
| north | north | `box_b` | 170 × 23 | 7.4 | pr_ink | ok |
| north | north | `smiley` | 90 × 90 | 4.7 | pr_ink | ok |
| north | north | `fanbadge` | 21 × 20 | 20.3 | pr_room | ok |
| north | radio | `radiobadge` | 60 × 10 | 16.0 | pr_room | ok |
| north | tank | `gerald` | 150 × 42 | 8.6 | pr_label | ok |
| papers | papers_E | `paper_4` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_6` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_2` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_10` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_17` | 210 × 284 | 3.5 | pr_wall | COVERED 3% |
| papers | papers_E | `paper_5` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_8` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_1` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_7` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_E | `paper_27` | 210 × 284 | 3.5 | pr_paper | ok |
| papers | papers_E | `paper_20` | 210 × 284 | 3.5 | pr_paper | ok |
| papers | papers_E | `paper_24` | 210 × 284 | 3.5 | pr_paper | ok |
| papers | papers_E | `paper_22` | 210 × 284 | 3.5 | pr_paper | ok |
| papers | papers_N | `paper_12` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_N | `paper_13` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_N | `paper_19` | 211 × 284 | 3.5 | pr_wall | ok |
| papers | papers_N | `paper_26` | 210 × 284 | 3.5 | pr_paper | COVERED 3% |
| papers | papers_N | `paper_23` | 210 × 284 | 3.5 | pr_paper | COVERED 3% |
| papers | papers_S | `paper_16` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_S | `paper_15` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_S | `paper_3` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_S | `paper_11` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_S | `paper_25` | 210 × 284 | 3.5 | pr_paper | ok |
| papers | papers_W | `paper_9` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_W | `paper_0` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_W | `paper_14` | 210 × 284 | 3.5 | pr_wall | COVERED 3% |
| papers | papers_W | `paper_18` | 210 × 284 | 3.5 | pr_wall | ok |
| papers | papers_W | `paper_21` | 210 × 284 | 3.5 | pr_paper | ok |
| pendant | pendant | `l_nopress` | 115 × 13 | 4.6 | print | ok |
| pendant | pendant | `menu_settings` | 60 × 10 | 6.1 | print | ok |
| pendant | pendant | `menu_reports` | 60 × 10 | 5.8 | print | ok |
| pendant | pendant | `menu_exit` | 60 × 20 | 3.0 | print | ok |
| pendant | pendant | `stripes` | 240 × 14 | 2.7 | print | STRETCHED x1.71 |
| pendant | pendant | `l_desk11` | 75 × 16 | 3.8 | print | ok |
| setstore | s_box and 1 more | `boxlabel` | 150 × 85 | 5.6 | pr_label | ok |
| setstore | s_boxbig | `box_a` | 150 × 22 | 7.5 | pr_ink | ok |
| setstore | s_boxopen | `box_b` | 160 × 21 | 7.9 | pr_ink | ok |
| setstore | s_crate | `box_b` | 300 × 40 | 4.2 | pr_ink | GAP 21 mm |
| setstore | s_doorbox and 1 more | `up` | 160 × 189 | 1.9 | pr_ink | ok |
| setstore | s_doorbox | `l_desk11` | 300 × 62 | 2.9 | pr_label | ok |
| shell | shell | `formwork` | 260 × 60 | 5.0 | pr_room | COVERED 4% |
| shell | shell | `tag_1` | 43 × 43 | 11.2 | pr_room | OVERHANG 16% |
| shell | shell | `tag_3` | 43 × 43 | 11.2 | pr_room | OVERHANG 16% |
| shell | shell | `tag_2` | 43 × 43 | 11.2 | pr_room | OVERHANG 16% |
| shell | shell | `tag_4` | 43 × 43 | 11.2 | pr_room | OVERHANG 16% |
| shell | shell | `swept` | 120 × 60 | 6.0 | pr_room | ok |
| south | board_2 | `up` | 58 × 69 | 5.3 | pr_ink | ok |
| south | hatch | `hatchtag` | 140 × 49 | 6.3 | pr_label | ok |
| south | hb2 | `n_2` | 12 × 13 | 20.0 | pr_ink | COVERED 6%, OVERHANG 6%, GAP 11 mm |
| south | mat | `mat` | 500 × 220 | 2.4 | pr_ink | GAP 6 mm |
| south | south | `intercom` | 58 × 17 | 9.4 | pr_ink | ok |
| south | south | `plaque` | 250 × 108 | 5.8 | pr_plate | COVERED 5% |
| south | south | `days` | 600 × 240 | 2.8 | pr_plate | ok |
| south | south | `fireaxe` | 258 × 63 | 4.2 | pr_label | ok |
| south | south | `firealarm` | 78 × 60 | 9.3 | pr_label | ok |
| south | south | `exttag` | 50 × 90 | 11.0 | pr_room | OVERHANG 100% |
| tools | i_extinguisher | `extlabel` | 105 × 148 | 6.5 | pr_label | ok |
| tools | i_violet | `danger` | 30 × 24 | 32.7 | pr_label | ok |
| vending | vending | `smiley` | 56 × 56 | 7.5 | pr_ink | ok |
| vending | hb4 | `n_4` | 12 × 13 | 19.2 | pr_ink | GAP 9 mm |
| west | fuse_door | `danger` | 140 × 112 | 7.0 | pr_label | ok |
| west | fuse_door | `fusechart` | 210 × 150 | 8.0 | pr_room | COVERED 4%, GAP 9 mm |
| west | hb5 | `n_5` | 12 × 13 | 19.2 | pr_ink | GAP 6 mm |
| west | hb7 | `n_7` | 12 × 13 | 19.2 | pr_ink | GAP 7 mm |
| west | lift_l | `scratch` | 300 × 42 | 5.0 | pr_ink | ok |
| west | lift_r | `po_eye` | 300 × 390 | 2.7 | pr_board | GAP 12 mm |
| west | locker_door | `l_desk11` | 110 × 23 | 7.9 | pr_label | ok |
| west | locker_door | `photo` | 100 × 77 | 9.0 | pr_board | ok |
| west | west | `loadplate` | 150 × 60 | 8.0 | pr_room | GAP 14 mm |
| west | west | `telex` | 150 × 126 | 5.9 | pr_paper | COVERED 3%, GAP 16 mm |
| west | west | `dy_stairs` | 62 × 9 | 16.0 | pr_label | ok |
| west | west | `f_lights` | 80 × 21 | 11.6 | pr_label | ok |
| west | west | `f_maglock` | 80 × 21 | 11.6 | pr_label | ok |
| west | west | `f_lift` | 80 × 21 | 11.6 | pr_label | ok |
| west | west | `f_vent` | 80 × 21 | 11.6 | pr_label | ok |
| west | west | `f_console` | 80 × 21 | 11.6 | pr_label | ok |
| west | west | `f_mystery` | 80 × 21 | 11.6 | pr_label | ok |
| west | west | `therm` | 130 × 56 | 7.4 | pr_label | COVERED 57% |
| west | west | `clock` | 115 × 115 | 8.1 | pr_plate | COVERED 12% |
| west | west | `punch` | 100 × 22 | 9.1 | pr_ink | ok |

## Results

| Check | Result |
|---|---|
| `tests/compile.gd` | 101 files, 0 broken |
| `tests/run.gd` (rules) | 4848 of 4848 |
| `tests/sheets.gd` (layout) | 1567 pages, 24,908 pieces of text, none past an edge, on another text or under a ruled line; the smallest 21 units, which is 14 px in a window of 1280 x 720. The test first lays out a page with six planted faults and must find all six |
| `tests/glass.gd` (pictures) | every page of every document, every letter, every part of the form, notebook, drawer, report and title at 1280 x 720; handbook, telephone card, letter, forms, notebook, drawer, long report and title at 1920 x 1080; captions, prompts, documents and letters once more at 3072 x 1920. All looked at |
| `art/check_prints.py` | 224 prints on 16 models: 2 stale (`vending / vend_logo`, `items / i_leaflet`), 50 with another fault (stretched, or a margin cut by the model), 6 still on the old sheet |

What the pictures showed and what was done: papers without a clipboard were not drawn at all (the sheet hung under the clip; moved); the caption of a letter covered the shape drawn in it, which is a clue (the letter now has none, its words are on the paper); the torch hand follows the pointer and came through the foot of the page (papers are now drawn in front of the hands).

Weak: the plates SETTINGS, REPORTS and EXIT on the title's pendant are smaller than the white blocks under them (`art/sets.py`, the boxes of 70 x 24 mm behind the `menu_` prints), so they show a white rim, and EXIT is larger than the other two. With a paper up, the torch hand still follows the pointer and bends at an odd angle beside the page when the pointer is low (`game/view/player.gd`).

