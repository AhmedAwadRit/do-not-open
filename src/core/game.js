// The whole game with no graphics. Views read `state`, call act()/use()/choose(), and listen to events.
import { ENDINGS, BY_ID, TOTAL } from './endings.js';
import { ITEMS } from './codes.js';
import { DOCS, RULES } from './texts.js';
import { HOTSPOTS, onTick, onStart } from './world.js';

export const MIN_PER_SEC = 0.5;   // game minutes per real second: a shift is twelve real minutes
export const WAIT_MIN_PER_SEC = 8; // while sitting or hiding
export const SHIFT_END = 360;

export const freshState = () => ({
  t: 0, real: 0, over: null, started: false,
  inv: ['keycard'], held: null, got: {},
  strikes: 0, rules: {}, struck: {},
  small: false, sitting: false, hiding: false, peeping: 0, peeps: 0,
  clockedIn: false, shiftOver: false, touchedDoor: false,
  menu: null, reading: null, slow: 0, idle: 0, gaze: 0,
  power: { lights: true, maglock: true, lift: true, vent: true, console: true, mystery: true },
  lightSwitch: true, lampOn: true, flicks: [], darkFor: 0, failsafe: 0, stuffy: 0,
  kp: '', kpMsg: '', kpWrong: 0, lock: { code: false, key: false, pattern: false }, wheelTugs: 0,
  pins: 3, doorHits: 0, wallHits: 0, knocks: [], pleases: 0, bellAt: -999,
  signFixed: false, matUp: false,
  cover: false, presses: 0, cd: null, holding: null, holdFor: 0, hb: [], panicAt: null,
  drawer: { 1: false, 2: false, 3: 0 }, terminal: { in: false, mode: 'shell' }, ch: 1, chFor: 0,
  phone: { digits: '', line: null, hold: 0, emergency: 0 }, ring: null,
  radio: { on: false, f: 92.0, tape: null, tapeFor: 0, staticFor: 0 },
  locker: { dial: [0, 0, 0], open: false }, hideFor: 0, frozen: 0, coat: false,
  smokeTaken: false, clockBattery: true, cameraBlind: false, blindAt: null,
  axeGlass: true, alarm: false, water: 0, fuseOpen: false,
  memoUp: false, painting: false, safe: { nums: [], open: false }, vent: false,
  plant: { drinks: [], dug: false }, kettle: { hot: false, boil: 0 }, teas: 0, eaten: [],
  fish: { fed: [], fedReal: -999, taps: 0, out: false }, cat: 'away', catAt: null,
  vend: { credit: 0, sel: '', kicks: 0, tray: true, slot: null }, cushions: false, spins: 0,
  mirror: 0, rug: false, thermo: 19, hotFor: 0, coldFor: 0, flips: 0, squeaks: 0,
  letter: null, letters: [], nextLetter: { id: 'n1', at: 20 }, trust: 0, synced: false, knockedFive: false,
  pizzaAt: null, visitor: null, once: {}, knowsCode: false, tags: {},
});

const RULE_NAMES = RULES;

export class Game {
  constructor({ save, onSave, now } = {}) {
    this.save = Object.assign({ found: {}, runs: 0, hints: 3, hinted: {}, last: [], seenIntro: false }, save);
    this.onSave = onSave || (() => {});
    this.now = now || (() => new Date());
    this.fns = {};
    this.reset();
  }

  /* events */
  on(type, fn) { (this.fns[type] ||= []).push(fn); return this; }
  emit(type, data) { for (const f of this.fns[type] || []) f(data); }
  say(who, text, dur) { this.emit('say', { who, text, dur }); }
  sfx(name, arg) { this.emit('sfx', { name, arg }); }
  toast(text) { this.emit('toast', text); }
  fx(name, arg) { this.emit('fx', { name, arg }); }

  /* lifecycle */
  reset() {
    this.state = freshState();
    this.timers = [];
    this.finale = this.foundCount() >= TOTAL - 1 && !this.save.found.nothingleft;
    this.emit('reset');
  }
  start() {
    this.reset();
    this.state.started = true;
    this.save.runs++;
    onStart(this);
    this.onSave(this.save);
  }
  foundCount() { return ENDINGS.filter((e) => this.save.found[e.id]).length; }

