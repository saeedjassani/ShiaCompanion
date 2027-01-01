# CI and release pipeline

## Workflows

| Workflow | Trigger | What it does |
| --- | --- | --- |
| `ci.yml` | push to `master`, every PR, manual | Analysis, tests, web build + visual checks, Android APK |
| `ios-build.yml` | PRs touching `ios/`, `pubspec.yaml`, `pubspec.lock` or the workflow itself, daily, manual | iOS build, unsigned. See "When iOS is built" below |
| `web-preview.yml` | push to `master`, every PR, manual | Deploys a Firebase preview channel. Never touches production. |
| `web-release.yml` | push to `master` that changes the version in `pubspec.yaml`, manual | The only workflow that writes to the live site |
| `smoke-test.yml` | push to `master` that bumps the version in `pubspec.yaml`, manual | Runs the automated smoke crawler integration test on both an iOS Simulator and an Android emulator |
| `internal-testing.yml` | manual only | Builds any branch, commit or PR and uploads it to TestFlight and/or the Play internal testing track, or the Wear OS app to Play's Wear OS internal track. Never submits anything for review. |
| `android-widgets.yml` | PRs and pushes touching the Android home-screen widgets, manual | Robolectric renders and places every widget on SDK 24-36, then an emulator per API level (24, 26 and 28-36) hosts each one in a real `AppWidgetHost`. See "Android home-screen widgets" below |
| `wear.yml` | PRs and pushes touching the Wear OS app, manual | Tests, lint, screenshots and an unsigned release build of `android/wear`. Uploads nothing; see `docs/WEAR_OS.md` |
| `circles.yml` | PRs and pushes touching `cloudflare/circles` | Tests the Quran Circle server as Cloudflare runs it. Deploys nothing; `web-release.yml` does |
| `rules-deployed.yml` | push to `master`, PRs touching the rules, daily, manual | Fails when the live Firestore rules differ from `firestore.rules`. Read-only, never deploys. |

`ci.yml` runs analysis and tests first, on Ubuntu, and only starts the slow
platform builds once they pass. A failing test is reported in about three
minutes instead of after a twenty minute build that was going to fail anyway.

## Releasing the web app

Merging an ordinary change to `master` deploys to the `staging` preview channel
and nothing else. **The version in `pubspec.yaml` is what cuts a release:**

```bash
node scripts/bump_version.js     # 3.3.1+94 -> 3.3.2+95
git add pubspec.yaml && git commit -m "Bump version to 3.3.2"
git push
```

`web-release.yml` runs on any push to `master` touching `pubspec.yaml`, and its
first job decides whether that push was actually a release: it is one when no
`v<version>` tag exists yet. Editing `pubspec.yaml` without changing the version
— adding a dependency, say — finds `v3.3.2` already there and stops at the gate,
which is also what makes a re-push or a revert-and-redo harmless.

Once past the gate it re-runs analysis and tests, builds, runs the visual suite
against the built bundle, deploys to `live` (and to Cloudflare once that is set
up, see `docs/CLOUDFLARE_HOSTING.md`), and only then tags the deployed
commit `v3.3.2`. The tag is a record of what shipped rather than a trigger, so
pushing one by hand no longer deploys anything.

**Rolling back** is dispatching `web-release.yml` manually against an older tag.
The gate checks that tag's own `pubspec.yaml` agrees with its name, and the
tagging step is skipped since the tag already exists.

**Production still lags `master` between version bumps.** `staging` moves on
every merge while `https://shiacompanion.app` sits at the last released
version, without anything looking wrong. This matters most for SEO: the
pre-rendered `/zikr/<slug>` pages and the generated `sitemap.xml` only exist in
a deployed bundle, so until a release ships them, Search Console keeps crawling
the previous sitemap. Check the `live` row of `firebase hosting:channel:list`
against the version you expect before concluding anything about what Google can
see.

## SEO surface

Three things have to line up, and all three ship in the same bundle:

