// Every object in the room and what happens when you interfere with it.
import { KEYPAD, OFFICIAL_CODE, PATTERNS, OFFICIAL_PATTERN, normPattern, LOCKER, SAFE, PASSWORD, OVERRIDE, stationAt, VEND, ITEMS } from './codes.js';
import { LETTERS, MAILS } from './texts.js';

const pad = (n) => String(n).padStart(2, '0');
const once = (g, key) => { if (g.state.once[key]) return false; g.state.once[key] = true; return true; };
const nth = (n, arr) => arr[Math.min(n, arr.length) - 1];
const food = ['crisps', 'chocolate', 'sandwich', 'pizza'];

const H = {};
export const HOTSPOTS = H;
const pick = (id, item, name, when, extra = {}) => {
  H[id] = { name, verb: 'Take', when: (s, g) => !s.got[item] && when(s, g), act: (g) => { g.give(item); extra.then?.(g); }, ...extra };
};

/* ================================================================ THE DOOR */
H.door = {
  name: 'The door', door: true,
  verb: (s, g) => (g.finale ? 'Go through' : 'Knock'),
  act(g) {
    const s = g.state;
    if (g.finale) return g.end('nothingleft');
    g.breakRule(10);
    g.sfx('knock');
    s.knocks = s.knocks.filter((k) => s.real - k < 7); s.knocks.push(s.real);
    if (s.knocks.length === 5) {
      s.knocks = [];
      g.after(1.6, () => g.end('twobits'), 'answer');
      g.say('sys', '(Five knocks. The strip light stops buzzing.)');
      return;
    }
    if (s.t >= 120 && s.knocks.length === 1) g.after(3.2, () => { if (g.state.knocks.length < 3) doorKnocks(g); }, 'reply');
  },
  use: {
    axe(g) {
      const s = g.state; s.doorHits++; g.sfx('axedoor'); g.fx('shake', 0.5);
      g.strike('Fires only, please.', 'axeuse');
      if (s.doorHits >= 5) return g.end('ow');
      g.say('sys', nth(s.doorHits, ['(The axe bounces.)', '(A scratch, about as long as an eyelash.)', '(Somewhere inside, something shifts its weight.)', '(You hear a breath being drawn in.)']));
    },
    screwdriver: (g) => g.say('you', 'No screws on the front. The hinges look promising.'),
    signhalf: (g) => H.sign.use.signhalf(g),
    duck: (g) => squeak(g),
    extinguisher: (g) => { g.sfx('foam'); g.fx('foam', 'door'); g.say('you', 'It wasn\'t on fire. Now it\'s not on fire and damp.'); },
  },
};
const doorKnocks = (g) => {
  g.sfx('doorknocks', [3, 1, 4, 2]); g.fx('doorknocks', [3, 1, 4, 2]);
  g.say('door', '• • •    •    • • • •    • •', 7);
  g.attention(9);
};
H.sign = {
  name: 'Enamel sign', door: true, verb: 'Read',
  act: (g) => g.say('you', g.state.signFixed ? 'DO NOT OPEN UNTIL PAINT IS DRY.' : 'DO NOT OPEN. The bottom edge is snapped off, as if there used to be more of it.'),
  use: { signhalf(g) { g.state.signFixed = true; g.take('signhalf'); g.sfx('clunk'); g.after(1.4, () => g.openDoor('restofsign')); } },
};
H.peephole = {
  name: 'Peephole', door: true, hold: true, verb: 'Look through',
  act(g) {
    const s = g.state;
    if (s.peeping) { s.peeping = 0; g.emit('peep', false); return; }
    s.peeping = 0.01; s.peeps++; g.emit('peep', true);
    g.say('you', nth(s.peeps, ['Dark in there. Warm, wet sort of dark.', 'Still dark. It moves a bit when I do.', 'It\'s not dark. It\'s black. There\'s a difference and I don\'t like it.']));
  },
};
H.letterbox = {
  name: (s) => (s.letter ? 'Letterbox (there\'s a note)' : 'Letterbox'), door: true, verb: (s) => (s.letter ? 'Take the note' : 'Open'),
  act(g) {
    const s = g.state;
    if (s.letter) return readLetter(g);
    g.sfx('flap');
    g.menu('you', 'A brass letterbox. A little warm air comes out of it.', [
      { t: 'Reach in', f: () => { g.sfx('flap'); g.end('handshake'); } },
      { t: 'Say hello through it', f: () => { g.breakRule(3); g.say(s.letters.length ? 'other' : 'sys', s.letters.length ? 'Write it down. They listen.' : '(Somebody moves a chair.)'); } },
      { t: 'Close it' },
    ]);
  },
  use: {
    ironkey: (g) => { g.take('ironkey'); posted(g); g.after(2, () => g.openDoor('theirturn')); },
    resign_signed: (g) => { g.take('resign_signed'); posted(g); g.after(2, () => g.openDoor('accepted')); },
    resign: (g) => g.say('you', 'It isn\'t signed. Whoever\'s in there will want it signed.'),
    handbookc: (g) => { g.take('handbookc'); posted(g); g.after(2, () => g.end('policy')); },
    keycard: (g) => { g.take('keycard'); posted(g); g.after(2, () => { g.sfx('ding'); g.end('identity'); }); },
    tape: (g) => { g.take('tape'); posted(g); g.after(2, () => g.end('mixtape')); },
    torch: (g) => { g.take('torch'); posted(g); g.after(2, () => g.end('lightreading')); },
    torch_dead: (g) => g.say('you', 'A dead torch is a rude thing to post.'),
    crisps: (g) => feedDoor(g, 'crisps'), chocolate: (g) => feedDoor(g, 'chocolate'),
    sandwich: (g) => g.say('you', 'It won\'t fit. The cat flap might take it.'),
    pizza: (g) => g.say('you', 'Not through there. It would have to be the cat flap.'),
    coin(g) { g.take('coin'); posted(g); g.after(2, () => { g.say('sys', '(The coin comes back. It is still warm, and it has been polished.)'); g.give('coin', true); g.sfx('coin'); }); },
    pen: (g) => g.say('you', 'I\'d rather keep it. They seem to have their own.'),
    photo: (g) => g.say('you', 'Not that.'),
    brasskey: (g) => { g.take('brasskey'); posted(g); g.after(2, () => { g.give('brasskey', true); g.say('other', 'Not mine. Try your desk.'); }); },
    axe: (g) => g.say('you', 'It won\'t fit, and it sends the wrong message.'),
    duck: (g) => g.say('you', 'I\'d miss it.'),
    signhalf: (g) => g.say('you', 'It belongs on the front, not the inside.'),
    redcard: (g) => g.say('you', 'Give them a promotion? They\'d have to come round here to take it.'),
  },
};
const posted = (g) => { g.sfx('flap'); g.say('sys', '(It drops. It takes slightly too long to land.)'); };
const feedDoor = (g, item) => {
  g.take(item); g.breakRule(4); g.sfx('flap');
  if (once(g, 'fed_' + item)) g.state.trust++;
  g.after(1.5, () => { g.say('sys', '(Rustling. Then a small, pleased noise.)'); });
};
H.catflap = {
  name: 'Cat flap', door: true, low: true, verb: (s) => (s.small ? 'Go in' : 'Push'),
  act(g) {
    if (g.state.small) return g.openDoor('throughflap');
    g.sfx('flap'); g.say('you', 'A cat flap. In a containment door. There\'s a name painted on it: MISO, with a very large M.');
  },
  use: {
    sandwich(g) {
      g.take('sandwich'); g.breakRule(4); g.state.trust++; g.sfx('flap');
      if (g.state.cat === 'away') { g.state.cat = 'coming'; g.state.catAt = g.state.t + 8; }
      g.say('sys', '(You leave the sandwich half in and half out.)');
    },
    crisps: (g) => feedDoor(g, 'crisps'), chocolate: (g) => feedDoor(g, 'chocolate'),
    pizza(g) { g.take('pizza'); g.breakRule(4); g.sfx('flap'); g.after(1.5, () => g.end('extralarge')); },
    mug_tea(g) {
      g.swap('mug_tea', 'mug'); g.breakRule(4); g.sfx('flap');
      if (once(g, 'teagift')) g.state.trust++;
      g.after(2, () => g.say(g.state.letters.length ? 'other' : 'sys', g.state.letters.length ? 'Oh, bless you.' : '(A slurp. The mug slides back, empty and rinsed.)'));
    },
    cat(g) { g.say('you', 'Miso looks at the flap, and then at me, and does not go through it.'); },
    duck: (g) => squeak(g),
  },
};
H.mat = {
  name: 'Doormat', low: true, door: true, verb: (s) => (s.matUp ? 'Put it back' : 'Lift'),
  act(g) {
    g.state.matUp = !g.state.matUp; g.sfx('cloth');
    if (g.state.matUp && !g.state.got.matkey) g.say('you', 'You have got to be joking.');
  },
};
pick('p_matkey', 'matkey', 'Key', (s) => s.matUp, { low: true });
H.bell = {
  name: 'Doorbell', door: true, verb: 'Ring',
  act(g) {
    g.state.bellAt = g.state.real; g.sfx('chime');
    g.after(2.5, () => g.say('sys', nth(g.state.once.bell = (g.state.once.bell || 0) + 1, ['(Slippers. They\'re in no hurry. They stop just behind the door, listening for you.)', '(Slippers again. A sigh.)', '(Slippers. Muttering.)'])), 'bell');
  },
};
H.plaque = { name: 'Brass plaque', verb: 'Read', act: (g) => g.read('plaque') };
H.days = { name: 'Safety board', verb: 'Read', act: (g) => g.say('you', 'DAYS SINCE LAST OPENING: 8395. That\'s twenty-three years. So it has been opened before.') };
H.hollow = {
  name: (s) => (s.tags.uv_hollow ? 'Thin bit of wall' : 'Wall'), verb: (s) => (s.tags.uv_hollow ? 'Tap' : 'Touch'),
  act: (g) => { g.sfx('tap'); g.say('you', g.state.tags.uv_hollow ? 'Hollow. Somebody marked it for a reason.' : 'Pink. It sounds a little different just here.'); },
  use: {
    axe(g) {
      g.state.wallHits++; g.sfx('axewall'); g.fx('shake', 0.4); g.strike('That is a wall.', 'axeuse');
      if (g.state.wallHits >= 3) return g.end('longway');
      g.say('you', nth(g.state.wallHits, ['Plaster. Pink all the way through.', 'There\'s air behind it.']));
    },
  },
};

