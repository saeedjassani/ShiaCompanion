import 'dart:async';
import 'dart:ui' as ui;

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/data/live_streaming_data.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/navigation/home_menu.dart';
import 'package:shia_companion/pages/calendar_page.dart';
import 'package:shia_companion/pages/chapter_list_page.dart';
import 'package:shia_companion/pages/chapter_page.dart';
import 'package:shia_companion/pages/deep_link_not_found_page.dart';
import 'package:shia_companion/pages/quran/quran_page.dart';
import 'package:shia_companion/pages/quran/quran_circles_page.dart';
import 'package:shia_companion/pages/quran/shared_khatms_page.dart';
import 'package:shia_companion/pages/zikr/zikr_page.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/quran_portion.dart';
import 'package:shia_companion/services/activity_stats_store.dart';
import 'package:shia_companion/services/app_shortcuts_service.dart';
import 'package:shia_companion/services/azaan_opt_in_service.dart';
import 'package:shia_companion/services/daily_aamaal_store.dart';
import 'package:shia_companion/services/deep_link_resolver.dart';
import 'package:shia_companion/services/favorites_manager.dart';
import 'package:shia_companion/services/library_service.dart';
import 'package:shia_companion/pages/library_page.dart';
import 'package:shia_companion/pages/playlists_page.dart';
import 'package:shia_companion/pages/search_page.dart';
import 'package:shia_companion/services/playlist_audio_service.dart';
import 'package:shia_companion/services/zikr_playlist_store.dart';
import 'package:shia_companion/services/location_service.dart';
import 'package:shia_companion/services/rating_prompt_service.dart';
import 'package:shia_companion/services/recitation_tracker_manager.dart';
import 'package:shia_companion/services/schedule_refresh_service.dart';
import 'package:shia_companion/services/session_refresh_service.dart';
import 'package:shia_companion/services/shared_khatm_service.dart';
import 'package:shia_companion/services/smart_actions_service.dart';
import 'package:shia_companion/services/synced_data.dart';
import 'package:shia_companion/services/zikr_bookmarks_manager.dart';
import 'package:shia_companion/services/islamic_center_service.dart';
import 'package:shia_companion/utils/deep_links.dart';
import 'package:shia_companion/utils/font_preferences.dart';
import 'package:shia_companion/utils/hadith_loader.dart';
import 'package:shia_companion/utils/localized_hadith.dart';
import 'package:shia_companion/utils/islamic_day.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'package:shia_companion/pages/all_features_page.dart';
import 'package:shia_companion/pages/home/center_card.dart';
import 'package:shia_companion/pages/home/color_card.dart';
import 'package:shia_companion/pages/home/coming_up_section.dart';
import 'package:shia_companion/pages/home/continue_section.dart';
import 'package:shia_companion/pages/home/hadith_card.dart';
import 'package:shia_companion/pages/daily_aamaal_page.dart';
import 'package:shia_companion/pages/home/aamaal_tracker_card.dart';
import 'package:shia_companion/pages/home/daily_aamaal_card.dart';
import 'package:shia_companion/pages/home/get_app_card.dart';
import 'package:shia_companion/pages/home/home_header.dart';
import 'package:shia_companion/pages/home/home_section.dart';
import 'package:shia_companion/pages/home/shortcuts_section.dart';
import 'package:shia_companion/pages/home/today_section.dart';
import 'package:shia_companion/theme/shia_colors.dart';
import 'package:shia_companion/widgets/app_toast.dart';
import 'package:shia_companion/widgets/balanced_columns.dart';
import 'package:shia_companion/widgets/glass_surface.dart';
import 'package:shia_companion/widgets/responsive_content.dart';
import 'package:shia_companion/widgets/prayer_times_widget.dart';
import 'package:shia_companion/widgets/zikr_reading_preferences.dart';
import 'package:shia_companion/services/analytics_service.dart';
import 'package:shia_companion/services/analytics_user_properties.dart';

import '../l10n/l10n.dart';

