# Analytics

Two sinks, one call site: `lib/services/analytics_service.dart`.

Everything goes to **Firebase Analytics**, which is where retention, geography
and funnels come for free. The events worth *ranking* also increment counters in
the **Realtime Database**, because GA4 will not slice a custom parameter until it
is registered as a custom dimension, lags a day behind, and thins out older data.
Those counters are what the in-app **Usage Dashboard** reads, a few hours behind.

## Seeing the numbers

Home grid → **Usage** (admin only; the tile is not built for anyone else).
Ranges: Today / 7 days / 30 days / All time. It is laid out as a card per
question rather than one long list:

- **Headline tiles** — zikr opens, the share read to the end, different
  zikrs, searches, actions taken and library chapters.
- **Activity** — events per day, one line per kind (zikrs, screens,
  actions, library, streams).
- **Most opened zikrs**, each with how many were finished.
- **How zikrs were opened** — the entry points, as a share bar and a
  ranking (`zikr_source_*`, see below).
- **Search** — opened search, searches typed, results opened.
- **What people do** — a tile per feature group (see below) with its total,
  share and top action; a tile opens that group's full ranking.
- Playlists, library books, live streams and screens.

Every card shows its top five and opens the full ranking on a page of its
own. Every number shows its change against the equivalent previous period —
All time has no "previous" to compare against, so it skips the delta. The
widgets are in `usage_cards.dart`; `UsageOverview` lays them out from a
loaded snapshot, which is what `test/ui/usage_overview_test.dart` renders.

The tile comes from `adminHomeMenuItems`, kept out of `homeMenuItems` so the
grid every user gets stays a compile-time constant and admin state — which
arrives with the session refresh, not at startup — is read at build time. It
sets `countsAsFeatureUse: false`: the dashboard would otherwise appear in the
ranking it exists to display, and every visit to check the numbers would change
them.

Debug builds are excluded from both sinks on purpose — developer traffic would
skew the ranking and add users to GA4. `AnalyticsService.applyCollectionSetting`
also turns off what the native SDK logs by itself (`first_open`,
`session_start`). Flip `AnalyticsService.recordUsageInDebug` to exercise the
pipeline locally. So are web builds served from localhost or a Hosting preview channel
(`AnalyticsService.isDeveloperHost`), in both sinks: CI's visual tests open a
release build, and until 2026-12 made up most of the web users in GA4 and
nearly all of the "Delete Account Page" and "Deep Link Not Found Page" counts.

## Events

| Event | Fired from | Parameters |
|---|---|---|
| `screen_view` | `trackScreen()` on 23 pages | `screen_name`, `screen_class` |
| `zikr_view` | `ZikrPage.initState` | `zikr_uid`, `zikr_title`, `source` |
| `zikr_completed` | reader reaches the end *and* dwells | `zikr_uid`, `zikr_title` |
| `select_content` | alongside `zikr_view` | `content_type`, `item_id` |
| `library_view` | `ChapterPage`, book taps | `book_uid`, `book_title`, `chapter_uid` |
| `stream_view` | live streaming taps | `stream_title`, `link` |
| `feature_use` | everywhere below | `feature`, plus per-feature extras |
| `search` | `SearchPage`, once per settled query | `search_term`, `result_count` (`0`, `1-5`, `6-20`, `21+`) |

Searches that found nothing are `search` events with `result_count` = `0`:
the terms are what readers want and the app doesn't have.

### `feature_use` values

