// The Quran Circle server, run as Cloudflare runs it:
//
//   cd cloudflare/circles && npm install && npm test
//
// What QuranCircleServer (lib/services/quran_circle_remote.dart) sends has to
// work, and what it never sends has to be refused.
import {test, describe, before, after} from 'node:test';
import assert from 'node:assert/strict';
import {spawn} from 'node:child_process';
import {mkdtempSync, rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import path from 'node:path';

const key = (letter) => letter.repeat(32);
const person = (letter) => letter.repeat(16);
const HOST = person('h');
const ALI = person('a');
const ZAHRA = person('z');
const HOST_KEY = key('K');

/** `wrangler dev` with the Worker's own configuration, and its address. */
async function serve(...options) {
  const data = mkdtempSync(path.join(tmpdir(), 'circles-'));
  const wrangler = spawn(process.execPath, [
    path.join(import.meta.dirname, 'node_modules/wrangler/bin/wrangler.js'),
    'dev', '--port', '0', '--inspector-port', '0', '--persist-to', data,
    '--show-interactive-dev-session=false', ...options,
  ], {
    cwd: import.meta.dirname,
    env: {...process.env, WRANGLER_SEND_METRICS: 'false', NO_COLOR: '1'},
  });
  let output = '';
  const address = await new Promise((resolve, reject) => {
    const read = (chunk) => {
      output += chunk;
      const ready = output.match(/Ready on (http:\S+)/);
      if (ready) resolve(ready[1]);
    };
    wrangler.stdout.on('data', read);
    wrangler.stderr.on('data', read);
    wrangler.on('exit', () => reject(new Error(output)));
  });
  const stop = async () => {
    const stopped = new Promise((resolve) => wrangler.on('exit', resolve));
    wrangler.kill('SIGTERM');
    await stopped;
    rmSync(data, {recursive: true, force: true});
  };
  return {address, stop};
}

let server;
let address;
before(async () => {
  server = await serve();
  ({address} = server);
});
after(() => server?.stop());

const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
let ids = 0;

/** A phone connected to circle [id], and what it has been told. */
async function phone(id, at = address) {
  const url = new URL(`/${id}`, at);
  url.protocol = 'ws:';
  const ws = new WebSocket(url);
  const it = {ws, circle: {}, people: null, isGone: false, heard: []};
  const answers = new Map();
  let requests = 0;
  ws.onmessage = ({data}) => {
    it.heard.push(data);
    if (data === 'pong') return;
    const {t, r, ...rest} = JSON.parse(data);
    if (t === 'circle') Object.assign(it.circle, rest);
    if (t === 'people') it.people = rest.people;
    if (t === 'person') {
      rest.name === null ? delete it.people[rest.id] : it.people[rest.id] = rest.name;
    }
    if (t === 'gone') it.isGone = true;
    if (t === 'ok' || t === 'no') answers.get(r)(t === 'ok');
  };
  it.ask = (message) => new Promise((resolve) => {
    const r = ++requests;
    answers.set(r, resolve);
    ws.send(JSON.stringify({...message, r}));
  });
  it.enter = (who, name = '') => it.ask({t: 'enter', person: who, key: key(who[0]), name});
  it.set = (f, by, v) => it.ask({t: 'set', key: by, f, v});
  it.close = async () => {
    ws.close();
    await wait(100);
  };
  await new Promise((resolve, reject) => {
    ws.onopen = resolve;
    ws.onerror = reject;
  });
  while (!it.heard.length) await wait(5);
  return it;
}

const creation = (changes = {}) => ({
  t: 'create', hostKey: HOST_KEY, person: HOST, key: key('h'),
  name: 'Thursday', who: 'Host', p: '1:1/1', ...changes,
});

/** A circle just started, with its host in it. */
async function start(at) {
  const id = `circle${++ids}`;
  const host = await phone(id, at);
  assert.equal(await host.ask(creation()), true);
  await host.close();
  const back = await phone(id, at);
  assert.equal(await back.enter(HOST, 'Host'), true);
  return {id, host: back};
}

test('an address that is no circle is refused', async () => {
  assert.equal((await fetch(new URL('/', address))).status, 404);
  assert.equal((await fetch(new URL('/a/b', address))).status, 404);
  assert.equal((await fetch(new URL('/abc', address))).status, 426);
  assert.equal((await phone('nothing')).isGone, true);
});

test('a circle is started once, and only whole', async () => {
  const it = await phone('whole');
  for (const wrong of [
    {name: ''}, {name: 'x'.repeat(241)}, {p: 'x'}, {who: 1}, {person: 'x'},
    {key: 'x'}, {hostKey: 'x'},
  ]) {
    assert.equal(await it.ask(creation(wrong)), false, JSON.stringify(wrong));
  }
  assert.equal(await it.ask(creation()), true);
  assert.equal(await it.ask(creation({hostKey: key('x')})), false);
});

test('nobody is told a key', async () => {
  const {id, host} = await start();
  const ali = await phone(id);
  await ali.enter(ALI, 'Ali');
  await ali.ask({t: 'watch', on: true});
  await host.set({by: ALI, who: 'Ali'}, HOST_KEY);
  const heard = [...host.heard, ...ali.heard].join();
  for (const secret of [HOST_KEY, key('h'), key('a')]) {
    assert.ok(!heard.includes(secret));
  }
});

test('the verse goes to everyone, with the key and not without', async () => {
  const {id, host} = await start();
  const ali = await phone(id);
  await ali.enter(ALI, 'Ali');
  assert.equal(await host.set({p: '2:255/3'}, HOST_KEY), true);
  await wait(50);
  assert.equal(ali.circle.p, '2:255/3');
  assert.equal(ali.circle.n, 2);
  assert.equal(await ali.set({p: '2:256/3'}), false);
  assert.equal(await ali.set({p: '2:256/3'}, key('a')), false);
  assert.equal(await host.set({p: 'x'}, HOST_KEY), false);
  assert.equal(await host.set({}, HOST_KEY), false);
  for (const field of ['name', 'host', 'keys', 'v', '__proto__', 'constructor']) {
    const f = JSON.parse(`{"${field}": "x"}`);
    assert.equal(await host.set(f, HOST_KEY), false, field);
  }
});

test('the turn passes to someone here, and back', async () => {
  const {id, host} = await start();
  const ali = await phone(id);
  const zahra = await phone(id);
  await ali.enter(ALI, 'Ali');
  await zahra.enter(ZAHRA);
  assert.equal(await host.set({by: person('q'), who: ''}, HOST_KEY), false);
  assert.equal(await host.set({by: ALI, who: 'Ali'}, HOST_KEY), true);
  assert.equal(await ali.set({p: '2:1/1'}, key('a')), true);
  assert.equal(await zahra.set({p: '2:2/1'}, key('z')), false);
  assert.equal(await ali.ask({t: 'delete', key: key('a')}), false);
  assert.equal(await ali.set({by: ZAHRA, who: ''}, key('a')), true);
  assert.equal(await ali.set({p: '2:3/1'}, key('a')), false);
  assert.equal(await host.set({by: HOST, who: 'Host'}, HOST_KEY), true);
  assert.equal(await zahra.set({p: '2:3/1'}, key('z')), false);
  // The turn can go back to a host who is away.
  await host.set({by: ALI, who: 'Ali'}, HOST_KEY);
  await host.close();
  assert.equal(await ali.set({by: HOST, who: '', on: false}, key('a')), true);
  assert.equal(ali.circle.here, false);
});

test("nobody takes someone else's place", async () => {
  const {id} = await start();
  const ali = await phone(id);
  await ali.enter(ALI, 'Ali');
  const other = await phone(id);
  for (const taken of [HOST, ALI]) {
    assert.equal(
      await other.ask({t: 'enter', person: taken, key: key('x'), name: ''}), false);
  }
});

test('people come, are seen by whoever asks, and go', async () => {
  const {id, host} = await start();
  await host.ask({t: 'watch', on: true});
  const ali = await phone(id);
  await ali.enter(ALI);
  await ali.enter(ALI, 'Ali');
  await wait(50);
  assert.deepEqual(host.people, {[HOST]: 'Host', [ALI]: 'Ali'});
  assert.equal(ali.people, null);
  // The same person twice is one; gone once both are.
  const again = await phone(id);
  await again.enter(ALI, 'Ali');
  await ali.close();
  assert.equal(host.circle.n, 2);
  await again.close();
  assert.equal(host.circle.n, 1);
  assert.deepEqual(host.people, {[HOST]: 'Host'});
});

test('everyone hears that the reciter has gone and come back', async () => {
  const {id, host} = await start();
  const ali = await phone(id);
  await ali.enter(ALI);
  assert.equal(ali.circle.here, true);
  await host.close();
  assert.equal(ali.circle.here, false);
  await (await phone(id)).enter(HOST, 'Host');
  await wait(50);
  assert.equal(ali.circle.here, true);
  await ali.ask({t: 'check'});
  assert.equal(ali.circle.here, true);
});

test('a phone that is understood by nobody is hung up on', async () => {
  const {id} = await start();
  const it = await phone(id);
  const closed = new Promise((resolve) => it.ws.addEventListener('close', resolve));
  it.ws.send('x');
  await closed;
});

test('the host deletes the circle', async () => {
  const {id, host} = await start();
  const ali = await phone(id);
  assert.equal(await host.ask({t: 'delete', key: HOST_KEY}), true);
  await wait(50);
  assert.equal(ali.isGone, true);
  assert.equal((await phone(id)).isGone, true);
});

test('a move not saved yet outlives its phone', async () => {
  const {id, host} = await start();
  await host.set({p: '1:4/1'}, HOST_KEY);
  await host.close();
  assert.equal((await phone(id)).circle.p, '1:4/1');
});

test('a move is numbered above what the phone has seen', async () => {
  const {host} = await start();
  await host.set({p: '1:2/1'}, HOST_KEY, 40);
  assert.equal(host.circle.v, 41);
  await host.set({p: '1:3/1'}, HOST_KEY, 3);
  assert.equal(host.circle.v, 42);
});

describe('over time', {concurrency: true}, () => {
  test('the circle sleeps, and wakes knowing the verse', async () => {
    const {id, host} = await start();
    await host.ask({t: 'watch', on: true});
    await host.set({p: '1:5/1'}, HOST_KEY);
    // Cloudflare's runtime puts it to sleep after ten idle seconds.
    await wait(12_000);
    host.ws.send('ping');
    const ali = await phone(id);
    assert.equal(ali.circle.p, '1:5/1');
    await ali.enter(ALI, 'Ali');
    await wait(50);
    assert.equal(host.circle.n, 2);
    assert.ok(host.heard.includes('pong'));
    assert.equal(await host.set({p: '1:6/1'}, HOST_KEY), true);
  });

  test('a reciter who falls silent is away, until heard again', async () => {
    const quick = await serve('--var', 'RECITER_SILENCE:2000');
    try {
      const {id, host} = await start(quick.address);
      const ali = await phone(id, quick.address);
      await ali.enter(ALI);
      await wait(1500);
      host.ws.send('ping');
      await wait(1000);
      await ali.ask({t: 'check'});
      assert.equal(ali.circle.here, true, 'a ping is enough');
      await wait(2500);
      await ali.ask({t: 'check'});
      assert.equal(ali.circle.here, false);
      await host.set({p: '1:2/1'}, HOST_KEY);
      await wait(50);
      assert.equal(ali.circle.here, true);
    } finally {
      await quick.stop();
    }
  });

  test('a circle nobody has changed for long enough is deleted', async () => {
    const brief = await serve('--var', `KEEP_DAYS:${1.5 / 86400}`);
    try {
      const at = brief.address;
      const {id, host} = await start(at);
      await wait(1000);
      await host.set({on: false}, HOST_KEY);
      await wait(1000);
      assert.equal(host.isGone, false, 'changed since');
      await wait(1500);
      assert.equal(host.isGone, true);
      assert.equal((await phone(id, at)).isGone, true);
    } finally {
      await brief.stop();
    }
  });
});
