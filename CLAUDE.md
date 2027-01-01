# Project notes for Claude

## Subagents: pick the cheapest model and effort that will do the job

- **Do it inline when you already hold the context** or it is a handful of
  commands (a script run, a few greps, a small edit). A subagent starts cold
  and re-reads what you already know, so spawning for small work costs more.
- **Delegate large, separable work**, and on every `Agent` call set `model`
  and `effort` explicitly to the cheapest pair that will do it reliably:
  - broad read-only searches, counting, listing -> `Explore` on `haiku`,
    `low` effort;
  - mechanical bulk work with a clear spec (renames across files, batch
    edits, filling templates, first-draft titles) -> `sonnet`, `medium`;
  - judgement-heavy work (Arabic proofreading, zikr translation quality,
    religious-content accuracy, architecture, tricky debugging) -> `opus`,
    `high`.
- Give each agent a self-contained prompt: the files, the exact task, the
  conventions it must follow (point it at this file and
  `docs/TRANSLATIONS.md`), and the output you want back - conclusions or a
  summary, not file dumps.
- Split big jobs into independent batches and run them in parallel; review
  what comes back before committing it.

## TODO / follow-ups

- **Ziyarat Guide: open to everyone (2027-01-01), in the next release.** The
  places pilgrims visit (regions -> cities -> shrines), each shrine linking
  its ziyarats in the zikr corpus, with about, burials, tips, directions and
  tappable shrine plans; the guide's text is in all languages but Roman
  Urdu, which reads it in English. It replaced the Ziyarats list's "Ziyarat
  of Hijaz, Iran & Iraq" row, removed as hardly used.
  Left, none of it blocking: the owner's device check, the review items in
  `docs/ZIYARAT_GUIDE_REVIEW.md`, and verses still without a published translation. The
  checklist is "What's left" under "Status and resume here" in
  `docs/ZIYARAT_GUIDE.md`; read it, and "Before a batch" there, before
  resuming.

- **Aamaal Tracker: built, not tried on a phone yet.** Checklists for the
  special nights, days and months, with a card on Home when one is on, plus
  the reader's own daily list (off until started; the five prayers only if
  added, owner 2026-12-25). Read `docs/AAMAAL_TRACKER.md` before touching its
  content: every act quotes a line of the app and was checked against
  Mafatih. Left: the owner's look at the content, and a check on two signed-in
  devices (tick on one, open the other). Ideas not built: a reminder on
  the night, a What's new entry, a home screen widget.

- **Khatm Together (shared khatm): built, not deployed.** A khatm read by a
  group, a juz each, from a link; no sign-in; open to everyone (owner,
  2026-12-27). Read `docs/SHARED_KHATM.md` first. Left, in this order: deploy
  the Firestore rules and the `pruneSharedKhatms` function, then the web app
  with or before the store releases (Ramazan is about 8 Feb 2027); a What's
  new entry; the stores' privacy forms; a try on two phones. After touching
  its rules or what it writes, run the tests in `scripts/firestore_rules`.

- **Quran Circle: server live, app not released.** One person recites and everyone
  else's page follows the verse, from a link; no sign-in; the host can pass the
  turn; open to everyone (owner, 2026-12-31). Read `docs/QURAN_CIRCLE.md`
  first. Its server is a Cloudflare Worker of its own (`cloudflare/circles/`),
  not Firebase, so that it can never run up a bill (owner, 2026-12-31). It is
  deployed at `circles.shiacompanion.app` (2026-12-31). Left, in this order: a
  try on two phones and a browser; the web app with or before the store
  releases (Ramazan is about 8 Feb 2027); a What's new entry; the stores'
  privacy forms. Its name stays Halqa-e-Quran in Urdu and Roman Urdu
  (owner, 2026-12-31; not Mehfil or Quran Khaani). After touching the server or
  what the app sends it, run the tests in `cloudflare/circles`.

