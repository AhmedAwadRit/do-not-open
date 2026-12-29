// SPOILERS. One solution per ending. Used by the tests, by ?play=<id> in the browser, and to write docs/WALKTHROUGH.md.
// Each step is a plain string: "verb argument".
const W = {};
export const WALKTHROUGHS = W;

const take = {
  coin: 'do chair; pick cushion',
  tray: 'do vendtray',
  coat: 'do coat; close',
  mug: 'do p_mug',
  brass: 'do plant',
  axe: 'do fireaxe; do fireaxe',
  food: 'do drawer1; do p_fishfood',
  screwdriver: 'do chair; pick cushion; do vending with coin; vend C3; do vendtray',
  small: 'do chair; pick cushion; do vending with coin; vend D4; do vendtray; self smallcan',
  tea: 'do p_mug; do kettle with none; wait 7; do kettle with mug',
};
take.iron = take.food + '; do tank with fishfood; do tank with none; pick Reach';
take.tape = take.brass + '; do drawer2 with brasskey; do p_tape';
take.torch = 'do locker 0; do locker 0; do locker 0; do locker 2; do locker 2; do locker 2; do locker 2; do p_torch; do smoke';
take.cat = 'do chair; pick cushion; do vending with coin; vend B1; do vendtray; do catflap with sandwich; wait 20; do cat';
take.safe = 'do painting; do safe 8; do safe 15; do safe 61';
take.login = 'term gerald';
const S = 'draw 321456987';
const letters = 'do p_pen; wait 42; do letterbox with none; pick Who are; wait 25; do letterbox with none; pick The same; wait 25; do letterbox with none; pick breakfast';

/* The Shift */
W.notforme = 'do lift; pick Take';
W.abandoned = 'wait 35; do lift; pick Take';
W.exemplary = 'do punch; sit; until 360; do lift';
W.endofshift = 'do punch; do door; sit; until 360; do lift';
W.unpaid = 'sit; until 360; do lift';
W.overtime = 'sit; until 360; sit; until 420';
W.letgo = 'do redbutton; do redbutton; do redbutton; do fireaxe; do smoke; wait 4';
W.promotion = take.safe + '; do p_redcard; do lift with redcard';
W.betweenfloors = take.axe + '; do fusebox lift; do lift with axe; wait 2';
W.stolecat = take.cat + '; do lift with none; pick Take';
W.stolefish = take.food + '; do p_mug; do tank with fishfood; do tank with mug; do lift with none; pick Take';
W.fasthands = [1, 2, 3, 4, 5, 6].map(() => 'do clock; pick Wind').join('; ');
W.longestshift = 'do clock; pick Take the battery; sit; wait 50';

/* The Keypad */
for (const [c, id] of Object.entries({ '0000': 'factory', '1234': 'audit', '1961': 'ribbon', '0314': 'geraldsroom', '0417': 'personal', '0600': 'tomorrow', '7734': 'hell', '0451': 'wronggame', '9361': 'reunion', '8395': 'zerodays', '9999': 'rollover', '6209': 'numberslady' })) W[id] = 'key ' + c + '; wait 2';
W.counting = 'until 120; wait 12; key 3142; wait 2';
W.punctual = 'key NOW; wait 2';
W.bruteforce = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map((n) => 'key 80' + String(n).padStart(2, '0')).join('; ') + '; wait 2';
W.everynumber = take.tea + '; do keypad with mug_tea; wait 2';

