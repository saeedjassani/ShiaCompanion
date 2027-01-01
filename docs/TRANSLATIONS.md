# Translations

The app is prepared for **Urdu (`ur`), Persian (`fa`), Arabic (`ar`),
Gujarati (`gu`), French (`fr`) and Roman Urdu (`ur_Latn`)** alongside English. Nothing is translated yet: until a
language ships files of its own, the app looks and behaves exactly as it
always has, and no language picker appears anywhere.

There are two independent things to translate, each with its own files:

| What | Where | Picked in Settings as |
| --- | --- | --- |
| **App text** - menus, buttons, settings, dialogs, notifications | `lib/l10n/app_<code>.arb` | App language |
| **Zikr content** - each dua's translation, instructions, tab labels and merits, and recording labels | `assets/zikr_i18n/<code>/` | Translation language |
| **Zikr titles** | `assets/zikr_i18n/<code>/index.json` | App language |

They are separate because readers need them separately: many want English
menus but a dua's meaning in Urdu. The translation language follows the app
language until the reader picks one of their own. Either side can ship
without the other, and a language is offered in a picker only once its files
exist. A missing ARB key shows in English; zikr content works differently -
see "No English outside English" below.

Zikr titles live with the zikr content but follow the **app** language:
they name things in menus, lists, search and the reader's app bar, so
picking Urdu translations with English menus leaves every title English.

With no choice made, the app language follows the phone's: once
`app_ur.arb` ships, a phone set to Urdu opens the app in Urdu (the reader can
switch back to English in Settings).

The language catalog (names, which way each reads) is
`lib/l10n/app_language.dart`. The two choices are owned by
`LanguageProvider` (`lib/utils/language_provider.dart`).

## App text (`lib/l10n/*.arb`)

`lib/l10n/app_en.arb` holds every English string the app shows - about 870
of them - in Flutter's [ARB format](https://github.com/google/app-resource-bundle)
(JSON). Code reads them through the generated `AppLocalizations` class:
`context.l10n.someKey` in widgets, `L10n.current.someKey` where there is no
`BuildContext` (notifications, home screen widgets, model labels).

That class lives in `lib/l10n/app_localizations*.dart`, which `flutter
gen-l10n` generates from the ARB files. `flutter pub get`, `run`, `build` and
`test` all regenerate it (`generate: true` in `pubspec.yaml`), so the files
are gitignored: never commit them. Run `flutter pub get` after pulling a
change to any `.arb` file if your IDE shows missing `l10n` getters.

