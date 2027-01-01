import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../constants.dart' show items;
import 'analytics_user_properties.dart';
import 'usage_counters.dart';

/// Two sinks behind one call site.
///
/// Everything goes to Firebase Analytics, which is where retention, geography
/// and funnels come for free. The events we want *ranked* — which zikr, which
/// feature — additionally increment counters in the Realtime Database, because
/// GA4 refuses to slice a custom parameter until it is registered as a custom
/// dimension, lags a day behind, and thins out older data. Those counters are
/// what [UsageDashboardPage] reads, a few hours behind (see [UsageCounters]).
class AnalyticsService {
  const AnalyticsService._();

  /// Metric buckets. `database.rules.json` whitelists exactly these names, so
  /// adding one here means adding it there too or the writes bounce.
  static const String metricZikr = 'zikr';
  static const String metricScreen = 'screen';
  static const String metricFeature = 'feature';
  static const String metricLibrary = 'library';
  static const String metricStream = 'stream';

  /// Debug traffic is developer traffic: it would skew the counters' ranking
  /// and add a user to GA4, so a debug build reports to neither. Flip to
  /// exercise the pipeline locally.
  static const bool recordUsageInDebug = false;

  /// Lets a test, which always runs in debug mode, see the events that a
  /// release build sends to GA4. The counters stay off.
  @visibleForTesting
  static bool sendEventsInTest = false;

  /// [date]'s key under `usage/daily`: "2026-12-22", in ASCII digits.
  ///
  /// Never through `DateFormat`: that follows the app language, so in Arabic,
  /// Persian, Urdu and Gujarati it wrote "٢٠٢٦-١٢-٢٢". `database.rules.json`
  /// refuses such a key, and with it the whole update, so nothing those
  /// readers did was counted.
  static String dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// A label is the human-readable name for a key. It does not change between
  /// two views in the same session, so write it once and skip the rest.
  static final Set<String> _labelledThisSession = <String>{};

  @visibleForTesting
  static void resetSessionState() => _labelledThisSession.clear();

  /// Widget tests render pages without standing up Firebase. Every entry point
  /// funnels through here so a missing app is a no-op rather than an unhandled
  /// async error that takes the screen down with it.
  static bool get _isLive =>
      Firebase.apps.isNotEmpty &&
      (!kDebugMode || recordUsageInDebug || sendEventsInTest) &&
      !(kIsWeb && isDeveloperHost(Uri.base.host));

  /// Turns the native SDK's own collection off in a debug build and on in any
  /// other. The SDK logs `first_open`, `session_start` and `user_engagement`
  /// by itself, which is enough to count a user without a single event from
  /// here.
  ///
  /// Set both ways because the SDK remembers it across launches: on iOS a
  /// debug build shares its bundle id with the release that may replace it.
  static Future<void> applyCollectionSetting() async {
    if (kIsWeb || Firebase.apps.isEmpty) return;
    await _guard(
      () => FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(
        !kDebugMode || recordUsageInDebug,
      ),
    );
  }

  /// Whether the web app is being served from [host] to us rather than to
  /// readers: a local build, which is what CI's visual tests (`test_visual/`)
  /// open, a Firebase Hosting preview channel (`<site>--<channel>-<hash>`), or
  /// the copy at Cloudflare's own address (docs/CLOUDFLARE_HOSTING.md).
  /// Those are release builds, so [kDebugMode] does not catch them, and the
  /// tests alone were four fifths of the "web users" in GA4.
  @visibleForTesting
  static bool isDeveloperHost(String host) =>
      const {'localhost', '127.0.0.1', '::1', '[::1]'}.contains(host) ||
      host.endsWith('.workers.dev') ||
      (host.endsWith('.web.app') && host.contains('--'));

  static bool get _shouldCount =>
      _isLive && (!kDebugMode || recordUsageInDebug);

  // ---------------------------------------------------------------------------
  // Screens
  // ---------------------------------------------------------------------------

