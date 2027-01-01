# Performance report

Measured on 31 December 2026 on the PC the game was made on: Intel i9-9880H, 16 GB, AMD Radeon Pro 5500M with 4 GB, Windows 10, Vulkan. It is the only PC it was measured on.

How: `game/tests/levels.tscn` starts the real game, goes to five places in the room and takes 240 pictures at each, without waiting for the screen. No other run of this project was going on. The PC was in use for other things at the same time (a browser, another project without a picture), so single slow pictures may not be the game's own.

## In short

Milliseconds for one picture, from the quickest place in the room to the slowest. 16.7 ms are 60 pictures a second, 33.3 ms are 30.

| Level | Before | Now |
|---|---|---|
| Low | 7.2 to 15.4 | **5.4 to 10.4** |
| Medium | 17.3 to 24.4 | **12.2 to 16.2** |
| High | 26.9 to 32.4 | **19.3 to 26.7** |
| Ultra | 76.5 to 80.8 | **33.7 to 43.9** |

All at 1920 x 1080. The PC's own 3072 x 1920 was not measured again after the changes: other programs were using the graphics card, and the numbers would have been theirs. Before the changes it was 8 to 14 ms at Low, 15 to 24 at Medium, 45 to 55 at High and about 300 at Ultra.

"Before" is the same room on the same day before the work of this evening: Ultra had fourfold edges and a shadow sheet of 8192, and the security camera filmed at full rate also when nobody could see the monitor.

## What made the difference

| What was wrong | What was done | Gain |
|---|---|---|
| Ultra filled the 4 GB of the card, and one picture took anything between 56 and 175 ms | no level chooses fourfold edges; one shadow sheet of 4096; fine compression only for colours, not for relief and roughness | Ultra needs less than half the time |
| The security camera drew the room 25 times a second, also behind your back | twice a second while the monitor is out of sight; coarser shapes and a smaller shadow sheet at Low and Medium | 1 to 3 ms |
| The first opening of the door stopped the picture for up to 6.8 s | the place behind it is built in small steps while the door is still shut | longest step 50 ms |
| Shaders of nineteen scenes were compiled at the moment they were needed | they are files now and are compiled when the game is built | no wait in the finished game |
| On a very large screen a level could be right in the corner and too heavy in the middle of the room | the pace keeper draws the picture a little smaller while it is needed, never the papers | not measured |

## What each level is for

| Level | Meant for | Memory of the card |
|---|---|---|
| Low | a laptop without a graphics card of its own | under 1 GB |
| Medium | an ordinary PC, 60 pictures a second at 1920 x 1080 | 1.5 GB |
| High | a graphics card of the last five years; 40 to 50 on this one | 1.9 GB |
| Ultra | a card with 6 GB or more; about 25 on this one | 2.0 GB |

The first start measures the PC in the menu and chooses.

## All numbers at 1920 x 1080, pace keeper off

| Level | Place | Middle, ms | Slowest of 100, ms | Card alone, ms | Pictures a second | Drawn at | Memory of the card, MB |
|---|---|---|---|---|---|---|---|
| Low | desk | 8.5 | 14.0 | 4.9 | 118 | 1280 x 720 | 782 |
| Low | whole room | 8.9 | 158.4 | 5.1 | 113 | 1280 x 720 | 959 |
| Low | vending machine | 6.1 | 12.9 | 4.7 | 164 | 1280 x 720 | 960 |
| Low | lift and mirror | 10.4 | 15.2 | 5.3 | 96 | 1280 x 720 | 974 |
| Low | door | 5.4 | 8.3 | 3.5 | 184 | 1280 x 720 | 974 |
| Medium | desk | 12.2 | 21.6 | 9.9 | 82 | 1920 x 1080 | 1508 |
| Medium | whole room | 14.1 | 23.5 | 12.1 | 71 | 1920 x 1080 | 1508 |
| Medium | vending machine | 16.2 | 27.9 | 12.8 | 62 | 1920 x 1080 | 1508 |
| Medium | lift and mirror | 15.4 | 23.2 | 11.3 | 65 | 1920 x 1080 | 1511 |
| Medium | door | 12.6 | 19.3 | 11.5 | 79 | 1920 x 1080 | 1511 |
| High | desk | 22.5 | 28.4 | 20.7 | 44 | 1920 x 1080 | 1861 |
| High | whole room | 26.7 | 31.0 | 23.9 | 37 | 1920 x 1080 | 1861 |
| High | vending machine | 24.0 | 28.7 | 22.5 | 42 | 1920 x 1080 | 1861 |
| High | lift and mirror | 22.2 | 27.1 | 18.7 | 45 | 1920 x 1080 | 1876 |
| High | door | 19.3 | 24.1 | 17.8 | 52 | 1920 x 1080 | 1876 |
| Ultra | desk | 33.7 | 35.7 | 27.7 | 30 | 1920 x 1080 | 1947 |
| Ultra | whole room | 43.9 | 47.8 | 35.9 | 23 | 1920 x 1080 | 1947 |
| Ultra | vending machine | 38.1 | 50.4 | 36.2 | 26 | 1920 x 1080 | 1947 |
| Ultra | lift and mirror | 42.6 | 50.6 | 36.5 | 23 | 1920 x 1080 | 1977 |
| Ultra | door | 41.8 | 345.7 | 34.0 | 24 | 1920 x 1080 | 1999 |

## Pieces of graphics memory (3.0.1)

Drivers allow 4096 of them. `tools/smallcard.sh` lets this PC pretend its card has less memory of its own.

| Game file | Card | Where | Most pieces | Refused |
|---|---|---|---|---|
| 3.0.0 | 256 MB | 79 s in the menu | 4096 | 731, the same message as in the player's log |
| 3.0.1 | 256 MB | 79 s in the menu | 493 | none |
| 3.0.1 | 256 MB | endings 1 to 78, six times as fast, 8 minutes | 764 | none |
| 3.0.1 | 256 MB | endings 79 to 156, the same way, 6 minutes | 1759 | none |
| 3.0.1 | 128 MB | menu | 1896 | none |

The number does not climb with time. Old and new game file draw the same number of things and triangles; best times of the card in two or three runs at 3072 x 1795, with another program on it: Low 10.3 and 6.7 ms, Medium 21.2 and 19.9 ms, High 49.8 and 67.7 ms (in a second run 75.8 and 67.7). Too restless to say more than "no slowdown to be seen".

## Not measured

- 3.0.1 on a real chip without memory of its own. The small card was pretended.

- The picture after the changes of 1 January 2027 (controls under the monitor, closed lift, journal). None of them adds a lamp with a shadow or a second picture of the room.
- 3072 x 1920 with and without the pace keeper.
- Any other PC, any other maker's graphics card, a laptop without a graphics card.
- The places behind the door at every level: triangles and memory of each are in `SETS.md`, frame times only for the slowest.
