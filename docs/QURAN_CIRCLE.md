# Quran Circle

One person recites the Quran, and everyone else's page follows the verse: in a
living room, at a center, or over a call. One person starts it and sends its
link; whoever opens the link, in the app or in a browser, is following at once.
Nobody signs in. (Khatm Together, `docs/SHARED_KHATM.md`, is the other one:
there each person reads a juz of their own, in their own time.)

Decided with the owner (2026-12-31): the host can pass the turn to someone else
and take it back at any time; names are optional, and a guest follows without
one; open to everyone from the start, not admin-only.

**The app carries the verse, not the voice.** People hear the reciter in the
room or on the call they are already on. Carrying sound would need a paid
service.

## Who can do what

| | Follower | Whoever has the turn | Whoever started it (host) |
| --- | --- | --- | --- |
| Follow, see who is there, add a name, share the link | yes | yes | yes |
| Move the verse | no | yes | when it is their turn |
| Give the turn to someone | no | yes | yes |
| Take the turn back, delete the circle | no | no | yes |

**The link is the permission** to follow: the id is 20 random letters and
digits, and the server answers only to an id; it has no list of them.
`/circle/**` is served as `noindex`.

**Moving it takes a key.** The host's key, and one for each person, are 32
random characters made and kept on their own device (`QuranCircleService`).
Every change carries one, and the server compares it with the host's or with
that of whoever has the turn. It never sends a key to anyone. A new phone or
cleared data loses the key: that circle can then only be followed, and
starting another takes a few seconds.

## Passing the turn

Whoever has the turn sees **Pass the turn** in words at the end of the
reader's top bar: behind the people icon alone, testers did not find it
(owner, 2027-01-01). It asks "Who recites next?" and offers the person after
them in one tap, then everyone else.

- **The order** is by name, and round again, worked out on each phone from who
  is here; the server keeps none. So passing to the one offered each time gives
  everyone with a name a turn.
- **Guests can be given the turn.** They are "Guest 1", "Guest 2", by their
  ids, so the number is the same on every phone; a guest sees their own in the
  people sheet. It can change as guests come and go. They are offered after
  those with names, as most only follow.

## Following and reciting

- The reciter taps **Next verse**, taps any verse, or only scrolls: once the
  marked verse has left their screen and the page has rested for 1.5 seconds,
  the verse at the top is where they are.
- The circle goes juz by juz or surah by surah. As the reciter goes on to the
  next, everyone's page is swapped for it.
- Each reader keeps their own script, font, text size and translation. The
  screen stays on while a circle is open. Verses followed count in the
  reader's own reading totals, as fast as they could have been read.
- **A dropped connection** shows after 5 seconds, since most come straight
  back: "No connection" on the phone that lost it, "Waiting for Ahmed" on the
  others when it is the reciter's. What a reciter passes meanwhile stays on
  their own page and goes out as one move when they are back.
- **Leaving.** The host leaving stops the recitation for now; someone else with
  the turn gives it back to the host. The link and the verse stay for the next
  evening.

## Where it is kept, and what it costs

On Cloudflare, in a Worker of its own (`shia-companion-circles`), so that
nothing here can take the website down. Each circle is a **Durable Object**: a
small server with its own storage, which every phone in the circle has a
WebSocket to. It sleeps between verses, connections kept, and costs nothing
while it does.

Decided with the owner (2026-12-31), who wants no surprise bills from Google
and may leave its billing plan. Firestore bills a read for every follower at
every verse, about 6,000 for a juz with 30 people. The Realtime Database, which
this was first built on, bills by size, and without billing allows only 100
people connected at once. Cloudflare charges nothing for what it sends, and
its free plan stops rather than bills.

A circle of 30 people reading a juz (about 200 verses):

| Free each day | One circle uses | Circles a day |
| --- | --- | --- |
| 100,000 requests | about 45: 32 to connect, and 1 for every 20 messages sent to the server | about 2,200 |
| 100,000 rows written | about 25 | about 4,000 |