  /// Records a screen view.
  ///
  /// Uses [FirebaseAnalytics.logScreenView] rather than a hand-rolled
  /// `screen_view` event so the SDK fills the parameters GA4's built-in screen
  /// reports actually read.
  static Future<void> screen(
    String screenName, {
    bool deferOnWeb = false,
  }) async {
    if (!_isLive) return;
    if (kIsWeb && deferOnWeb) {
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(seconds: 5));
    }
    await _log(
      () => FirebaseAnalytics.instance.logScreenView(
        screenName: screenName,
        screenClass: screenName,
      ),
    );
    _count(metricScreen, screenName, label: screenName);
  }

  // ---------------------------------------------------------------------------
  // Content
  // ---------------------------------------------------------------------------

  /// Records a zikr being opened, keyed by its canonical uid so an alias and
  /// its target are one row rather than two, and a retitled zikr keeps its
  /// history. Labelled with its English title whatever language it was read
  /// in (see [_zikrTitle]).
  ///
  /// [source] is where the tap came from — the thing that tells you whether
  /// search, the home grid or a shared link is doing the work.
  static Future<void> zikrView({
    required String uid,
    required String title,
    required String source,
  }) async {
    if (!_isLive) return;
    final canonicalUid = uid.split('|').last.trim();
    if (canonicalUid.isEmpty) return;
    title = _zikrTitle(canonicalUid, title);

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'zikr_view',
        parameters: {
          'zikr_uid': canonicalUid,
          'zikr_title': title,
          'source': source,
        },
      ),
    );
    // select_content stays because GA4 gives it a built-in report, and it is
    // free now that it fires from one place with a stable id.
    await _log(
      () => FirebaseAnalytics.instance.logSelectContent(
        contentType: 'zikr',
        itemId: canonicalUid,
      ),
    );
    _count(metricZikr, canonicalUid, label: title);
    _count(
      metricFeature,
      'zikr_source_$source',
      label: _sourceLabels[source] ?? 'Zikr opened via $source',
    );
  }

  /// Dashboard names for the [ZikrOpenSource] ids.
  ///
  /// The ids are stable because they are database keys, but "deep_link" and
  /// "zikr_link" read as the same thing to anyone who does not already know
  /// which is which, so the row says what the entry point actually was.
  static const Map<String, String> _sourceLabels = <String, String>{
    ZikrOpenSource.list: 'Zikr opened from a category list',
    ZikrOpenSource.search: 'Zikr opened from search',
    ZikrOpenSource.favorites: 'Zikr opened from favorites',
    ZikrOpenSource.library: 'Zikr opened from the library',
    ZikrOpenSource.todaysRecitation: "Zikr opened from today's recitation",
    ZikrOpenSource.liveStreaming: 'Zikr opened from live streaming',
    ZikrOpenSource.deepLink:
        'Zikr opened from a shared link (from outside '
        'the app)',
    ZikrOpenSource.zikrLink: 'Zikr opened from a link inside another zikr',
    ZikrOpenSource.ziyaratGuide: 'Zikr opened from the Ziyarat Guide',
    ZikrOpenSource.prayerGuide: 'Zikr opened from Learn Namaz',
    ZikrOpenSource.admin: 'Zikr opened from the admin list',
    ZikrOpenSource.playlist: 'Zikr opened from a playlist',
    ZikrOpenSource.downloads: 'Zikr opened from downloaded recitations',
    ZikrOpenSource.quran: 'Surah opened from the Quran screen',
    ZikrOpenSource.quranResume: 'Recitation resumed from where it left off',
    ZikrOpenSource.sharedKhatm: 'Juz opened from Khatm Together',
    ZikrOpenSource.quranCircle: 'Surah or juz opened in a Quran Circle',
    ZikrOpenSource.quranListenAndFollow:
        'Verse opened by listening to a recitation',
    ZikrOpenSource.homeWidgetFavorites:
        'Zikr opened from the Favorites home screen widget',
    ZikrOpenSource.homeWidgetRecitation:
        "Zikr opened from the Today's Recitation home screen widget",
    ZikrOpenSource.reminder: 'Zikr opened from a reminder notification',
    ZikrOpenSource.myStats: 'Zikr opened from My Stats',
    ZikrOpenSource.homeContinue: 'Zikr resumed from Continue on Home',
    ZikrOpenSource.homeToday: 'Zikr opened from Today on Home',
    ZikrOpenSource.unknown: 'Zikr opened from an untagged entry point',
  };

  /// Records a zikr being read to the end, which is the difference between a
  /// zikr people open and a zikr people actually recite.
  static Future<void> zikrCompleted({
    required String uid,
    required String title,
  }) async {
    if (!_isLive) return;
    final canonicalUid = uid.split('|').last.trim();
    if (canonicalUid.isEmpty) return;
    title = _zikrTitle(canonicalUid, title);

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'zikr_completed',
        parameters: {'zikr_uid': canonicalUid, 'zikr_title': title},
      ),
    );
    _count(metricZikr, '$canonicalUid~done', label: '$title (completed)');
  }

  /// Records a zikr starting to play inside a playlist, once per zikr per run
  /// (see PlaylistAudioService). Kept apart from [zikrView] under its own
  /// `~playlist` key so listening through a playlist never inflates the
  /// open counts, and still ranks per zikr on the dashboard rather than as
  /// one anonymous "playlist played" total.
  static Future<void> zikrPlaylistPlay({
    required String uid,
    required String title,
  }) async {
    if (!_isLive) return;
    final canonicalUid = uid.split('|').last.trim();
    if (canonicalUid.isEmpty) return;
    title = _zikrTitle(canonicalUid, title);

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'zikr_playlist_track_play',
        parameters: {'zikr_uid': canonicalUid, 'zikr_title': title},
      ),
    );
    _count(metricZikr, '$canonicalUid~playlist', label: title);
    _count(
      metricFeature,
      'zikr_playlist_track_play',
      label: 'Zikr played in a playlist',
    );
  }

  /// Records a zikr's recitation being played from its own page, once per
  /// page visit (see ZikrAudioPlayer). Like [zikrPlaylistPlay] it has a
  /// suffixed key of its own (`~audio`) so it never counts as an open; the
  /// dashboard ranks the two together as recitations played.
  static Future<void> zikrAudioPlay({
    required String uid,
    required String title,
  }) async {
    if (!_isLive) return;
    final canonicalUid = uid.split('|').last.trim();
    if (canonicalUid.isEmpty) return;
    title = _zikrTitle(canonicalUid, title);

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'feature_use',
        parameters: {
          'feature': 'zikr_audio_play',
          'zikr_uid': canonicalUid,
          'zikr_title': title,
        },
      ),
    );
    _count(metricZikr, '$canonicalUid~audio', label: title);
    _count(metricFeature, 'zikr_audio_play', label: 'Zikr audio played');
  }

  /// [uid]'s English title from the zikr index, falling back to [title].
  ///
  /// Callers hold whatever title they show, which outside English is the
  /// translated one; a label recorded from it would name the row in whichever
  /// language its last reader used.
  static String _zikrTitle(String uid, String title) {
    final english = items[uid]?.toString().trim() ?? '';
    return english.isEmpty ? title : english;
  }

  /// Records a library book or chapter being opened.
  static Future<void> libraryView({
    required String bookUid,
    required String bookTitle,
    String? chapterUid,
  }) async {
    if (!_isLive) return;
    if (bookUid.trim().isEmpty) return;

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'library_view',
        parameters: {
          'book_uid': bookUid,
          'book_title': bookTitle,
          if (chapterUid != null) 'chapter_uid': chapterUid,
        },
      ),
    );
    _count(metricLibrary, bookUid, label: bookTitle);
  }

  /// Records a live stream or shrine channel being opened. Keyed by title
  /// because the uid is a URL, which is not a legal database key.
  static Future<void> streamView({required String title, String? link}) async {
    if (!_isLive) return;
    if (title.trim().isEmpty) return;

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'stream_view',
        parameters: {'stream_title': title, if (link != null) 'link': link},
      ),
    );
    _count(metricStream, title, label: title);
  }

  // ---------------------------------------------------------------------------
  // Features
  // ---------------------------------------------------------------------------

  /// Records a feature actually being *used*, as opposed to its screen merely
  /// being opened. [name] is a stable snake_case id; [label] is what the
  /// dashboard shows a human.
  ///
  /// [countOnDashboard] false sends the event to GA4 only. That is for
  /// things the app does on its own, or that mirror an action already
  /// counted under its own key - the dashboard ranks choices people make, and
  /// those would only pad it.
  static Future<void> feature(
    String name, {
    String? label,
    Map<String, Object>? parameters,
    bool countOnDashboard = true,
  }) async {
    if (!_isLive) return;
    if (name.trim().isEmpty) return;

    await _log(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'feature_use',
        parameters: {'feature': name, ...?parameters},
      ),
    );
    if (countOnDashboard) _count(metricFeature, name, label: label ?? name);
  }

  /// Records the reader's Tasbeeh being shown over [uid].
  static Future<void> zikrCounterShown(String uid) => feature(
    'zikr_counter_shown',
    label: 'Tasbeeh counter shown',
    parameters: {'zikr_uid': uid.split('|').last.trim()},
  );

  /// Records that the reader's Tasbeeh was counted on over [uid], as the
  /// page closes or the app goes to the background: [count] taps since the
  /// last time, sent as a range ([countedRange]). Beside [zikrCounterShown]
  /// it tells counting from trying the button.
  ///
  /// GA4 only: on the dashboard it would rank one use of the counter twice.
  static Future<void> zikrCounterUsed(String uid, {required int count}) =>
      feature(
        'zikr_counter_used',
        parameters: {
          'zikr_uid': uid.split('|').last.trim(),
          'counted': countedRange(count),
        },
        countOnDashboard: false,
      );

  /// One or two taps are someone seeing what it does; a tasbeeh is 33 or
  /// more.
  @visibleForTesting
  static String countedRange(int count) => switch (count) {
    <= 2 => '1-2',
    <= 9 => '3-9',
    <= 32 => '10-32',
    <= 99 => '33-99',
    _ => '100+',
  };

  /// Records the "Prayer Times Shown" selection being saved — which times the
  /// home card, the list widget and the Up Next countdown treat as the next
  /// prayer.
  ///
  /// The counter says how often people change it at all; the chosen ids go to
  /// GA4, where the popular combinations are readable and a comma-separated
  /// list is not a problem the way it would be as a database key.
  static Future<void> prayerTimesSelectionChanged(List<String> ids) => feature(
    'prayer_times_selection_changed',
    label: 'Prayer times shown changed',
    parameters: {'prayer_times': ids.join(',')},
  );

  /// Records the prayer times going into a phone calendar for the first
  /// time: how many [days] ahead, and how many of the eight [times].
  static Future<void> prayerCalendarAdded({
    required int days,
    required int times,
  }) => feature(
    'prayer_calendar_added',
    label: 'Prayer times added to calendar',
    parameters: {'days': days, 'times': times},
  );

  /// Records the prayer times being taken out of the phone calendar.
  static Future<void> prayerCalendarRemoved() => feature(
    'prayer_calendar_removed',
    label: 'Prayer times removed from calendar',
  );

  /// Records the search screen being opened.
  ///
  /// Counted separately from [search] because the two answer different
  /// questions: this one is how often people reach for search at all, which is
  /// the honest measure of how much the feature is wanted, while [search]
  /// counts the searches actually typed. Together with `zikr_source_search`
  /// they read as a funnel — opened, searched, opened something.
  static Future<void> searchOpened() =>
      feature('search_opened', label: 'Search opened');

  /// Records a search. The term goes to GA4 only — free text does not belong in
  /// a database key, and GA4 already reports it.
  ///
  /// [results] is how many things the search listed. GA4 gets it as a range
  /// ([resultCountRange]), whose `0` picks out the searches that found
  /// nothing: what readers want and the app doesn't have.
  static Future<void> search(String term, {required int results}) async {
    if (!_isLive) return;
    await _log(
      () => FirebaseAnalytics.instance.logSearch(
        searchTerm: term,
        parameters: {'result_count': resultCountRange(results)},
      ),
    );
    _count(metricFeature, 'search', label: 'Search');
  }

  /// A dimension with a value per count would be noise in a report.
  @visibleForTesting
  static String resultCountRange(int results) => switch (results) {
    <= 0 => '0',
    <= 5 => '1-5',
    <= 20 => '6-20',
    _ => '21+',
  };

  /// Records a tap on one of the app's notifications. [kind] is `prayer`,
  /// `event`, `zikr_reminder` or `other`.
  static Future<void> notificationOpened(String kind) => feature(
    'notification_opened',
    label: 'Notification opened',
    parameters: {'kind': kind},
  );

  // ---------------------------------------------------------------------------
  // Counter plumbing
  // ---------------------------------------------------------------------------

  /// Bumps the all-time and per-day counters for one key. They are sent later,
  /// with others (see [UsageCounters]).
  static void _count(String metric, String rawKey, {String? label}) {
    if (!_shouldCount) return;

    final key = safeKey(rawKey);
    if (key == null) return;

    final trimmed = label?.trim() ?? '';
    final isNew =
        trimmed.isNotEmpty && _labelledThisSession.add('$metric/$key');
    UsageCounters.instance.add(
      metric,
      key,
      day: dayKey(DateTime.now()),
      // Capped because a title is a display string, not a payload.
      label: !isNew
          ? null
          : trimmed.length > 120
          ? trimmed.substring(0, 120)
          : trimmed,
    );
  }

  /// Realtime Database keys may not contain `.`, `$`, `#`, `[`, `]`, `/` or
  /// control characters, and the security rules narrow that further to a fixed
  /// charset so a hostile client cannot invent unbounded key space.
  ///
  /// Case is preserved: zikr uids like `L4~2` are the join key back into the
  /// in-memory `items` index, and lowercasing them would break the lookup.
  @visibleForTesting
  static String? safeKey(String value) {
    final sanitized = value
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9_~-]'), '-')
        .replaceAll(RegExp('-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    if (sanitized.isEmpty) return null;
    return sanitized.length > 60 ? sanitized.substring(0, 60) : sanitized;
  }

  /// Sends one GA4 event, after any setting that changed since the last one
  /// (see [AnalyticsUserProperties]), so the event is filed under the
  /// settings it happened with.
  static Future<void> _log(Future<void> Function() event) async {
    await _guard(AnalyticsUserProperties.sync);
    await _guard(event);
  }

  static Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } catch (error) {
      // Analytics is never allowed to be the reason a screen fails.
      debugPrint('AnalyticsService: dropped an event: $error');
    }
  }
}

