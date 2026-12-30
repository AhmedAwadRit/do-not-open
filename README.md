# Do Not Open

You are a guard. There is a door. Do not open it.

**[Download for Windows](https://github.com/AhmedAwadRit/do-not-open/releases/latest/download/DoNotOpen-Windows.zip)** · [Web page](https://ahmedawadrit.github.io/do-not-open/) · [All endings, spoiled](docs/WALKTHROUGH.md)

![The guard room in the dark, lit green by the monitor, with a torch beam across the console](docs/img/room.jpg)

One room, one night shift, 156 endings. The console is in front of you and the door is behind you, so you mostly see it on the monitor. Everything can be used: eleven modules on the console, a telephone, a safe, a fuse box, a vending machine, a fish, a cat, and walls papered with sheets that look blank until you find the violet lamp. Behind the door is a different room each time, depending on how you got it open.

| | |
|---|---|
| ![The main menu: a control box with a red button hanging in front of the door](docs/img/menu.jpg) | ![Paper on the wall showing handwriting under violet light](docs/img/violet.jpg) |
| The main menu. The red button starts the shift. | The same paper, under the other lamp. |

## Play

Unzip it and double-click `DoNotOpen.exe`. There is nothing to install. Windows 10 or 11, 64-bit.

Windows may say it "protected your PC", because the game is not signed with a paid publisher certificate. Click **More info**, then **Run anyway**.

The game measures your computer in the main menu the first time and picks a picture quality to suit it. You can change that under Settings.

| | |
|---|---|
| W A S D, Shift | walk, hurry |
| Mouse | look, and point the torch |
| Left button or E | use, press, pick up, answer |
| Right button | lean in to something, or step back |
| F | torch on and off |
| 1 to 9, wheel, Tab | choose what you are holding, show your pockets |
| R | use what you are holding on yourself |
| Esc | pause |

## Work on it

| Folder | What is in it |
|---|---|
| `game/` | The Godot 4.7 project. `core/` holds the rules and knows nothing about the screen. `view/` draws the room, the papers and the endings. `tests/` plays the game by itself. |
| `art/` | Python that models, textures and bakes everything in Blender 5.2. No model was downloaded, apart from the people, who start from the MakeHuman base body. |
| `docs/` | The design, the walkthrough and the notes that ship with the game. |
| `site/` | The download page. |
| `web/` | Version 1, which ran in a browser. |

Open `game/project.godot` in Godot to run it. From a terminal:

```
godot --headless --path game --import
godot --headless --path game --script res://tests/run.gd
godot --path game res://tests/endings.tscn -- --fresh out=C:/some/folder
bash art/run.sh art/build_all.py
```

The second line plays one solution for every ending against the rules. The third plays them all in the real room and keeps three pictures of each. The last rebuilds every model and takes about ten minutes.

Pushing a tag such as `v2.0.1` builds the Windows game and puts it on the Releases page.

[docs/DESIGN.md](docs/DESIGN.md) explains the room and the console.

## Licence

The game is under the [MIT licence](LICENSE). [CREDITS.md](CREDITS.md) lists the work of others in it: the Godot engine, five fonts, and the MakeHuman base mesh.
