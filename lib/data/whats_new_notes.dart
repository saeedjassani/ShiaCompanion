import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';

/// One point of a release's notes, read from the ARB files
/// (`whatsNew<build><Topic>`) so it shows in the reader's language.
typedef WhatsNewNote = String Function(AppLocalizations l10n);

/// One release's entry on the What's new page (Settings › What's new). An
/// install that updates past [buildNumber] without having opened the page
/// since gets a dot on Home's profile button and on the Settings row until
/// it does. See WhatsNewService.
class WhatsNewEntry {
  const WhatsNewEntry({
    required this.buildNumber,
    required this.versionName,
    required this.bullets,
    this.iosBullets = const [],
    this.androidBullets = const [],
  });

  /// The build number (pubspec.yaml's `+N`) this entry ships
  /// with. Compared against what an install last saw, so it only has to be
  /// correct relative to the entries around it, not globally unique in any
  /// other sense.
  final int buildNumber;

  /// The version people see in the store (pubspec.yaml's `x.y.z`), shown as
  /// the entry's "Version x.y.z" heading.
  final String versionName;

  /// Short, plain-language points shown on every platform - this is read by
  /// people who did not ask for a changelog, not a commit log entry. Say only
  /// what a person would notice.
  final List<WhatsNewNote> bullets;

  /// Extra points shown only on iOS. Never mention the other platform in
  /// either list: the App Store rejects "What's New" text that does.
  final List<WhatsNewNote> iosBullets;

  /// Extra points shown only on Android.
  final List<WhatsNewNote> androidBullets;

  /// The points to show on [platform]: the shared [bullets] followed by that
  /// platform's own. Other platforms (web, desktop) get the shared ones only.
  List<WhatsNewNote> bulletsFor(TargetPlatform platform) => [
    ...bullets,
    if (platform == TargetPlatform.iOS) ...iosBullets,
    if (platform == TargetPlatform.android) ...androidBullets,
  ];
}

/// Add one entry per release that changes something a person would notice,
/// oldest first - most releases add nothing here. Each point is a key in
/// every `app_<code>.arb`. [WhatsNewService] takes care of who gets a dot
/// and when; this list (and the ARB files) is the only thing a future
/// release should need to touch.
final List<WhatsNewEntry> whatsNewNotes = <WhatsNewEntry>[
  WhatsNewEntry(
    buildNumber: 139,
    versionName: '4.1.0',
    bullets: [
      (l10n) => l10n.whatsNew139Colors,
      (l10n) => l10n.whatsNew139Sections,
      (l10n) => l10n.whatsNew139Playlists,
      (l10n) => l10n.whatsNew139SoundPreview,
      (l10n) => l10n.whatsNew139Library,
      (l10n) => l10n.whatsNew139Content,
    ],
    androidBullets: [(l10n) => l10n.whatsNew139PrayerWidget],
  ),
  WhatsNewEntry(
    buildNumber: 140,
    versionName: '4.2.0',
    bullets: [
      (l10n) => l10n.whatsNew140Sajdah,
      (l10n) => l10n.whatsNew140AppIcon,
      (l10n) => l10n.whatsNew140Content,
      (l10n) => l10n.whatsNew140Fixes,
    ],
    iosBullets: [
      (l10n) => l10n.whatsNew140Siri,
      (l10n) => l10n.whatsNew140Spotlight,
    ],
    androidBullets: [(l10n) => l10n.whatsNew140PinPlaylist],
  ),
  WhatsNewEntry(
    buildNumber: 144,
    versionName: '4.3.0',
    bullets: [
      (l10n) => l10n.whatsNew144Sahifa,
      (l10n) => l10n.whatsNew144EventNotifications,
      (l10n) => l10n.whatsNew144Content,
    ],
    androidBullets: [
      (l10n) => l10n.whatsNew144Widgets,
      (l10n) => l10n.whatsNew144WearOs,
    ],
  ),
  WhatsNewEntry(
    buildNumber: 146,
    versionName: '4.3.0',
    bullets: [
      (l10n) => l10n.whatsNew146French,
      (l10n) => l10n.whatsNew146PrayerMethod,
      (l10n) => l10n.whatsNew146PlaybackSpeed,
    ],
  ),
  WhatsNewEntry(
    buildNumber: 147,
    versionName: '4.4.0',
    bullets: [
      (l10n) => l10n.whatsNew147Rajab,
      (l10n) => l10n.whatsNew147PrayerCalendar,
      (l10n) => l10n.whatsNew147Quran,
      (l10n) => l10n.whatsNew147EventDates,
      (l10n) => l10n.whatsNew147CustomColor,
      (l10n) => l10n.whatsNew147Content,
    ],
    androidBullets: [(l10n) => l10n.whatsNew147Azan],
  ),
  WhatsNewEntry(
    buildNumber: 148,
    versionName: '4.5.0',
    bullets: [
      (l10n) => l10n.whatsNew148Aamaal,
      (l10n) => l10n.whatsNew148LearnNamaz,
      (l10n) => l10n.whatsNew148Slideshow,
      (l10n) => l10n.whatsNew148Search,
      (l10n) => l10n.whatsNew148Qibla,
      (l10n) => l10n.whatsNew148Content,
      (l10n) => l10n.whatsNew148Translations,
      (l10n) => l10n.whatsNew148Fixes,
    ],
  ),
  WhatsNewEntry(
    buildNumber: 149,
    versionName: '5.0.0',
    bullets: [
      (l10n) => l10n.whatsNew149RomanUrdu,
      (l10n) => l10n.whatsNew149ZiyaratGuide,
      (l10n) => l10n.whatsNew149QuranCircle,
      (l10n) => l10n.whatsNew149SharedKhatm,
      (l10n) => l10n.whatsNew149AutoScroll,
      (l10n) => l10n.whatsNew149Asr,
      (l10n) => l10n.whatsNew149Recitations,
      (l10n) => l10n.whatsNew149Content,
    ],
  ),
];