- **Islamic centers: admin-only, not shipped.** Home
  suggests the nearest center from a directory (`islamic_centers/directory`
  in Firestore, edited in the admin *Centers Directory*). Following a center
  reads its public Google Calendar (iCal) on the device and shows its
  programs on Home and in *Center Programs*. The directory is built by
  `scripts/islamic_centers/build_directory.py` (451 centers, 23 with working
  calendars on 2026-12-24) but not uploaded yet. Left: deploy the rules, the
  owner's review of its `REPORT.md`, `upload.js --write`, a check on a phone,
  then ungate `centerProgramsEnabled`. More centers go in `seeds.tsv`;
  `to_check.tsv` has 51 from I.M.A.M.'s list that nothing else confirmed.
  The steps are under "Shipping it" in `docs/ISLAMIC_CENTERS.md`, with ideas
  for later (reminders, account sync, a shareable center link).

- **Missing-zikr restoration: done (2026-12-23).** Every unfavorited uid is
  restored or retired except `I49`, `I100`, `I101` and `I107`, left out on
  purpose; see `scripts/RESTORING_MISSING_ZIKRS.md`, whose tools
  `scripts/zikr_arabic/duas_org.py` and `scripts/zikr_arabic/translit.py`
  serve any new entry.

- **Restored zikrs that came back cut down: review done, translations
  and small gaps left.** Pass 7 (`e72d1bb3`) and `4c29a341` shipped stubs;
  all 29 are rebuilt (PR #362, #382), the owner's decisions are applied (PR
  #411), review items 1-5 were checked against Iqbal al-A'mal and the
  vowelled Mafatih (PR #430), and Iqbal's long first-night dua is AA22 tab 6
  (PR #430). Still open, under "Still open after the owner's review" in
  `scripts/RESTORING_MISSING_ZIKRS.md`, in this order:
  - translations (item 6): 15 entries (AA22, AA18, AA49, E42, AA48, AA31,
    E84, E41, F15, X10, E146, AA43, E63, X15, AC6) have **no** translated
    segment in any language, ~1,550 segments each; Urdu can come from the
    Urdu Mafatih;
  - `silah.py` edge cases (item 8);
  - for a human with the book: AA22 tab 6's doubtful readings (item 1).
  Check any restored entry with
  `python3 -I scripts/zikr_arabic/source_check.py . <uids>` before shipping it;
  `test/zikr_source_check_test.dart` fails on anything new it flags until
  you accept it with `source_check.py . baseline` (see "The check" there).

- **Zikr Arabic proofreading: the pass is done (PR #692, 2026-12-27).**
  Left to check:
  - the fifteen Munajat (H1-H15) were compared word by word with three
    vowelled Mafatih texts (mafatih.duas.co, lechiisme.com, fa.wikisource)
    and corrected, Arabic and transliteration (2026-12-30). Kept, as sound
    words the English follows, though all three read otherwise: H4 سَعِدَ
    (سَعَدَ), H8 طَلِبَتِيْ (طَلَبِىْ), H9 شَآئِقَةٌ (شَآئِفَةٌ);
  - E155 has `وَانْعِشْ` where E17 has `وَانْعَشْ`; no source was found;
  - AN1 writes the article without a sukūn (`الحُجَجِ`).

- **Sahifa Sajjadiya (2026-11-12): in the app, a few readings to check.**
  The 54 supplications are a group at the top of Duas (`E~AS0`, opening
  the `AS` list). AS2-AS54 are Arabic and Chittick's English from the
  library copy (al-islam.org), one line per numbered verse, with
  machine-drafted transliteration proofread line by line by agents. AS1
  (an old "Dua No. 1") is Sahifa 1; Sahifa 7 is E9 (Dua Amaan, now split
  into verses), and 43-45 are AA21/AA48/AA49 - aliases in the group.
  Still worth a human with a printed Sahifa:
  - variant readings left as the source has them: AS20 بِالنَّظَرِ (Chittick's
    "ingratitude" fits بِالْبَطَرِ), AS37 شَكَرْتَهٗ (passive شُكِرْتَهُ?),
    AS16 الْخَلَائِقُ كُلُّهُمْ, AS24 الْحَفُوفِ (الْحُفُوفِ?);
  - English from the source with a dropped clause (AS19 verse 8) or odd
    words (AS39 "Senders", AS33 "chose", AS42 "He delivered");
  - AS6 (morning and evening) has no `day` tag; AS46/AS48 are tagged Eid
    and Friday, AS47 Arafah;
  - Urdu/Gujarati name the book صحیفہ سجادیہ / સહીફએ સજ્જાદિયા; the older
    titles said صحیفہ کاملہ / સહીફએ કામિલા. E9's translated titles
    ("Dua Amaan") are not what Arabic/Persian readers call Sahifa 7.

- **Zikr translations: Urdu has the first famous duas; Persian and
  Gujarati have none yet.** See `scripts/zikr_i18n/SOURCES.md` for what is
  done, which sources were turned down and why, and what's next. Since
  2026-11-27 many more zikrs ship as machine translation in all four
  languages; "Machine translation" in `SOURCES.md` lists them and the rules
  each MT batch follows (also in `docs/TRANSLATIONS.md`). The rest:
  - Urdu for Jamia Kabira (no trustworthy deck), and for Abu Hamza, Arafah
    and Jawshan Kabir (decks exist). The Urdu Mafatih on mafatih.duas.co
    supplied Dua Ahad, Ziyarat Warith, Istighatha, Adeela, Arbaeen,
    Ziyarat Aal-e-Yasin, Munajat Shabaniyah and Dua Alqama; its pages scrape
    cleanly into `deck_source.py` rows (Arabic/Urdu box pairs);
  - Persian beyond the nine famous duas (PR #326), G12 and the Quran:
    Ansarian's Mafatih on erfan.ir loads
    from the user's Mac but not from cloud sessions;
  - Gujarati: G1 Ziyarat Aal-e-Yasin complete (Jafri Library book 6687
    decoded from LMG-Arun); Y4 (book 84725) PDF obtained with text layer in
    legacy "Gujrati" font, decode pending; E8 not in Jafri catalog;
  - merits notes.

- **French: shipped throughout; most zikrs are machine translation.**
  `app_fr.arb`, the Quran collections' notes, the Sajdah rulings, the city
  picker's names and the Wear OS strings are French (reviewed by
  independent agents), and the Quran is Fakhri's Shia translation
  (`assets/zikr_i18n/fr/`, built by `scripts/zikr_i18n/quran_fr.py`,
  2026-11-20). Kumayl, Ashura, Tawassul, Kisa, Nudba, Iftitah, Abu Hamza,
  Sabah, Warith, Aal-e-Yasin, Arbaeen and Jamia Kabira are French from
  lechiisme.com's French Mafatih (2026-11-20; WordPress API, reachable
  from cloud sessions too). The other zikrs, the calendar events, the
  hadith of the day and the Ziyarat Guide are machine translation
  (2026-12-25); anything untranslated reads in English
  (`readsEnglishWhereUntranslated`, "French" in `docs/TRANSLATIONS.md`).
  Left:
  - the owner's call on the rights to Fakhri and to the French Mafatih:
    neither lenoblecoran.fr nor lechiisme.com states a licence, and
    lechiisme names no translator (`scripts/zikr_i18n/SOURCES.md`,
    "French");
  - the rest of the French Mafatih: the next duas are listed under "Still
    on the site" in SOURCES.md (Jawshan Kabir, Mujeer, Simat, Asharat,
    Adeela, the fifteen Munajat, Arafah, Sahifa Sajjadiya...);
  - a French reader's look at the looser book renderings the drafts kept
    (listed in SOURCES.md);
  - French files for E98, E145 and G32;
  - French weekly phrases are lower case (`occasionWeekly`...) and each
    label's clause gets its capital from `capitalizeFirst`; a day of the
    month goes through `dayOfMonthLabel` (`1er` in French), a civil
    "d MMMM" through `civilDayMonth` - keep new
    date and occasion code on both;
  - owner questions: 11:86 Baqiyyatullah as « le reste d’Allah », 98:7
    « tes chiites » (Collections notes); Najaf, Karbala, Mashhad kept in
    their English spelling in app text and city names (`fix` in
    `scripts/city_names/fr.tsv`) rather than Nadjaf, Kerbala, Machhad.
    Most city names have no `gn`/`tr` fill-in: ~1,100 places show their
    English, which French mostly spells the same.

- **Roman Urdu: app text, the whole Quran, the famous duas, the taqibaat of
  the five prayers, the weekday duas and ziyarats, the Munajat and the Shaban
  and Ramazan entries and the end of Rajab and the most-opened namaz and
  ziyarats shipped (216 zikrs besides the Quran).**
  Each is respelled from the Urdu by `docs/ROMAN_URDU.md` (the list is under
  "Roman Urdu" in `scripts/zikr_i18n/SOURCES.md`, 2026-12-29); every other
  zikr reads in English. Next, when wanted: any other entry with an Urdu file
  in `assets/zikr_i18n/ur/` and none in `ur_Latn/`, the most-opened first, by
  "Drafting a batch" in `docs/ROMAN_URDU.md`. It needs no app code. Open:
  - smaller doubts about the Urdu, listed in PRs #696-#702 and under "Doubts
    left" in SOURCES.md;
  - two want a new Urdu translation, not a respelling: AA1's merits lack
    the English's opening paragraph (Persian, Arabic and Gujarati too), and
    Y9:11-13 reads as one person where the Arabic speaks of the Imams;
  - the merits' place of revelation for Al-Hajj, Ar-Rahman (both say Makki)
    and An-Nas (Madani) differs from the usual print, but sources disagree.

- **Reader controls: decide at the end of January 2027 (owner, 2026-12-31).**
  Whether Auto-scroll should take Counter's place on zikrs too; few know it
  exists. Over the Quran it has a button already, Bookmark not being there.
  Run `python3 -I scripts/usage_report.py`, then again with the `--versions`
  it names (docs/analytics.md, "Reading the numbers"): who counts rather than tries the counter, and on which zikrs.
  `counted` (event) and `favorites_count` (user) are registered in GA4 since
  2026-12-31. Turned down: a heart in the top bar (no room for
  the title), a setting to choose the buttons, a bigger largest Arabic size.

- **Synced-data managers: one read per launch left on the table, on
  purpose.** Bookmarks, saved verses and verse notes now replay their queue in
  one transaction and record removals (`lib/utils/sync_removals.dart`), so a
  late offline save no longer resurrects an item (2026-12-22). `loadX()` still
  does a `get()` before attaching its listener: reading through the listener
  alone would make every offline launch wait out the 8-second timeout, since
  a listener cannot tell "offline" from "slow" as `get()` does.

- **A Taqibaat tile in Home's Today: waiting for room (owner, 2026-12-25).**
  One tile that follows the prayer times ("Taqibaat of Namaz-e-Fajr" in the
  morning, and so on). Held because the phone's strip is already crowded:
  first find a way to show more of Today's tiles on a phone, then add it.
  What the usage says (GA4 `zikr_view` by `source` and hour):
  - 85-95% of the opens of D3, D5, D7, D9 and D10 (Fajr, Zuhr, Asr, Maghrib,
    Isha) come from the lists, almost none from favorites or Today: about 45
    a day for Fajr's, 23-30 for each of the others. D2 (after Fajr, ~40) and
    D12 (sustenance, ~32) are the same.
  - They are opened at prayer time. In India and Pakistan (14 Oct - 24 Dec)
    61% of Fajr's opens were from 5 to 8 am, Zuhr's and Asr's both mostly
    from noon to 4 pm, Maghrib's and Isha's both mostly from 5 to 8 pm. So
    readers pray Zuhr with Asr and Maghrib with Isha: offer each pair
    together, not Asr's only from Asr and Isha's only from Isha.
  - Today's order and its reasons are in `docs/DESIGN_SPEC.md`, "Home",
    Today (`todayPicks` in `lib/pages/home/today_section.dart`).

- **Prayer calculation method: follow-ups.** Settings' Calculation method
  (`lib/utils/prayer_calculation_method.dart`) is Automatic by the prayer
  location's country: Iraq gets the holy shrines' 18° Fajr / 4° Maghrib
  (the Imam Ali shrine's PrayTimes.js and alkafeel.net's times, checked
  2026-11-21), Iran the University of Tehran, everywhere else Leva. Open:
  the Imam Husayn shrine's times were never read (its site hid them from a
  headless browser) - check they agree; and if readers still ask to edit
  times, a per-prayer minute adjustment (`PrayerTime.tune`) on top of the
  method, not hand-typed times.

- **Hijri months: publish announced month starts (step 3).** Settings'
  "Automatic" (the default unless someone had moved the date by hand)
  predicts each month's start from naked-eye crescent visibility at the
  reader's location (`lib/utils/moon_sighting.dart`, Yallop's criterion).
  Every Hijri date goes through `hijriForCivilDate` in
  `lib/utils/hijri_date.dart`, so announced dates can override it in one
  place. The idea is a small Firestore doc of month starts per region
  (e.g. from Sistani's office), applied on top of the prediction. Someone
  has to fill that doc in each month.

- **Gujarati for the other famous duas: in progress.** Kumayl (E31) and
  Jamia Kabira's first 99 segments (G13) are done from duas.org's decks
  (`scripts/zikr_i18n/lmg_arun.py`). Hadith al-Kisa (E14), Ziyarat
  Ashura (G4), Ziyarat Warith (G6), Sanamay Quraish (E37) and Munajat
  Amir al-Mu'minin (H17) are done from Jafri Library PDFs
  (`scripts/zikr_i18n/gu_pdf.py`). See `scripts/zikr_i18n/SOURCES.md`.
  - Jafri Library (jafrilibrary.com, Gujarati is `?language=5`) is the
    easiest source. Its PDFs download from a browser without signing in.
    It also has Aal-e-Yasin, Munajat Shabaniyah, the rest of Jamia Kabira,
    Nahiya and Tauba (book numbers in SOURCES.md).
  - Still no Gujarati source for Dua Tawassul (E24, asked for twice), or
    for E16, E92 and I29.
  - Don't use the Haji Naji Trust's "Mukhtasar Mafatih al-Jinan" PDF
    (Tohafa-e-Saiyada, `book_96.pdf`, 2,077 pages).
    - Its translations are Urdu written in Gujarati script, e.g.
      "અય અલ્લાહ! મેરે દિલ પર હિજાબ હૈ". That doesn't match the app's Gujarati
      Quran, which is in Gujarati.
    - Its Arabic is only spelled out in Gujarati letters.
    - It is set in two legacy 8-bit fonts that `gu_quran_decoder.py` doesn't
      cover.
  - Use **"જન્નતની ચાવીઓ"** instead (Keys of Paradise, compiled by Maulana
    Rizwanali Palsaniya) on web.hajinaji.com.
    - Book overview:
      `web.hajinaji.com/books/overview/alFYUkZPQ01hbDV3ZWZHVnU4VWFuUT09/1/12`.
    - It has Kumayl, Nudba, Tawassul, Ahad, Hadith al-Kisa, Ziyarat Ashura,
      Warith, Aminullah, Aal-e-Yasin and Munajat Shabaniyah as Unicode
      chapters.
    - Its chapter titles are Gujarati ("નમાઝે ઝોહર પછી પઢવાની દુઆ"). Its dua
      translations haven't been seen yet, so confirm they are Gujarati too.
    - Its chapter pages need a sign-in (Google or a phone code), so a cloud
      session can't read them. Get its text from the user (a PDF or an
      export from the HajiNaji app), then follow PR #281's workflow.
  - The same site's "દુઆએ નુદબા", "દુઆ-એ-ઈફ્તેતાહ" and "ઝિયારતે આશુરા અને
    તેના ફાયદા" are single-dua books worth checking for Gujarati too.