/// Where a heart was tapped, sent with `favorite_added`.
///
/// GA4's own screen name can't say: it stays at the last page *opened*, so
/// a heart tapped in a list after coming back from a zikr counted as the
/// zikr's page. The ids are [ZikrOpenSource]'s where both have the place.
class FavoriteSource {
  const FavoriteSource._();

  static const String unknown = ZikrOpenSource.unknown;
  static const String list = ZikrOpenSource.list;
  static const String search = ZikrOpenSource.search;
  static const String todaysRecitation = ZikrOpenSource.todaysRecitation;
  static const String quran = ZikrOpenSource.quran;
  static const String library = ZikrOpenSource.library;
  static const String favorites = ZikrOpenSource.favorites;
  static const String ziyaratGuide = ZikrOpenSource.ziyaratGuide;
  static const String prayerGuide = ZikrOpenSource.prayerGuide;

  /// The heart in the reader's top bar, which only the web has.
  static const String reader = 'reader';
}

/// Where a zikr open came from. Stable ids, because they become database keys
/// and a renamed source would fork its own history.
class ZikrOpenSource {
  const ZikrOpenSource._();

  static const String unknown = 'unknown';
  static const String list = 'list';
  static const String search = 'search';
  static const String favorites = 'favorites';
  static const String library = 'library';
  static const String todaysRecitation = 'todays_recitation';
  static const String liveStreaming = 'live_streaming';
  static const String deepLink = 'deep_link';
  static const String zikrLink = 'zikr_link';
  static const String ziyaratGuide = 'ziyarat_guide';
  static const String prayerGuide = 'prayer_guide';
  static const String admin = 'admin';
  static const String playlist = 'playlist';