| File | Where it comes from |
| --- | --- |
| `sitemap.xml` | generated into `build/web` by `scripts/generate_zikr_seo_pages.js`; `web/sitemap.xml` is only the fallback |
| `/zikr/<slug>/index.html` | same script, one pre-rendered page per zikr (the 114 surahs among them) |
| `/quran`, `/quran/juz/<n>` | same script: the Quran index and one page per juz with its text; `/quran/<n>` is a redirect page to the surah's `/zikr/<slug>` |
| `/library`, `/library/<book>` | same script, from `LIBRARY_INDEX`: the build-web action sparse-clones `shiavault-library`'s `metadata.yml` files and condenses them with `scripts/library_seo_index.dart`. One page per book (credits, description, chapter titles, source); no chapter text, since every book is copied from another site. Search Console filed the book pages as thin duplicates when all 1,163 were listed (60% of the sitemap), so a book page is indexed and listed only with at least 100 words of its own (`MIN_BOOK_OWN_WORDS`: title, credits, description, chapter titles); the rest are `noindex, follow`. Each book page carries `Book` structured data and the author's other books, and every author with three or more books gets an indexed `/library/author/<slug>` page (slugs from `lib/utils/library_authors.dart`, which the app also uses to open that link as the library filtered to the author). Skipped when `LIBRARY_INDEX` is unset, as in the pre-push hook |
| `robots.txt` | checked in at `web/robots.txt`, points at `SITE_ORIGIN/sitemap.xml` |
| `llms.txt`, `*.md` | for AI assistants, see below |

`test_visual/specs/seo.spec.js` asserts all of it against the built bundle.
The failure it exists to catch is quiet: if `sitemap.xml` is missing from
`build/web`, the `**` rewrite in `firebase.json` answers with the app shell
while the `headers` rule still labels it `application/xml`. That is a 200 no
crawler can parse, and Search Console reports it as **"Couldn't fetch"** — which
reads like a network problem and is not one.

Every `<loc>` must resolve to a real file in the bundle. A path that exists only
through the rewrite returns the same app shell as every other such path, so
Google folds it into the home page instead of indexing it.

It must also be the **final** URL, not one that redirects. The generated pages
are written as `<slug>/index.html`, and Hosting's default is to serve those at
`/<slug>/` while 301ing `/<slug>` to it — the opposite of the slash-less form
the generator emits as `<loc>`, `rel=canonical`, `og:url` and the JSON-LD `url`.
That left Google following a 301 to a page naming the redirecting URL as its
canonical. `"trailingSlash": false` in `firebase.json` inverts it so the
slash-less form is what serves.

If you ever change `trailingSlash`, change the canonical form in
`generate_zikr_seo_pages.js` with it — they have to agree, and `serve.js`
mirrors the setting so the suite will tell you when they don't.

### Text for AI assistants

`web/llms.txt` (checked in) tells an assistant where the text is. The same
script writes the text as Markdown beside the pages: `/zikr/<slug>.md`,
`/quran/<surah>.md` and `/quran/<surah>/<ayah>.md`, listed in `/zikr.md` and
`/quran.md`. They are English only, hold no library text, and carry
`X-Robots-Tag: noindex`, so they never compete with the pages in search. The
app never loads them.

A path at the root, or under `/quran`, that ends in a file extension is not
rewritten to the app, so a file that does not exist (`/openapi.json`) is a real
404. A word without a dot still opens the app: old `/<slug>` links depend on it.

**Flutter's semantics stay off for readers.** Without them a browser agent sees
only an "Enable accessibility" button. Turned on for everyone, scrolling Dua
Kumayl or Al-Baqarah drew 12-18% fewer frames, and Dua Kumayl took 25-30% more
main-thread time (desktop Chromium, software rendering, 2026-12-28). So
`web/index.html` presses that button only when `navigator.webdriver` is true.
An agent working in someone's own Chrome is not marked that way: it presses the
button itself, or follows the hidden link to `llms.txt`.

## Domains

