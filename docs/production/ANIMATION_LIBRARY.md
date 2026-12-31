# Movements

73 clips on one skeleton of 69 bones, in `game/assets/models/people/moves.glb` (6.8 MB), with their facts in `moves.json`. Made by `python art/people_anim.py`; `-walks` also works out the walks again from the motion capture.

Two sources. Walking comes from motion capture (CMU, see `ASSET_LICENSES.md`): one clean cycle is cut out, closed into a loop, turned straight, and the standing foot is nailed to the floor for the time it stands. Everything done with the hands, and sitting and turning, is keyed here by a small puppet (`art/people_move.py`): hands and feet are given as places, arms and legs follow by two-bone solving, so a hand arrives where the button is.

"Slip" is how fast the standing foot still moves over the floor in the finished clip: mean / 95th percentile, metres per second. "Contact" is the moment the hand meets the thing; `act()` returns it, so a click can be timed.

| Clip | What | Seconds | Plays on | Speed m/s | Slip m/s | Contact s | From |
|---|---|---|---|---|---|---|---|
| `idle` | stands, breathes, small sway | 8.00 loop | body |  |  |  | made here |
| `idle_shift` | moves the weight to the other leg | 6.00 | body |  |  |  | made here |
| `still` | the figure: only the slowest breathing | 8.00 loop | body |  |  |  | made here |
| `walk` | walks | 1.17 loop | body | 1.27 | 0.022 / 0.081 |  | CMU 16_15 |
| `walk_back` | steps backwards | 1.07 loop | body | 0.77 | 0.004 / 0.015 |  | CMU 69_34 |
| `strafe_l` | steps to the left | 0.97 loop | body | 0.59 | 0.007 / 0.023 |  | CMU 69_42 |
| `strafe_r` | steps to the right | 1.20 loop | body | 0.49 | 0.017 / 0.052 |  | CMU 69_48 |
| `hurry` | runs a few steps | 0.80 loop | body | 2.54 | 0.030 / 0.082 |  | CMU 16_35 |
| `crouch_walk` | walks bent low | 1.23 loop | body | 0.74 | 0.021 / 0.069 |  | CMU 136_09 |
| `crouch_back` | the same, backwards | 1.47 loop | body | 0.67 | 0.008 / 0.035 |  | CMU 136_11 |
| `walk_start` | from standing into a walk, moves the root | 2.50 | body |  |  |  | CMU 82_08 |
| `walk_stop` | from a walk to standing, moves the root | 2.03 | body |  |  |  | CMU 16_33 |
| `turn_l` | turns 90 degrees left on the spot | 1.40 | body |  |  |  | made here |
| `turn_r` | turns 90 degrees right on the spot | 1.40 | body |  |  |  | made here |
| `crouch` | stays low | 6.00 loop | body |  |  |  | made here |
| `sit_down` | sits on a seat 45 cm high | 1.70 | body |  |  |  | made here |
| `stand_up` | gets up | 1.60 | body |  |  |  | made here |
| `sit` | sits, hands on the thighs | 7.00 loop | body |  |  |  | made here |
| `press_desk` | forefinger on a key of the desk | 1.07 | arms, chest |  |  | 0.42 | made here |
| `press_wall` | forefinger on a button at chest height | 1.13 | arms, chest |  |  | 0.48 | made here |
| `reach_desk` | open hand to a thing on the desk | 1.27 | arms, chest |  |  | 0.5 | made here |
| `reach_wall` | open hand to a thing on the wall | 1.30 | arms, chest |  |  | 0.52 | made here |
| `lever` | takes a lever, pulls it down | 1.73 | arms, chest |  |  | 0.52 | made here |
| `key` | puts in and turns a key | 1.90 | arms, chest |  |  | 0.57 | made here |
| `dial` | turns a dial a few ways | 2.60 | arms, chest |  |  | 0.52 | made here |
| `drawer` | pulls a drawer open | 1.70 | arms, chest |  |  | 0.54 | made here |
| `pick_up` | takes a thing from the desk | 1.50 | arms, chest |  |  | 0.6 | made here |
| `inspect` | holds it before the eyes and turns it | 4.00 loop | arms, chest |  |  |  | made here |
| `put_down` | puts it back | 1.33 | arms, chest |  |  | 0.7 | made here |
| `read` | holds a sheet in both hands | 6.00 loop | arms, chest |  |  |  | made here |
| `write` | writes on a pad in the left hand | 4.00 loop | arms, chest |  |  |  | made here |
| `phone` | receiver at the left ear | 6.00 loop | arms, chest |  |  |  | made here |
| `phone_up` | takes the receiver | 1.30 | arms, chest |  |  | 0.58 | made here |
| `torch` | torch in the right hand, light ahead | 4.00 loop | right arm |  |  |  | made here |
| `drink` | cup in the left hand | 5.00 loop | arms, chest |  |  |  | made here |
| `lean` | both hands on the desk, looks down | 3.40 | body |  |  | 0.95 | made here |
| `peephole` | one hand on the door, eye to the hole | 3.20 | body |  |  | 0.9 | made here |
| `flinch` | starts back, arms up | 1.13 | body |  |  |  | made here |
| `look_behind` | looks over the shoulder | 2.60 | body |  |  |  | made here |
| `wheel` | turns the vault wheel | 2.40 loop | body |  |  |  | made here |
| `wheel_hold` | holds the vault wheel | 4.00 loop | body |  |  |  | made here |
| `talk` | speaks with the right hand | 6.00 loop | arms, chest |  |  |  | made here |
| `floor_pick` | takes a thing from the floor | 2.40 | body |  |  | 0.98 | made here |
| `hush` | finger to the lips | 2.40 | arms, chest |  |  | 0.6 | made here |
| `watch` | looks at the watch on the left wrist | 2.60 | arms, chest |  |  | 0.7 | made here |
| `cap_off` | takes the peaked cap off; the cap goes along into the hand | 1.70 | arms, chest |  |  | 0.64 | made here |
| `cap_held` | cap in front of the belt | 6.00 loop | arms, chest |  |  |  | made here |
| `knock` | three knocks with one knuckle, then an ear to the door | 3.60 | arms, chest |  |  | 0.55 | made here |
| `laugh` | laughs, shoulders shaking | 3.20 | arms, chest |  |  |  | made here |
| `give` | holds a thing out in the right hand and lets go | 2.20 | arms, chest |  |  | 0.75 | made here |
| `offer` | holds it out and waits; an open hand works too | 6.00 loop | arms, chest |  |  |  | made here |
| `offer_l` | the same with the left hand, for a mug | 6.00 loop | arms, chest |  |  |  | made here |
| `take` | takes a thing that is held out, ends in `inspect` | 1.70 | arms, chest |  |  | 0.6 | made here |
| `escort_l` | left hand under somebody's elbow | 4.00 loop | arms, chest |  |  |  | made here |
| `escort_r` | right hand under somebody's elbow | 4.00 loop | arms, chest |  |  |  | made here |
| `foot_push` | pushes a thing away with the right foot | 1.70 | body |  |  | 0.62 | made here |
| `sign` | bends over the desk and signs | 2.30 | arms, chest |  |  | 0.55 | made here |
| `clap` | claps | 1.23 loop | arms, chest |  |  |  | made here |
| `clap_held` | hands together after the last clap | 6.00 loop | arms, chest |  |  |  | made here |
| `wave` | raises the right hand and waves | 2.70 | arms, chest |  |  | 0.6 | made here |
| `point` | points ahead | 2.40 | arms, chest |  |  | 0.55 | made here |
| `breathless` | hands on the knees, out of breath | 4.40 loop | body |  |  |  | made here |
| `carry` | carries a box or a tray in both hands | 4.00 loop | arms, chest |  |  |  | made here |
| `push` | pushes a trolley or a chair | 4.00 loop | arms, chest |  |  |  | made here |
| `hold_up` | holds a pole, a lamp, a microphone up | 6.00 loop | arms, chest |  |  |  | made here |
| `cup_ears` | a hand behind each ear | 6.00 loop | arms, chest |  |  |  | made here |
| `hands_behind` | hands behind the back | 6.00 loop | arms, chest |  |  |  | made here |
| `clasped` | hands folded in front | 6.00 loop | arms, chest |  |  |  | made here |
| `climb` | climbs a ladder, rungs 28 cm apart | 1.60 loop | body |  |  |  | made here |
| `tiptoe` | on the toes, swaying a little | 5.00 loop | body |  |  |  | made here |
| `nod` | nods twice | 1.20 | head |  |  |  | made here |
| `shake_head` | shakes the head | 1.50 | head |  |  |  | made here |
| `yawn` | yawns | 3.00 | head |  |  |  | made here |

