// The shared_khatms rules (firestore.rules) against the Firestore emulator:
//
//   cd scripts/firestore_rules && npm install && npm test
//
// Needs Java. What SharedKhatmFirestore (lib/services/shared_khatm_remote.dart)
// writes has to pass, and what it never writes has to be refused.
const {test, before, after, beforeEach} = require('node:test');
const {createHash} = require('node:crypto');
const {readFileSync} = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment, assertFails, assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  collection, deleteDoc, deleteField, doc, getDoc, getDocs, serverTimestamp,
  setDoc, setLogLevel, updateDoc, writeBatch,
} = require('firebase/firestore');

const KEY = 'organizer-key-0123456789';
const hash = (key) => createHash('sha256').update(key).digest('hex');

let env;
let db;

before(async () => {
  setLogLevel('silent');
  env = await initializeTestEnvironment({
    projectId: 'demo-shia-companion',
    firestore: {
      rules: readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8'),
    },
  });
  // Nobody is signed in: that is the point.
  db = env.unauthenticatedContext().firestore();
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const khatm = () => doc(db, 'shared_khatms/k1');
const proof = () => doc(db, 'shared_khatms/k1/organizer/proof');

const fresh = (changes = {}) => ({
  name: 'Family',
  dedication: '',
  finishBy: '2027-03-08',
  round: 1,
  juz: {},
  last: '',
  organizerKeyHash: hash(KEY),
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...changes,
});
const start = () => assertSucceeds(setDoc(khatm(), fresh()));

const entry = (name, done = false, claim = 'c-' + name) => ({name, claim, done});
const change = (juz, value) => updateDoc(khatm(), {
  [`juz.${juz}`]: value ?? deleteField(),
  last: String(juz),
  updatedAt: serverTimestamp(),
});

const organizer = (write, key = KEY) => {
  const batch = writeBatch(db);
  batch.set(proof(), {key, at: serverTimestamp()});
  write(batch);
  return batch.commit();
};

test('anyone can start a khatm, and read it by its id only', async () => {
  await start();
  await assertSucceeds(getDoc(khatm()));
  await assertFails(getDocs(collection(db, 'shared_khatms')));
});

test('a khatm has to start empty and well formed', async () => {
  for (const bad of [
    {name: ''}, {name: 'x'.repeat(241)}, {dedication: 'x'.repeat(321)},
    {finishBy: 'soon'}, {round: 2}, {juz: {1: entry('A')}}, {last: '1'},
    {organizerKeyHash: 'short'}, {extra: 1}, {updatedAt: new Date(0)},
  ]) {
    await assertFails(setDoc(khatm(), fresh(bad)));
  }
});

// The app's fields count letters as they are seen (60, 80 and 40), the rules
// code points: a Gujarati letter with its vowel sign is two, a vowelled
// Arabic one with a shadda three.
test('names as long as the fields allow fit in any script', async () => {
  for (const letter of ['x', 'કુ', 'مَّ']) {
    await env.clearFirestore();
    await assertSucceeds(setDoc(khatm(), fresh({
      name: letter.repeat(60), dedication: letter.repeat(80),
    })));
    await assertSucceeds(change(7, entry(letter.repeat(40), false, 'c')));
  }
});

test('a juz can be taken, ticked, unticked and freed', async () => {
  await start();
  await assertSucceeds(change(7, entry('Fatima')));
  await assertSucceeds(change(7, entry('Fatima', true)));
  await assertSucceeds(change(7, entry('Fatima')));
  await assertSucceeds(change(30, entry('Ali', true)));
  await assertSucceeds(change(7, null));
  await assertSucceeds(change(7, entry('Zainab')));
});

test('a juz someone has cannot be taken over', async () => {
  await start();
  await assertSucceeds(change(7, entry('Fatima')));
  await assertFails(change(7, entry('Ali')));
  await assertFails(change(7, entry('Fatima', false, 'other-claim')));
});

test('only one well-formed juz changes at a time', async () => {
  await start();
  for (const juz of [0, 31, '07', 'x']) {
    await assertFails(change(juz, entry('A')));
  }
  for (const bad of [
    entry(''), entry('x'.repeat(161)), {...entry('A'), done: 'yes'},
    {...entry('A'), phone: '1'}, {name: 'A', done: false}, 'A',
  ]) {
    await assertFails(change(3, bad));
  }
  await assertFails(updateDoc(khatm(), {
    'juz.1': entry('A'), 'juz.2': entry('A'), last: '1',
    updatedAt: serverTimestamp(),
  }));
  // Changing one while naming another.
  await assertFails(updateDoc(khatm(), {
    'juz.1': entry('A'), last: '2', updatedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(khatm(), {'juz.1': entry('A'), last: '1'}));
});

test('someone with only the link cannot rename, restart or delete', async () => {
  await start();
  await assertSucceeds(change(7, entry('Fatima')));
  const now = {updatedAt: serverTimestamp()};
  await assertFails(updateDoc(khatm(), {name: 'Mine', ...now}));
  await assertFails(updateDoc(khatm(), {round: 2, juz: {}, last: '', ...now}));
  await assertFails(updateDoc(khatm(), {organizerKeyHash: hash('x'), ...now}));
  await assertFails(deleteDoc(khatm()));
  await assertFails(organizer((b) => b.delete(khatm()), 'a guess'));
  await assertFails(
    organizer((b) => b.update(khatm(), {name: 'Mine', ...now}), 'a guess'));
});

test('the organizer can rename, restart and delete', async () => {
  await start();
  await assertSucceeds(change(7, entry('Fatima')));
  const now = {updatedAt: serverTimestamp()};
  await assertSucceeds(organizer((b) => b.update(khatm(),
    {name: 'Ramazan', dedication: 'Dada', finishBy: '', ...now})));
  await assertFails(organizer((b) => b.update(khatm(), {name: '', ...now})));
  await assertFails(organizer((b) => b.update(khatm(),
    {organizerKeyHash: hash('x'), ...now})));
  // A new round opens every juz, and is the next one.
  await assertFails(organizer((b) => b.update(khatm(),
    {round: 3, juz: {}, last: '', ...now})));
  await assertFails(organizer((b) => b.update(khatm(),
    {round: 2, juz: {1: entry('A')}, last: '', ...now})));
  await assertSucceeds(organizer((b) => b.update(khatm(),
    {round: 2, juz: {}, last: '', ...now})));
  await assertSucceeds(organizer((b) => b.delete(khatm())));
});

test('any key works, whatever its hash looks like', async () => {
  for (let i = 0; i < 20; i++) {
    const key = `key-${i}`;
    await env.clearFirestore();
    await assertSucceeds(setDoc(khatm(), fresh({organizerKeyHash: hash(key)})));
    await assertSucceeds(organizer((b) => b.update(khatm(),
      {name: 'Ramazan', updatedAt: serverTimestamp()}), key));
  }
});

test('an earlier proof does not let the next person in, or be read', async () => {
  await start();
  await assertSucceeds(organizer((b) => b.update(khatm(),
    {name: 'Ramazan', updatedAt: serverTimestamp()})));
  await assertFails(getDoc(proof()));
  await assertFails(deleteDoc(proof()));
  await assertFails(updateDoc(khatm(),
    {name: 'Mine', updatedAt: serverTimestamp()}));
  await assertFails(deleteDoc(khatm()));
});