Production is `https://shiacompanion.app`, a custom domain on the
`shia-companion` Hosting site. The site's default `https://shia-companion.web.app`
keeps serving the same bundle, because links shared before the custom domain
point at it. The app still opens those links (`_appDeepLinkHosts` in
`lib/utils/deep_links.dart`, the Android intent filter, the iOS associated
domains), but everything it builds or shares, and every canonical URL and
sitemap entry, uses `shiacompanion.app` (`appWebOrigin`, and `site-origin` in
`.github/actions/build-web/action.yml`), so search engines index one origin.

## Security rules and Cloud Functions

**Nothing deploys these automatically.** Rules and functions only reach
production when someone runs

```bash
firebase deploy --only firestore:rules   # firestore.rules
firebase deploy --only database          # database.rules.json
firebase deploy --only functions         # functions/src
```

A merged change that skips this is silently missing from production. Verse
notes (Firestore rules), the My Stats community totals (Realtime Database
rules) and the function that publishes those totals all shipped that way.
Deploy rules *before* the app that needs them ships.

`rules-deployed.yml` turns this into a red check for Firestore: it reads the
live rules and diffs them against `firestore.rules`
(`scripts/check_rules_deployed.js`). The failure shows the diff and the deploy
command. A PR that changes Firestore rules stays red until they are live; that
order is the safe one.

The Realtime Database and functions are not checked. Reading RTDB rules needs
Firebase Realtime Database Admin. Viewer can read the data but gets a 401 on
`/.settings/rules.json`. Admin would let the key rewrite all user data and
the rules, and the key is a repo-wide secret, so after merging a change to
`database.rules.json` or `functions/`, deploy it by hand.

### One-time setup

The check uses the `FIREBASE_SERVICE_ACCOUNT_SHIA_COMAPNION` secret that the
Hosting workflows already use. That service account needs the read-only
**Firebase Rules Viewer** role (`roles/firebaserules.viewer`) in Google Cloud
console → IAM for `shia-comapnion`. Without it the job fails with a 403 that
names the role.

## Where to test changes before releasing

| Channel | URL | Updated by | Lifetime |
| --- | --- | --- | --- |
| `live` | https://shiacompanion.app | a version bump in `pubspec.yaml` | permanent |
| `staging` | https://shia-companion--staging-3dxo2xwu.web.app | every merge to `master` | 30 days, reset on each deploy |
| per-PR | posted as a comment on the pull request | every push to the PR | 7 days |

`staging` is the one to check before cutting a release: it always holds what is
currently on `master`.

Every deploy also prints its URL to the **run summary**, at the top of the
workflow run page in the Actions tab. That is the quickest place to look and it
is always correct, which a bookmark is not — see the caveat below.

To list the channels directly:

```bash
firebase hosting:channel:list --site shia-companion --project shia-comapnion
```

`--site` is **not optional**. The project id is misspelled (`shia-comapnion`)
but the site is not (`shia-companion`), and without `--site` the CLI queries a
near-empty site of the same name as the project and reports a stale `live` row
and no preview channels at all. Same distinction in the console:
https://console.firebase.google.com/project/shia-comapnion/hosting/sites/shia-companion

**Browsers recheck every file** (`Cache-Control` on `/**` in `firebase.json`,
as Cloudflare does for the live site). Firebase's own default lets them keep a
file for an hour, so after a deploy a browser could run the new
`main.dart.mjs` with the old `main.dart.wasm`; the app then fails to start and
the plain page of links shows instead (2027-01-01).

**The staging URL is stable, but not permanent.** The hash belongs to the
channel rather than to any single deploy, so redeploying does not change it.
Preview channels are capped at a 30-day expiry by Firebase, and this one's
clock resets on every merge to `master`. If `master` goes untouched for longer
than that, Firebase deletes the channel and the next merge recreates it —
expect a new hash then, and prefer the run summary over a bookmark.

## Testing layers

Three layers, each catching what the others cannot.

### 1. Unit and widget tests — `test/`

Logic and behaviour. Runs in seconds.

### 2. Page render tests — `test/ui/page_render_test.dart`