The dashboard sorts every one of these into a [`FeatureGroup`](#features-used-grouped)
before ranking them; the grouping below mirrors that.

**Zikr & library reading** — `zikr_counter_shown` (+`zikr_uid`),
`zikr_counter_used` (+`zikr_uid`, `counted`: taps as `1-2`, `3-9`, `10-32`, `33-99` or `100+`; sent
as the page closes or the app goes to the background, so a count broken off
and resumed is two; GA4 only), `zikr_text_opened` (+`zikr_uid`: the Text & reading sheet),
`zikr_auto_scroll_started` (+`zikr_uid`, `speed`, `source`: `tools` for the
button over the Quran, `text_sheet`), `zikr_audio_opened` /
`zikr_audio_play` (+`zikr_uid`), `zikr_bookmark_saved` (+`zikr_uid`) /
`zikr_bookmark_removed` / `zikr_bookmark_moved`, `zikr_shared` (+`zikr_uid`), `zikr_keep_awake_toggled`,
`zikr_focus_mode_toggled`, `zikr_share_as_image_toggled`,
`zikr_show_transliteration_toggled`, `zikr_show_translation_toggled` (all four
+`enabled`), `arabic_font_size_changed`, `english_font_size_changed`,
`arabic_font_changed` (+`font`), `zikr_slideshow_started` (+`zikr_uid`,
`languages`, the lines on screen joined with `_`), `library_shared` (+`book_uid`, `chapter_uid`,
`scope`), `library_offline_saved` / `library_offline_removed` (+`book_uid`).

**Aamaal Tracker** — `aamaal_tracker_ticked` (+`occasion`: which night, day or
month; never which act).

**Daily Aamaal** — `daily_aamaal_started`, `daily_aamaal_item_added` (+`item`: the app's own id,
or `custom`; the reader's own words are never sent) /
`daily_aamaal_item_removed`. Ticks are not counted: what someone did or did
not do that day is theirs.

**Gift a Khatm** (`Khatm Together` in its labels) — `shared_khatm_started`, `shared_khatm_link_shared`,
`shared_khatm_juz_taken` (+`for`: `self` or `someone_else`),
`shared_khatm_juz_read`, `shared_khatm_juz_freed` (+`whose`: `own` or
`someone_else`), `shared_khatm_round_started`, `shared_khatm_dua` (Dua Khatm
al-Quran from a finished one). Names, and which khatm, are never sent.

**Quran Circle** — `quran_circle_started` (+`by`: `juz` or `surah`),
`quran_circle_opened` (+`as`: `host` or `guest`), `quran_circle_link_shared`,
`quran_circle_turn_passed`. Names, and which circle, are never sent.

**Where a zikr open came from** — `zikr_source_*`, one per `ZikrOpenSource`
(see below), bumped by `AnalyticsService.zikrView` with every open. Not a
feature group: see [Features used, grouped](#features-used-grouped).

**Home menu** — `home_menu_*`, one per home menu item (Qibla, Tasbeeh, Qaza,
Calendar, Flights, Library, Favorites, …) (+`menu_item`). Choosing the Quran or
Favorites tab counts under the same key its old grid tile used
(`home_menu_favorites`, and `home_menu_surahs` or `home_menu_quran` for the
Quran tab depending on which screen it shows); the profile button on Home
counts as `home_menu_preferences`, and Home's shortcuts count under the
feature they open. `home_menu_all_features` is the All features page itself.

**Prayer & azaan** — `azaan_selected` (+`azaan`),
`azaan_notifications_toggled` (+`enabled`), `azaan_opt_in` (+`choice`),
`rakaat_prayer_completed` (+`total_rakaat`), `prayer_times_selection_changed`
(+`prayer_times`), `prayer_calendar_added` (+`days`, `times`: how many of
the eight) and `prayer_calendar_removed` for the prayer times in a phone
calendar, `qibla_target_changed` (+`target`), `city_chosen`
(+`source`: `picker` or `time_zone`, the prayer card's guess; +`country`) and
`device_location_chosen` (+`source`), for the city picker;
`city_times_viewed` (+`source`: `picker`, from "Just checking times", or
`calendar`; +`country`) for looking up another city's times without moving
there, and `city_nudge_answered` (+`answer`: `still_there` or `change_city`)
for the Home card's "Still in X?" when the phone's time zone no longer
matches the chosen city's.

`notification_opened` (+`kind`: `prayer`, `event`, `zikr_reminder` or
`other`) is a tap on one of the app's notifications.

`azan_played` is Play Azan on the Azan page. Before 2026-12 that was
`home_menu_play_azan`, which since counts opening the Azan page (on the web
it still plays).

**Account & tools** — `account_deleted`, `account_signed_in` (+`method`),
`favorite_added` (+`content_type`, `source`: where the heart is, a
`FavoriteSource`) / `favorite_removed` (+`content_type`), `favorite_reordered`,
`theme_mode_changed` (+`theme_mode`: `light`, `dark` or `system`; replaced
`dark_mode_toggled` along with the Dark mode switch),
`home_shortcuts_changed` (+`count`, `shortcuts`: the chosen ids in order),
`first_run_setup` (+`outcome`: `finished`, or `skipped` from Skip setup;
+`step`: 0 for the welcome, 5 for Back up), once when setup ends, GA4 only
(see below); its steps
count under their own keys (`azaan_opt_in`, `arabic_font_changed`,
`theme_mode_changed`, `account_signed_in`, `city_chosen`,
`device_location_chosen`),
`flight_added` / `flight_edited`, `qaza_updated` (+`operation`),
`tasbeeh_session` (+`count`, `mode`: `zahra` or `free`).

**Search** — `search`, `search_opened`, `search_app_opened` (+`item`: the
feature or setting opened from the results, e.g. `play_azan`, `theme`; a
feature also counts its own `home_menu_<id>`).

**Learn Namaz** — `prayer_guide_prayer` (+`prayer`) for a prayer opened,
`prayer_guide_completed` (+`prayer`) once per opening, on reaching its last
step (a jump there from All steps counts too), and `prayer_guide_wudu`;
grouped with Prayer & azaan on the dashboard (docs/PRAYER_GUIDE.md).
Screens: `Prayer Guide`, `Prayer Guide Steps`, `Prayer Guide Wudu`.

**Ziyarat Guide** — `ziyarat_guide_city` (+`city`), `ziyarat_guide_site`
(+`site`), `ziyarat_guide_directions` (+`site`); the shrine plan's
`ziyarat_guide_plan_open` (+`site`, `plan`), `ziyarat_guide_plan_feature`
and `ziyarat_guide_plan_directions` (+`plan`, `feature`: a zarih, gate or
tomb tapped, or walked to), `ziyarat_guide_plan_locate` (+`plan`); labelled
with the English name, keyed by the guide's stable ids
(docs/ZIYARAT_GUIDE.md). Screen: `Ziyarat Guide Plan`.

**Feedback** — `feedback_email_opened`, `content_requested` (+`request_type`,
`source`), and `content_request_matched` (+`source`) when the request form's
"Is it one of these?" had it already and they opened that instead of asking.

A key nothing above recognises still shows up on the dashboard, just under an
"Other" heading instead of a named group — see `FeatureGroup.other` in
`usage_dashboard_page.dart`.

Each home menu item names its id explicitly (`HomeMenuItem.analyticsId`), set
to what the old label-derived ids were, so a label can be reworded without
forking its counter. A genuinely new feature gets a new id:
`home_menu_surahs` and `home_menu_quran` are separate keys for separate
screens, and neither is merged into the other.

### `source` values

See `ZikrOpenSource`. The ids are database keys, so they never change; the
dashboard label for each is `AnalyticsService._sourceLabels`, because half of
them do not explain themselves.

| Id | What it means |
|---|---|
| `list` | Tapped in a category list |
| `search` | Tapped in the search results |
| `favorites` | Tapped in Favorites |
| `library` | Tapped from a library book |
| `todays_recitation` | Tapped in Today's Recitation |
| `live_streaming` | Declared, currently unused |
| `deep_link` | A URL from **outside** the app — a shared link, opened cold by the web launch route or while running by the home page's deep-link handler |
| `zikr_link` | A link **inside another zikr's own text**, resolved to a local uid by `extractZikrLinkSegment` and pushed by `ZikrPage._handleZikrLinkTap` |
| `ziyarat_guide` | Tapped in the Ziyarat Guide: a shrine's ziyarat rows, Before you go, or a link in its text |
| `prayer_guide` | Tapped in Learn Namaz: the zikr rows, or a surah linked in a step |
| `admin` | Opened from the admin zikr list |
| `home_widget_favorites` | Tapped an item in the Favorites home screen widget |
| `home_widget_recitation` | Tapped an item in the Today's Recitation home screen widget |
| `home_continue` | Resumed at its bookmark from a Continue card on Home (a Quran track resumed there is `quran_resume`) |
| `home_today` | Tapped in the Today section on Home (the full Today's Recitations page is `todays_recitation`) |
| `daily_aamaal` | Tapped on the Daily Aamaal page |
| `shared_khatm` | A juz opened from the shared khatm it was taken in, or Dua Khatm al-Quran from a finished one |
| `quran_circle` | A surah or juz shown in a Quran Circle; one open each time the circle moves to another |
| `aamaal_tracker` | An act tapped in Aamaal Tracker, or on its card on Home |
| `unknown` | Default — an entry point that forgot to pass a source |

The two link sources are worth keeping apart: `deep_link` measures sharing and
`zikr_link` measures cross-references in the corpus. A shared link that lands on
a zikr whose text then links onward produces one of each.

### Attributing a home screen widget tap

Both widgets open a URL `HomeScreenWidgetService` already builds with
`buildZikrDeepLinkUrl` / `buildLibraryDeepLinkUrl` — the same call a shared
link uses — so without anything extra a widget tap would be indistinguishable
from `deep_link`. `HomeScreenWidgetService` tags its own URLs with a `?src=`
marker (`_withWidgetSource`); `parseDeepLinkUri` reads it into
`DeepLinkTarget.source`, and the deep-link resolvers in `home_page.dart` and
`deep_link_launch_page.dart` use it in place of the default `deep_link` when
it's present. No native widget code was touched — both the iOS WidgetKit
widget and the Android Glance widgets just open whatever URL Dart already
wrote into shared storage, so tagging it there is enough. Library favorites
carry the same marker for consistency, but nothing reads it yet: `library_view`
has no per-source breakdown the way `zikr_view` does.

This only counts a *tap*. It says nothing about how many people have a widget
sitting on their home screen without ever tapping it — that would need native
code (`onEnabled` / `onDeleted` on Android; nothing comparably reliable exists
on iOS) and is deliberately out of scope here.

## Settings: user properties

A `*_toggled` or `*_changed` event says someone moved a setting, not what it
is set to. `AnalyticsUserProperties`
(`lib/services/analytics_user_properties.dart`) reports the current value of
each as a GA4 user property, which GA4 stamps on every later event: so both
"how many people have transliteration on" and "how many zikrs are opened with
it on" are one report.

| User property | Values |
|---|---|
| `show_translation`, `show_transliteration`, `focus_mode` | `on`, `off` |
| `translation_language`, `app_language` | the language's code: `en`, `ur`, `fa`, `ar`, `gu`, `fr` |
| `arabic_font` | `Qalam`, `Scheherazade` |
| `arabic_text_size` | rounded font size, `32` by default |
| `app_text_size` | percent, `100` by default |
| `azan` | `on` when any prayer notifies, else `off` |
| `azan_prayers` | how many do, `0` to `8` |
| `azan_sound` | the sound's id, `mixed` when prayers differ, `none` when off |
| `prayer_method` | `automatic` or the method's id |
| `hijri_dates` | `automatic` or `adjusted_<days>` |
| `theme_mode` | `system`, `light`, `dark` |
| `signed_in` | `yes`, `no` |
| `favorites_count` | `0`, `1-5`, `6-20`, `21+`; Quran verses saved are not in it |
| `notifications_allowed` | `yes`, `no`: what the OS allows (iOS says `no` before it has asked too) |
| `exact_alarms_allowed` | `yes`, `no`; Android only |

`AnalyticsService` compares them with what it last sent before every GA4
event and sends the changed ones first, so a setting never has to report
itself. To add one, add it to `AnalyticsUserProperties.current` and register
it in GA4 (below). The web sends no Azan or permission properties.

Two to read with care:

- `show_translation` and `show_transliteration` are the switches, not what is
  on screen. Transliteration never shows in Urdu, Persian, Arabic or
  Gujarati, nor translation in Arabic, whatever the switch says: filter by
  `translation_language`. And `show_transliteration` = `on` is not always a
  choice: installs from before it went off by default keep it on unless
  they turned it off.
- `translation_language` is the saved choice, or the app language without
  one. A web visit that opened at a language's own address (`/ur/zikr/...`)
  reads in that language without changing it.

They are not on the in-app dashboard, whose counters are events, not people.
Compare settings within app versions that have them: older versions show as
`(not set)`.

## Features used, grouped

`featureGroupFor` (in `usage_dashboard_page.dart`) buckets every `feature_use`
key into a `FeatureGroup` before the dashboard ranks it, so "Features used"
reads as a handful of sections instead of one flat list mixing home-menu taps,
zikr actions, prayer settings, account changes and search. It matches
`home_menu_*` and `zikr_source_*` by prefix and everything else against a fixed
set per group (see the list above) — a key that matches nothing falls into
`FeatureGroup.other` rather than vanishing from the ranking, which is also the
safety net for a `feature()` call nobody has sorted into a group yet.
`groupFeatureRows` does the actual split and is unit tested directly, so a
regrouping mistake shows up without a live database.

Two kinds of `feature` counter stay out of the groups, both filed at parse time
by `parseUsageTotals` / `parseUsageDays`:

- **`zikr_source_*`** go to their own "How zikrs were opened" section. Each is
  a zikr open recorded a second time, so among the features it counted every
  open twice (in "Zikr opens" and again in "Feature uses"). Inside "Finding
  content" it counted it a third time: Home → Favorites → a zikr logged
  `home_menu_favorites` *and* `zikr_source_favorites`. They are kept out of
  "Events per day" and the per-area chart for the same reason.
- **Automatic events** are left out entirely (`_unrankedFeatureKeys`):
  `first_run_setup` (every new install passes through it),
  `rating_positive_action` (fires alongside a share, bookmark or favorite
  already counted under its own key), `quran_legacy_bookmark_retired` (a
  migration) and the historical `recitation_tracker_updated`. The first three
  now call `feature(..., countOnDashboard: false)`, which still sends the GA4
  event with its parameters but writes no counter. Use it for anything the app
  does on its own rather than something a person chose.

## Why `zikr_view` lives in `ZikrPage`, not in the tap handlers

A zikr is reachable from the category lists, search, favorites, today's
recitation, a shared deep link, and links inside another zikr. Logging at each
tap site meant new entry points silently went uncounted — which is exactly what
had happened to the home grid and to deep links. `ZikrPage.initState` is the one
place every route converges, so the count is complete by construction and
`source` carries the detail that used to be implied by *where* the log lived.

Keys are the **canonical** uid (`uid.split('|').last`), so an alias and its
target are one row rather than two.

## `search_opened` vs `search`

Tapping the search icon counts as `search_opened`; typing something that settles
counts as `search`. They answer different questions — how often people reach for
search at all, against how many searches they actually run — and with
`zikr_source_search` they read as a funnel: opened, searched, opened something.
An opened-but-never-typed search is a real signal on its own, and it is the only
one of the three that a user abandoning the screen still produces.

## Why a search is counted on a debounce, not on submit

`SearchDelegate.buildResults` — the obvious hook, and where `search()` used to
be its only caller — runs only when the query is *submitted*. Nobody submits:
`buildSuggestions` already renders tappable tiles that open the zikr, so the
normal path is type → tap → gone, and `buildResults` never builds. The counter
read one search against every zikr opened with `source: search`.

`SearchPage` records a search when the query settles (900 ms), and
immediately when the user acts on it — taps a result, submits, or closes the
search. `isNewSearchTerm` keeps one refined query as one search: a term that
extends, or is extended by, the one already recorded does not count again, so
typing "kumayl" with a pause in the middle is one search and switching to
"ashura" is a second.

## Why `zikr_completed` needs a dwell gate

`zikrTabScrollFraction` treats a zikr too short to scroll as fully read the
moment it lays out. Scroll position alone would therefore rank a stray tap on a
two-line dua above a real recitation of Dua Kumayl. Completion additionally
requires time on the page of at least half the estimated reciting duration,
floored at 10 seconds.

## The headline tiles' period-over-period delta

Today / 7 days / 30 days each read one extra window — the equal-length period
immediately before the one on screen (yesterday, the previous 7 days, the
previous 30 days) — and `periodDelta` turns the pair into the "+12%" (or "New",
or "±0%") shown under each headline tile. All time has no previous period to
compare against, so it shows no delta at all rather than a meaningless one.

The previous window is read the same way the current one is — one
`orderByKey().startAt(...).endAt(...)` range query — and reduced to just the
three headline numbers by `previousTotalsFrom`, so a range change never pays
for a second full breakdown it will not render.

## Database layout

```
usage/
  totals/{metric}/{key}          -> int, all time
  daily/{yyyy-MM-dd}/{metric}/{key} -> int
  labels/{metric}/{key}          -> display string
```

The day key comes from `AnalyticsService.dayKey`, always in ASCII digits.
Until 2026-12 it was a `DateFormat` that followed the app language, and the
rules refused every counter from readers in Arabic, Persian, Urdu and
Gujarati (GA4 was not affected). Expect the counters to step up once that
release is out: that is the fix, not growth.

`{metric}` is one of `zikr`, `screen`, `feature`, `library`, `stream`. Adding a
metric means adding it to the whitelist in `database.rules.json` too, or the
writes bounce.

**Counters are sent in batches** (`UsageCounters`,
`lib/services/usage_counters.dart`). Each device adds its counts up, keeps them
across launches, and sends them in one REST request at most every six hours, as
the reader leaves the app or 15 seconds after a launch. The database bills for
downloads, which here were almost all connection overhead: in December 2026,
24,000 separate writes and 32 MB a day for counters whose data was under 2 MB.
A batch counts under the day each thing happened, so day totals fill in late but
right; what a reader did last before never coming back can be lost. Releases
before this one still write one at a time, which the rules also allow.
Deploy `database.rules.json` before a release that batches: the older rules
refuse anything but +1, and a refused batch is dropped.

Counters are written unauthenticated, because most users are guests and a
signed-out reader is still a reader. The rules bound the damage: writes must be
an increment of 1 to 100, keys must match `^[A-Za-z0-9_~-]{1,60}$`, the
metric must be whitelisted, and deletions are refused. Only an admin can read.

Every one of those conditions sits in the `.validate` on the **leaf** node, not
spread across the wildcard ancestors it reads more naturally on. `.validate`
does not cascade the way `.read`/`.write` do, and the guarantee that an
ancestor's `.validate` runs for a write aimed at a descendant is not one worth
leaning on for the only publicly writable path in the database — so `$day`,
`$metric` and `$key` are all checked at the node actually being written. The
`"$nested": {".validate": false}` under each leaf closes the matching hole from
the other side: `.write` *does* cascade downward, so without it a client could
write arbitrary structure at `usage/totals/zikr/G1/anything`.

`pruneUsageCounters` (in `functions/src/index.ts`) drops day buckets older than
400 days. All-time totals are never pruned.

### Deploying the rules

`database.rules.json` is the source of truth and is wired into `firebase.json`,
so `firebase deploy` now publishes rules along with everything else. The file
was seeded from the rules that were live in the console on 2026-08-22 and is a
faithful superset of them — `new_favs`, `hadiths` and `favorites` are reproduced
exactly as they were, with only `usage` added.

Deploy rules alone with:

```
firebase deploy --only database --project shia-comapnion
```

Until 2026-12 `new_favs` had `".read": true` at its root, so anyone, signed in
or not, could read (and, at $1 a GB, be billed to us for downloading) every
reader's legacy favorites. It is now read by its owner only: the code that
touches it (`_loadLegacyRealtimeFavorites`, `_deleteLegacyRealtimeFavorites`)
only ever asks for the signed-in `user.uid`. `hadiths` and `favorites` are vestigial — nothing in
`lib/` reads or writes either path.

## GA4 setup, one time

Custom parameters do not appear in any GA4 report until they are registered.
Admin → Custom definitions → Create custom dimension, scope **Event**:

| Dimension name | Event parameter |
|---|---|
| Zikr UID | `zikr_uid` |
| Zikr title | `zikr_title` |
| Source | `source` |
| Feature | `feature` |
| Book title | `book_title` |
| Stream title | `stream_title` |
| Menu item | `menu_item` |
| Azaan | `azaan` |
| Prayer times shown | `prayer_times` |
| Sign-in method | `method` |
| Qibla target | `target` |
| Setup outcome | `outcome` |
| Setup step | `step` |
| Azan opt-in choice | `choice` |
| Setting on or off | `enabled` |
| Language | `language` |
| Theme mode | `theme_mode` |
| Theme palette | `theme_palette` |
| Arabic font | `font` |
| Azan sound | `sound_id` |
| App text scale | `scale` |
| Playback or scroll speed | `speed` |
| Calendar tradition | `tradition` |
| Chosen city country | `country` |
| Search result count | `result_count` |
| Notification kind | `kind` |
| Counted on the tasbeeh | `counted` |

And with scope **User**, one per property in
[Settings: user properties](#settings-user-properties), the dimension named
like the property.

The caps are 50 event-scoped and 25 user-scoped dimensions.
Registration is **not** retroactive — data only appears from the day you create
each dimension, which is the argument for doing it before the next release
rather than after.

`screen_name` needs no registration: `logScreenView` fills the parameters GA4's
built-in screen reports already read.

The SDK's own screen reporting is off (`google_analytics_automatic_screen_reporting_enabled`
in the Android manifest, `FirebaseAutomaticScreenReportingEnabled` in
`Info.plist`): it logged the one activity behind every page as "(not set)",
about 104,000 of December 2026's 470,000 `screen_view`s. Releases before it
still do, so leave "(not set)" out of comparisons.

An event's screen name is the last page **opened**, not the one on screen:
nothing is logged on coming back to a page. A heart tapped in a list after
reading a zikr says `Zikr Page`. Give an event a `source` of its own where the
place matters.

## Reading the numbers

`python3 -I scripts/usage_report.py` prints how the reader's controls,
favorites and search are used, from GA4 (read-only; it needs
`scripts/serviceAccountKey.json`). `--days 30`, `--end 2027-01-25` and
`--versions 5.0.0,5.0.1` choose what it covers. Without `--versions` it names
the releases that send the newer events: run it again with those, or the
readers still on older ones make the newer controls look less used. `--infer` also works out which
zikr the counter and auto-scroll were opened on for releases that didn't say
(before 2027-01), by the zikr opened last on the same phone model, version and
country; it prints how often that guess is right where the answer is known
(85-90 % in December 2026).

## What is deliberately not counted

### Unique users

The RTDB counters are plain increments made
unauthenticated, so every number here is **events, not people**. Nothing in the
schema can tell one device from another, and nothing should be added lightly:
de-duplicating per person means a `seen/{metric}/{key}/{identity}` marker per
identity per key per day, which multiplies the write volume by the fan-out of
the ranking and hands an unauthenticated client a path it can pad indefinitely.

GA4 already answers this. Every event carries an app-instance id, so *Users* is
reported next to *Event count* for free — once the custom dimensions above are
registered, "how many people used Qibla" is a report, not a schema change.
Treat the dashboard as the live ranking and GA4 as the source for reach.

### Apple Watch

`ios/ShiaCompanion Watch App` and `ios/ShiaCompanionWatchWidgets` reach neither
sink. A watchOS target cannot call `AnalyticsService` — it runs no Flutter
engine, and the Firebase watchOS SDK is not in the Podfile. Counting it means
relaying: the watch already talks to the phone over `WCSession`, and
`AppDelegate.m`'s `didReceiveMessage:replyHandler:` already answers the
`{"request": "snapshot"}` the watch sends on launch and on reachability, so
that handler is where a watch-side signal would be turned into a phone-side
event. Nothing is wired up today.
