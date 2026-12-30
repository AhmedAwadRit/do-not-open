# The torch and the violet lamp

## Torch (`game/view/torch.gd`, pattern `art/beam.py`)

| | Before | Now |
|---|---|---|
| Light | one hard cone, plus a second one for spill | one spot light, 82 degrees across, shaped by a picture of the light |
| Pattern | a smooth disc with a sharp edge | 1024 x 1024, computed: the filament seen in a dented reflector, an uneven corona, a soft falling edge, faint spill |
| Edge | hard circle on every wall | none: it fades over 25 degrees |
| Close up | burnt to white | the lamp is turned down with distance the way an eye closes, and more when you lean in |
| Shadow | hard | soft, wider with distance (size of the lens) |
| Air | none | the beam shows in the dust (from Medium up), and single grains drift through it |
| On and off | instant | the filament warms in 0.1 s and dies orange in 0.3 s |
| Light that comes back | a fake lamp at the hit point | on High and Ultra the room itself passes light on; below that the fake lamp stays, coloured by what was hit |

`beam.png` must have a black border: the light is clamped to it. The brightest point is 0.96 so that it never clips by itself.

## Violet lamp (`game/view/ink.gd`, `game/shaders/uv.gdshader`)

The old version compared directions and faded the writing in, also through objects. Now the lamp is a real light with a real shadow and the ink is a surface that only answers to it.

A mark lights up when light from **this** lamp reaches it, so everything the specification asks for follows by itself: position, direction, beam shape, distance, angle of the surface, and anything solid in between. White, amber and green light do nothing. More light than the ink can answer to does nothing either.

- Every piece has its own colour, wear and strength. Wear breaks the strokes where hands went.
- Some ink keeps light: the ceiling, the footprints and the line on the desk glow on for a while when the lamp has gone.
- Some is written for one position only (`read_from`, `read_angle`): elsewhere it stays loose strokes.
- The mark is lifted 2 cm towards the eye at most, so a curled sheet does not hide it and a chair does.

A piece counts as found (`g.uv_seen`) when it exists at that moment, lies in the beam, faces the lamp, has nothing solid in front, is on screen and has been lit for a quarter of a second. The rules decide what exists: `docs/production/UV_PUZZLE_SYSTEM.md`.