Renders each screen at phone, tablet and desktop viewports in both light and
dark themes, and fails on any framework error raised while laying it out.
`RenderFlex` overflows, bad constraints and nulls during build all surface
here. No golden files to maintain.

The screen list is `homeMenuItems` itself rather than a copy, so a new menu
entry is covered the day it is added. Nothing needs adding here for it.

**Firebase.** Screens reach it two ways, and `test/ui/firebase_test_doubles.dart`
answers both. `FavoritesManager` and `QazaTrackerManager` hold Firestore, Auth
and Database instances in field initialisers, so `setupFirebaseCoreMocks` plus
`Firebase.initializeApp` runs first or every one of them throws
`[core/no-app]`. The reads those screens start in `initState` are then
answered with empty results by mock channel handlers; without them the call
raises `MissingPluginException`, which surfaces as an unhandled async error
and fails the test for a reason unrelated to rendering. Screens render their
empty state, which is what a new user sees.

**Excluded:** `Qibla Finder`, which hosts a `WebViewWidget` and asserts unless a
`WebViewPlatform` is registered. Registering a fake means implementing the
controller, widget, navigation delegate and cookie manager interfaces, at which
point the test exercises those stubs rather than the screen — the screen being
little more than a Scaffold around the web view. The exclusion set in the test
file carries this reason.

## Timezone

`flutter test` must pass in any zone, not just the UTC that CI happens to run
in. Prayer time code is the place this breaks: a `DateTime` built from
year/month/day is local unless it is explicitly UTC, and mixing the two shifts
a comparison by the machine's offset — invisible on CI, a failure on a
developer's laptop. `dateTimeForTime24` preserves whichever zone its date
argument used for exactly this reason. When touching this area, check with

```bash
TZ=Pacific/Kiritimati flutter test    # UTC+14
TZ=Pacific/Midway flutter test        # UTC-11
```

### 3. Web visual and smoke tests — `test_visual/`

Playwright, against the real built bundle, served through `serve.js`, which
mirrors the rewrite rules and content-type headers in `firebase.json`. This is
the layer that catches web-specific breakage the Dart tests cannot see: a bad
wasm build, a missing asset, a broken rewrite, a page that never paints.

The app renders into a canvas, so there is nothing meaningful in the DOM to
assert against. `web/index.html` removes `#app-loading` on the
`flutter-first-frame` event, so that element disappearing is a direct signal
that the engine booted and produced a frame — which is exactly the blank-white-
page failure mode, inverted.

Each test also fails on uncaught exceptions, console errors and any same-origin
asset returning 4xx/5xx. Third-party and network noise is filtered by an
explicit allowlist in `specs/helpers.js`.

Running it locally:

```bash
flutter build web --wasm
node scripts/generate_zikr_seo_pages.js   # WEB_BUILD_DIR=build/web
cd test_visual && npm install && npx playwright install chromium
npm test
```

#### Screenshot baselines

Committed under `test_visual/specs/__screenshots__/linux/`, keyed by platform
because a Flutter canvas does not rasterise identically across operating
systems. CI (linux) owns the enforced set; whatever a local run seeds for its
own platform is gitignored.

**Four screenshots are compared: `privacy` and `delete-account-form`, at both
viewports.** The Flutter routes are deliberately not compared — the home screen
picks a random hadith, so its height changes between loads and shifts
everything below it. Those routes assert first frame, a laid-out canvas, no
console errors and no same-origin 4xx instead, which is what actually matters.

A missing baseline **fails on CI** and seeds locally. That asymmetry is the
point: seeding and passing is right the first time, when there is nothing to
compare against, but left in place any screenshot added later is quietly never
checked — the run seeds it, goes green, and nobody learns the assertion is
inert. The failing CI run still attaches the seeded image, which is the only
way to obtain a linux baseline from a macOS machine: download the
`playwright-web` artifact and commit the file.

Regenerate deliberately after an intended UI change:

```bash
cd test_visual && npm run test:update
```

### 4. Cross-platform smoke crawler — `integration_test/`