/* ---------- locks */
H.keypad = {
  name: 'Keypad', door: true, focus: true, verb: 'Use',
  act(g, key) {
    const s = g.state;
    if (key === undefined) return;
    if (!s.power.console) { g.sfx('dead'); return g.say('you', 'No power.'); }
    if (key === 'C') { s.kp = ''; s.kpMsg = ''; g.sfx('beep', 0); return; }
    if (s.kp.length >= 4) s.kp = '';
    s.kpMsg = ''; s.kp += key; g.sfx('beep', Number(key) + 1);
    if (s.kp.length < 4) return;
    const c = s.kp, d = g.now();
    if (c === OFFICIAL_CODE) {
      s.knowsCode = true; s.kpMsg = 'OK';
      if (!s.lock.code) { s.lock.code = true; g.sfx('unlock'); g.fx('lamp', 'code'); g.say('sys', '(One of the three lamps over the lock panel lights up. The wheel gives a little.)'); }
      return;
    }
    const hit = KEYPAD[c] || (c === pad(d.getHours()) + pad(d.getMinutes()) ? 'punctual' : null);
    if (hit) { s.kpMsg = 'OK'; g.sfx('unlock'); g.after(1.2, () => g.openDoor(hit)); return; }
    s.kpWrong++; s.kpMsg = 'NO'; g.sfx('wrong');
    if (s.kpWrong >= 10) return void g.after(1, () => g.openDoor('bruteforce'));
    const l = { 1: 'No.', 3: 'Still no.', 5: 'The keypad would like you to stop guessing.', 7: 'It has started sighing between tries.', 9: 'I think it\'s going to do something.' }[s.kpWrong];
    if (l) g.say(s.kpWrong < 5 ? 'sys' : 'you', l);
  },
  use: {
    mug_tea: (g) => { g.swap('mug_tea', 'mug'); g.sfx('spark'); g.after(1.5, () => g.openDoor('everynumber')); },
    mug_water: (g) => { g.swap('mug_water', 'mug'); g.sfx('spark'); g.after(1.5, () => g.openDoor('everynumber')); },
    mug_fish: (g) => g.say('you', 'Absolutely not. He\'s the Regional Manager.'),
    axe: (g) => g.say('you', 'I\'d never find out the code.'),
  },
};
H.pattern = {
  name: 'Pattern lock', door: true, focus: true, verb: 'Use',
  act(g, dots) {
    const s = g.state;
    if (!Array.isArray(dots) || !dots.length) return;
    const p = normPattern(dots);
    if (p === OFFICIAL_PATTERN) {
      if (!s.lock.pattern) { s.lock.pattern = true; g.sfx('unlock'); g.fx('lamp', 'pattern'); g.say('sys', '(A lamp lights. The S stays on the glass for a second, as if someone on the other side had drawn it back.)'); }
      return;
    }
    if (PATTERNS[p]) { g.sfx('unlock'); g.after(1, () => g.openDoor(PATTERNS[p])); return; }
    g.sfx('wrong');
    if (once(g, 'patwrong')) g.say('you', 'Not that shape. It must be a shape somebody would remember.');
  },
};
H.keyhole = {
  name: (s) => (s.lock.key ? 'Keyhole (key in)' : 'Keyhole'), door: true, verb: (s) => (s.lock.key ? 'Take key back' : 'Look into'),
  act(g) {
    const s = g.state;
    if (s.lock.key) { s.lock.key = false; g.give('ironkey', true); g.sfx('key'); return; }
    g.say('you', 'There\'s a light in there. It goes out when I look, like a fridge.');
  },
  use: {
    ironkey(g) {
      g.take('ironkey'); g.state.lock.key = true; g.sfx('key'); g.fx('lamp', 'key');
      g.say('sys', '(It turns. A lamp lights. The wheel gives a little.)');
    },
    brasskey(g) { g.take('brasskey'); g.sfx('snap'); g.after(1.2, () => g.end('wrongkey')); },
    matkey(g) { g.take('matkey'); g.sfx('key'); g.after(1.2, () => g.openDoor('spareKey')); },
    screwdriver: (g) => g.say('you', 'That\'s how you lose a screwdriver.'),
  },
};
H.wheel = {
  name: 'Wheel', door: true, verb: 'Turn',
  act(g) {
    const s = g.state, k = (s.lock.code ? 'c' : '') + (s.lock.key ? 'k' : '') + (s.lock.pattern ? 'p' : '');
    if (!k) {
      s.wheelTugs++; g.sfx('strain'); g.fx('shake', 0.1);
      if (s.wheelTugs >= 10) return g.end('upperbody');
      return void g.say('you', nth(s.wheelTugs, ['Locked. Three little lamps above the panel, all dark.', 'Locked. It moved a hair. Or I did.', 'Something in it creaks. Might be me.', 'I felt that give.', 'It\'s definitely looser.', 'It is coming.', 'Nearly.', 'Nearly.', 'One more.']));
    }
    g.sfx('wheel'); g.fx('wheel');
    const to = { c: 'smallerdoor', k: 'mops', p: 'wetpaint', ck: 'behindyou', cp: 'signage', kp: 'breathesin' }[k]
      || (s.synced && s.knockedFive && s.t >= 298 ? 'bothsides' : 'stillwarm');
    g.after(1.8, () => g.openDoor(to));
  },
};
H.lamps = { name: 'Three lamps', verb: 'Look', act: (g) => g.say('you', 'Numbers, metal, shape. ' + (['no', 'one', 'two', 'all three'][Object.values(g.state.lock).filter(Boolean).length]) + ' lit.') };
H.hinge = {
  name: 'Hinges', door: true, verb: 'Look',
  act: (g) => g.say('you', g.state.pins === 3 ? 'Three hinge pins, each held by a screw. On my side of the door. That seems like an oversight.' : 'Down to ' + g.state.pins + '.'),
  use: {
    screwdriver(g) {
      const s = g.state; s.pins--; g.sfx('screw');
      if (s.pins <= 0) return void g.after(1, () => g.openDoor('unhinged'));
      g.say('you', s.pins === 2 ? 'One pin out. It didn\'t seem to mind.' : 'Two out. The door has started to lean.');
    },
    axe: (g) => H.door.use.axe(g),
  },
};
H.intercom = {
  name: 'Intercom', door: true, verb: 'Talk',
  act(g) {
    const s = g.state;
    g.sfx('click');
    const talk = (who, line) => () => { g.breakRule(3); g.sfx('click'); if (line) g.after(0.9, () => g.say(who, line)); };
    g.menu('you', 'You hold down the button on the intercom.', [
      { t: '"Knock knock."', f: () => { g.breakRule(3); g.after(1, () => g.menu('door', 'Who\'s there?', [
        { t: '"Door."', f: () => g.after(1, () => g.menu('door', 'Door who?', [
          { t: '"..."', f: () => g.after(1.5, () => g.openDoor('knockknock')) },
          { t: 'Let go of the button' }])) },
        { t: '"The guard."', f: () => g.say('door', 'Oh. You\'re allowed to be there. That isn\'t a joke.') },
        { t: 'Let go of the button' }])); } },
      { t: '"Please."', f: () => {
        g.breakRule(3); s.pleases++; g.sfx('click');
        if (s.pleases >= 3) return void g.after(1.5, () => g.openDoor('please'));
        g.after(1, () => g.say('door', s.pleases === 1 ? '...pardon?' : 'Say that again.'));
      } },
      { t: '"What are you?"', f: talk('door', 'A door. What do you need me to be?') },
      { t: 'Let go of the button' },
    ]);
  },
};

/* ================================================================ RED BUTTON */
H.redbutton = {
  name: (s) => (s.cover ? 'Red button' : 'Glass cover'), hold: true, verb: (s) => (s.cover ? (s.cd !== null ? 'Press (stop)' : 'Press') : 'Lift'),
  act(g) {
    const s = g.state;
    if (!s.cover) { s.cover = true; g.sfx('glass'); if (once(g, 'cover')) g.say('control', 'You have lifted the cover. People do that. Now they put it back.'); return; }
    s.presses++; g.sfx('bigbutton'); g.breakRule(2);
    if (!s.power.console) return g.say('you', 'Click. No power. Oddly unsatisfying.');
    g.strike('You pressed the red button.', 'red');
    if (s.presses >= 25) return g.end('compulsion');
    if (s.cd === null) {
      s.cd = 60; g.fx('countdown', true);
      if (s.presses === 1) g.after(3, () => g.say('control', 'There is now a number. We would like there to not be a number. You could press it again.'), 'cdsay');
    } else {
      const c = s.cd; s.cd = null; g.fx('countdown', false); g.cancel('cdsay');
      if (c <= 3) return g.end('showingoff');
      g.say('control', nth(Math.ceil(s.presses / 2), ['Thank you. Do not do that again.', 'And again you have stopped it. Is this fun for you?', 'We are going to stop commenting.', '...']));
    }
  },
  use: {
    axe(g) { if (!g.state.cover) { g.state.cover = true; } g.sfx('smash'); g.breakRule(2); g.end('overkill'); },
    cat(g) { if (!g.state.cover) return g.say('you', 'Miso sits on the glass. The glass holds. Miso looks at me as though that\'s my fault.'); g.take('cat'); g.breakRule(2); g.sfx('meow'); g.after(1.5, () => g.openDoor('itwasthecat')); },
    screwdriver: (g) => H.pedestal.use.screwdriver(g),
  },
};
H.pedestal = {
  name: 'Pedestal', low: true, verb: 'Look',
  act: (g) => g.say('you', 'A side panel with four screws.' + (g.state.hb.length ? ' There\'s a round gap in the top I hadn\'t noticed. ' + g.state.hb.length + ' of seven tiny lights are on.' : ' And seven tiny unlit lights in a row.')),
  use: { screwdriver(g) { g.sfx('screw'); g.after(1.5, () => g.end('followwire')); } },
};
H.gold = { name: 'Gold button', when: (s) => s.hb.length >= 7, verb: 'Press', act: (g) => { g.sfx('bigbutton'); g.end('gold'); } };
const HB = {
  1: ['under the desk', () => true, true], 2: ['in the plant pot', (s) => s.plant.dug, true], 3: ['on the back of the painting', (s) => s.painting],
  4: ['on the side of the vending machine', () => true], 5: ['inside the fuse box', (s) => s.fuseOpen], 6: ['under the memo', (s) => s.memoUp], 7: ['inside the locker', (s) => s.locker.open],
};
for (const n of [1, 2, 3, 4, 5, 6, 7]) {
  H['hb' + n] = {
    name: 'Tiny button marked ' + n, verb: 'Press', when: HB[n][1], low: HB[n][2], global: false,
    act(g) {
      const s = g.state;
      g.sfx('note', n);
      if (s.hb.includes(n)) return;
      s.hb.push(n);
      const o = s.hb.join('');
      if (s.hb.length === 1) g.say('you', 'A tiny button marked ' + n + '. Something lit up on the pedestal.');
      if (o === '1234567') return void g.after(1.4, () => g.openDoor('inorder'));
      if (o === '7654321') return void g.after(1.4, () => g.end('backwards'));
      if (s.hb.length === 7) { g.fx('goldrise'); g.sfx('goldrise'); g.say('you', 'Something just came up out of the pedestal. It\'s gold.'); }
    },
  };
}

