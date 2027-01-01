// The server of Quran Circle (docs/QURAN_CIRCLE.md): one person recites, and
// everyone else's page follows. Each circle is a Durable Object of its own,
// which every phone in it has a WebSocket to, at /<id>.
//
// A phone sends {t, r, ...} and is answered {t: 'ok' | 'no', r}. It is sent:
//   {t: 'circle', ...}         the fields of the circle that changed, all of
//                              them on connecting
//   {t: 'people', people}      everyone here, names by id, once it asks
//   {t: 'person', id, name}    someone who came or changed name; null: left
//   {t: 'gone'}                there is no such circle
import {DurableObject} from 'cloudflare:workers';

/** Moves between two saves. Every move goes to everyone at once; this is only
 * how often it is stored, which the free plan allows 100,000 times a day. */
const SAVE_EVERY = 10;

/** Days a circle is kept after its last change. The privacy policy
 * (web/privacy.html) promises this number. */
const KEEP_DAYS = 180;

/** A reciter's phone says something at least every 45 seconds. */
const RECITER_SILENCE = 50_000;

/** Up to this many people, everyone is told of each one who comes or goes;
 * beyond, every tenth, and with the next verse. */
const TELL_ALL_UP_TO = 50;

const ID = /^[A-Za-z0-9_-]{1,64}$/;
const isPerson = (value) => typeof value === 'string' && /^[A-Za-z0-9]{16}$/.test(value);
const isKey = (value) => typeof value === 'string' && /^[A-Za-z0-9]{32}$/.test(value);
const isText = (value, max) => typeof value === 'string' && value.length <= max;
const isPlace = (value) =>
  typeof value === 'string' && /^\d{1,3}:\d{1,3}(\/\d{1,2})?$/.test(value);

/** What the reciter and the host may change, and to what. */
const CHANGES = {
  p: isPlace,
  by: isPerson,
  who: (value) => isText(value, 160),
  on: (value) => typeof value === 'boolean',
};

export default {
  async fetch(request, env) {
    const id = new URL(request.url).pathname.slice(1);
    if (!ID.test(id)) return new Response('Not found', {status: 404});
    if (request.headers.get('Upgrade') !== 'websocket') {
      return new Response('Expected a WebSocket', {status: 426});
    }
    return env.CIRCLES.get(env.CIRCLES.idFromName(id)).fetch(request);
  },
};

/**
 * One circle. It sleeps between messages, which is what keeps it free, and
 * forgets everything but what is stored or attached to a socket. So a move
 * not saved yet is attached to the socket of whoever made it.
 */
export class Circle extends DurableObject {
  /** As stored: what everyone sees, and `keys`, which nobody does. */
  circle = null;

  /** The `v` last stored. */
  savedVersion = 0;

  constructor(ctx, env) {
    super(ctx, env);
    // Answered without waking the object.
    ctx.setWebSocketAutoResponse(new WebSocketRequestResponsePair('ping', 'pong'));
    ctx.blockConcurrencyWhile(async () => {
      this.circle = (await ctx.storage.get('circle')) ?? null;
      this.savedVersion = this.circle?.v ?? 0;
      for (const ws of ctx.getWebSockets()) this.recallMove(ws);
    });
  }

  async fetch() {
    const {0: client, 1: server} = new WebSocketPair();
    this.ctx.acceptWebSocket(server);
    server.serializeAttachment({});
    this.send(server, this.circle ? this.wholeCircle() : {t: 'gone'});
    return new Response(null, {status: 101, webSocket: client});
  }

  async webSocketMessage(ws, text) {
    let message;
    try {
      message = typeof text === 'string' && text.length <= 4096 && JSON.parse(text);
    } catch {
      message = null;
    }
    if (!message || typeof message !== 'object') {
      ws.close(1008, 'Not understood');
      return;
    }
    const wasHere = this.reciterIsHere();
    this.attach(ws, {at: Date.now(), away: false});
    const handler = {
      create: this.create,
      enter: this.enter,
      set: this.set,
      delete: this.delete,
      watch: this.watch,
      check: this.check,
    }[message.t];
    const isDone = handler ? await handler.call(this, message, ws) : false;
    if (this.circle && !wasHere && this.reciterIsHere()) this.tell({here: true});
    if (message.r !== undefined) {
      this.send(ws, {t: isDone === false ? 'no' : 'ok', r: message.r});
    }
  }

  async webSocketClose(ws) {
    await this.gone(ws);
  }

  async webSocketError(ws) {
    await this.gone(ws);
  }

  // --- What a phone can ask. Returning false refuses it. ---

  async create({hostKey, person, key, name, who, p}) {
    if (this.circle || !isKey(hostKey) || !isPerson(person) || !isKey(key) ||
        !isText(name, 240) || name === '' || !isText(who, 160) || !isPlace(p)) {
      return false;
    }
    this.circle = {
      name, host: person, by: person, who, p, on: true, v: 1,
      keys: {circle: hostKey, host: key, by: key},
    };
    await this.save();
    await this.ctx.storage.setAlarm(Date.now() + this.keepFor);
  }

  enter({person, key, name}, ws) {
    if (!this.circle || !isPerson(person) || !isKey(key) || !isText(name, 160)) {
      return false;
    }
    const known = this.keyOf(person);
    if (known && known !== key) return false;
    const wasHere = this.reciterIsHere();
    this.attach(ws, {person, key, name});
    this.tellWatchers({t: 'person', id: person, name});
    this.tellCount(wasHere);
  }

