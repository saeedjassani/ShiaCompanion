# Design spec: the 2026 revamp

The agreed look for the home, navigation, reading screens, setup flow and
tools, written so each implementation PR can be checked against it. The
agreed mockups are in [`design/mockups/`](design/mockups/) (one HTML file
per screen, with exact sizes and colours; see its README for which file is
which). They were drawn on the design canvas
https://claude.ai/artifact/AjdZLyGAdFC5faTXco6Um5 (pages **Round 2 · Phone /
Tablet / Web**, the round-1 pages for setup, the city picker, verse
picker, counters and settings, and **Round 3 · Remaining screens** for
search, lists and the other pages still in the old design). Where this file
and a mockup disagree, this file wins.

## Principles

1. **One design on every platform.** Same layout, colours and navigation on
   Android, iOS, tablets and web. Only fonts (system fonts) and small
   platform behaviours (back-swipe, adaptive switches and dialogs) differ.
2. **Built for people who are not tech-savvy.** Words over symbols ("Rakaat
   2 of 4", not "2.–"), visible buttons over hidden gestures (an Edit
   button, not long-press), 44 px minimum touch targets, nothing that moves
   on its own.
3. **Calm.** Warm neutral ground, one brown, one gold. No gradients, no
   tinted-pink surfaces, no decorative circles.
4. **Never a dead end.** Every empty or failed state offers a way forward
   (no location → choose a city; signed out → sign in where the data lives).
5. **Reuse what exists.** Every section on the new home is backed by a
   service the app already has; nothing here needs new backend work except
   the city list.

## Colour tokens

Defined once in a `ShiaColors` theme extension plus an explicit
`ColorScheme` (not `ColorScheme.fromSeed`, which is what tints today's
surfaces pink). Contrast ratios are measured against the token in the
"on" column.

| Token | Light | Dark | Used for | Contrast |
|---|---|---|---|---|
| `ground` | `#F8F5F0` | `#15110D` | Page background | — |
| `readerGround` | `#FBF8F3` | `#15110D` | Zikr / Quran reading background | — |
| `surface` | `#FFFFFF` | `#221B16` | Cards, lists, sheets' rows | — |
| `well` | `#F2EBE1` | `#2E251E` | Icon tiles, date blocks, inputs | — |
| `line` | `#E8E0D5` | `#3A3029` | Card borders | — |
| `divider` | `#EFE7DC` / `#E6DDD0` (reader) | `#3A3029` | Row and line-group dividers | — |
| `text` | `#2A1E16` | `#F2EBE2` | Primary text | 14.9 : 1 / 15.9 : 1 on ground |
| `textMuted` | `#6A5A4D` | `#BFB0A2` | Secondary text, captions | 6.1 : 1 / 8.9 : 1 on ground |
| `translation` | `#4E4036` | `#CDBFAE` | Translation lines in the reader | 9.4 : 1 / 10.4 : 1 |
| `accent` | `#6D4C35` | `#E2C39A` | Links, icons, selected states, primary buttons | 7.1 : 1 / 11.2 : 1 on ground |
| `onAccent` | `#FFFFFF` | `#2A1E16` | Text/icons on an accent fill | 7.7 : 1 / 9.7 : 1 |
| `prayerCard` | `#4A3426` | `#3A2A1F` + 1 px `#4A3A2E` border | The prayer card | — |
| `onPrayerCard` | `#FBF6EE`, muted `#D9CBB8` | same | Prayer card text | 10.8 : 1, 7.3 : 1 |
| `gold` | `#E4C27A` | `#E4C27A` | Primary button on the prayer card ("Yes, I'm in London") | dark text on it 9.5 : 1 |
| `tintedNotice` | `#EFE4D6` | `#3A2D22` | Back-up banner | text 12.9 : 1 |
| `chevron` | `#9A8A7C` | `#8C7B6B` | Chevrons and drag handles only | 3.3 : 1 (icons only, never text) |
| `success` | `#2F6B45` | `#7FBF95` | "Backed up", setup ticks | 6.3 : 1 on white |
| `danger` | `#B3261E` | `#F2B8B5` | Remove buttons, Delete account | 6.5 : 1 on white |

Glass (tab bar, search button, reader tools): light
`rgba(255,255,255,0.84)`, dark `rgba(44,36,29,0.86)`, 1 px border
`rgba(42,30,22,0.10)` / `rgba(255,255,255,0.10)`, blur sigma 16–20, shadow
`0 8 28 rgba(42,30,22,0.14)` / `rgba(0,0,0,0.45)`.

**Theme setting.** Replace the Dark mode switch with three choices:
Light / Dark / **Same as phone** (`ThemeMode.system`, the new default for
fresh installs). Existing users keep whatever `darkMode` holds today.