Uses Flutter's built-in `integration_test` framework to boot the real app on
an iOS Simulator and an Android emulator, dismiss initial popups, crawl
through all core navigation sections, and test search without throwing
uncaught exceptions. One test file covers both platforms.

See [`docs/SMOKE_TESTS.md`](SMOKE_TESTS.md) for full configuration, local
execution via `scripts/run_ios_smoke_test.sh` (iOS) or `flutter test` directly
(Android), and GitHub Actions workflow `.github/workflows/smoke-test.yml`.

### 5. Android Robo test — Google Play Pre-launch report

Exercises the Android release APK on real and virtual devices across
different Android OS versions and form factors, autonomously, beyond the
fixed set of screens the smoke crawler above visits. This runs entirely
through the Play Console on every upload to a testing track — there is no
CI workflow for it.

See [`docs/ROBO_TESTS.md`](ROBO_TESTS.md) for the guided Robo script
(`android/robo_script.json`) and how to configure it in Play Console.

### 6. Android home-screen widgets — `android/app/src/test/.../widgets`, `android/app/src/androidTest/`

The widgets (`ShiaCompanionGlanceWidgets.kt`) are Glance, so nothing in
`test/` reaches them. Each renders through the receiver, a WorkManager job
and a Glance session before `AppWidgetManager.updateAppWidget()` replaces the
launcher's loading spinner (the `initialLayout`), and each of those steps
differs between Android versions.

- `WidgetRenderTest` (Robolectric, SDK 24-36): composes every widget at six
  launcher sizes, before and after the app has published data and in a
  published colour palette, and inflates the RemoteViews as a host would.
- `WidgetPlacementTest` (Robolectric, SDK 24-36): binds widget ids, sends
  each receiver `APPWIDGET_UPDATE` and waits for the spinner to go, then has
  the app publish and refresh (`refreshAll`, as `refreshWidgets` does) and
  checks the placed widgets pick the data up.
- `WidgetHostTest` (instrumented): the same on an emulator, in a real
  `AppWidgetHost` with the system's own update broadcast.

`android-widgets.yml` runs all three; locally, from `android/`:
`./gradlew :app:testDebugUnitTest` (after `flutter build apk --debug
--config-only` has written the wrapper), or `:app:connectedDebugAndroidTest`
with a device attached. Update widgets with `refreshAll()`, never Glance's
`updateAll()`: on a widget whose session is still running, `updateAll()`
re-sends what it composed before.

## iOS builds and Xcode

### Why Runner links libswiftCompatibility56.a explicitly

Under Xcode 26 the app failed to link:

```
Error (Xcode): Undefined symbol: __swift_FORCE_LOAD_$_swiftCompatibility56
```

Two separate things were going on.

**1. Why the symbol is needed at all.** `FirebaseAnalytics` ships as a
precompiled binary whose device slice leaves that symbol undefined and expects
the linker to supply it — `nm -u` on
`FirebaseAnalytics.xcframework/ios-arm64/…/FirebaseAnalytics` shows it, and
`FirebaseAuth` does the same. Apple still provides it: `nm` on
`libswiftCompatibility56.a` in Xcode 26.6 reports it as a defined symbol for
arm64 and arm64e. Xcode 26 simply stopped putting that library on the link
line, so Runner names it explicitly.

Upgrading Firebase is not an alternative. 12.17.0, three releases newer than
the pinned 12.14.0, still leaves the symbol undefined — checked by downloading
the release and inspecting the binary.

**2. Why `$(TOOLCHAIN_DIR)` cannot be used to find it.** On the macOS 26
runners the Metal toolchain is mounted as a MobileAsset cryptex, and
`TOOLCHAIN_DIR` resolves to *that* during the link phase:

```
/var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-…/
Metal.xctoolchain/usr/lib/swift/iphoneos/libswiftCompatibility56.a
```

which does not exist. Note that `xcodebuild -showBuildSettings` reports
`TOOLCHAIN_DIR` as the XcodeDefault toolchain — the value differs between that
query and the actual build, so the setting cannot be trusted from a query
alone. A machine without the Metal cryptex mounted resolves it correctly, which
is why this reproduced only in CI.