/// The Home tab: everything that used to be the home screen, under a
/// greeting with the profile button (Settings) in place of the old app bar.
/// Search moved to the round button beside the tab bar (see AppShell).
///
/// Also where start-up work runs - deep links, notifications, the sync
/// managers - since Home is the tab every launch opens on.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with WidgetsBindingObserver, RouteAware {
  String hadith = '';

  /// Today's hadith outside English; null in English.
  LocalizedHadith? localizedHadith;

  /// The app language [getHadith] last loaded for, so a change of language
  /// loads the hadith again.
  String? _hadithLanguage;
  DateTime today = DateTime.now();

  List<LiveStreamingData>? holyShrine, liveChannel;
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  MethodChannel? _widgetLinkChannel;
  DeepLinkTarget? _pendingDeepLink;

  /// A shortcut under the app icon that was tapped before the zikr index
  /// was ready; opened once it is.
  AppShortcut? _pendingShortcut;
  bool _itemsLoaded = false;
  String? _lastDeepLinkKey;
  DateTime? _lastDeepLinkAt;

  /// Set once start-up has acted on the notification tap that launched the
  /// app, if any; resumes check for a later one only from then on.
  bool _launchNotificationHandled = false;

  void _openHomeMenuItem(HomeMenuItem item) {
    item.open(context);
  }

  /// The Calendar on [day] rather than today: the event row under the prayer
  /// card is about a day that may be weeks away.
  void _openCalendarOn(DateTime day) {
    calendarMenuItem.recordOpen();
    pushPageRoute(context, CalendarPage(initialDate: day));
  }

  /// Whether Home offers the Color setting under the prayer card; decided
  /// once, so the card stays while someone tries the colors on it.
  bool _offerColorCard = HomeColorCard.shouldShow();

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Home Page', deferOnWeb: true));
    WidgetsBinding.instance.addObserver(this);
    _setupDeepLinks();
    _setupAndroidWidgetLinks();
    setupPreferences();
    // For the juz a Continue card may offer: someone else may have ticked it.
    unawaited(SharedKhatmService.instance.refreshUnread());
    _scrollController.addListener(_onScroll);
  }

  Future<void> _setupDeepLinks() async {
    if (!webLaunchDeepLinkHandled) {
      _queueDeepLink(parseDeepLinkUri(Uri.base));
    }

    if (kIsWeb) return;

    final initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      _queueDeepLink(parseDeepLinkUri(initialLink));
    }

    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _queueDeepLink(parseDeepLinkUri(uri));
    });

    // An "Open Dua" shortcut, or a dua picked from Spotlight, on iOS; a
    // Google Assistant request or a pinned playlist shortcut on Android.
    SmartActionsService.instance.navigator = _openSmartActionTarget;

    // The actions under the app icon (a long press on it). Started here
    // rather than in main(): on Android the tap that launched the app can
    // only be read once the activity is attached.
    AppShortcutsService.instance.handler = _queueShortcut;
    unawaited(AppShortcutsService.instance.start());
  }

  void _queueShortcut(AppShortcut shortcut) {
    _pendingShortcut = shortcut;
    _resolvePendingShortcut();
  }

  Future<void> _resolvePendingShortcut() async {
    final shortcut = _pendingShortcut;
    if (!_itemsLoaded || shortcut == null || !mounted) return;
    _pendingShortcut = null;

    AnalyticsService.feature(
      'app_shortcut_${shortcut.id}',
      label: 'App icon shortcut: ${shortcut.id}',
    );

    if (shortcut == AppShortcut.continueReading) {
      await _openContinueShortcut();
      return;
    }

    final item = switch (shortcut) {
      AppShortcut.favorites => favoritesMenuItem,
      AppShortcut.playlists => playlistsMenuItem,
      AppShortcut.tasbeeh => getHomeMenuItem('Tasbeeh Counter'),
      AppShortcut.qibla => getHomeMenuItem('Qibla Finder'),
      AppShortcut.continueReading => null,
    };
    if (item == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final page = item.buildPage();
      pushRootPageRoute(page) ?? pushPageRoute(context, page);
    });
  }

  /// Opens what Home's first Continue card would. On a cold start the
  /// bookmarks and Quran tracks may still be loading, so it waits for them
  /// (for a while) before deciding; with nothing to continue, Home stays.
  Future<void> _openContinueShortcut() async {
    await _waitForReadingProgress();
    if (!mounted) return;
    final entry = AppShortcutsService.currentContinueEntry();
    if (entry == null) return;
    final navigatorContext = appNavigatorKey.currentContext ?? context;
    await openContinueEntry(
      navigatorContext,
      entry,
      bookmarkSource: ZikrOpenSource.appShortcut,
    );
  }

  Future<void> _waitForReadingProgress() async {
    final bookmarks = ZikrBookmarksManager.instance;
    final recitations = RecitationTrackerManager.instance;
    bool loaded() => bookmarks.hasLoaded && recitations.hasLoaded;
    if (loaded()) return;

    final done = Completer<void>();
    void listener() {
      if (loaded() && !done.isCompleted) done.complete();
    }

    bookmarks.addListener(listener);
    recitations.addListener(listener);
    try {
      await done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
    } finally {
      bookmarks.removeListener(listener);
      recitations.removeListener(listener);
    }
  }

  void _openSmartActionTarget(SmartActionTarget target) {
    switch (target) {
      case SmartActionLink(:final link):
        _queueDeepLink(parseDeepLinkUri(link));
      case SmartActionFeature(:final item):
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openHomeMenuItem(item);
        });
      case SmartActionSearch(:final query):
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(openAppSearch(context, query: query));
        });
    }
  }

  Future<void> _setupAndroidWidgetLinks() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final channel = MethodChannel('shia_companion/home_widgets');
    _widgetLinkChannel = channel;
    channel.setMethodCallHandler((call) async {
      if (call.method != 'openWidgetUrl') return;
      final url = call.arguments?.toString();
      if (url == null || url.isEmpty) return;
      _queueDeepLink(parseDeepLinkUri(Uri.parse(url)));
    });

    await _takePendingWidgetUrl();
  }

  /// Opens the link a home screen widget tap left with MainActivity, if any.
  ///
  /// Run at start-up and on every resume: after Back closes the screen the
  /// app can keep running without one (MainActivity reuses audio_service's
  /// engine), and a widget tap then opens a new screen whose link only
  /// waits here - Home's start-up, the only other reader, ran long ago.
  /// MainActivity hands each link out once, so asking again is harmless.
  Future<void> _takePendingWidgetUrl() async {
    final channel = _widgetLinkChannel;
    if (channel == null) return;
    try {
      final url = await channel.invokeMethod<String>('takeWidgetUrl');
      if (url != null && url.isNotEmpty) {
        _queueDeepLink(parseDeepLinkUri(Uri.parse(url)));
      }
    } on MissingPluginException {
      // Native widget bridge is only available on Android/iOS app builds.
    }
  }

  void _queueDeepLink(DeepLinkTarget? target) {
    if (target == null) return;
    if (_pendingDeepLink?.key == target.key) {
      return;
    }

    final now = DateTime.now();
    if (_lastDeepLinkKey == target.key &&
        _lastDeepLinkAt != null &&
        now.difference(_lastDeepLinkAt!) < const Duration(seconds: 5)) {
      return;
    }

    _lastDeepLinkKey = target.key;
    _lastDeepLinkAt = now;
    _pendingDeepLink = target;
    _resolvePendingDeepLink();
  }

  Future<void> _resolvePendingDeepLink() async {
    if (!_itemsLoaded || _pendingDeepLink == null || !mounted) return;

    final target = _pendingDeepLink!;
    _pendingDeepLink = null;

    // Checked before the empty-segment guard: a bare /quran or /library names
    // the screen itself, with nothing after its prefix.
    if (target.type == quranDeepLinkType) {
      await _resolveQuranDeepLink(target);
      return;
    }

    if (target.type == libraryDeepLinkType) {
      await _resolveLibraryDeepLink(target);
      return;
    }

    if (target.type == khatmDeepLinkType || target.type == circleDeepLinkType) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final route = target.type == khatmDeepLinkType
            ? sharedKhatmDestination(target)
            : quranCircleDestination(target);
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    if (target.type == calendarDeepLinkType) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openHomeMenuItem(calendarMenuItem);
      });
      return;
    }

    if (target.type == playlistDeepLinkType) {
      _resolvePlaylistDeepLink(target);
      return;
    }

    if (target.segments.isEmpty) {
      _openDeepLinkNotFound(target.key);
      return;
    }

    if (target.type != zikrDeepLinkType && target.type != playDeepLinkType) {
      _openDeepLinkNotFound(target.key);
      return;
    }

    final resolvedItem = await _resolveDeepLinkItem(target);
    if (!mounted) return;
    if (resolvedItem == null) {
      _openDeepLinkNotFound(target.segments.join('/'));
      return;
    }

    if (target.type == playDeepLinkType) {
      _startLinkedPlayback(
        () =>
            PlaylistAudioService.instance.playZikr(resolvedItem.getFirstUId()),
      );
    }

    final verse = zikrLinkVerse(target, resolvedItem);
    // A home-screen widget's own URL carries which widget it was tapped from;
    // an ordinary shared link carries none, and falls back to the generic
    // deepLink source it always has.
    final source = target.source ?? ZikrOpenSource.deepLink;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ZikrPage(
        resolvedItem,
        source: source,
        initialVerse: verse,
        initialTab: zikrDeepLinkTab(target),
      );
      pushRootPageRoute(route) ?? pushPageRoute(context, route);
    });
  }

  /// Opens a `/playlist/<id>` link's playlist and starts it.
  void _resolvePlaylistDeepLink(DeepLinkTarget target) {
    final id = target.segments.isEmpty ? null : target.segments.first;
    final playlist = id == null ? null : ZikrPlaylistStore.instance.byId(id);
    if (playlist == null) {
      _openDeepLinkNotFound(target.key);
      return;
    }
    _startLinkedPlayback(() => PlaylistAudioService.instance.play(playlist));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = PlaylistDetailPage(playlistId: playlist.id);
      pushRootPageRoute(route) ?? pushPageRoute(context, route);
    });
  }

  /// Starts the recitation a play link asked for. Not on the web, where a
  /// browser refuses to start audio nobody tapped for: there the link only
  /// opens the page, whose Play button is one tap away.
  void _startLinkedPlayback(Future<PlaylistStartResult> Function() start) {
    if (kIsWeb) return;
    unawaited(
      start().then((result) {
        final message = result.message;
        if (message != null) showToast(message);
      }),
    );
  }

  Future<void> _resolveQuranDeepLink(DeepLinkTarget target) async {
    final destination = DeepLinkResolver.resolveQuranDestination(target);
    if (destination == null) {
      _openDeepLinkNotFound(target.segments.join('/'));
      return;
    }

    if (destination.isHome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        const route = QuranPage();
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    final juz = destination.juz;
    if (juz != null) {
      // A juz is assembled rather than loaded - it spans surahs.
      final portion = await loadJuzPortion(juz, DefaultAssetBundle.of(context));
      if (!mounted) return;
      if (portion == null || portion.isEmpty) {
        _openDeepLinkNotFound(target.segments.join('/'));
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final route = ZikrPage(
          UidTitleData(quranJuzUid(juz), portion.title),
          source: ZikrOpenSource.deepLink,
          portion: portion,
        );
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    final verse = destination.verse!;
    final info = surahInfoFor(verse.surah);
    if (info == null) {
      _openDeepLinkNotFound(target.segments.join('/'));
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ZikrPage(
        UidTitleData(info.uid, items[info.uid]?.toString() ?? info.fullTitle),
        source: ZikrOpenSource.deepLink,
        initialVerse: verse,
      );
      pushRootPageRoute(route) ?? pushPageRoute(context, route);
    });
  }

  Future<void> _resolveLibraryDeepLink(DeepLinkTarget target) async {
    if (target.segments.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final route = LibraryPage();
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    final authorSlug = libraryAuthorSlugOf(target);
    if (authorSlug != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final route = LibraryPage(authorSlug: authorSlug);
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    // A retired duplicate's slug still resolves, to the copy that survived, so
    // old links and saved positions do not dead-end.
    final bookSlug = await LibraryService.resolveBookSlug(
      target.segments.first,
    );
    final chapterSlug = target.segments.length > 1 ? target.segments[1] : null;

    final books = await LibraryService.loadBooks();
    if (!mounted) return;

    UidTitleData? book;
    for (final candidate in books) {
      if (candidate.uid == bookSlug) {
        book = candidate;
        break;
      }
    }
    if (book == null) {
      _openDeepLinkNotFound(target.segments.join('/'));
      return;
    }
    final resolvedBook = book;

    if (chapterSlug == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final route = ChapterListPage(resolvedBook.uid, resolvedBook.title);
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    List<UidTitleData> chapters;
    try {
      chapters = await LibraryService.loadChapters(bookSlug);
    } on LibraryLoadException {
      chapters = const [];
    }
    if (!mounted) return;

    final chapterIndex = chapters.indexWhere(
      (chapter) => chapter.uid == chapterSlug,
    );
    if (chapterIndex == -1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final route = ChapterListPage(resolvedBook.uid, resolvedBook.title);
        pushRootPageRoute(route) ?? pushPageRoute(context, route);
      });
      return;
    }

    final chapter = chapters[chapterIndex];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Put the book's chapter list under the chapter, so backing out of a
      // shared chapter link lands in the book rather than dropping to home.
      final listRoute = ChapterListPage(resolvedBook.uid, resolvedBook.title);
      pushRootPageRoute(listRoute) ?? pushPageRoute(context, listRoute);
      final route = ChapterPage(
        '$bookSlug/${chapter.uid}',
        chapter.title,
        bookTitle: resolvedBook.title,
        chapters: chapters,
        chapterIndex: chapterIndex,
        bookSlug: bookSlug,
      );
      pushRootPageRoute(route) ?? pushPageRoute(context, route);
    });
  }

  Future<UidTitleData?> _resolveDeepLinkItem(DeepLinkTarget target) {
    return DeepLinkResolver.resolveZikrItem(target);
  }

  void _openDeepLinkNotFound(String target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DeepLinkNotFoundPage(target: target)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;
    final insets = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= homeWideBreakpoint;
    final desktop = width >= 1024;
    final gutter = wide ? 32.0 : 16.0;
    final gap = wide ? 24.0 : 18.0;

    final header = HomeHeader(
      onOpenSettings: () => _openHomeMenuItem(settingsMenuItem),
    );
    final prayerCard = HomePrayerTimesCard(
      onTap: () => _openHomeMenuItem(calendarMenuItem),
      footer: ComingUpRow(onOpenCalendar: _openCalendarOn),
    );
    final shortcuts = ShortcutsSection(
      onOpen: _openHomeMenuItem,
      onOpenAllFeatures: _openAllFeatures,
    );
    TodaySection today({
      required double horizontalPadding,
      bool grid = false,
    }) => TodaySection(
      topSpacing: gap,
      horizontalPadding: horizontalPadding,
      grid: grid,
      onSeeAll: () => _openHomeMenuItem(todaysRecitationsMenuItem),
    );
    // Under Today: what to recite, then what has been done.
    final aamaal = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AamaalTrackerCard(
          topSpacing: wide ? 16 : 12,
          onOpen: () => _openHomeMenuItem(aamaalTrackerMenuItem),
        ),
        DailyAamaalCard(
          topSpacing: wide ? 16 : 12,
          onOpen: () =>
              unawaited(pushPageRoute(context, const DailyAamaalPage())),
        ),
      ],
    );
    final hadithCard = hadith.isEmpty && localizedHadith == null
        ? const SizedBox.shrink()
        : Padding(
            padding: EdgeInsets.only(top: gap),
            child: HadithOfTheDayCard(
              hadith: hadith,
              localized: localizedHadith,
            ),
          );
    final colorCard = _offerColorCard
        ? Padding(
            padding: EdgeInsets.only(top: gap),
            child: HomeColorCard(
              onDismiss: () => setState(() => _offerColorCard = false),
            ),
          )
        : const SizedBox.shrink();
    // The reader's Islamic centre: a nearby one to follow, or the next
    // programmes at theirs. Nothing for anyone without one.
    final centerCard = ValueListenableBuilder<bool>(
      valueListenable: adminState,
      builder: (context, _, __) => centerProgramsEnabled
          ? HomeCenterCard(
              topSpacing: gap,
              onOpenPrograms: () => _openHomeMenuItem(centerProgramsMenuItem),
            )
          : const SizedBox.shrink(),
    );
    final getApp = kIsWeb
        ? Padding(
            padding: EdgeInsets.only(top: gap),
            child: const GetAppCard(),
          )
        : const SizedBox.shrink();

    final Widget content;
    if (wide) {
      // Tablet and up, two columns: the prayer card (and the color card
      // under it), Today and Continue on the left, Shortcuts on the right;
      // the tracker's card, the hadith and (on the web) Get the app each go
      // under whichever column is shorter, so the two end level rather than
      // one leaving a gap.
      content = Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SizedBox(height: gap),
            BalancedColumns(
              startFlex: desktop ? 115 : 100,
              endFlex: 100,
              gap: desktop ? 32 : 24,
              start: [
                prayerCard,
                colorCard,
                centerCard,
                today(horizontalPadding: 0, grid: true),
                ContinueSection(topSpacing: gap, horizontalPadding: 0),
              ],
              end: [shortcuts],
              floating: [aamaal, hadithCard, getApp],
            ),
          ],
        ),
      );
    } else {
      final pad = EdgeInsets.symmetric(horizontal: gutter);
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: pad, child: header),
          SizedBox(height: gap),
          Padding(padding: pad, child: prayerCard),
          Padding(padding: pad, child: colorCard),
          Padding(padding: pad, child: centerCard),
          // These two draw their own gutter: their cards scroll to the
          // screen's edge. Today leads: it is opened about fifteen times as
          // often as Continue (usage counters, Nov-Dec 2026).
          today(horizontalPadding: gutter),
          Padding(padding: pad, child: aamaal),
          ContinueSection(topSpacing: gap, horizontalPadding: gutter),
          SizedBox(height: gap),
          Padding(padding: pad, child: shortcuts),
          Padding(padding: pad, child: hadithCard),
          Padding(padding: pad, child: getApp),
        ],
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            // The bottom inset includes the floating tab bar, so the last
            // section can scroll clear of it.
            padding: EdgeInsets.only(
              top: insets.top + (wide ? 24 : 12),
              bottom: insets.bottom + 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: wideContentWidth),
                child: content,
              ),
            ),
          ),
          _CompactTitleBar(visible: _showCompactTitle, topInset: insets.top),
        ],
      ),
    );
  }

  final ScrollController _scrollController = ScrollController();

  /// Whether the header has scrolled away, so the small title bar shows.
  final ValueNotifier<bool> _showCompactTitle = ValueNotifier(false);

  void _onScroll() {
    _showCompactTitle.value = _scrollController.offset > 56;
  }

  void _openAllFeatures() {
    unawaited(
      AnalyticsService.feature('home_menu_all_features', label: 'All features'),
    );
    pushPageRoute(context, const AllFeaturesPage());
  }

  void initializeData() async {
    unawaited(AnalyticsUserProperties.refreshPermissions());
    // A tap on a notification that launched the app is someone asking for
    // the Azan (or their reminder's zikr) *now*, so it's acted on before
    // anything below that can wait on the network or GPS. It used to be
    // handled only after the Firestore pulls and the location refresh (a GPS
    // fix plus an untimed reverse-geocode request - and the stored fix is
    // always stale by Fajr), so tapping did nothing for up to a minute or
    // more. Worse, those awaits freeze while iOS has the app suspended: a
    // reader who gave up and locked the phone had the Azan start by itself
    // whenever the app next came to the foreground, however much later that
    // was.
    //
    // The plugin is started here too, not after the network work: on iOS a
    // launching tap can reach the plugin after the first read below, and
    // until initialize() it is passed to neither callback - it waits only in
    // the launch details, so it too used to wait for the network. Once the
    // plugin is up a later tap reaches its callback at once, and the second
    // read catches one that slipped in between. A tap is acted on once.
    // Zikr reminders need only the zikr index, which main() loaded before
    // the first frame. Unawaited: playback's future only completes when the
    // Azan ends.
    if (!kIsWeb) {
      unawaited(handleNotificationThatOpenedApp());
      try {
        await ensureNotificationsPlugin();
      } catch (e) {
        // Tried again below, before anything is scheduled.
        debugPrint('Could not start notifications: $e');
      }
      _launchNotificationHandled = true;
      unawaited(handleNotificationThatOpenedApp());
    }

    // Then what needs only this device. A deep link needs only the zikr
    // index (main() loaded it before the first frame); it used to wait for
    // the admin claim too, a network round-trip it never reads.
    getHadith();
    await SessionRefreshService.loadItemsFromAssets();
    _itemsLoaded = true;
    _resolvePendingDeepLink();
    unawaited(_resolvePendingShortcut());

    // Who is signed in, before anything reads their data: at once on a
    // phone, a moment later on the web.
    await SessionRefreshService.restoreSignedInUser();
    // Not waited for: the admin claim can take seconds (an expired token is
    // minted again over the network), nothing below needs it, and what it
    // changes listens to adminState and updates whenever it lands.
    unawaited(SessionRefreshService.refreshSessionState());

    // The account's data and the location don't depend on each other, so
    // they load side by side; the notifications and widgets below need both
    // (the synced prayer toggles, and where the reader is).
    await Future.wait([
      SyncedData.pullAll(),
      // On web, keep first load quiet and let the prayer card request
      // location only after the user taps it.
      if (!kIsWeb) _refreshLocationAtLaunch(),
    ]);

    if (!kIsWeb) {
      // Only tracks install age here - the rating prompt itself is asked
      // from a real moment of engagement (see zikr_page.dart's
      // _maybeRecordCompletion), not on cold start.
      await RatingPromptService.recordLaunch();
    }
    await ScheduleRefreshService.refresh();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _refreshLocationAtLaunch() async {
    try {
      // Never with context: an automatic refresh must not interrupt with a
      // dialog or a permission prompt - those follow "Use my location" in
      // setup or on the prayer card. Without a location yet this fetches
      // only if the phone already allows it; the card offers the rest.
      await LocationService.instance.refreshIfAllowed();
    } catch (error) {
      // The stored location still gives prayer times; scheduling below
      // must not be lost to a failed fix.
      debugPrint('Unable to refresh location at launch: $error');
    }
  }

  Future<void> _refreshOnResume() async {
    if (kIsWeb || !SP.isInitialized) return;

    try {
      // Cheap by design: this returns immediately unless the stored fix has
      // aged past the freshness window, so flicking away and back costs
      // nothing.
      await LocationService.instance.refreshIfStale();
    } catch (error) {
      debugPrint('Unable to refresh location on resume: $error');
    }
    // After the location, so a new day's schedule is built from it.
    await ScheduleRefreshService.refreshIfNewDay();
  }

  Future<void> getHadith() async {
    // The Islamic day: from Maghrib on 8 Rabi' al-Awwal it is already the
    // 9th's eve, so the Muharram quotes end with the day the header shows.
    final today = islamicDayAt(DateTime.now()).day.hijri;
    final useMuharramQuotes =
        today.hMonth < 2 || (today.hMonth == 2 && today.hDay < 9);
    final bundle = DefaultAssetBundle.of(context);
    // The language the page is actually showing, not L10n.current: at
    // start-up the saved app language can still be loading, and a hadith
    // picked for that moment's English would stay up.
    final language = context.l10n.localeName;
    _hadithLanguage = language;
    final localized = await loadLocalizedHadith(
      bundle,
      languageCode: language,
      useMuharramQuotes: useMuharramQuotes,
      day: hadithDayNumber(),
    );
    // Only English gets the English collection: anyone else sees their own
    // language or, if it cannot be read, no hadith at all.
    final english = localizedHadithLanguages.contains(language)
        ? ''
        : await loadDailyHadith(
            bundle,
            useMuharramQuotes: useMuharramQuotes,
            day: hadithDayNumber(),
          );
    if (!mounted || language != _hadithLanguage) return;
    setState(() {
      localizedHadith = localized;
      hadith = english;
    });
  }

  setupPreferences() async {
    await SP.init();
    await migrateZikrFocusModePreference();
    arabicFontSize = SP.prefs.getDouble('ara_font_size') ?? arabicFontSize;
    englishFontSize = SP.prefs.getDouble('eng_font_size') ?? englishFontSize;

    showTranslation = SP.prefs.getBool('showTranslation') ?? showTranslation;
    showTransliteration =
        SP.prefs.getBool('showTransliteration') ?? showTransliteration;
    showArabicAsParagraph =
        SP.prefs.getBool('showArabicAsParagraph') ?? showArabicAsParagraph;

    restoreDayPreferences();
    LocationService.instance.restore();
    arabicFont = await FontPreferences.getSelectedFont() ?? "Qalam";

    // Azan stays off until the user says otherwise. A fresh install writes no
    // per-prayer preference at all, which is also how a later launch still
    // recognises it as never having been asked; an install that predates the
    // opt-in keeps whatever it already had.
    await AzaanOptInService.adoptChoiceFromExistingInstall();
    // Same idea for the rating prompt: an install that predates it is
    // backfilled as already past its age/launch thresholds rather than
    // started fresh (see RatingPromptService.adoptExistingInstall).
    await RatingPromptService.adoptExistingInstall();

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    appVersion = packageInfo.version;

    initializeData();
  }

  @override
  void dispose() async {
    _scrollController.dispose();
    _showCompactTitle.dispose();
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    _linkSubscription?.cancel();
    SmartActionsService.instance.navigator = null;
    AppShortcutsService.instance.handler = null;
    _widgetLinkChannel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
    // Read unconditionally: it is what makes this page depend on the
    // locale at all (its own build never reads context.l10n), so the saved
    // language finishing loading after start-up lands here and the hadith
    // follows it.
    final language = context.l10n.localeName;
    if (_hadithLanguage != null && _hadithLanguage != language) {
      getHadith();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // A tap that reached Dart by neither of the plugin's callbacks (see
      // handleNotificationThatOpenedApp). Not before start-up has handled
      // the tap that launched it. Unawaited: playback's future only
      // completes when the Azan ends.
      if (_launchNotificationHandled) {
        unawaited(handleNotificationThatOpenedApp());
      }
      unawaited(AnalyticsUserProperties.refreshPermissions());
      unawaited(_takePendingWidgetUrl());
      unawaited(SmartActionsService.instance.takePendingActions());
      unawaited(_refreshOnResume());
      // The connection can have come back while the app was suspended.
      unawaited(FavoritesManager.instance.sendPendingOrder());
      unawaited(DailyAamaalStore.instance.sync());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(ActivityStatsStore.instance.pushIfDue());
      unawaited(DailyAamaalStore.instance.flush());
    }
  }

  @override
  void didPopNext() {
    // The address bar is put back by AppShell, which knows which tab is
    // showing.
    setState(() {});
  }
}

/// The app's name over a frosted strip, once the header has scrolled out of
/// view. Decorative: the date already headed the page.
class _CompactTitleBar extends StatelessWidget {
  const _CompactTitleBar({required this.visible, required this.topInset});

  final ValueListenable<bool> visible;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final solid =
        !GlassSurface.blurEnabled || MediaQuery.highContrastOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget bar = Container(
      height: topInset + 44,
      padding: EdgeInsets.only(top: topInset),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: solid ? colors.ground : colors.ground.withValues(alpha: 0.88),
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Text(
        context.l10n.appTitle,
        style: ShiaText.cardTitle.copyWith(color: colors.text),
      ),
    );
    if (!solid) {
      bar = ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: bar,
        ),
      );
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ValueListenableBuilder<bool>(
        valueListenable: visible,
        builder: (context, show, child) => IgnorePointer(
          ignoring: !show,
          child: AnimatedOpacity(
            opacity: show ? 1 : 0,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 150),
            child: child,
          ),
        ),
        child: ExcludeSemantics(child: bar),
      ),
    );
  }
}