/* The Locks */
W.smallerdoor = 'key 7258; do wheel; wait 3';
W.mops = take.iron + '; do keyhole with ironkey; do wheel; wait 3';
W.wetpaint = S + '; do wheel; wait 3';
W.behindyou = 'key 7258; ' + take.iron + '; do keyhole with ironkey; do wheel; wait 3';
W.signage = 'key 7258; ' + S + '; do wheel; wait 3';
W.breathesin = S + '; ' + take.iron + '; do keyhole with ironkey; do wheel; wait 3';
W.stillwarm = 'key 7258; ' + S + '; ' + take.iron + '; do keyhole with ironkey; do wheel; wait 3';
W.bothsides = letters + '; ' + take.torch + '; see keypad; wait 25; do letterbox with none; pick 7258; wait 14; do letterbox with none; pick Fold; key 7258; ' + S + '; ' + take.iron + '; do keyhole with ironkey; until 301; do wheel; wait 3';
W.upperbody = Array(10).fill('do wheel').join('; ');
W.wrongkey = take.brass + '; do keyhole with brasskey; wait 2';
W.spareKey = 'do mat; do p_matkey; do keyhole with matkey; wait 2';
W.unhinged = take.screwdriver + '; do hinge with screwdriver; do hinge with screwdriver; do hinge with screwdriver; wait 2';
W.naproom = 'draw 1235789; wait 2';
W.itsyou = 'draw 1478963; wait 2';
W.inward = 'draw 123698745; wait 2';
W.planetarium = 'draw 42685; wait 2';
W.miso = 'draw 7415369; wait 2';
W.smallest = 'draw 5; wait 2';

/* The Buttons */
const unlockAll = 'do plant; do painting; do fusebox; do memo; do locker 0; do locker 0; do locker 0; do locker 2; do locker 2; do locker 2; do locker 2';
const hbs = (o) => unlockAll + '; ' + [...o].map((n) => 'do hb' + n).join('; ') + '; wait 2';
W.softboiled = 'do redbutton; do redbutton; wait 61';
W.showingoff = 'do redbutton; do redbutton; wait 58; do redbutton';
W.paused = 'do redbutton; do redbutton; do fusebox console';
W.notmyproblem = 'do redbutton; do redbutton; do lift; pick Take';
W.compulsion = 'do redbutton; ' + Array(25).fill('do redbutton').join('; ');
W.deadman = 'do redbutton; press redbutton; wait 9';
W.itwasthecat = take.cat + '; do redbutton with none; do redbutton with cat; wait 2';
W.inorder = hbs('1234567');
W.backwards = hbs('7654321');
W.gold = hbs('2134567') + '; do gold';
W.overkill = take.axe + '; do redbutton with axe';
W.followwire = take.screwdriver + '; do pedestal with screwdriver; wait 2';
W.response = 'do panic; wait 95';

/* The Telephone */
W.hold = 'dial 0; wait 31';
W.emergency = 'dial 999; wait 5; dial 999; wait 3';
W.longdistance = 'dial 617; wait 5; pick wall; wait 1; pick underground; wait 1; pick rain; wait 1';
W.foryou = 'dial 304; wait 3; pick Who; wait 1; pick Pink; wait 1';
W.mother = 'dial 5550188; pick Yes; pick guard; pick knows; wait 1';
W.press = 'dial 5550199; pick door; wait 3';
W.grievance = 'dial 404; pick The door; wait 3';
W.employee = 'do p_pen; wait 42; do letterbox with none; pick Keep; dial 101; pick writing; wait 4';
W.pauline = 'sit; until 180; wait 1; do phone; pick Speaking; pick miss; pick both; wait 1';
W.confession = 'dial 101; pick opened; wait 3';

/* The Machines */
W.sudo = take.login + '; term open door; term marzipan; wait 3';
W.deleted = take.login + '; term delete 0417; wait 3';
W.nestedgame = take.login + '; term run dno; term open door; wait 2';
W.replyall = take.login + '; term replyall; wait 3';
W.roster = take.login + '; term roster end now; wait 3';
W.channelfour = 'do cctv; do cctv; do cctv; wait 26';
W.nothinghappens = take.login + '; term xyzzy; wait 3';
W.disco = 'do radio power; do radio 89.1; ' + Array(8).fill('do lightswitch').join('; ');
W.goodlistener = 'do radio power; do radio 106.6; wait 36';
W.sideb = take.tape + '; do radio with tape; pick side B; wait 15';