### Adding a language

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_<code>.arb`, set
   `"@@locale": "<code>"`, translate the values and delete every `@key`
   metadata entry (those stay in the English file only). Keys you leave out
   fall back to English; `flutter gen-l10n` writes the list of what is still
   missing to `build/untranslated_messages.json`.
2. Keep every `{placeholder}` exactly as it is - the app fills them in.
   Plurals use ICU syntax: Arabic needs its `zero`/`one`/`two`/`few`/`many`
   forms, e.g.
   `"{count, plural, zero{...} one{...} two{...} few{...} many{...} other{...}}"`.
3. Run `flutter gen-l10n` (or `flutter pub get`/`run`/`build`, which do it
   too) to check the file compiles. Commit only the `.arb`.
4. Tell the platforms the app now speaks the language:
   - **iOS**: add the code to a `CFBundleLocalizations` array in
     `ios/Runner/Info.plist`.
   - **Android 13+ per-app language**: add the code to a
     `res/xml/locales_config.xml` (create it on the first language, and point
     `android:localeConfig` at it in `AndroidManifest.xml`).

Material's own strings (date pickers, "OK", tooltips) come from
`flutter_localizations`, which already covers all of them, and dates
and numbers formatted with `intl` follow the app language automatically.

### Writing new UI text

Never put user-facing English in Dart. Add the string to `app_en.arb`
(with an `@key` description when the context is not obvious, and typed
`placeholders` for anything that is not a `String`), then use it through
`context.l10n`. Some English strings double as identifiers and must stay
English in code - prayer names (`"Fajr"`, `"Midnight"` key preferences and
notifications), home menu labels (analytics ids), Azan option ids - so each
has a display mapping instead: `localizedPrayerName`, `homeMenuDisplayLabel`,
`AzaanOption.name`. Analytics labels and `debugPrint` messages stay English.

Numbers are written in the app language's own digits: ٠-٩ in Arabic, ۰-۹
in Persian and Urdu, ૦-૯ in Gujarati (`zeroDigit` in
`lib/l10n/app_language.dart`). Give `int` placeholders `"format":
"decimalPattern"` when the message shows the number, format dates and
numbers with intl's `DateFormat`/`NumberFormat`, and pass any number put
together by hand (`'$count'`, `'$hour:$minute'`) through `localizeDigits`
before it reaches the screen - a clock time the app writes itself ("05:12
pm") through `localizeClockTime`, which also swaps its am/pm for the
language's `timeAm`/`timePm`. intl's own data writes Urdu and Gujarati in
0-9 and has no usable Urdu am/pm, so `applyIntlSymbols` patches intl's
tables with the app's choices (re-run by `IntlSymbolsDelegate` after
Material's localizations load). Write digits in an ARB value in the
language's own digits too, except ICU selectors (`=1{`), emails, URLs and
version numbers in Latin text. Parse anything typed with `asciiDigits`
first, so "۳۳:۳۳" works as well as "33:33".

### Keeping translations in step

- **Feature and design PRs** that add or change a key in `app_en.arb` add
  it to every `app_<code>.arb` in the same PR, so a new screen never
  ships half in English. Reuse the terms each file already uses for the
  same idea (the reader's settings, the player's buttons) rather than
  coining new ones. After `flutter gen-l10n`,
  `build/untranslated_messages.json` should not list any key the PR added.
- **Translation PRs** edit `app_<code>.arb` only, one language per PR,
  each based on `master` - for improving existing translations, or filling
  any gaps left from before this rule.

### Every new string is checked by another agent

Whoever writes a translation is the worst person to proofread it. So **a
PR that adds or changes strings in any `app_<code>.arb` (or in
`assets/events_i18n/`) has them reviewed, in every language, by an
independent agent before it is committed** - a fresh subagent that did not
write them, one per language, run in parallel. Per `CLAUDE.md`, this is
judgement work: `opus`, `high` effort.

1. List what changed: `python3 -I scripts/l10n_changed_keys.py --lang <code>`
   (against `origin/master` by default) prints each added or changed key
   with its English, `@description`, placeholders and that language's text.
   For `assets/events_i18n/<code>.json`, give it `git diff origin/master --
   assets/events_i18n/<code>.json` and the matching `assets/events.json`
   entries.
2. Give each reviewer that output, this file, and its `app_<code>.arb` to
   compare against. It checks every string for:
   - meaning: says what the English and the description say, nothing
     dropped or added;
   - the file's own terms for the same ideas (Settings, notifications,
     the calendar, prayer names, honorifics), and its register;
   - placeholders kept exactly (`{when}`, `{count}`, plural and select
     forms), and digits, punctuation and word order right for the script
     (RTL for Urdu, Persian and Arabic);
   - Gujarati written in Gujarati, not Urdu in Gujarati letters (see
     `scripts/zikr_i18n/SOURCES.md`);
   - length: fits where it is shown (a switch, a row, a notification).
3. It answers per key: OK, or a corrected string and why. Apply what you
   agree with; for a disagreement on religious wording, ask the owner
   rather than pick.
4. Say in the PR description that the review ran, and list what changed
   because of it.

A key still missing from a language shows in English there, and a key
removed from `app_en.arb` but still in an `app_<code>.arb` is ignored, so
nothing breaks if one slips through. Hold off translating a screen that is
about to be redesigned - its strings are likely to change.

### French

French (`app_fr.arb`) ships app text, in Standard French addressed
as *vous*, with French typography (a no-break space before `:` `;` `!` `?`,
« guillemets ») and ’ for apostrophes - never ASCII `'`, which ICU treats
as an escape. Content names (duas, ziyarats, surahs, Hijri months, prayer
names) keep the app's English spelling, since zikr titles show in English;
the terms (Coran, sourate, verset, doua, ziyarat, adhan, qibla, tasbih,
prière, sanctuaire) are those `app_fr.arb` already uses.

Besides the app text it has the Quran collections' notes, the Sajdah
rulings, the city picker's place names (`assets/cities_fr.tsv`) and the
Quran: `assets/zikr_i18n/fr/A5.json` ... `A118.json` are Fakhri's Shia
translation (Ansariyan), built by `scripts/zikr_i18n/quran_fr.py` - see
"French" in `scripts/zikr_i18n/SOURCES.md`. Twelve famous duas and
ziyarats (Kumayl, Ashura, Tawassul, Kisa, Nudba, Iftitah, Abu Hamza,
Sabah, Warith, Aal-e-Yasin, Arbaeen, Jamia Kabira) are French from a
published French Mafatih (lechiisme.com, same section). The other
zikrs and their titles, the calendar events, the hadith of the day and the
Ziyarat Guide are French by machine translation (see "Machine translation"
in `SOURCES.md`).

**French reads English where nothing is translated.** French and Roman Urdu are
the languages whose `AppLanguage` sets `readsEnglishWhereUntranslated`, since their
readers read Latin letters. So, unlike the
rules below:

- a zikr with no `fr/` file is read
  exactly as in English - translation, instructions, tab labels, merits
  (`ParsedZikrContent.localizedTo` and `localizedTabHeader` return the
  English when there is no translation);
- in a zikr that has a French file, untranslated lines and an
  untranslated merits note are hidden as in any other language,
  but transliteration stays;
- transliteration can be switched on (`ZikrTranslations.showsTransliteration`);
- recordings and reciters fall back to their English names;
- the Text & reading sheet keeps the translation switch for an
  untranslated zikr and adds the "Not yet available in French" request row
  below it.

### Roman Urdu

Roman Urdu (`ur_Latn`) is the app's Urdu in English letters, for readers who
speak Urdu but don't read its script. `docs/ROMAN_URDU.md` is its spelling
guide; read it before writing any.

- **It is respelled from the Urdu, never translated afresh.** A dua's
  `ur_Latn/<uid>.json` follows `ur/<uid>.json` word for word, so **a
  correction to the Urdu of a zikr that has a `ur_Latn` file goes into both**.
- App text says the same as `app_ur.arb` in everyday words.
- Its locale has a script code (`Locale.fromSubtags(languageCode: 'ur',
  scriptCode: 'Latn')`). Look locales up with `appLanguageForLocale`, never by
  `languageCode` alone, which would give Urdu. `lib/l10n/roman_urdu.dart`
  gives it Flutter's English strings, left-to-right layout, its own day names
  and 0-9 digits; without it Flutter falls back to Urdu script.
- Since 5.0.0 the calendar events, the hadith of the day, Learn Namaz, the
  Aamaal Tracker, the Ziyarat Guide, zikr titles and the names of recordings
  are in it too, each in the file beside the Urdu's (`ur_Latn.json`). **A new
  or changed Urdu line in any of them needs its Roman Urdu.** Surah titles
  stay in English on purpose.
- Like French, it `readsEnglishWhereUntranslated`: city names and every zikr
  without a `ur_Latn` file show in English.
- It has no web pages of its own.

## Zikr content (`assets/zikr_i18n/<code>/`)

### Gujarati

House spellings, chosen by the owner on 2026-12-20 and applied to every
Gujarati zikr translation, the Ziyarat Guide, calendar events and the Quran
collections' notes: **મોહમ્મદ** (not મુહમ્મદ), **રહેમત** (not રહમત) and
**ઇમામ** (not ઈમામ). Place names keep their own spelling (ટંડો મુહમ્મદ ખાન).
New text, sourced or MT, follows them.

### No English outside English

**Someone reading zikrs in Urdu (or Persian, Arabic, Gujarati) never sees
English.** They see the Arabic, and whatever of the zikr has been translated
into their language. Everything else that is English is hidden, not shown in
its place:

| Not yet translated | What the reader sees |
| --- | --- |
| A verse's translation | The Arabic alone |
| An instruction, heading or citation | Nothing |
| A tab's label | The localized "Part 2" (an Arabic label stays as it is) |
| The merits note | No merits button |
| A recording's label | The zikr's (translated) title, or "Recording 2" |
| A reciter's name | The app's name on the lock screen, nothing in the list |
| Transliteration | Never shown outside English and French (and its switch is hidden) |

So translating is never all-or-nothing: Dua Ahad can ship with no Urdu at
all and be read in Arabic, and its Urdu added later. Titles are the one
exception - a title has to show something, so an untranslated one stays
English; translate all of a language's titles before shipping it.

Transliteration is the Arabic spelled out in English letters, an aid for
English readers; it is off whenever the translation language is not English
(or French), whatever the reader's own setting (`transliterationShown` in
`lib/services/zikr_translations.dart`).