  end(id) {
    const s = this.state;
    if (s.over) return false;
    if (!BY_ID[id]) throw new Error('No such ending: ' + id);
    const last = this.save.last;
    if (last.length >= 2 && last[0] === id && last[1] === id) id = 'habit';
    this.save.last = [id, ...last].slice(0, 2);
    s.over = id; s.menu = null; s.reading = null; this.timers = [];
    const isNew = !this.save.found[id];
    this.save.found[id] = (this.save.found[id] || 0) + 1;
    if (isNew) this.save.hints++;
    this.onSave(this.save);
    this.emit('ending', { id, isNew, ending: BY_ID[id] });
    return true;
  }
  // Every way of opening the door goes through here, because two endings are about opening it at all.
  openDoor(id) {
    const s = this.state;
    s.touchedDoor = true;
    if (s.real < 20) return this.end('coat');
    if ([2, 3, 4, 5, 6, 7, 8, 9, 10].every((n) => s.rules[n])) return this.end('everyrule');
    return this.end(id);
  }
  hint(id) {
    const v = this.save;
    if (v.hinted[id] || v.found[id]) return true;
    if (v.hints < 1) return false;
    v.hints--; v.hinted[id] = 1; this.onSave(v);
    return true;
  }

  /* time */
  after(sec, fn, tag) { this.timers.push({ at: sec, fn, tag }); }
  cancel(tag) { this.timers = this.timers.filter((t) => t.tag !== tag); }
  attention(sec = 7) { this.state.slow = Math.max(this.state.slow, sec); }
  poke() { this.state.idle = 0; }
  tick(dt) {
    while (dt > 0) { const step = Math.min(dt, 0.25); this._step(step); dt -= step; }
  }
  _step(dt) {
    const s = this.state;
    if (!s.started || s.over) return;
    s.real += dt; s.slow = Math.max(0, s.slow - dt);
    for (const t of this.timers) t.at -= dt;
    const due = this.timers.filter((t) => t.at <= 0);
    if (due.length) {
      this.timers = this.timers.filter((t) => t.at > 0);
      for (const t of due) { if (s.over) return; t.fn(); }
    }
    const waiting = (s.sitting || s.hiding) && !s.slow && !s.menu && !s.reading;
    const rate = s.menu || s.reading ? 0 : waiting ? WAIT_MIN_PER_SEC : MIN_PER_SEC;
    if (s.clockBattery) s.t += dt * rate;
    onTick(this, dt, s.clockBattery ? dt * rate : 0, waiting);
  }
  clock() {
    const m = Math.floor(this.state.t);
    return String(Math.floor(m / 60)).padStart(2, '0') + ':' + String(m % 60).padStart(2, '0');
  }
  lightsOn() { const s = this.state; return s.lightSwitch && s.power.lights; }

  /* inventory */
  has(item) { return this.state.inv.includes(item); }
  give(item, quiet) {
    const s = this.state;
    s.inv.push(item); s.got[item] = true; s.held = item;
    if (!quiet) { this.sfx('pickup'); this.toast('Picked up: ' + ITEMS[item].name); }
    if (this.has('torch_dead') && this.has('battery')) {
      this.take('torch_dead'); this.take('battery'); s.inv.push('torch'); s.held = 'torch';
      this.say('you', 'The battery fits the torch. The light it makes is violet, and the room looks like it has been written on.');
      this.sfx('click');
    }
  }
  take(item) {
    const s = this.state, i = s.inv.indexOf(item);
    if (i < 0) return false;
    s.inv.splice(i, 1);
    if (s.held === item) s.held = s.inv.includes(item) ? item : null;
    return true;
  }
  swap(a, b) { const s = this.state, i = s.inv.indexOf(a); if (i >= 0) s.inv[i] = b; if (s.held === a) s.held = b; s.got[b] = true; }
  hold(item) { const s = this.state; this.poke(); s.held = item && this.has(item) && s.held !== item ? item : null; this.sfx('tick'); }

