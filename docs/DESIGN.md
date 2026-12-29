# Design notes

Mild spoilers. The full ones are in [WALKTHROUGH.md](WALKTHROUGH.md).

## The idea

The instruction is on the wall in capital letters. The game is about how many ways there are to disobey it, or to obey it too well.

- **Everything answers.** If an object can be clicked, it does something, and most objects also react to the things you carry. When something looks like a joke, trying it should pay off.
- **The room is the menu.** There is no quest log. The handbook, the noticeboard, the phone and the walls tell you what might be possible.
- **An ending is a reward.** A shift can be over in ten seconds or last a whole night. Restarting takes one key, and each new ending earns a hint.
- **The horror stays polite.** Whatever is behind the door is never explained and never jumps out. Most of the time it is as confused as you are.

## Kinds of puzzle

| Kind | Examples |
|---|---|
| Codes | keypad, phone numbers, vending machine, terminal password, locker wheels, safe dial |
| Shapes | the nine-dot pattern lock |
| Violet light | handwriting, footprints and fingerprints that only show under the torch |
| Things you carry | about 30, each usable on objects or on yourself |
| Waiting | clocks, kettles, the six hours of the shift, staring too long |
| Power | six breakers that switch parts of the room off |
| Conversation | intercom, letterbox, phone, desk terminal |
| Rules | ten in the handbook, each of which notices being broken |

One real second is one minute on the wall clock. Sitting in the chair or hiding in the locker makes it run faster.

## The look

The walls are Baker-Miller pink, a shade once painted in holding cells because it was said to calm people down. The door is bottle green, close to its opposite, so it is the thing you look at from anywhere. It has a letterbox, a cat flap and a doormat because somebody has been treating it like a front door. The enamel sign on it is also the game's logo.

Behind the door the colours change with each ending. The one that matters is blue.

## Adding an ending

1. Add a line to `src/core/endings.js` in the right drawer: an id, a title, the text, a hint, and a scene. `door` picks the room behind the door, `cam` a camera move, `fx` an effect and `fade` a colour to end on.
2. Call `g.end('your-id')` from an object in `src/core/world.js`.
3. Write one solution in `src/dev/walkthroughs.js`. The tests fail until every ending has one that works.
4. For a room of its own, add a function to `src/view/chamber.js`. For a prop, add one to `src/view/props.js`.
5. Run `npm test`, then `npm run docs` to update the walkthrough.

## Checking by eye and by hand

Open the game with `?fresh`, which plays without saving, and use the browser console:

```js
const { sheet } = await import('/src/dev/sheet.js');
await sheet(0, 28);                 // stills from the first 28 endings
const { bot } = await import('/src/dev/bot.js');
await bot(['ribbon', 'miso']);      // plays them with real clicks, or all of them with bot()
```

`?play=ribbon` plays one solution on screen.

## Publishing

The live page is served from the `gh-pages` branch, which is a copy of `main`. `npm run deploy` runs the tests and pushes both.
