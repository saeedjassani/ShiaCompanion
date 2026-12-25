# Learn Namaz: the prayer guide

A step-by-step guide to the five daily prayers for someone who has never
prayed, opened from its own tile in All features (`prayer_guide`). It
follows Ayatollah Sistani's rulings, and says so on its first page.

No scholar has read it; the owner accepted the text and the photos as they
are on 2026-12-24. "Judgement calls" below lists the points where a scholar
might word something differently.

## What is where

| Piece | File |
|---|---|
| The steps and their order, per prayer (pure Dart) | `lib/models/prayer_guide.dart` (`PrayerStepKind`, `prayerSteps`) |
| English text, and the Arabic and transliteration of what is said | `assets/prayer_guide.json` |
| The same text in the other languages | `assets/prayer_guide_i18n/<code>.json` |
| Loading | `lib/services/prayer_guide_repository.dart` |
| Pages: landing, a prayer, wudu | `lib/pages/prayer_guide/` |
| The posture photos | `assets/prayer_guide_photos/`, `lib/widgets/prayer_posture_photo.dart` |
| Tests | `test/prayer_guide_test.dart`, `test/prayer_guide_pages_test.dart` |

Buttons and headings are app text (`prayerGuide*` in the ARBs).

- **One definition per kind of step.** A `PrayerStepKind` holds its posture,
  what is said, and how many notes it has. `prayerSteps` only orders them, so
  a correction to ruku reaches every ruku of every prayer. Fajr has 21 steps,
  Maghrib 29, Zuhr, Asr and Isha 37.