/* ================================================================ DESK */
H.panic = {
  name: 'Silent alarm', low: true, verb: 'Press',
  act(g) {
    if (g.state.panicAt !== null) return g.say('you', 'I\'ve pressed it. It\'s silent, so who knows.');
    g.state.panicAt = g.state.t; g.sfx('click'); g.say('you', 'Nothing. I suppose that\'s the point of a silent alarm. The sticker says RESPONSE WITHIN 45 MIN.');
  },
};
H.handbook = {
  name: 'Guard\'s Handbook', verb: 'Read', when: (s) => !s.got.handbookc || false,
  act: (g) => g.menu('you', 'Six pages, the last one stuck down. A coffee ring on the cover.', [
    { t: 'Read it', f: () => g.read('handbook') },
    { t: 'Take it', f: () => { g.give('handbookc'); } },
    { t: 'Leave it' }]),
};
pick('p_pen', 'pen', 'Pen', () => true);
H.photo = { name: 'Photograph', verb: 'Look at', act: (g) => g.read('photo') };
H.p_mug = { name: 'Mug', verb: 'Take', when: (s) => !s.got.mug, act: (g) => g.give('mug') };
H.lamp = { name: 'Desk lamp', verb: (s) => (s.lampOn ? 'Turn off' : 'Turn on'), act: (g) => { g.state.lampOn = !g.state.lampOn; g.sfx('switch'); } };
H.drawer1 = { name: 'Top drawer', low: true, verb: (s) => (s.drawer[1] ? 'Close' : 'Open'), act: (g) => { g.state.drawer[1] = !g.state.drawer[1]; g.sfx('drawer'); } };
pick('p_resign', 'resign', 'A form', (s) => s.drawer[1], { low: true });
pick('p_fishfood', 'fishfood', 'Fish food', (s) => s.drawer[1], { low: true });
H.kpmanual = { name: 'Leaflet', verb: 'Read', low: true, when: (s) => s.drawer[1], act: (g) => g.read('kpmanual') };
H.drawer2 = {
  name: 'Middle drawer', low: true, verb: (s) => (s.once.d2 ? (s.drawer[2] ? 'Close' : 'Open') : 'Try'),
  act(g) {
    const s = g.state;
    if (!s.once.d2) { g.sfx('locked'); return g.say('you', 'Locked. Small keyhole, brass.'); }
    s.drawer[2] = !s.drawer[2]; g.sfx('drawer');
  },
  use: { brasskey(g) { const s = g.state; if (s.once.d2) return H.drawer2.act(g); s.once.d2 = true; s.drawer[2] = true; g.sfx('unlock'); g.sfx('drawer'); } },
};
pick('p_tape', 'tape', 'Cassette', (s) => s.drawer[2], { low: true });
H.doodle = { name: 'Envelope', verb: 'Look at', low: true, when: (s) => s.drawer[2], act: (g) => g.read('doodle') };
H.drawer3 = {
  name: 'Bottom drawer', low: true, verb: 'Pull',
  act(g) {
    const s = g.state;
    if (s.drawer[3] >= 4) return g.say('you', 'It\'s open. It\'s never going to close again, either.');
    s.drawer[3]++; g.sfx(s.drawer[3] >= 4 ? 'drawer' : 'strain');
    if (s.drawer[3] < 4) g.say('you', nth(s.drawer[3], ['Stuck.', 'Stuck, but it squeaked. Drawers don\'t squeak like that.', 'Nearly.']));
  },
};
pick('p_duck', 'duck', 'Rubber duck', (s) => s.drawer[3] >= 4, { low: true });
H.chair = {
  name: 'Chair', low: true, verb: (s) => (s.sitting ? 'Get up' : 'Use'),
  act(g) {
    const s = g.state;
    if (s.sitting) { s.sitting = false; g.sfx('chair'); return; }
    if (s.small) return g.say('you', 'It would take a rope.');
    g.menu('you', 'A swivel chair. The seat is still warm.', [
      { t: 'Sit and wait', f: () => { s.sitting = true; s.slow = 0; g.sfx('chair'); g.say('you', 'You settle in. Time passes faster when nobody\'s using it.'); } },
      { t: 'Spin', f: () => {
        s.spins++; g.breakRule(7); g.sfx('spin'); g.fx('spin');
        if (s.spins >= 10) return g.end('dizzy');
        if (s.spins === 4) g.say('control', 'We can see you.');
        if (s.spins === 7) g.say('you', 'I\'ve lost track of the lift.');
      } },
      { t: 'Check the cushion', f: () => {
        if (s.cushions) return g.say('you', 'Crumbs.');
        s.cushions = true; g.give('coin'); g.say('you', 'A coin, and somebody\'s tooth. I\'m having the coin.');
      } },
      { t: 'Leave it' }]);
  },
};
H.kettle = {
  name: 'Kettle', verb: (s) => (s.kettle.hot ? 'Hot' : s.kettle.boil ? 'Boiling' : 'Switch on'),
  act(g) {
    const k = g.state.kettle;
    if (k.hot || k.boil) return g.say('you', k.hot ? 'It\'s boiled. I need the mug.' : 'It\'s thinking about it.');
    k.boil = 6; g.sfx('kettle');
  },
  use: {
    mug(g) {
      if (g.state.kettle.hot) { g.swap('mug', 'mug_tea'); g.sfx('pour'); if (once(g, 'tea')) g.say('you', 'Tea. The one thing in this room that behaves as expected.'); }
      else { g.swap('mug', 'mug_water'); g.sfx('pour'); g.say('you', 'Cold water. I could have waited for it to boil.'); }
    },
    mug_water(g) { if (g.state.kettle.hot) { g.swap('mug_water', 'mug_tea'); g.sfx('pour'); } else H.kettle.act(g); },
  },
};