**Color setting.** Beside Theme, a Color row (and a row of swatches on the
setup's theme step) picks the hue the app is drawn in: Brown (the tokens
above, the default), Clear, Gray, Green, Teal, Blue, Purple, Maroon
(`AppPalette` in `lib/theme/app_palette.dart`). The others aren't drawn by
hand: each recolours the brown tokens in OKLCH, keeping every token's
lightness (so the contrast column holds) and giving it the palette's hue
and a chroma scaled per palette, one setting for the accent tokens (accent,
prayer card and what's on it, tinted notice) and one for the neutrals.
Gold (the prayer card's button and the current prayer's highlight) takes
the palette's hue too, softer than the accent: a light mint in Green, a
light grey in Gray. Success and danger stay the same in every palette.
Clear is the one palette not made only by recolouring: its prayer card is
a white surface card with the page's text and the accent as its button,
so nothing on the page is dark or strongly coloured.
Last in the list, **Custom** opens a sheet with two sliders, Hue (OKLCH
degrees) and Intensity (0-200 % of the brown's chroma), and recolours the
brown the same way (`AppPalette.custom`), so its contrast holds at any
setting. The app follows the sliders as they move and saves when one is
let go, as `custom:<hue>:<intensity>`.
`test/app_theme_test.dart` checks every palette's contrast, and a sweep of
custom hues and intensities. Add a palette by adding a static constant to
`AppPalette` and `values`, its label in every `app_<code>.arb`, nothing
more.
The home-screen widgets follow it too: the app publishes the palette's
prayer-card colours (fill, border, the three text tones, divider, gold,
the calendar's event colours) with the
rest of the widget data (`HomeScreenWidgetService.buildPaletteSnapshot`),
and the Android and iOS widgets fall back to their own brown
(`res/values(-night)/colors.xml`, the Swift `Color` extension) until it
has. The widget picker's previews stay brown. The Watch app keeps its
sand accent.

## Typography

- **UI text:** platform system fonts, which Flutter already picks (SF on
  iOS/macOS, Roboto on Android). No bundled UI font.
- **Arabic:** the reader's existing choice (`Qalam` or `Scheherazade`) for
  zikr; `QuranWBW IndoPak` for Quran text. Arabic line height ≈ 2.0× the
  font size.
- **Hadith quote:** the platform serif (`New York` on iOS, `Noto Serif` /
  fallback elsewhere), the only serif use in the app.
- Every size below scales with the existing App text size (0.8–1.5×) and the
  system text scale. Nothing below 11 px at 1.0×.

| Role | Size / line height | Weight | Example |
|---|---|---|---|
| Large title | 34 / 41 | 700 | "Favorites", "Quran", "Settings" |
| Home title | 32 / 38 (36 / 43 tablet+) | 700 | "22 Rabi' al-Thani" |
| Section title | 20 / 24 | 700 | "Continue", "Coming up" |
| Card title | 17 / 21–22 | 600 | "Al-Baqarah", list rows |
| Body | 17 / 22 | 400 | List rows, buttons |
| Secondary | 15 / 20 | 400–600 | Dates, sub-lines |
| Caption | 13 / 17 | 400–600 | Prayer names/times, card labels |
| Tab / tool label | 11 / 13 | 500 (700 selected) | "Home", "Bookmark" |
| Transliteration | 15 / 21 | 600, uppercase as stored | Reader |
| Translation | 16 / 23 | 400 | Reader |
| Zikr instructions and notes | as Translation | 400 | Reader |
| Zikr Arabic | user setting (default 30) | — | Reader |

## Spacing, shape and size

- 4 px base unit. Phone page gutter **16**, tablet **32**, web content
  centred at **1120** max (the existing `wideContentWidth`).
- Gaps: 18–20 between home sections, 10 between a section title and its
  card, 12–14 inside cards.
- Radii: inputs 12 · icon tiles 16–17 · list cards 16–18 · feature cards
  20–24 · sheets 16 (top corners) · pills and capsules fully rounded.
- Touch targets ≥ 44 × 44 everywhere, including icon-only buttons; row
  heights 50–56.
- Icons: existing `HomeGlyph` / `PrayerGlyph` painters for content;
  1.8 px-stroke outline icons for everything else. Icon tiles are 52–56 px
  wells holding a 30–32 px glyph — no filled brown circles.

## Navigation

- **Three tabs:** Home · Quran · Favorites, plus a separate round
  **Search** button to the right of the bar. Floating glass capsule,
  62 px tall, 16 px from the sides and 26 px from the bottom (above the
  safe area); centred with a fixed width on tablet/web.
- The bar shows **only on the three tab roots.** Every other page (lists,
  readers, tools, settings) is pushed on the root navigator, so it gets
  the full screen and today's deep-link handling (`pushRootPageRoute`,
  `routeObserver`, web URL sync) keeps working unchanged.
- Tab roots live in an `IndexedStack` so each keeps its scroll position.
- **Pushed pages** (everything that isn't a tab root or a reader): the
  reader's round 44 px Back button top-left, up to two round or text
  actions top-right, then a large title with an optional one-line sub-line
  (a count, a date, or what the page is for). Scrolling folds the title
  into the bar as a centred one-line title, like the reader. A page title
  may be shorter than its menu label ("Qaza" for Qaza Tracker); menu labels
  and analytics ids stay as they are.
- Settings and sign-in: the round profile button top-right of Home.
- Search: today's `DataSearch` in the layout under **Search** below, plus
  verse parsing ("2:255", "baqarah 255", "yasin 1") putting a **Go to
  verse** result first.
- Analytics: give every `HomeMenuItem` an explicit `analyticsId` equal to
  today's derived id before any label changes, so counters don't fork
  (e.g. Preferences → Settings).

## Screens

### Home (tab 1)
Top to bottom, each section hidden when it has nothing to show:

1. **Header** — today's Hijri day and month as the title ("22 Rabi'
   al-Thani"), then the year ("1448 AH") and the city button (opens the
   city picker) under it, and the profile button. No greeting and no
   Gregorian date. The city button is left out until there is a location;
   the prayer card asks for one instead. Once the phone's location is a day
   old, one line under the year and city says so and why, with the fix
   (`LocationStatusLine`): "Location from 2 days ago · Update", or the
   failure and its action - permission needed · Allow (Open Settings once
   denied for good), location services off · Turn on, no fix · Try again.
   Nothing under a day, while a refresh runs, or for a chosen city. The
   Calendar's city button and the city picker's "Use my current location"
   row say the same; the prayer card carries no location status. The Islamic day begins at
   Maghrib: from Maghrib until Fajr the title is the next Hijri day under
   a small **EVE OF** label (`islamicDayAt`, the same Maghrib/Fajr window
   as the "N" zikr patterns). Only with a location: without one, Maghrib
   is unknown and the date turns at midnight. The Calendar and a city's
   prayer times say "Eve of …" for today the same way. The compact bar
   that replaces the header on scroll reads "Shia Companion".
2. **Prayer card** — the 3–5 times the user picked (default Fajr,
   Sunrise, Zuhr, Sunset, Maghrib). The next one is large in its own
   panel: glyph, "Up next" over its name, its time over a countdown to the
   second ("in 3h 05m 09s"; not read by screen readers). The rest follow
   in one row, in order, with no "next day" marks: what follows is later.
   Once every time shown is tomorrow's, "Up next" reads "Tomorrow". The
   card's last row is the **next event** (see 6). Tap → Calendar & Prayer
   Times; long-press → "Prayer times shown" picker (as today). No-location
   state = the round-1 "Which city are you in?" card (time-zone guess, Use
   my location, Choose city), with the event row under it too.
3. **Today** — today's recitations (`buildTodaysRecitationGroups`). On a
   phone a sideways strip of one-line chips, 44 tall and as wide as the
   title up to 236: the dua, ziyarat, munajat or aamal glyph and the title,
   nothing saying when - the heading says Today. Only a night's occasion
   (the Night of Qadr) carries a tag, a gold **TONIGHT** under the title (on
   the wide grid's cards, beside the glyph). The title of tonight's or
   today's occasion may wrap to two lines: they are long, and those nights
   are when Today is opened most. Above Continue: it is opened about fifteen times as often
   (usage counters, Nov-Dec 2026). Order (`todayPicks`): tonight's and
   today's occasion, up to eight cards each; then the month's two best
   known; the weekday's ziyarat with Kumayl or Tawassul before it, Nudba
   and Simat after; the rest of the month's, six in all; last, every day's
   (Ziyarat Ashura, Ahad, Warith), which step aside when an occasion has a
   dua or ziyarat of its own. Nine in ten opens of the weekday's ziyarat
   come from Today, against about a quarter of Ziyarat Ashura's in Rajab
   1448, whose readers also use its list and favorites (GA4 `zikr_view` by
   `source`). Within each, the most sought
   first: `recitationRank` (`lib/utils/recitation_ranking.dart`), which
   Today's Recitations and the widgets share. From midnight to Fajr
   suhoor's duas lead Ramazan's. **To redo the ranking**, before each
   season: last year's opens by title over the month (GA4 `contentId`) and
   the usage counters, checked against what Mafatih and duas.org give for
   the date; then `test/today_occasions_test.dart`, which reads the real
   index for every day from Rajab to Eid. **What ends when:** a month runs
   Maghrib to Maghrib; a day's own aamal and duas (Umm Dawood, a day of
   Ramazan's dua), and Friday's Nudba and Simat, go at its Maghrib and its
   ziyarats stay the evening; Kumayl stays Thursday's night, to Fajr
   (without a location, until midnight). **See
   all** → Today's Recitations, shown only when Home leaves some of the
   day's recitations out. Moves on by itself at Maghrib and
   midnight; hidden when nothing is for today. From the tablet breakpoint
   up every card (164 wide at least) shows at once, in rows as even as
   can be (ten three to a row are 3, 3, 2, 2, so no row has empty slots). Drawn on the first frame: main()
   loads the zikr index alongside Firebase start-up and restores the Hijri
   adjustment and location before `runApp`, and the index is loaded once
   per run, never reset.
4. **Aamaal** — under Today, on a special night or day: a card with its
   name (a night's under a **TONIGHT** tag), "2 of 6 done", up to four of its main
   acts to tick, and **See all** → Aamaal Tracker. In Rajab, Shaban, Ramazan and
   the first ten days of Dhul Hijjah, the month's acts for this part of the day
   instead; nothing the rest of the year. At Maghrib a special day gives way
   to the month's night, unless it has a fast to tick or no month has
   anything for the night: then it stays until midnight. Its ⋯ has **Hide for
   today** and **Hide from Home**, both with Undo. For today takes the month's
   list with the special day's, so that nothing takes its place; what begins
   next, tonight or tomorrow, shows again.
   Then **Daily Aamaal**, only for a reader who started a list: a header
   (title, "2 of 5 done" or a green "All done", chevron → its page) over 34 px
   circles with the names under them, five across on a phone, fewer at a large
   text size, up to eight on a wide screen. A tap ticks or unticks. More than
   ten end in a "3 more" cell. The same ⋯ hides it for today or for good.
5. **Continue** — up to 5 cards, newest first: the Khatm read last, the juz
   taken in a shared khatm and read last (Khatm Together; opens it over the
   khatm's page) and a surah left part-way outside either
   (`RecitationTrackerManager`, a card each), dua bookmark (`ZikrBookmarksManager`), library chapter
   (`LibraryProgressStore`). Under Today. On a phone a sideways strip of
   compact cards, 236 wide: glyph, then a one-line title over one line of
   where to pick up (a bookmark's category, a Khatm's name before its
   verse), a Quran track's progress a 3px hairline along the card's foot.
   From the tablet breakpoint up, two full cards to a row with caption,
   two-line title, subtitle and progress bar.
6. **Shortcuts** — no heading. Up to 11 user-picked + fixed **All
   features**, four to a row: two rows for up to 7 picks, a third from 8
   (no rows setting; the grid grows with the picks). Edited from **Edit
   shortcuts** on All features, which opens the editor sheet
   (remove/drag/add, max 11). Stored in prefs
   and synced via `PreferencesSyncService` as one list for every screen
   size. Defaults on a phone: Duas, Ziyarats, Taqibaat, Namaz,
   Calendar, Tasbeeh, Qibla (two rows). Today's Recitations is never a
   shortcut, Home having Today (a saved pick of it is skipped). From the tablet
   breakpoint up, Qaza Tracker, Playlists, Library and My Stats are added
   (three rows). Defaults are never synced; the first save replaces them
   on every device. A wide screen at least 900 tall (portrait tablets,
   1080p desktops) has room to spare, so it shows every feature instead:
   the reader's picks first in their order, then the rest in All features
   order, and no All features tile (nothing is left to pick; the order is
   the one saved on a phone or a smaller window).
7. **Next event** — the prayer card's last row, not a section: the next
   event from `buildUpcomingCalendarWidgetEvents`, counted from the Islamic
   day in effect. Date box, "In 9 days · 5 Jumada al-Awwal" (or
   "Tomorrow · …"), the title; two events on one day come joined in one
   title. While the event's day is the one in effect the row turns gold
   and says **TODAY**, or **TONIGHT** from Maghrib on its eve. Tap →
   Calendar.
8. **Hadith of the day** — full text, source, Share button.
9. **Get the app** — web only: a card with the official App Store and
   Google Play badges (both, whatever the browser), last on a phone;
   from the tablet breakpoint up it, the hadith and Daily Aamaal each go under whichever
   column is shorter (`BalancedColumns`).

### All features
One 3-column grid in today's home order (minus Quran and Favorites, which
are tabs), My Stats added, Preferences renamed Settings. A small check on
items already on Home; "Edit shortcuts" top-right.

### Quran (tab 2)
Large title + Recent sessions and My Stats buttons; Khatm cards only: one
per Khatm the reader started (with its %), the one read last first and dark,
then "Start a Khatm" (with a line on what one is) or, once one exists, "New
Khatm". From 600 up, until there is a Khatm, "Start a Khatm" is a row above
Quran Circle's instead of a small card alone on its line. Reading counts for a Khatm only when opened from its card; anything
else is "Other reading", with no card here (Home's Continue picks up a surah
left part-way). A surah or juz tapped in the lists opens at its top as usual;
when a Khatm is up to it, a toast over the reader says where the Khatm is
("Your Khatm "Family" has reached Al-Baqarah 142."), and its Continue Khatm
swaps the reading for the Khatm's. No question to answer: someone just
reading the surah is not stopped. Readers who read straight through the old "My reading" card
had it turned into a Khatm of that name, once, with a note whose Undo
shows only until something is read in it (after that it would take that
reading with it);
under the Khatm cards, a card with a **Quran Circle** row (what it is, or the
circle opened last and its verse); Khatm Together is in All features only;
**Go to a verse** button (opens the
two-step picker: surah list with quick picks → verse number grid in
groups of 50); Surahs / Juz / Collections as a segmented switcher; surah
list.

- **Messages** ("Saved for offline", "Copied", Undo) are a **toast**, not
  a Material snack bar: a glass capsule (52 px min, 26 px corners), 16 px
  from the sides and at most 640 px wide, floating 12 px above where the
  tab bar and find fields sit, with at most one action in accent text. One
  at a time; swipe down to dismiss; fades without sliding under reduce
  motion. It belongs to the page that raised it and goes when that page is
  covered, popped or swapped for another tab (a sheet or dialog over it
  doesn't count); a message about where the user lands ("Signed out") is
  shown after the pop (`showToast` in `lib/widgets/app_toast.dart`).

### Favorites (tab 3)
Large title + Edit; segmented **Duas & more / Quran verses**; back-up
banner while signed out; list.

### Search
A pushed full-screen page from the round Search button. **The field stays
at the bottom, where the button was**: the button grows into the field
(glass, 62 px tall, 16 px from the sides) and turns into a round **Close**
(×) beside it. Focused on open, the field sits just above the keyboard;
once the keyboard is dismissed it rests 26 px from the bottom, like the tab
bar. Results scroll behind it under the same fade.
- The field: search icon, placeholder "Dua, surah or book", accent border
  while focused, clear button once there is text. **It is the only
  control**: nothing sits at the top.
- **No source chips.** Every source is a section of the results, best
  match first (today's order), labelled with its name and count ("Duas &
  more · 6", "Zikr" renamed to match Favorites) and a **Hide** link. A
  hidden section folds to one row, "11 matches in Library · Show", after
  the others. Every section starts open (Library started folded until
  2026-11); what the reader hides is remembered in `search_folded`.
- Before typing: the large title "Search", then **Try**: four examples in a
  2 × 2 grid (Kumayl, Yasin, 2:255, Mutahhari, each labelled with what it
  is) that fill in the field when tapped, so verse and author search are
  discoverable without a help page; then **Recent** (the last 3 searches,
  kept on this device, with Clear).
- A zikr is found by more than its title (`searchNamesFor`): its titles in
  Urdu, Persian, Arabic and Gujarati whatever the app language, and other
  names it goes by ("Tahajjud" for Namaz-e-Shab, "Bani Israil" for
  Al-Isra). The library's best-known books and authors are found in Arabic
  script too. The row still shows the title in the app language.
- A result row has the title with the matched text in bold, a title's
  trailing Arabic on its own line (as in Lists), where it lives on a
  sub-line ("Ziyarats", "Aamaal › Muharram", from the list or group its uid
  sits in) and the heart. A **Go to verse** result comes first when the
  query reads as a verse.
- **Features & settings** come first, after a verse, when the query names
  one ("azan", "qibla", "dark mode", "font"; `searchAppDestinations`): at
  most four rows, each opening its page or sheet there and then, a setting
  with "Settings" under it. They match by their name in any app language or
  a keyword, from three letters, and more strictly than zikrs do, so an
  ordinary search ("light", "kumayl") shows none. There is nothing to Hide.
- No results: "Nothing called “…”", where it looked (duas & more, the
  Quran and the Library, folded or not), a tip to try one word or another
  spelling, and today's request flow as a card, "Still can't find it?" +
  **Request “…”** (`showContentRequestDialog`, pre-filled as today).
- The request form (from here, a list or Settings) offers what the app
  already has as the name is typed: **Is it one of these?** over at most
  three rows, the kind being asked for first and at most one feature or
  setting (`requestMatches`). A row opens it and sends nothing; Send stays
  where it was.

### Lists (Duas, Ziyarats and the rest)
`ItemList`, and Today's Recitations.
- Pushed-page chrome, large title + count ("138 duas"), and a **Find a
  dua** field floating at the bottom like Home's search: the same glass
  field, 62 px tall, 16 px from the sides and 26 px from the bottom, with
  the list scrolling behind it under the fade. It filters this list only
  (same matching as search, slugs included). Every list and the Library
  use the same field ("Find a ziyarat", "Find a book or author").
- One card list in today's order. Rows ≥ 54 px: the title; when it ends in
  Arabic (`Dua al-Hujjah اِلٰهِيْ …`) the Arabic moves to its own line,
  right-aligned, in the reader's Arabic font; the heart on the right.
- A **when** sub-line from the entry's `day` patterns, so occasion duas say
  so: "Every day", "Saturdays", "On 20 Safar", "On 17 and 29 Safar, 11 and
  23 Dhul Qa'dah". A **Today** pill when it matches today
  (`matchTodaysZikrs`); none on every-day entries, where it would be noise.
- Group rows (`~` uids such as "Sahifa Sajjadiya" and the
  Aamaal months): a folder tile, bold title, what's inside on a sub-line, a
  chevron and no heart.
- **Today's Recitations:** title + today's civil and Hijri dates, then one
  labelled card per group in today's order (the date or night, the month,
  "For Saturday", "Every day"), and a note that special dates come first.

### Reading (zikr and Quran)
- Top bar: round back button, one-line title, small sub-line ("12% read",
  "Part 3 of 4 · 12% read", "Khatm: Family · 12% read" when opened from a
  Khatm's card), reminder bell (the
  favourite heart on web, where reminders can't fire), 3 px progress line
  along the bottom edge.
- Multi-part zikrs: parts as chips under the title; swiping still changes
  part.
- Content unchanged in behaviour: dividers between line groups, Merits
  button, paragraph mode, verse medallions, selection menu (Suggest a
  Correction), links between zikrs, previous/next surah footer.
- Tools capsule (same style as the tab bar): Bookmark · Listen (only when
  audio exists) · Text · Counter · Share. Quran: tapping a verse opens Save
  verse / Copy verse / Copy link / Share verse.
  Over the Quran, which has no Bookmark, **Scroll** (Auto-scroll) sits
  between Text and Counter, greyed when the surah fits the screen whole: three
  in five auto-scrolls were on a surah or juz (GA4, Nov-Dec 2026).
  Anywhere else it is in the Text sheet only.
- **Text** opens one sheet with every reading setting: font cards with live
  sample, Arabic and English size, an Auto-scroll row with a Start button
  (reader only, not from Settings), transliteration, translation, Arabic as
  one paragraph (disabled with the rule spelled out), keep screen on,
  focus mode, share as image; then the translation language (where more
  than one is offered). Setting a reminder is the top bar's bell.
- Auto-scroll starts from the Text sheet, or its button over the Quran.
  Once started, its controls take the tools capsule's place the way the
  player does - play/pause, "Speed N" with − and +, close. A finger on the
  text holds it; it pauses at the end of the text and when another page is opened over the reader. The
  speed is remembered and scales with the Arabic size; the screen stays on
  while it runs, and the bars stay put (even in Focus mode).
- **Slideshow** (`ZikrSlideshowPage`): one segment per screen, for a
  projector or a TV in front of a congregation. Started from the Text sheet,
  and from tablet width up by its own top-bar button; it opens at the
  reader's place and leaves the reader where it was closed.
  - Shows the Arabic, transliteration and any number of translations
    together, picked as pills in a panel that leaves the slide in view.
    Translations stand one below another in the order they were picked, on
    every screen: side by side they came out no larger (measured on real duas
    and Al-Baqarah at 1920x1080) and read worse. A verse with none of them shows its Arabic; an instruction with
    none is skipped.
  - Text starts at one size for the screen and is set smaller only on a
    slide that would not fit; past the smallest readable size the slide
    scrolls, and "next" reads through it first.
  - Moves on with a tap, swipe, arrow keys, Space or a remote's Page Down;
    back with a tap on the start edge (28 %), Page Up. Left and right follow
    the app's reading direction. A slider reaches any slide.
  - The controls go after 3 s with a mouse and fade to 40 % under a finger.
    The count ("11 / 27") never does: alone, it stands in the middle at the
    bottom (mouse), or stays bright where the faded controls have it.
    The screen stays on, the now-playing capsule is hidden, and the web goes
    full screen. Languages, Arabic font (a surah changes script with it, as
    in the reader), text size and background are its own settings, kept on
    the device.
  - Backgrounds: light and dark everywhere; on the web also photos of
    shrines and landscapes, which only the website carries
    (`docs/SLIDESHOW_PHOTOS.md`). Text over a photo is always light, and each
    photo is dimmed just enough for its smallest print to keep 4.5:1. The
    panel credits the photo on show.
- Focus mode hides both bars as today.

### First-run setup
Welcome (greeting, plus App language - once more than English has
shipped - and App text size, so every step after reads well) → 1 Prayer
times (location, city, or Not now) → 2 Azan (per-prayer toggles, sample;
Turn on azan / Not now) → 3 Arabic style (font cards) → 4 Light / Dark /
Same as phone → 5 Back up (Google, Apple on iOS, Maybe later). "Skip
setup" on the welcome and atop steps 1-4 ends setup there: what was chosen
so far stays, everything else keeps its default (azan off once a location
is set). The Azan step only follows a location: with step 1 passed over,
setup has four steps ("Step 2 of 4" is Arabic style) and azan stays
unanswered. Once a location is set
afterwards (however it arrives), Home's prayer card asks "Hear the azan at
prayer time?" under the times, with Turn on azan (Fajr, Zuhr and Maghrib) /
Not now - a row in the card, never a dialog, waiting until answered;
either answer is final. A small gold bell beside a time on the card marks
its azan as on. Replaces the location explainer and azan dialogs; the OS prompts
only follow an explicit tap. No setup checklist on Home. Fresh installs on
Android and iOS only: an install that has run an earlier build skips it,
and the web keeps its quiet first load.
On iOS, App Review guideline 5.1.1(iv) forbids putting off an OS prompt
from the screen that explains it (Apple rejected a build for the Location
step's Not now), so while a permission is unasked the explainers only lead
on (`lib/utils/permission_explainers.dart`): the Location step shows one
Continue - no city, Not now or Skip setup - until it has been tapped once;
the Azan step shows one Continue (asking for notifications when any prayer
is on, leaving azan off when none is) and no Skip setup; Home's "Which city
are you in?" card drops Not now until iOS has asked for location; and the
card's azan question waits until notifications are already allowed
(Settings' Azan switch asks otherwise). The "What's new" dialog for
existing users is retired; see "What's new" below.

### What's new
No dialog. Release notes live on a page, Settings › What's new (Support
group, above About; not on the web), newest release first under "Version
x.y.z", a "New" pill on the releases that came out since the page was last
opened. Until it is opened, a small accent dot sits on Home's profile button
and on the Settings row. A fresh install starts caught up. The notes are
`whatsNewNotes` (`lib/data/whats_new_notes.dart`), each point an ARB key
(`whatsNew<build><Topic>`) in every language; a release that changes nothing
a person would notice adds none.

A feature worth showing more than telling gets its own card on Home for
people who updated, one at a time. The first is Color: under the prayer card,
"New · Choose your color" with all eight swatches (one tap applies) and ✕.
Not on a fresh install (setup's theme step asked) or the web; gone from the
next launch once a color is picked, and for good once dismissed.

### Settings
Sign-in card first (signed out: what's at stake + Google/Apple buttons, and
"Maybe later", which shrinks it for good to one "Back up and sync · Off" row
that opens it again; signed in: name, email, "Backed up · 2 minutes ago", opens Account with Log
out / Delete account). Then Appearance (Theme, Color, Arabic font with
sample, Text size), Prayer times (Location, Azan,
Calculation method: Automatic by the location's country - holy shrines of
Iraq in Iraq, University of Tehran in Iran, Leva Institute, Qum elsewhere -
or one of the three, all Shia; Adjust Hijri date, Prayer times shown), Notifications, Reading, Offline audio, Support (... What's
new, About).

**Account** (`R3-Account`): name, email and provider, "Backed up · 2
minutes ago", what the backup holds with counts (favorites, bookmarks, Quran
progress, saved verses, qaza, My Stats and shortcuts), **Log out**, and
**Delete account…** in danger colour with one line on what deleting
removes; the confirmation stays a dialog.

### Back-up nudges
One-line banner where synced data is created — Favorites, bookmarks, Quran
tracks, My Stats — only while signed out; "Not now" hides it for a week.

### Calendar & Prayer Times
**One page, no tabs**: tap a day and everything under the month follows
it, its prayer times included (mockups `R5-Calendar`, `T-Calendar-R5`,
`W-Calendar-R5`).
- **Top:** the round Back button, and the city button on the right (as on
  Home, left out until there is a location).
- **Month:** the month as the large title ("October 2026"), the Hijri
  months it spans under it ("Rabi' al-Thani – Jumada al-Awwal 1448"), and
  round ‹ › buttons beside it. A **Today** button joins them whenever the
  picked day or the month on show is not today's. A sideways swipe on the
  grid also changes month.
- **Grid:** Sunday first, the days either side of the month muted (and
  tappable). The date sits top-left, the Hijri day bottom-right in
  Persian digits. Today has a 1.5 px accent ring; the picked day fills
  with the accent.
- **Event colours** — the whole cell is tinted, not a dot. `events.json`
  codes each event 1 for joy (births, Eids) or 0 for mourning
  (martyrdoms, deaths), the codes of the H. Karmali calendar of Mumbai,
  which printed them red and green. The app is read worldwide, so it
  shows **green for joy** (the colour of the Ahl al-Bayt, of Ghadir and
  Mid-Sha'ban) and **black for mourning** (worn and hung for Muharram
  everywhere); red is avoided, as many readers take it for the blood of
  Karbala. Light: joy `#E1EFE4` / line `#BFDCC7`, mourning a pale grey
  `#DCDDE0` / near-black line `#5B5D63` (a solid black cell would bury the
  day's number); dark: joy `#1E3325` / `#2F5A3C`, mourning black
  `#000000` / grey line `#5A5D63`. An event with neither gets `well`. A
  legend under the month names the two. Hue is never the only signal: the
  event is written out below and read out by screen readers. The home
  screen and watch widgets show mourning in silver, since black would
  vanish on their dark surfaces.
- **The picked day:** "Saturday 24 October", then a pill — Today,
  Tomorrow, Yesterday, "In 17 days", "3 days ago" — and its Hijri date.
  Today after Maghrib adds "Eve of …" (see Home). Its event follows in
  full in a card of its own colour.
- **Prayer card:** Home's brown card with the picked day's times: the
  five prayers across, then Sunrise, Sunset and Midnight. No "next"
  highlight here. Along its bottom edge two buttons that say what they
  hold: **Azan** · "On for 3 times" (or "Off"; not on the web) opens the
  Azan page, and **Times on Home** · "5 shown" (house icon) opens the
  "Prayer times shown" picker. No location: the card says so and offers
  **Choose city**.
- **Prayer times in another city** · "Times for 24 October somewhere
  else, e.g. Karbala": a card row opening the look-up city picker on that
  date. No footnote under it.
- **Prayer times in your calendar** · "Add them to Google or Apple
  Calendar" (calendar icon), or once added "In Personal through 27
  December" (calendar-check icon): the same card row under it, opening the
  page below. Android and iOS only, and only with a location.
- **Tablet:** the month full width, then the day, its event and the city
  row on the left and the card on the right (340 px), listing all eight
  times top to bottom. **Desktop and web:** the month on the left, the day
  in a 360 px column on the right with the same vertical card. The cells
  are the phone's, 64 px tall: no event names in them on any screen.

### Prayer times in your calendar
From the Calendar page's row and Settings → Prayer times (On/Off). A
large-title page that puts the prayer times in one of the phone's
calendars - a Google account's shows in Google Calendar, iCloud's in Apple
Calendar (`PrayerCalendarService`):
- **Calendar** (once added): the calendar's name, "Through 27 December",
  and a chevron that picks another (the times move there).
- **Times**: the eight times with round ticks, the five prayers ticked by
  default; at least one stays ticked.
- **How far ahead**: 1 week · 2 weeks · 1 month (default), a segmented
  switcher.
- A footnote: each time is a 15-minute event marked free; opening the app
  keeps them that far ahead and moves them when the city or method
  changes.
- Docked at the bottom, **Add to calendar** (filled): asks for calendar
  access, then "Choose a calendar" (a sheet of the writable calendars,
  each with its colour dot and account) when there is more than one, and
  says "Added 150 prayer times to Personal". Once added it becomes
  **Remove from calendar** (danger outline), which takes out every event
  the app added. Until then the ticks and range are a draft; after, each
  change is written as it is made.
- No location: a note and **Choose city** instead of the button.

### Azan
Today's prayer notifications page, from Settings → Prayer times → Azan and
from **Azan** in All features (Play Azan until 2026-12, when it only played
it; on the web it still does):
a **Default sound** row ("Full Azan") over a **Play Azan** row, then the
eight times in one card,
each a split row: the left part opens that time's sound, then a divider,
then the switch. An on row shows its sound; one with its own sound says
"Takbir Only · its own sound" in accent. Footnote on per-time sounds and
the iPhone takbir.

### Library
- Title + count, the bottom **Find a book or author** field (title or
  author, as search matches), the **Continue reading** card (book,
  chapter, "page 4 of 9", progress bar, × to remove;
  `LibraryProgressStore`), then **All books**
  with an author line and the heart. "Request a book" moves from after the
  1,162nd row to the section header.
- One book: title, author and chapter count; **Continue · Part 2, page 4**
  and **Save for offline** as labelled buttons instead of app-bar icons;
  Share stays top-right. Chapters are numbered in wells, the current one
  filled, with "Reading · page 4 of 9". The chapter page takes the reader's
  top bar.

### Playlists and downloads
- **Playlists:** **New playlist** and **Downloads** buttons, then one card:
  a 48 px play/pause button, the name, what's in it or what's playing
  ("Playing: Dua Ahad · 1 of 4"), a chevron.
- **One playlist:** "4 zikr · 3 downloaded", **Play all**/**Pause** and
  **Add zikr**, numbered rows (the playing one shows a speaker and "3:12 of
  9:40"), ⋯ per row (open text, choose recordings, download, remove) and ⋯
  top-right (rename, remove downloads, delete). "Download for offline · 1
  left" while any aren't downloaded.
- **Downloads:** the total size in the sub-line, one card (a download in
  progress shows its bar and Stop; the rest a remove button), the older
  recordings card, and "Remove all downloads" in danger text.

### Khatm Together
A khatm several people read, a juz each, from a link sent to the group; how
it works is in `docs/SHARED_KHATM.md`. No scores and no ranking of readers.

- **List:** a card of the khatms started or opened here (name, "12 of 30 juz
  read · Your juz: 7, 12", a thin bar), then **Start a Khatm Together**. Empty,
  one card says what it is.
- **A khatm:** its name as the large title, Share and ⋯ top-right (Edit and
  **Delete for everyone** for whoever started it, **Remove from my list** for
  the rest); a card with whom it is for, the day to finish by, "12 of 30 juz
  read" and a bar (read in the accent, being read in a paler one); **Share the
  link**, filled only right after starting. **Your juz**: a tick circle, how
  far each has been read, and Start or Continue reading. **All juz**: a grid
  of cells about 100 wide at the reader's text size - number, then **Open** in
  the accent or the reader's name; read ones are tinted with a check, one's
  own outlined.
- **An open juz** asks who will read it (**I'll read it** / **Someone else**)
  and a name, remembered for next time. **A taken one** can be marked read or
  freed by anyone; taking off someone else's name asks first.
- Coming back from the reader with all of a juz read asks "Finished Juz 7?".
- **Complete:** the Khatm's own congratulation, Dua Khatm al-Quran, and for
  whoever started it **Start another round**.

### Quran Circle
One person recites and everyone else's page follows, from a link; how it works
is in `docs/QURAN_CIRCLE.md`.

- **List:** the circles started or opened here (name, "Host · Al-Baqarah 6",
  ⋯), then **Start a Quran Circle**. Empty, one card says what it is.
- **The form:** name, the reader's own name (optional), **Juz by juz** or
  **Surah by surah**, where to begin, and a line that the app carries no sound.
  It opens the circle with the people sheet up, **Share the link** filled.
- **A circle** is the Quran reader, in each reader's own script, translation
  and text size, with the verse being recited marked and kept in view. The
  capsule holds the circle in place of the reader's tools: the verse, a dot
  and "Ahmed is reciting", Text, and people with their number. It slides away
  in Focus mode for followers while the recitation goes on, and stays for the
  reciter, or when it has stopped or dropped out.
- **The reciter** has **Next verse**, the capsule's one filled button, under
  the thumb, and Previous at its start. Tapping a verse goes to it, and so
  does scrolling on and resting there. Leaving asks first.
- **A follower** who scrolls away is left alone for a while, as with a
  recording; tapping the verse's name in the capsule goes back to it.
  **Pass the turn**, in words at the end of the top bar, asks who recites
  next: the next person in one filled button, everyone else in a list under
  it, guests as "Guest 2". Alone in the circle, it offers the link to share.
- **People:** the reader first, then those with a name, then "3 guests". For
  whoever has the turn or started the circle, **Pass the turn**; for the host
  while another recites, **Take the turn back**.

### Aamaal Tracker
The recommended acts of special nights, days and months, to tick off. The
content and its rules are in `docs/AAMAAL_TRACKER.md`. No streaks, no scores
and nothing in red, here or in Daily Aamaal.

- **Page:** tonight's or today's occasion (a gold **TONIGHT** or **TODAY** tag,
  its name, what it is known for, "2 of 6 done") over its main acts, the rest
  behind "7 more"; then the month's acts for this part of the day, with
  **Whole month**; **Coming up** (four, and **All special days and nights**);
  **Just passed** (the last ten days, still open to tick); links to Daily
  Aamaal, the reader's Khatm (where it has got to, or **Start a Khatm**),
  **Past aamaal** once anything was ticked, and Qaza Tracker; **Show on
  Home**, a switch for these and one for Daily Aamaal once it is started. A
  switch is off while its card is hidden for today too: it says "Hidden for
  now", and one tap brings the card back.
- **A row:** its circle ticks it, the row opens the text or the tab that
  explains it. An act from under "more" adds to both numbers of "2 of 6", so
  doing extra never looks like falling short.
- **Something said many times over** (any act with a number, but for a prayer's
  rakaat) opens a counter instead of its text: the words, a panel that counts
  one a tap, "340 of 1,000" with "100 today" where it runs over a month, −1,
  and **Add 10** or **Add 100** (with Undo) for someone counting on beads.
  Reaching the number ticks it; the circle still ticks it without counting.
  Beep and vibration follow the Tasbeeh's settings. **Text and instructions**
  opens the zikr. What was begun shows its count under it in the list, and
  stays out of "more".
- **After each prayer** (Ya Man Arjuhu in Rajab, Ramazan's duas after every
  prayer): "After each prayer · 2 of 5" under the name. Each tap on the circle
  counts one (toast with Undo) and fills its ring, the number inside; the fifth
  ticks it, and a tap then takes the last one back. The row opens the dua.
  These, and the evening's istighfar, stay listed after Maghrib until Fajr. The
  month's first night counts two prayers, its last day three.
- **One in place of another** (the tasbih for a day of Rajab not fasted) sits
  right under it, never behind "more". Ticking either unticks the other, and
  the two count as one.
- **Past aamaal** (also linked from My Stats): by Hijri year, the months
  ("18 days ticked · 12 fasts kept") and the nights and days something was
  ticked in, latest first. Each opens as it was and can still be corrected.
  Nights and months with nothing ticked are not listed.
- **An occasion's page:** the same list. One to come can be read, not ticked.
- **A month's page:** the last seven days as rings, the picked day's acts under
  **Each day**, **Each night** and **Any time in the month**, and how many fasts
  were kept (a day counted once, whichever list it was ticked in).
- **When:** a night runs from Maghrib on its eve to Fajr. A day runs from Fajr
  and stays until midnight, as a fast is ticked once it is over; a month's fast
  (and the tasbih instead of it) stays listed until midnight too. Months turn
  at Maghrib.
- **Ticks** are kept by Hijri year and occasion ("1448/ramazan-19-night"), not
  by civil date, so two phones whose moon was sighted a day apart agree. They
  live in, and sync with, Daily Aamaal's document, and are kept some three
  years. A count is kept per day, so two devices used on different days add up;
  on the same day the later count wins. Counting
  is sent once, on leaving the counter, not at every tap.

### Daily Aamaal
The reader's own list for every day, opened from Aamaal Tracker. **Off until
they start it**, and nothing on Home offers it (owner, 2026-12-25). **The five
daily prayers are not on it by themselves**: they are obligatory and taken as
prayed. A reader who wants them adds them in one tap from the suggestions, and
Qaza Tracker covers missed ones. A day not finished is only a ring less full.

- **Page:** the date under the title, **Edit** top-right; a card of the last
  seven days, each its date in a ring that fills with the day, with arrows
  to the weeks before (a past day can be picked and still ticked); "2 of 5
  done"; then one card with a row per item: circle, name, chevron. A row
  with somewhere to go (a dua, the Quran, the tasbeeh, Today's Recitations)
  opens it and only its circle ticks; any other ticks from anywhere on it.
  Under the list, one line saying finished readings are ticked by
  themselves and, signed out, a line offering **Sign in**.
- **The day runs from Fajr to Fajr** (4 am without a location), so a dua or
  the night prayer after midnight counts for the evening it belongs to; the
  page says so between midnight and Fajr.
- **A new list:** Tasbih al-Zahra, Quran, Dua or ziyarat (any one of Today's
  Recitations), Salawat, Istighfar.
- **Edit list:** **Add to my list** (any zikr from the app, the reader's own
  words, or one-tap suggestions: Night prayer, Sadaqah, Friday ghusl, Dua
  Ahad, Ziyarat Ashura, Ziyarat Warith, Kumayl on Thursdays, Nudba on
  Fridays), remove (with Undo), drag to reorder, tap a line to choose its
  weekdays, and the **Show on Home** switch. Changes save as they are made.
- **Ticked by the app:** finishing a zikr, reading Quran and counting a full
  tasbih tick their lines. Never one the reader unticked that day.
- **Sync:** local first, so it works offline and signed out; signed in, the
  list is one small document (`users/{uid}/stats/daily_aamaal`), written a
  few seconds after the last tick and read when the app is opened, at most
  every ten minutes. Two devices' changes are merged tick by tick, the later
  one winning; signing in adds what was kept while signed out.

### My Stats
Streak card (days in a row, the best, today's state in words with a tick),
History card (Zikrs / Verses / Qaza chips, one bar per day with its value
on top, today in accent, Week / Month / All time), Your most recited, then
today's Quran progress, privacy note and community sections as cards.

### Zikr reminders
- List: **Add a reminder**, then one card; a row has a tile (the prayer's
  glyph when it's relative to a prayer, a clock otherwise), the title,
  "Thursdays · 15 min after Maghrib" and a switch. Tapping a row edits it;
  Remove moves into the edit page.
- Form: **What** (a zikr from the library, "From Duas"), **Repeat on** (seven
  44 px day buttons + "Every day"; a new reminder starts on the zikr's own
  weekdays, else every day, and the first tap on a form still set to every
  day picks that day alone), **When** (At a set time / Around a
  prayer; the prayer, a minutes stepper in 5s, Before / After), and a
  plain-words summary above the pinned **Add reminder** button: "Thursdays,
  15 minutes after Maghrib (about 6:56 pm this week)".

### Islamic events notifications
From Settings → Notifications → Islamic events, or the bell on the
Calendar. Off until turned on. One switch ("Notify me of events"), then
**Which events** (Wiladat and Eids / Shahadat and days of mourning / Other
days, by events.json's colour, all on by default). No choice of when: each
event comes at Maghrib on its eve, when its Islamic day begins (8:00 pm
without a location), so with the Maghrib Azan on, the two arrive together.
The notification reads "Birth of Imam Ali (a.s.)" over "Tonight · 13
Rajab"; a tap opens the Calendar on that day.

Scheduling (`planEventNotifications`): a fixed budget of pending
notifications (40 on Android, 8 on iOS, where the Azan gives up those slots
while events are on), filled with the next two events, then one per Hijri
month ahead (its first `major` day, else its first day), then the soonest of
the rest. So the busy months (Rajab, Sha'ban) can't use it all up, and a
reader who doesn't open the app still hears of at least one event a month.
Every launch plans again from that day.

### Tools
- **Tasbeeh:** segmented Tasbih al-Zahra / Free count; in Zahra mode the
  current phrase in Arabic + transliteration, "12 of 34", three phase bars
  (34/33/33). Whole panel is the tap target. −1, total, Reset with
  confirmation. Beep/vibration/targets behind the settings button. Each
  mode keeps its own count; the free count keeps today's `count` pref, so
  someone part-way through one opens on Free count. Zahra marks 34, 67 and
  100; the targets in settings are the free count's.
- **Rakaat:** 2/3/4 switcher, sensor status pill (tap it to turn automatic
  counting off or on), "Rakaat N of M" in large type, rakaat bars, sajdah
  dots + "1 of 2 sajdahs"; Undo / Start over; placement help as a link.
  N is the rakaat being prayed: once both sajdahs of a rakaat are counted
  the next one shows ("Rakaat 2 of 4, 0 of 2 sajdahs"). **Dim mode** after
  6 seconds without touches: numbers only on black, tap to brighten. Only
  while the sensor counts (counting by hand means a tap after every
  sajdah, which the dim page would swallow), never under a screen reader,
  and the page brightens by itself when the prayer is complete.
- **Qibla:** "Pointing towards" as a labelled button (**Change** opens
  today's holy-sites sheet), the dial (today's `QiblaCompassDial`, round-3
  colours: Kaaba marker, the phone's forward line), the instruction in
  large words ("Turn right 12°", "Facing the Kaaba"), and Distance /
  Direction / You face tiles. "About this compass" behind the ⓘ button;
  permission states keep today's copy, as cards above the dial; the
  calibration card sits below the instruction, so it never moves the dial,
  and shows only after a few seconds of coarse readings (worse than 30°).
- **Qaza:** a summary card (left to make up in large type, done, a progress
  bar) with **Prayed a full day** and **Work out how many I owe** (today's
  "Calculate my qaza" sheet) as buttons rather than an app-bar icon. One
  row per prayer: the name, "248 left · 12 done", one **Prayed** button, and
  ⋯ for Add a missed one / Undo / Edit count. "Dhuhr" becomes "Zuhr", as
  everywhere else. Namaz-e-Ayat and Other sit behind a header link until
  used; Fasts work the same with **Fasted**.
- **Prayer times in flight:** **Add a flight**, then a card per flight (the
  route in large type, the cities, date and departure, duration and landing
  time, a pill naming what comes in on board, ⋯ for edit / remove). One
  flight: a departs / arrives card, **In the air** (each time on both
  clocks, how long after take-off and where, the Qibla relative to the
  aircraft), **On the ground** (what to use instead), and "How these are
  worked out".
- **City picker:** offline search over a bundled GeoNames city list
  (≈25k cities, CC BY; the airports list misses Karbala, Qom, Kuwait City
  and others), "Use my current location instead" row. A chosen city is
  stored as manual and never overwritten by GPS refreshes.

### Learn Namaz
- **Landing:** a one-paragraph introduction, a card list of the five prayers
  ("4 rakaat · surahs quietly"), then Before you pray, After the prayer, Good
  to know, and whose rulings these are.
- **A prayer:** one step per page, swiped or moved with **Previous** /
  **Next** in a bar that never scrolls away (**Done** on the last). "Step 5 of
  21" under the prayer's name with a progress bar, and below it a band that
  always shows "Rakaat 1 of 2" with rakaat bars and **All steps**, a sheet
  that lists every step by rakaat and jumps to one. At large text the band
  wraps to two lines.
- **A step:** the posture drawing, its name, one or two short sentences,
  aloud or quietly where it matters, a card per recitation (when to say it,
  how often, then Arabic, transliteration and translation as the reader's
  settings have them), and Good to know. A small **Recommended** tag marks
  what may be left out; what is obligatory carries none.
- **Drawings:** faceless outlines in `accent` on a neutral fill; those
  seen from the side face right in every language (never mirrored), with the
  turbah in solid `accent`. See `docs/PRAYER_GUIDE.md`.

## Responsive behaviour

One design at every width: the same tokens, cards, chrome and tab bar.
What changes is how much sits side by side. Three screen classes
(`ScreenClass` in `lib/widgets/responsive_content.dart`):

| Width | Class | Covers |
|---|---|---|
| < 600 | Phone | Phones, any orientation |
| 600–1023 | Tablet | Tablets in portrait, small browser windows |
| ≥ 1024 | Desktop | Web and desktop, tablets in landscape |

**Gutters and columns.** 16 px page gutter on a phone, 32 from tablet up.
Content is centred in one of three widths, so a page never stretches to
the window:

- **720 — one column** (`largeTitlePageWidth`, the default): forms,
  settings-like lists and tools — Azan, Zikr reminders and their form,
  Playlists, Downloads, Daily Aamaal, Flights, About, News, Account, All features,
  Tasbeeh, Rakaat. Lines stay readable and a row's switch stays near its
  label.
- **1120 — wide** (`widePageWidth`, Home's width): pages with more to show
  at once — Home, the zikr lists, Favorites, Quran, Library and a book's
  chapters, Today's Recitations, Search results, Recent sessions, the zikr
  picker, Settings, My Stats, Qaza and Qibla.
- **Readers**: a 640 px column on a tablet, 720 from desktop up
  (`readerColumnWidth`), with the top bar running the full width — Back
  at the window's edge, the title centred — as in `W-Reader`.

The large title, Back button and actions line up with the content column
they head, at every width.

**Long lists go two to a line** where the column is 880 px or more (a
wide page on a desktop or a landscape tablet): one card, rows in reading
order left to right, a 1 px line between the columns, each pair as tall
as its taller row (`SliverCardList`). Below 880 the same card is one
column. Applies to every list built on `SliverCardList` (zikr lists,
surahs and juz, Favorites, books, chapters, search results, Today's
Recitations' groups).

**Dashboards go two columns** at the same 880 (`WideColumns`), most-used
on the left:

- Where a section's height depends on the reader, it has no fixed side:
  each in turn goes under the shorter column (`WideColumns`' `floating`), so
  the two end about level. Below, those follow "then".
- **Home** — prayer card, Today, Continue · Shortcuts, then Daily Aamaal, the
  hadith and Get the app (web) (from 600 already; see Home).
- **Settings** — the sign-in card, Appearance, then Prayer times,
  Notifications, Reading, Offline audio, Support. The version line stays
  centred under both.
- **My Stats** — streak, totals, history, then most recited, Quran progress
  with the privacy note, and the community, arranged however the two columns
  end most level (`mostEven`).
- **Qaza** — the summary card (or "Missed prayers for a while?") · the
  prayer rows, then Fasts.
- **Qibla** — the dial (up to 380 px) and the turn instruction · Pointing
  towards, notices, the Distance / Direction / You face tiles and the
  location line. On a tablet in portrait the one column keeps its phone
  order with a 380 px dial; a phone keeps 300.
- **Quran** — the Surahs / Juz / Collections switcher and **Go to a verse**
  share a line, each over one of the list's columns, instead of two
  full-width bars.

**Floating fields keep a field's width.** A list's **Find** field and the
Search field stay centred and at most 640 px wide (Search's plus its
Close button), over whatever width the page has. The tab bar stays
bottom-centre at every width, 290 px from tablet up.

**Pickers are dialogs from tablet up.** Everything opened with
`showAdaptiveSheet` — theme, font, text size, Hijri adjustment and every
other choice sheet, Edit shortcuts, the verse menu, Merits, the reading
position picker — is a bottom sheet on a phone and a centred dialog
(560 px, 20 px corners, ground colour, no drag handle, at most 88 % of the
height) from 600 up; as are the city picker and Go to a verse. A sheet
stretched along the bottom of a wide window reads as a banner rather than
a question.

**Text & reading** stays a bottom sheet on phones and tablets, so the text
it changes is still in view above it, and from desktop up is a 400 px
panel down the window's end edge (16 px inset, 20 px corners, the glass
shadow, a light 12 % scrim) beside the reading column.

**Keyboard and mouse** (web, desktop, a tablet with a keyboard):

- **Esc** goes back a page, as Back does; it closes a dialog, sheet or
  menu first, never leaves the first page, and leaves a dialog that has
  to be answered alone.
- **/** and **Ctrl+K** (**⌘K** on Apple keyboards) open Search from the
  tab roots.
- A mouse can drag the sideways strips (Continue, reading tracks, part
  chips, quick picks) as a finger does; everywhere else a mouse drag
  still selects text.

Calendar & Prayer Times puts the day beside the month from tablet width
up; see its section.

## Accessibility

- Contrast as in the token table; text never uses `chevron`.
- Real buttons with semantics labels for every icon-only control
  (profile, search, back, favourite, remove/add shortcut).
- Respect the system "reduce motion" (no capsule animations) and provide a
  solid fallback for the glass when blur is unavailable or expensive.
- Everything must reflow at 1.5× app text size; labels wrap to two lines
  rather than truncate where they can.

## Build order

1. Theme tokens + `ThemeMode.system` + three-tab shell with glass bar and
   search button.
2. Home sections (prayer card, Continue, Shortcuts + editor, next event,
   hadith) and All features.
3. City fallback and bundled city list.
4. Verse search parsing and the Go-to-verse picker.
5. Reader top bar, tools capsule, Text sheet, part chips (Quran and zikr).
6. Settings sign-in card, Account page, back-up nudges.
7. First-run setup and the "What's new" flow.
8. Tasbeeh and Rakaat redesign, dim mode.
9. Tablet and web layouts.
10. Search page and zikr lists (the bottom find field, when sub-lines,
    Arabic on its own line, Today's Recitations groups).
11. Azan.
12. Library, Playlists, Downloads, My Stats, Zikr reminders.
13. Qibla, Qaza, Prayer times in flight, Account.
14. Calendar & Prayer Times.

Each PR ships with before/after screenshots in `docs/pr-screenshots/`.