## Walking to a place

Never slide a person. Say where they go, they do the rest: turn, set off, slow down, stop, turn again. The feet stand still while they carry.

```gdscript
var p := D.person("relief", Vector3(-2.75, 0, 1.0), PI / 2)          # a name from Person.CAST
await p.walk_to(Vector3(-0.9, 0, 0.75), 1.1, PI)                     # where, metres a second, which way to face at the end
p.walk_to(there, 1.2, INF, "", 3.0)                                  # be there in 3 seconds
p.walk_to(there, 0.7, INF, "back")                                   # backwards; "keep": sideways, as they stand
await p.walk_along([Vector3(-1.5, 0, 1.3), Vector3(0, 0, 1)], 1.2)   # round a corner without a stop
await p.turn_to(some_point)                                          # or a yaw
p.halt()
```

`await p.walk_to(...)` waits for `arrived`. A new `walk_to` takes over from the old one, and `arrived` then comes once, at the end of the new way. Somebody who sits gets up first. In the stage, `visitor(p, stop)` brings somebody out of the lift, looks at the camera and is heard (`heard(p)` connects the steps to the sound).
Moving the node by hand (`position = a.lerp(b, k)`) also makes them walk, forwards, backwards or sideways as they are turned, but start and stop are then only as good as the curve. Never add a bob of your own.