- **Android smart actions: untested on a device.** Google Assistant's App
  Actions (`res/xml/shortcuts.xml`, `SmartActions.kt`, `SmartActionsService`
  in Dart: open a feature, search, play/open a dua or playlist by name) and
  a playlist's "Add to Home screen" only compile and unit-test here. Pinning
  can be checked on any phone; the App Actions need the App Actions Test
  Tool in Android Studio, then a Play Console upload for Assistant to pick
  them up, and whether Gemini honours them as Assistant did is not known.
  `shortcuts.xml` has no `<shortcut>`s on purpose: the actions under the app
  icon are `AppShortcutsService`'s (quick_actions), whose
  `setDynamicShortcuts` replaces every dynamic shortcut. A debug build has
  its own `src/debug/res/xml/shortcuts.xml` (its package differs) -
  `test/android_shortcuts_test.dart` keeps it in step.

- **Wear OS app: shipped.** `android/wear` is a standalone
  Gradle build (Compose for Wear OS: prayer times, calendar, tasbeeh, a tile,
  complications) fed from the phone over the Data Layer by `WearSync`, which
  stays dormant until a watch has the app. `internal-testing.yml` with
  *platforms* `wear` uploads it to Play's `wear:internal` track, in its own
  version-code range (100000+); see `docs/WEAR_OS.md`. Its UI strings
  live in `android/wear/app/src/main/res/values*/strings.xml` - keep all seven
  languages in step there.