/* ================================================================ TERMINAL AND CCTV */
H.terminal = {
  name: 'Terminal', focus: true, verb: 'Use',
  act(g, line) { if (line !== undefined) g.emit('term', { in: line, out: term(g, String(line)) }); },
};
export const termPrompt = (g) => { const t = g.state.terminal; return t.mode === 'game' ? '>' : t.mode === 'override' ? 'OVERRIDE WORD:' : t.in ? '0417>' : 'PASSWORD:'; };
export const termGreeting = (g) => (g.state.terminal.in ? ['TYPE HELP FOR HELP.'] : ['DOOR MONITORING TERMINAL', 'YOUR PASSWORD IS THE NAME OF YOUR MANAGER.']);
function term(g, raw) {
  const s = g.state, t = s.terminal, c = raw.trim().toLowerCase().replace(/\s+/g, ' ');
  g.sfx('enter');
  if (!c) return [];
  if (!t.in) {
    if (c === PASSWORD) { t.in = true; g.sfx('chirp'); return ['WELCOME, GUARD 0417.', 'YOU HAVE ' + MAILS.length + ' MESSAGES.', 'TYPE HELP FOR HELP.']; }
    return ['NO. HE IS DISAPPOINTED.', 'HINT: HE IS IN THE ROOM WITH YOU.'];
  }
  if (t.mode === 'game') {
    if (/^(open|open door|open the door)$/.test(c)) { g.after(1.5, () => g.openDoor('nestedgame')); return ['YOU OPEN THE DOOR.', 'INSIDE IS SOMEONE PLAYING THIS.']; }
    if (c === 'wait') return ['YOU GUARD THE DOOR. +1 POINT.'];
    if (c === 'look') return ['YOU ARE IN A PINK ROOM. THERE IS A DOOR.', 'THERE IS A TERMINAL HERE. IT HAS A GAME ON IT.'];
    if (c === 'quit' || c === 'exit') { t.mode = 'shell'; return ['FINAL SCORE: STILL A GUARD.']; }
    return ['YOU CAN: LOOK, WAIT, QUIT.', 'YOU CANNOT: OPEN DOOR.'];
  }
  if (t.mode === 'override') {
    t.mode = 'shell';
    if (c === OVERRIDE) { g.after(2, () => g.openDoor('sudo')); return ['ACCESS GRANTED.', 'W H Y   D I D N \' T   Y O U   J U S T   S A Y']; }
    return ['INCORRECT. THE WORD IS KNOWN ONLY TO GUARDS WHO LEFT,', 'AND WE TAPED OVER MOST OF THOSE.'];
  }
  const [cmd, ...rest] = c.split(' '), arg = rest.join(' ');
  switch (cmd) {
    case 'help': return ['MAIL            LIST MESSAGES', 'READ <N>        READ ONE', 'REPLYALL        TELL EVERYBODY SOMETHING', 'ROSTER          WHO IS ON SHIFT', 'RECORDS         WHO HAS EVER BEEN ON SHIFT', 'OPEN DOOR       DO NOT', 'RUN DNO         GAME', 'LOGOUT'];
    case 'mail': return MAILS.map((m, i) => (i + 1) + '. ' + m.from.toUpperCase() + ' - ' + m.subj.toUpperCase());
    case 'read': { const m = MAILS[parseInt(arg, 10) - 1]; return m ? ['FROM: ' + m.from.toUpperCase(), 'RE: ' + m.subj.toUpperCase(), '', ...wrap(m.body.toUpperCase(), 54)] : ['READ WHICH? 1-' + MAILS.length]; }
    case 'replyall': case 'reply': if (cmd === 'reply' && arg !== 'all') return ['REPLIES GO TO EVERYONE. TYPE REPLYALL.'];
      g.sfx('mail'); g.after(2.5, () => g.end('replyall')); return ['TO: ALL STAFF (40,112)', '"is it ok if i open the door"', 'SENDING...'];
    case 'roster':
      if (/end|now/.test(arg)) { g.after(2, () => g.end('roster')); return ['0417 SHIFT ENDS: 06:00 -> NOW', 'SAVED. EVERYONE\'S SHIFT HAS BEEN UPDATED.']; }
      return ['0417  STARTS 00:00  ENDS 06:00', 'RELIEF: 0418', '', 'TO EDIT: ROSTER END NOW'];
    case 'records':
      return ['0413  FIRST    REASON FOR LEAVING: DOOR', '0414  SECOND   REASON FOR LEAVING: DOOR', '0415  INES     REASON FOR LEAVING: CHAIR, THEN DOOR', '0416  FOURTH   REASON FOR LEAVING: (SEE DOOR)', '0417  YOU      REASON FOR LEAVING: ________', '', 'TO REMOVE A RECORD: DELETE <NUMBER>'];
    case 'delete':
      if (arg === '0417' || arg === 'me') { g.after(2, () => g.end('deleted')); return ['DELETE GUARD 0417? YOU ALREADY SAID YES.', 'DONE.']; }
      return [/^04\d\d$/.test(arg) ? 'THEY ARE ALREADY AS DELETED AS WE CAN MAKE THEM.' : 'DELETE WHO?'];
    case 'open': if (!/door/.test(arg)) return ['OPEN WHAT?']; t.mode = 'override'; return ['THIS ACTION NEEDS THE OVERRIDE WORD.'];
    case 'run': case 'dno': if (cmd === 'run' && !/dno/.test(arg)) return ['RUN WHAT? (DNO)']; t.mode = 'game'; g.sfx('chirp'); return ['D O   N O T   O P E N', '(C) 1983', 'YOU ARE A GUARD. THERE IS A DOOR.'];
    case 'xyzzy': g.after(2, () => g.end('nothinghappens')); return ['NOTHING HAPPENS.'];
    case 'plugh': return ['NOT THAT ONE.'];
    case 'dir': case 'ls': return ['DOOR.EXE   DNO.EXE   GUARDS.DAT   WHY.TXT'];
    case 'type': case 'cat': return arg.startsWith('why') ? ['THIS FILE IS EMPTY.'] : cmd === 'cat' ? ['MISO IS NOT ON THIS COMPUTER.'] : ['TYPE WHAT?'];
    case 'logout': case 'exit': t.in = false; return ['GOODBYE, GUARD.'];
    default: return ['"' + raw.trim().toUpperCase().slice(0, 30) + '" IS NOT A THING A GUARD WOULD TYPE.'];
  }
}
const wrap = (text, n) => text.split(' ').reduce((a, w) => { const l = a[a.length - 1]; if ((l + ' ' + w).trim().length > n) a.push(w); else a[a.length - 1] = (l + ' ' + w).trim(); return a; }, ['']);
H.cctv = {
  name: (s) => 'Monitor (channel ' + s.ch + ')', verb: 'Change channel',
  act(g) {
    const s = g.state; s.ch = (s.ch % 4) + 1; s.chFor = 0; g.sfx('channel');
    g.say('you', ['Channel one. This room, from the ceiling. That\'s the top of my head.', 'Channel two. The lift. Empty.', 'Channel three. A corridor. There isn\'t a corridor.', 'Channel four. This room. There\'s a guard in it, watching the door. That isn\'t where I\'m standing.'][s.ch - 1]);
  },
};

/* ================================================================ TELEPHONE */
const line = (g, who, text) => { g.state.phone.line = who; g.say(who, text); };
const hang = (g) => { const p = g.state.phone; p.line = null; p.digits = ''; p.hold = 0; g.sfx('hangup'); };
const chat = (g, who, steps, end) => { // a linear conversation; every step has one way forward and one way out
  const go = (i) => {
    if (i >= steps.length) return void g.after(0.8, end);
    g.state.phone.line = who;
    g.menu(who, steps[i].q, [...steps[i].a.map((t) => ({ t, f: () => go(i + 1) })), { t: 'Hang up', f: () => hang(g) }]);
  };
  go(0);
};
const DIAL = {
  0(g) { g.state.phone.hold = 0.01; line(g, 'operator', 'Operator. Please hold.'); g.sfx('holdmusic'); },
  999: police, 911: police, 112: police,
  123(g) { line(g, 'phone', 'At the third stroke it will be ' + g.clock() + ', where you are. It is later where it is.'); g.after(4, () => hang(g)); },
  101(g) {
    const s = g.state;
    const c = [
      { t: '"What\'s behind the door?"', f: () => { g.say('control', 'We find it helps not to ask that. Look at the walls.'); hang(g); } },
      { t: '"I\'ve opened it." (You haven\'t.)', f: () => { g.say('control', '...say that again?'); g.after(2.5, () => g.end('confession')); } },
    ];
    if (s.letters.length) c.unshift({ t: '"Someone is writing to me from the other side."', f: () => { g.say('control', 'Thank you for telling us. You\'ve done exactly the right thing.'); g.after(3, () => g.end('employee')); } });
    c.push({ t: 'Hang up', f: () => hang(g) });
    s.phone.line = 'control';
    g.menu('control', 'Control. You are not supposed to need anything.', c);
  },
  404(g) {
    g.state.phone.line = 'phone';
    g.menu('phone', 'The department you want cannot be found. To file a grievance anyway, state who it is against.', [
      { t: '"The door."', f: () => { g.say('phone', 'Your colleague will be informed.'); g.after(2.5, () => g.end('grievance')); } },
      { t: '"Control."', f: () => { g.say('phone', 'Control has been told, and is hurt.'); hang(g); } },
      { t: 'Hang up', f: () => hang(g) }]);
  },
  304(g) {
    g.say('sys', '(It should be engaged. It rings.)'); g.state.phone.line = 'you2';
    g.after(2.5, () => chat(g, 'you2', [
      { q: 'Hello, door room. ...Oh. Oh, it\'s this call.', a: ['"Who is this?"', '"You sound like me."'] },
      { q: 'Which one are you? Quick. What colour are the walls?', a: ['"Pink."'] }], () => g.end('foryou')), 'ring');
  },
  617(g) {
    g.say('sys', '(You can hear it ringing. Not in the handset. Behind the door.)'); g.sfx('doorphone'); g.state.phone.line = 'door';
    g.after(4, () => chat(g, 'door', [
      { q: '...Who gave you this number?', a: ['"It was on the wall."', '"Who is this?"'] },
      { q: 'Nobody has rung in a very long time. Is it raining where you are?', a: ['"I\'m underground."', '"I think so."'] },
      { q: 'I like the sound of it. Tell me about it. I\'m not going anywhere.', a: ['Tell it about rain'] }], () => g.end('longdistance')), 'ring');
  },
  5550188(g) {
    g.breakRule(9);
    chat(g, 'mum', [
      { q: 'Hello? Is that you? It\'s the middle of the night! Have you eaten?', a: ['"Yes, Mum."', '"There\'s a vending machine."'] },
      { q: 'What are they having you do down there?', a: ['"I guard a door."', '"I\'m not supposed to say."'] },
      { q: 'And what\'s behind it?', a: ['"Nobody knows."'] }], () => g.end('mother'));
  },
  5550142(g) {
    g.breakRule(9);
    const s = g.state;
    if (s.pizzaAt !== null || s.got.pizza) { line(g, 'phone', 'It\'s on its way, boss. You\'re a long way down.'); return void g.after(3, () => hang(g)); }
    s.phone.line = 'phone';
    g.menu('phone', 'Pizza. Is this the door people? You lot always want it left in the lift.', [
      { t: '"Extra large, please."', f: () => { s.pizzaAt = s.t + 20; g.say('phone', 'Twenty minutes. Don\'t open anything.'); hang(g); } },
      { t: 'Hang up', f: () => hang(g) }]);
  },
  5550199(g) {
    g.breakRule(9); g.state.phone.line = 'phone';
    g.menu('phone', 'News desk. You\'re through to the tip line. This had better not be about a door.', [
      { t: '"It\'s about a door."', f: () => { g.say('phone', '...Go on.'); g.after(2.5, () => g.end('press')); } },
      { t: 'Hang up', f: () => hang(g) }]);
  },
};
function police(g) {
  const p = g.state.phone; p.emergency++;
  if (p.emergency >= 2) { line(g, 'phone', 'Right. Stay where you are.'); return void g.after(2.5, () => g.end('emergency')); }
  line(g, 'phone', 'Emergency. Which serv... is this the door room? Is it open? Then don\'t ring us again.');
  g.after(4, () => hang(g), 'police');
}
H.phone = {
  name: (s) => (s.ring ? 'Telephone (ringing)' : 'Telephone, ext. 304'), focus: true, verb: (s) => (s.ring ? 'Answer' : 'Use'),
  act(g, key) {
    const s = g.state, p = s.phone;
    if (s.ring) { const r = s.ring; s.ring = null; g.cancel('ringstop'); g.sfx('pickupphone'); g.emit('ring', false); return CALLS[r](g); }
    if (key === undefined) return;
    if (key === 'H') { g.cancel('ring'); g.cancel('police'); return hang(g); }
    if (p.line) return;
    if (key === 'C') { p.digits = ''; g.sfx('click'); return; }
    if (key === 'D') {
      const n = p.digits; p.digits = '';
      if (!n) return;
      g.sfx('dial');
      if (DIAL[n]) return DIAL[n](g);
      if (n.startsWith('555')) g.breakRule(9);
      g.say('phone', n.length === 3 ? 'Extension ' + n + ' has been disconnected. So has the person.' : 'The number you have dialled is not in service.');
      return;
    }
    if (p.digits.length < 7) { p.digits += key; g.sfx('dtmf', key); }
  },
  use: { screwdriver: (g) => g.say('you', 'Nothing in there but wires and somebody\'s crumbs.') },
};
const CALLS = {
  control(g) {
    g.state.phone.line = 'control';
    g.menu('control', 'Control. One o\'clock check. What is the door doing?', [
      { t: '"Being shut."', f: () => { g.say('control', 'Good. Keep it doing that.'); hang(g); } },
      { t: '"Making noises."', f: () => { g.say('control', 'It isn\'t. Those are pipes. If it does it again at two, do not count them.'); hang(g); } },
      { t: '"It\'s open." (It isn\'t.)', f: () => { g.say('control', '...say that again?'); g.after(2.5, () => g.end('confession')); } }]);
  },
  pauline(g) {
    chat(g, 'caller', [
      { q: 'Pauline? Is that Pauline?', a: ['"Speaking."'] },
      { q: 'Oh, thank God. You sound awful. Are you still coming to the christening?', a: ['"Wouldn\'t miss it."'] },
      { q: 'And you\'ll bring your brother? The nice one?', a: ['"I\'ll bring both."'] }], () => g.end('pauline'));
  },
};
const ring = (g, who) => {
  const s = g.state;
  if (s.phone.line || s.menu) return;
  s.ring = who; g.emit('ring', true); g.sfx('phonering'); g.attention(10);
  g.after(25, () => { if (s.ring) { s.ring = null; g.emit('ring', false); g.say('sys', '(It stops ringing. The quiet is worse.)'); } }, 'ringstop');
};