  /// Opened from the list of recitations saved for offline listening.
  static const String downloads = 'downloads';

  /// Opened by tapping a zikr reminder notification (see
  /// ZikrReminderService).
  static const String reminder = 'zikr_reminder';

  /// Tapped in My Stats' "most recited" lists (see MyStatsPage).
  static const String myStats = 'my_stats';

  /// Opened from the Quran screen - its surah list, juz list, go-to-verse box
  /// or Continue card. Separate from [list] so Quran reading can be told apart
  /// from browsing the categories generally.
  static const String quran = 'quran';

  /// Resumed from the Continue card, which is the signal that says whether
  /// daily recitation is actually being kept up.
  static const String quranResume = 'quran_resume';

  /// A juz opened from the shared khatm it was taken in (Khatm Together).
  static const String sharedKhatm = 'shared_khatm';

  /// A surah or juz a Quran circle was at, or moved on to.
  static const String quranCircle = 'quran_circle';

  /// Opened by listening to a recitation and matching it to a verse. Kept apart
  /// from [quran] because it is the only entry point whose accuracy is in
  /// question, so it has to be countable on its own.
  static const String quranListenAndFollow = 'quran_listen_and_follow';

  /// Tapped an item in the Favorites home screen widget (iOS WidgetKit /
  /// Android Glance). These reach [ZikrPage] through the same `?src=` marker
  /// [HomeScreenWidgetService] writes into the widget's URL as any other
  /// deep link, so without this they would be indistinguishable from
  /// [deepLink].
  static const String homeWidgetFavorites = 'home_widget_favorites';

  /// Tapped an item in the Today's Recitation home screen widget. See
  /// [homeWidgetFavorites].
  static const String homeWidgetRecitation = 'home_widget_recitation';

  /// Resumed at its bookmark from a Continue card on Home. (A Quran track
  /// resumed there counts as [quranResume], as from the Quran screen.)
  static const String homeContinue = 'home_continue';

  /// Resumed at its bookmark from the "Continue reading" action under the
  /// app icon (a long press on it; see AppShortcutsService).
  static const String appShortcut = 'app_shortcut';

  /// Tapped in the Today section on Home. Apart from [todaysRecitation] so
  /// the section can be weighed against the full page it leads to.
  static const String homeToday = 'home_today';

  /// Opened from a line of the Daily Aamaal checklist.
  static const String dailyAamaal = 'daily_aamaal';

  /// Opened from an act of a special night, day or month in Aamaal Tracker,
  /// or of its card on Home.
  static const String aamaalTracker = 'aamaal_tracker';
}
