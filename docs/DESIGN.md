# Do Not Open: design of version 2

A desktop game (Godot 4.7, models made in Blender 5.2). One room, first person, 156 endings.

## Premise

You are the night guard of an underground post. The job is a console, a monitor and a door. The console is in front of you. **The door is behind you.** You mostly see it on the monitor, in green, from a camera over your head. That is the whole trick of the room: whatever you do at the desk, you do with your back to the thing you are guarding.

Every wall is papered with blank sheets. The Company put them up because guards kept writing on the walls. Under violet light the sheets are not blank.

The tone is dread first, joke second. Nobody in the game ever says they are scared.

## Setting facts the text must agree with

- Eleven floors underground. Grey-blue plaster, blank paper everywhere, concrete ceiling with pipes, one bare bulb on a flex with a pull cord. It starts **off**. The room is lit by the monitor and by the torch in your hand.
- You always carry an ordinary flashlight (F). The violet lamp from the locker is a separate thing.
- The console faces north. The door is in the south wall, behind the guard. The lift is in the west wall.
- There is no window, only a boarded-up one, which makes no sense eleven floors down.
- On the other side of the door is another room and another guard. Theirs is warm, bright and pink. They were told the terrible thing is on your side.
- The year on the shift is 1987.

## Room plan

4.4 m wide (x, west to east), 4.0 m deep (z, north to south), 2.6 m high. Nothing is empty: walls carry paper, pipes, boxes and boards, and the floor has only a path and a rug.

| Wall | From left to right as you face it |
|---|---|
| North | shelf rack (kettle, radio-cassette, fish tank, binders), wall clock, **console with the big monitor**, noticeboard, drawer cabinet with the small terminal on top |
| East | telephone, portrait with the safe behind it, vending machine, plant |
| South | intercom, doorbell and plaque, **the door**, fire axe, alarm, extinguisher |
| West | locker, lift, punch clock, mirror, coat, fuse box, thermostat, air vent |
| Ceiling | bulb and cord, pipes, smoke detector, security camera |
| Floor | rug over the hatch, doormat, swivel chair, hole in the skirting |

## The console

| Module | id | What it does |
|---|---|---|
| Keypad and 4-digit display | `keypad` | codes, as before |
| Nine-dot glass plate | `pattern` | shapes, as before |
| Red button under a cage | `redbutton` | as before, with its own countdown display |
| 7 × 7 lamp buttons | `matrix` | draw a picture |
| Four coloured buttons | `colour` | it plays a tune, you play it back |
| Keys I, II, III | `roman` | the order matters |
| Year counter with arrows | `year` | set the year, wait, and it becomes true |
| Lid with a taped note: DON'T | `flap` | four green buttons underneath |
| Steel shutter over a window | `shutter` | there is an eye in it |
| RESET lever | `reset` | puts the desk back, not you |
| Rocker switch and channel knob | `screen`, `cctv` | the monitor |
| Key-operated panel lamps | `lamps` | number, metal, shape |

## Look

- Models have real thickness, bevels and wear. Textures are baked at a low, even density and shown without smoothing, so surfaces are slightly pixelated up close while edges stay sharp.
- Three light sources that belong to the room: green monitor, warm bulb, your torch. Small lamps on the console glow but light nothing.
- The torch is a real spotlight with a lens pattern, a hot centre, soft-edged shadows that widen with distance, light in the dust, and light bouncing back off whatever it hits.

## No interface, only objects

The main menu is a crane control box hanging on its cable in front of the door in the dark. The mouse aims the torch. The big red button in the middle starts the shift. Settings, reports and hints are sheets on a clipboard, lit by the torch like everything else.