/* ================================================================ RADIO */
H.radio = {
  name: (s) => (s.radio.on ? 'Radio, ' + s.radio.f.toFixed(1) : 'Radio-cassette'), focus: true, verb: 'Use',
  act(g, a) {
    const r = g.state.radio;
    if (a === 'power') { r.on = !r.on; r.tape = null; g.sfx('switch'); }
    if (typeof a === 'number') { r.f = Math.round(Math.max(88, Math.min(108, a)) * 10) / 10; r.staticFor = 0; }
    if (a === 'stop') { r.tape = null; r.tapeFor = 0; g.sfx('click'); }
    if (r.on && (a === 'power' || typeof a === 'number')) {
      const st = stationAt(r.f);
      if (st && r.last !== st.id) {
        const l = { weather: ['radio', 'Pink overnight. Tomorrow, pink. In the chamber: drizzle, clearing by four.'], numbers: ['radio', 'Six. Two. Zero. Nine. ... Six. Two. Zero. Nine.'], talk: ['radio', 'We have a caller who says he guards a door. Sir, have you tried opening it? ...He\'s gone quiet, folks.'], music: ['radio', '♪ slow, a bit flat, quite nice'], static: ['sys', '(Static. If you listen, it has a sort of rhythm to it.)'] }[st.id];
        g.say(l[0], l[1], 6);
      }
      r.last = st?.id;
    }
  },
  use: {
    tape(g) {
      const r = g.state.radio;
      g.menu('you', 'The cassette clicks into place.', [
        { t: 'Play side A', f: () => { g.sfx('tape'); r.on = false; r.tape = 'A'; r.tapeFor = 0; g.attention(12); } },
        { t: 'Play side B', f: () => { g.sfx('tape'); r.on = false; r.tape = 'B'; r.tapeFor = 0; g.attention(12); } },
        { t: 'Take it out' }]);
    },
  },
};
const SIDE_A = [[1, 'Is it going? It\'s going. Hello. I had this chair before you.'], [6, 'If you want the computer to do it for you, the override word is "marzipan". Don\'t ask.'], [12, 'I\'m going to try the door now. I\'ll tell you what\'s in there. Just leave the tape run...'], [18, '(It runs for forty minutes. Nobody comes back to stop it.)']];
const SIDE_B = [[1, '(A lift. Footsteps. A drawer being pulled.)'], [6, '(A tape going into a machine. A click. A breath.)'], [10, '(The same breath you just took.)']];

/* ================================================================ LIFT, SOUTH WALL */
H.lift = {
  name: (s) => (s.shiftOver ? 'Lift (your relief is waiting)' : s.power.lift ? 'Lift' : 'Lift (no power)'), low: true, verb: (s) => (s.shiftOver ? 'Go home' : 'Leave'),
  act(g) {
    const s = g.state;
    if (s.small) return g.say('you', 'The button is a very long way up.');
    if (!s.power.lift) { g.sfx('dead'); return g.say('you', 'Dead. Just two steel doors with a draught between them.'); }
    if (!g.has('keycard')) return g.say('you', 'It wants my keycard.');
    const go = () => {
      g.sfx('ding');
      if (g.has('cat')) return g.end('stolecat');
      if (g.has('mug_fish')) return g.end('stolefish');
      if (s.alarm) return g.end('evacuation');
      if (s.cd !== null) return g.end('notmyproblem');
      if (s.shiftOver) {
        if (s.trust >= 3 && s.letters.length >= 3) return g.end('penpals');
        if (!s.clockedIn) return g.end('unpaid');
        const clean = !s.touchedDoor && !s.strikes && !s.presses && !Object.keys(s.rules).length && !s.hb.length;
        return g.end(clean ? 'exemplary' : 'endofshift');
      }
      return g.end(s.t < 15 ? 'notforme' : 'abandoned');
    };
    if (s.shiftOver) return go();
    g.menu('you', s.alarm ? 'The sign says to leave by the lift, which is not what signs usually say.' : 'You could just go. The shift isn\'t over.', [
      { t: 'Take the lift', f: go }, { t: 'Stay' }]);
  },
  use: {
    redcard: (g) => { if (!g.state.power.lift) return H.lift.act(g); g.sfx('ding'); g.end('promotion'); },
    axe(g) {
      if (g.state.power.lift) return g.say('you', 'It\'s working. You don\'t axe a working lift.');
      g.sfx('axedoor'); g.fx('shake', 0.5); g.after(0.8, () => g.end('betweenfloors'));
    },
  },
};
pick('p_pizza', 'pizza', 'Pizza (in the lift)', (s) => s.pizzaAt !== null && s.t >= s.pizzaAt, { low: true });
H.punch = {
  name: 'Punch clock', verb: 'Punch in',
  act(g) { if (g.state.clockedIn) return g.say('you', 'Already in. It only goes one way.'); g.state.clockedIn = true; g.sfx('punch'); g.say('you', 'Punched in. Officially, I exist.'); },
};
H.lightswitch = {
  name: 'Light switch', verb: 'Flick',
  act(g) {
    const s = g.state; s.lightSwitch = !s.lightSwitch; g.sfx('switch');
    s.flicks = s.flicks.filter((x) => s.real - x < 30); s.flicks.push(s.real);
    if (s.radio.on && stationAt(s.radio.f)?.id === 'music') { if (s.flicks.length === 4) g.say('sys', '(The door is tapping along.)'); if (s.flicks.length >= 8) return g.end('disco'); }
    if (!g.lightsOn() && once(g, 'dark')) g.say('you', 'Someone\'s stuck glow stars on the ceiling. They\'ve joined some of them up.');
  },
};
H.coat = {
  name: 'Somebody\'s coat', verb: (s) => (s.coat ? 'Move aside' : 'Check pockets'),
  act(g) {
    const s = g.state;
    if (!s.coat) { s.coat = true; g.give('coin'); g.read('coatnote'); return; }
    s.tags.coataside = !s.tags.coataside; g.sfx('cloth');
  },
};
H.locker = {
  name: (s) => (s.hiding ? 'Locker door' : s.locker.open ? 'Locker' : 'Locker (combination dial)'), low: true, focus: 'dial', verb: (s) => (s.hiding ? 'Climb out' : s.locker.open ? 'Hide inside' : 'Use'),
  act(g, i) {
    const s = g.state, L = s.locker;
    if (s.hiding) { s.hiding = false; s.hideFor = 0; g.sfx('locker'); g.emit('hide', false); return; }
    if (!L.open) {
      if (i === undefined) return;
      L.dial[i] = (L.dial[i] + 1) % 10; g.sfx('dialtick');
      if (L.dial.every((d, k) => d === LOCKER[k])) { L.open = true; g.sfx('locker'); g.emit('unfocus'); g.say('you', 'It opens. Room for a coat, or for a person who\'s had enough.'); }
      return;
    }
    s.hiding = true; s.hideFor = 0; s.slow = 0; g.sfx('locker'); g.emit('hide', true);
    if (s.real - s.bellAt < 15) { g.cancel('bell'); return void g.after(2.5, () => g.openDoor('dingdong')); }
    g.say('you', 'It\'s snug. You can see the room through the slats. The room can\'t see you.');
  },
};
H.p_torch = {
  name: 'Torch', verb: 'Take', when: (s) => s.locker.open && !s.got.torch_dead,
  act(g) { g.say('you', 'Purple lens. No battery.'); g.give('torch_dead'); },
};
H.mirror = {
  name: 'Mirror', verb: 'Look',
  act(g) {
    const s = g.state; s.mirror++; g.sfx('tick');
    if (s.mirror >= 5) return g.end('afteryou');
    g.say('you', nth(s.mirror, ['I look tired.', 'I look more tired than I feel.', 'I didn\'t blink then. One of us did.', 'It\'s looking at the door. I\'m not looking at the door.']));
  },
};
H.fusebox = {
  name: 'Fuse box', focus: true, verb: (s) => (s.fuseOpen ? 'Use' : 'Open'),
  act(g, k) {
    const s = g.state;
    if (!s.fuseOpen) { s.fuseOpen = true; g.sfx('locker'); }
    if (k === undefined || !(k in s.power)) return;
    s.power[k] = !s.power[k]; g.sfx('breaker'); const on = s.power[k];
    if (k === 'mystery') return void g.after(0.4, () => g.end('unlabelled'));
    if (k === 'console' && !on && s.cd !== null) { s.cd = null; return g.end('paused'); }
    if (k === 'maglock' && !on) g.say('sys', '(A hum you had stopped noticing stops.)');
    if (k === 'vent' && !on) g.say('sys', '(The fan winds down. The air settles.)');
    if (k === 'lift' && !on) g.say('sys', '(The lift gives up between floors.)');
  },
  use: {
    mug_tea: (g) => { g.swap('mug_tea', 'mug'); g.sfx('spark'); g.after(0.4, () => g.end('conductivity')); },
    mug_water: (g) => { g.swap('mug_water', 'mug'); g.sfx('spark'); g.after(0.4, () => g.end('conductivity')); },
    axe: (g) => g.say('you', 'I\'d like to keep my eyebrows.'),
  },
};
H.clock = {
  name: (s) => (s.clockBattery ? 'Wall clock' : 'Stopped clock'), verb: 'Reach for',
  act(g) {
    const s = g.state;
    const wind = { t: 'Wind it forward an hour', f: () => {
      if (!s.clockBattery) return g.say('you', 'It doesn\'t move. It\'s stopped caring.');
      g.sfx('wind'); s.t = Math.min(360, Math.floor(s.t) + 60);
      if (s.t >= 360) { s.shiftOver = true; return g.end('fasthands'); }
      g.say('you', 'It\'s ' + g.clock() + ' now. Nobody objects.');
    } };
    g.menu('you', 'An ordinary wall clock. It says ' + g.clock() + '. So does everything else, after a moment.', [
      wind,
      s.clockBattery
        ? { t: 'Take the battery', f: () => { s.clockBattery = false; g.sfx('clockstop'); g.give('battery'); g.say('sys', '(The clock stops. So does the rest of it.)'); } }
        : { t: 'Put a battery back', f: () => { if (g.take('battery')) { s.clockBattery = true; g.sfx('click'); } else g.say('you', 'I haven\'t got one.'); } },
      { t: 'Leave it' }]);
  },
};

