# Do Not Open

You are a guard. There is a door. Do not open it.

**[Download for Windows](https://github.com/AhmedAwadRit/do-not-open/releases/latest/download/DoNotOpen-Windows.zip)** · **[Download for Mac](https://github.com/AhmedAwadRit/do-not-open/releases/latest/download/DoNotOpen-Mac.zip)** · [Web page](https://ahmedawadrit.github.io/do-not-open/) · [All endings, spoiled](docs/WALKTHROUGH.md)

![The guard room in the dark, lit green by the monitor, with a torch beam across the console](docs/img/room.jpg)

One room, one night shift, 156 endings. The console is in front of you and the door is behind you, so you mostly see it on the monitor. Everything can be used: the console, and what is hidden under its panels; a telephone, a safe, a fuse box, a vending machine, a fish, a cat, and walls with writing on them that you cannot see until you find the violet lamp. Behind the door is a different room each time, depending on how you got it open.

| | |
|---|---|
| ![The main menu: a control box with a red button hanging in front of the door](docs/img/menu.jpg) | ![Paper on the wall showing handwriting under violet light](docs/img/violet.jpg) |
| The main menu. The red button starts the shift. | The same paper, under the other lamp. |

## Play

**Windows 10 or 11, 64-bit.** Unzip it and double-click `DoNotOpen.exe`. There is nothing to install.

Windows may say it "protected your PC", because the game is not signed with a paid publisher certificate. Click **More info**, then **Run anyway**.

**macOS 12 or newer, Intel or Apple processor.** Unzip it, hold Ctrl, click `Do Not Open`, choose **Open**, then **Open** again. Only the first time: the game is not signed by a paid Apple account. From macOS 15 on, double-click it and then press **Open Anyway** under System Settings, Privacy & Security.

The game measures your computer in the main menu the first time and picks one of four levels of picture quality. Under Settings you can choose another, or change single things such as shadows, fog and the size of the pictures in memory.

| | |
|---|---|
| W A S D, Shift | walk, hurry |
| Mouse | look, and point the torch |
| Left button or E | use, press, pick up, answer |
| Right button, or a click with two fingers | lean in to something, or step back |
| F | torch on and off |
| C (on Windows also left Ctrl) | crouch, and stand up again |
| J or N | your journal: what you have learned so far |
| T | any paper in plain type |
| 1 to 9, wheel or two fingers, Tab | choose what you are holding, show your pockets |
| R | use what you are holding on yourself |
| Esc | pause |

Every key can be changed under Settings.

## Work on it

| Folder | What is in it |
|---|---|
| `game/` | The Godot 4.7 project. `core/` holds the rules and knows nothing about the screen. `view/` draws the room, the papers and the endings. `tests/` plays the game by itself. |
| `art/` | Python that models, textures and bakes everything in Blender 5.2, and builds the sounds. No model was downloaded, apart from the people, who start from the MakeHuman base body. |
| `docs/` | The design, the walkthrough and the notes that ship with the game. `docs/production/` tells how each part was made and tested, and what is still weak. |
| `site/` | The download page. |
| `tools/` | Small scripts for building, testing and taking pictures. |
| `web/` | Version 1, which ran in a browser. |

Open `game/project.godot` in Godot to run it. From a terminal:

```
godot --headless --path game --import
godot --headless --path game --script res://tests/run.gd
bash tools/review.sh my-look endofshift letgo
bash art/run.sh art/build_all.py
```

The first import takes several minutes. The second line plays one solution for every ending against the rules. The third plays endings in the real room and puts pictures of them on one sheet; `all` plays all of them. The last rebuilds every model, which takes hours; give it names, such as `-- door west`, to rebuild only those.

Pushing a tag such as `v3.0.0` builds the game for Windows and for the Mac, starts both and puts them on the Releases page. Then the patch notes from `CHANGELOG.md` go to Discord. A push to a branch called `try` does the same without publishing. `tools/mac/` packs the Mac version and plays it there.

[docs/DESIGN.md](docs/DESIGN.md) explains the room and the console.

## Licence

The game is under the [MIT licence](LICENSE). [CREDITS.md](CREDITS.md) lists the work of others in it: the Godot engine, the MakeHuman base mesh, motion capture, scanned surfaces, recordings and typefaces.
