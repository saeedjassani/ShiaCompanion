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
digits, and the rules allow reading a circle by its id but never listing them.
`/circle/**` is served as `noindex`.

**Moving it takes a key.** The host's key, and one for each person, are 32
random characters made and kept on their own device (`QuranCircleService`). A
change writes the key to `quran_circle_keys/{id}/proof`, with the server's
time, in the same update; nobody can read that node, and the rules compare the
key with the host's or with that of whoever has the turn. The time has to be
the moment of the write, so an earlier proof cannot be used again. A new phone
or cleared data loses the key: that circle can then only be followed, and
starting another takes a few seconds.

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

The Realtime Database, not Firestore. Firestore bills one read per follower
per verse: a juz of about 200 verses with 30 followers is 6,000 reads, so eight
such circles would use up the day's 50,000 free reads, which the rest of the
app needs too. The Realtime Database bills what is sent, and a verse is little.

Measured on the emulator (2026-12-31): 86 bytes a verse for each follower,
about 120 with the connection's own overhead, and about 4 KB to join.

| | |
| --- | --- |
| A juz with 30 followers | about 1 MB |
| Free each month on the Blaze plan | 10 GB sent, about 360 MB a day |
| Circles of 30 reading a juz, free each day | about 350 |
| After that | $1 a GB, about 1,000 such circles |
| At once | 200,000 connections (the free Spark plan allows only 100) |

What keeps it that small, and should stay so:

- the circle's fields have short names, and a move changes only `p`;
- a run of taps goes out at most every 400 ms;
- only the host, the reciter and an open list of people watch who is there: in
  a circle of 100, each arrival would otherwise go to all 100. The others get
  the number from `n`, which goes with a verse;
- the list of circles shows them as last seen and asks the server nothing.

## The data

| Node | Read by | |
| --- | --- | --- |
| `quran_circles/{id}` | anyone with the id | `name`; `host` and `by`, the ids of who started it and who has the turn; `who`, the reciter's name; `p`, the place, `2:255/3` juz by juz or `2:255` surah by surah; `on`, whether someone is reciting; `n`, how many are there |
| `quran_circle_people/{id}/{person}` | anyone with the id | The person's name, empty for a guest. The server removes it when their connection drops |
| `quran_circle_keys/{id}` | nobody | `host`, `people/{person}`, `proof` |

A circle nobody has changed for 180 days is deleted (`pruneQuranCircles`).

## Where things are

| Piece | Where |
| --- | --- |
| The circle and its place | `lib/models/quran_circle.dart` |
| The database | `lib/services/quran_circle_remote.dart` |
| What this device keeps, and one open circle (`QuranCircleSession`) | `lib/services/quran_circle_service.dart` |
| Pages, the capsule's bar and the sheets | `lib/pages/quran/quran_circle*.dart` |
| The reader's side of it | `circle` in `lib/pages/zikr/zikr_page.dart` |
| Links, `/circle` and `/circle/<id>` | `lib/utils/deep_links.dart` |
| Rules, and their tests on the emulator | `database.rules.json`, `scripts/firestore_rules/quran_circle.test.js` |
| Deleting old circles | `pruneQuranCircles` in `functions/src/index.ts` |

It is reached from All features, the Quran screen's row and the links.

Test the rules with `cd scripts/firestore_rules && npm install && npm test`
(needs Java) after touching them or what the app writes. Move `node_modules`
away afterwards, or `flutter analyze` reads it too.

## Shipping it

1. Deploy the rules (`firebase deploy --only database`) and the function
   (`--only functions:pruneQuranCircles`) **before** the app or the web reaches
   anyone. `rules-deployed.yml` watches only Firestore's rules, so nothing
   goes red if this is forgotten.
2. Deploy the web app with or before the store releases: it is what opens a
   link for anyone without the latest app.
3. Try it on two phones and a browser: follow a page of verses, pass the turn
   and take it back, turn the reciter's Wi-Fi off and on, lock the reciter's
   phone.
4. A What's new entry with the release, and the stores' privacy forms: a name
   the user types, not linked to them, for app functionality.
5. After the first busy evening, look at the Realtime Database's usage in the
   Firebase console against the figures above.

## Ideas for later

- "I'd like to recite": a guest asks for the turn.
- A reminder for a circle that meets every week.
- A large view for a television or projector at a center.
- Following by ear: the app's own listening, if the reciter turns it on, moving
  the verse for them.
- A picture and title for the link in WhatsApp.