**`DT_TOOLCHAIN_DIR` always names the Xcode default toolchain**, so that is what
the build settings use.

The archive is passed by absolute path rather than `-lswiftCompatibility56`. A
minimal reproduction on the runner confirmed the linker resolves it equally well
either way; the absolute path is preferred because a wrong directory then fails
with the offending path in the message, rather than an unhelpful
`library 'swiftCompatibility56' not found`.

Both settings are applied to all three build configurations of the Runner
target in `Runner.xcodeproj`, and verified by the `ios-xcode-26` CI job.

### When iOS is built

`ios-build.yml` runs on PRs that touch the iOS project or the app's packages,
once a day on `master`, and by hand (**Actions → iOS build → Run workflow**,
with any branch). It was a job in `ci.yml`, on every PR and push, until
2026-12: of the 40 CI runs that failed last, 38 had an iOS job GitHub never
found a Mac for ("The job was not acquired by Runner"), most of them on
PRs that changed only text or audio. Such a run says nothing about the code; re-run
it.

A Dart change that breaks only iOS now shows up in the daily run rather than
on its PR. Run the workflow by hand on a branch that might, such as one
calling a platform channel in a new way.

### Runner labels

A single `ios` job builds on `macos-latest`, currently Xcode 26.

It used to be two: `macos-15` for the build that had to pass, and an advisory
`macos-latest` job carrying `continue-on-error: true` to show whether the newer
toolchain worked yet. That arrangement existed only because the link failure
above was unsolved, and it cost a second full iOS build — roughly fifteen
minutes of macOS runner time — on every push. With the link fixed and the
advisory job green, the pin and the duplicate build are gone.

If a future Xcode breaks the build again, the failure belongs in the open
rather than behind `continue-on-error`. Pin `runs-on` to the last known good
`macos-NN` deliberately and for as short a time as possible.

## Uploading test builds

`internal-testing.yml` puts a build of any branch, commit or pull request on
TestFlight and the Google Play internal testing track without merging it
first: **Actions → Internal testing → Run workflow**, with the branch name or
PR number in *ref* and *platforms* set to both, ios or android. `wear`
uploads the Wear OS app instead, to Play's `wear:internal` track; it only
works once Wear OS is a form factor in Play Console (docs/WEAR_OS.md). It only
uploads. Testers you have added can install the build, and store users never
see it unless that build is later promoted or submitted for review by hand.

It signs and uploads with the Codemagic CLI tools, the same ones Codemagic's
machines use. Since this repository is public, GitHub doesn't charge for its
macOS minutes.

### Crash symbols

Crash reports are only readable if Crashlytics has the build's symbols, so the
last step of each phone job sends them:

- **Android:** `android/scripts/upload_crashlytics_mapping_with_retry.sh` sends
  the R8 mapping, under the mapping ID compiled into the bundle. The Gradle
  plugin only compiles in a real ID while `mappingFileUploadEnabled` is true;
  up to 4.5.0 (148) it was false, so those builds' Kotlin and Java frames
  stay scrambled in Crashlytics. Play has their mappings (App bundle explorer
  → the version → Downloads) for `retrace`.
- **iOS:** the archive's build phase sends the dSYMs, and
  `ios/scripts/upload_dsyms_to_crashlytics.sh` sends them again with retries.

If that step fails, the build is already in the store's testing track. Don't
run the job again; download the artifact it kept and run the same script with
its path.

Play gets the mapping and native symbols inside the bundle. It still warns that
the watch app has no debug symbols: its one native library,
`libandroidx.graphics.path.so`, comes from Google without any.

### Going back to the store version

- **iOS:** reinstall from the App Store, which replaces the TestFlight build.
- **Android:** Play never installs a lower version code over a higher one, so
  leaving the test doesn't bring the production build back. Uninstall and
  reinstall from the Play Store, which loses anything not synced to an
  account, or wait for the next production release with a higher version code.
  That is the reason to try a risky change on iOS first.