  async set({key, f, v}, ws) {
    const {circle} = this;
    if (!circle || (key !== circle.keys.circle && key !== circle.keys.by)) return false;
    const changes = Object.entries(f ?? {});
    if (!changes.length ||
        changes.some(([field, value]) => !Object.hasOwn(CHANGES, field) || !CHANGES[field](value))) {
      return false;
    }
    if (f.by !== undefined) {
      // Only to someone whose key is known: they are here, or the host.
      const next = this.keyOf(f.by);
      if (!next) return false;
      circle.keys.by = next;
    }
    Object.assign(circle, f);
    const told = {...f, n: this.count(), here: this.reciterIsHere()};
    if (f.p !== undefined) {
      // Above what the phone has seen, even if some of it was never saved.
      const seen = Number.isSafeInteger(v) ? v : 0;
      told.v = circle.v = Math.max(circle.v, seen) + 1;
    }
    this.tell(told);
    const isOnlyMove = changes.length === 1 && f.p !== undefined;
    if (isOnlyMove && circle.v - this.savedVersion < SAVE_EVERY) {
      this.attach(ws, {p: circle.p, v: circle.v});
    } else {
      await this.save();
    }
  }

  async delete({key}) {
    if (!this.circle || key !== this.circle.keys.circle) return false;
    await this.forget();
  }

  watch({on}, ws) {
    this.attach(ws, {watches: on === true});
    if (on === true) this.send(ws, {t: 'people', people: this.people()});
  }

  /**
   * From a follower who has heard nothing for a while: is the reciter there?
   * A phone that loses its signal closes nothing, and a timer here would keep
   * the circle awake. The answer goes to everyone, so that the others need
   * not ask.
   */
  check() {
    if (!this.circle) return false;
    const silence = Number(this.env.RECITER_SILENCE ?? RECITER_SILENCE);
    for (const ws of this.ctx.getWebSockets()) {
      const attached = this.attached(ws);
      if (attached.person !== this.circle.by) continue;
      const pinged = this.ctx.getWebSocketAutoResponseTimestamp(ws)?.getTime() ?? 0;
      const heard = Math.max(attached.at ?? 0, pinged);
      this.attach(ws, {away: Date.now() - heard > silence});
    }
    this.tell({here: this.reciterIsHere()});
  }

  // --- Who is here ---

  attached(ws) {
    return ws.deserializeAttachment() ?? {};
  }

  attach(ws, changes) {
    ws.serializeAttachment({...this.attached(ws), ...changes});
  }

  /** Everyone here, their names by id; without [except], which has closed. */
  people(except) {
    const people = {};
    for (const ws of this.ctx.getWebSockets()) {
      const {person, name} = this.attached(ws);
      if (ws !== except && person) people[person] = name;
    }
    return people;
  }

  count(except) {
    return Object.keys(this.people(except)).length;
  }

  reciterIsHere(except) {
    return this.ctx.getWebSockets().some((ws) => {
      const {person, away} = this.attached(ws);
      return ws !== except && !away && person !== undefined && person === this.circle?.by;
    });
  }

  /** The key [person] came with: an id is seen by all, so it proves nothing. */
  keyOf(person) {
    const {host, by, keys} = this.circle;
    if (person === host) return keys.host;
    if (person === by) return keys.by;
    return this.ctx.getWebSockets()
      .map((ws) => this.attached(ws))
      .find((attached) => attached.person === person)?.key;
  }

  async gone(ws) {
    if (!this.circle) return;
    // Its unsaved move goes with the socket.
    this.recallMove(ws);
    if (this.circle.v > this.savedVersion) await this.save();
    const {person} = this.attached(ws);
    if (!person || person in this.people(ws)) return;
    this.tellWatchers({t: 'person', id: person, name: null}, ws);
    this.tellCount(this.reciterIsHere(), ws);
  }

  // --- Telling the phones ---

  send(ws, message) {
    try {
      ws.send(typeof message === 'string' ? message : JSON.stringify(message));
    } catch {
      // Closed meanwhile; webSocketClose sees to it.
    }
  }

  tell(fields, except) {
    const message = JSON.stringify({t: 'circle', ...fields});
    for (const ws of this.ctx.getWebSockets()) {
      if (ws !== except) this.send(ws, message);
    }
  }

  tellWatchers(message, except) {
    for (const ws of this.ctx.getWebSockets()) {
      if (ws !== except && this.attached(ws).watches) this.send(ws, message);
    }
  }

  tellCount(reciterWasHere, except) {
    const n = this.count(except);
    const here = this.reciterIsHere(except);
    if (here !== reciterWasHere || n <= TELL_ALL_UP_TO || n % 10 === 0) {
      this.tell({n, here}, except);
    }
  }

  wholeCircle() {
    const {name, host, by, who, p, on, v} = this.circle;
    return {
      t: 'circle', name, host, by, who, p, on, v,
      n: this.count(), here: this.reciterIsHere(),
    };
  }

  // --- Keeping it ---

  get keepFor() {
    return Number(this.env.KEEP_DAYS ?? KEEP_DAYS) * 24 * 60 * 60 * 1000;
  }

  recallMove(ws) {
    const {p, v} = this.attached(ws);
    if (this.circle && v > this.circle.v) Object.assign(this.circle, {p, v});
  }

  async save() {
    this.circle.at = Date.now();
    this.savedVersion = this.circle.v;
    await this.ctx.storage.put('circle', this.circle);
  }

  async forget() {
    this.circle = null;
    await this.ctx.storage.deleteAlarm();
    await this.ctx.storage.deleteAll();
    for (const ws of this.ctx.getWebSockets()) this.send(ws, {t: 'gone'});
  }

  /** Once per [KEEP_DAYS], rather than put off with every save. */
  async alarm() {
    if (!this.circle) return;
    const until = this.circle.at + this.keepFor;
    if (until <= Date.now()) {
      await this.forget();
    } else {
      await this.ctx.storage.setAlarm(until);
    }
  }
}
