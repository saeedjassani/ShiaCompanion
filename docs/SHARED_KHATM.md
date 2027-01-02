# Gift a Khatm (shared khatm)

A khatm several people read, each taking a juz, to gift it to someone who has
died or to the Masumeen. One person starts it and sends its link to the group. Whoever opens the link, in the app or in a
browser, takes a juz, reads it in the app's own reader and ticks it. Nobody
signs in.

Named **Gift a Khatm** (owner, 2027-01-01): a khatm shared out like this is
read to be gifted, to a marhum or to the Masumeen, so the form asks whom it is
for first. In Ramazan people gather round one reciter, which is Quran Circle.
It was "Khatm Together", which analytics and the code still call it. Urdu and
Roman Urdu say "Khatm hadiya karein", and Gujarati the same: not "ka hadiya", which can read as the
price of a Quran or a fee for reciting, and nothing longer, as All features
shrinks a name to one line.

Decided with the owner (2026-12-27): one person may take several juz but a
juz is not split; everyone with the link sees the names; open to everyone from
the start, not admin-only.

## Who can do what

| | Anyone with the link | Whoever started it |
| --- | --- | --- |
| See it; take, tick, free a juz | yes | yes |
| Rename, change dedication or date | no | yes |
| Start another round, delete | no | yes |

**The link is the permission.** The khatm's id is a random 20-character
Firestore id, and `firestore.rules` allows reading one by id but never listing
them. This is the same trust as the list a group already passes round and
edits on WhatsApp. `firebase.json` serves `/khatm/**` as `noindex`, so that a
link posted on a public page does not put its names in a search engine.

**Why anyone may tick or free any juz.** Many readers open the link in a
phone's browser, where Safari clears a site's storage after about a week, and
relatives tick for elders with no phone. If only the taker could tick, those
juz would stay stuck. Taking off someone else's name asks first.

**Why there is no sign-in, not even an anonymous one.** About a hundred places
in the app take `currentUser != null` to mean a real account; an anonymous
user would start syncing and show as signed in.

**The organizer's key** is 32 random characters made when the khatm is
started, kept only on that device (`SharedKhatmService`). The khatm stores its
SHA-256. A rename, new round or delete writes the key to
`shared_khatms/{id}/organizer/proof` in the same transaction, which nobody can
read, and the rules compare its hash. Clearing the app's data, or moving to a
new phone, loses it: the khatm goes on working but can no longer be renamed
or deleted from there.

## The document

`shared_khatms/{id}`:

| Field | |
| --- | --- |
| `name`, `dedication`, `finishBy` | What the form asks; the last is a day, `2027-03-08`, or empty |
| `round` | 1, then one more each time it is started over |
| `juz` | `{'7': {name, claim, done}}`; a juz that is not there is open |
| `last` | The juz the last write changed, which is how the rules check that a write changes only one |
| `organizerKeyHash` | SHA-256 of the organizer's key, lower-case hex |
| `createdAt`, `updatedAt` | Server times |

`claim` is a random id for one taking of a juz. The device that took it keeps
the id, which is how it knows the juz as its reader's own, and a tick or a
give-back names it, so that neither lands on a juz that has since changed
hands. Changes are transactions: when two people tap the same juz, the second
is told who has it.

## What it costs

Firestore's free quota is 50,000 reads and 20,000 writes a day. A change is
one read and one write, plus a read for everyone else with the page open;
opening a page is a read. On launch, Home asks only about khatms in which the
reader has a juz still to read, and none twice within ten minutes. Estimated:
about 60 writes and 600-900 reads a month for a khatm of 30 people, most of
the reads on its first evening and while juz are unread.

## Where things are

| Piece | Where |
| --- | --- |
| Models, and how much of a juz has been read since it was taken | `lib/models/shared_khatm.dart` |
| Firestore | `lib/services/shared_khatm_remote.dart` |
| What this device keeps: khatms joined, claims, name, key | `lib/services/shared_khatm_service.dart` |
| Pages and sheets | `lib/pages/quran/shared_khatm*.dart` |
| Links, `/khatm` and `/khatm/<id>` | `lib/utils/deep_links.dart` |
| Rules, and their tests on the emulator | `firestore.rules`, `scripts/firestore_rules/` |
| Deleting khatms untouched for 180 days | `pruneSharedKhatms` in `functions/src/index.ts` |

It is reached from All features, Home's Continue (a juz taken and not
finished) and the links. It has no row on the Quran screen: All features is
enough (owner, 2027-01-01).

Test the rules with `cd scripts/firestore_rules && npm install && npm test`
(needs Java). Do so after touching `shared_khatms` in the rules or what the
app writes there: a mistake shows up only as "couldn't connect" in the app.
Move `node_modules` away afterwards, or `flutter analyze` reads it too.

## Shipping it

1. Deploy the rules (`firebase deploy --only firestore:rules`) and the
   function (`--only functions:pruneSharedKhatms`) **before** the app or the
   web reaches anyone.
2. Deploy the web app together with or before the store releases: it is what
   opens a link for anyone without the app. An installed app older than this
   feature catches the link and only opens Home, which is why the message
   asks for the latest app or a browser.
3. Store privacy forms: a name the user types, not linked to them, for app
   functionality. The privacy policy (`web/privacy.html`) already says so.
4. A What's new entry with the release.
5. Try it on two phones and a browser: start one, open the link on the other,
   take the same juz on both at once.

## Ideas for later

- Keep the organizer's key and the khatms joined in the account of someone
  signed in, so that they follow to a new phone.
- A reminder for a juz taken and not read as the finishing day nears.
- A picture and title for the link in WhatsApp (needs a rendered page, as
  zikr links have).
- A khatm split into hizb or pages, for a large group reading in one sitting.