- **Move iOS to Swift Package Manager before the next Firebase update.**
  Firebase has deprecated CocoaPods: no new Firebase iOS versions go to
  CocoaPods trunk after October 2026, and `pubspec.yaml` still sets
  `enable-swift-package-manager: false`. The eMudhra fix (PR #410) already
  showed the gap: Firebase iOS 12.19.3 reached trunk only as `Firebase`,
  `FirebaseCore` and `FirebaseFirestore(Internal)`. The next Firebase security
  fix may not reach CocoaPods at all. To switch:
  - turn the flag on;
  - check that every iOS plugin supports SPM, including the app's own targets
    (widgets, watch app, watch widgets);
  - keep `geolocator_apple`'s `BYPASS_PERMISSION_LOCATION_ALWAYS` define from
    the Podfile's `post_install`;
  - make sure Crashlytics' dSYM upload still runs.

  It needs a Mac or the `iOS build` workflow to verify; a cloud session can only
  resolve pods, not build. To run `pod install` on Linux (about 3 minutes):
  - `gem install cocoapods json` (json 3.x, so plugin checksums match a
    Mac's), `apt-get update && apt-get install rsync`;
  - run it with `LANG=C.UTF-8 RUBYOPT=-EUTF-8 pod install --allow-root`;
  - create empty `ios/` and `ios-release/` `Flutter.xcframework` dirs under
    `/opt/flutter/bin/cache/artifacts/engine/` for Flutter's post-install
    hook, and remove them afterwards;
  - commit only `Podfile.lock`, never the Linux-rewritten `project.pbxproj`,
    and put back the checksum of any pod whose version did not change
    (AppAuth, GoogleSignIn and GTMAppAuth come out different on Linux).

- **Drop the material_ui stopgaps once dependencies catch up.** Flutter
  3.47 moved Material and Cupertino into the `material_ui` and
  `cupertino_ui` packages; the app imports those, never
  `package:flutter/material.dart`. Two temporary pieces remain:
  - `LegacyMaterialBridge` (`lib/widgets/`) in `main.dart`'s `MaterialApp.builder`, with
    `romanUrduLegacyDelegates` in `lib/l10n/roman_urdu.dart`
    (and `legacy.Theme.of` in `lib/utils/reader_style.dart`), because
    `flutter_markdown_plus` and `fl_chart` still read the framework's
    `Theme`. Remove them once both depend on `material_ui` (neither does as
    of 2026-12-27: `flutter_markdown_plus` 1.1.0, `fl_chart` 1.3.2).
  - `findTooltip` (`test/helpers/finders.dart`) instead of `find.byTooltip`,
    which misses `material_ui` tooltips with `excludeFromSemantics`. Go
    back once flutter_test recognises them.

## Translations

The app is set up for Urdu, Persian, Arabic, Gujarati, French (app
text only) and Roman Urdu (`ur_Latn`, the Urdu in English letters); see
`docs/TRANSLATIONS.md`. **Never hardcode user-facing English in Dart**: add
it to `lib/l10n/app_en.arb` and read it with `context.l10n.key` (or
`L10n.current.key` where there is no `BuildContext`), then run
`flutter gen-l10n` (`flutter pub get` does it too). The generated
`lib/l10n/app_localizations*.dart` are gitignored - never commit them.
**A PR that adds or changes a key adds it to every `app_<code>.arb` too**
(Urdu, Roman Urdu, Persian, Arabic, Gujarati, French), in the same PR, using the wording those
files already use for the same ideas; `build/untranslated_messages.json`
(written by `flutter gen-l10n`) should list none of the new keys. See
"Keeping translations in step" in `docs/TRANSLATIONS.md`.
**Before committing new or changed strings, have an independent agent
review them in every language** - a fresh subagent per language
(`opus`, `high`) that did not write them, given
`python3 -I scripts/l10n_changed_keys.py --lang <code>`'s output; see
"Every new string is checked by another agent" in `docs/TRANSLATIONS.md`.
Analytics labels, `trackScreen` names, preference keys and `debugPrint` text
stay English literals. Zikr translations are overlays in
`assets/zikr_i18n/<code>/` keyed by **segment number** (each verse, standalone
line and tab label of a zikr, numbered 0, 1, 2...), never by English text -
see "Zikr content" in `docs/TRANSLATIONS.md`. **Outside English the reader
sees no English at all**: untranslated lines, merits and labels are hidden
(the Arabic alone shows), and transliteration is off. French and
Roman Urdu are the exceptions (`AppLanguage.readsEnglishWhereUntranslated`):
a zikr with no file in them reads wholly in English, and transliteration
stays. Correcting the Urdu of a zikr that has a `ur_Latn` file means
correcting that file too. If you change the
content of a translated zikr (one with a file under `assets/zikr_i18n/`),
run `python3 scripts/zikr_i18n/zikr_i18n.py rebase` and commit what it
renumbers; `test/zikr_translations_test.dart` fails until you do.

## Zikr title conventions

Titles (`assets/zikr.json` *and* the matching `assets/zikr/<uid>` file's
`title` - keep both in sync) were normalized in one pass on 2026-09-27. New
entries should follow the same house style:

- **Surahs**: `"N: Name Arabic"` using Quran.com's English transliteration
  with a capital `Al-`/`An-`/`Ash-`… prefix (e.g. `2: Al-Baqarah البقرة`,
  `36: Ya-Sin يس`).
- **Title Case**, with honorifics spelled out consistently: `(s.a.w.a.)` for
  the Prophet, `(a.s.)` for Imams/prophets, `(s.a.)` for Lady Fatimah, Lady
  Zainab etc., `(a.t.f.s.)` for Imam al-Mahdi.
- **Most common English spelling, not a letter-by-letter Urdu/Persian
  romanization** - except Ramazan, kept deliberately as the audience's own
  spelling: Muharram, Dhul Qa'dah, Dhul Hijjah, Jumada al-Awwal/al-Akhirah,
  Ashura, Ghadir, Eid al-Adha, Ziyarat (never Ziyaarat/Ziyarah), Ziyarat
  Warith, Aal-e-Yasin, Jamia Kabira, Aminullah,
  Munajat, Istikhara, Taqibaat, Nafilah, Watr, Namaz-e-Ayat, Zuhr, Maghrib,
  Wudu, Aamal, Husayn,
  Muhammad, Musa, Reza, Zayn al-Abidin, Fatimah al-Zahra, Amir al-Mu'minin,
  Hadith al-Kisa, Ayat al-Kursi.
- Named duas drop the Urdu izafat: `Dua Ahad`, `Dua Nudba`, `Ziyarat
  Ashura` (not `Dua-e-…`/`Ziyarat e …`); `Namaz-e-X` keeps its hyphens.
- **Retitling never changes a `slug`.** Slugs keep the old spelling so old
  links resolve, and search (`filterDataSearchResults`'s `slugsFor`) matches
  slugs too, so someone typing the old spelling still finds the entry.