/* Through the Slot */
W.handshake = 'do letterbox; pick Reach';
W.theirturn = take.iron + '; do letterbox with ironkey; wait 3';
W.accepted = 'do drawer1; do p_resign; do p_pen; self resign; do letterbox with resign_signed; wait 3';
W.policy = 'do handbook; pick Take; do letterbox with handbookc; wait 3';
W.identity = 'do letterbox with keycard; wait 3';
W.mixtape = take.tape + '; do letterbox with tape; wait 3';
W.lightreading = take.torch + '; do letterbox with torch; wait 3';
W.penpals = letters + '; sit; until 360; do lift';
W.dingdong = 'do locker 0; do locker 0; do locker 0; do locker 2; do locker 2; do locker 2; do locker 2; do bell; do locker; wait 3';
W.twobits = Array(5).fill('do door').join('; ') + '; wait 2';
W.knockknock = 'do intercom; pick Knock; wait 1.5; pick Door; wait 1.5; pick ...; wait 2';
W.please = 'do intercom; pick Please; do intercom; pick Please; do intercom; pick Please; wait 2';
W.staring = 'do peephole; wait 15';
W.extralarge = 'dial 5550142; pick Extra; wait 45; do p_pizza; do catflap with pizza; wait 2';
W.restofsign = take.safe + '; do p_signhalf; do sign with signhalf; wait 2';
W.throughflap = take.small + '; do catflap';
W.watchedpot = 'look door; wait 42';
W.delegation = 'sit; until 240; wait 4; pick See; wait 4';

/* Damage to Property */
const five = (x) => Array(5).fill(x).join('; ');
W.ow = take.axe + '; ' + five('do door with axe');
W.longway = take.axe + '; do hollow with axe; do hollow with axe; do hollow with axe';
W.evacuation = 'do alarm; do lift; pick Take';
W.highwater = 'do alarm; wait 61';
W.failsafe = 'do fusebox lights; do fusebox maglock; wait 4';
W.unlabelled = 'do fusebox mystery; wait 1';
W.eyesadjusted = 'do lightswitch; wait 61';
W.freshcoat = Array(19).fill('do thermostat 1').join('; ') + '; wait 65';
W.coldstorage = Array(15).fill('do thermostat -1').join('; ') + '; wait 65';
W.stuffy = 'do fusebox vent; do chair; pick Sit; wait 60; do chair; pick Sit; wait 40';
W.naturallight = take.axe + '; do window with axe; wait 1';
W.conductivity = take.tea + '; do fusebox with mug_tea; wait 1';
W.looting = take.axe + '; do vending with axe; wait 1';
W.camerashy = 'do p_ext; do camera with extinguisher; wait 85';

/* Around the Room */
W.dizzy = Array(10).fill('do chair; pick Spin').join('; ');
W.asleep = 'do lightswitch; sit; wait 6';
const drink = 'do plant with mug_tea; do kettle with mug';
W.beanstalk = take.tea + '; ' + drink + '; wait 45; ' + drink + '; wait 45; ' + drink + '; do plant';
W.review = take.food + '; do tank with fishfood; until 61; do tank with fishfood; until 121; do tank with fishfood; wait 2';
W.pleaseopen = 'do rug; do hatch';
W.afteryou = five('do mirror');
W.likely = five('do vendkick');
W.outofstock = 'vend F6; wait 2';
W.ductwork = take.screwdriver + '; do vent with screwdriver; do vendtray; do vending with coin; vend D4; do vendtray; self smallcan; do vent with none';
W.scalemodel = take.small + '; do mousehole';
W.underfoot = take.small + '; until 240; wait 4';
W.lunchbreak = 'do chair; pick cushion; do vendtray; ' + take.coat + '; do vending with coin; vend A1; do vendtray; do vending with coin; vend A2; do vendtray; do vending with coin; vend B1; do vendtray; self crisps; self chocolate; self sandwich; wait 2';
W.fifthcup = take.tea + '; ' + Array(4).fill('self mug_tea; do kettle with mug').join('; ') + '; self mug_tea; wait 2';
W.hideseek = 'do locker 0; do locker 0; do locker 0; do locker 2; do locker 2; do locker 2; do locker 2; do locker; wait 90';
W.duet = 'do drawer3; do drawer3; do drawer3; do drawer3; do p_duck; ' + Array(12).fill('self duck').join('; ') + '; wait 2';
W.onitsedge = take.coin + '; self coin; wait 2; self coin; wait 2; self coin; wait 2';
W.everyrule = 'do redbutton; do redbutton; do redbutton; do intercom; pick What; do tank; pick Tap; do rug; do chair; pick Spin; do thermostat 1; dial 5550188; pick Hang; do door; do chair; pick cushion; do vending with coin; vend A1; do vendtray; do letterbox with crisps; key 0000; wait 2';