French is the exception to all of this table - see "French" above.

### Files

A language's zikr translations are laid **over** the corpus at render time.
They never copy the Arabic, so the Arabic proofreading pass and the
restored-zikr work keep going in one place.

```
assets/zikr_i18n/ur/
  index.json      titles, recording labels and reciters
  E1.json         one file per translated zikr, named by its content uid
  A2.json
  ...
```

`index.json`:

```json
{
  "titles": {
    "E1": "دعائے کمیل",
    "G17|L4": "..."
  },
  "audio": {
    "labels": {"quran/shakernejad/surah-001.mp3": "سورہ فاتحہ"},
    "reciters": {"Hamed Shakernejad": "حامد شاکرنژاد"}
  }
}
```

- Search folds what people type one way or another in Arabic script
  (harakat, hamza seats, Arabic/Persian/Urdu ya, kaf and ha - `foldSearchText`),
  and folds Arabic-Indic, Persian and Gujarati digits to 0-9, so write titles
  in correct orthography; don't strip letters to make them searchable.
  Persian and Gujarati titles and recording labels write numbers in their
  own digits (۱۵, ૧૫); Urdu and Arabic use 0-9. A surah's translated title
  (`"N: <name>"`) is also the name the Quran screens show for it
  (`SurahInfo.displayName`), without its number.
