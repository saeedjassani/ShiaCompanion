# Shia Companion

[![CI](https://github.com/saeedjassani/ShiaCompanion/actions/workflows/ci.yml/badge.svg)](https://github.com/saeedjassani/ShiaCompanion/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

All the features needed by the lovers of Ahle Bayt (may Allah's peace and
blessings be upon them) in one app: duas, ziyarats, the Quran, prayer times and
more, free and without ads.

It is open source so that anyone can check the text and fix it: a dua or a
translation is easier to get right when many people can read it. The goal is
the most complete Shia app there is, built by the community.
**[You can help, with or without code.](#contributing)**

<p>
  <a href="https://play.google.com/store/apps/details?id=com.developer110.shiacompanion">Google Play</a> ·
  <a href="https://apps.apple.com/us/app/shia-companion/id1492517189">App Store</a> ·
  <a href="https://shiacompanion.app/">Web</a>
</p>

## Features

- **Duas, Ziyarats, Munajat and Aamal**: a large library of Arabic text with
  transliteration and translation, audio recitations (streamed or downloaded
  for offline use), reading-progress tracking and shareable deep links.
- **Quran**: full text with translation, listen-and-follow recitation and a
  recitation tracker.
- **Prayer times and Hijri calendar**: location-based prayer times, azaan
  notifications, precise prayer alarms, home-screen widgets and an adjustable
  Hijri date with Islamic events.
- **Taqibaat and Namaz** guides, **Today's Recitations** for the day of the
  week, and **Zikr Reminders**.
- **Tools**: Qibla finder, tasbeeh counter, rakaat counter, qaza tracker and
  prayer times during flights.
- **Library**, hadith, favorites, playlists and personal reading stats, synced
  across devices when signed in.
- **In your language**: the app in English, Urdu, Persian, Arabic, Gujarati
  and French, with zikr translations in Urdu, Persian, Gujarati and French.
- **Everywhere**: Android, iPhone, a Wear OS watch app and the web.

## Tech stack

- [Flutter](https://flutter.dev) (Android, iOS and web from one codebase)
- Firebase: Authentication, Firestore, Realtime Database, Analytics,
  Crashlytics and Hosting (for the web app)
- Zikr content ships with the app as bundled assets (`assets/zikr.json` and
  `assets/zikr/<uid>`), so it works offline.

## Getting started

1. Install the latest [stable Flutter](https://docs.flutter.dev/get-started/install)
   release (CI always builds with latest stable).
2. Clone and fetch dependencies:

   ```bash
   git clone https://github.com/saeedjassani/ShiaCompanion.git
   cd ShiaCompanion
   flutter pub get
   ```

3. Run it:

   ```bash
   flutter run            # on a connected device or emulator
   flutter run -d chrome  # the web app
   ```

Before opening a pull request, run the same checks CI does:

```bash
flutter analyze
flutter test
```

## Project layout

| Path | What's there |
| --- | --- |
| `lib/pages/` | Screens (zikr reader, Quran, calendar, settings, ...) |
| `lib/services/` | Prayer times, notifications, audio, sync, deep links, analytics |
| `lib/data/`, `lib/models/` | Data loading and models |
| `lib/widgets/` | Shared UI components |
| `assets/zikr.json`, `assets/zikr/` | The zikr index and one content file per zikr |
| `assets/quran/`, `assets/hadith/` | Quran and hadith text |
| `scripts/` | Content import, proofreading and maintenance scripts |
| `test/`, `integration_test/`, `test_visual/` | Unit/widget, integration and visual tests |
| `docs/` | CI/release pipeline, test plans and other notes |

## Contributing

Contributions are welcome, and most of what the app needs takes no coding.

### No coding needed

- **Proofread a translation.** This is the most valuable help there is. If
  you read Urdu, Persian, Gujarati, French or Arabic, choose that language
  under Settings > Translation language, open a dua and read it against the
  Arabic. Many translations come from published books, but some were
  machine-translated and still need a native reader. Report anything wrong as
  below. A word that is off is worth reporting too.
- **Report a mistake in a dua or ziyarat**, in the Arabic, the
  transliteration or any translation:
  - in the app, select the text and tap **Suggest a correction**, or
  - [fill in the mistake form](https://github.com/saeedjassani/ShiaCompanion/issues/new?template=content_mistake.yml),
    saying which zikr, which line and what it should say.
- **Ask for a missing dua, ziyarat or feature, or share an idea**, in
  [Discussions](https://github.com/saeedjassani/ShiaCompanion/discussions).
- **Report a bug**:
  [open an issue](https://github.com/saeedjassani/ShiaCompanion/issues/new)
  with your phone, the app version (Settings > About) and what happened.

How translations are kept, and where each one comes from, is written up in
[`docs/TRANSLATIONS.md`](docs/TRANSLATIONS.md) and
[`scripts/zikr_i18n/SOURCES.md`](scripts/zikr_i18n/SOURCES.md).

### Code

- Fork the repo, make your change on a branch, make sure `flutter analyze`
  and `flutter test` pass, and open a pull request against `master`. See
  [Getting started](#getting-started).
- **App text** is never written into Dart: add it to `lib/l10n/app_en.arb`
  and to every other `app_<code>.arb`, and read it with `context.l10n`. See
  [`docs/TRANSLATIONS.md`](docs/TRANSLATIONS.md).
- **Content changes**: keep a zikr's title in `assets/zikr.json` and its
  `assets/zikr/<uid>` file in sync, and never change an existing `slug` (old
  links depend on it). If the zikr is translated, run
  `python3 scripts/zikr_i18n/zikr_i18n.py rebase` after editing it. See
  [`CLAUDE.md`](CLAUDE.md) for the title style guide and the project's notes.

See [`docs/CI.md`](docs/CI.md) for how CI and releases work.

## Contact

Questions or feedback: [developer110@hotmail.com](mailto:developer110@hotmail.com)

## License

[MIT](LICENSE)