  /* Company matters */
  strike(why, key) {
    const s = this.state;
    if (s.over || s.cameraBlind || (key && s.struck[key])) return;
    if (key) s.struck[key] = true;
    s.strikes++;
    this.sfx('strike');
    this.say('control', ['', 'Strike one. ', 'Strike two. ', 'Strike three. '][Math.min(3, s.strikes)] + why);
    this.emit('strike', s.strikes);
    if (s.strikes >= 3) this.after(2.5, () => this.end('letgo'));
  }
  breakRule(n) {
    const s = this.state;
    if (s.rules[n]) return;
    s.rules[n] = true;
    this.toast('Rule ' + n + ' broken: ' + RULE_NAMES[n - 1]);
    if ([2, 3, 4, 5, 6, 7, 8, 9, 10].every((k) => s.rules[k])) this.after(2, () => this.say('control', 'That is every rule except one. Please do not.'));
  }

  /* talk and text */
  menu(who, text, choices) { this.state.menu = { who, text, choices }; this.emit('menu', this.state.menu); }
  choose(i) {
    const m = this.state.menu;
    if (!m || !m.choices[i]) return;
    this.poke();
    this.state.menu = null;
    this.emit('menuclose');
    m.choices[i].f?.();
  }
  read(id) { this.state.reading = id; this.sfx('paper'); this.emit('read', { id, doc: DOCS[id] }); }
  closeRead() {
    const id = this.state.reading;
    if (!id) return;
    this.state.reading = null; this.sfx('paper'); this.emit('readclose', { id });
  }

  /* doing things */
  spot(id) { return HOTSPOTS[id]; }
  visible(id) { const h = HOTSPOTS[id]; return !!h && (!h.when || !!h.when(this.state, this)); }
  prompt(id) {
    const h = HOTSPOTS[id], s = this.state;
    if (!h) return null;
    const val = (v) => (typeof v === 'function' ? v(s, this) : v);
    const useful = s.held && h.use && (h.use[s.held] || h.use['*']);
    return { name: val(h.name), verb: useful ? 'Use ' + ITEMS[s.held].name.toLowerCase() : val(h.verb) || 'Look', use: !!useful };
  }
  canReach(id) { const h = HOTSPOTS[id]; return !this.state.small || !!h.low; }
  // A click. If you are holding something the target cares about, that is what happens.
  act(id, arg) {
    const s = this.state, h = HOTSPOTS[id];
    if (!h) throw new Error('No such hotspot: ' + id);
    if (s.over || !s.started) return;
    this.poke();
    if (h.global) return h.act(this, arg);
    if (s.menu || s.reading) return;
    if (!this.visible(id)) return;
    if (s.sitting && id !== 'chair') { s.sitting = false; }
    if (!this.canReach(id)) return this.say('you', 'It is a very long way up.');
    if (h.door) s.touchedDoor = true;
    if (s.peeping && id !== 'peephole') { s.peeping = 0; this.emit('peep', false); }
    if (arg === undefined && s.held && h.use) {
      const f = h.use[s.held] || h.use['*'];
      if (f) return f(this, s.held);
    }
    return h.act?.(this, arg);
  }
  // Press-and-hold targets (red button).
  press(id) { const s = this.state; if (!s.over) { s.holding = id; s.holdFor = 0; this.poke(); } }
  release() { this.state.holding = null; this.state.holdFor = 0; }
  // Use the thing in your hand on yourself.
  self() { const s = this.state; if (s.held && !s.menu && !s.reading && !s.over) { this.poke(); HOTSPOTS.self.act(this, s.held); } }
  lookAt(id) { this.state.gazeAt = id; }
  uvSeen(id) { const s = this.state; if (id === 'keypad' && !s.knowsCode) { s.knowsCode = true; } s.tags['uv_' + id] = true; }
  // The player's browser tab was hidden for this many seconds.
  wasAway(sec) { const s = this.state; if (s.started && !s.over && sec >= 20) this.end('lookedaway'); }
}
export { ENDINGS, BY_ID, TOTAL };
