# Restoring missing zikrs from history

Context: 501 zikr UIDs once had real titles (some had real content) in this
app's history and no longer exist in `assets/zikr.json`. They were purged in
commit `8c5f825` ("fix bugs, normalize data, regen offline zikr") when the
corpus was rebuilt from a flat 943-entry placeholder-title index down to
~339 real entries. Old favorites can still reference these UIDs, which
produces "Unable to open this dua." — see the `fav-migration-missing-zikrs`
memory note for the bug-report side of this.

This doc is the restoration process for bringing an individual UID back with
real, correctly-formatted content — not just a title.

## Resume here (status as of 2026-12-23: nothing left to restore)

**Done:** every favorited missing uid (the eight passes below). Of the 209
*unfavorited* missing uids listed in
[unfavorited_missing_zikrs.json](unfavorited_missing_zikrs.json), 7 are
old menu nodes (skip), 128 are retired, 70 are restored (F16-F65,
E131-E136, P1; and for the Ziyarat Guide, 2026-11-09: AE3, AE17, AM3,
AP8, AQ2 as tabbed shrine entries, with AE4-AE8, AE16, AM2, AP9, AP11,
AP13, AQ1, AQ3, AQ4 retired into them; 2026-11-15, Najaf and Kufa: AK4,
AK17, AK19, with AK1, AK18 retired into them, AI13/AI14 into the
completed G60/G61, AI17 into AI16; 2026-11-16, Mada'in: AJ3, with AJ1 and
AJ4 retired into AJ2's merits; 2026-11-19, Samarra: AL8, AL9, with AL4
retired into AL5, AL2/AL3/AL10 into AL1's merits and AL16 into AL11's;
Kazimayn: AH3 retired into AH2's second tab, AH1/AH11 into AH9's merits;
2026-11-22, Karbala: AG21, G31, with AG15 retired into AG14, AG20 into
AG1 and B5 into B6's first tab; 2026-11-23, Baghdad: AM4 retired into
AM3's merits, AM1 dropped with no redirect; Madinah: AP5 and AP12, with
AP6/AP7 retired into AP5's tabs, AP14 into AP12, AP1/AP3 into the merits
of AP2, AP4 and AP8, AP10 dropped; 2026-11-26, Makkah: AQ6 and AQ7 are new
uids, not on the list - see `docs/ZIYARAT_GUIDE.md`; Iran: AE14 and G28
retired into G78's merits, AE18 into AE17's; Mashhad: AE2, AE9-AE13
retired into AE3's merits; 2026-11-27, travel: B1, Mafatih's etiquette of
travel in three tabs, with B2 and AE1 retired into it; 2026-12-22,
taweez: I42, I45, I46, I48, I50, I59, I71, I73, I84, I89, I91, with I40 and
I47 retired into I46, I79 into I78, I90 into I89, I92/I93 into I91 and I95
into I62 - see "I40-I95" below; and funeral rites and aqiqah: I114, Mafatih's
chapter on death in eight tabs, with I116-I118 and I120-I126 retired into it,
I102 with I103, and I113 into E81's merits; and the calendar pages: AA24,
AA36, AA41, AA42, AA44, AA45, AD1, AD5, S3, S6, T1, T3, U1, X12, X17, with S2,
S4, S8, X16 and AC8 retired into their neighbours).
**4 remain, left out on purpose** (`I49`, `I100`, `I101`, `I107`; see batch 1),
each still marked `has-arabic`/`prose-only` in that JSON. When a batch
ships, set its uids' `kind` to `restored`/`retired` there and recount
`counts`.

**The batches, in the order agreed with the repo owner** (ziyarat last):

1. **Taweez / medicine / funeral rites** - done on 2026-12-22, all but `I49`
   (its sources disagree, see below) and `I100`, `I101` and `I107`, looked at
   and left: a folk remedy of camel's urine, a story and a doctrinal note,
   with nothing to recite. When comparing later batches (Step 1.5), `I27`
   turned out to be `I24`'s tab, and the `I` series has several more
   compilations (`I9`, `I14`, `I17`, `I24`).
2. **Calendar pages** - done 2026-12-22. Restored: Ramadan `AA24 AA36 AA41
   AA42 AA44 AA45`, Shawwal `AD1 AD5`, Safar `S3 S6`, Rabi `T1 T3 U1`,
   Rajab `X12 X17`. Retired, as pages that only report what happened that
   day: `S2` into S3's merits, `S4 S8` into S6's, `AC8` into AC5's, `X16`
   into X17's. X17 is the Kaf'ami dua X18's merits mention; they link.