/* ================================================================ WALL SAFETY THINGS */
H.fireaxe = {
  name: 'Fire axe', verb: (s) => (s.axeGlass ? 'Break glass' : 'Take'), when: (s) => !s.got.axe,
  act(g) { const s = g.state; if (s.axeGlass) { s.axeGlass = false; g.sfx('glassbreak'); g.strike('That glass was for fires.', 'glass'); return; } g.give('axe'); },
};
H.alarm = {
  name: 'Fire alarm', verb: 'Pull',
  act(g) { const s = g.state; if (s.alarm) return g.say('you', 'It doesn\'t un-pull.'); s.alarm = true; g.sfx('alarm'); g.fx('alarm', true); g.after(2, () => g.say('control', 'There is no fire. We would know. Kindly evacuate anyway.')); },
};
pick('p_ext', 'extinguisher', 'Extinguisher', () => true, { low: true });
H.camera = {
  name: (s) => (s.cameraBlind ? 'Camera (foamed)' : 'Security camera'), verb: 'Wave',
  act: (g) => g.say('control', g.state.cameraBlind ? 'We can\'t see you. Are you waving?' : nth(g.state.once.wave = (g.state.once.wave || 0) + 1, ['Stop waving.', 'We saw it the first time.', 'All right. Hello.'])),
  use: { extinguisher(g) { const s = g.state; if (s.cameraBlind) return; s.cameraBlind = true; s.blindAt = s.t; g.sfx('foam'); g.fx('foam', 'camera'); g.say('control', 'Hello? It has gone white. Is it snowing in there?'); } },
};
H.smoke = {
  name: 'Smoke detector', verb: 'Take battery', when: (s) => !s.smokeTaken,
  act(g) { const s = g.state; if (!s.cameraBlind) g.strike('The smoke detector is a friend.', 'smoke'); s.smokeTaken = true; g.sfx('chirp'); g.give('battery'); },
};
H.noticeboard = { name: 'Noticeboard', focus: true, verb: 'Read', act() {} };
H.memo = {
  name: 'Memo', verb: (s) => (s.memoUp ? 'Drop' : 'Lift'),
  act(g) { g.state.memoUp = !g.state.memoUp; g.sfx('paper'); if (g.state.memoUp && once(g, 'memo')) g.say('you', 'Someone\'s been doing sums under here. 7734. And "turn it upside down".'); },
};

/* ================================================================ WEST WALL */
H.thermostat = {
  name: (s) => 'Thermostat, ' + s.thermo + '°', focus: true, verb: 'Use',
  act(g, d) {
    if (d === undefined) return;
    const s = g.state; g.breakRule(8);
    s.thermo = Math.max(4, Math.min(40, s.thermo + d)); g.sfx('tick');
    if (s.thermo >= 38 && once(g, 'hot')) g.say('you', 'The walls have started to sweat.');
    if (s.thermo <= 5 && once(g, 'cold')) g.say('you', 'The door is ticking. Metal does that when it shrinks.');
  },
};
H.painting = {
  name: 'Portrait of the Founder', verb: (s) => (s.painting ? 'Close' : 'Straighten'),
  act(g) { const s = g.state; s.painting = !s.painting; g.sfx('hinge'); if (s.painting && once(g, 'paint')) g.say('you', 'It\'s on a hinge. Of course it is. There\'s a safe.'); },
};
H.safe = {
  name: 'Safe', focus: true, verb: (s) => (s.safe.open ? 'Look in' : 'Use'), when: (s) => s.painting,
  act(g, n) {
    const f = g.state.safe;
    if (n === undefined || f.open) return;
    if (n === 'C') { f.nums = []; return; }
    f.nums.push(n); g.sfx('dialset');
    if (f.nums.length < 3) return;
    if (f.nums.every((v, i) => v === SAFE[i])) { f.open = true; g.sfx('unlock'); g.sfx('locker'); g.say('you', 'Open. A red card and half a sign. They kept half a sign in a safe.'); }
    else { f.nums = []; g.sfx('locked'); g.say('you', 'No. Three numbers. He looks like a man who would use the time.'); }
  },
};
pick('p_redcard', 'redcard', 'Red keycard', (s) => s.safe.open && s.painting);
pick('p_signhalf', 'signhalf', 'Half a sign', (s) => s.safe.open && s.painting);
H.vent = {
  name: 'Air vent', low: true, verb: (s) => (s.vent ? (s.small ? 'Crawl in' : 'Look in') : 'Look'),
  act(g) {
    const s = g.state;
    if (!s.vent) return g.say('you', 'Four screws. There\'s something scratched on the inside.');
    if (s.small) return g.end('ductwork');
    g.say('you', 'Too narrow for me. Scratched in the metal: "0451. it\'s always 0451".');
  },
  use: { screwdriver(g) { const s = g.state; if (s.vent) return H.vent.act(g); s.vent = true; g.sfx('screw'); g.say('you', 'The grille comes off. Scratched in the metal: "0451. it\'s always 0451".'); } },
};
H.window = {
  name: 'Window', verb: 'Look out',
  act: (g) => g.say('you', nth(g.state.once.win = (g.state.once.win || 0) + 1, ['A meadow. It\'s a photograph with a bulb behind it.', 'The clouds haven\'t moved. That one looks like a door.'])),
  use: { axe(g) { g.sfx('glassbreak'); g.strike('That was scenery.', 'axeuse'); if (!g.state.over) g.after(0.8, () => g.end('naturallight')); } },
};
H.plant = {
  name: (s) => (s.plant.drinks.length >= 3 ? 'Enormous plant' : 'Plant'), low: true, verb: (s) => (s.plant.drinks.length >= 3 ? 'Climb' : s.plant.dug ? 'Look' : 'Dig in the soil'),
  act(g) {
    const s = g.state, p = s.plant;
    if (p.drinks.length >= 3) return g.end('beanstalk');
    if (!p.dug) { p.dug = true; g.sfx('soil'); g.give('brasskey'); return g.say('you', 'A key. And another tiny button, planted, as though it might grow.'); }
    g.say('you', ['Bone dry. It leans towards the kettle.', 'It\'s perked up. It\'d take another in a while.', 'It has put out two leaves since I last looked. It\'d take another in a while.'][p.drinks.length]);
  },
  use: {
    mug_water: water, mug_tea: water,
    cola: (g) => g.say('you', 'I\'m not that cruel.'),
    mug_fish: (g) => g.say('you', 'He says no.'),
  },
};
function water(g, item) {
  const s = g.state, p = s.plant, last = p.drinks[p.drinks.length - 1];
  if (p.drinks.length >= 3) return H.plant.act(g);
  if (last !== undefined && s.t - last < 20) return g.say('you', 'The soil\'s still wet. Give it twenty minutes.');
  g.swap(item, 'mug'); p.drinks.push(s.t); g.sfx('pour'); g.fx('grow');
  g.say('sys', nth(p.drinks.length, ['(It drinks it all at once. You hear it.)', '(It creaks. It is definitely nearer the ceiling.)', '(A tile falls down. It has gone through the ceiling. It holds out a leaf.)']));
}
H.tank = {
  name: (s) => (s.fish.out ? 'Empty tank' : 'Gerald'), verb: (s) => (s.fish.out ? 'Look' : 'Visit'),
  act(g) {
    const s = g.state, f = s.fish;
    if (f.out) return g.say('you', 'A small castle. A name plate: GERALD, REGIONAL MANAGER.');
    const calm = s.real - f.fedReal < 25;
    g.menu('you', 'A goldfish. The plate on the tank reads GERALD, REGIONAL MANAGER. BORN 14 MARCH. DO NOT TAP. He is sitting on something iron.', [
      { t: 'Tap the glass', f: () => { f.taps++; g.breakRule(5); g.sfx('tapglass'); g.say('fish', nth(f.taps, ['...', '......', 'I will remember this.'])); } },
      { t: 'Reach in', f: () => {
        if (s.got.ironkey) return g.say('you', 'Just gravel and authority.');
        if (!calm) { g.sfx('splash'); return g.say('you', 'He bit me. I\'ve been bitten by the Regional Manager. Perhaps if he were busy eating.'); }
        g.sfx('splash'); g.give('ironkey'); g.say('you', 'Got it. He\'s pretending he didn\'t see.');
      } },
      { t: 'Salute', f: () => { g.sfx('tick'); g.say('fish', '(He seems pleased.)'); } },
      { t: 'Leave him to it' }]);
  },
  use: {
    fishfood(g) {
      const s = g.state, f = s.fish, h = Math.floor(s.t / 60);
      if (f.out) return;
      f.fedReal = s.real; g.sfx('sprinkle'); g.fx('feed');
      if (!f.fed.includes(h)) f.fed.push(h);
      if (f.fed.length >= 3) return void g.after(1.5, () => g.end('review'));
      g.say('you', f.fed.length === 1 ? 'He\'s eating. He\'s not looking at the thing he was sitting on.' : 'He remembers me. He expects this to be a regular thing.');
    },
    mug(g) {
      const s = g.state;
      if (s.fish.out) return g.say('you', 'I\'ve had enough out of there.');
      if (s.real - s.fish.fedReal >= 25) return g.say('you', 'He\'s too quick. He\'d have to be thinking about lunch.');
      s.fish.out = true; g.swap('mug', 'mug_fish'); g.sfx('splash'); g.say('you', 'He swam into the mug as if a car had come for him.');
    },
    mug_fish(g) { g.state.fish.out = false; g.swap('mug_fish', 'mug'); g.sfx('splash'); },
    axe: (g) => g.say('you', 'No. I\'m not doing that.'),
    mug_tea: (g) => g.say('you', 'He takes it without milk, but not like that.'),
  },
};