- `titles` is keyed by the `assets/zikr.json` key, alias keys
  (`"<uid>|<targetUid>"`) included, since an alias's title often differs
  from its canonical's. Translated titles show, in the app language, in
  lists, search, favorites, playlists and the reader; search still matches the English title and
  slugs too.
- `audio.labels` is keyed by a recording's `file` in
  `assets/zikr_audio.json`; `audio.reciters` by the reciter's name as that
  file spells it.

`<uid>.json`, for the uid whose `assets/zikr/<uid>` file holds the content
(an alias's target, a retired uid's redirect target):

```json
{
  "merits": "...the whole merits note, translated as one piece...",
  "segments": {
    "0": "...",
    "1": "...",
    "3": "..."
  }
}
```

### Segments

**A zikr's translation is keyed by segment number, not by its English.** The
reader reads a zikr as a run of segments, numbered `0, 1, 2...` through the
whole zikr, tab after tab:

- each **tab's label**, when the zikr has more than one tab (first in its
  tab);
- each **Arabic verse** - its Arabic line together with the transliteration
  and English translation under it. The verse's translation is drawn where
  its English translation is;
- each **line that stands on its own** - an instruction, a heading, a
  citation. Its translation is drawn in its place.

Keying a verse to the verse, not to its English line, is deliberate: an Urdu
translation translates the Arabic, so correcting the English never orphans
it, and two verses with the same English can be translated differently.
Keep `[label](href)` link markup in a translated line if the English has it.

Lines are classified into Arabic / transliteration / translation from the
corpus, never from translated text, so an Urdu, Persian or Arabic
translation - all in Arabic script - is never mistaken for a verse. Each
translated line is drawn in its language's direction.

### Editing a translated zikr

Numbers shift when a zikr's content changes shape - a restored verse, a
split line, a new instruction. So every translated zikr's segments are
pinned in `scripts/zikr_i18n/segment_anchors.json` (a short fingerprint of
each segment, shared by every language), and `test/zikr_translations_test.dart`
fails when a translated zikr no longer matches. Then run

```sh
python3 scripts/zikr_i18n/zikr_i18n.py rebase
```

which follows the edit - a translation moves with its verse, one whose verse
was removed is dropped (and reported) - in every language, and re-pins the
zikr. Commit the renumbered files and anchors with the content edit. The
fingerprint ignores diacritics and Arabic spelling variants (hamza seats,
Persian/Arabic ya and kaf), so the Arabic proofreading pass does not trip it;
an English instruction that is reworded does, and `rebase` carries its
translation over and asks you to check it.

### Producing and checking zikr translations

`scripts/zikr_i18n/zikr_i18n.py` numbers segments exactly as the app does
(it ports the reader's own line classification; the test checks the two
agree on every translated zikr):

