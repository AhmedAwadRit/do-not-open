import test from 'node:test';
import assert from 'node:assert/strict';
import { Game } from '../src/core/game.js';
import { ENDINGS, TOTAL } from '../src/core/endings.js';
import { WALKTHROUGHS, play } from '../src/dev/walkthroughs.js';
import { HOTSPOTS } from '../src/core/world.js';
import { DOCS, LETTERS } from '../src/core/texts.js';

const now = () => new Date(2026, 11, 29, 14, 37);

test('there are more than 100 endings and every one is written', () => {
  assert.ok(TOTAL > 100, String(TOTAL));
  assert.equal(new Set(ENDINGS.map((e) => e.id)).size, TOTAL);
  assert.equal(new Set(ENDINGS.map((e) => e.title)).size, TOTAL);
  for (const e of ENDINGS) { assert.ok(e.title && e.text && e.hint, e.id); assert.ok(Object.keys(e.scene).length, e.id + ' has no staging'); }
});
for (const e of ENDINGS) {
  test(`#${e.n} ${e.title} can be reached`, () => {
    assert.ok(WALKTHROUGHS[e.id], 'no walkthrough');
    assert.equal(play(e.id, new Game({ now })), e.id);
  });
}
test('nothing the player does at random can crash or wedge the game', () => {
  let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const pickOne = (a) => a[Math.floor(rnd() * a.length)];
  const args = { keypad: [0, 1, 2, 5, 7, 8, 'C'], phone: [0, 1, 5, 8, 9, 'D', 'H', 'C'], vending: ['A', 'B', 'C', 'D', 'F', 1, 2, 3, 6], locker: [0, 1, 2], fusebox: ['lights', 'lift', 'vent', 'console', 'maglock'], thermostat: [1, -1], safe: [8, 15, 61, 3], radio: ['power', 89.1, 97.3, 106.6, 'stop'], pattern: [[1, 2], [5, 6, 9]], terminal: ['gerald', 'help', 'mail', 'read 2', 'records', 'zz'] };
  const ids = Object.keys(HOTSPOTS).filter((i) => !HOTSPOTS[i].global);
  const seen = new Set();
  for (let run = 0; run < 400; run++) {
    const g = new Game({ now }); g.start();
    for (let i = 0; i < 260 && !g.state.over; i++) {
      const r = rnd(), s = g.state;
      if (s.menu) { g.choose(Math.floor(rnd() * s.menu.choices.length)); continue; }
      if (s.reading) { g.closeRead(); continue; }
      if (r < 0.1 && s.inv.length) g.hold(pickOne(s.inv)); else if (r < 0.15) g.self();
      else if (r < 0.35) g.tick(rnd() * 20);
      else { const id = pickOne(ids); g.act(id, args[id] && rnd() < 0.8 ? pickOne(args[id]) : undefined); g.prompt(id); }
      assert.ok(Number.isFinite(s.t));
      assert.ok(s.inv.every(Boolean));
    }
    if (g.state.over) seen.add(g.state.over);
  }
  assert.ok(seen.size > 24, 'random play only found ' + seen.size + ' endings');
});
test('every clue a code depends on is written somewhere in the room', () => {
  const all = JSON.stringify(DOCS) + JSON.stringify(LETTERS);
  for (const c of ['0000', '9999', '1961', '555-0188']) assert.ok(all.includes(c), c);
});
