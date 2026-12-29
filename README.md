# Do Not Open

You are a guard. There is a door. Do not open it.

**[Play it in the browser](https://ahmedawadrit.github.io/do-not-open/)**. Nothing to install. It works with a mouse and keyboard or on a phone.

![A steel door with an enamel sign that says DO NOT OPEN](docs/img/title.jpg)

It is one pink room, one night shift and 137 endings. The door has a keypad, a pattern lock, a keyhole, a doorbell, a letterbox and a cat flap, and every one of them does something. So does the desk, the phone, the radio, the fuse box, the vending machine, the fish and the rug. Behind the door is a different room each time, depending on how you got it open.

| | |
|---|---|
| ![The guard room](docs/img/room.jpg) | ![The same door in the dark, with handwriting that glows under a violet torch](docs/img/violet.jpg) |
| The room, at the start of a shift | The same wall, once you find the torch |

## Controls

| | Mouse and keyboard | Phone |
|---|---|---|
| Walk | WASD or arrows, Shift to hurry | left thumb |
| Look | mouse | right thumb |
| Do something | click, E or Space | tap |
| Hold something you carry | number keys or wheel | tap it |
| Use it on yourself | F or right-click | Use on me |
| Step back from a close-up | Q or right-click | Step back |
| Pause | P or Esc | Pause |

Endings are kept in the browser under **Incident reports**. Each new one earns a hint, which you can spend on any ending you have not found.

![Four seated guards and one empty chair behind the door](docs/img/reunion.jpg)

## Run it yourself

There is no build step and nothing to download from npm. You need Node 20 or newer for the small file server and the tests.

```
npm start
npm test
```

`npm start` serves the game on http://localhost:4173. `npm test` plays one solution for every ending against the rules and checks that each lands where it should.

## How it is put together

- `src/core` holds the rules: every object, code, timer and ending. It never touches the screen, so the tests can play whole games in milliseconds.
- `src/view` draws the room and stages the endings with three.js. All models, textures and sounds are made in code. Apart from the fonts and the browser-tab icon, there are no asset files.
- `src/dev` has the solutions, a bot that plays them with real mouse and key events, and a contact sheet of every ending scene.

[docs/DESIGN.md](docs/DESIGN.md) explains the design and how to add an ending. [docs/WALKTHROUGH.md](docs/WALKTHROUGH.md) spoils everything.

## Licence

The game is under the [MIT licence](LICENSE). It includes [three.js](https://threejs.org) (MIT, in `vendor/three`) and five fonts under the SIL Open Font License (in `assets/fonts`): Archivo, Reenie Beanie, Covered By Your Grace, Nanum Pen Script and VT323.