These are worked out from Cloudflare's prices, not measured. Phones that
reconnect add a request each. The 100,000 requests to Workers are shared with
the account's other Workers, the website's included. Past a limit, circles stop
working until midnight UTC; the paid plan, $5 a month, includes a million
requests a month to Durable Objects and ten million to Workers.

What keeps it that small, and should stay so:

- **A move is stored once in ten**, and whenever anything else changes or the
  phone that made it goes. Everyone is still sent every move at once. Until it
  is stored, the last one is attached to the reciter's connection, which
  outlives the object's sleep.
- **No timers on the server**: one would keep it awake, which is billed by the
  second. It learns that a reciter's phone has gone silent when a follower who
  has heard nothing for about a minute asks (`check`), and tells everyone.
- **A phone pings only after 45 quiet seconds**, and Cloudflare answers without
  waking the circle.
- A run of taps goes out at most every 400 ms.
- Only the host, the reciter and an open list of people are told who comes and
  goes. The others get the number, and beyond 50 people only every tenth.
- The list of circles shows them as last seen and asks the server nothing.

**If the server restarts**, it may have lost up to nine moves. Each move has a
number (`v`), so a phone knows an older place when it is told one and stays
where it is, and the reciter's sends theirs again as soon as it is back.

## What is said

`cloudflare/circles/worker.js` begins with the messages. The circle's fields:
`name`; `host` and `by`, the ids of who started it and who has the turn; `who`,
the reciter's name; `p`, the place, `2:255/3` juz by juz or `2:255` surah by
surah; `on`, whether someone is reciting; `v`, the number of the last move;
`n`, how many are there; `here`, whether the reciter is.

Stored are the circle and the keys of its host and its reciter. The names of
the others are only with their connections, and go with them. A circle nobody
has changed for 180 days deletes itself.

## Where things are

| Piece | Where |
| --- | --- |
| The circle and its place | `lib/models/quran_circle.dart` |
| The connection to the server | `lib/services/quran_circle_remote.dart` |
| The server, its configuration and its tests | `cloudflare/circles/` |
| What this device keeps, and one open circle (`QuranCircleSession`) | `lib/services/quran_circle_service.dart` |
| Pages, the capsule's bar and the sheets | `lib/pages/quran/quran_circle*.dart` |
| The reader's side of it | `circle` in `lib/pages/zikr/zikr_page.dart` |
| Links, `/circle` and `/circle/<id>` | `lib/utils/deep_links.dart` |

It is reached from All features, the Quran screen's row and the links.

Test the server with `cd cloudflare/circles && npm install && npm test`, after
touching it or what the app sends (`circles.yml` does so on a pull request). To
run the app against a server on this computer, `npx wrangler dev` there and
`--dart-define=QURAN_CIRCLES_URL=ws://localhost:8787`.

An app already installed goes on talking to the newest server, so a change to
the messages has to keep working for the apps that are out.

## Shipping it

1. Done (2026-12-31): the server is deployed. From now on `web-release.yml`
   deploys it with each web release; by hand it is
   `cd cloudflare/circles && npx wrangler login && npx wrangler deploy`.
2. Done (2026-12-31): its custom domain, `circles.shiacompanion.app`, the only
   address the app knows, added with `wrangler deploy --domain`. It is not in
   `wrangler.jsonc`, and a deploy without it keeps it.
   `curl -i https://circles.shiacompanion.app/x` answers 426.
3. Deploy the web app with or before the store releases: it is what opens a
   link for anyone without the latest app.
4. Try it on two phones and a browser: follow a page of verses, pass the turn
   and take it back, turn the reciter's Wi-Fi off and on, lock the reciter's
   phone, switch to WhatsApp and back.
5. A What's new entry with the release, and the stores' privacy forms: a name
   the user types, not linked to them, for app functionality.
6. After the first busy evening, look at the Worker's Durable Objects metrics
   in Cloudflare against the figures above.

## Ideas for later

- "I'd like to recite": a guest asks for the turn.
- A reminder for a circle that meets every week.
- A large view for a television or projector at a center.
- Following by ear: the app's own listening, if the reciter turns it on, moving
  the verse for them.
- A picture and title for the link in WhatsApp.