3. **Odds and ends** - done 2026-12-22. Restored: `E98` (circumcision),
   `E145` (release from prison) and `G32` (ziyarat on another's behalf), read
   against Bihar al-Anwar, which quotes E145 from Muhaj al-Da'awat and G32
   from Tahdhib al-Ahkam. Its E98 differs in a few words (لِاَمْرٍ ... مِنَّا,
   فَاَذَقْتَهٗ); ours keeps Mafatih's, from our history. In G32 tab 2, two
   words follow Bihar (بِاَوْلِيَاۤئِكَ, عَلَيْهِ), as our old English did, over the
   old Arabic (بِاَوْلِيَاۤئِهِ, عَلَيْهِمْ). Retired, as pages that only
   point elsewhere: `G25` into X4 and `G27` into G12. `AI17`'s
   Masjid Sa'sa'ah section is in AI16's merits (checked 2026-12-23).
   (`B5`, `G31` and `AG15` were done in the Karbala batch, 2026-11-22;
   `B1`/`B2` with `AE1` on 2026-11-27.)
4. **Ziyarat sections, last** - done; the last eight uids, prose with nothing
   to recite, were retired on 2026-12-23: `AG7` into AG8, `AG16 AG17` into
   AG14, `AI1 AI2` into AI3 (whose merits now open with the mosque's), `AK2
   AK3` into AK5, `AK16` into AC18. The sections: Mashhad/Qom `AE*`, Karbala `AG*`, Najaf
   `AK*`, Samarra `AL*`, Kazimayn `AH*`, Kufa `AI*`, Mada'in `AJ*`, Baghdad
   `AM*`, Madinah `AP*`, Uhud `AQ*`. The owner wants these **checked against
   online sources**, not just restored from history, and laid out like the
   newer "All Forms" entries (one tabbed entry per shrine, e.g. `AG8`,
   `AK5`, `AI3`) rather than one uid per page.

**How a batch goes** (each step is detailed further down):

1. `git fetch --unshallow` if the clone is shallow - otherwise the missing-uid
   union from git history silently comes back empty.
2. Read each uid's `assets/items/<uid>` history (Step 1) and check for
   duplicates of live entries **and their tabs** (Step 1.5). Match on the
   *English* as well as the Arabic: live copies are often re-spelled, and an
   Arabic-only match missed most of the 32 duplicates found on 2026-10-03.
3. Look for an online copy. Best source so far is duas.org's JSON store:
   `python3 scripts/zikr_arabic/duas_org.py search <words>`, then
   `blocks <page-id>`, then `draft <page-id> <block[,block]> --history
   <uid>`. That prints Arabic (hamza vowels restored from our history where
   the words align) / house-style transliteration / English. The older
   duas.org `*.htm` and `mobile/*.html` pages are Word exports with mojibake
   and a private-use hamza glyph (`U+E832` = hamza+fatha, `U+E835` = +damma,
   `U+E834` = +sukun) - usable, but map those back. al-islam.org refuses
   automated fetches.
4. Write `assets/zikr/<uid>` (`title`, `data`, optional `merits`/`tabs`) and
   the `assets/zikr.json` entry (title per CLAUDE.md conventions; slug from
   the *old* title so old links keep working).
5. Arabic pipeline (`zikr-arabic` skill): `backup.js`, `normalize.py`,
   `join_wa.py`, then `batch.py plan` + `apply_patch.js` for ṣilah. After it:
   strip ṣilah marks from plural pronouns (`هٗمْ` -> `هُمْ`) and from a hā
   before hamzat al-waṣl, and rewrite `الَارْض`-style article damage (see the
   P1 notes below). Do not run `batch.py plan` on an existing *imported*
   entry you only patched - it restyles the whole file.
6. Regenerate every transliteration line from the final Arabic with
   `scripts/zikr_arabic/translit.py`, then **read every line against the
   Arabic** - it is a drafting aid (`--check` scores it against hand-written
   lines), and the read is what catches source typos.
7. Validate: each Arabic line followed by an ALL-CAPS line and an English
   line; no English line repeated across unrelated duas (placeholder smell);
   `python3 scripts/zikr_arabic/audit.py <uids>` clean on INV-2/INV-3;
   `python3 -I scripts/zikr_arabic/source_check.py . snapshot`, then
   `. <uids>` (every `+` flag a fix you can cite), then `. baseline`;
   `flutter test`.
8. Duplicates go in `lib/data/retired_zikr_redirects.dart` (with `tabIndex`
   when the content is one tab of the target); check every target and tab
   index exists.

**Left for a human reviewer** (not blocking, but nobody has checked these):
- **I40-I95 (2026-12-22).** Our history had no English or transliteration
  for these, so all of it is new. Checked against the Urdu Mafatih
  (mafatih.duas.co), al-Kafi vol. 2 (thaqalayn.net 2/60/4-5, 2/60/32-34 for
  I71 and I73; 3/13/7-21 for I89 and I91) and the narrations quoted on
  almerja.com (I42, I45, I46, I48, I50). Quranic lines are the app's own
  Quran. To look at:
  - words taken from those sources over our history: I71 مَوْلَاهُ (had
    مَوْلَيَاهُ), I73 مَقْدِرَةً (had مَقْدُوْرَةً), I50 شَدَدْتُ (had نَدَدْتُ) and
    the dysentery dua's dropped "اَللّٰهُمَّ اِنِّيْ اَعُوْذُ بِكَ اَنْ اَتَّكِلَ
    عَلٰى مَا لَا حَمْدَ لِيْ فِيْهِ", I48 الطَّلْقُ (had الطِّلْقُ), I84 افْتِنَانِ
    (had افْتِتَانِ), al-Tawhid in I45, al-Falaq and al-Nas in I42, and I42
    مَا يَخَافُ وَيَحْذَرُ (had the passive; the Urdu Mafatih and alseraj.net
    are active);
  - readings kept from our history where a source differs: I50 شَرَكِهٖ (Urdu: شِرْكِهٖ), I84 فَرَحٌ
    (so the Urdu; a copy of Bihar 82:214 has فرج), I71 تُعْيِيْنِيْ (al-Kafi: تَعْنِينِي);
  - left out: hair-removing powder on warts (I46), writing a non-Muslim's
    name under the fever amulet (I50), and I50's first dua for leprosy (the
    only copy found drops words from it; al-Kafi's dua, E59, is linked);
  - **I49 (bewitchery) is not restored.** Our history has it for a man
    bewitched into marrying, the Urdu Mafatih for a man unable to be with
    his wife, with 48:1-2 and al-Nasr before our verses and 30:21 misquoted;
  - I59: the harmal hadith's words on treating oneself with its seeds are left
    out on purpose, since the seeds are toxic.
  - I59: 3:83 is recited aloud with the right hand on the crown of the head,
    as in Bihar 47:311 and 60:74 ("برفيع صوتك"); our history's "lowest tone"
    was a mistranslation. The birds and kids kept at home are Bihar 60:74's
    (Qurb al-Isnad);
  - I89: "واعقد بيدك اليسرى ثم لا تفارقها" (al-Kafi 3/13/20) is given as
    keeping the left hand's fingers closed, as the Baqiyat explains it; its
    other reading, reciting until one leaves, is in the merits.
- English written fresh because the source had none: the recited lines of
  F36, F37, F42, F61, F63, F65, and the Imam al-Mahdi tab of P1.
- All transliteration added since 2026-10-03 is machine-drafted then
  hand-read, not native-speaker reviewed. F16-F25's lines were hand-written
  before `translit.py` existed and differ from it in places
  (`ALLADHEES TAJABTA` vs the rule's `ALLADHIS TAJABTA`, mid-line pausal
  endings); regenerating them with the tool would make them consistent.
- F17: duas.org says Imam Husayn's prayer repeats al-Fatihah and al-Tawhid
  fifty times per unit; our history and the Arabic wikishia summary say
  twenty-five, which is what ships.
- E132, E133, E135 rest on our history alone (no reachable online copy).
- I114 (funeral rites) and I102 (aqiqah), 2026-12-22, checked against the
  Urdu Mafatih (mafatih.duas.co: `muhtazar`, `ghusl-kafan`, `wasiyyat`,
  `namaz-janaza`, `tashee-janaza`, `burial`, `talqeen`, `aqeeqa`) and the
  Arabic one on alseraj.net. The English is adapted from duas.org's
  `death.htm` or written fresh. To look at:
  - *Talqeen for a Woman* is not in Mafatih, but every feminine form in it is
    printed in the English *Islamic Laws* on sistani.org (book 48, ruling
    617, checked 2026-12-22), including where two booklets on duas.org have
    misprints. That edition differs from Mafatih's text for both sexes: the
    opening line said three times, وَلَا تَحْزَنْ after فَلَا تَخَفْ, and a
    shorter answer. The tab keeps Mafatih's wording.
  - alseraj.net has عَرَّفَ اللّٰهُ بَيْنَنَا وَبَيْنَكَ وَبَيْنَ اَوْلِيَاۤئِكَ; the
    Urdu Mafatih, duas.org and sistani.org have it without بَيْنَنَا, as shipped.
  - The old text said the shroud is written on with "asba', the soil of a
    certain mountain"; the Arabic is «أو بالإصبع», "or with the finger". I119
    had the same kind of slip: "rubbed dry with moss" is «ينجيه بقليل من
    الأشنان», washing the private parts with a little saltwort (fixed
    2026-12-22).
  - Short talqeen: عَلِيًّا اَمِيْرَ (duas.org, Urdu Mafatih) over the old
    اَمِيْرُ; the Imams' names, "..." in Mafatih, are duas.org's.
- `day` tags for the new F/E entries were left off on purpose (master only
  tags a few of these series, e.g. F11, E144); adding them is an editorial
  call.

## Step 0: regenerate the missing-UID list (if you don't already have it)

`scripts/query_favorited_missing_zikrs.js` does this as its first step (union
every historical `assets/zikr.json` version's keys via `git log --follow`,
subtract the current file's keys), then cross-references against Firestore
favorites — see the Prioritizing section below. 483 UIDs missing as of
2026-09-08 (501 at the original 2026-09-05 count, minus UIDs restored since).
Don't confuse this with `scripts/missing_zikrs.json` (545 entries) — that
file is `populate_missing_zikrs.js`'s diff of the old `legacy_items_index.json`
against current `zikr.json`, a different project (finding content to backfill
from duas.org from scratch).

## Step 1: check `assets/items/<uid>` in git history FIRST

Before assuming a UID needs sourcing from scratch: this app used to store each
zikr's real content in a separate file, `assets/items/<uid>` (dropped in
commit `83594d0`, "Drop orphaned assets/items/..."). Many "missing" UIDs
still have their full old content sitting in that file's git history, even
though `assets/zikr.json` only ever had a bare title for them at the end.

```bash
git log --all --diff-filter=D --format=%H -- "assets/items/<UID>" | tail -1
# then, using the commit that deleted it:
git show <that-commit>^:"assets/items/<UID>"
```

The old shape is `{ content, audio, transliteration, english }` where
`content` mixes an English intro/attribution with the Arabic (often wrapped
in `--...--`), and `english` mixes the same intro with the English
translation. `transliteration` is very often empty — that's the one field
you'll usually have to fill in yourself (Step 3).

**Do this for every UID before searching the web.** A live web search for a
"Dua for X" style placeholder title mostly turns up unrelated collection
pages; the real text was already sitting in your own git history the whole
time.

## Step 1.5: check whether it's already covered by another UID's `tabs`

Some "missing" UIDs actually already have full content shipping today — not
under their own UID, but as one of another live UID's `tabs[]` entries. e.g.
`AA6`/`AA7` ("Dua after every obligatory Prayers (2)/(3)") are `AA5`'s
`tabs[0]`/`tabs[1]` verbatim. For these, **don't create a standalone
`assets/zikr/<uid>` entry** — instead add it to
[lib/data/retired_zikr_redirects.dart](../lib/data/retired_zikr_redirects.dart),
which `ZikrPage` already consults so the UID opens the right tab of its
owner. That map currently covers 10 UIDs (`D11`→`D12` full duplicate, plus 9
tab-covered ones); check it — and check for new candidates — before doing any
restoration work on a UID.

The tempting shortcut — compare a chunk of the UID's own historic Arabic
against every live `tabs[]` entry's Arabic, look for a substring match — is
**unreliable on its own** and produces real false positives: many
completely different narrations quote the exact same short classical
formula (e.g. "Laa hawla wa laa quwwata..." or "Ya Fattah" recited 70x)
as their punchline, so an Arabic-substring match only proves two entries
share a common quoted phrase, not that they're the same entry. Concretely,
this false-flagged `E152` (the Sultanabadi dream story) against `I17`'s
tab about a totally different beggar-and-the-Prophet story, `E47` against
an unrelated `I14` tab, and half a dozen others — all because both texts
happened to end with the same well-worn hadith formula. It also missed a
real match (`AA7`) that a looser/different anchor length would have
caught. **Always eyeball the candidate's full old content against the
tab's full content side by side** (first ~200 chars of each is normally
enough to tell) before trusting an automated match — don't skip a UID on
substring-match evidence alone.

## Step 2: split into today's three-line `data` format

Today's format (see any file in `assets/zikr/`) is a single `data` string:
one verse/phrase per **three** `\n`-joined lines — Arabic, transliteration,
translation, repeated. Narrative/attribution text that isn't being recited
goes in a separate `merits` field instead (see `assets/zikr/E2` for the
pattern of narrative-in-merits + recitation-only in data).

Segment the old `content`/`english` prose into phrase-sized chunks. Natural
break points: sentence-ending punctuation in the English, and matching
particle boundaries in the Arabic (وَ .../يَا ... clauses are usually one
phrase each). If the dua quotes a Qur'an surah verbatim (common — e.g. an
embedded Surah al-Ikhlas), grep the existing corpus for that surah's own
`assets/zikr/<uid>` file and reuse its Arabic + transliteration verbatim
instead of re-transcribing — cheaper and guarantees consistency.

## Step 3: sourcing a missing transliteration

If `transliteration` was empty in the old item (the common case):

1. Search for the dua by its distinctive Arabic incipit or by its narrator
   (e.g. "Kaf'ami", "Baladul Ameen") plus "transliteration" or "duas.org".
2. **Don't trust a found page's Arabic without checking it against your own
   historic Arabic first.** Old Islamic sites built from legacy
   font-to-Unicode conversions (Word "Save as Web Page" exports especially)
   routinely drop word-initial hamzas (أ) or mangle Latin macron characters
   into mojibake (`ï¿½`). Pull the raw HTML (`curl`, decode with the page's
   declared charset — check `<meta charset=...>`, often `windows-1252`) and
   extract the actual triplet table cells (`class="a"` / `class="Trans"` /
   plain English cell was the pattern on one duas.org page from 2001-era
   Word export) rather than relying on a summarized fetch, which can silently
   smooth over exactly these defects.
3. Cross-check every suspect word against the historic Arabic you already
   have from Step 1 — it's usually correct where the web source is defective,
   since it predates the encoding-loss problem.
4. If nothing usable turns up, write the transliteration yourself from the
   verified-correct Arabic, matching house style (ALL CAPS, doubled vowels
   for long vowels — `aa`/`ee`/`oo`, apostrophe for hamza/ayn, no macrons).
   Spot-check your style against a same-uid-family file already in
   `assets/zikr/` (e.g. `F2`, `A116`) rather than inventing conventions.
   Flag to whoever reviews it that this line is your own reconstruction, not
   sourced verbatim, so a native-speaker pass is worth it before it ships.

## Step 4: writing the result

`assets/zikr.json` and `assets/zikr/<uid>` are the source of truth now —
edited directly in git, committed like any other file. (This used to run
through Firestore, with a build script regenerating these two files from it
on every release; that indirection is retired — see the top of this repo's
`scripts/` history around the "remove Firestore as the zikr source of truth"
commit if you want the old process.)

Write both files by hand:

- **`assets/zikr.json`** — add `{title, slug}` under the uid. Keys are kept
  in strict lexicographic string order, so find the alphabetical insertion
  point.
- **`assets/zikr/<uid>`** — the full content file: `{title, data,
  merits}`; `merits` is optional. Write each verse as Arabic, then its
  transliteration, then its translation, one per line - the reader infers
  that layout (or Arabic/translation, for a dua with no transliteration)
  from the text, so there is no layout field to set.

Then validate (Step 5) and commit.

## Step 5: validate before moving on

```bash
node -e "JSON.parse(require('fs').readFileSync('assets/zikr.json','utf8'))"
node -e "const d=JSON.parse(require('fs').readFileSync('assets/zikr/<UID>','utf8')); console.log(d.data.split('\n').length)"
```
Line count should be a multiple of 3 (plus however many trailing plain-text
lines you appended, e.g. a closing "you may then mention your needs" note).

If you edited a zikr that already has translations (a file under
`assets/zikr_i18n/<lang>/`), its segment numbering may have shifted: run
`python3 scripts/zikr_i18n/zikr_i18n.py rebase` and commit what it
renumbers - `test/zikr_translations_test.dart` fails until you do. See
"Editing a translated zikr" in `docs/TRANSLATIONS.md`.

## Prioritizing: which missing UIDs are actually favorited by users

Not all missing UIDs are equally worth the effort. Cross-referencing against
real favorites needs live Firestore admin access (`scripts/serviceAccountKey.json`),
which a remote/cloud session usually doesn't have — so the list below is a
**committed, static snapshot** generated locally, not something you need to
re-query Firestore for. Regenerate it with:

```bash
node scripts/query_favorited_missing_zikrs.js
```

which also writes the full machine-readable version (all 274 favorited UIDs,
including the 10 already retired via `retiredZikrRedirects` — see Step 1.5)
to [scripts/favorited_missing_zikrs.json](favorited_missing_zikrs.json).

**Progress:** the top 20 rows by distinct users (E92 through AA29, i.e. down
through and including the two 7-user rows) were restored on 2026-09-09 - all
19 as standalone `assets/zikr/<uid>` entries except E53, which turned out to
duplicate the already-live E38 (see `retiredZikrRedirects`) and was retired
there instead per Step 1.5.

A second batch of 20 (E113 through I72, i.e. down through and including the
6-user rows and twelve of the fourteen 5-user rows - all but Z10 and Z15,
picked up below) was restored the same day, all as standalone
`assets/zikr/<uid>` entries - no further duplicates found in this batch.
AA19 was the largest item so far (a ten-part/hundred-phrase tasbih litany
plus several salawat and duas for every day of Ramadan); its captured
record opens mid-list at "Second" with no "First" surviving in history, the
same situation as AA15 and AA34, so the orphaned ordinal labels were dropped
per that precedent.

After that, rather than continuing strictly by rank, a "low hanging fruit"
pass picked off three self-contained, uniform clusters scattered through
the remaining rows (all restored 2026-09-09):
- **Z6, Z9-Z31** (24 UIDs, including the previously-skipped Z10 and Z15):
  the rest of the daily Ramadan duas. These already carried complete
  transliteration/english in history (matching the convention the live
  Z1/Z7/Z8 use, not the house style used elsewhere), so almost no authoring
  was needed.
- **E116, E117, E119-E125** (9 UIDs): the individual Imam-supplication set
  (Hasan through al-'Askari; Ali/Baqir/Mahdi were already covered). E118
  ("Zayn al-'Abidin's") turned out to duplicate F11's "Special Namaz" tab
  word-for-word and was retired there instead (`retiredZikrRedirects`).
- **E66-E75, E78** (11 UIDs): the twelve-hours-of-the-day tawassul duas
  (hours 1-9 and 12; hours 10-11 are missing but unfavorited, so stayed
  out of scope).

That's 44 more UIDs (43 standalone + 1 retired) beyond the first two
batches - the entire 5-user tier is now done.

A fourth pass (also 2026-09-09) restored 15 more short-to-moderate UIDs
from the 4-user tier - AA17, AA30, E65, E88, E105, E109, F8, F45, F48,
F56, I13, I31, I57, I61, I99 - plus one retirement: E148 ("Thanksgiving
Prostration") turned out to duplicate content already live across I19 and
I20 and was retired to I19. I57 linked to the already-restored I58 instead
of repeating Ayah al-Sakhkhara, and AA30's third item linked to AA19's
already-restored "Ya dhal-ladhi kana qabla kulli shay" dua rather than
repeating it - both per Step 1.5.

Across the four passes, 90 UIDs remain unrestored in the 2+-favorite
table (starting at **E114**, still in the 4-user tier - E67 and E117,
also 4-user, were already covered by the hours-of-the-day and per-Imam
clusters), plus the 72-UID single-favorite tail in
favorited_missing_zikrs.json untouched. What's left is more
heterogeneous and, in several cases (E102, E103, E112, E90, G10, G24, G30,
G74, the remaining AA-series Ramadan-night compilations), considerably
longer than anything above - pick up at E114 for the next pass.

A fifth pass (2026-09-14) restored the top five rows of what was left -
**E114, E40, F39, G14, I64** (the 7-user tier) - all as standalone
`assets/zikr/<uid>` entries, no duplicates of live `tabs[]` content found for
any of them (checked per Step 1.5, including the stock ziyarah-greeting
formula in G14 that also appears in the unrelated Day-of-Arafah ziyarat
G75/AC4 - a shared stock phrase, not a shared entry). All five had full old
content in `assets/items/<uid>` history; only G14 needed a `merits` field
(the multi-paragraph hadith preamble on the virtues of visiting Imam Husayn
at the Qadr Nights, ahead of the four ziyarah passages themselves in `data`).
None had a usable historic transliteration, so all of it was authored fresh
in this pass, matching the house style spot-checked against F45/G76/I60/E94
(not F2/A4's older Indo-Pak convention, which predates the house style and is
preserved as-is only where it already existed) - flagged here for a
native-speaker review pass rather than trusted as verbatim-sourced. Also ran
`scripts/zikr_arabic/normalize.py` and `silah.py` (see the `zikr-arabic`
skill) against the five new entries before finishing: normalize.py found no
non-canonical codepoints, and silah.py's first pass caught 18 missing
ṣilah al-hā' marks across four of the five entries (all fixed; a second pass
came back clean, and `zikr_arabic/audit.py`'s per-font check passed for all
five with no INV-2 glyph gaps).

AA18 (the 6-user-tier "Aamal & Duas for the days of Ramadhan") was skipped
this pass - its `assets/items/AA18` history is ~34KB, in the same
considerably-longer-than-usual bracket as the UIDs called out above.

85 UIDs now remain unrestored in the 2+-favorite table (88 rows still
missing from `assets/zikr.json`, of which 3 - E53, E118, E148 - are retired
via `retiredZikrRedirects` rather than needing standalone restoration), plus
the untouched single-favorite tail - pick up at **AA18** (or skip straight to
**E102**, the next short-to-moderate row) for the next pass.

A sixth pass (also 2026-09-14) restored 50 more UIDs in one go - rather than
working strictly by rank, this pass swept the **shortest remaining
`assets/items/<uid>` histories first** (roughly 300 bytes to 4.7KB), skipping
past the still-untouched 4-user tier's longer rows (E102, E103, E112, E90,
G10 among them) and AA18 in favor of tractable ones further down the table:
**F54, E51, I39, I94, E150, I110, F60, I88, E97, I56, E111, AA39, E83, F40,
AA25, F49, I58, I18, F58, X11, A2, I53, F47, I44, F44, I68, E147, AA26, E110,
I66, A3, Y1, E95, I78, AA35, E104, E100, E99, I111, E149, I10, Y10, F34,
I115, I30, F55, I65, AA33, I54, C16** - all restored as standalone
`assets/zikr/<uid>` entries, none of them (this time) needing a `merits`
field. I58 ("Ayah Al Sakharah") was a priority pickup regardless of size:
I57 (restored in the fourth pass) already carries a dangling
`[Ayah al-Sakhkhara](I58)` link waiting for this UID to exist. (A2, A3, I10,
I18, E99 and E40 were part of this original 50 - see the 2026-09-17
correction below for why they didn't make it into the final PR.)

Four originally-picked candidates from this size tier turned out to be
unrestorable or duplicates and were swapped out (per Step 1.5 and the
"dangling promise" pattern the `zikr-arabic` skill documents for imports -
the same defect turns out to also appear in a few of this native-authored
corpus's own historic entries): **Y12** and **Y8** had no dua text at all in
history (an attribution/cross-reference setup with nothing following it -
Y8 just points back at Rajab's already-covered White Nights prayers), **I86**
promised "ten supplicatory prayers" and delivered none, and **I15** turned
out to be a genuine Step-1.5 duplicate - its entire "Twelfth" through
"Sixteenth" content is already live word-for-word inside **I14**
("General Ta'qeebaat-2"), under I14's own inline heading "Virtues of the
'Effective Veneration'" (I15's exact title) - retired to I14 via
`retiredZikrRedirects` instead of restored standalone. They were replaced
with the next four rows by size: I65, AA33, I54, C16.

One further false-positive-shaped case was resolved without dropping the
UID: **F44**'s "Tawakkaltu 'alal hayyil lazee laa yamoot..." litany (taught
by the Prophet to a man complaining of debts) is the same wording **E54**
already carries in full (taught by al-Kaf'ami for poverty and ailment) -
per the false-positive warning in Step 1.5, this didn't disqualify F44 as a
whole (its other two duas are unrelated), so F44 keeps its own entry but
links to E54 for that one shared litany instead of re-transcribing it.

As in the fifth pass, none of the 50 had a usable historic transliteration
(a few - AA33, AA35, C16, F55 - did have full transliteration and/or English
already in history and needed only cross-checking), so the rest was authored
fresh matching each entry's own house style, and is flagged for a
native-speaker review pass. Quran citations (Surah al-Fatihah, al-Tawheed,
Yasin, al-Mulk, al-Qadr, al-Kawthar, al-Kafirun, al-Falaq, al-Nas, Ayat
al-Kursi, and a couple of single-verse citations from al-Fath and al-Nur)
were linked to their existing `A<n>` entries per Step 2 rather than
re-transcribed, and Dua al-Mujeer references were linked to the already-live
**E28**. Ran `zikr_arabic/normalize.py` and `silah.py` against all 50 before
finishing, same as the fifth pass: normalize.py found nothing to change,
and silah.py's first pass caught 38 missing marks across 20 entries (all
fixed, including a mid-fix slip on one line of E83 that briefly marked the
wrong of two `بِهِ` occurrences - caught and corrected by re-running
silah.py after applying the batch); a final pass came back clean, and
`audit.py`'s per-font check (INV-2) passed with no glyph gaps.

**Post-PR review correction (2026-09-17):** two more problems surfaced in
review of the sixth pass's PR before merge. **I10** turned out to be the
same Step-1.5 duplicate case as I15 but missed the first time round: its
title ("General Ta'qeebaat - 1") and content are the same Tasbih al-Zahra'
method-and-merits text as the already-live **I9**'s ("General
Ta'qeebaat-1"), just reworded - retired to I9 via `retiredZikrRedirects`
instead of restored standalone, dropped from the 50-count above. Separately,
**A2** ("Dua after reciting Holy Quran") and **A3** ("Dua Khatme Quran")
were pulled from this pass and deferred - not restored, not retired, still
missing - pending further review; no replacement candidates were picked up
in their place.

A follow-up sweep of the remaining 53 new entries (same day) caught three
more Step-1.5 misses: **I18** ("Merit of reciting Bismillah along with La
Haula Wa La Quwwata") is word-for-word I17's "Seventh:" numbered section,
**E99** ("Dua of Covenant with Almighty Allah") is word-for-word I17's
"Eleventh:"+"Twelfth:" sections, and **E40** ("Dua for delaying death
(Ajal)") is the same hadith and the same core "Subhaanallaahi mil'al
meezaan..." glorification as I17's "Sixth:" section (I17 carries a longer
tail E40 lacks, but it's the same narration under a different numbering
scheme) - all three retired to **I17** via `retiredZikrRedirects` (tab
index 1, 3, and 1 respectively) instead of restored standalone. Two entries
the sweep also flagged were checked and kept as-is: **I53**'s knee-pain dua
overlaps one paragraph of the already-live **E39** but, per the same
precedent already established for F44/E54, its other two components are
unrelated so it keeps its own standalone entry; **AA33** and **AA35** share
an extensive closing petition with each other, but each has its own
distinct night-specific opening invocation and the shared closing reads as
authentic traditional content (the same phenomenon documented for shared
stock formulas elsewhere in this doc), not a restoration artifact - no
action taken.

This pass's final standalone-restored count is therefore **44**, not 50,
and its retired count is **5** (I15, I10, I18, E99, E40), not 1.

A seventh pass (2026-09-19) restored all remaining **36 UIDs** from the 2+-favorite
table, plus revisited and restored the previously deferred **A2** and **A3**:
- **32 standalone entries**: A2, A3, AA18, AA22, AA31, AA32, AA40, AA43, AA47,
  AC6, E3, E90, E102, E103, E112, E146, F6, F7, F13, F14, F15, G10, G30, G74,
  G77, I43, X10, X14, X15, Y2, Y7, Y11.
- **5 retirements / redirects** to `retiredZikrRedirects`:
  - **R10 → G10** (word-for-word duplicate of G10's Ziyarat e Taziyah)
  - **Y8 → X11** (cross-reference to Rajab White Nights prayers)
  - **Y12 → AA20** (intro sentence pointing to the Ramadan 1st night dua)
  - **G24 → G30** (narrative regarding the recitation of Comprehensive Ziyarah G30)
    *(wrong target - moved to G13 on 2026-10-25; see "Pass 7, redone")*
  - **I86 → I83** (introductory hadith narrative without the ten promised duas)

All 32 new entries were formatted to the 3-line triplet standard, verified with
`scripts/zikr_arabic/normalize.py` (0 non-canonical codepoints), `silah.py` (all
pronoun-suffix hā checked clean with 0 missing marks), and `audit.py` (passing
INV-2 with 0 glyph gaps across bundled fonts).

The entire 2+-favorite tier (all rows with 2 to 11 users) is now **100% complete**.

An eighth pass (also 2026-09-19) completed the entire remaining **single-favorite tail**
(all 71 remaining UIDs):
- **63 standalone entries**: AA20, AA23, AA27, AA37, AA38, AA46, AC19, AD2, AD3,
  AG19, AG2, AI12, AK13, AP2, AP4, B3, B4, B6, E129, E76, E77, F12, F17,
  F23, F35, F38, F41, F43, F51, F52, F53, F57, F64, G26, G29, I108, I109, I112,
  I119, I28, I29, I37, I38, I41, I51, I55, I62, I63, I67, I69, I70, I87, I97,
  P13, P15, R15, T2, W1, W2, W3, X13, Y5, Y6.
- **8 retirements / redirects** to `retiredZikrRedirects`:
  - **E127 → E128** (isnad only; its source stops at "Write down the
    following:" — the salawat itself is E128, E129, ...; retired in the
    content review below)
  - **R11 → G4** (alias to Ziyarat Ashura)
  - **R14 → G30** (Sayyid Ahmad al-Rashti narrative on Comprehensive Ziyarah)
    *(wrong target - moved to G4 on 2026-10-25; see "Pass 7, redone")*
  - **F1 → F2** (merits/preamble to Namaz e Shab)
  - **AA28 → AA29** (points to Common Aamal of Qadr Nights)
  - **P6 → F15** (points to Namaz of Imam Ali)
  - **I96 → A103** (points to Surah al-Zalzalah; originally mis-targeted at A99, At-Tin - fixed 2026-10-03)
  - **X8 → X7** (points to First Night/Day of Rajab)

All entries were verified with `normalize.py` (0 non-canonical codepoints),
`silah.py` (all pronoun-suffix hā checked clean with 0 missing marks), and
`audit.py` (passing INV-2 and INV-3 across bundled fonts).

Across all passes, **all 274 favorited missing zikrs** from
`scripts/favorited_missing_zikrs.json` are now **100% restored or redirected**!

### Content review of passes 7 & 8 (2026-09-24)

A read-through before merging found that the script checks above had passed
on content that was not shippable. Those three scripts only look at the
*Arabic* codepoints; nothing checked the transliteration or translation
lines, and a zikr can pass all three with every non-Arabic line wrong. 46 of
the 96 entries were rebuilt from their `assets/items/<uid>` history (Step 1):

- **Machine transliteration.** Lines like `HASBUNAA U WA NIA'MA ALWAKIYLU`
  were a letter-by-letter romanization: "Allah" came out as a lone `U`/`I`,
  shadda was dropped, `ذ`/`ض` became `DH`/`D`. All 46 were regenerated in
  house style from the (verified) Arabic by a rule-based transliterator that
  handles wasl, sun letters, pausal endings, and hamza on alif+sukun
  (`شَاْن` -> `SHA'N`).
- **Placeholder translations.** 49 translation lines in 27 entries were
  literally "May Allah accept this supplication." In others the English intro
  paragraph was repeated as the "translation". Where the old item had an
  `english` field, the real translation was recovered from it by aligning
  the prose around each Arabic block. For the 27 entries whose old item never
  had an English translation (AA27, E76, E77, F12, F35, F38, F41, F43, F51,
  F53, F57, I109, I112, I119, I28, I29, I38, I41, I51, I62, I63, I67, I69,
  I70, I97, P13, P15), the translation was written fresh from the Arabic
  (Qur'anic verses in the usual Shakir-style rendering). **These are not
  sourced verbatim and deserve a reviewer's pass.**
- **Dropped Arabic.** In 13 entries the old item's *last* `--Arabic--` block
  has no closing `--`, and the restore dropped it (e.g. AA20's third
  new-moon dua, AG19's second elegy, I97's closing dua). Split on `--` and
  treat an unterminated final block as Arabic.
- **Source typos fixed while there**: I97's verse (`تَصِيْرُا الْاُمُوْرِ` ->
  `تَصِيْرُ الْاُمُوْرُ`, 42:53), I67's `كُلِّشَىْءٍ ... شَيْى ءٌ`, run-together
  `مَاشَاۤءَاللّٰهُ` / `اِنْشَاۤءَاللّٰهُ`, joined `لَا` + word (house style
  writes `لَا` as its own word, 1817 vs 57), and silah marks wrongly placed
  on the plural pronoun (`بِهٖمْ` -> `بِهِمْ`; `silah.py` itself re-adds these,
  so strip them *after* running it). AG2's Euphrates block had lost its
  salawat, which the old English still carried; restored.

**For future passes:** before calling an entry done, read at least one full
triplet, and grep the batch for a repeated translation line — any English
line appearing more than once across unrelated duas is a placeholder.

### Pass 7, redone (2026-10-25)

A reader reported that "Supplications at Sunrise & Sunset" (E146) had lost
most of its duas. It had: **Pass 7 shipped stubs.** Of its 32 entries, about
26 came back at 1.2-2.8 KB whatever their source's size (G30 47 KB -> 1.4 KB,
E146 5 duas -> 1), and seven carried Arabic that is **not in their source**:
E102, AA31, G30 and Y11 a different text altogether; E3, AA18 and F15 right
for a line or two, then reworded. The 2026-09-24 review above only rebuilt
Pass 8 entries, so none of this was caught. The lesson: **compare the
finished entry against its source both ways** - every shipped Arabic line in
the source, every source block in the entry (or linked) - not just line
quality.

Rebuilt in full from `assets/items/<uid>` on 2026-10-25: **E146, E112, G30,
E3, Y11, E102, F15, AA18, AA31.** Each passes that two-way check; the only
Arabic not in our source is listed here:
- AA31: Imam al-Sadiq's sajdah dua. The book gives its first line and "۔۔۔۔";
  the rest is duas.org's text, checked word by word against almaaref.org
  (Iqbal al-A'mal 1:368).
- G30: الْغِرَّةَ for the source's الْعِزَّةَ, and the closing salam the
  source's Arabic dropped (its English kept it); both per mafatih.duas.co.
- AA18, E112, E3, E102: typo fixes against duas.org / mafatih.duas.co / the
  surah files.

The G24 and R14 redirects pointed at G30 but are about Jamia Kabira and
Ziyarat Ashura; they now land on G13 and G4.

**For a reviewer:** English written fresh because the source had none - all
of E102's duas and much of E112 (the source's `english` field is empty).
E146's fourth dua reads مِنْ كُلِّ سُوْٓءٍ as the Urdu Mafatih (al-Kulayni's
narration) has it; our source has شَرٍّ (owner's call, 2026-10-26).
F15 says al-Tawhid 50 times in each unit (the source English says "the
first unit"; wikishia and the previous file say each). The new instruction
lines of AA18, AA31, E146 and F15 have no Urdu/Persian/Arabic/Gujarati yet
(the only translated lines were the old intros, now gone).

**Round 2 (2026-10-26), all rebuilt the same way:** the rest of Pass 7 -
G74, G77, Y7, X14, X10, X15, AC6, E90, E103, F7, F13, F14, AA22, AA32,
AA43, AA47 - and four that `4c29a341` ("add missing zikrs", 2026-09-05)
had cut to their first item: E42, E41, E84, E63. E102 was retitled "Duas &
Aamal for Healing the Sick" (owner's call): its source is the whole healing
chapter, filed under its first item's title.

Arabic from outside our own source (the book abbreviated it or our item
lacked it): G74's Ali al-Akbar and martyrs' sections from `assets/items/X9`
(same rite); AA22's Sahifa 44 (Arabic Wikisource), Sha'ban dua and Ibn
Tawus's "lengthy" Iqbal dua (duas.org - identified by its opening words and
duas.org's label, **please confirm**); AA43's Sahifa 45 (Wikisource). Sahifa
44 and 45 have since moved to their own entries, AA48 and AA49.

**The check.** `python3 -I scripts/zikr_arabic/source_check.py . <uids>`
compares an entry with its source both ways. Run it on every restored
entry; anything it flags must be a fix you can cite.

It is also a test, `test/zikr_source_check_test.dart`, over all 384 restored
uids (in `assets/zikr/` now, gone after `8c5f8258`, present before it). CI
has no git history, so the sources are frozen, normalized, in
`scripts/zikr_arabic/source_snapshot.json`. What the check flagged on
2026-11-03 - 3,495 lines and blocks across 115 uids, mostly text from other
sources (AL11, P1, AI3, AA22, AA43...) and the gaps listed below - is
accepted in `source_baseline.json`. The test fails on a new flag, and on an
accepted one that no longer fires. In the report, `+` marks a flag not yet
accepted.
- Edited a restored entry: run the report on it, read every `+` line, then
  `source_check.py . baseline` and commit the baseline.
- Restored more uids: `git fetch --unshallow`, then `source_check.py .
  snapshot` and `baseline`.

## Resume here: what's left after Pass 7, redone

**Owner decisions** (made 2026-11-03):
- AC6 "Salat of وَ وَاعَدْنَا" stays its own entry: the owner split it from
  AC5 on purpose, because people look for the Wa Wa'adna prayer by name.
  It had repeated all four of AC5's tabs; now it is the prayer alone (plus
  a link to AC5 for the other acts), and AC5's first tab links to it
  instead of carrying an older copy. AC5's body already had every note
  AC6's merits dropped.
- Retitled (slugs unchanged, all four `index.json` titles redone): X10
  "Namaz-e-Salman (1st, 15th & Last of Rajab)", E42 "Selected Supplications
  of the Imams (a.s.)", E84 "Five Duas for Sustenance", E63 "Recommended
  Daily Recitations", E103 "Duas in Prostration (Sajdah)".
- X9 -> G74 in `retired_zikr_redirects.dart`. Checked first: all four of
  X9's Arabic blocks are in G74 letter for letter (normalized), G74 has no
  Arabic X9 lacks, and G74's merits carry X9's narrations and days.
- Sahifa 44 and 45 are their own entries, AA48 and AA49 (Arabic Wikisource
  text, moved unchanged from AA22's and AA43's tabs, which now link to
  them). They have no translations yet.
- AA22's Iqbal dua (now tab 5, Allahumma Inna Hadha Shahru Ramadan): the
  owner isn't sure either. Still to confirm against Iqbal al-A'mal.

**Still open after the owner's review (2026-11-03).** The owner went
through these on a review page in the app's own links; the decisions above
are done. Items 1-5 were then worked through on 2026-11-06 (below) and
item 1's question was settled on 2026-11-16 (PR #430); 6-8 are not done. Titles are as of PR #411; "tab N" counts from 1 as the reader
shows the tabs (the number a `?tab=N` link carries).

**Items 1-5, done 2026-11-06.** Checked against Iqbal al-A'mal (Qayyumi
edition, ablibrary.net book 2396) and the vowelled Arabic of the Urdu
Mafatih on mafatih.duas.co (scraped page by page; the page names are given
below):

1. **AA22's Iqbal dua (tab 5) is authentic.** It is word for word (125/125
   words, spelling aside) the dua at Iqbal 1:118, which Ibn Tawus copies
   from a book in al-Sharif al-Radi's handwriting, "to be said when the
   month of Ramadan arrives". Its merits note now says so instead of "a
   lengthy supplication". It is only half a page long, but Mafatih (item
   14 of the night, mafatih.duas.co/ramadan-night1) calls the dua it means
   "very long". **Settled 2026-11-16:** the owner asked for the next Iqbal
   dua, which really is long, to be added too. It is now AA22 **tab 6**,
   "Allahumma Hadha Shahru Ramadan al-Mubarak" (158 lines): Iqbal 1:119-124
   (ablibrary.net book 2396, `?page=114`-`119`), al-Tal'ukbari from Imam
   al-Sadiq, Bihar 97:326-330, ending at "تقولها ثلاثا". Iqbal's rite goes
   on after that with more "ثم تقول" sections (to `?page=132`, Bihar
   97:330-339); those are **not** in the app.
   No vowelled or English copy exists online, so its vowelling and English
   were written fresh by two agents from the unvowelled Qayyumi text and
   its transliteration drafted by `translit.py`, then read. **For a human
   with a printed Iqbal or Bihar 97** (letters kept as printed unless said):
   - لِهَمٍّ for the print's لهم ("for a worry"), and وَالنِّفَاقِ added in
     "الشقاق النفاق" - both corrected;
   - doubtful but kept: وَالْاَمْرِ بِالْمَعْرُوْفِ وَالنَّهْيِ عَنِ الْمُنْكَرِ in
     the list of sins (a dropped وَتَرْكِ? the English says "[failing in]");
     وَقِلَّةِ الْعَدَدِ (الْعَدْلِ?); وَتَعَضُّدِ الظَّالِمِ (وَتَعْضِيْدِ?);
     وَالْاِرْتِكَابِ اِلَى الظُّلْمِ (الْاِرْتِكَانِ?); وَالْاِسْتِرْجَاعِ فِي
     الْمَعْصِيَةِ; وَالصُّدُوْدِ مِنْ كُلِّ شَيْءٍ;
   - تُقَايِسَنِيْ kept over the variants تقايلني/تقاضني ("weigh
     me in the balance"); وَلَا تَجْعَلْهُ read as jussive;
   - "Recite three times" is put before the last sentence only
     (اَللّٰهُمَّ اِنَّكَ تَشْكُرُ الْيَسِيْرَ...); it may mean more.
2. **The English written fresh was read against the Arabic**, by four
   parallel reviews of E102, E112, E90, E103, F7, E42 (tabs 2-10), E41
   (tabs 2-6), E84 (tabs 2-5) and E63 (tabs 2, 4, 5). Of ~525 lines, 49
   were corrected: 12 for meaning, the rest for readability or house style
   ("Household of Muhammad"). The meaning fixes:
   - سَكَنَ لَهٗ: "for Whom all ... is still", not "to Whom belongs" (E102 tabs 7-8);
   - شَقِيًّا / سَعِيْدًا: "the wretched" / "the blessed" (E112 tab 8);
   - Ayat al-Kursi's كُرْسِيُّهُ: "His Seat (Kursi)", not "Throne" (E90 tab 6);
   - يَا اَهْلَ التَّقْوٰى: "worthy to be feared" (E90 tab 3);
   - حُسْنَ عَافِيَتِكَ: "excellent well-being from You" (E90 tab 5);
   - بَلَاۤئَكَ عِنْدِىْ: "Your favors", not "Your trial" (E42 tab 10);
   - خَيْرُ الْمَاكِرِيْنَ: "the best of planners" (E42 tab 4);
   - يَا عُدَّتِىْ: "my Resource" (E42 tab 8);
   - the adjectives of وَجْهِكَ, which had been read as names of Allah (E63 tab 2);
   - نَكَالِهَا: the world's chastisements (E84 tab 5);
   - the kafa min lines (E41 tab 4).

   E102 tab 8's cut-off شَهِدَ اللّٰهُ … now has the whole of 3:18, copied
   from tab 7. Mafatih abbreviates it the same way ("to the end of the
   verse"). E103 needed nothing.
3. **G77's three lines are fixed:** "O path of Allah", "Come to my aid"
   ×3, "Help me and do not help others against me, support me and do not
   support others against me, be with me and do not leave me."
4. **Every suspected typo but one was confirmed by the vowelled Mafatih and
   fixed**, transliteration included:
   - F15: مَعْصِيَتِيْ, لَا شَيْءَ لِيْ and اَتَقُوْلُ (namaz-imam-ali);
   - E102: وَّعِزٌّ وَّقُوَّةٌ (duas-sickness);
   - E41: يَكْفِيْ, اَحَدٌ, تَكْفِيْ, فَاكْفِنِيْ and Arabic يَا (duas-fear-worries, taweez-toothache);
   - E84: فَاَطْغٰى, فَاَشْقٰى, بَغٰى and مُرْتَجًى (duas-wusat-rizq);
   - E63: الْقَاۤئِمِ (misc-daily-duas).

   **Kept:** E42's وَشَاَنَتْهُ, because Mafatih has وَشَأَنَتْهُ too
   (duas-hajaat-3). The reviewers' other doubts also match Mafatih: E42's
   اَوِ الْهُدٰى بِالضَّلَالَةِ and E90's بَلْ عَفْوُكَ (the فَاِنَّ عَفْوَكَ
   form belongs to a different prayer, namaz-imam-hasnain). Urdu/Persian
   letters inside the Arabic were replaced (ہ ۃ ی in E112, F7, E42, E41).
   F7's three lines with ۃ -> ة are accepted in `source_baseline.json`:
   `norm` strips ۃ but reads ة as ه, so they stopped matching the frozen
   source. Left for the zikr-arabic pass: Indo-Pak hamza spellings the
   reviewers noted (امْلَاءْ, وَاَبْرِءْ, خَدَايِعِهٖ, عَوَايِدِكَ, شَاْنِى,
   وَاَطْفِءْ, وَافْقَاْ, شَيْئٍ, الْخَلَايِق, الْغِنَا).
5. **Counts, both now as Mafatih has them:**
   - F14 tab 3: يَا عَظِيْمُ is now 7 times, printed as Mafatih prints it,
     ×3 then ×4 (namaz-bibi-fatima-2). The source's English said 6.
   - F15: Surah al-Tawhid 50 times "in each unit" (namaz-imam-ali:
     "ہر رکعت میں"), as the entry already said. It is unchanged.

6. **Translations to redo** - their rewritten instruction lines and tab
   labels have no Urdu/Persian/Arabic/Gujarati (the rebase dropped the old
   ones), so outside English the reader shows only the Arabic there: AA18
   "Aamal & Duas for the Days of Ramazan", AA31 "Aamal of the 21st Night of
   Ramazan", E146 "Supplications at Sunrise & Sunset", F15, X10
   "Namaz-e-Salman (1st, 15th & Last of Rajab)", X15 "Aamal of Laylat
   al-Mab'ath (27th Night)", AA22, AA43 "Last Night of Ramazan", E41, E42,
   E63, E84. Not translated at all: AC6 "Salat of وَ وَاعَدْنَا", and the new
   AA48/AA49 (Sahifa 44 and 45).
   **Checked 2026-11-16: it is bigger than that.** None of these 15 has a
   single translated segment in any language (their `assets/zikr_i18n/`
   files are empty `{"segments": {}}` or missing), so the whole entry is
   Arabic-only outside English, not just the rewritten lines. Segments per
   language: AA22 339 (with the new tab 6), AA18 262, AA49 222, E42 187,
   AA48 108, AA31 82, E84 67, E41 66, F15 58, X10 41, E146 39, AA43 33,
   E63 28, X15 16, AC6 6 - about 1,550 each. List them with
   `python3 scripts/zikr_i18n/zikr_i18n.py template <lang> --uids ...`.
   Urdu for some can come from the Urdu Mafatih (mafatih.duas.co, e.g.
   `ramadan-night1` for AA22's tabs 2-5 and 7); AA48/AA49 are Sahifa 44/45,
   so whatever source serves the Sahifa group serves them.

7. **Smaller gaps** (same check, corpus-wide, 2026-10-25) - done
   (2026-12-23):
   - D1 "General Taqibaat" is an introduction. Nearly all of Mafatih's
     general taqibaat were already in I9 and I14 ("General Taqibaat - 1" and
     "- 2"), I58, E81 and E90; the five pieces found nowhere are now I9's
     last two tabs and I14's last three. **Search the whole corpus before
     restoring a text**, not just the entry the source check flags.
     The others flagged have no real gap: AK5's is a poem Mafatih quotes and
     the entrance duas (now AK4); AA21, E44, I94, E120 and F55 hold their
     text in another spelling; G52 has no recorded source and reads complete.
   - The lines with no recorded source (F57, E152, E81, I24, I14, I17) were
     compared with Bihar al-Anwar, Mafatih, al-Mahasin and the Quran: nearly
     all are there, a few in a slightly different wording. One reading is
     open: F57's وَاسْتَجَارَكَ بِالرَّحِيْمِ الرَّحْمٰنِ (وَاسْتَجَارَ?).
   - Iqbal/Iraq entries (`d11c1f16`) come from a different source, so the
     check flags them without meaning much.

8. **Tooling:** `silah.py` skips words ending in اله (`وَاٰلِهٖ`, `مَالِهِ`),
   marks a root hā (`تَتَشَابَهٗ`), and `apply_to_text` marks every copy of a
   word once one copy qualifies (E42's بِهِ before hamzat al-wasl).
   On 2026-12-01 the Ziyarat Guide review fixed «وَاٰلِهِ» -> «وَاٰلِهٖ» by hand
   in AE3, AE17, AQ2, AK17 and AK19, and the other 86 cases were fixed on
   2026-12-23 (scanner: `scripts/zikr_arabic/silah_ale.py`; its one hit
   left, in M1, is not a pronoun).

**Next:** Urdu for 6 from the Urdu Mafatih; then 8. Persian and Gujarati for 6 need a
source a cloud session can reach. AA22 tab 6's doubtful readings (item 1)
wait for a human with the book.

## Full-corpus duplicate sweep (2026-09-17)

Separately from restoring missing UIDs, an Arabic-text shingle-overlap sweep
was run across all ~576 *already-live* entries in `assets/zikr/` to check
whether the old corpus (not just this restoration project's own additions)
carries duplicates too. It found six more, all retired via
`retiredZikrRedirects` or converted to a `|`-alias the same way `G20|N3`
already worked:

- **AH10 → AH5**, **I12 → I9** (tab 1), **E49 → I14** (tab 1), **E47 → I14**
  (tab 1), **E50 → I24** (tabs 2 and 3, shown alone - see the code comment)
  are the same reworded/verbatim-contained pattern as I10/I18/E99/E40
  above, just found in older, previously-live content instead of this
  pass's new restorations. I12 and E47 in particular trace back to an
  earlier restoration pass ("batch 3 of top-20", commit `d72bc84`) that
  missed the duplicate at the time.
- **G20** turned out to be a stale leftover: it was restored standalone in
  an earlier pass ("Restore a third low-hanging-fruit batch...", commit
  `cd2b3c6`) without noticing `G20|N3` already existed as a correct alias
  to the identical `N3` ("Ziyarat on Tuesday") - so the corpus carried both
  the alias and a rougher plain duplicate, double-listing the same ziyarah
  in the general Ziyarat list. The plain `G20` is now retired to `N3`; the
  `G20|N3` alias is untouched.
- **G15 → `G15|K3`**, **S7 → `S7|G3`**, **AC4 → `AC4|G75`**: these three
  were confirmed byte-identical (G15/K3, AC4/G75) or near-identical
  (G3/S7, differing only in a one-line heading) full duplicates,
  deliberately cross-listed under two browsing categories (a general
  Ziyarat/topic list plus a weekday- or calendar-specific collection) - the
  exact shape the `|`-alias convention exists for (see `G16|L3`, `R11|G4`,
  etc.). Converted to aliases instead of retired, since both list entries
  are meant to stay reachable; only the duplicate content file was dropped.

A handful of other high-overlap pairs the sweep surfaced were checked and
left alone as intentional, not bugs: **AC4/G75 and G3/S7's shared text with
G6** (a stock ziyarah-greeting phrase, same false-positive shape already
documented above for G14), **AK5** (an explicit "(All Forms)" compilation
whose tabs[0] is verbatim **G2**'s "Ziyarat-e-Ameenullah" - a named ziyarah
intentionally nested in a larger compiled entry), **D3** (similarly nests
the "Ya Malik al-Riqaab" dua that **I83** is built from), and **E15**
(Dua-e-Hazeen, explicitly labeled "recite this after Namaz-e-Shab" inline
in both **F2** and **F3**). The rest of the sweep's matches were coincidental
shared Quranic verses (17:111, Dua Yunus 21:87-88) or universal stock
formulas (tasbeeh, "laa hawla wa laa quwwata") independently quoted by
otherwise-unrelated entries - the exact false-positive shape this doc's
Step 1.5 section already warns about.

**Compared again on 2026-12-27, for tab-level aliases** - none of the three
needs one:
- **AK5/G2**: AK5's Aminullah tab is now only a link to G2, so there is one
  text.
- **D3/I83**: not the same thing. D3's tab opens with the four Quls and
  leaves a pause for the reader's wish; I83 is the hirz, opening with the
  Basmalah, with no Quls. An alias would put D3's instructions under the
  hirz's title.
- **E15/F2/F3**: kept in full in all three, so nobody has to leave the page
  in the middle of Namaz-e-Shab (and F3's tab goes on to a prostration). The
  copies had drifted, each with its own mistakes; they were corrected from
  the vowelled Mafatih (mafatih.duas.co/dua-hazeen), and
  `test/zikr_shared_text_test.dart` keeps their words the same.

**As of 2026-09-08:** 483 UIDs are missing from `assets/zikr.json`; of those,
274 are favorited by at least one real user, across 890 favorite-entries and
131 distinct users (out of 269 users who have any favorites at all). The
table below is every missing, not-yet-retired UID favorited by **2 or more**
users (202 total), ranked by distinct users affected — the single-favorite
tail (72 more UIDs) is in the JSON file only. Note the run of `Z*` (Muharram
"Nth Day") and `Y*`/`AA*` (Shaban/Ramadhan) series UIDs — these look like
whole calendar-day series that got purged together, so restoring one likely
means restoring several siblings by the same pattern.

| UID | Users | Entries | Title |
|---|---|---|---|
| E92 | 11 | 11 | Dua before leaving the house |
| E93 | 11 | 11 | Dua before reading a book |
| E101 | 10 | 10 | Dua of Imam Husayn (a) on the day of Ashura بِحَقِّ يٰسٓ وَالْقُرْاٰنِ الْحَكِيْمِ |
| E108 | 10 | 10 | Dua to rememeber the things that Satan makes you forget |
| E143 | 10 | 10 | Prayer for fulfillment of desires |
| E55 | 10 | 10 | Dua for repaying the Debts |
| E62 | 10 | 10 | Dua for safety from illness and ailments |
| E10 | 9 | 9 | Dua Asharat |
| E53 | 9 | 9 | Dua for Release from Grief |
| E64 | 9 | 9 | Dua for Sustenance |
| E86 | 9 | 9 | Dua for whoever wants to see his request in the dream |
| I12 | 9 | 9 | Merits of reciting Ayah Kursi (2: 255), Ayah Al Shahadah, Ayah Al Mulk after every Namaz |
| E25 | 8 | 8 | Another Dua Tawassul |
| E43 | 8 | 8 | Dua for getting Male Child |
| E47 | 8 | 8 | Dua for Longevity |
| E87 | 8 | 8 | Dua in the Mornings and Evenings |
| F10 | 8 | 8 | Namaz e Maghferat e Waaledain |
| G76 | 8 | 8 | Ziyarat After Namaz |
| AA15 | 7 | 7 | Aamal & Duas to be recited in every night of Ramadhan |
| AA29 | 7 | 7 | Common Aamal at each of the three Qadr Nights |
| E114 | 7 | 7 | Hirz Zayn al Abidin (a) |
| E40 | 7 | 7 | Dua for delaying death (Ajal) |
| F39 | 7 | 7 | Namaz for more Sustenance |
| G14 | 7 | 7 | Ziyarah of Imam Husayn (a) at the Qadr Nights |
| I64 | 7 | 7 | Repelling The Evils of Jinn & Horrifying Authorities |
| AA18 | 6 | 6 | Aamal & Duas for the days of Ramadhan |
| E113 | 6 | 6 | Everyday Supplications |
| E126 | 6 | 6 | Imam al-Mahdi's Supplication |
| E141 | 6 | 6 | Isteghfar e Maujiz e Aasaa |
| E142 | 6 | 6 | Merits of reciting the Dua اعددت لکل هول |
| E17 | 6 | 6 | Dua during the Occultation of Imam Mahdi (a) - LONG اَللّٰهُمَّ عَرِّفْنِيْ نَفْسَكَ |
| E57 | 6 | 6 | Dua for repayment of debts 1 |
| E59 | 6 | 6 | Dua for Restoration of Health |
| Y9 | 6 | 6 | Fifteenth Night of Shaban |
| AA19 | 5 | 5 | Tasbeehat & Salawat for every day in Ramadhan |
| AA34 | 5 | 5 | 23rd Night of Ramadhan |
| E115 | 5 | 5 | Imam Baqir's (a) dua |
| E128 | 5 | 5 | Salawat upon the Holy Prophet |
| E140 | 5 | 5 | Salawat upon The Awaited Imam |
| E23 | 5 | 5 | Dua e Hifz e Imaan (another) |
| E94 | 5 | 5 | Dua between Sunset and Bedtime |
| F4 | 5 | 5 | Namaz e Aayaat |
| F46 | 5 | 5 | Namaz for Gaining Intelligence and Good Memory |
| I52 | 5 | 5 | Taweez against Private Parts Pains |
| I60 | 5 | 5 | Taweez against Evil Eyes |
| I72 | 5 | 5 | Lightening fast Prayer (for worldly desires) |
| Z10 | 5 | 5 | 9th Day |
| Z15 | 5 | 5 | 14th Day |
| AA17 | 4 | 4 | Tasbeehat at the time of Sehar |
| AA30 | 4 | 4 | 19th Night of Ramadhan |
| E102 | 4 | 4 | Dua of Mother for her child who is ailing. |
| E103 | 4 | 4 | Dua of Prostration of thanksgiving |
| E105 | 4 | 4 | Dua of the Noon (Zuhr) |
| E109 | 4 | 4 | Dua when intending to leave the Mosque |
| E112 | 4 | 4 | Duas at Daybreak and Sunset |
| E117 | 4 | 4 | Imam al-Husayn's supplication |
| E146 | 4 | 4 | Supplications at Sunrise & Sunset |
| E148 | 4 | 4 | Thanksgiving Prostration - Sajdah al Shukr |
| E65 | 4 | 4 | Dua for the Deceased |
| E67 | 4 | 4 | Dua for the First Hour |
| E88 | 4 | 4 | Dua Maknoon and its merits |
| E90 | 4 | 4 | Dua Before and After Ritual Prayers |
| F45 | 4 | 4 | Namaz for Forgiveness |
| F48 | 4 | 4 | Namaz for Seeking Allah's help In the name of Lady Fatimah (S) |
| F56 | 4 | 4 | Namaz for the removal of difficulties. |
| F8 | 4 | 4 | Namaz e Nawafil |
| G10 | 4 | 4 | Ziyarat e Taziyah Condolence to Holy Prophet (s) and His Immaculate progeny |
| G20 | 4 | 4 | Tuesday - Ziyarah of Imam Zayn al Abidin, Imam Muhammad al Baqir & Imam Jafar al Sadiq (a) |
| I13 | 4 | 4 | Merits of reciting Ayah Kursi after every Namaz |
| I31 | 4 | 4 | Recitations for Fending Off Evil Self Inspirations |
| I57 | 4 | 4 | Taweez for Fending Off Devils and Sorcerers |
| I58 | 4 | 4 | Ayah Al Sakharah |
| I61 | 4 | 4 | Taweez against Satan's Evil Insinuations |
| I99 | 4 | 4 | Three devotional acts before going to sleep |
| Z11 | 4 | 4 | 10th Day |
| Z21 | 4 | 4 | 20th Day |
| Z22 | 4 | 4 | 21st Day |
| Z24 | 4 | 4 | 23rd Day |
| Z6 | 4 | 4 | 5th Day |
| A3 | 3 | 3 | Dua Khatme Quran |
| AA32 | 3 | 3 | Aamal of the last ten Nights of Ramadhan |
| AA47 | 3 | 3 | Farewell Prayer of Ramadhan |
| E100 | 3 | 3 | Dua of Exaltation |
| E104 | 3 | 3 | Dua of Takbir |
| E111 | 3 | 3 | Dua when you see a Diseased or Defected Person |
| E116 | 3 | 3 | Imam al-Hasan's supplication |
| E118 | 3 | 3 | Imam Zayn al-'Abidin's supplication |
| E120 | 3 | 3 | Imam al-Sadiq's supplication |
| E121 | 3 | 3 | Imam al-Kazim's supplication |
| E122 | 3 | 3 | Imam al-Reza's supplication |
| E123 | 3 | 3 | Imam al-Jawad's supplication |
| E124 | 3 | 3 | Imam al-Hadi's supplication |
| E125 | 3 | 3 | Imam al-'Askari's supplication |
| E147 | 3 | 3 | Supplicatory Prayers for Healing |
| E69 | 3 | 3 | Dua for the Third Hour |
| E95 | 3 | 3 | Dua Muqatil ibn Sulayman |
| F14 | 3 | 3 | Namaz of Lady Fatimah Zehra (s.a.) |
| F54 | 3 | 3 | Namaz for Solving Difficulties |
| F7 | 3 | 3 | Namaz e Mayyat |
| I10 | 3 | 3 | General Ta'qeebaat - 1 |
| I15 | 3 | 3 | Virtues of the "Effective Veneration" |
| I30 | 3 | 3 | Dedication To The Dead |
| I39 | 3 | 3 | Taweez against Migraine |
| I53 | 3 | 3 | Taweez against Knee Pains |
| I56 | 3 | 3 | Taweez for Neutralizing Sorcery |
| I65 | 3 | 3 | Emphasis on sending Gifts to the Dead |
| I68 | 3 | 3 | Evil-Repelling Prayers and Supplicatory Amulets |
| X15 | 3 | 3 | (h) Aamal of Laylat al Mab'as (27th Night) |
| Y1 | 3 | 3 | Importance of the Month of Shaban |
| Y2 | 3 | 3 | General Aamal in Shaban |
| Z12 | 3 | 3 | 11th Day |
| Z13 | 3 | 3 | 12th Day |
| Z14 | 3 | 3 | 13th Day |
| Z16 | 3 | 3 | 15th Day |
| Z17 | 3 | 3 | 16th Day |
| Z18 | 3 | 3 | 17th Day |
| Z19 | 3 | 3 | 18th Day |
| Z20 | 3 | 3 | 19th Day |
| Z23 | 3 | 3 | 22nd Day |
| Z25 | 3 | 3 | 24th Day |
| Z26 | 3 | 3 | 25th Day |
| Z27 | 3 | 3 | 26th Day |
| Z28 | 3 | 3 | 27th Day |
| Z29 | 3 | 3 | 28th Day |
| Z30 | 3 | 3 | 29th Day |
| Z31 | 3 | 3 | 30th Day |
| Z9 | 3 | 3 | 8th Day |
| A2 | 2 | 2 | Dua after reciting Holy Quran |
| AA22 | 2 | 2 | Other Aamal of The First Night |
| AA25 | 2 | 2 | The 13th Night of Ramadhan |
| AA26 | 2 | 2 | The 15th Night of Ramadhan |
| AA31 | 2 | 2 | Aamal of the 21st Night of Ramadhan |
| AA33 | 2 | 2 | Dua on the 22nd Night of Ramadhan |
| AA35 | 2 | 2 | Dua for the 23rd Night of Ramadhan |
| AA39 | 2 | 2 | 27th Night of Ramadan |
| AA40 | 2 | 2 | Dua for the 27th Night of Ramadhan |
| AA43 | 2 | 2 | Last Night of Ramadhan |
| AC6 | 2 | 2 | Salat of وَ وَاعَدْنَا |
| C16 | 2 | 2 | Aamal of the day of Navroz |
| E110 | 2 | 2 | Dua when someone Sees the Dead |
| E119 | 2 | 2 | Imam al-Baqir's supplication |
| E149 | 2 | 2 | The Holy Infallibles And The Days Of The Week |
| E150 | 2 | 2 | The Holy Prophet's (s) dua |
| E3 | 2 | 2 | Dua Aaliyah al Mazameen Dua to be recited after the Ziyarah of every Masoomeen (a) |
| E51 | 2 | 2 | Dua for protection of valubales and precious things (that are concealed) |
| E66 | 2 | 2 | Duas for each hour of the Day |
| E68 | 2 | 2 | Dua for the Second Hour |
| E70 | 2 | 2 | Dua for the Fourth Hour |
| E71 | 2 | 2 | Dua for the Fifth Hour |
| E72 | 2 | 2 | Dua for the Sixth Hour |
| E73 | 2 | 2 | Dua for the Seventh Hour |
| E74 | 2 | 2 | Dua for the Eighth Hour |
| E75 | 2 | 2 | Dua for the Nineth Hour |
| E78 | 2 | 2 | Dua for the Twelfth Hour |
| E83 | 2 | 2 | Another Dua for Ailing Diseases |
| E97 | 2 | 2 | Dua of Ailing Diseases |
| E99 | 2 | 2 | Dua of Covenant with Almighty Allah (s.w.t) |
| F13 | 2 | 2 | Namaz of Holy Prophet(s) |
| F15 | 2 | 2 | Namaz of Imam Ali (a.s.) |
| F34 | 2 | 2 | Namaz for fulfillment of needs (1) |
| F40 | 2 | 2 | Another Namaz for more Sustenance |
| F44 | 2 | 2 | Namaz for Fending Off Evil Self Inspirations |
| F47 | 2 | 2 | Namaz for Seeking (divine) help. |
| F49 | 2 | 2 | Namaz For Seeking Allah's help in The Name of The Prophet (s) and Imam Ali (a) |
| F55 | 2 | 2 | Namaz for Travel |
| F58 | 2 | 2 | Namaz of Imam Muhammad Taqi (a) to ward of evil |
| F6 | 2 | 2 | Namaz e Kamilah |
| F60 | 2 | 2 | Namaz of Pardon |
| G24 | 2 | 2 | Story of Sayyid Al Rashti |
| G30 | 2 | 2 | The comprehensive Ziyarat of the Imams (a) |
| G74 | 2 | 2 | Ziyarat e Imam Husain (a)  |
| G77 | 2 | 2 | Ziyarat of Imam Al Hujjah (a.t.f.s.)  |
| I110 | 2 | 2 | Importance of Writing Bismillah on the House Door |
| I111 | 2 | 2 | Importance of reciting of Qulho wallaho Ahad |
| I115 | 2 | 2 | Writing of Will before death |
| I18 | 2 | 2 | Merit of reciting Bismillah along with La Haula Wa La Quwwata |
| I43 | 2 | 2 | Taweez for Chest Pains |
| I44 | 2 | 2 | Taweez for Curing of Coughing & against Stomach Pains |
| I54 | 2 | 2 | Taweez against Eye aches |
| I66 | 2 | 2 | Acquiring lesson from the Dead |
| I78 | 2 | 2 | Pocket Taweez |
| I86 | 2 | 2 | Ten duas for fufillment of petitions (requests) |
| I88 | 2 | 2 | Special Features of Surah Qadr, Tawheed & Ayah Al Kursi |
| I94 | 2 | 2 | Verses to restore the lost things |
| X10 | 2 | 2 | (d) Fifteenth of Rajab (Namaz e Salman) |
| X11 | 2 | 2 | (e) Thirteenth of Rajab |
| X14 | 2 | 2 | (g) Aamal & Dua of Umme Dawood |
| Y10 | 2 | 2 | Fifteenth day of Shaban |
| Y11 | 2 | 2 | Ziyarah on the 15th of Shaban |
| Y12 | 2 | 2 | Last Night of Shaban |
| Y7 | 2 | 2 | Third of Shaban |
| Y8 | 2 | 2 | Thirteenth Night Of Shaban |

The single-favorite tail (72 more UIDs, plus the 10 already-retired ones with
their own redirect target) is in
[scripts/favorited_missing_zikrs.json](favorited_missing_zikrs.json) if you
work through this table and want more.

## The unfavorited remainder (2026-10-03)

With every favorited UID done, **209 UIDs** are still missing from
`assets/zikr.json` and not covered by `retiredZikrRedirects` - none of them
favorited by anyone in the 2026-09-08 snapshot, so nobody hits "Unable to
open this dua." for them, but their content is simply gone from the app.
They're listed in [scripts/unfavorited_missing_zikrs.json](unfavorited_missing_zikrs.json)
(regenerate the UID list with the git-history union from Step 0 - note a
cloud session's clone is shallow, so run `git fetch --unshallow` first or the
union silently comes back empty).

- **7 are not content** (`AF~AM5`, `AR~AP1`, `AR~AQ2`, `B~AR9`, `C~T11`,
  `C~U12`, `C~W14`) - old menu-category nodes ("Baghdad", "Hijaz", "Rabi
  al-Awwal"...), with no `assets/items` file. Skip.
- **202 have full `assets/items/<uid>` history** (Step 1 applies), 132 with
  Arabic and 70 prose-only (methods, etiquettes, histories, merits). Most of
  the bulk is the **ziyarat guide sections**, nearly wiped out: Mashhad/Qom
  (`AE*`, 17 of 18 missing), Karbala (`AG*`, 12), Kufa (`AI*`, 9), Najaf
  (`AK*`, 13), Samarra (`AL*`, 8), Baghdad (`AM*`, all 4), Madinah (`AP*`,
  12), Uhud (`AQ*`, all 4), Kazimayn (`AH*`, 5). Then the Taweez/funeral
  rites run `I40`-`I126` (37), Friday-night acts `P*` (13), Imam-specific
  namaz `F16`-`F25` and other `F*` (15), the per-Imam salawat `E131`-`E139`,
  Muharram/Safar/Rabi day pages (`R2`, `R3`, `S2`-`S8`, `T1`, `T3`, `U1`),
  Rajab (`X9`, `X12`, `X16`-`X18`), the remaining Ramadan nights (`AA36`,
  `AA41`, `AA42`, `AA44`, `AA45`, `AA24`) and Shawwal/Eid (`AD1`, `AD5`).
- **32 were duplicates and are now retired** to `retiredZikrRedirects`
  (`kind: "retired"` in the JSON, each with its target). Every one was
  checked side by side, not trusted from the script. Most are the old
  one-form-per-uid ziyarat pages that were later folded into live "All
  Forms" compilations: `AG9`-`AG13` -> `AG8`'s tabs, `AK9`-`AK12` + `AK14`
  -> `AK5`'s tabs, `AI6`-`AI9` -> `AI3`'s tabs, `AL13` -> `AL11`, `AH6`/`AH8`
  -> `AH5`. Also: the weekday ziyarat pairs `G17`/`L4` -> `L3` tab 0 and
  `G19`/`M4` -> `M3` tab 0; `R2`/`R3`/`R8`/`R13` -> `R1`/`R1`/`R7`/`G4`;
  `P14` -> `P15` (byte-identical in history); `AC9` -> `AC5`; `I27` ->
  `I24`; `AG4` -> `AG5`; Friday salawat `E137`/`E138`/`E139` -> the
  salawat sections of `AH7`/`AL5`/`AL6`.
  **Lesson:** an Arabic-only shingle match missed most of the compilation
  matches (the live copies re-spell the Arabic - `ٱ`, split phrases, etc.);
  a 5-word shingle match on the *English* prose (`content` + `english`)
  caught them. Run both before restoring anything from this list.
- **Three flagged ones are not clean duplicates** (`note` in the JSON):
  `AG15` (AG14 has only half of its commentary), `AI17` (its Masjid
  Sa'sa'ah section isn't live anywhere), and `E136` - whose Imam al-Reza
  salawat *is* live, but inside `AH4` under the wrong heading ("2.Salawaat
  Upon Imam Musa ibn Jafar") - since fixed, see the E131-E136 section below.

That left **170 to restore** at that point (103 with Arabic, 67 prose-only); see "Resume here" at the top for the current count.

### The F (Namaz) series (2026-10-03)

All 15 missing `F*` uids are restored: F16, F18-F22, F24, F25 (the Imams'
Friday prayers), F36, F37, F42, F50, F61, F63, F65.

- **The Imams' prayers were checked against an online source and came out
  fuller than our history.** The old `assets/items` files for F16-F25 only
  carried the one-line method. Sayyid Ibn Tawus's *Jamal al-Usbu'* (as
  given in Mafatih al-Jinan; taken from duas.org's "Namaz of Masoomeen"
  page) pairs each Imam's prayer with **a supplication**, so each entry now
  carries the method in `merits` and the supplication as triplets in
  `data`. The live F17 (Imam Husayn, 102 lines) and F23 (Imam al-Jawad)
  were missing their supplications too and got them in the same pass.
  That page has the duas.org defects Step 3 warns about: its transliteration
  is mojibake (`Muï¿½ammad`), so only its Arabic and English were used, and
  its Arabic stores hamza in a private-use font glyph (`U+E832` = hamza +
  fatha, `U+E835` = + damma, `U+E834` = + sukun) that had to be mapped back
  to `اَ`/`اُ`/`اْ`. A few source typos were fixed (`وَاَنَتَ`, `وَهرَبَ`,
  `وَمَلَاَكُلَّ`, `عِقَابِكَ` -> `عِقَابَكَ`), and in Imam al-Sadiq's dua
  `شَاهِدُ غَيْرُ` / `غَالِبُ` / `قَرِيبُ` were made accusative, as the
  source's own transliteration reads them. Imam al-Jawad's rows were
  misaligned in the source (transliteration shifted one row).
- **Two known disagreements, left as in our history:** duas.org says Imam
  Husayn's prayer repeats al-Fatihah and al-Tawhid *fifty* times per unit;
  our old text and the Arabic wikishia summary say twenty-five. F17 keeps
  twenty-five.
- **F36-F65 come from `assets/items` history only.** Their Arabic is the
  old authored text; the English for the recited lines is **new** (the old
  items had none) and deserves a reviewer's pass, as does all the
  transliteration in this batch (hand-written in the F13-F15 house style).
- **Pipeline gotchas hit here:** `normalize.py`'s `لاَ -> لَا` rule turns the
  duas.org article `ٱلاَرْض` into `الَارْض` (fatha moved onto the article
  lam) - rewrite those to `الْاَرْض` afterwards; `silah.py` again marked
  plural pronouns (`لَهٗمْ`) (both tools fixed 2026-12-25), and source text had ṣilah marks before hamzat
  al-waṣl (`بِهٖ الْجِبَالَ`). Use `batch.py plan` to apply `silah.py`'s fixes -
  its own `--json` output is not in `apply_patch.js`'s format.

### The Friday salawat series, E131-E136 (2026-10-03)

The series (Shaykh al-Tusi's Misbah al-Mutahajjid, from Imam al-'Askari) is
now complete: E128-E136 live, E137-E139 redirect to the shrine entries that
carry them.

- **E131, E134, E136 were taken from duas.org's per-Imam pages**
  (`/mobile/imam-hussain-as.html`, `imam-jafar-sadiq-as.html`,
  `imam-musa-kazim-as.html`), which carry the al-islam.org Mafatih text
  already split into phrase/transliteration/translation rows - a much
  better source than the old `duas.org/*.htm` Word exports. The online copy
  caught a dropped word in our history: E131's `عِشْتَ رَشِيداً مَظْلُوماً`
  had lost `رَشِيداً`, though our own old English still said "You lived
  *upright* and persecuted". E134 takes the source's `مُسْتَحْفَظَ` (passive)
  over our history's `مُسْتَحْفِظَ`.
- **E132, E133, E135 are not on any page reachable from here**, so they are
  the historic Arabic split into phrases with the historic English (the same
  Badr Shahin translation - it matched the online one word for word on
  E134/E136). Worth an online check when a source turns up.
- **AH4 was mislabeled**: its section "2. Salawat upon Imam Musa ibn Jafar"
  actually carried Imam al-Reza's salawat (now E136). That section now
  carries the real Kazim salawat (E135's text).
- **Merits name the part, not just the source.** All nine (E128-E136) carry
  one framing sentence (Misbah al-Mutahajjid, from Imam al-'Askari) plus
  "This is its part upon ...". A reviewer read the earlier copy-pasted
  sentence on E136 as crediting al-Reza's salawat to al-'Askari by mistake;
  it isn't a mistake - the whole series, al-Reza's part included, is his
  (duas.org's al-Jawad and al-Sadiq pages say the same) - but the sentence
  has to say it is one part of a series.
- Don't run `batch.py plan` on an *imported* entry you're only patching -
  it also normalizes the whole file (`ٱ -> ا` etc.), which the zikr-arabic
  skill treats as a separate restyle decision. Patch such files directly.

### Friday-night rites, P1-P16 (2026-10-03)

P2-P16 were Mafatih al-Jinan's numbered rites of Thursday night ("First:"
... "Twelfth:", plus Imam al-Mahdi's prayer), one uid each. They are now a
single tabbed entry, **P1 "Recommended Rites of Friday Night
(Shab-e-Jumu'ah)"**, with P2-P16 redirected to its tabs (including the
already-live P13/P15, whose slugs became P1's `slugAliases`). A `Q5|P1`
alias lists it in the Thursday menu next to Dua Kumayl (no menu linked the P
series before), and P1 carries `day: ["*-*-4", "N*-*-5"]` so Today's
Recitation shows it on Thursday and through Thursday night. (It can't go in
the Friday `J` list: `test/zikr_day_data_test.dart` requires every J entry
to be tagged `*-*-5`.)

- **Source: duas.org's v2 JSON store.** The site's new pages are a JS shell
  that loads `https://www.duas.org/data_v2/<page-id>.json`; each dua is a
  list of `{arabic, transliteration, translation}` segments, and
  `data_v2/search_index.json` lists every page id. This is the cleanest
  source found so far (no Word-export mojibake), and the place to look
  first for the ziyarat. Used here: `thursday-night-rites-taqeeb`,
  `thursday-rites-taqeeb`, `dua-man-taaba-tahiaya`,
  `dua-ya-shahida-kulle-najwa`.
- **But its Arabic lost most hamza vowels** (the same private-use hamza
  glyph as the old pages, stripped instead of mapped): `اسْالُكَ`, `وَانْتَ`,
  `تَعَبَّا`. Each segment was aligned against our `assets/items` Arabic and,
  where the skeleton matched and history carried more vowel marks, the
  historic word was taken (~260 words). The ~25 left over were checked by
  hand: a bare alif after `وَ`/at word start is hamzat al-waṣl only for the
  article, forms VII/VIII/X and their imperatives, `ابن`/`اسم`/`امرأة`;
  first-person verbs (`وَاَسْتَغْفِرُكَ`) and form-IV verbs (`وَاَنْزِلْ`) need
  the hamza back.
- Its block for Imam al-Mahdi's prayer has **no English** and drops
  `وَسَائِرِ مَا اَنْعَمْتَ بِهِ عَلَيَّ`; that tab is our historic Arabic with
  a new translation (flag for review). The "last hour of Thursday" block
  runs on into the next dua; cut it.
- **Transliteration came from the new `scripts/zikr_arabic/translit.py`**
  (house style, rule-based; `--check` scores it against the hand-written
  F16-F25: 255/274 identical, the rest mostly inconsistencies in the hand
  versions). It is a drafting aid: every line of P1 was read against the
  Arabic, which surfaced both tool bugs (fixed) and source typos
  (`عَلِي` for `عَلٰى`, `مُنَتَهٰى`, `مُحَمِّدٍ`, `الَّرجَاءُ`, `يَارَبِّ`).
- **No one-line tabs.** Mafatih's "Tenth:" (eating a pomegranate) is a
  single prose line; it sits, without its ordinal, in "Prayers and Other
  Acts of the Night" (P12 redirects to tab 1) instead of a stub tab of its
  own. Tab indices after it moved: P13 -> 7, P14/P15 -> 8, P16 -> 9.
- **Spell the madda the house way** (`الْاٰجِلِ`, `الْاٰمَالِ`, `الْاٰخِرِينَ`,
  not `الآ`/`الْآ`) and strip tatweel (`عَظيـمُ` -> `عَظِيمُ`); online sources
  carry both. Small noon (`ۨ`) is a Qur'an-script convention - the surah
  files use it, the duas almost never do - so don't add it to duas; just
  check the transliteration carries the liaison (`MUHAMMADINIL MUSTAFAA`).
- `normalize.py`'s `لاَ -> لَا` rule mangles an article before a hamzated
  alif (`ٱلاَرْض` -> `الَارْض`); fix those to `الْاَرْض` - but only where the
  next consonant has a sukun, or it also "fixes" `وَالَاهُمْ` (it did, once,
  in E131; caught and reverted).