/* ---------- vending machine */
H.vending = {
  name: (s) => 'Vending machine' + (s.vend.credit ? ' (1 credit)' : ''), focus: true, verb: 'Use',
  act(g, k) {
    const s = g.state, v = s.vend;
    if (k === undefined) return;
    if (/[A-F]/.test(k)) { v.sel = k; g.sfx('beep', 3); return; }
    if (!v.sel) { g.sfx('beep', 1); v.sel = ''; return; }
    v.sel = v.sel[0] + k; g.sfx('beep', 6);
    const c = v.sel; g.after(0.6, () => { if (v.sel === c) v.sel = ''; }, 'vsel');
    if (c === 'F6') { g.sfx('vendslide'); g.fx('vendslide'); return void g.after(1.2, () => g.end('outofstock')); }
    const it = VEND[c];
    if (!it) return g.say('sys', '(' + c + ' is not a thing it sells.)');
    if (s.got[it.item]) return g.say('sys', '(SOLD OUT. There was only one.)');
    if (v.slot) return g.say('you', 'There\'s something in the tray already.');
    if (!v.credit) return g.say('you', it.name + '. One coin.');
    v.credit--; v.slot = it.item; g.sfx('vend');
  },
  use: {
    coin(g) { g.take('coin'); g.state.vend.credit++; g.sfx('coin'); },
    axe(g) { g.sfx('glassbreak'); g.strike('You could have used a coin.', 'axeuse'); if (!g.state.over) g.after(0.6, () => g.end('looting')); },
  },
};
H.vendtray = {
  name: (s) => (s.vend.slot ? ITEMS[s.vend.slot].name : 'Coin return'), low: true, verb: (s) => (s.vend.slot ? 'Take' : 'Check'),
  act(g) {
    const s = g.state, v = s.vend;
    if (v.slot) { const i = v.slot; v.slot = null; return g.give(i); }
    if (v.tray) { v.tray = false; g.give('coin'); return g.say('you', 'Somebody\'s change.'); }
    g.say('you', 'Empty.');
  },
};
H.vendkick = {
  name: 'Vending machine (dented bit)', verb: 'Kick',
  act(g) {
    const s = g.state, v = s.vend; v.kicks++; g.sfx('kick'); g.fx('vendrock', v.kicks);
    if (v.kicks >= 5) return g.end('likely');
    if (v.kicks === 2 && once(g, 'kickcoin')) { g.after(0.5, () => g.give('coin')); return g.say('you', 'It paid out.'); }
    g.say('you', nth(v.kicks, ['It rocked.', '', 'It rocked a lot.', 'It hung there for a second. I felt it decide.']));
  },
};
H.rug = {
  name: 'Rug', low: true, verb: (s) => (s.rug ? 'Put back' : 'Move'),
  act(g) { const s = g.state; if (s.small) return g.say('you', 'It goes on for miles.'); s.rug = !s.rug; g.sfx('cloth'); if (s.rug) { g.breakRule(6); if (once(g, 'rug')) g.say('you', 'There\'s a hatch. There\'s a label on it: PLEASE OPEN.'); } },
};
H.hatch = { name: 'Hatch: PLEASE OPEN', low: true, verb: 'Open', when: (s) => s.rug, act: (g) => { g.sfx('hatch'); g.end('pleaseopen'); } };
H.mousehole = {
  name: 'Hole in the skirting', low: true, verb: (s) => (s.small ? 'Go in' : 'Peer in'),
  act(g) { if (g.state.small) return g.end('scalemodel'); g.say('you', 'There\'s a light on in there. And, I think, pink walls.'); },
};
H.cat = {
  name: 'Miso', low: true, verb: 'Pick up', when: (s) => s.cat === 'room',
  act(g) { const s = g.state; if (s.small) return g.say('you', 'She is the size of a bus and she has seen me.'); s.cat = 'held'; g.sfx('purr'); g.give('cat'); g.say('you', 'She lets me. She smells of a different room.'); },
};

/* ================================================================ WHAT'S IN YOUR HAND */
const squeak = (g) => { const s = g.state; s.squeaks++; g.sfx('squeak'); if (s.squeaks >= 12) return void g.after(1.2, () => g.end('duet')); if (s.squeaks === 6) g.say('sys', '(You\'d swear something breathed in, ready to join in.)'); };
const eat = (g, item) => {
  const s = g.state; g.take(item); s.eaten.push(item); g.sfx('eat');
  if (s.eaten.length >= 3) return void g.after(1.5, () => g.end('lunchbreak'));
  g.say('you', { crisps: 'Beige.', chocolate: 'It\'s gone white at the edges, like an old photograph of chocolate.', sandwich: 'Egg. I think. I hope.', pizza: 'I ate the whole thing. Something behind the door sighed.' }[item]);
};
H.self = {
  name: 'You', verb: 'Use', global: true,
  act(g, item) {
    const s = g.state;
    if (food.includes(item)) return eat(g, item);
    switch (item) {
      case 'mug_tea': g.swap('mug_tea', 'mug'); s.teas++; g.sfx('sip');
        if (s.teas >= 5) return void g.after(1, () => g.openDoor('fifthcup'));
        return g.say('you', nth(s.teas, ['That\'s better.', 'Second cup. Warm hands.', 'Third. I can hear the lights.', 'Fourth. I can hear the paint.']));
      case 'mug_water': g.swap('mug_water', 'mug'); g.sfx('sip'); return g.say('you', 'Wet.');
      case 'mug_fish': return g.say('fish', 'We are not doing that.');
      case 'cola': g.take('cola'); g.sfx('sip'); return g.say('you', 'Flat. I still feel as if I got away with something.');
      case 'smallcan': g.take('smallcan'); s.small = true; g.sfx('shrink'); g.fx('shrink'); return g.say('you', 'It wasn\'t the size of the drink.');
      case 'coin': s.flips++; g.sfx('coinflip');
        if (s.flips >= 3) return void g.after(1.5, () => g.end('onitsedge'));
        return void g.after(1, () => g.say('you', s.flips === 1 ? 'Heads, I open it. Tails, I don\'t. ...Tails.' : 'Best of three. ...Heads. One more, then.'));
      case 'duck': return squeak(g);
      case 'resign': if (!g.has('pen')) return g.say('you', 'I\'d need a pen.'); g.swap('resign', 'resign_signed'); g.sfx('write'); return g.say('you', 'Signed. "Return by hand to the relevant door."');
      case 'resign_signed': return g.read('resign');
      case 'signhalf': return g.read('signhalf');
      case 'handbookc': return g.read('handbook');
      case 'cat': g.sfx('purr'); return g.say('sys', '(Miso allows it.)');
      case 'axe': g.sfx('swing'); return g.say('you', 'It has a good weight to it. That\'s the trouble.');
      case 'extinguisher': g.sfx('foam'); return g.fx('foam', 'air');
      default: return g.say('you', ITEMS[item].desc);
    }
  },
};

/* ================================================================ THINGS OUTSIDE THE ROOM */
H.quit = { name: 'Quit', global: true, act: (g) => g.end('donotquit') };
H.konami = { name: 'Code', global: true, act: (g) => g.end('cheater') };

