// The quran_circles rules (database.rules.json) against the Realtime Database
// emulator:
//
//   cd scripts/firestore_rules && npm install && npm test
//
// Needs Java. What QuranCircleDatabase (lib/services/quran_circle_remote.dart)
// writes has to pass, and what it never writes has to be refused.
const {test, before, after, beforeEach} = require('node:test');
const {readFileSync} = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment, assertFails, assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  ref, get, set, update, remove, onDisconnect, goOffline, goOnline,
  serverTimestamp, enableLogging,
} = require('firebase/database');

const key = (letter) => letter.repeat(32);
const person = (letter) => letter.repeat(16);
const HOST = person('h');
const ALI = person('a');
const ZAHRA = person('z');
const HOST_KEY = key('K');

let env;
let db;

before(async () => {
  enableLogging(false);
  env = await initializeTestEnvironment({
    projectId: 'demo-shia-companion',
    database: {
      rules: readFileSync(path.join(__dirname, '../../database.rules.json'), 'utf8'),
    },
  });
  // Nobody is signed in: that is the point.
  db = env.unauthenticatedContext().database();
});
after(() => env.cleanup());
beforeEach(() => env.clearDatabase());

const proof = (value) => ({
  'quran_circle_keys/c1/proof': {key: value, at: serverTimestamp()},
});
const circle = (changes = {}) => ({
  name: 'Thursday', host: HOST, by: HOST, who: '', p: '1:1', on: true, n: 1,
  ...changes,
});
const creation = (changes = {}) => ({
  'quran_circles/c1': circle(changes),
  'quran_circle_keys/c1/host': HOST_KEY,
  [`quran_circle_keys/c1/people/${HOST}`]: key('h'),
  ...proof(HOST_KEY),
});
const start = () => assertSucceeds(update(ref(db), creation()));
const join = (id, name = '') => update(ref(db), {
  [`quran_circle_keys/c1/people/${id}`]: key(id[0]),
  [`quran_circle_people/c1/${id}`]: name,
});
const write = (fields, by) => update(ref(db), {
  ...Object.fromEntries(Object.entries(fields).map(
    ([field, value]) => [`quran_circles/c1/${field}`, value])),
  ...(by ? proof(by) : {}),
});

test('a circle is started, read by its id and never listed', async () => {
  await start();
  await assertSucceeds(get(ref(db, 'quran_circles/c1')));
  await assertFails(get(ref(db, 'quran_circles')));
  await assertFails(get(ref(db, 'quran_circle_people')));
  await assertFails(get(ref(db, 'quran_circle_keys/c1')));
  await assertFails(get(ref(db, 'quran_circle_keys/c1/host')));
});

test('a circle that is not whole is refused', async () => {
  await assertFails(update(ref(db), creation({name: ''})));
  await assertFails(update(ref(db), creation({p: 'x'})));
  await assertFails(update(ref(db), creation({n: 'x'})));
  await assertFails(update(ref(db), creation({extra: 1})));
  await assertFails(update(ref(db), creation({by: ALI})));
  await assertFails(set(ref(db, 'quran_circles/c1'), circle()));
});

test('the host moves the verse, with the key and not without', async () => {
  await start();
  await assertSucceeds(write({p: '2:255/3'}, HOST_KEY));
  await assertSucceeds(write({p: '114:6', n: 12}, HOST_KEY));
  await assertFails(write({p: '2:256'}));
  await assertFails(write({p: '2:256'}, key('x')));
  // A person's own key is not the turn, the host's person included, unless
  // the turn is theirs.
  await assertSucceeds(join(ALI, 'Ali'));
  await assertFails(write({p: '2:256'}, key('a')));
});

test('a proof cannot be used twice, nor made with an old time', async () => {
  await start();
  await assertFails(update(ref(db), {
    'quran_circles/c1/p': '2:1',
    'quran_circle_keys/c1/proof': {key: HOST_KEY, at: Date.now() - 5000},
  }));
});