```sh
# One template per zikr - every segment there is somewhere to translate,
# with its Arabic and English for reference, plus merits - merged with
# anything already translated. A verse already translated in another zikr
# (the Bismillah, the salawat) is filled in. Written to
# build/zikr_i18n_templates/ur/ unless --out is given; index.json carries
# titles and recording labels.
python3 scripts/zikr_i18n/zikr_i18n.py template ur
python3 scripts/zikr_i18n/zikr_i18n.py template ur --uids E1 E5 A2

# Coverage and errors in what has shipped: unknown zikrs, segments that do
# not exist or have nothing to translate, zikrs not pinned or changed since.
# Non-zero exit on errors; --strict also fails on untranslated segments.
python3 scripts/zikr_i18n/zikr_i18n.py check -v

# Pin newly translated zikrs, or renumber after a content edit.
python3 scripts/zikr_i18n/zikr_i18n.py rebase

# One-off: convert files in the old English-keyed format
# ({"lines": {"<English line>": "..."}}, and index.json "lines") to segments.
python3 scripts/zikr_i18n/zikr_i18n.py migrate ur fa
```

Translations come from published sources wherever one exists; which
source each zikr's came from is in `scripts/zikr_i18n/SOURCES.md`. Since
2026-11-27 the owner also ships machine translation (MT) for zikrs no
published source covers, translated from the Arabic by an LLM. Its rules
("Machine translation" in `SOURCES.md`, which also lists every zikr that is
wholly or partly MT, so a published source can replace it later):

- Each MT batch adds its zikrs to that list in the same PR.
- A published translation is not replaced by MT. MT may correct a
  sourced line only where it is shifted into the next segment or misreads the
  Arabic, and the PR names each such line.
- An independent reviewer that did not write the batch (another model, or a
  native reader) reads a sample in each language against the Arabic before
  it merges. Grading its own output is not enough: on 2026-12-01 an
  independent read still found 1-4% of the sampled segments wrong in meaning
  in batches whose own audit had come back clean.
- Translation memory (`template`) pre-fills MT lines too, so a mistake in
  one spreads to the next batch: check pre-filled lines like any other.
