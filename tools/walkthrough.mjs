// Writes docs/WALKTHROUGH.md from the same solutions the tests play. Run: npm run docs
import { writeFileSync } from 'node:fs';
import { ENDINGS, DRAWERS, TOTAL } from '../src/core/endings.js';
import { HOTSPOTS } from '../src/core/world.js';
import { ITEMS } from '../src/core/codes.js';
import { WALKTHROUGHS, compile } from '../src/dev/walkthroughs.js';
import { Game } from '../src/core/game.js';

let g, picked = '';
const fresh = () => { g = new Game({ save: {}, onSave: () => {} }); g.start(); const choose = g.choose.bind(g); g.choose = (i) => { picked = g.state.menu?.choices[i]?.t || picked; choose(i); }; };
const name = (id) => { let n = HOTSPOTS[id]?.name; try { if (typeof n === 'function') n = n(g.state, g); } catch { n = null; } return n || id; };
const item = (i) => (ITEMS[i]?.name || i).toLowerCase();
const low = (s) => (/^(Gerald|Miso)/.test(s) ? s : s.charAt(0).toLowerCase() + s.slice(1));
const say = (step) => {
  const i = step.indexOf(' '), v = i < 0 ? step : step.slice(0, i), r = i < 0 ? '' : step.slice(i + 1);
  if (v === 'do') {
    const [, id, held, arg] = r.match(/^(\S+)(?: with (\S+))?(?: (\S+))?$/), n = low(name(id));
    if (id === 'quit') return 'pause and quit'; if (id === 'konami') return 'up up down down left right left right B A';
    if (arg !== undefined) return { safe: `dial ${arg}`, locker: `turn locker wheel ${+arg + 1}`, fusebox: `flip ${arg}`, radio: arg === 'power' ? 'radio on' : `tune to ${arg}`, thermostat: +arg > 0 ? 'warmer' : 'colder' }[id] || `${n}: ${arg}`;
    if (held && held !== 'none') return `use ${item(held)} on ${n}`; if (id.startsWith('p_')) return `take ${n}`; return n;
  }
  const m = { wait: `wait ${r} s`, pick: picked.startsWith('"') ? picked : `"${picked}"`, key: r === 'NOW' ? 'type the time on your own clock' : `keypad ${r}`, draw: `pattern ${r}`, dial: `dial ${r}`, vend: `vend ${r}`, term: `type ${r.toUpperCase()}`, self: `use ${item(r)} on yourself`, sit: 'sit down', close: 'put it down', see: `torch on ${low(name(r))}`, look: `look at ${low(name(r))}`, press: `hold ${low(name(r))}`, away: `leave the tab for ${r} s`, title: 'choose Go home on the title screen', fast: 'be quick, within 20 s of starting', repeat: `get ending "${r.split(' ')[0]}" ${r.split(' ')[1]} times`, findall: 'find every other ending' };
  if (v === 'until') { const t = +r; return `wait until ${String(Math.floor(t / 60)).padStart(2, '0')}:${String(Math.floor(t % 60)).padStart(2, '0')}`; }
  return m[v] || step;
};
const squash = (a) => { const out = []; for (const x of a) { const l = out[out.length - 1]; if (l && l.t === x) l.n++; else out.push({ t: x, n: 1 }); } return out.map((o) => (o.n > 1 ? `${o.t} ×${o.n}` : o.t)); };

let md = `# Walkthrough\n\nEvery one of the ${TOTAL} endings, spoiled. This file is written by \`npm run docs\` from the solutions the tests play, so it cannot be out of date. There is usually more than one way; this is one.\n\nOne second of standing around is one minute on the wall clock. Steps in quotes are answers to pick.\n\nTo watch one play itself, open the game with \`?play=<id>\`.\n`;
const how = (id) => {
  fresh(); if (!WALKTHROUGHS[id].startsWith('fast')) g.tick(21); const out = [];
  if (id === 'nothingleft') return 'find every other ending, start a shift, go through the door';
  for (const st of compile(id, g)) { if (g.state.over) break; const pre = st.v === 'pick' ? null : say(st.label); st.run(); out.push(pre ?? say(st.label)); }
  if (/^wait [1-4] s$/.test(out[out.length - 1])) out.pop(); return squash(out).join(', ').replace(/\|/g, '/');
};
for (const d of DRAWERS) {
  const list = ENDINGS.filter((e) => e.drawer === d); md += `\n## ${d}\n\n${list[0].blurb}\n\n| No. | Ending | id | How |\n|---|---|---|---|\n`;
  for (const e of list) md += `| ${String(e.n ?? ENDINGS.indexOf(e) + 1).padStart(3, '0')} | ${e.title} | \`${e.id}\` | ${how(e.id)} |\n`;
}
writeFileSync(new URL('../docs/WALKTHROUGH.md', import.meta.url), md); console.log('docs/WALKTHROUGH.md', md.length, 'characters');