/* ================================================================ LETTERS */
function readLetter(g) {
  const s = g.state, id = s.letter, L = LETTERS[id];
  s.letter = null; if (!s.letters.includes(id)) s.letters.push(id); g.sfx('paper');
  const next = (nid, wait) => { s.nextLetter = { id: nid, at: s.t + wait }; };
  const reply = (t, trust, f) => ({ t, f: () => {
    if (!g.has('pen')) { s.letter = id; return g.say('you', 'I\'d write back if I had a pen. There\'s one on the desk.'); }
    s.trust += trust; g.sfx('write'); g.after(1, () => g.sfx('flap')); f?.();
  } });
  const keep = { t: 'Keep it and say nothing' };
  const m = {
    n1: [reply('"Yes. Who are you?"', 1, () => next('n2', 12)), reply('"I\'m not supposed to write to you."', 0, () => next('n2', 25)), keep],
    n2: [reply('"The same. I guard the door."', 1, () => next('n3', 12)), reply('"I ask the questions."', 0, () => next('n3', 25)), keep],
    n3: [reply('"Not before breakfast."', 1, () => next('n4', 12)), reply('"They told me the same about you."', 1, () => next('n4', 12)), reply('"Yes."', -2, () => g.after(3, () => g.say('sys', '(A chair is pushed against the other side of the door.)'))), keep],
    n4: [{ ...reply('Write down 7258', 1, () => { s.synced = true; next('n5', 6); }), t: s.knowsCode ? 'Write down 7258' : '(You don\'t know the number yet)' }, reply('"I can\'t tell you that."', 0), keep],
    n5: [{ t: 'Fold it up and keep it', f: () => {} }],
  }[id];
  if (id === 'n4' && !s.knowsCode) m[0] = { t: 'Leave it there till you know the number', f: () => { s.letter = 'n4'; g.say('you', 'If I had a number, it would be on the keypad. Fingers leave marks.'); } };
  if (id === 'n1' && s.trust < 0) m.splice(0, 1);
  s.menu = { who: 'other', text: L.text, choices: m, letter: true, art: L.art };
  g.emit('menu', s.menu);
}

/* ================================================================ TIME */
export function onStart(g) {
  g.after(1.5, () => g.say('control', 'Welcome to your first shift. That is the door. Do not open it. That is the whole job.', 6), 'intro');
  g.after(9, () => g.say('control', 'There is a handbook on the desk. Everything else in the room is also nothing to worry about.', 6), 'intro');
}

export function onTick(g, dt, dm, waiting) {
  const s = g.state, at = (m) => s.t >= m && once(g, 'at' + m);
  if (g.lightsOn()) { s.darkFor = 0; } else if (!(g.has('torch') && s.held === 'torch')) s.darkFor += dt;

  /* letters */
  if (s.nextLetter && s.t >= s.nextLetter.at && !s.letter) {
    const { id } = s.nextLetter;
    if (id === 'n4' && s.trust < 3) { s.nextLetter = null; g.say('sys', '(You hear pacing. No more notes. Perhaps they\'d like you more if you brought something.)'); s.nextLetter = { id: 'n4', at: s.t + 30 }; }
    else { s.letter = id; s.nextLetter = null; g.sfx('letter'); g.fx('letter'); g.attention(); if (id === 'n1') g.say('sys', '(Something has come through the letterbox. From the inside.)'); }
  }

  /* the night's events */
  if (at(60)) ring(g, 'control');
  if (at(120)) { g.say('sys', '(The door is knocking.)'); g.after(1.5, () => doorKnocks(g)); g.attention(14); }
  if (at(180)) ring(g, 'pauline');
  if (at(225)) { g.say('control', 'Inspection at four. Stand up straight. Try to look as though you don\'t wonder.'); g.attention(); }
  if (at(240)) inspector(g);
  if (at(300)) { s.knockedFive = true; g.sfx('knock'); g.after(0.6, () => g.sfx('knock')); g.fx('doorknocks', [2]); g.attention(12); g.say(s.synced ? 'other' : 'sys', s.synced ? 'Ready when you are.' : '(Two soft knocks. They sound like a question.)'); }
  if (at(360)) { s.shiftOver = true; s.sitting = false; g.sfx('ding'); g.fx('relief'); g.attention(20); g.say('control', 'Six o\'clock. Your relief is in the lift. Go home.'); }
  if (s.t >= 420) return g.end('overtime');

  /* red button */
  if (s.cd !== null) {
    const before = Math.ceil(s.cd); s.cd -= dt;
    if (Math.ceil(s.cd) !== before) g.sfx('tock', s.cd);
    if (s.cd <= 0) { s.cd = null; return g.end('softboiled'); }
  }
  if (s.holding === 'redbutton' && s.cover) { s.holdFor += dt; if (s.holdFor > 3) once(g, 'holdsay') && g.say('you', 'If I let go, I think something happens.'); if (s.holdFor >= 8) return g.end('deadman'); }
  if (s.panicAt !== null && s.t - s.panicAt >= 45) return g.end('response');

  /* electricity and air */
  if (!g.lightsOn() && !s.power.maglock) { s.failsafe += dt; if (s.failsafe > 3) return g.openDoor('failsafe'); } else s.failsafe = 0;
  if (s.sitting && !g.lightsOn() && s.darkFor > 4) return g.end('asleep');
  if (s.darkFor > 60 && !s.sitting && !s.hiding) return g.end('eyesadjusted');
  if (!s.power.vent) { s.stuffy += dm; if (s.stuffy > 25 && once(g, 'stuffy')) g.say('you', 'It\'s close in here.'); if (s.stuffy >= 60) return g.end('stuffy'); } else s.stuffy = 0;
  s.hotFor = s.thermo >= 38 ? s.hotFor + dm : 0; s.coldFor = s.thermo <= 5 ? s.coldFor + dm : 0;
  if (s.hotFor >= 30) return g.end('freshcoat');
  if (s.coldFor >= 30) return g.openDoor('coldstorage');
  if (s.alarm) { s.water = Math.min(1, s.water + dt / 60); if (s.water >= 1) return g.end('highwater'); }
  if (s.kettle.boil > 0) { s.kettle.boil -= dt; if (s.kettle.boil <= 0) { s.kettle.boil = 0; s.kettle.hot = true; g.sfx('kettleclick'); } }

  /* radio, telephone, monitor */
  const st = s.radio.on ? stationAt(s.radio.f) : null;
  if (st?.id === 'static') { s.radio.staticFor += dt; if (s.radio.staticFor > 15 && once(g, 'st1')) g.say('door', '...sss... your day...?'); if (s.radio.staticFor >= 35) return g.end('goodlistener'); } else s.radio.staticFor = 0;
  if (s.radio.tape) {
    const b = s.radio.tapeFor; s.radio.tapeFor += dt;
    for (const [t, l] of s.radio.tape === 'A' ? SIDE_A : SIDE_B) if (b < t && s.radio.tapeFor >= t) g.say('tape', l, 5.5);
    if (s.radio.tape === 'B' && s.radio.tapeFor > 14) return g.end('sideb');
    if (s.radio.tape === 'A' && s.radio.tapeFor > 24) { s.radio.tape = null; g.sfx('click'); }
  }
  if (s.phone.hold > 0) {
    const b = s.phone.hold; s.phone.hold += dt;
    if (b < 10 && s.phone.hold >= 10) g.say('operator', 'You are second in the queue.');
    if (b < 20 && s.phone.hold >= 20) g.say('operator', 'You are second in the queue. Your call is important to us.');
    if (s.phone.hold >= 30) return g.end('hold');
  }
  if (s.ch === 4) { s.chFor += dt; if (s.chFor > 10 && once(g, 'ch4')) g.say('you', 'The guard on channel four is closer than before.'); if (s.chFor >= 25) return g.end('channelfour'); }

  /* hiding, looking, standing */
  if (s.hiding) { s.hideFor += dm; if (s.hideFor > 60 && once(g, 'hs1')) g.say('control', '...ninety-nine, a hundred.'); if (s.hideFor >= 180) return g.end('hideseek'); }
  if (s.peeping) { s.peeping += dt; if (s.peeping > 7 && once(g, 'peepsay')) g.say('you', 'It hasn\'t blinked. I haven\'t blinked.'); if (s.peeping >= 14) return g.end('staring'); }
  if (!s.menu && !s.reading && !s.sitting && !s.hiding && !s.peeping) {
    s.idle += dt;
    s.gaze = s.gazeAt === 'door' && s.idle > 1 ? s.gaze + dt : 0;
    if (s.gaze >= 40) return g.end('watchedpot');
    if (s.idle >= 120) return g.end('statue');
  } else { s.idle = 0; s.gaze = 0; }

  if (!s.clockBattery && s.sitting) { s.frozen += dt; if (s.frozen > 12 && once(g, 'frozen')) g.say('you', 'It\'s ' + g.clock() + '. It was ' + g.clock() + ' a while ago.'); if (s.frozen >= 30) return g.end('longestshift'); }

  /* visitors */
  if (s.cat === 'coming' && s.t >= s.catAt) { s.cat = 'room'; g.sfx('meow'); g.fx('cat'); g.say('sys', '(The cat flap swings. A cat comes in as though it lives here, which it might.)'); g.attention(); }
  if (s.pizzaAt !== null && s.t >= s.pizzaAt && once(g, 'pizza')) { g.sfx('ding'); g.fx('pizza'); g.say('sys', '(The lift arrives with nobody in it. There\'s a pizza on the floor.)'); g.attention(); }
  if (s.blindAt !== null && s.t - s.blindAt >= 40) return g.end('camerashy');
}

function inspector(g) {
  const s = g.state;
  g.sfx('ding'); s.visitor = 'inspector'; g.fx('visitor', true); g.attention(30);
  if (s.small) return void g.after(3, () => g.end('underfoot'));
  if (s.hiding) { g.say('inspector', 'Nobody here. Very tidy. I\'ll put "exemplary".'); return void g.after(6, () => leave(g)); }
  s.sitting = false; s.peeping = 0;
  g.after(2.5, function ask() {
    if (s.menu || s.reading) return void g.after(1.5, ask);
    g.menu('inspector', 'Inspection. Anything to report, guard?', [
      { t: '"No, sir."', f: () => {
        const mess = s.rug ? 'Then why is the rug over there?' : s.painting ? 'Then why is the Founder facing the wall?' : s.got.axe ? 'Then why are you holding an axe?' : null;
        if (mess) { g.say('inspector', mess); g.after(2, () => g.strike('You were untidy during an inspection.', 'untidy')); } else g.say('inspector', 'Good. That is the correct number of things.');
        g.after(5, () => leave(g));
      } },
      { t: '"It knocks."', f: () => { g.say('inspector', 'Pipes. It has always been pipes. We had them removed in 1974.'); g.after(5, () => leave(g)); } },
      { t: '"See for yourself."', f: () => { g.say('inspector', '...I suppose nobody would know.'); g.after(3, () => g.openDoor('delegation')); } }]);
  });
}
const leave = (g) => { g.state.visitor = null; g.sfx('ding'); g.fx('visitor', false); };
