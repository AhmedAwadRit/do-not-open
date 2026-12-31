# The camera monitor

`game/view/room.gd` (`_screen`, `_cctv`), `game/shaders/screen.gdshader`.

1. A second camera films the room into a small picture of 640 x 408. It has its own simple light setup: no fog, no reflections, a little extra light, one colour.
2. That picture goes to a canvas where the time, date, channel name and messages are written in a pixel font.
3. The canvas is shown on a curved glass tube. The shader adds what a tube of 1987 does, in this order: limited sharpness from left to right, 312 lines, a green phosphor mask that only shows when you are close, brightness that swells the lines, a halo inside the glass, a slow hum bar, snow, and the reflection of the room on the glass.

The grain comes from the signal, not from low resolution. That was the fault in the first screenshot: a picture of 320 points enlarged without smoothing.

| Level | Pictures a second |
|---|---|
| Low | 10 |
| Medium | 12 |
| High | 20 |
| Ultra | 25 |

While nobody can see the monitor it draws twice a second at every level, and it is brought up to date the moment it comes into view.

Channels: 1 door, 2 lift, 3 lift car, further ones by the rules. The camera also shows things the player cannot see directly; which and when is decided in `game/core/`. Nothing here may be needed to finish an ending without another clue.

The light the monitor throws into the room is one rectangular light the size of the tube, with shadow.