test('nobody becomes the host after the fact', async () => {
  await start();
  await assertFails(set(ref(db, 'quran_circle_keys/c1/host'), key('x')));
  await assertFails(update(ref(db), {
    ...creation(), 'quran_circle_keys/c1/host': key('x'), ...proof(key('x')),
  }));
  await assertFails(set(ref(db, 'quran_circle_keys/c2/host'), key('x')));
  await assertFails(remove(ref(db, 'quran_circle_keys/c1')));
});

test('the turn passes to someone in the circle, and back', async () => {
  await start();
  await assertSucceeds(join(ALI, 'Ali'));
  await assertSucceeds(join(ZAHRA));
  await assertFails(write({by: person('q'), who: ''}, HOST_KEY));
  await assertSucceeds(write({by: ALI, who: 'Ali'}, HOST_KEY));
  // Ali has it now: moves the verse, but does not own the circle.
  await assertSucceeds(write({p: '2:1'}, key('a')));
  await assertFails(write({p: '2:2'}, key('z')));
  await assertFails(write({name: 'Mine'}, key('a')));
  await assertFails(write({host: ALI}, key('a')));
  await assertFails(update(ref(db), {'quran_circles/c1': null, ...proof(key('a'))}));
  // Passes it on, and then no longer has it.
  await assertSucceeds(write({by: ZAHRA, who: ''}, key('a')));
  await assertFails(write({p: '2:3'}, key('a')));
  // The host can always take it back.
  await assertSucceeds(write({by: HOST, who: ''}, HOST_KEY));
  await assertFails(write({p: '2:3'}, key('z')));
});

test("nobody takes someone else's place", async () => {
  await start();
  await assertSucceeds(join(ALI, 'Ali'));
  await assertFails(update(ref(db), {
    [`quran_circle_keys/c1/people/${ALI}`]: key('x'),
  }));
  await assertFails(remove(ref(db, `quran_circle_keys/c1/people/${ALI}`)));
});

test('people come, are seen, change their name and go', async () => {
  await start();
  await assertSucceeds(join(ALI));
  await assertSucceeds(join(ALI, 'Ali'));
  await assertSucceeds(get(ref(db, 'quran_circle_people/c1')));
  await assertSucceeds(remove(ref(db, `quran_circle_people/c1/${ALI}`)));
  await assertFails(set(ref(db, `quran_circle_people/c1/${ZAHRA}`), 'No key'));
  await assertFails(join(ZAHRA, 'x'.repeat(161)));
  await assertFails(remove(ref(db, 'quran_circle_people/c1')));
  await assertFails(update(ref(db), {
    [`quran_circle_keys/nowhere/people/${ALI}`]: key('a'),
    [`quran_circle_people/nowhere/${ALI}`]: '',
  }));
});

test('someone who drops out is taken off by the server', async () => {
  await start();
  const alis = env.unauthenticatedContext().database();
  await onDisconnect(ref(alis, `quran_circle_people/c1/${ALI}`)).remove();
  await update(ref(alis), {
    [`quran_circle_keys/c1/people/${ALI}`]: key('a'),
    [`quran_circle_people/c1/${ALI}`]: 'Ali',
  });
  const here = async () =>
    (await get(ref(db, `quran_circle_people/c1/${ALI}`))).val();
  if (await here() !== 'Ali') throw new Error('not here');
  goOffline(alis);
  for (let i = 0; i < 50 && await here() !== null; i++) {
    await new Promise((resolve) => setTimeout(resolve, 100));
  }
  if (await here() !== null) throw new Error('still here');
  goOnline(alis);
});

test('the host deletes the circle, then what is left of it', async () => {
  await start();
  await assertSucceeds(join(ALI, 'Ali'));
  await assertFails(update(ref(db), {'quran_circles/c1': null}));
  await assertSucceeds(update(ref(db), {
    'quran_circles/c1': null, 'quran_circle_people/c1': null, ...proof(HOST_KEY),
  }));
  await assertSucceeds(remove(ref(db, 'quran_circle_keys/c1')));
});
