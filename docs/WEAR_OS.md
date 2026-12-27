# Wear OS app

A watch app for Android watches, the counterpart of the Apple Watch app in
`ios/ShiaCompanion Watch App`. **It has shipped.** The phone app's side of it
does nothing until the watch app is on a watch. "Shipping it" below records the
steps it took, for the next upload.

## What it does

The same three things as the Apple Watch app, plus a tile:

| Surface | What it shows |
| --- | --- |
| App, home | The next prayer large, with how long until it, the times after it in the phone's rolling window, today's hijri date and next event, the tasbeeh counter, and when it last synced |
| App, calendar | Today's hijri date and event, and the next twelve events |
| App, tasbeeh | A counter: tap anywhere or turn the crown/bezel, a ring filling to the target (33, 34, 100, 1000 or none), laps, minus, reset. A tick per count and a stronger buzz at each target |
| Tile | Next prayer and the two after it; the hijri date on the edge button opens the calendar. One timeline entry per prayer, so it moves on with the app closed |
| Complications | Next prayer (short and long text), hijri date (short and long), tasbeeh count (short text, and a ring) |

Prayer names, times, the location, hijri months and event names arrive from
the phone already in the phone's language. The screens' own words are in
`android/wear/app/src/main/res/values*/strings.xml`, in English, Urdu, Persian,
Arabic, Gujarati, French and Roman Urdu - keep the seven in step when adding one.

## How it is built

`android/wear` is a plain Gradle build of its own (Kotlin, Compose for Wear OS
Material 3, Tiles, Complications), **not a module of the phone app's
`android/` build**. Flutter runs `assembleRelease`/`bundleRelease` across every
project in `android/settings.gradle`, so including it there would build and
sign the watch app on every phone build. Kept apart, `flutter build` and
`ci.yml` cannot pick it up, and `internal-testing.yml` builds it only when
run with *platforms* set to `wear` (never as part of `both` or `android`).

It shares the phone app's package name (`com.developer110.shiacompanion`,
`.debug` for debug builds on both), version (read from `pubspec.yaml`) and
upload key (`android/key.properties`). The Data Layer only connects apps with
the same package name and signing certificate.

```bash
cd android/wear
./gradlew :app:assembleDebug           # app/build/outputs/apk/debug/
./gradlew :app:testDebugUnitTest       # logic tests
./gradlew :app:recordRoborazziDebug    # screenshots -> app/build/outputs/roborazzi/
```

**Round screens.** Every item in a `TransformingLazyColumn` applies
`rememberRoundScreenTransformationSpec()` (`ui/RoundScreenFit.kt`): Material
components through `transformation = SurfaceTransformation(spec)`, the app's
own rows through `transformingSurface`/`transforming` (`ui/ListItems.kt`),
each after `Modifier.transformedHeight(this, spec)`. It is Wear's
`rememberTransformationSpec()` plus a fit: each item is scaled down as far as
it takes for its rounded box to stay inside the circle, and fades out where
it would have to shrink below 30%. Wear's spec alone shrinks rows only deep
in the edge zone, and Play rejected both 100146 and 100147 ("Watch shapes")
for rows and text cut off just inside it. Items must fill the list's width.
`RoundScreenFitTest` draws each list screen unmasked, scrolls it top to
bottom in 4% steps, and fails on any pixel outside the circle (failing
frames are kept in `app/build/outputs/round-fit/`); a new screen or list
item belongs in it.

Library versions are the newest that build with the phone app's toolchain (AGP
8.13, compileSdk 36). Wear Compose 1.7 needs AGP 9.1 and compileSdk 37; move
both builds up together.

### Phone to watch

The phone already writes everything the watch needs: the home-screen widgets'
snapshot (`HomeScreenWidgetService`, saved by `MainActivity`'s
`saveWidgetData`). After every widget refresh `WearSync`
(`android/app/.../shiacompanion/wear/`) puts the same keys the Apple Watch
gets into one Data Layer item, `/shia_companion/snapshot`.

- **Dormant without the watch app.** `WearSync` first asks whether any paired
  watch advertises `shia_companion_wear_app`. Only the watch app does, so until
  it is installed somewhere nothing is written. On a phone without the Wear OS
  companion app the lookup fails and is ignored.
- The watch keeps the last snapshot, so the app, tile and complications all
  work with the phone out of reach. The schedule covers eight days, the
  calendar thirty.
- On opening, the watch reads any snapshot already synced and sends
  `/shia_companion/request_snapshot`; `PhoneWearListenerService` answers by
  re-sending, even with the phone app closed. It also sends one when the watch
  app first appears on a watch.
