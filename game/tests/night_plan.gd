extends RefCounted
## One night of somebody who reads what is written on the desk: every cover opened for the reason it was fitted, everything under it touched once, then sitting it out.
## [what is engraved, what is done, the cover that has to stand open then]. The words are those of core/walkthroughs.gd. night.gd plays it with a mouse and two feet, and nothing else.
const PLAN := [
	["what hangs about", "do calendar; do cards; do phonecard; do binders KNOCKS"],
	["CONFIRM YEAR", "key 1987; wait 2; do year 1; do year -1", "year"],
	["ISOLATE BEFORE LIFTING", "do mains; do pn_array; do mains; wait 1; do matrix 24; do matrix 24", "array"],
	["NO MUSIC AT THIS DESK", "do radio power; do radio 89.1; wait 2.5; do radio power; do colour 0; wait 3", "colour"],
	["BY INSTRUCTION OF CONTROL ONLY", "dial 101; pick instructions; wait 3; do phone H; do roman 1", "keys"],
	["NOTHING UNDER HERE", "do chair; pick cushion; do pn_lid with coin; wait 1.5; do flap; do flap", "lid"],
	["a screwdriver", "do vending with coin; vend C3; wait 3; do vendtray"],
	["VIEWING. LIGHTS OUT.", "do screen; do flashlight; wait 3.5; do flashlight; do screen; do pn_eye; wait 1.5; do shutter; wait 1; do shutter", "eye"],
	["INTERLOCK: LIFT VIEW", "do cctv; wait 2; do pattern 1,2", "shape"],
	["the knob goes on to five", "do cctv with screwdriver; wait 2; do shutter; do cctv; do cctv; do cctv; wait 2; do shutter"],
	["LINE", "key 8162; wait 2; do linebox WORKS; do linebox OUT", "line"],
	["IN CASE OF ERROR", "key 8001; key 8002; key 8003; wait 3; do pn_reset; wait 1; do reset; wait 2", "reset"],
	["the plate that says nothing", "do pn_logger 4; do pn_logger 1; do pn_logger 3; do pn_logger 2; wait 1.5; do logger; wait 1", "logger"],
	["what RESET shut opens again with one click", "do pn_shape; do pn_eye; do pn_lid; wait 1.5; do pn_lid; do pn_eye"],
	["sitting it out", "do cctv; do screen; sit; until 360; do lift"],
]