/* Outside the Room */
W.instincts = 'title';
W.statue = 'look lift; wait 121';
W.lookedaway = 'away 25';
W.donotquit = 'do quit';
W.cheater = 'do konami';
W.coat = 'fast; key 0000; wait 2';
W.habit = 'repeat donotquit 2; do quit';
W.nothingleft = 'findall; do door';

const pad = (n) => String(n).padStart(2, '0');
// Returns a list of {label, run} so the browser can play them one at a time.
export function compile(id, g) {
  const steps = W[id].split(/;\s*/).filter(Boolean);
  const hold = (item) => { if (item === 'none') g.state.held = null; else { if (!g.has(item)) throw new Error('not carrying ' + item); g.state.held = item; } };
  const doOne = (rest) => {
    const m = rest.match(/^(\S+)(?: with (\S+))?(?: (\S+))?$/), [, spot, item, arg] = m;
    if (item) hold(item); else if (!arg) g.state.held = null;
    if (!g.visible(spot)) throw new Error(spot + ' is not there');
    g.act(spot, arg === undefined ? undefined : /^-?[\d.]+$/.test(arg) ? Number(arg) : arg);
  };
  const seq = (fn, arr) => arr.forEach(fn);
  const V = {
    do: doOne, wait: (n) => g.tick(Number(n)), close: () => g.closeRead(),
    pick: (t) => { const m = g.state.menu; if (!m) throw new Error('no menu for ' + t); const i = m.choices.findIndex((c) => c.t.includes(t)); if (i < 0) throw new Error('no choice "' + t + '" in ' + m.choices.map((c) => c.t).join(' | ')); g.choose(i); },
    key: (c) => { const d = g.now(); if (c === 'NOW') c = pad(d.getHours()) + pad(d.getMinutes()); seq((k) => g.act('keypad', k), [...c]); },
    draw: (c) => g.act('pattern', [...c].map(Number)),
    dial: (c) => { seq((k) => g.act('phone', k), [...c]); g.act('phone', 'D'); },
    vend: (c) => { seq((k) => g.act('vending', k), [...c]); g.tick(0.1); },
    term: (c) => g.act('terminal', c),
    self: (i) => { hold(i); g.self(); },
    sit: () => { g.state.held = null; g.act('chair'); V.pick('Sit'); },
    until: (n) => { let guard = 0; while (g.state.t < Number(n) && !g.state.over && guard++ < 20000) { g.poke(); if (g.state.menu) g.choose(0); g.tick(0.25); } },
    see: (id2) => g.uvSeen(id2), look: (i) => g.lookAt(i), press: (i) => g.press(i), away: (n) => g.wasAway(Number(n)),
    title: () => { g.reset(); g.end('instincts'); },
    fast: () => {},
    repeat: (r) => { const [e, n] = r.split(' '); for (let i = 0; i < +n; i++) { g.end(e); g.start(); g.tick(21); } },
    findall: () => { for (const k of Object.keys(W)) if (k !== 'nothingleft') g.save.found[k] = 1; g.start(); g.tick(21); },
  };
  return steps.map((label) => { const i = label.indexOf(' '), v = i < 0 ? label : label.slice(0, i); if (!V[v]) throw new Error('bad step ' + label); return { label, v, run: () => V[v](i < 0 ? '' : label.slice(i + 1)) }; });
}
export function play(id, g) {
  g.start();
  if (!W[id].startsWith('fast')) g.tick(21);
  for (const s of compile(id, g)) {
    if (g.state.over) break;
    try { s.run(); } catch (e) { e.message = id + ' @ "' + s.label + '": ' + e.message; throw e; }
  }
  return g.state.over;
}