- The phone advertises `shia_companion_phone_app`, so the watch can say
  "install the phone app" rather than "phone out of reach".

The keys and paths are written out on both sides (`WearSync.kt`,
`WearProtocol.kt`, `WatchSnapshot.kt`); change them together.

## Testing without a watch

- **Screenshots.** The `Wear OS` workflow (`.github/workflows/wear.yml`) runs on
  every PR touching the watch app and uploads a `wear-screenshots` artifact:
  every screen on a small (192dp) and a large (227dp) round watch, and in Urdu
  to check right-to-left. Scrolled captures show the bottom of each list.
- **Emulator.** Android Studio -> Device Manager -> Create device -> Wear OS
  -> "Wear OS Large Round" (API 34 or later). Install with
  `./gradlew :app:installDebug`. To get real data, pair it with a phone
  emulator that has Google Play and the phone app's debug build: Device
  Manager's "Pair Wearable" on the phone emulator, then the Wear OS app on the
  phone. Without a phone the watch app shows "Waiting for phone", which is
  itself worth checking.
- **A real watch**, before shipping: anyone with a Wear OS 3+ watch (Pixel
  Watch, Galaxy Watch 4 or later) in the Play internal-testing group, once the
  Wear track exists (below).

## Still to check on a device

Things a screenshot cannot show:

- [ ] Crown/bezel counting speed: `ROTARY_PIXELS_PER_COUNT` in
      `CounterScreen.kt` is a first guess. One click of a Galaxy bezel should
      be one count.
- [ ] Haptics feel right (tick per count, stronger at each target).
- [ ] Sync on first install, after a location change on the phone, and after
      the phone app's language changes.
- [ ] The tile and the complications roll over at a prayer time with the app
      closed, and update after a sync.
- [ ] Tapping each complication and the tile's edge button opens the right
      screen, and swiping back reaches home.
- [ ] Battery: the app keeps no service running; the tile and complications
      use timelines. Check nothing wakes more than expected.

## Shipping it

1. **Device checks above.**
2. **Play Console, once:** Setup -> Advanced settings -> Form factors -> add
   **Wear OS**. That creates Wear OS tracks next to the phone's; a Wear OS
   build only ever goes to those.
3. **Run the upload:** Actions -> Internal testing -> Run workflow with
   *platforms* `wear`. It tests, builds a signed bundle with the phone's
   upload key, and uploads it to the `wear:internal` track. Wear OS builds
   are reviewed. The upload sends them for review, unless Play holds
   changes after a rejection and refuses to from the API: then it commits
   the release without sending it, and you press **Send for review** on
   Play Console's Publishing overview. Add testers who
   own Wear OS watches to that track in Play Console; they install from the
   Play Store on the watch.
4. **Check the version codes** in the run's log the first time (below).
5. **Store listing:** Wear OS screenshots, and the Wear OS quality checklist
   (dark, round-friendly, works offline, tile and complication previews). The
   full description must name the tile and the complications: Play rejected
   100146 for leaving them out (2026-11-28; the wording is in
   `docs/STORE_LISTING.md`). Actions -> **Play Wear OS listing** puts both
   on Play: every language's Google Play full description from
   `docs/STORE_LISTING.md`, and `StoreScreenshotTest`'s five square
   screenshots as the Wear OS screenshots
   (`scripts/play_listing/wear_listing.py`). Its *dry_run* (the default)
   prints the description diffs and the screenshots there now; a real run
   commits without sending for review. It leaves alone a language whose
   description differs from the doc by more than the Wear OS line. The tile's picker preview
   (`res/drawable/tile_preview.xml`) is still the Maghrib glyph; replace it
   with a screenshot of the tile from a device.
6. Promote from the Wear OS internal track when ready.

### Version codes

Play keys version codes by package, across every track and form factor, and
the phone and watch apps share one package. Each keeps to its own range and
only looks at its own tracks (`android/scripts/next_play_version_code.sh`,
used by both upload jobs):

| App | Range | Next code |
| --- | --- | --- |
| Phone | `pubspec.yaml`'s build number and up (137, 138, ...) | One above the highest on the phone's tracks (everything not `wear:*`) |
| Watch | 100000 + `pubspec.yaml`'s build number and up | One above the highest on the `wear:*` tracks |

Before this, the phone job took the highest code on *any* track, so the first
watch upload would have dragged the phone's numbering into the 100000s. The
phone job now fails rather than step into the watch's range. A local build
with no override uses 100000 + the pubspec build number
(`wearVersionCodeOffset` in `app/build.gradle.kts`).

The phone side needs no release step: it ships dormant in every phone build
from this change on, and starts syncing the moment a watch has the app.