### One-time setup

Add these as secrets of the `Prod` environment (Settings → Environments →
Prod → Environment secrets). Only the upload jobs name that environment,
so no other workflow, including CI on pull requests, can read them. A
platform's job stops at its first step, naming whatever is missing.

**iOS**

| Secret | Value |
| --- | --- |
| `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect → Users and Access → Integrations → App Store Connect API: the Issuer ID above the key list |
| `APP_STORE_CONNECT_KEY_IDENTIFIER` | The Key ID of a team key with **Admin** access. Admin is needed to create the certificate and profiles. |
| `APP_STORE_CONNECT_PRIVATE_KEY` | The whole `AuthKey_<KeyID>.p8` file, `BEGIN`/`END` lines included. Apple offers it for download once only. |
| `CERTIFICATE_PRIVATE_KEY` | The RSA private key behind the Apple Distribution certificate. See below. |

For `CERTIFICATE_PRIVATE_KEY`, reuse the key Codemagic signs with if you
have it. Otherwise generate one:

```bash
ssh-keygen -t rsa -b 2048 -m PEM -f testflight_cert_key -q -N ""
cat testflight_cert_key   # paste this, then delete both files
```

The first run creates an Apple Distribution certificate for a new key, and
later runs reuse it. Creating it doesn't revoke Codemagic's certificate, but
Apple caps how many distribution certificates a team can hold. If that limit
is ever hit, revoke unused ones in the developer portal.

**Android**

| Secret | Value |
| --- | --- |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS` | The JSON key of a Google Cloud service account. See below. |
| `ANDROID_KEYSTORE_BASE64` | The upload keystore, base64-encoded: `base64 -i upload-keystore.jks` on macOS, `base64 -w0 upload-keystore.jks` on Linux |
| `ANDROID_KEYSTORE_PASSWORD` | `storePassword` from `android/key.properties` |
| `ANDROID_KEY_ALIAS` | `keyAlias` from `android/key.properties` |
| `ANDROID_KEY_PASSWORD` | `keyPassword` from `android/key.properties` |

The keystore is the **upload** key Play App Signing knows, the same one local
release builds use through `android/key.properties`. For the service account,
reuse the JSON key Codemagic publishes with if you have it. Otherwise:

1. In Google Cloud, in any project, enable the *Google Play Android Developer
   API*, create a service account, and download a JSON key for it.
2. In Play Console → Users and permissions, invite the service account's email
   with access to this app and the *Release to testing tracks* permission.

Testers need to be on the internal testing track's tester list and to have
opened its opt-in link once (Play Console → Testing → Internal testing).

### Version and build number

- **Version** defaults to the one in `pubspec.yaml`. App Store Connect refuses
  uploads for a version that has already been approved, so when `pubspec.yaml`
  still holds the live version, type the next one (e.g. `3.6.1`) in *version*.
  Play has no such rule. The version is shared by both platforms.
- **Build number** is worked out per store: one above the highest build ever
  uploaded to App Store Connect, or the highest version code on any Play
  track, or `pubspec.yaml`'s if that is higher. Nothing is committed back. If
  a later upload from another pipeline is rejected as a duplicate build or
  version code, bump the `+N` in `pubspec.yaml` past the test build's.

`ios/Runner/Info.plist` sets `ITSAppUsesNonExemptEncryption` to `false`,
which answers App Store Connect's export compliance question for every build.
A build from a branch that predates it shows **Missing Compliance** in
TestFlight until the question is answered by hand.

## Flutter version

Every workflow installs the latest Flutter release on the `stable` channel
(`subosito/flutter-action` with `channel: stable` and no `flutter-version`).
There is no pinned version to bump: CI, the web releases and Claude Code web
sessions (`.claude/hooks/session-start.sh`) all pick up a new stable release
as soon as it ships.

The trade-off is that a new Flutter release can turn CI red, or change a web
release build, with no code change in this repo. When that happens, fix the
code for the new release rather than pinning an old one.
