// Everything a player can type, dial, draw or tune.

export const KEYPAD = {
  '0000': 'factory', '1234': 'audit', '1961': 'ribbon', '0314': 'geraldsroom', '0417': 'personal',
  '0600': 'tomorrow', '7734': 'hell', '0451': 'wronggame', '3142': 'counting', '9361': 'reunion',
  '8395': 'zerodays', '9999': 'rollover', '6209': 'numberslady',
};
export const OFFICIAL_CODE = '7258';

// 3x3 dots, numbered like a phone: 1 2 3 / 4 5 6 / 7 8 9
export const PATTERNS = {
  '1-2-3-5-7-8-9': 'naproom',         // Z
  '1-4-7-8-9-6-3': 'itsyou',          // U
  '1-2-3-6-9-8-7-4-5': 'inward',      // spiral
  '4-2-6-8-5': 'planetarium',         // the kite on the ceiling
  '7-4-1-5-3-6-9': 'miso',            // M
  '5': 'smallest',
};
export const OFFICIAL_PATTERN = '3-2-1-4-5-6-9-8-7'; // S, from the other guard
// A shape is the same shape drawn from either end.
export const normPattern = (a) => {
  const f = a.join('-'), r = [...a].reverse().join('-');
  const known = { ...PATTERNS, [OFFICIAL_PATTERN]: 1 };
  return known[f] ? f : known[r] ? r : f;
};

export const LOCKER = [3, 0, 4];
export const SAFE = [8, 15, 61];
export const EXTENSION = '304';
export const DOOR_EXT = '617';
export const PASSWORD = 'gerald';
export const OVERRIDE = 'marzipan';

export const RADIO = [
  { f: 89.1, id: 'music', name: 'Slow Radio' },
  { f: 93.7, id: 'weather', name: 'Weather' },
  { f: 97.3, id: 'numbers', name: '—' },
  { f: 101.9, id: 'talk', name: 'Night Talk' },
  { f: 106.6, id: 'static', name: '—' },
];
export const stationAt = (f) => RADIO.find((s) => Math.abs(s.f - f) < 0.16) || null;

export const VEND = {
  A1: { item: 'crisps', name: 'Crisps' },
  A2: { item: 'chocolate', name: 'Chocolate' },
  B1: { item: 'sandwich', name: 'Sandwich' },
  B2: { item: 'cola', name: 'Cola' },
  C3: { item: 'screwdriver', name: 'Assorted' },
  D4: { item: 'smallcan', name: 'Small' },
};

export const ITEMS = {
  keycard: { name: 'Your keycard', desc: 'GUARD 0417. The photo is of the back of your head.' },
  pen: { name: 'Pen', desc: 'Company pen. It writes in the same colour as the walls, then changes its mind.' },
  mug: { name: 'Mug', desc: 'Empty. It says YOU DON\'T HAVE TO OPEN IT TO WORK HERE.' },
  mug_tea: { name: 'Mug of tea', desc: 'Hot. Useful.' },
  mug_water: { name: 'Mug of water', desc: 'Cold tea without the tea.' },
  mug_fish: { name: 'Mug of Gerald', desc: 'He is being very professional about it.' },
  resign: { name: 'Resignation form', desc: 'Unsigned. You would need a pen.' },
  resign_signed: { name: 'Signed resignation', desc: 'Return by hand to the relevant door.' },
  fishfood: { name: 'Fish food', desc: 'Flakes. "For Management."' },
  brasskey: { name: 'Little brass key', desc: 'Desk-drawer sized. Has soil on it.' },
  ironkey: { name: 'Iron key', desc: 'Heavy, cold, smells of fish.' },
  matkey: { name: 'Key from under the mat', desc: 'A house key. A bit of blue wool is tied to it.' },
  coin: { name: 'Coin', desc: 'Heads is a door. Tails is the back of the door.' },
  tape: { name: 'Cassette', desc: 'Side A: "for the next one". Side B: "don\'t".' },
  handbookc: { name: 'Handbook', desc: 'You could lend it to someone.' },
  torch: { name: 'Violet torch', desc: 'Shows what the strip lights don\'t.' },
  torch_dead: { name: 'Violet torch (no battery)', desc: 'Dead. It wants a square nine-volt battery.' },
  battery: { name: 'Nine-volt battery', desc: 'It was doing something important a moment ago.' },
  axe: { name: 'Fire axe', desc: 'For fires.' },
  extinguisher: { name: 'Extinguisher', desc: 'Foam. For nearly everything.' },
  screwdriver: { name: 'Screwdriver', desc: 'Vended.' },
  crisps: { name: 'Crisps', desc: 'Flavour: Beige.', food: 1 },
  chocolate: { name: 'Chocolate', desc: 'Best before a year you don\'t recognise.', food: 1 },
  sandwich: { name: 'Sandwich', desc: 'Egg. Probably fish. The cat would know.', food: 1 },
  cola: { name: 'Cola', desc: 'Flat.', drink: 1 },
  smallcan: { name: 'Can marked SMALL', desc: 'It doesn\'t say whether that is the size of the drink.', drink: 1 },
  pizza: { name: 'Pizza', desc: 'Extra large. Still hot.', food: 1 },
  redcard: { name: 'Red keycard', desc: 'MANAGEMENT. No photo. No name. No floor.' },
  signhalf: { name: 'Half a sign', desc: '"...UNTIL PAINT IS DRY". The top edge is snapped.' },
  duck: { name: 'Rubber duck', desc: 'It has seen things.' },
  cat: { name: 'Miso', desc: 'A cat. Warm. Judging the paint.' },
};