Measured on the finished skeleton in the game (guard, 60 pictures a second). The foot that carries the weight: median 0.000 m/s, so it stands still. Mean 0.05 m/s when walking straight, 0.14 to 0.20 in tight turns, side steps and backwards, where the weight changes over while the body turns. They arrive within 4 mm of the point.

## Hats, faces, statues

`p.put_on(hat, sink)` sets a thing on the head, `sink` metres below the crown and over the middle of the skull, and it stays there; children get it smaller by themselves. `p.pin_to(node, "head")` keeps a thing where it is relative to any bone. `p.hold(thing, "r")` puts it into a hand. `p.look_at_point(at)`, `p.express("fear", 0.8)`. `p.freeze()` stops all life (photographs, windows far away); `p.carve(material, hair_colour)` makes a statue.
Gestures with a holding point stay there until told: `p.act("hush", Vector3.INF, true)` ... `p.release()`. That goes for `hush`, `watch`, `wave`, `point`, `give`, `knock` (listening), `lean`, `peephole`.
Arms can hold something and the legs walk: `p.pose("carry")` or `p.act("carry")`, then `walk_to`. `climb`, `tiptoe`, `breathless` and `wheel` need the whole body: `p.loop("climb", 1.5)` and `p.loop("")`.

## Which movement for which ending

From `STAGING.md`. "Nearest" means there is no clip of its own.