`scripts/zikr_i18n/deck_source.py` drafts one from a source that pairs each
Arabic phrase with its translation (duas.org's slide decks): it aligns the
source to our segments through the Arabic and writes a worksheet, then
checks and applies the draft once someone has divided each source line's
translation by meaning. It can also split one of our long verses where the
source breaks it, provided its transliteration and English break at the same
point unchanged. Don't cut a translation at a segment boundary by position:
that is what made the first duas.pro batch inaccurate.

A worked example is in `docs/zikr_i18n_template/ur/`: the template for
Ziyarat Ashura (`G4.json` - 124 verses and 4 instructions such as "Then say
100 times:", each a numbered segment, plus the merits) and the index entries
that go with it (its title, alias title, recording label and reciter).

Fill in the empty strings and copy the files into `assets/zikr_i18n/<code>/`,
then run `rebase`. Keys starting with `_` in a template (`_reference` - each
segment's Arabic and English - `_englishMerits`, `_englishTitles`) are there
to translate from, and never ship: every file under `assets/zikr_i18n/` is
bundled into the app, and the reference would copy the zikr into it a second
time. `rebase` strips them, along with the empty strings of anything left
untranslated, so a partly translated file is safe to ship; `check` and
`test/zikr_translations_test.dart` fail on any left behind.

### Shipping a language's zikr translations

1. Put the files in `assets/zikr_i18n/<code>/`, including `index.json` -
   its presence is what makes the app offer the language. Translate every
   title first (see "No English outside English").
2. Add `- assets/zikr_i18n/<code>/` to the `assets:` list in
   `pubspec.yaml` (asset folders are not recursive).
   `test/zikr_translations_test.dart` fails if you forget, and also checks
   every file is well-formed, names a real zikr and is pinned.
3. Run `python3 scripts/zikr_i18n/zikr_i18n.py rebase` and then
   `check <code>`.
4. For the website, add the language to `PAGE_LANGUAGES` in
   `scripts/generate_zikr_seo_pages.js` (the page's headings and
   description, reviewed like any new string) and to `zikrPageLanguages` in
   `lib/utils/deep_links.dart`.

### Zikr pages on the web

Search engines read the HTML `scripts/generate_zikr_seo_pages.js` writes,
not what the Flutter app paints, so the web reader's translations are
invisible to them. The generator therefore writes, beside each English
`/zikr/<slug>`, a page per language at `/<code>/zikr/<slug>` (and a list at
`/<code>/zikr`): the Arabic with that language's translation, French with
the transliteration too, all versions tied together by `hreflang`. For now
only the zikrs listed per language in `TRANSLATED_PAGE_UIDS` get one: the
well-known duas, ziyarats and surahs whose translation in that language
comes from a published source above, not from the machine-translation
batches - Google already declines to index much of the site, so this
starts with the pages most likely to earn it. Add a uid there when a
published translation lands; widen the list once these are indexed. A
listed zikr still needs 90% of what can be translated translated
(`MIN_TRANSLATED_SHARE`). Arabic has none, since its overlay translates only
the instructions around the Arabic. The generator numbers segments with a
port of `zikr_i18n.py`'s parser - keep the two in step.

The web app opens `/<code>/zikr/<slug>` as the zikr, read in that language
for the rest of the visit unless the reader has picked a translation
language (`LanguageProvider.followLinkTranslationLanguage`, never saved).

## Calendar events (`assets/events_i18n/<code>.json`)

The Islamic calendar's events (`assets/events.json`) are translated per app
language in `assets/events_i18n/<code>.json`, keyed like events.json by
hijri `"MM-DD"`:

```json
{"02-07": {"content": "...", "title": "..."}}
```

- `content` replaces the English text the Calendar page shows for the day,
  with the same paragraphs (`\n\n`) and lines (`\n`).
- `title` is the day's event(s) as one short line - no year, no epithet -
  for Home's Coming up row, the calendar's screen-reader labels and the
  home screen widgets. English cuts that line out of `content` with regexes
  that only read English (`widgetEventText`), so every translated day needs
  its own.

Arabic, Urdu, Persian and Gujarati ship a file. They follow the app
language (`CalendarEvents.load`); a day missing from the file stays English, and `color` always comes from events.json.
`test/calendar_events_test.dart` checks each shipped language covers every
day with matching paragraphs and no English left. If you edit events.json,
edit each translation's `content` and `title` for that day too.

## Hadith of the day (`assets/hadith_i18n/hadith.json`)

English keeps its own collection (`assets/hadith/`). In Arabic, Urdu,
Persian and Gujarati the Home card draws from a separate, smaller collection
of hadith carried in their **Arabic original**, each with a **published**
translation where one exists (Nahj al-Balagha: Mufti Jafar Husain's Urdu,
Mohammad Dashti's Persian, the Haji Naji Trust's Gujarati). Arabic readers
see the Arabic alone, everyone else the Arabic and then its translation,
each with the reference in their language. Which language follows the app
language. **Only English and French readers (any language outside
`localizedHadithLanguages`) see the English collection**: if the
collection cannot be read, the card is hidden rather than shown in English.

Each entry has `id`, `speaker` (a key of `speakers`, whose attribution -
"قال أمير المؤمنين (ع)", "امیر المومنین (ع) نے فرمایا" - the app puts in
front, so it is never part of the text), `ar`, `ur`, `fa`, optionally `gu`,
and `source` (per language). Every entry has Urdu and Persian. Gujarati has
only the hadith its published translation covers (so far the 50 from Nahj
al-Balagha), and a Gujarati reader is only shown those; never fill a gap
with a translation of our own. Its `source` gives the Gujarati edition's
own saying number, which can differ from the Arabic's (the `id`). Where each text was taken from is recorded per id in
`scripts/hadith_i18n/provenance.json`, which is not bundled. An entry may
set `"muharram": true` to be shown from 1 Muharram to 8 Rabi' al-Awwal
instead (none do yet; without them, those days show the general ones).
Copy Arabic verbatim from a reliable text, never retype it.

## Quran collections (`lib/data/quran_collections_i18n.dart`)

The Quran screen's Collections - the duas of the Quran, the verses about
Imam Ali (a.s.) and Imam al-Mahdi (a.t.f.s.), and the prophets' stories -
keep their English in `lib/data/` (`quran_duas.dart`,
`quran_ali_verses.dart`, `quran_mahdi_verses.dart`,
`quran_prophet_stories.dart`). `lib/data/quran_collections_i18n.dart` lays
each other language over it, keyed by the entry's first verse (`"2:127"`);
the prophets' headings are keyed by the English heading. It follows the app
language, and covers the verse menu's note on those verses too.

Outside English a Quran dua is listed by its Arabic opening words
(`QuranDua.arabic`, copied from the surah's own text) instead of their
transliteration. `test/quran_collections_i18n_test.dart` checks every
language covers exactly the entries there are, with no English left: add,
change or remove an entry in one of the data files and do the same for each
language.

## Learn Namaz (`assets/prayer_guide_i18n/<code>.json`)

The prayer guide's text, by the keys of the English
`assets/prayer_guide.json`. Every language needs every key
(`test/prayer_guide_test.dart`), except that Arabic has no `recite.*`: those
are the meanings of the Arabic, shown in the translation language while the
instructions follow the app language. It is religious instruction, so a
changed line follows its source in `docs/PRAYER_GUIDE.md`, not only the
English.

## Place names (`assets/cities_<code>.tsv`)

The city picker's list (`assets/cities.tsv`, ~6,000 cities, offline) has a
names file per language, line for line with it: each city, country and
province in that language. `CityRepository` loads the one for the app
language, so the picker, the city's prayer-times page and a chosen city's
label on the prayer card show no English; the search finds a city by its
name in either script ("کربلا", "Karbala"). A place the file has no name
for falls back to English.

The reviewed source is `scripts/city_names/<code>.tsv`, keyed by GeoNames id,
with where each name came from: Wikidata labels and GeoNames for most,
Unicode CLDR for countries, and `tr`/`fix` for names transliterated or
corrected by hand, which later runs never overwrite.

```
python3 scripts/build_city_names.py --dir DIR   # gather; empty names = worklist
python3 scripts/build_city_list.py --dir DIR    # write cities.tsv + cities_<code>.tsv
```

Run both from the same GeoNames dumps (`--dir`), since the names files follow
the list's order. A new language needs an entry in `LANGUAGES`/
`NAME_LANGUAGES` there, its gaps filled, and its asset in `pubspec.yaml`.

The place name from GPS is looked up online (bigdatacloud) in the app
language, and both it and a chosen city are named again when the language
changes (`LocationService.relabelForAppLanguage`). When the lookup can't be
reached, the fix is named after the nearest city of this list within 100 km
(`CityRepository.nearest`), in the app language, unless the stored name was
given for a spot within 10 km of it and in that language
(`_nameFromCityList` in `lib/constants.dart`).

## Urdu font

Urdu is set in Nastaliq (Google's Noto Nastaliq Urdu), always - there is no
font choice for it. The theme switches to it (`LanguageProvider.usesUrduFont`)
when the app language is Urdu, or the translation language is and the app is
in English, Gujarati or French; a Persian or Arabic app keeps its Naskh menus, so
Urdu zikr translations there stay in the system font. Arabic text names its
own font (Qalam or Scheherazade) and is unaffected.

`scripts/build_urdu_font.py` makes `assets/fonts/noto-nastaliq-urdu.ttf`
(licence beside it) from Google's file: Arabic-script letters only, so
English words and 0-9 in Urdu text keep the system font (the theme names it
after the Urdu font), and drawn at 80%, as Noto's tall Nastaliq collides
between lines at full size at the app's ~1.3x line heights. It is loaded on
demand by `lib/utils/urdu_font.dart` rather than listed under `fonts:`, so the
web build doesn't download it for readers who never see Urdu.

## Not covered yet

- **A juz** (the Quran read by juz rather than by surah) is assembled from
  the surahs and has no content file of its own, so it has no translation:
  outside English it shows the Arabic alone.
- **Other content**: library books, the holy sites in `lib/data/` and the
  What's New notes are English content, not UI text, and would each need a
  translation overlay of their own.
- **Fonts**: Persian, Arabic and Gujarati text uses the platform's system
  fonts.
- **Right-to-left polish**: Flutter mirrors layouts automatically for an
  RTL app language, but ~85 spots use left/right-specific padding or
  alignment (`EdgeInsets.only(left:)`, `Alignment.centerLeft`) and should be
  checked once Urdu, Persian or Arabic app text ships.
- **Background isolates**: the Azan alarm callback runs before
  `LanguageProvider` exists, so its media-notification title is English.
- **Flight times** are formatted by hand (`lib/utils/flight_formatting.dart`)
  with English month and weekday abbreviations.
- **Cross-device sync**: both language choices are per device; they are not
  part of the synced reading preferences.