- **Text keys**: `step.<kind>.title`, `.text`, `.note.<n>` (the first
  rakaat's second surah reads `step.surah.firstText`); `cue.<name>` says
  when a line is said; `recite.<id>.<line>` is a line's meaning; `wudu.*`,
  `before.*`, `know.*` and `page.*` are the rest. `{prayer}` is the prayer's
  name. The number of notes is in both `PrayerStepKind.notes` and the JSON;
  a test compares them.
- **Two languages at once.** Instructions are in the app language, meanings
  (`recite.*`) in the translation language, as in the reader. Arabic has no
  `recite.*`: it shows the Arabic alone. Any other language must have every
  key, which a test checks.
- **The Quran is never retyped.** Surah al-Fatihah (`A5`), al-Qadr (`A101`)
  and al-Ikhlas (`A116`) are read from `assets/zikr/`, with their translations. The other
  recitations were checked letter by letter against the corpus (`I7`, `I114`
  and others) or, where the corpus lacks them, the pages below.
- **The photos are not mirrored** in right-to-left languages: they show real
  people, and a mirrored tashahhud would put the wrong foot on top.
- **A name in the app text is a photo of one posture**: `PrayerPosture.<name>`
  is `assets/prayer_guide_photos/<name>.jpg`, 840x630.

## Photos

All six are by Sonia Sevilla, taken at one congregational prayer in the Grand
Mosque of Nishapur, Iran, on 13 November 2013 (9 Muharram 1435), and released
under CC0 on Wikimedia Commons. They are cropped to 4:3 and scaled down;
nothing in them is retouched.

| Photo | Commons file `November13,2013 - Muharram 9,1435 - Grand Mosque of Nishapur <N>.JPG` |
|---|---|
| `standing` | 22 |
| `takbir` | 14 |
| `qunut` | 25 |
| `ruku` | 26 |
| `sajdah` | 17 |
| `sitting` | 18 |

CC0 settles the photographer's copyright. It does not speak for the
worshippers, some of whom can be recognised. If one of them, or the owner,
would rather not have it, replace the file: nothing else names it.

## Sources

**Primary:** Ayatollah Sistani, *Islamic Laws* (English),
`https://www.sistani.org/english/book/48/<page>/`. The text here is
paraphrased. Meanings were checked against the translations of the prayer in
his own Persian (`/persian/book/50/54/`), Urdu (`/urdu/book/61/3637/`) and
French (`/french/book/55/2608/`) books.

**Second:** Ayatollah Makarem Shirazi, *Islamic Laws*,
`https://old.makarem.ir/compilation/reader.aspx?lid=1&mid=<mid>&catid=0&pid=61941`.
It agrees on the order of the prayer, the tashahhud, tasbihat, qunut and
salam, and what is said aloud. Where it differs, under "Decisions", the guide
follows Ayatollah Sistani. WikiShia's "Prayer" article was read for the
overall structure. al-islam.org and leader.ir refused automated requests and
were not read.

| In the guide | Sistani, *Islamic Laws* | Page | Makarem (`mid`) |
|---|---|---|---|
| Rakaat of each prayer; travellers | 716 | 2208 | |
| Qibla; covering; pure clothes | 763-764; 775-776; 785-786 | 2218, 2219, 2220 | |
| Azan and Iqamah recommended | 902 | 2228 | |
| Intention | 928-932 | 2230 | |
| Opening takbir, hands to the ears, hearing yourself | 934, 937, 938, 941 | 2231 | 871-878 (36872) |
| Standing; sitting or lying if unable | 944-949, 957, 961, 963 | 2232 | |
| Rising, "bihawlillah" | 952 | 2232 | |
| Fatihah and a second surah; the four sajdah surahs | 964, 969-970 | 2233 | 896-926 (36874) |
| Aloud or quiet; women | 978, 980 | 2233 | 896-926 (36874) |
| Tasbihat or Fatihah, quietly; istighfar | 991, 993, 1000 | 2233 | 896-926 (36874) |
| What is recommended around the surahs; Qadr and Ikhlas | 1003, 1004, 1007 | 2233 | 896-926 (36874) |
| Ruku, its dhikr, stillness, standing after it | 1008, 1014-1016, 1019, 1026, 1029, 1030 | 2234 | 927-943 (36875) |
| Sajdah, its dhikr, the seven parts, sitting between | 1031, 1035, 1036, 1042, 1051 | 2235 | 944-964 (36876-36878) |
| Sitting after the second sajdah | 1061 | 2235 | 947-964 (36878) |
| What the forehead rests on | 1062, 1069 | 2236 | 947-964 (36878) |
| Recommended in sajdah, men's and women's postures | 1077 | 2237 | 977 (36880) |
| Tashahhud | 1086, 1089, 1090 | 2239 | 986-989 (36883) |
| Salam | 1091 | 2240 | 990-991 (36884) |
| Qunut | 1103-1106 | 2243 | 996-1000 (36887) |
| Tasbih al-Zahra after the prayer | 1108 | 2245 | |
| What breaks the prayer: folded arms, "ameen", talking... | 1112 | 2247 | |
| Wudu: washing and wiping | 235, 236, 242, 244, 245, 247-251, 255, 256, 258 | 2154 | 256-278 (36775) |
| Conditions of wudu | 281-283, 289, 290 | 8295 | |
| What breaks wudu | 322 | 2159 | |
| When a bath (ghusl) is needed first; the prayers of menses and nifas | 389, 392-394, 448, 456 | | |
| Prayers not made up after menses, and the one that is | 459, 461, 462 | 2172 | |
| Zuhr before Asr, Maghrib before Isha | 717 | | |
| Clothes: gold and silk for men | 819, 821, 822 | 2220 | |
| Seven parts kept on the ground; nothing between forehead and turbah | 1040, 1046-1048 | 2235 | |

"Where a step does not say aloud or quietly, either is fine" is masala 82 of
his *al-Wajiz* (`https://www.sistani.org/arabic/book/24/1848/`).

## Decisions

- **"Recommended" is marked, obligatory is not.** Anything without the tag is
  needed, except the second salam, whose own line says it is optional. Rulings given as an *obligatory precaution* are stated plainly, as
  obligatory: the guide does not explain the term.
- **One way through.** Where several choices are valid, one is shown and the
  others go in a note: al-Qadr then al-Ikhlas as the second surah (1004), the
  recommended pair, with al-Ikhlas alone for whoever knows only that; so
  كَذٰلِكَ اللّٰهُ رَبِّيْ comes once, before qunut. The four tasbihs rather
  than Fatihah in rakaat three and four, the long dhikr of ruku and sajdah.
- **Wudu says "once is enough, do not wash a third time".** Ayatollah Sistani
  recommends the second washing; Ayatollah Makarem's obligatory precaution is
  against it. Once is right for both.
- **Sitting after the second sajdah** is a step of its own: an obligatory
  precaution for Ayatollah Sistani, only better for Ayatollah Makarem.
- **Women reciting aloud**: Ruling 980 lets women choose, and requires a quiet
  voice where a non-mahram hears it in a situation that is not lawful. The
  guide says both.
- **The second salam** may be left out, and the third is the one that must be
  said (1091).
- **Which hand wipes what**, and wiping the head downwards, are recommended
  precautions (248, 251). The steps give them as the way to do it, and
  `wudu.note.3` says they are only recommended.
- **Left out**: doubts and forgotten parts, congregational and qasr prayers
  (one line on travellers), tayammum, ghusl, the six extra opening takbirs,
  Bismillah aloud in Zuhr and Asr (recommended for men, 1003).

## Judgement calls

Not open items: where to look first if a reader or a scholar questions the
text.

1. **Precautions stated as plain obligations**: the second surah, sitting
   after the second sajdah, not folding the arms, not saying "ameen", washing
   the face downwards, and stillness.
2. **The women's notes**: the sentence on a non-mahram hearing (980), knees
   and hands in ruku, knees first and elbows down in sajdah, feet together
   standing, thighs together in tashahhud.
3. **The qunut's wording** follows Ruling 1105. The corpus (`I114`) adds
   وَمَا تَحْتَهُنَّ, which the guide leaves out.
4. **The second salam** is called optional, with the third as the one that
   must be said (1091). Ayatollah Makarem does not count the second alone as
   enough.
5. **Takbir before the tashahhud** is shown as recommended, read from the
   takbir after rising from sajdah in Ruling 1077; and
   اَلْحَمْدُ لِلّٰهِ was chosen among the phrases recommended there.
6. **اَلْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِيْنَ after al-Fatihah** is shown to
   someone praying alone. Ayatollah Makarem gives it for congregation.
7. **Seeking refuge** sits in a step marked "aloud" in Fajr, Maghrib and Isha.
   The guide does not say that it is better said quietly.
8. **Prayers missed at the edge of a period** (`know.5`) are put in one
   sentence, for menses and nifas alike. Rulings 461-462 have more detail on how
   much time counts.
9. **What breaks wudu** names janabah and istihadah in one line, without the
   detail.
10. **`I4`**, the wudu recitations the guide links to, says sitting is
    necessary during wudu, which Ayatollah Sistani does not list among its
   conditions. That text is older than the guide.

## Changing the text

Edit `assets/prayer_guide.json` and the same key in every
`assets/prayer_guide_i18n/<code>.json`, in one PR, and add the ruling to the
table above. A new step or note also changes `PrayerStepKind`. Have the
translations reviewed as `docs/TRANSLATIONS.md` asks.