| Ending | Who does what | Use |
|---|---|---|
| exemplary | relief sits down like you | `walk_to` the seat, `sit(true)` |
| endofshift | relief takes the torch, weighs it | `take` at the torch, `hold`, then `inspect` by itself; `look_at_point` |
| letgo, emergency | under the elbows, in step | `pose("escort_r")` left of you, `pose("escort_l")` right of you, both `walk_to` |
| betweenfloors, pleaseopen, beanstalk | on the ladder | `loop("climb", speed)`; hanging on: `loop("climb", 0.01)`; one rung is 28 cm |
| stolefish | caps come off | `act("cap_off")`; only heads with a cap: guard_1961, guard_1974, officer |
| fasthands | looks at the watch, toast in the mouth | `watch`, toast with `put_on(toast, 0.168)`. One arm in a sleeve: no clip, nearest `carry` with the coat over the arm |
| audit, everyrule | gets up, begins, sits, ticks | `sit(false)`, `talk`, `sit(true)`, `write`. A stamp: nearest `put_down` |
| ribbon, naproom | only the eyes | `clasped`, `look_at_point`; the eyes go first, the head follows |
| tomorrow | laughs, signs, finger to the lips | `laugh`, `sign`, `hush` kept |
| hell | pen points, looks at the nails | `point`; nails: nearest `inspect` with nothing in the hand |
| reunion | pushes a chair out with a foot | `foot_push` standing. Sitting: no clip, turn the chair and leave the person still |
| zerodays | an arm over your shoulder | `reach_wall` with the target |
| numberslady | takes the headphones off | nearest `cap_off` with the headphones pinned to the head, over to `hold` after 0.64 s |
| bothsides | mug held out, one step back and forth | `offer_l`, `walk_to(..., "back")` |
| itsyou | hand up, stays up | `wave` kept; exact places with `hand_to` |
| showingoff, delivery | carry, whisper | `carry`, `hush`. Visors going up: nearest `cap_off` |
| paused, museumpiece | children look, one points | cast `child_1` to `child_4`, `point`, `look_at_point` |
| itwasthecat | money changes hands, a groan | `give` and `take` a moment apart, `shake_head` |
| backwards, showing a hand | waves going up | `press_desk`, then `wave` |
| response | out of breath, hat off, one knuckle | `loop("breathless")`, `knock` (listens by itself), `cap_off` |
| grievance, donotquit | wheels something in | `push` |
| press, camerashy | microphone, camera, plug held up | `hold_up` |
| confession | writes, stops | `write`, then `pose("")` |
| roster | pyjamas, blinking | cast `pyjamas`, `yawn`, `express("squint", 0.6)` |
| nestedgame, yourtime | at a screen, stops | `sit(true, true)`, `press_desk`, `look_at_point` |
| theirturn, ductwork | terrified | `torch(true)` or `drink`, `express("fear", 1)`, `flinch` |
| identity | steps out, nods, sits, turns the chair | `walk_to`, `nod`, `sit(true)`; then turn the node with the chair, the feet step after it |
| knockknock | one laughs late, claps | `laugh`, `clap`, `clap_held` |
| darkguards (eyesadjusted) | stand to the end of the hall | `hands_behind`, detail 0 for all but the nearest |
| hideseek | finger to the lips behind slats | `crouch(true)` and `hush` kept |
| goodpupil | on tiptoe, hands behind the ears, the stick | `loop("tiptoe")` with `pose("cup_ears")`; the stick: `hold` and `point` |
| instincts | gets up, takes the coat, goes | `sit(false)`, `reach_wall`, `walk_to` |
| naproom, asleep | lying | no clip: the person of `place.gd lying()`; hands with `clasped` |

## How the game mixes them

`game/view/person.gd` builds one AnimationTree:

1. **Whole body**: a state machine with standing and walking, low, sitting down, sitting, getting up. Walking is a field of seven clips by speed sideways and forwards; the length of the step follows the real speed, the pace of the legs only a little.
2. **Held posture** of the arms (`pose("read")`, `inspect`, `phone`, `write`, `drink`, `talk`) over it.
3. **Torch**, right arm only.
4. **One action** for arms and chest (`act("press_desk", where)`), one for the head alone (`nod`, `shake_head`, `yawn`), or one for the whole body (`act("lean")`).
5. After the clips, in `Person.Bones`: head and eyes to the look point or the view, feet kept where they stand, a step when the body has turned or moved too far over a standing foot, hands drawn to their target, hips lowered when a leg would be too short, half-way bones of elbow, knee and forearm.

## Adding one

Add an `act(...)` line in `art/people_anim.py`: a list of (second, value) for hip, bend, head, hands (`hl`, `hr`: place of the wrist), direction and palm of the hand, fingers. Units are metres and degrees, x to the person's left, y up, z ahead. Look at it with `bash tools/gd.sh res://tests/people.tscn -- <folder> acts=guard`.

`walk_start` and `walk_stop` move the root and are meant for scenes that are staged by hand. The game does not need them: in play the start and the stop come from the real speed and the feet that stay put.
