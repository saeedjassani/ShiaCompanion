import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb, setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kTouchSlop;
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:share_plus/share_plus.dart';
import 'package:shia_companion/data/retired_zikr_redirects.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/data/universal_data.dart';
import 'package:shia_companion/services/activity_stats_store.dart';
import 'package:shia_companion/services/daily_aamaal_store.dart';
import 'package:shia_companion/services/analytics_service.dart';
import 'package:shia_companion/services/mistake_report_service.dart';
import 'package:shia_companion/services/rating_prompt_service.dart';
import 'package:shia_companion/services/verse_notes_manager.dart';
import 'package:shia_companion/services/zikr_audio_index.dart';
import 'package:shia_companion/services/zikr_bookmark_store.dart';
import 'package:shia_companion/services/zikr_bookmarks_manager.dart';
import 'package:shia_companion/services/zikr_counter_session.dart';
import 'package:shia_companion/models/quran_circle.dart';
import 'package:shia_companion/models/recitation_tracker_state.dart';
import 'package:shia_companion/models/saved_verse.dart';
import 'package:shia_companion/services/recitation_tracker_manager.dart';
import 'package:shia_companion/services/saved_verses_manager.dart';
import 'package:shia_companion/utils/deep_links.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/recitation_pacer.dart';
import 'package:shia_companion/utils/quran_indopak.dart';
import 'package:shia_companion/utils/quran_script.dart';
import 'package:shia_companion/utils/quran_portion.dart';
import 'package:shia_companion/utils/external_launch.dart';
import 'package:shia_companion/utils/web_route_sync.dart';
import 'package:shia_companion/utils/zikr_wakelock.dart';
import 'package:shia_companion/models/quran_listening.dart';
import 'package:shia_companion/models/zikr_audio_track.dart';

import '../../constants.dart';
import '../../theme/shia_colors.dart';
import '../../widgets/choice_sheet.dart';
import '../../widgets/quran_reciter_sheet.dart';
import '../../widgets/responsive_content.dart';
import '../../widgets/zikr_action_bar.dart';
import '../../widgets/zikr_audio_player.dart';
import '../../widgets/zikr_auto_scroll.dart';
import '../../widgets/zikr_reading_preferences.dart';
import '../../widgets/favorite_icon.dart';
import '../../services/playlist_audio_service.dart';
import '../../services/quran_circle_service.dart';
import '../../services/preferences_sync_service.dart';
import '../../utils/shared_preferences.dart';
import '../../widgets/now_playing_capsule.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/reader_text_sheet.dart';
import '../../widgets/reader_top_bar.dart';
import '../../widgets/zikr_counter.dart';
import '../quran/quran_circle_reading.dart';
import '../quran/quran_navigation.dart';
import '../quran/verse_note_sheet.dart';
import '../zikr_reminder_form_page.dart';
import 'zikr_form_helpers.dart';
import 'zikr_content_parser.dart';
import 'zikr_content_viewer.dart';
import 'zikr_reading_stats.dart';
import 'zikr_sections.dart';
import 'zikr_share_image.dart';
import 'zikr_slides.dart';
import 'zikr_slideshow_page.dart';
import 'zikr_tab_selection.dart';
import '../../services/zikr_translations.dart';
import '../../l10n/app_language.dart';
import '../../l10n/l10n.dart';
import '../../utils/full_screen.dart';
import '../../widgets/app_toast.dart';

/// How far the text has to actually travel in one direction before the
/// reading chrome reacts.
///
/// This replaces reacting to [UserScrollNotification]'s direction, which
/// flips the instant a finger wobbles back by a pixel: on a normal read that
/// meant the progress strip and action bar popping in and back out several
/// times a gesture. A deliberate scroll crosses this in a frame or two; the
/// wobble inside one never does.
const double kZikrChromeScrollThreshold = 36.0;

/// How far above the bottom action bar its [BottomFade] reaches.
const double _actionBarFadeExtent = 62.0;

/// The gap the text keeps between its last line and the action bar.
const double _actionBarContentGap = 16.0;

/// How strongly the fade above the action bar is drawn, from how much text
/// is still below the view: in full while a fade's height or more is left,
/// easing out over the last of it, and gone at the end. The last line then
/// reads at full strength just above the bar, without the text having to
/// stop a whole fade's height short of it.
double zikrBottomFadeOpacity({
  required double scrollOffset,
  required double maxScrollExtent,
}) => ((maxScrollExtent - scrollOffset) / _actionBarFadeExtent).clamp(0.0, 1.0);

/// The share of a surah or juz scrolled through that counts as having reached
/// its end: the last verses are on screen below the top one, so the top
/// verse alone never gets there.
const double _quranEndProgress = 0.98;

/// Turns the reading area's stream of scroll deltas into hide/show decisions
/// for the reading chrome - the progress strip and the bottom action bar,
/// which move together. [update] returns true to show, false to hide, and
/// null - by far the common case - for "leave it exactly as it is".
///
/// Kept free of Flutter's scroll notification types (which need a live
/// [BuildContext] to build) so the whole hysteresis rule is unit testable.
class ZikrChromeScrollTracker {
  /// Signed pixels travelled since the last decision, positive downwards.
  /// Reset rather than carried whenever the reader reverses, so a scroll up
  /// starts earning its reveal from zero instead of from a debt built up
  /// scrolling down.
  double _accumulated = 0.0;

  /// Called at the start and end of every gesture: a new gesture always
  /// starts from zero, and momentum left over from the last one must not
  /// count towards the next one's threshold.
  void reset() {
    _accumulated = 0.0;
  }

  bool? update({
    required Axis axis,
    required double delta,
    required bool outOfRange,
    required bool chromeVisible,
    double threshold = kZikrChromeScrollThreshold,
  }) {
    // Horizontal scrolling is a swipe between tabs, not reading movement.
    // The reading list is nested inside the tabs' PageView, so its
    // notifications and the PageView's own arrive at the same listener.
    if (axis != Axis.vertical) return null;
    // An overscroll bounce reverses under its own momentum with no reader
    // input at all; letting that count would reveal the chrome every time a
    // read hit the end of a zikr.
    if (outOfRange) {
      _accumulated = 0.0;
      return null;
    }
    if (delta == 0) return null;
    if (_accumulated != 0 && _accumulated.isNegative != delta.isNegative) {
      _accumulated = 0.0;
    }
    _accumulated += delta;

    if (_accumulated >= threshold) {
      _accumulated = 0.0;
      return chromeVisible ? false : null;
    }
    if (_accumulated <= -threshold) {
      _accumulated = 0.0;
      return chromeVisible ? null : true;
    }
    return null;
  }
}

/// Which verse a Quran reading should open at.
///
/// A destination only counts when it actually names an ayah: opening a surah
/// from the list passes its `VerseKey` with a null ayah, meaning "this surah"
/// rather than "the top of it".
///
/// Resuming is deliberately not part of this. Where someone left off is a
/// recitation track's own job — each label's resume card opens at
/// [RecitationTrackerState.resumePositionFor] — and saved verses are a
/// collection to keep rather than a place to return to.
///
/// Pure and top-level, like [resolveChromeVisibilityForScroll], so the rule can
/// be tested without standing up a page.
VerseKey? resolveInitialVerse(VerseKey? requested) =>
    requested?.ayah != null ? requested : null;

/// Whether a scroll notification from the reading content should drop a live
/// text selection.
///
/// Any scroll the reader drives should: the reading column is a lazily built
/// list, so scrolling disposes the very [Selectable] a selection edge sits in
/// and leaves the selection overlay reading geometry that is no longer in the
/// tree - the crash in `SelectableRegion` this guards against.
///
/// Idle is the carve-out, and it is not a nicety. `SelectableRegion`
/// auto-scrolls the list by `jumpTo` while a selection handle is dragged past
/// its edge, and `jumpTo` reports its scroll as idle. Acting on that would
/// cancel the selection the reader is in the middle of making.
///
/// Kept out of [_ZikrPageState] for the same reason as
/// [resolveChromeVisibilityForScroll]: a real [UserScrollNotification] needs a
/// live [BuildContext] to build.
bool shouldClearSelectionForScroll(ScrollDirection direction) =>
    direction != ScrollDirection.idle;

class ZikrPage extends StatefulWidget {
  final UidTitleData item;

  /// Where the open came from, so the dashboard can say whether search, the
  /// home grid or a shared link is what actually brings people to a zikr.
  final String source;

  /// The verse to open at, when the reader arrived from a `/quran/23/56` link,
  /// the go-to-verse box, or a resumed recitation.
  ///
  /// A whole verse rather than an ayah number: a juz spans surahs, so "ayah 12"
  /// on its own would be ambiguous within one.
  final VerseKey? initialVerse;

  /// The tab to open at, as a position among the tabs this page shows (0 =
  /// the first), when the reader arrived from a link naming one (`?tab=`).
  /// Past the last tab it opens at the last.
  final int? initialTab;

  /// A juz to read instead of a single document.
  ///
  /// A juz is not a document in the corpus - it is several surahs stitched
  /// together by [loadJuzPortion]. Handing that here rather than building a
  /// second reader keeps audio, focus mode, fonts, progress and sharing.
  final QuranPortion? portion;

  /// The recitation track this read belongs to ("Family", "Personal", ...),
  /// set only when opened by tapping that track's resume card. Null for
  /// every other entry point — browsing, search, a deep link — which is what
  /// routes genuine reading there into [unlabeledRecitationLabel] instead of
  /// silently attributing it to whichever track was last used.
  final String? recitationLabel;

  /// The browser URL to put back when this page is popped, when it replaced
  /// another reader rather than being pushed over the page it returns to - a
  /// "Next surah" step swaps the route, so the URL worth restoring on back is
  /// the one the first reader in the chain was opened from.
  final Uri? returnBrowserUri;

  /// The Quran circle this surah or juz is open in, if any. Its page keeps
  /// the browser's address and swaps this one as the circle moves on.
  final QuranCircleReading? circle;

  ZikrPage(
    this.item, {
    this.source = ZikrOpenSource.unknown,
    this.initialVerse,
    this.initialTab,
    this.portion,
    this.recitationLabel,
    this.returnBrowserUri,
    this.circle,
  });

  @override
  _ZikrPageState createState() => _ZikrPageState();
}

class _ZikrPageState extends State<ZikrPage> with RouteAware {
  bool _isSharingZikr = false;
  bool _isCurrentRoute = false;
  bool _didFailToLoadZikrData = false;
  int _selectedZikrTabIndex = 0;
  Map<String, dynamic>? zikrData;

  /// The content file's translation in the reader's translation language, or
  /// null in English or when none of it has been translated - see
  /// [ZikrTranslations]. Numbered over all of the file's tabs; what this page
  /// reads is [_translation].
  ZikrDocumentTranslation? _documentTranslation;

  /// The translation language [_documentTranslation] was last looked up in,
  /// so a null one can be told apart from one still loading.
  String? _translationCheckedIn;

  /// The only tabs of its content this page shows, when it stands for part of
  /// it - see [shownZikrTabs]. Null to show them all.
  late final List<int>? _requestedTabs = widget.portion == null
      ? shownZikrTabs(widget.item.uid)
      : null;

  ZikrDocumentTranslation? _shownTabsTranslationSource;
  Map<String, dynamic>? _shownTabsTranslationData;
  ZikrDocumentTranslation? _shownTabsTranslation;
  PageRoute? _pageRoute;
  Uri? _previousBrowserUri;
  ZikrBookmark? _savedBookmark;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Focus for the reading area's [SelectionArea]. Held here, rather than left
  /// to the node the widget would make for itself, so the page can drop a live
  /// selection through [_clearTextSelection] before the text it was made in
  /// goes away.
  final FocusNode _selectionFocusNode = FocusNode(
    debugLabel: 'ZikrPage selection',
  );

  /// The most recent text the reader had highlighted, so "Suggest a
  /// Correction" - added to the selection toolbar alongside Copy and Select
  /// All - can quote it without needing the [SelectableRegionState] the
  /// button was built from, which is gone by the time the reader actually
  /// taps it.
  String? _lastSelectedText;

  final Map<int, double> _currentTabScrollOffsets = {};
  final Map<int, double> _currentTabMaxScrollExtents = {};

  /// Each tab's scroll fraction, smoothed against the transient dips
  /// [zikrSmoothedTabFraction] guards against. Keyed separately from
  /// [_currentTabMaxScrollExtents] since the raw and smoothed values diverge
  /// mid-scroll.
  final Map<int, double> _currentTabScrollFractions = {};

  /// Per tab, the furthest share of its text that has been on screen - see
  /// [ZikrContentScrollPosition.seenFraction]. Only ever grows: scrolling
  /// back up to re-read a line does not un-read the rest. This, not
  /// [_readingProgress], is what [_maybeRecordCompletion] judges by.
  final Map<int, double> _tabSeenFractions = {};

  /// Tabs read to their last line this visit - see [zikrFullyReadThreshold].
  /// The progress strip says "Completed" for exactly these.
  final Set<int> _completedTabs = {};

  /// Tabs that count as recited in the usage metrics - see
  /// [zikrCompletionSeenThreshold]. A superset of [_completedTabs].
  final Set<int> _recitedTabs = {};

  /// Time spent on each tab before the one open now, so a tab's recitation
  /// time is judged by the time spent on it rather than on the page.
  final Map<int, Duration> _tabDwell = {};

  /// The tab being timed now and since when; null until the first tab change,
  /// which leaves the tab the page opened on timed from [_openedAt].
  int? _dwellTabIndex;
  DateTime? _dwellSince;

  /// Pending re-check for a reader who has reached the end of a tab before
  /// enough time has passed, and then stops scrolling - in sajdah, say - so
  /// no scroll event would ever check again.
  Timer? _completionTimer;

  /// The line a bookmark taken now would record in each tab - the first
  /// verse whose top is on screen, measured from the laid out list - so the
  /// marker lands on the first whole verse, not one cut off at the top.
  final Map<int, int> _currentTabTopLineIndexes = {};
  final ValueNotifier<double> _readingProgress = ValueNotifier<double>(0);

  bool _hasRecordedCompletion = false;
  bool _isDisposing = false;
  DateTime? _openedAt;
  ZikrReadingStats _readingStats = ZikrReadingStats.empty;
  String? _readingStatsSignature;
  late final String _counterSessionId;
  late final ValueNotifier<Offset> _counterOffset;
  late final ValueNotifier<bool> _showCounter;
  late final ValueNotifier<int> _counterCount;

  /// Taps on the counter not yet sent to analytics; see [_sendCounted].
  int _countedThisVisit = 0;
  late final AppLifecycleListener _lifecycle;

  /// Whether the reading chrome - the progress strip and the bottom action
  /// bar, which move as one - is on screen. Scroll direction is the primary
  /// signal - down hides it, up brings it back, and that alone is enough for
  /// anything long enough to actually scroll. An idle timer is only the
  /// fallback, for a zikr short enough that it never generates a scroll event
  /// to react to; see [_scheduleChromeIdleHide]. Both bars are overlays
  /// rather than something the text is padded around, so either way this
  /// only ever changes what is painted, never the text's layout.
  ///
  /// Only meaningful with Focus mode on. With it off, [_setChromeVisible] is
  /// the one place that enforces the chrome staying pinned - every writer
  /// below goes through it rather than each having to check the setting.
  final ValueNotifier<bool> _chromeVisible = ValueNotifier(true);

  /// The open tab's [zikrBottomFadeOpacity], for the fade above the action
  /// bar. In full until the tab has reported where it is.
  final ValueNotifier<double> _bottomFadeOpacity = ValueNotifier(1.0);

  /// False once the open text turns out to fit the screen whole, which
  /// leaves Auto-scroll nothing to do.
  final ValueNotifier<bool> _canScroll = ValueNotifier(true);

  /// Whether the bar is showing the player instead of the action row. Set by
  /// Listen, cleared by the player's close button. The player is only built
  /// while this is true, so audio costs nothing on a reading that never uses
  /// it — and closing it stops playback.
  bool _showAudioPlayer = false;

  /// Auto-scroll, started from the Text & reading sheet. While it is on its
  /// controls take the action capsule's place, as the player does, and the
  /// chrome holds still - see [_handleAutoScrollChanged].
  final ZikrAutoScrollController _autoScroll = ZikrAutoScrollController();

  /// The open part's section headings, for the Sections menu.
  final ZikrSectionsController _sections = ZikrSectionsController();
  bool _autoScrollWasActive = false;

  /// Which surah this is, or null when the zikr is not one of the 114. Null is
  /// the ordinary case and keeps this page on its existing behaviour
  /// throughout — nothing below it does anything at all for a non-surah.
  int? _surahNumber;

  /// Verses the reader has kept, so the reader can mark them as they pass.
  Set<VerseKey> _savedVerses = const {};

  /// Verses the reader has written a note on, marked the same way.
  Set<VerseKey> _notedVerses = const {};

  /// The last verses reported as being read - the top of the view and the
  /// last one wholly on screen - so repeat reports of the same place cost
  /// nothing.
  VerseKey? _pendingProgressVerse;
  VerseKey? _pendingLastVisibleVerse;
  Timer? _progressSaveTimer;

  /// The lowest and highest ayah reached by genuine reading this visit, per
  /// surah touched — a juz session can cross into several. Committed to the
  /// recitation tracker on the same debounce as [_pendingProgressVerse], and
  /// flushed once more on [dispose] so the last move before leaving is never
  /// lost.
  final Map<int, (int, int)> _recitedRangesThisSession = {};

  /// One stable entry id per surah touched this visit, so repeated flushes
  /// as the reader keeps scrolling extend the same recitation-tracker entry
  /// instead of logging a fresh one every time the debounce fires.
  final Map<int, String> _recitationEntryIdsThisSession = {};

  /// Whether reaching the end has already been recorded this visit - see
  /// [_maybeMarkQuranEndReached] - and the wait before it counts, when the
  /// end was reached without scrolling.
  bool _hasMarkedQuranEnd = false;
  Timer? _quranEndTimer;

  /// What has been on screen waits here before it counts as recited, so
  /// verses count no faster than they could have been read - see
  /// [RecitationPacer]. Made on first use, timed from [_openedAt].
  RecitationPacer? _pacer;

  /// Wakes the pacer when the next queued verse can count.
  Timer? _pacerTimer;

  /// Arabic words per verse of the Quran open, for [_pacer]; rebuilt with
  /// the reading estimate.
  Map<VerseKey, int> _verseWords = const {};

  RecitationPacer get _recitationPacer => _pacer ??= RecitationPacer(
    start: _openedAt ?? DateTime.now(),
    wordsPerSecond: quranFastestWordsPerSecond,
    wordsOf: (verse) => _verseWords[verse] ?? _averageVerseWords,
  );

  int get _averageVerseWords {
    if (_verseWords.isEmpty) return 10;
    final total = _verseWords.values.fold(0, (sum, words) => sum + words);
    return math.max(1, total ~/ _verseWords.length);
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: _sendCounted);
    _autoScroll.addListener(_handleAutoScrollChanged);
    PlaylistAudioService.instance.visible.addListener(_handlePlaylistShown);
    PlaylistAudioService.instance.playingVerse.addListener(_handlePlayingVerse);
    quranRecordingRequest.addListener(_handleRecordingRequest);
    widget.circle?.session.addListener(_handleCircle);
    // A portion spans surahs, so it has no single surah of its own; its index
    // carries one per verse instead.
    _surahNumber = widget.portion != null
        ? null
        : surahForUid(widget.item.getFirstUId());
    if (_circle?.place?.verse case final verse? when _showsVerse(verse)) {
      _playingVerse = verse;
    }
    // A surah opened while its verses are being recited marks the one
    // playing from the start.
    WidgetsBinding.instance.addPostFrameCallback((_) => _handlePlayingVerse());
    _counterSessionId = widget.item.getFirstUId();
    final counterState = ZikrCounterSessionStore.instance.read(
      _counterSessionId,
    );
    _counterOffset = ValueNotifier(counterState.offset);
    _showCounter = ValueNotifier(counterState.isVisible);
    _counterCount = ValueNotifier(counterState.count);
    _loadSavedBookmark();
    // A link naming a tab outranks the bookmark's: the bookmark is still
    // drawn, and still restored once its own tab is opened.
    final initialTab = widget.initialTab;
    if (initialTab != null) _selectedZikrTabIndex = math.max(0, initialTab);
    if (widget.portion == null && !_isQuran) {
      // Bookmarks sync, so one can be moved on another device while this
      // page is open, and the marker follows it.
      ZikrBookmarksManager.instance.addListener(_handleBookmarksChanged);
    }
    _loadSavedVerses();
    _loadNotedVerses();
    if (_isQuran) {
      // Saved verses sync, so they can arrive after the page opens - loaded
      // late, or saved on another device - and the marks follow them.
      SavedVersesManager.instance.addListener(_handleSavedVersesChanged);
      unawaited(SavedVersesManager.instance.loadSavedVerses());
      VerseNotesManager.instance.addListener(_handleVerseNotesChanged);
      unawaited(VerseNotesManager.instance.loadNotes());
    }
    // The one place a zikr open is counted, so every entry point lands in the
    // same bucket exactly once.
    _openedAt = DateTime.now();
    RatingPromptService.readerOpened();
    unawaited(trackScreen('Zikr Page'));
    unawaited(
      AnalyticsService.zikrView(
        uid: widget.item.getUId(),
        title: widget.item.getTitle(),
        source: widget.source,
      ),
    );
    _readingProgress.addListener(_maybeRecordCompletion);
    _readingProgress.addListener(_maybeMarkQuranEndReached);
    ZikrTranslations.instance.addListener(_loadTranslation);
    _initializePageData();
    _scheduleChromeIdleHide();
  }

  /// Rebuilds the page, deferred to the end of the frame when asked mid-build
  /// or mid-layout - progress can be reported from either.
  void _markNeedsRebuild() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  /// The tab whose time is running now.
  int get _dwellTab => _dwellTabIndex ?? _selectedZikrTabIndex;

  /// Time spent on [tabIndex] this visit.
  Duration _tabElapsed(int tabIndex) {
    final before = _tabDwell[tabIndex] ?? Duration.zero;
    final since = _dwellSince ?? _openedAt;
    if (tabIndex != _dwellTab || since == null) return before;
    return before + DateTime.now().difference(since);
  }

  /// Stops [_dwellTab]'s clock and starts [tabIndex]'s.
  void _startTabDwell(int tabIndex) {
    final current = _dwellTab;
    if (current == tabIndex && _dwellTabIndex != null) return;
    _tabDwell[current] = _tabElapsed(current);
    _dwellTabIndex = tabIndex;
    _dwellSince = DateTime.now();
  }

  /// Marks each tab that now counts as recited or as completed, and records
  /// the zikr as recited - at most once. Opening a zikr and reciting one are
  /// different things and the dashboard should not conflate them.
  ///
  /// Both need the reader to have stayed on the tab for 40% of its estimated
  /// recitation time (see [zikrTabCompletionWait]) - scroll position alone
  /// is not enough: a dua short enough to fit on screen is "fully seen" the
  /// moment it lays out, so a stray tap would outrank a real recitation.
  /// They differ in how much of the tab has to have been on screen: 90% for
  /// the metrics ([_recitedTabs]), all of it for the "Completed" the reader
  /// sees ([_completedTabs]).
  void _maybeRecordCompletion() {
    if (_openedAt == null || !mounted) return;

    final recitedBefore = _recitedTabs.length;
    final completedBefore = _completedTabs.length;
    Duration? pendingWait;
    _tabSeenFractions.forEach((tabIndex, seen) {
      final tabs = _readingStats.tabs;
      final tab = tabIndex >= 0 && tabIndex < tabs.length
          ? tabs[tabIndex]
          : null;
      for (final (done, seenThreshold) in [
        (_recitedTabs, zikrCompletionSeenThreshold),
        (_completedTabs, zikrFullyReadThreshold),
      ]) {
        if (done.contains(tabIndex)) continue;
        final wait = zikrTabCompletionWait(
          seenFraction: seen,
          tab: tab,
          elapsed: _tabElapsed(tabIndex),
          seenThreshold: seenThreshold,
        );
        if (wait == null) continue;
        if (wait == Duration.zero) {
          done.add(tabIndex);
        } else if (tabIndex == _dwellTab) {
          // Only the open tab's clock is running; any other has to be
          // returned to before it can finish.
          pendingWait = wait;
        }
      }
    });

    _completionTimer?.cancel();
    final wait = pendingWait;
    if (wait != null) {
      _completionTimer = Timer(wait, () {
        if (mounted) _maybeRecordCompletion();
      });
    }
    // The progress strip's label reads [_completedTabs]. Skipped on the way
    // out - [dispose] calls this too.
    if (_completedTabs.length > completedBefore && !_isDisposing) {
      _markNeedsRebuild();
      _maybeMarkQuranEndReached();
    }
    if (_recitedTabs.length == recitedBefore) return;

    if (_hasRecordedCompletion) return;
    _hasRecordedCompletion = true;
    unawaited(
      AnalyticsService.zikrCompleted(
        uid: widget.item.getUId(),
        title: widget.item.getTitle(),
      ),
    );
    // Only leaves an ask pending: the reader is still on the closing lines.
    // It is put to them once they leave this page - see [dispose].
    unawaited(RatingPromptService.recordZikrCompleted());
    unawaited(
      ActivityStatsStore.instance.recordZikrCompleted(widget.item.getUId()),
    );
    unawaited(DailyAamaalStore.instance.recordRecited(widget.item.getUId()));
  }

  /// Records the reader's place in their recitation - but only once they have
  /// actually been reading.
  ///
  /// Arriving at 23:56 from a link or the go-to-verse box reports the position
  /// too, with [QuranReadingPosition.fromUserScroll] false, and that case is
  /// dropped here: a lookup should never cost someone the place they had
  /// reached. Scrolling on from there does count, which is what makes a lookup
  /// that turns into real reading become the new place on its own.
  ///
  /// The range runs down to the last verse wholly on screen, not just the one
  /// at the top: the reader reads a screenful before scrolling on, so a place
  /// kept at the top verse sent them back to the top of the page they had
  /// already finished.
  void _handleAyahPositionChanged(QuranReadingPosition position) {
    if (!position.fromUserScroll) return;
    _noteCirclePosition(position);
    final top = position.verse;
    final ayah = top.ayah;
    if (ayah == null) return;
    final last = position.lastVisibleVerse;
    if (top == _pendingProgressVerse && last == _pendingLastVisibleVerse) {
      return;
    }

    _pendingProgressVerse = top;
    _pendingLastVisibleVerse = last;
    final lastAyah = last.ayah;
    Iterable<VerseKey> run(int surah, int from, int to) => [
      for (var a = from; a <= to; a++) VerseKey(surah, a),
    ];
    final seen = <VerseKey>[];
    if (lastAyah == null || last.surah == top.surah) {
      seen.addAll(run(top.surah, ayah, math.max(ayah, lastAyah ?? ayah)));
    } else {
      // A juz crossing into the next surah on screen: the top surah was read
      // to its end, any short one wholly between, and the last from its
      // start.
      final info = surahInfoFor(top.surah);
      seen.addAll(
        run(top.surah, ayah, math.max(ayah, info?.ayahCount ?? ayah)),
      );
      for (var surah = top.surah + 1; surah < last.surah; surah++) {
        final count = surahInfoFor(surah)?.ayahCount;
        if (count != null) seen.addAll(run(surah, 1, count));
      }
      seen.addAll(run(last.surah, _firstAyahInDocument(last.surah), lastAyah));
    }
    _recitationPacer.see(seen);
    _releasePacedVerses();
    // Reading on past the end marker's gate - scrolling counts as reading.
    _maybeMarkQuranEndReached();
  }

  /// Counts what the pacer lets through by now, and wakes it again when the
  /// next queued verse can count. [schedule] is false on the way out.
  void _releasePacedVerses({bool schedule = true}) {
    final pacer = _pacer;
    if (pacer == null) return;
    final now = DateTime.now();
    for (final verse in pacer.release(now)) {
      _extendRecitedRange(verse.surah, verse.ayah!, verse.ayah!);
    }
    _pacerTimer?.cancel();
    _pacerTimer = null;
    final wait = schedule && mounted ? pacer.untilNext(now) : null;
    if (wait != null) {
      _pacerTimer = Timer(wait + const Duration(milliseconds: 50), () {
        _pacerTimer = null;
        if (mounted) _releasePacedVerses();
      });
    }
  }

  /// Widens this visit's recited range for [surah] to cover [from]–[to], and
  /// queues the tracker write.
  void _extendRecitedRange(int surah, int from, int to) {
    final existingRange = _recitedRangesThisSession[surah];
    _recitedRangesThisSession[surah] = existingRange == null
        ? (from, to)
        : (math.min(existingRange.$1, from), math.max(existingRange.$2, to));

    // Scrolling reports continuously; logging per frame would be pointless
    // churn, so wait for the reader to settle. Still only on the device -
    // the remote sync waits for the reader to leave, see [dispose].
    _progressSaveTimer?.cancel();
    _progressSaveTimer = Timer(
      const Duration(seconds: 1),
      () => _flushRecitationProgress(syncRemote: false),
    );
  }

  /// The last verse of what is open - a surah's final ayah, or a juz's.
  VerseKey? get _quranEndVerse {
    final portion = widget.portion;
    if (portion != null) {
      final spans = portion.index.spans;
      for (var i = spans.length - 1; i >= 0; i--) {
        final verse = spans[i].verse;
        if (verse != null) return verse;
      }
      return null;
    }
    final surah = _surahNumber;
    final info = surah == null ? null : surahInfoFor(surah);
    return info == null ? null : VerseKey(info.number, info.ayahCount);
  }

  /// The first ayah of [surah] this document holds - 1 for a surah, but a
  /// juz can open part-way through one.
  int _firstAyahInDocument(int surah) {
    final portion = widget.portion;
    if (portion == null) return 1;
    for (final span in portion.index.spans) {
      final verse = span.verse;
      if (verse != null && verse.surah == surah) return verse.ayah ?? 1;
    }
    return 1;
  }

  /// Marks the closing verses as recited once the reader reaches the end.
  ///
  /// The per-scroll report only ever sees the verse at the *top* of the view,
  /// so on its own it can never reach the last verses of a surah - they are
  /// on screen at the bottom when the list stops - and it records nothing at
  /// all for a surah short enough to fit without scrolling (al-Fatihah on a
  /// desktop browser), which is why a new track could sit on al-Fatihah
  /// forever. Reaching the end fills that in: straight away if the reader
  /// scrolled there, otherwise once they have stayed about as long as the
  /// text takes to recite, so a glance at a short surah is not a recitation.
  /// Either way the verses go through [_pacer] like everything else seen, so
  /// they count only as fast as they could have been read.
  void _maybeMarkQuranEndReached() {
    if (_hasMarkedQuranEnd || !_isQuran || !mounted) return;
    // A page the reader has seen all of is at its end wherever it is scrolled
    // to: a short surah all but fits, and is called Completed unscrolled.
    if (_readingProgress.value < _quranEndProgress &&
        !_completedTabs.contains(_dwellTab)) {
      _quranEndTimer?.cancel();
      _quranEndTimer = null;
      return;
    }

    final end = _quranEndVerse;
    final endAyah = end?.ayah;
    final openedAt = _openedAt;
    if (end == null || endAyah == null || openedAt == null) return;

    final readByScrolling = _pacer?.hasSeen ?? false;
    if (!readByScrolling) {
      final required = Duration(
        seconds: math.max(10, _readingStats.duration.inSeconds ~/ 2),
      );
      final elapsed = DateTime.now().difference(openedAt);
      if (elapsed < required) {
        _quranEndTimer ??= Timer(
          required - elapsed + const Duration(milliseconds: 200),
          () {
            _quranEndTimer = null;
            _maybeMarkQuranEndReached();
          },
        );
        return;
      }
    }

    _hasMarkedQuranEnd = true;
    _quranEndTimer?.cancel();
    _quranEndTimer = null;
    final opening = _initialVerse;
    final from =
        _pacer?.firstSeenAyah(end.surah) ??
        (opening != null && opening.surah == end.surah && opening.ayah != null
            ? opening.ayah!
            : _firstAyahInDocument(end.surah));
    // Still paced: the end of the surah being on screen says it can be read
    // from here, not that it has been.
    _recitationPacer.see([
      for (var a = from; a <= endAyah; a++) VerseKey(end.surah, a),
    ]);
    _releasePacedVerses();
  }

  /// Commits every surah's range touched by genuine reading this visit to
  /// the recitation tracker, under [ZikrPage.recitationLabel] or, absent one,
  /// [unlabeledRecitationLabel].
  ///
  /// Also called from [dispose], because leaving the page is the most likely
  /// moment for a debounced write to still be waiting - closing a surah right
  /// after reading a verse is the ordinary way to finish, and losing that
  /// last move is exactly the place someone would notice. Each surah keeps
  /// the same entry id for the life of this page, so a flush mid-session
  /// extends that entry rather than logging a new one, and this is safe to
  /// call repeatedly - an unchanged range is a no-op in the manager.
  void _flushRecitationProgress({bool syncRemote = true}) {
    if (_recitedRangesThisSession.isEmpty) return;
    unawaited(DailyAamaalStore.instance.recordQuranRead());

    for (final touched in _recitedRangesThisSession.entries) {
      final surah = touched.key;
      final (fromAyah, toAyah) = touched.value;
      final id = _recitationEntryIdsThisSession.putIfAbsent(
        surah,
        () =>
            'auto_${_openedAt?.microsecondsSinceEpoch ?? DateTime.now().microsecondsSinceEpoch}_$surah',
      );
      unawaited(
        RecitationTrackerManager.instance.logRecitation(
          id: id,
          label: widget.recitationLabel ?? unlabeledRecitationLabel,
          surah: surah,
          fromAyah: fromAyah,
          toAyah: toAyah,
          readInJuz: widget.portion != null,
          syncRemote: syncRemote,
        ),
      );
    }
  }

  /// "Previous" / "Next" at the end of a surah or a juz, so reading straight
  /// through the Quran never means going back to a list. Null for anything
  /// that is not Quran.
  Widget? _buildQuranSequenceFooter() {
    final juz = widget.portion?.juz;
    final surah = _surahNumber;
    if (juz == null && surah == null) return null;
    // Whoever is following goes on when the reciter does.
    if (!_canStepQuran) return null;

    final String? previousLabel;
    String? nextLabel;
    if (juz != null) {
      previousLabel = juz > 1 ? context.l10n.quranJuzNumber(juz - 1) : null;
      nextLabel = juz < allJuz().length
          ? context.l10n.quranJuzNumber(juz + 1)
          : null;
    } else {
      previousLabel = _surahSequenceLabel(surah! - 1);
      nextLabel = _surahSequenceLabel(surah + 1);
    }

    // Nothing after an-Nas or Juz 30: the way on is the dua for completing
    // the Quran instead.
    final khatmTitle = items[duaKhatmQuranUid]?.toString();
    final offerKhatmDua = nextLabel == null && khatmTitle != null;
    if (offerKhatmDua) {
      nextLabel = zikrDisplayTitle(duaKhatmQuranUid, khatmTitle);
    }

    return QuranSequenceFooter(
      unit: juz != null ? null : context.l10n.quranUnitSurah,
      previousLabel: previousLabel,
      nextLabel: nextLabel,
      captionNext: !offerKhatmDua,
      onPrevious: () => _openQuranSequenceStep(-1),
      onNext: offerKhatmDua
          ? () => _openKhatmDua(khatmTitle)
          : () => _openQuranSequenceStep(1),
    );
  }

  /// Opens Dua Khatm al-Quran over the reader, so back returns to the end of
  /// the surah or juz just finished.
  void _openKhatmDua(String title) {
    unawaited(
      AnalyticsService.feature(
        'quran_khatm_dua',
        label: 'Quran end: Dua Khatm al-Quran',
        parameters: {'from': widget.portion?.juz != null ? 'juz' : 'surah'},
      ),
    );
    unawaited(
      pushPageRoute(
        context,
        ZikrPage(
          UidTitleData(duaKhatmQuranUid, title),
          source: ZikrOpenSource.quran,
        ),
      ),
    );
  }

  String? _surahSequenceLabel(int surah) {
    final info = surahInfoFor(surah);
    return info?.displayName;
  }

  Future<void> _openQuranSequenceStep(int delta) async {
    final juz = widget.portion?.juz;
    final circle = _circle;
    if (circle != null) {
      // The circle's page opens the next one, here as for everyone.
      circle.moveTo(
        juz != null
            ? allJuz()[juz + delta - 1].start
            : VerseKey(_surahNumber! + delta, 1),
      );
      return;
    }
    final returnUri = _previousBrowserUri;
    unawaited(
      AnalyticsService.feature(
        juz != null ? 'quran_juz_step' : 'quran_surah_step',
        label: juz != null
            ? 'Quran next/previous juz'
            : 'Quran next/previous surah',
        parameters: {'direction': delta > 0 ? 'next' : 'previous'},
      ),
    );
    if (juz != null) {
      await openQuranJuz(
        context,
        juz + delta,
        source: widget.source,
        recitationLabel: widget.recitationLabel,
        replace: true,
        returnBrowserUri: returnUri,
      );
      return;
    }
    final surah = _surahNumber;
    if (surah == null) return;
    await openQuranVerse(
      context,
      VerseKey(surah + delta),
      source: widget.source,
      recitationLabel: widget.recitationLabel,
      replace: true,
      returnBrowserUri: returnUri,
    );
  }

  /// A sideways swipe across a surah or a juz steps to the next one (a swipe
  /// towards the start of the line) or the previous one, as the footer's
  /// buttons do. Touch only: a mouse dragging sideways is selecting text.
  /// Left alone where there are tabs, whose pager the swipe already turns.
  Widget _withQuranSwipe({required bool hasTabs, required Widget child}) {
    if (!_isQuran || hasTabs || !_canStepQuran) return child;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      supportedDevices: const {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
      },
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() < _quranSwipeMinVelocity) return;
        final towardsStart = Directionality.of(context) == TextDirection.ltr
            ? velocity < 0
            : velocity > 0;
        final delta = towardsStart ? 1 : -1;
        if (!_hasQuranSequenceStep(delta)) return;
        _clearTextSelection();
        unawaited(_openQuranSequenceStep(delta));
      },
      child: child,
    );
  }

  /// How fast a sideways swipe has to end to turn the surah, so a slow,
  /// slightly diagonal scroll never does.
  static const double _quranSwipeMinVelocity = 350;

  bool _hasQuranSequenceStep(int delta) {
    final juz = widget.portion?.juz;
    if (juz != null) {
      final next = juz + delta;
      return next >= 1 && next <= allJuz().length;
    }
    final surah = _surahNumber;
    return surah != null && surahInfoFor(surah + delta) != null;
  }

  /// The verse of this page being recited, if any - see
  /// [PlaylistAudioService.playingVerse].
  VerseKey? _playingVerse;

  QuranCircleSession? get _circle => widget.circle?.session;

  /// Whether this page may be left for the next surah or juz: not by someone
  /// following a circle.
  bool get _canStepQuran => _circle?.setsVerse ?? true;

  /// Marks the circle's verse as it moves on.
  void _handleCircle() {
    if (!mounted) return;
    final verse = _circle?.place?.verse;
    final mine = verse != null && _showsVerse(verse) ? verse : null;
    if (_holdsChrome) {
      _chromeVisible.value = true;
      _chromeIdleTimer?.cancel();
    } else if (!(_chromeIdleTimer?.isActive ?? false) && _chromeVisible.value) {
      _scheduleChromeIdleHide();
    }
    final previous = _playingVerse;
    if (previous != null && verse != null && verse != previous) {
      _countRecitedInCircle(previous, verse);
      // A scroll from before the verse moved says nothing about where the
      // reciter is now.
      _circleScrollTimer?.cancel();
      _circlePosition = null;
    }
    setState(() => _playingVerse = mine);
  }

  /// The furthest a circle moves in one go and is still being read along
  /// with, rather than skipping ahead.
  static const int _circleReadAlong = 20;

  /// The verses the circle has gone past while this page followed are read,
  /// as fast as [_pacer] allows.
  void _countRecitedInCircle(VerseKey from, VerseKey to) {
    var place = QuranCirclePlace(from, byJuz: false);
    final passed = <VerseKey>[];
    while (place.verse != to && passed.length < _circleReadAlong) {
      passed.add(place.verse);
      final next = place.next;
      if (next == null) return;
      place = next;
    }
    if (place.verse != to) return;
    _recitationPacer.see(passed);
    _releasePacedVerses();
  }

  Timer? _circleScrollTimer;
  QuranReadingPosition? _circlePosition;

  /// How long a reciter's scroll has to rest before the circle goes with it,
  /// so that a look further down the page takes nobody along.
  static const Duration _circleScrollRest = Duration(milliseconds: 1500);

  /// A reciter who only scrolls takes the circle along too: once the verse
  /// marked is off their screen, the one at the top is where they are.
  void _noteCirclePosition(QuranReadingPosition position) {
    if (!(_circle?.setsVerse ?? false)) return;
    _circlePosition = position;
    _circleScrollTimer?.cancel();
    _circleScrollTimer = Timer(_circleScrollRest, _moveCircleToScreen);
  }

  void _moveCircleToScreen() {
    final position = _circlePosition;
    final marked = _playingVerse;
    // With no verse marked here, the circle is on its way to another page.
    if (!mounted || position == null || marked == null) return;
    int ordinal(VerseKey verse) => verseOrdinal(verse.surah, verse.ayah ?? 1);
    if (ordinal(marked) >= ordinal(position.verse) &&
        // The verse the bottom of the screen cuts through is on it too.
        ordinal(marked) <= ordinal(position.lastVisibleVerse) + 1) {
      return;
    }
    _circle?.moveTo(position.verse);
  }

  void _handlePlayingVerse() {
    if (_circle != null) return;
    final verse = PlaylistAudioService.instance.playingVerse.value;
    final mine = verse != null && _showsVerse(verse) ? verse : null;
    if (mine == _playingVerse || !mounted) return;
    setState(() => _playingVerse = mine);
  }

  /// Whether [verse] is in what this page shows: its surah, or its juz.
  bool _showsVerse(VerseKey verse) {
    final portion = widget.portion;
    if (portion != null) return portion.index.spanIndexForVerse(verse) != null;
    return _surahNumber != null && verse.surah == _surahNumber;
  }

  /// The last verse "Play from this verse" carries on to: the end of the
  /// juz in a juz, otherwise the end of the surah.
  VerseKey _playThroughEnd(VerseKey from) {
    final portion = widget.portion;
    if (portion != null) return allJuz()[portion.juz - 1].end;
    return VerseKey(from.surah, ayahCountOf(from.surah) ?? from.ayah ?? 1);
  }

  static const String _verseTapHintKey = 'quran_verse_tap_hint_shown';

  /// Whether Listen on this Quran page opens the surah's own recording
  /// rather than reciting it verse by verse - see [QuranListenReciter].
  bool _listensToRecording(List<ZikrAudioTrack> tracks) =>
      tracks.isNotEmpty &&
      PreferencesSyncService.instance.quranReciter ==
          QuranListenReciter.recording;

  /// Opens this surah's recording when the now-playing capsule asked for
  /// it ([quranRecordingRequest]) - the reader switched reciter there while
  /// this surah was being recited verse by verse.
  void _handleRecordingRequest() {
    final surah = quranRecordingRequest.value;
    if (!mounted ||
        surah == null ||
        widget.portion != null ||
        surah != _surahNumber ||
        !_isCurrentRoute) {
      return;
    }
    quranRecordingRequest.value = null;
    if (!_showAudioPlayer) _openAudioPlayer();
  }

  /// Where Listen recites from: the first verse of the surah or the juz.
  VerseKey _listenStart() {
    final portion = widget.portion;
    if (portion != null) return allJuz()[portion.juz - 1].start;
    return VerseKey(_surahNumber!, 1);
  }

  /// Listen. On a Quran page it recites the whole surah (or juz) verse by
  /// verse, unless the reader chose the surah's recording instead; tapped
  /// again while this page is being recited, it offers the choice of
  /// reciter, or pauses where there is only one.
  void _listen(List<ZikrAudioTrack> tracks) {
    if (!_isQuran) {
      _openAudioPlayer();
      return;
    }
    if (_playingVerse != null || _showAudioPlayer) {
      if (tracks.isNotEmpty) {
        unawaited(_chooseQuranReciter(tracks));
      } else {
        // A juz has no other reciter to offer: Listen pauses and resumes.
        unawaited(PlaylistAudioService.instance.togglePlay());
      }
      return;
    }
    if (_listensToRecording(tracks)) {
      _openAudioPlayer();
    } else {
      unawaited(_playFromVerse(_listenStart()));
    }
  }

  /// Asks who recites this surah - the verse-by-verse reciter or the
  /// surah's recording - remembers the answer, and plays it.
  Future<void> _chooseQuranReciter(List<ZikrAudioTrack> tracks) async {
    if (tracks.isEmpty) return;
    final audio = PlaylistAudioService.instance;
    final current = _showAudioPlayer
        ? QuranListenReciter.recording
        : _playingVerse != null
        ? QuranListenReciter.verses
        : _listensToRecording(tracks)
        ? QuranListenReciter.recording
        : QuranListenReciter.verses;
    final picked = await showQuranReciterSheet(
      context,
      recording: tracks.first,
      current: current,
    );
    if (picked == null || !mounted) return;
    unawaited(PreferencesSyncService.instance.setQuranReciter(picked));
    if (picked == QuranListenReciter.recording) {
      if (_showAudioPlayer) return;
      // The verses stop; the recording starts from the top of the surah.
      if (_playingVerse != null) await audio.stop();
      if (mounted) _openAudioPlayer();
      return;
    }
    if (_playingVerse != null) {
      if (!audio.isPlaying) unawaited(audio.togglePlay());
      return;
    }
    if (_showAudioPlayer) _closeAudioPlayer();
    await _playFromVerse(_listenStart());
  }

  /// Recites from [verse] on, verse by verse, to the end of the surah or
  /// juz on the page.
  Future<void> _playFromVerse(VerseKey verse) async {
    final portion = widget.portion;
    final title =
        portion?.title ??
        surahInfoFor(verse.surah)?.displayName ??
        widget.item.getTitle();
    final result = await PlaylistAudioService.instance.playVerses(
      from: verse,
      to: _playThroughEnd(verse),
      title: title,
      surah: portion == null ? verse.surah : null,
    );
    final message = result.message;
    if (message != null) {
      showToast(message);
      return;
    }
    // Once, the first time: a tap now moves the recitation.
    if (result.isStarted &&
        SP.isInitialized &&
        !(SP.prefs.getBool(_verseTapHintKey) ?? false)) {
      unawaited(SP.prefs.setBool(_verseTapHintKey, true));
      showToast(L10n.current.quranTapVerseToJump);
    }
  }

  /// The per-ayah menu: what you can do with one verse rather than the whole
  /// surah, which is all the action bar has ever offered.
  ///
  /// While this page's verses are being recited, a tap moves the recitation
  /// to the verse tapped instead; a long press still opens the menu.
  Future<void> _showAyahActions(AyahActionRequest request) async {
    final verse = request.verse;
    final ayah = verse.ayah;
    if (ayah == null) return;
    final circle = _circle;
    if (!request.longPress && circle != null && circle.setsVerse) {
      circle.moveTo(verse);
      return;
    }
    final audio = PlaylistAudioService.instance;
    if (!request.longPress && circle == null && audio.hasVerse(verse)) {
      await audio.skipToVerse(verse);
      return;
    }

    final text = request.text;
    // Always the verse's own surah, which in a juz is not the page's subject.
    final surah = verse.surah;
    final surahTitle = surahInfoFor(surah)?.fullTitle ?? widget.item.getTitle();
    final link = buildQuranDeepLinkUrl(surah: surah, ayah: ayah);
    final isSaved = _savedVerses.contains(verse);
    final userNote = VerseNotesManager.instance.noteFor(verse)?.text;

    final colors = ShiaColors.of(context);
    Widget action(
      BuildContext sheetContext, {
      required OutlineGlyph glyph,
      required String label,
      required VoidCallback onTap,
      bool filled = false,
      bool first = false,
      bool last = false,
    }) => CardListRow(
      first: first,
      last: last,
      leading: OutlineIcon(
        glyph,
        size: 22,
        color: colors.accent,
        strokeWidth: 1.9,
        filled: filled,
      ),
      title: Text(label),
      onTap: () {
        Navigator.pop(sheetContext);
        onTap();
      },
    );

    await showAdaptiveSheet<void>(
      context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            SheetPresentation.inDialogOf(sheetContext) ? 20 : 0,
            16,
            16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  localizeDigits(
                    '${surahInfoFor(surah)?.displayName ?? surahTitle} $verse',
                    context.l10n,
                  ),
                  style: ShiaText.sectionTitle.copyWith(color: colors.text),
                ),
              ),
              // In paragraph mode there is no per-verse seal to long-press,
              // so the menu is where a verse's Imam Ali (as) or Imam
              // al-Mahdi (atfs) note is shown.
              if ((request.aliNote ?? request.mahdiNote) case final note?)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    note,
                    style: ShiaText.caption.copyWith(
                      fontSize: 14,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              if (request.sajdahVerse case final sajdah?)
                SajdahInstructionCard(sajdahVerse: sajdah),
              // The reader's own note, read here and changed from the row
              // below.
              if (userNote != null)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: colors.accent, width: 3),
                    ),
                  ),
                  child: Text(
                    userNote,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: ShiaText.body.copyWith(color: colors.text),
                  ),
                ),
              const SizedBox(height: 10),
              CardList(
                children: [
                  // Not over someone reciting.
                  if (_circle == null)
                    action(
                      sheetContext,
                      first: true,
                      glyph: OutlineGlyph.play,
                      label: context.l10n.quranPlayFromVerse,
                      onTap: () => unawaited(_playFromVerse(verse)),
                    ),
                  action(
                    sheetContext,
                    first: _circle != null,
                    glyph: OutlineGlyph.bookmark,
                    filled: isSaved,
                    label: isSaved
                        ? context.l10n.quranRemoveFromSaved
                        : context.l10n.quranSaveVerse,
                    onTap: () => unawaited(_toggleSavedVerse(verse, text)),
                  ),
                  action(
                    sheetContext,
                    glyph: OutlineGlyph.pencil,
                    label: userNote == null
                        ? context.l10n.quranAddNote
                        : context.l10n.quranEditNote,
                    onTap: () => unawaited(
                      showVerseNoteSheet(
                        context,
                        verse: verse,
                        excerpt: _excerptOf(text),
                      ),
                    ),
                  ),
                  action(
                    sheetContext,
                    glyph: OutlineGlyph.copy,
                    label: context.l10n.quranCopyVerse,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (!mounted) return;
                      showToast(
                        context.l10n.quranCopiedVerse(localizeDigits('$verse')),
                      );
                    },
                  ),
                  action(
                    sheetContext,
                    glyph: OutlineGlyph.link,
                    label: context.l10n.quranCopyLink,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: link));
                      if (!mounted) return;
                      showToast(context.l10n.quranLinkCopied);
                    },
                  ),
                  action(
                    sheetContext,
                    last: true,
                    glyph: OutlineGlyph.share,
                    label: context.l10n.quranShareVerse,
                    onTap: () => unawaited(
                      SharePlus.instance
                          .share(ShareParams(text: '$text\n\n$link'))
                          .then(
                            (result) => _recordShareResult(result, 'verse'),
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Keeps [verse], or lets it go if it was already kept.
  ///
  /// A collection rather than a marker: saving a second verse of a surah does
  /// not displace the first, which is exactly what a [ZikrBookmark] would have
  /// done. Where the reader left off is tracked separately, per recitation
  /// track, by the recitation tracker.
  Future<void> _toggleSavedVerse(VerseKey verse, String text) async {
    final ayah = verse.ayah;
    if (ayah == null) return;

    final savedVerses = SavedVersesManager.instance;
    final wasSaved = _savedVerses.contains(verse);

    if (wasSaved) {
      await savedVerses.unsave(verse);
    } else {
      await savedVerses.save(
        SavedVerse(
          surah: verse.surah,
          ayah: ayah,
          surahName: surahInfoFor(verse.surah)?.displayName ?? '',
          // The first line of the verse as the reader sees it, kept so the
          // saved list can be read without loading a surah document per row.
          excerpt: _excerptOf(text),
          savedAt: DateTime.now().toUtc(),
        ),
      );
      RatingPromptService.recordPositiveAction('save_verse');
    }

    if (!mounted) return;
    setState(_loadSavedVerses);
    unawaited(
      AnalyticsService.feature(
        wasSaved ? 'quran_verse_unsaved' : 'quran_verse_saved',
        label: wasSaved ? 'Quran verse unsaved' : 'Quran verse saved',
        parameters: {'verse': verse.toString()},
      ),
    );

    if (!mounted) return;
    showToast(
      wasSaved
          ? context.l10n.quranRemovedVerse(localizeDigits('$verse'))
          : context.l10n.quranSavedVerse(localizeDigits('$verse')),
    );
  }

  /// The opening of a verse, for the saved list.
  static String _excerptOf(String text) {
    final first = text
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');
    return first.length <= 90 ? first : '${first.substring(0, 90)}…';
  }

  /// A playing playlist's capsule floats over the end of the text, so the
  /// text makes room for it.
  void _handlePlaylistShown() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PlaylistAudioService.instance.visible.removeListener(_handlePlaylistShown);
    PlaylistAudioService.instance.playingVerse.removeListener(
      _handlePlayingVerse,
    );
    quranRecordingRequest.removeListener(_handleRecordingRequest);
    widget.circle?.session.removeListener(_handleCircle);
    _circleScrollTimer?.cancel();
    ZikrTranslations.instance.removeListener(_loadTranslation);
    SavedVersesManager.instance.removeListener(_handleSavedVersesChanged);
    VerseNotesManager.instance.removeListener(_handleVerseNotesChanged);
    ZikrBookmarksManager.instance.removeListener(_handleBookmarksChanged);
    _progressSaveTimer?.cancel();
    _quranEndTimer?.cancel();
    // Whatever has been paid for by now counts; what is still queued was
    // only glanced at.
    _releasePacedVerses(schedule: false);
    _flushRecitationProgress();
    if (_pageRoute != null) {
      routeObserver.unsubscribe(this);
    }
    _counterOffset.dispose();
    _untranslated.dispose();
    _lifecycle.dispose();
    _sendCounted();
    _showCounter.dispose();
    _counterCount.dispose();
    _chromeIdleTimer?.cancel();
    _chromeVisible.dispose();
    _bottomFadeOpacity.dispose();
    _canScroll.dispose();
    _selectionFocusNode.dispose();
    _isDisposing = true;
    _maybeRecordCompletion();
    _completionTimer?.cancel();
    _readingProgress.removeListener(_maybeRecordCompletion);
    _readingProgress.removeListener(_maybeMarkQuranEndReached);
    _readingProgress.dispose();
    _autoScroll.removeListener(_handleAutoScrollChanged);
    _autoScroll.dispose();
    _sections.dispose();
    syncZikrWakelockPreference(owner: this, isActive: false);
    // After _maybeRecordCompletion above, so a completion recorded on the way
    // out is already pending when leaving the reader puts it to the user.
    RatingPromptService.readerClosed();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute && route != _pageRoute) {
      if (_pageRoute != null) {
        routeObserver.unsubscribe(this);
      }
      _pageRoute = route;
      routeObserver.subscribe(this, route);
    }
  }

  /// What this page's bookmark - and reminder - is stored under: the content
  /// it opens, shared by every alias of it, unless the page shows only some
  /// of that content's tabs. Then its tab numbers are not the content's own,
  /// so it keeps a bookmark of its own, under its full uid.
  String get _bookmarkUid =>
      _requestedTabs != null ? widget.item.uid : widget.item.getFirstUId();

  /// The verse to open at, once for this page.
  ///
  /// Only meaningful for a surah - an ayah number means nothing in a dua, and
  /// passing one through would put the viewer into ayah mode for a document
  /// that has no ayahs.
  VerseKey? get _initialVerse =>
      _isQuran ? resolveInitialVerse(widget.initialVerse) : null;

  /// Whether what is open is Quran at all - one surah, or a juz spanning
  /// several. False for every other zikr, which is what keeps them on the
  /// unchanged rendering and reporting paths.
  bool get _isQuran => _surahNumber != null || widget.portion != null;

  /// Rebuilds only when the set of verses changed, not for a re-save that
  /// only refreshed an excerpt.
  void _handleSavedVersesChanged() {
    if (!mounted) return;
    final previous = _savedVerses;
    _loadSavedVerses();
    if (!setEquals(previous, _savedVerses)) setState(() {});
  }

  /// Rebuilds only when the set of noted verses changed, not for an edit to
  /// a note's text - the verse menu reads that fresh each time it opens.
  void _handleVerseNotesChanged() {
    if (!mounted) return;
    final previous = _notedVerses;
    _loadNotedVerses();
    if (!setEquals(previous, _notedVerses)) setState(() {});
  }

  void _loadNotedVerses() {
    if (!_isQuran) return;
    _notedVerses = {
      for (final note in VerseNotesManager.instance.state.notes.values)
        note.verse,
    };
  }

  void _loadSavedVerses() {
    if (!_isQuran) return;
    _savedVerses = {
      for (final saved in SavedVersesManager.instance.state.verses.values)
        saved.verse,
    };
  }

  void _loadSavedBookmark() {
    // A portion is not a document bookmarks can be stored against.
    if (widget.portion != null) return;

    // Opened with somewhere to go - a track's resume card, a verse link - a
    // surah leaves any bookmark alone: see [_consumeLegacyQuranBookmark].
    if (_isQuran && _initialVerse != null) return;

    final bookmark = ZikrBookmarksManager.instance.bookmarkFor(_bookmarkUid);
    if (bookmark == null) return;

    _savedBookmark = bookmark;
    if (_isQuran) _consumeLegacyQuranBookmark();

    _selectedZikrTabIndex = bookmark.tabIndex;
    _currentTabScrollOffsets[bookmark.tabIndex] = bookmark.scrollOffset;
  }

  /// Retires a bookmark left on a surah from before it opened in Quran mode.
  ///
  /// Quran mode has no bookmark button - a recitation track keeps the place on
  /// its own - so a bookmark carried over from the flat reader could be drawn
  /// but never moved or removed. It is honoured once instead: this visit lands
  /// on it and shows the marker, and the stored record is deleted, so reading
  /// on from there is tracked like any other and the marker never comes back.
  ///
  /// Only reached on a plain open. Opened for a specific verse, the bookmark
  /// would be neither landed on nor noticed, so it is kept for a later visit.
  ///
  /// A note says why: without one the bookmark simply never comes back, and
  /// the reader goes looking for the button that made it. Shown for every
  /// bookmark retired, since each is a separate "where did it go".
  void _consumeLegacyQuranBookmark() {
    unawaited(ZikrBookmarksManager.instance.remove(_bookmarkUid));
    unawaited(
      AnalyticsService.feature(
        'quran_legacy_bookmark_retired',
        label: 'Quran legacy bookmark retired',
        parameters: {'zikr_uid': _bookmarkUid},
        // A migration the app runs on its own, not something the reader did.
        countOnDashboard: false,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showToast(
        context.l10n.quranBookmarkRetired,
        // Long enough to read while the page settles at the bookmark.
        duration: const Duration(seconds: 10),
        actionLabel: MaterialLocalizations.of(context).okButtonLabel,
      );
    });
  }

  /// Follows the bookmark when it changes from outside this page - moved,
  /// placed or removed on another device, or arriving once bookmarks finish
  /// loading. Only the marker follows: the page stays where the reader is.
  void _handleBookmarksChanged() {
    if (!mounted) return;
    final next = ZikrBookmarksManager.instance.bookmarkFor(_bookmarkUid);
    final current = _savedBookmark;
    if (next?.updatedAt == current?.updatedAt &&
        next?.lineIndex == current?.lineIndex &&
        next?.tabIndex == current?.tabIndex) {
      return;
    }
    setState(() {
      _savedBookmark = next;
    });
  }

  void _persistCounterSession({int? count, bool? isVisible, Offset? offset}) {
    final nextState = ZikrCounterSessionStore.instance
        .read(_counterSessionId)
        .copyWith(
          count: count ?? _counterCount.value,
          isVisible: isVisible ?? _showCounter.value,
          offset: offset ?? _counterOffset.value,
        );
    ZikrCounterSessionStore.instance.write(_counterSessionId, nextState);
  }

  void _setCounterVisibility(bool isVisible) {
    _showCounter.value = isVisible;
    _persistCounterSession(isVisible: isVisible);
  }

  void _toggleCounterFromActionBar() {
    if (_showCounter.value) {
      _setCounterVisibility(false);
      return;
    }
    unawaited(AnalyticsService.zikrCounterShown(widget.item.uid));
    _setCounterVisibility(true);
  }

  void _openAudioPlayer() {
    unawaited(
      AnalyticsService.feature(
        'zikr_audio_opened',
        label: 'Zikr audio opened',
        parameters: {'zikr_uid': widget.item.getUId()},
      ),
    );
    // The player takes the place of the auto-scroll controls, which would
    // leave the page moving with nothing to stop it by.
    _autoScroll.stop();
    setState(() => _showAudioPlayer = true);
    // Reading down the page hides the chrome; opening the player has to
    // bring it back or the reader taps Listen and sees nothing happen. Always
    // allowed regardless of Focus mode - true is never a hide request, so it
    // needs no guard.
    _chromeVisible.value = true;
    _chromeIdleTimer?.cancel();
  }

  void _closeAudioPlayer() {
    setState(() => _showAudioPlayer = false);
    _scheduleChromeIdleHide();
  }

  void _syncWakelock() {
    syncZikrWakelockPreference(
      owner: this,
      isActive: _isCurrentRoute,
      // Following a circle takes no touch to keep the screen on.
      forceAwake: _autoScroll.running || _circle != null,
    );
  }

  /// [source] says which control started it - see
  /// [ZikrAutoScrollController.start].
  void _startAutoScroll({String source = 'text_sheet'}) {
    _clearTextSelection();
    _autoScroll.start(zikrUid: widget.item.uid, source: source);
  }

  /// Swaps the capsule between the tools and the auto-scroll controls, and
  /// keeps the screen on while the text is moving. While auto-scroll is on
  /// the chrome stays put, as it does for the player: its own movement must
  /// not slide its controls away.
  void _handleAutoScrollChanged() {
    if (!mounted) return;
    _syncWakelock();
    final active = _autoScroll.active;
    if (active == _autoScrollWasActive) return;
    _autoScrollWasActive = active;
    setState(() {});
    if (active) {
      _chromeVisible.value = true;
      _chromeIdleTimer?.cancel();
    } else {
      _scheduleChromeIdleHide();
    }
  }

  bool get _canStartSlideshow =>
      _buildVisibleTabContents().any((content) => content.trim().isNotEmpty);

  /// Opens the slideshow where the reader is, and brings the reader to where
  /// it was left.
  Future<void> _startSlideshow() async {
    // First, while the browser still counts this as part of the tap.
    FullScreen.enter();
    _clearTextSelection();
    final bundle = DefaultAssetBundle.of(context);
    final navigator = Navigator.of(context);
    final translations = ZikrTranslations.instance;
    final portion = widget.portion;
    final tabContents = _buildVisibleTabContents();
    final tab = _clampedSelectedTabIndex(tabContents);
    final languages = await translations.languagesOf(
      // A juz is put together from its surahs, all translated alike.
      portion == null ? _contentUid : uidForSurah(1)!,
      bundle,
    );
    if (!mounted) {
      FullScreen.exit();
      return;
    }

    Future<ZikrDocumentTranslation?> load(AppLanguage language) async {
      if (portion != null) return portion.translationIn(language, bundle);
      final translation = await translations.documentIn(
        language,
        _contentUid,
        bundle,
      );
      final allTabs = _allTabContents();
      final shown = _shownTabs(allTabs);
      return translation == null || shown == null
          ? translation
          : translationForShownZikrTabs(translation, allTabs, shown);
    }

    // Only the Quran's text differs from script to script; anything else is
    // the same letters in another font.
    Future<SlideScript?> loadScript(String font) async {
      if (portion != null) {
        final other = await loadJuzPortion(portion.juz, bundle, font: font);
        if (other == null) return null;
        return SlideScript(
          tabContents: [other.data],
          names: other.surahTitles,
          arabicFontFamily: other.script?.fontFamily ?? font,
        );
      }
      final surah = surahForUid(_contentUid);
      if (surah == null) {
        return SlideScript(tabContents: tabContents, arabicFontFamily: font);
      }
      final script = await loadQuranScript(bundle, font: font);
      if (script == null) return null;
      return SlideScript(
        tabContents: [
          for (final content in tabContents) script.apply(surah, content),
        ],
        arabicFontFamily: script.fontFamily,
      );
    }

    ZikrSlide? leftAt;
    await navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => ZikrSlideshowPage(
          uid: widget.item.getUId(),
          title: _currentDisplayTitle(),
          script: SlideScript(
            tabContents: tabContents,
            names: portion?.surahTitles ?? const {},
            arabicFontFamily: arabicFontFamilyOf(zikrData),
          ),
          loadScript: loadScript,
          languages: languages,
          // What the reader is showing, until another choice is made.
          defaultLines: [
            arabicSlideLine,
            if (transliterationShown) transliterationSlideLine,
            if (translationShown)
              translations.readsInEnglish(_translation)
                  ? englishLanguageCode
                  : translations.language.code,
          ],
          loadTranslation: load,
          initialTab: tab,
          initialLine: (_currentTabScrollOffsets[tab] ?? 0) < 1
              ? null
              : _currentTabTopLineIndexes[tab],
          onMoved: (slide) => leftAt = slide,
        ),
      ),
    );
    final slide = leftAt;
    if (slide == null || !mounted) return;
    if (slide.tabIndex != _selectedZikrTabIndex) {
      _startTabDwell(slide.tabIndex);
      setState(() => _selectedZikrTabIndex = slide.tabIndex);
      _scheduleCurrentWebRouteSync(replace: true);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    await _sections.jumpTo(slide.lineIndex ?? 0);
  }

  /// Whether Focus mode is on - the reading chrome is only ever eligible to
  /// hide when it is. Read live rather than cached: it is an in-memory prefs
  /// read, and a cached copy would need re-syncing from the drawer, the
  /// global settings page, and [didPopNext].
  bool get _focusModeEnabled => zikrFocusModeEnabled();

  /// Whether the capsule holds controls that must not slide away: the
  /// player's, auto-scroll's, a reciter's in a circle - or news that a circle
  /// has stopped.
  bool get _holdsChrome {
    final circle = _circle;
    return _showAudioPlayer ||
        _autoScroll.active ||
        (circle != null &&
            (circle.isMyTurn || circle.status != QuranCircleStatus.live));
  }

  /// The one place the chrome is hidden. With Focus mode off the chrome is
  /// pinned, so a hide request from the scroll handler or the idle timer is
  /// dropped here rather than having to be caught at every call site.
  void _setChromeVisible(bool visible) {
    if (!visible && !_focusModeEnabled) return;
    _chromeVisible.value = visible;
  }

  /// Accumulates scroll deltas so the chrome only moves on a scroll the
  /// reader meant; see [ZikrChromeScrollTracker].
  final ZikrChromeScrollTracker _chromeScrollTracker =
      ZikrChromeScrollTracker();

  /// Slides the chrome away as the reader moves down the text and back when
  /// they scroll up. Held open while the player is showing: hiding transport
  /// controls part-way through a half-hour recitation would strand them.
  ///
  /// Driven by [ScrollUpdateNotification]'s deltas rather than
  /// [UserScrollNotification]'s direction, which reverses on the smallest
  /// wobble and so made the bars flicker mid-read.
  ///
  /// The reading content is a [ListView] nested inside the tab [PageView], so
  /// its scroll notifications arrive here having already bubbled past the
  /// PageView - which, being itself a [Scrollable], bumps [depth] to 1 on the
  /// way through. Gating on `depth == 0` (as the counter FAB's old idle timer
  /// effectively assumed nothing nested) discarded every one of them, so the
  /// chrome never moved on a real read. The tracker gates on axis instead,
  /// which reads correctly regardless of nesting and as a side effect also
  /// ignores the PageView's own horizontal swipes between tabs.
  bool _handleScrollNotification(ScrollNotification notification) {
    // Ahead of the chrome logic and its guards: a selection has to be dropped
    // on every scroll the reader drives, not only the ones that also move the
    // bars.
    if (notification is UserScrollNotification &&
        shouldClearSelectionForScroll(notification.direction)) {
      _clearTextSelection();
    }

    if (notification is ScrollStartNotification ||
        notification is ScrollEndNotification) {
      _chromeScrollTracker.reset();
      return false;
    }
    if (notification is! ScrollUpdateNotification) return false;
    if (_holdsChrome || !_focusModeEnabled) {
      return false;
    }

    final delta = notification.scrollDelta;
    if (delta == null) return false;

    final visible = _chromeScrollTracker.update(
      axis: notification.metrics.axis,
      delta: delta,
      outOfRange: notification.metrics.outOfRange,
      chromeVisible: _chromeVisible.value,
    );
    if (visible != null) {
      _setChromeVisible(visible);
      // A deliberate scroll signal always wins; the idle fallback is only
      // for the short zikr that never generates one at all.
      _chromeIdleTimer?.cancel();
      if (visible) _scheduleChromeIdleHide();
    }
    return false;
  }

  /// Drops any live text selection.
  ///
  /// A [SelectionArea] holds its handles and its toolbar against the
  /// [Selectable]s the selection was made in, and asks them for their geometry
  /// again on every rebuild of the overlay. The reading column is a lazily
  /// built [ListView] inside the tab [PageView], so those Selectables are
  /// disposed the moment their line leaves the list's cache or their tab is
  /// swiped away - and a selection that outlives them leaves the overlay
  /// reading an edge that is no longer in the tree, which is where the
  /// framework's null checks fire (flutter/flutter#124078, #123378). Dropping
  /// the selection wherever the text under it is about to change keeps the two
  /// in step.
  ///
  /// Unfocusing rather than reaching into the region's state: losing focus is
  /// already how [SelectableRegion] clears itself, and the focus manager
  /// applies the change in a microtask, so this is safe to call from a scroll
  /// notification that arrives mid-layout.
  void _clearTextSelection() {
    if (!_selectionFocusNode.hasFocus) return;
    _selectionFocusNode.unfocus();
  }

  /// Brings the chrome back and restarts the idle clock - called on any tap
  /// on the page, not just on either bar itself, so a reader is never left
  /// having to guess where to tap to get it back.
  void _revealChrome() {
    _setChromeVisible(true);
    _scheduleChromeIdleHide();
  }

  /// Where the current touch went down, and whether it has since travelled
  /// far enough to be a scroll rather than a tap. Tracked by hand instead of
  /// with a [GestureDetector]: the reading text is inside a [SelectionArea],
  /// whose own recognisers would compete for the tap in the arena and swallow
  /// it, and this listener must never take a gesture away from them.
  Offset? _chromePointerDownPosition;
  bool _chromePointerMoved = false;

  void _handleChromePointerDown(PointerDownEvent event) {
    _chromePointerDownPosition = event.position;
    _chromePointerMoved = false;
  }

  void _handleChromePointerMove(PointerMoveEvent event) {
    final downPosition = _chromePointerDownPosition;
    if (downPosition == null || _chromePointerMoved) return;
    if ((event.position - downPosition).distance > kTouchSlop) {
      _chromePointerMoved = true;
    }
  }

  void _handleChromePointerCancel(PointerCancelEvent event) {
    _chromePointerDownPosition = null;
    _chromePointerMoved = false;
  }

  /// True when the touch that just ended was a tap in place rather than the
  /// beginning of a scroll. Clears the tracking either way.
  bool _consumeChromeTap() {
    final wasTap = _chromePointerDownPosition != null && !_chromePointerMoved;
    _chromePointerDownPosition = null;
    _chromePointerMoved = false;
    return wasTap;
  }

  /// Fallback for a zikr short enough that it never scrolls, so the chrome
  /// would otherwise sit over the text for the entire visit. Longer than the
  /// old counter FAB's 4s: the FAB was a rarely-needed extra, but the action
  /// bar holds Bookmark and Share, which a reader is more likely to want
  /// mid-thought, and a shorter fallback would fight normal pauses in
  /// reading.
  static const Duration _chromeIdleDuration = Duration(seconds: 8);
  Timer? _chromeIdleTimer;

  void _scheduleChromeIdleHide() {
    if (!_focusModeEnabled) return;
    _chromeIdleTimer?.cancel();
    _chromeIdleTimer = Timer(_chromeIdleDuration, () {
      // Re-checked here, not just at scheduling time: the setting can change
      // while this timer is already in flight.
      if (mounted && !_holdsChrome && _focusModeEnabled) {
        _setChromeVisible(false);
      }
    });
  }

  /// Called when the reading settings change. Turning Focus mode off has to
  /// pin the chrome back open immediately - the reader just asked for it,
  /// and with no scroll or tap to follow, the pin would otherwise not take
  /// effect until something happened to write the notifier.
  void _applyFocusModePreference() {
    if (_focusModeEnabled) {
      _scheduleChromeIdleHide();
    } else {
      _chromeIdleTimer?.cancel();
      _chromeVisible.value = true; // direct write: _setChromeVisible only
      // ever filters out a hide, and true always needs to go through.
    }
  }

  void _updateCounterOffset(Offset offset) {
    _counterOffset.value = offset;
    _persistCounterSession(offset: offset);
  }

  /// Sent as the page closes, and as the app goes to the background: an app
  /// closed from there never disposes its page.
  void _sendCounted() {
    if (_countedThisVisit == 0) return;
    unawaited(
      AnalyticsService.zikrCounterUsed(
        widget.item.uid,
        count: _countedThisVisit,
      ),
    );
    _countedThisVisit = 0;
  }

  void _setCounterCount(int count) {
    _counterCount.value = count;
    _persistCounterSession(count: count);
  }

  Widget _buildCounterCard() {
    return ValueListenableBuilder<int>(
      valueListenable: _counterCount,
      builder: (context, count, _) => ZikrCounter(
        count: count,
        onIncrement: () {
          _countedThisVisit++;
          _setCounterCount(count + 1);
        },
        onDecrement: count > 0 ? () => _setCounterCount(count - 1) : () {},
        onReset: () => _setCounterCount(0),
        onClose: () => _setCounterVisibility(false),
      ),
    );
  }

  String _currentWebRoutePath() {
    final dataSlug = normalizeSlug(zikrData?['slug']?.toString() ?? '');
    final cachedSlug = itemSlugs[widget.item.uid];

    return buildZikrDeepLinkPath(
      uid: widget.item.uid,
      slug: dataSlug.isNotEmpty ? dataSlug : cachedSlug,
      tabIndex: _linkTabIndex(),
    );
  }

  /// The tab a link to this page names: the open one, so the address bar and
  /// a share land where the reader is. Before the content loads, the tab the
  /// page was asked to open at.
  int _linkTabIndex() {
    if (zikrData == null) return _selectedZikrTabIndex;
    final tabContents = _buildVisibleTabContents();
    return tabContents.length > 1 ? _clampedSelectedTabIndex(tabContents) : 0;
  }

  String? _currentShareSlug() {
    final dataSlug = normalizeSlug(zikrData?['slug']?.toString() ?? '');
    final cachedSlug = itemSlugs[widget.item.uid];

    if (dataSlug.isNotEmpty) return dataSlug;
    return cachedSlug;
  }

  void _scheduleCurrentWebRouteSync({bool replace = false}) {
    if (_circle != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isCurrentRoute) return;
      syncWebRoutePath(_currentWebRoutePath(), replace: replace);
    });
  }

  /// [bottomInset] keeps the panel clear of the bottom action bar - the bar
  /// is a Stack overlay rather than something [constraints] already excludes,
  /// so without this the panel's default corner position and its drag range
  /// both reach straight under it.
  Offset _clampCounterOffset(
    Offset offset,
    BoxConstraints constraints, {
    double bottomInset = 0,
  }) {
    const edgePadding = 12.0;
    final maxLeft = math.max(
      edgePadding,
      constraints.maxWidth - ZikrCounter.panelWidth - edgePadding,
    );
    final maxTop = math.max(
      edgePadding,
      constraints.maxHeight -
          bottomInset -
          ZikrCounter.panelHeight -
          edgePadding,
    );

    return Offset(
      offset.dx.clamp(edgePadding, maxLeft).toDouble(),
      offset.dy.clamp(edgePadding, maxTop).toDouble(),
    );
  }

  Offset _resolveCounterOffset(
    BoxConstraints constraints,
    Offset offset, {
    double bottomInset = 0,
  }) {
    if (offset.dx >= 0 && offset.dy >= 0) {
      return _clampCounterOffset(offset, constraints, bottomInset: bottomInset);
    }

    return _clampCounterOffset(
      Offset(
        constraints.maxWidth - ZikrCounter.panelWidth - 16,
        constraints.maxHeight - bottomInset - ZikrCounter.panelHeight - 20,
      ),
      constraints,
      bottomInset: bottomInset,
    );
  }

  void _handleCounterDragUpdate(
    DragUpdateDetails details,
    BoxConstraints constraints, {
    double bottomInset = 0,
  }) {
    final currentOffset = _resolveCounterOffset(
      constraints,
      _counterOffset.value,
      bottomInset: bottomInset,
    );
    _updateCounterOffset(
      _clampCounterOffset(
        currentOffset + details.delta,
        constraints,
        bottomInset: bottomInset,
      ),
    );
  }

  /// Vertical space the tools capsule reserves, when it exists at all - its
  /// own height and its offset from the bottom, plus a small gap so the
  /// counter panel does not sit flush against it - and the now-playing
  /// capsule's above it, while that is up.
  double _counterBottomInset(BuildContext context, bool showActionBar) {
    if (!showActionBar) return 0;
    return floatingBottomOffset(context) +
        ZikrActionBar.barHeight +
        8 +
        (PlaylistAudioService.instance.visible.value
            ? NowPlayingCapsule.contentClearance
            : 0);
  }

  Future<void> _initializePageData() async {
    final portion = widget.portion;
    if (portion != null) {
      // Already assembled in memory - there is nothing to fetch, and nothing
      // to write back either.
      _applyZikrData(portion.toZikrData());
      return;
    }

    final loaded = await _loadZikrDataFromAssets();
    if (!loaded) _markZikrDataUnavailable();
  }

  /// Loads this zikr's translation into the reader's translation language,
  /// and again whenever that language changes. A juz has no single content
  /// file to translate, so it stays in English.
  Future<void> _loadTranslation() async {
    if (widget.portion != null) return;
    final language = ZikrTranslations.instance.language.code;
    final translation = await ZikrTranslations.instance.documentFor(
      _contentUid,
      DefaultAssetBundle.of(context),
    );
    if (!mounted) return;
    // Rebuilt even when the document is unchanged: the title comes from the
    // language's index, which may have changed on its own.
    setState(() {
      _documentTranslation = translation;
      _translationCheckedIn = language;
    });
    _untranslated.value = _untranslatedZikr;
  }

  /// [_untranslatedZikr], for the Text & reading sheet to follow as the
  /// language is changed in it.
  final ValueNotifier<UntranslatedZikr?> _untranslated = ValueNotifier(null);

  /// This zikr, when none of its verses has been translated into the
  /// reader's translation language, for the Text & reading sheet to say so -
  /// a zikr with only its instructions translated still reads as Arabic
  /// alone. Null while the lookup is still running, and for a juz (which is
  /// never translated here).
  UntranslatedZikr? get _untranslatedZikr {
    if (widget.portion != null) return null;
    if (_translationCheckedIn != ZikrTranslations.instance.language.code) {
      return null;
    }
    if (_translatesAnyVerse(_translation)) return null;
    return UntranslatedZikr(uid: _contentUid, englishTitle: _englishTitle());
  }

  ZikrDocumentTranslation? _verseCheckTranslation;
  Map<String, dynamic>? _verseCheckData;
  bool _verseCheckResult = false;

  /// Whether [translation] translates at least one of this zikr's verses -
  /// or, for a zikr of prose alone with no verses, anything of it - worked
  /// out once per translation and content.
  bool _translatesAnyVerse(ZikrDocumentTranslation? translation) {
    if (translation == null) return false;
    if (!identical(translation, _verseCheckTranslation) ||
        !identical(zikrData, _verseCheckData)) {
      final verses = ZikrContentParser.verseSegmentNumbers(
        _buildVisibleTabContents(),
      );
      _verseCheckTranslation = translation;
      _verseCheckData = zikrData;
      _verseCheckResult = verses.isEmpty
          ? !translation.isEmpty
          : verses.any((n) => translation.segment(n) != null);
    }
    return _verseCheckResult;
  }

  void _applyZikrData(Map<String, dynamic> data) {
    setState(() {
      _didFailToLoadZikrData = false;
      zikrData = data;
      final tabContents = _buildVisibleTabContents();
      final tabCount = tabContents.length;
      // A bookmark on a tab this page no longer has - saved before the
      // content's tabs changed, or before it showed only some of them -
      // opens at the start rather than on whichever tab is last.
      final bookmarkTab = _savedBookmark?.tabIndex;
      if (widget.initialTab == null &&
          bookmarkTab != null &&
          bookmarkTab == _selectedZikrTabIndex &&
          bookmarkTab >= tabCount) {
        _selectedZikrTabIndex = 0;
      }
      // A link may have named a tab past the last.
      _selectedZikrTabIndex = _clampedSelectedTabIndex(tabContents);
    });
    _scheduleCurrentWebRouteSync(replace: true);
  }

  Future<bool> _loadZikrDataFromAssets() async {
    // A retired uid (dropped from the corpus, usually for duplicating
    // another entry) has no assets/zikr/<uid> file of its own any more, but
    // a favorite or shared link saved before the retirement still carries
    // its bare uid - see retired_zikr_redirects.dart. Load the uid it was
    // folded into instead of failing outright, and land on the specific tab
    // its content now lives in, if any.
    final redirect = retiredZikrRedirects[widget.item.getFirstUId()];
    final assetUid = _contentUid;
    try {
      final bundle = DefaultAssetBundle.of(context);
      // Recordings live in their own index, not the content file; have it
      // ready by the time the page first draws, so Listen does not pop in.
      final audioLoaded = ZikrAudioIndex.instance.load(bundle);
      final translationLoaded = _loadTranslation();
      final raw = await bundle.loadString('assets/zikr/$assetUid');
      await audioLoaded;
      await translationLoaded;
      final decoded = json.decode(raw);
      if (decoded is! Map) {
        return false;
      }

      final document = await applyQuranScript(
        assetUid,
        Map<String, dynamic>.from(decoded),
        bundle,
      );
      if (!mounted) return true;
      if (redirect?.tabIndex != null && widget.initialTab == null) {
        _selectedZikrTabIndex = redirect!.tabIndex! + 1;
      }
      _applyZikrData(document);
      return true;
    } catch (e) {
      debugPrint('Error loading zikr from assets: $e');
      return false;
    }
  }

  /// Swaps a surah or juz into the script the current [arabicFont] calls for,
  /// when it was loaded under another font: the reader has just switched
  /// fonts, and the text has to follow.
  Future<void> _reloadQuranScriptIfStale() async {
    final data = zikrData;
    if (data == null || data[quranScriptFontKey] == arabicFont) return;

    final portion = widget.portion;
    if (portion != null) {
      final reloaded = await loadJuzPortion(
        portion.juz,
        DefaultAssetBundle.of(context),
      );
      if (!mounted || reloaded == null) return;
      _applyZikrData(reloaded.toZikrData());
      return;
    }

    if (surahForUid(_contentUid) == null) return;
    await _loadZikrDataFromAssets();
  }

  /// The uid whose content (and recordings) this page shows: the target of
  /// an alias key or of a retired uid's redirect.
  String get _contentUid {
    final uid = widget.item.getFirstUId();
    return retiredZikrRedirects[uid]?.targetUid ?? uid;
  }

  void _markZikrDataUnavailable() {
    if (!mounted || zikrData != null) return;
    setState(() {
      _didFailToLoadZikrData = true;
    });
  }

  /// The title shown in the app bar and used for a new reminder's default
  /// text — in the app language when it has been translated, the English
  /// title otherwise.
  String _currentDisplayTitle() =>
      ZikrTranslations.instance.titleFor(widget.item.uid) ?? _englishTitle();

  /// The zikr's English title — the saved zikr's own title, falling back to
  /// what the caller opened this page with. What gets stored and reported,
  /// so a bookmark or correction names the zikr the same way whatever
  /// language it was made in.
  String _englishTitle() {
    // Showing only some of its content's tabs, the content file's title -
    // the whole compilation's - is not what this page is.
    if (_requestedTabs != null && widget.item.title.trim().isNotEmpty) {
      return widget.item.title;
    }
    final savedTitle = zikrData?['title']?.toString().trim() ?? '';
    return savedTitle.isNotEmpty ? savedTitle : widget.item.title;
  }

  /// The merits note, in the reader's translation language. Outside English
  /// an untranslated note is not shown at all (nor is the button for it):
  /// someone reading in Urdu should not be handed English. A zikr French
  /// has no translation of at all is read in English, its note included (see
  /// ZikrTranslations.readsInEnglish).
  String _merits() {
    final translated = _translation?.merits?.trim();
    if (translated != null && translated.isNotEmpty) return translated;
    if (!ZikrTranslations.instance.readsInEnglish(_translation)) return '';
    return zikrData?['merits']?.toString().trim() ?? '';
  }

  Future<void> _openReminderForm() async {
    unawaited(
      AnalyticsService.feature(
        'zikr_reminder_entry_point_opened',
        label: 'Set Reminder opened from a zikr',
        parameters: {'zikr_uid': _bookmarkUid},
      ),
    );
    await pushPageRoute(
      context,
      ZikrReminderFormPage(
        initialZikrUid: _bookmarkUid,
        initialTitle: _currentDisplayTitle(),
      ),
    );
  }

  void _showMeritsSheet() {
    final merits = _merits();
    final meritsDirection = _translation?.merits?.trim().isNotEmpty == true
        ? _translation!.language.textDirection
        : TextDirection.ltr;
    if (merits.isEmpty) return;

    // The revamp's sheet on a phone, a centred dialog from tablet width up.
    showRevampSheet<void>(
      context,
      title: context.l10n.zikrMerits,
      builder: (context) {
        final colors = ShiaColors.of(context);
        final style = ShiaText.body.copyWith(height: 1.45, color: colors.text);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SelectableText.rich(
            textDirection: meritsDirection,
            buildZikrTextSpanWithLinks(
              rawLine: merits,
              baseStyle: style,
              linkStyle: style.copyWith(
                color: colors.accent,
                decoration: TextDecoration.underline,
              ),
              onLinkTap: (href) => _handleZikrLinkTap(href),
            ),
          ),
        );
      },
    );
  }

  /// The tabs this page shows: all of its content's, or the ones it stands
  /// for (see [_shownTabs]).
  List<String> _buildVisibleTabContents() {
    final allTabs = _allTabContents();
    final shown = _shownTabs(allTabs);
    return shown == null ? allTabs : shownZikrTabContents(allTabs, shown);
  }

  /// Every tab of the content file, as the reader would show it whole.
  List<String> _allTabContents() {
    final primary = zikrData?['data']?.toString() ?? '';
    final rawTabs = zikrData?['tabs'];
    final extraTabs = rawTabs is List
        ? rawTabs.map((tab) => tab?.toString() ?? '')
        : const <String>[];

    return buildVisibleZikrTabContents(primary: primary, extraTabs: extraTabs);
  }

  /// Which of [allTabs] this page shows, or null for all of them.
  List<int>? _shownTabs(List<String> allTabs) =>
      effectiveShownZikrTabs(_requestedTabs, allTabs.length);

  /// This zikr in the reader's translation language, numbered over the tabs
  /// this page shows - see [translationForShownZikrTabs].
  ZikrDocumentTranslation? get _translation {
    final translation = _documentTranslation;
    if (translation == null || _requestedTabs == null) return translation;
    if (!identical(translation, _shownTabsTranslationSource) ||
        !identical(zikrData, _shownTabsTranslationData)) {
      final allTabs = _allTabContents();
      final shown = _shownTabs(allTabs);
      _shownTabsTranslationSource = translation;
      _shownTabsTranslationData = zikrData;
      _shownTabsTranslation = shown == null
          ? translation
          : translationForShownZikrTabs(translation, allTabs, shown);
    }
    return _shownTabsTranslation;
  }

  int _clampedSelectedTabIndex(List<String> tabContents) {
    if (tabContents.isEmpty) return 0;
    return _selectedZikrTabIndex.clamp(0, tabContents.length - 1);
  }

  /// Where each tab's segments start - see
  /// [ZikrContentParser.segmentOffsets]. Only a translation needs them, so in
  /// English there is nothing to work out.
  List<int> _segmentOffsetsFor(List<String> tabContents) =>
      ZikrTranslations.instance.isEnglish
      ? const []
      : ZikrContentParser.segmentOffsets(tabContents);

  String _tabHeaderForContent(
    String content,
    int index,
    List<int> segmentOffsets,
  ) {
    final translations = ZikrTranslations.instance;
    final header = ZikrContentParser.localizedTabHeader(
      content,
      index,
      offsets: segmentOffsets,
      language: translations.language,
      translation: _translation,
    );
    if (header != null) {
      return ZikrContentParser.parseLineSegments(header)
          .map((segment) => segment.text)
          .join()
          .trim();
    }
    return context.l10n.zikrPartNumber(index + 1);
  }

  /// Copy, for a surah in QuranWBW's script: its pause marks and medallions
  /// are private-use glyphs that paste as boxes anywhere but the reader.
  void _copyQuranWbwSelection(SelectableRegionState selectableRegionState) {
    final text = (_lastSelectedText ?? '')
        .split('\n')
        .map(indoPakPlainText)
        .join('\n');
    unawaited(Clipboard.setData(ClipboardData(text: text)));
    selectableRegionState.hideToolbar();
  }

  Future<void> _shareZikrText({
    required String title,
    required String deepLink,
    required Rect sharePositionOrigin,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        text: '$title\n$deepLink',
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    _recordShareResult(result, 'zikr');
  }

  /// Only a share that actually went somewhere counts as a positive action -
  /// backing out of the share sheet says nothing about the app.
  void _recordShareResult(ShareResult result, String what) {
    if (result.status != ShareResultStatus.success) return;
    RatingPromptService.recordPositiveAction('share_$what');
  }

  Future<void> _shareCurrentZikr() async {
    if (_isSharingZikr) return;

    final title = _currentDisplayTitle();
    final deepLink = buildZikrDeepLinkUrl(
      uid: widget.item.uid,
      slug: _currentShareSlug(),
      tabIndex: _linkTabIndex(),
    );
    final sharePositionOrigin = Rect.fromLTWH(
      MediaQuery.of(context).size.width / 2,
      0,
      2,
      2,
    );

    setState(() {
      _isSharingZikr = true;
    });

    try {
      if (!ReadingSwitch.shareAsImage.value) {
        await _shareZikrText(
          title: title,
          deepLink: deepLink,
          sharePositionOrigin: sharePositionOrigin,
        );
        return;
      }

      final tabContents = _buildVisibleTabContents();
      final selectedIndex = _clampedSelectedTabIndex(tabContents);
      final selectedContent = tabContents.isEmpty
          ? ''
          : tabContents[selectedIndex];
      if (selectedContent.trim().isEmpty) {
        await _shareZikrText(
          title: title,
          deepLink: deepLink,
          sharePositionOrigin: sharePositionOrigin,
        );
        return;
      }

      final showTabHeaders = tabContents.length > 1;
      final segmentOffsets = _segmentOffsetsFor(tabContents);
      final imageBytes = await buildZikrShareImage(
        ZikrShareImageRequest(
          title: title,
          tabTitle: showTabHeaders
              ? _tabHeaderForContent(
                  selectedContent,
                  selectedIndex,
                  segmentOffsets,
                )
              : '',
          content: selectedContent,
          hideHeaderLine: showTabHeaders,
          colorScheme: Theme.of(context).colorScheme,
          arabicFontFamily: arabicFontFamilyOf(zikrData),
          language: ZikrTranslations.instance.language,
          translation: _translation,
          firstSegment: selectedIndex < segmentOffsets.length
              ? segmentOffsets[selectedIndex] + (showTabHeaders ? 1 : 0)
              : 0,
          titleDirection:
              ZikrTranslations.instance.titleFor(widget.item.uid) == null
              ? TextDirection.ltr
              : ZikrTranslations.instance.titleLanguage.textDirection,
        ),
      );
      if (imageBytes == null) {
        await _shareZikrText(
          title: title,
          deepLink: deepLink,
          sharePositionOrigin: sharePositionOrigin,
        );
        return;
      }

      final result = await SharePlus.instance.share(
        ShareParams(
          title: title,
          subject: title,
          text: '$title\n$deepLink',
          files: [
            XFile.fromData(
              imageBytes,
              mimeType: 'image/png',
              name: 'shia-companion-zikr.png',
            ),
          ],
          fileNameOverrides: const ['shia-companion-zikr.png'],
          downloadFallbackEnabled: false,
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
      _recordShareResult(result, 'zikr');
    } catch (error) {
      debugPrint('Error sharing zikr image: $error');
      await _shareZikrText(
        title: title,
        deepLink: deepLink,
        sharePositionOrigin: sharePositionOrigin,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSharingZikr = false;
        });
      }
    }
  }

  void _handleContentScrollPositionChanged(ZikrContentScrollPosition position) {
    final tabIndex = position.tabIndex;
    final previousScrollOffset = _currentTabScrollOffsets[tabIndex];
    _currentTabScrollOffsets[tabIndex] = position.scrollOffset;
    _currentTabMaxScrollExtents[tabIndex] = position.maxScrollExtent;
    final lineIndex = position.bookmarkLineIndex ?? position.lineIndex;
    if (lineIndex != null) {
      _currentTabTopLineIndexes[tabIndex] = lineIndex;
    }

    // Measured by words - see [zikrContentFractionAbove]. A report without
    // that measure comes from a list not laid out yet, and judging it by
    // pixels instead counted a list with no scroll extent as fully read; one
    // such report would stick, since the seen share only grows, and say
    // "Completed" a few seconds later wherever the reader had got to. The
    // next report, a frame later, is measured.
    final seen = position.seenFraction;
    final progress = position.progressFraction;
    if (seen == null || progress == null) {
      _updateReadingProgress();
      return;
    }
    if (seen > (_tabSeenFractions[tabIndex] ?? 0)) {
      _tabSeenFractions[tabIndex] = seen;
      _maybeRecordCompletion();
    }

    _currentTabScrollFractions[tabIndex] = zikrSmoothedTabFraction(
      rawFraction: progress,
      scrollOffset: position.scrollOffset,
      previousScrollOffset: previousScrollOffset,
      previousDisplayedFraction: _currentTabScrollFractions[tabIndex],
    );
    _updateReadingProgress();
  }

  /// Gives a bookmark saved before line indexes existed the line it turns out
  /// to sit on, measured once its offset has been restored, and rewrites it
  /// so the marker no longer depends on the offset surviving a relayout.
  void _handleBookmarkLineResolved(int lineIndex) {
    final bookmark = _savedBookmark;
    if (bookmark == null || bookmark.lineIndex != null) return;

    final upgraded = bookmark.copyWith(lineIndex: lineIndex);
    setState(() {
      _savedBookmark = upgraded;
    });
    // A surah's bookmark has already been retired - writing it back would
    // bring it back on the next visit.
    if (_isQuran) return;
    unawaited(ZikrBookmarksManager.instance.save(upgraded));
  }

  /// Recomputes the reading estimate only when the rendered text changed, since
  /// this runs on every rebuild of the page.
  void _refreshReadingStats(
    List<String> tabContents, {
    required bool hideHeaderLine,
  }) {
    final signature = '$hideHeaderLine|${tabContents.join('\n')}';
    if (signature == _readingStatsSignature) return;

    _readingStatsSignature = signature;
    _readingStats = analyzeZikrReadingStats(
      tabContents,
      hideHeaderLine: hideHeaderLine,
    );
    _verseWords = _isQuran && tabContents.isNotEmpty
        ? quranVerseWordCounts(
            tabContents.first,
            surah: widget.portion == null ? _surahNumber : null,
            index: widget.portion?.index,
          )
        : const {};
    // This runs from build, so the notifier is written once the frame is done.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateReadingProgress();
    });
  }

  void _updateReadingProgress() {
    _readingProgress.value = _computeReadingProgress();
    final offset = _currentTabScrollOffsets[_selectedZikrTabIndex];
    final maxExtent = _currentTabMaxScrollExtents[_selectedZikrTabIndex];
    _canScroll.value = maxExtent == null || maxExtent > 0;
    _bottomFadeOpacity.value = offset == null || maxExtent == null
        ? 1.0
        : zikrBottomFadeOpacity(
            scrollOffset: offset,
            maxScrollExtent: maxExtent,
          );
  }

  /// Progress through the open tab alone.
  ///
  /// Not through the whole zikr: a multi-tab zikr is usually alternatives
  /// (forms of a ziyarah, one taqeeb per prayer) or independent steps, so
  /// counting every tab before this one as read put someone opening the
  /// fourth form of a ziyarah at 75% before they had read a word, and left
  /// someone who had recited the first form at 25% - never "Completed" -
  /// although [_maybeRecordCompletion] had counted it as recited.
  double _computeReadingProgress() {
    final tabCount = _readingStats.tabs.length;
    if (tabCount == 0) return 0;

    final tabIndex = _selectedZikrTabIndex.clamp(0, tabCount - 1);
    // An unmeasured tab has not been laid out yet, so nothing is read.
    return _currentTabMaxScrollExtents.containsKey(tabIndex)
        ? (_currentTabScrollFractions[tabIndex] ?? 0.0)
        : 0.0;
  }

  /// Moves the bookmark to [lineIndex] of the tab it is already in, after
  /// the reader dragged its "Bookmarked" label there.
  Future<void> _handleBookmarkMoved(int lineIndex) async {
    final existing = _savedBookmark;
    if (existing == null || existing.lineIndex == lineIndex) return;

    final moved = existing.movedTo(
      lineIndex: lineIndex,
      updatedAt: DateTime.now().toUtc(),
    );
    setState(() {
      _savedBookmark = moved;
    });
    await ZikrBookmarksManager.instance.save(moved);
    unawaited(ZikrBookmarkStore.instance.markMoveHintSeen());
    unawaited(
      AnalyticsService.feature(
        'zikr_bookmark_moved',
        label: 'Bookmark moved',
        parameters: {'zikr_uid': _bookmarkUid},
      ),
    );
  }

  /// Tells the reader, the first time they save a bookmark, that its label
  /// can be dragged to move it - and never again after that.
  ///
  /// Held back, without using up the one showing, in Arabic-only paragraph
  /// view: the marker there is an icon inside the text with no handle to
  /// drag, so the tip would point at nothing.
  Future<void> _showBookmarkMoveHintOnce() async {
    if (isArabicOnlyReadingView) return;
    if (!await ZikrBookmarkStore.instance.claimMoveHint()) return;
    if (!mounted) return;
    final color = ShiaColors.of(context).accent;
    // The drag-handle icon sits mid-sentence, wherever a translation puts it.
    const iconMarker = '\u0000';
    final hint = context.l10n
        .zikrBookmarkMoveHint(iconMarker)
        .split(iconMarker);
    showToastContent(
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: hint.first),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.drag_indicator, size: 18, color: color),
            ),
            if (hint.length > 1) TextSpan(text: hint.sublist(1).join()),
          ],
        ),
      ),
      duration: const Duration(seconds: 6),
    );
  }

  Future<void> _toggleBookmark({
    required String pageTitle,
    required List<String> tabContents,
    required int selectedTabIndex,
  }) async {
    final existingBookmark = _savedBookmark;
    if (existingBookmark != null) {
      await ZikrBookmarksManager.instance.remove(_bookmarkUid);
      if (!mounted) return;
      setState(() {
        _savedBookmark = null;
      });
      unawaited(
        AnalyticsService.feature(
          'zikr_bookmark_removed',
          label: 'Bookmark removed',
        ),
      );
      return;
    }

    final selectedContent = tabContents.isEmpty
        ? ''
        : tabContents[selectedTabIndex];
    final bookmark = ZikrBookmark(
      uid: _bookmarkUid,
      title: pageTitle,
      tabIndex: selectedTabIndex,
      tabTitle: tabContents.length > 1
          ? _tabHeaderForContent(
              selectedContent,
              selectedTabIndex,
              _segmentOffsetsFor(tabContents),
            )
          : null,
      scrollOffset: _currentTabScrollOffsets[selectedTabIndex] ?? 0,
      lineIndex: _currentTabTopLineIndexes[selectedTabIndex],
      updatedAt: DateTime.now().toUtc(),
    );

    await ZikrBookmarksManager.instance.save(bookmark);
    if (!mounted) return;
    setState(() {
      _savedBookmark = bookmark;
    });
    RatingPromptService.recordPositiveAction('bookmark');
    await _showBookmarkMoveHintOnce();
    unawaited(
      AnalyticsService.feature(
        'zikr_bookmark_saved',
        label: 'Bookmark saved',
        parameters: {'zikr_uid': _bookmarkUid},
      ),
    );
  }

  String? _lookupInternalItemUid(String segment) {
    if (segment.isEmpty) return null;

    if (items.containsKey(segment)) {
      return segment;
    }

    final mappedUid = slugToItemUid[segment];
    if (mappedUid != null) {
      return mappedUid;
    }

    return null;
  }

  Future<void> _handleZikrLinkTap(String href) async {
    if (href.trim().isEmpty) return;

    final target = extractZikrLinkTarget(href);
    final internalUid = target == null
        ? null
        : _lookupInternalItemUid(target.segments.first);
    if (internalUid != null) {
      final title = items[internalUid]?.toString() ?? internalUid;
      await pushPageRoute(
        context,
        ZikrPage(
          UidTitleData(internalUid, title),
          source: ZikrOpenSource.zikrLink,
          initialTab: zikrDeepLinkTab(target!),
        ),
      );
      return;
    }

    var uri = Uri.tryParse(href);
    if (uri == null) return;
    if (!uri.hasScheme) {
      uri = Uri.parse('https://$href');
    }

    await launchExternalUri(uri);
  }

  @override
  void didPush() {
    _isCurrentRoute = true;
    _syncWakelock();
    // Opened by the capsule to play this surah's recording.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _handleRecordingRequest(),
    );
    _previousBrowserUri ??= widget.returnBrowserUri ?? Uri.base;
    _scheduleCurrentWebRouteSync();
  }

  @override
  void didPopNext() {
    _isCurrentRoute = true;
    _syncWakelock();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _handleRecordingRequest(),
    );
    // Covers Focus mode being flipped from the global settings page while
    // this route sat underneath it - refreshState only runs from this
    // page's own drawer.
    _applyFocusModePreference();
    _scheduleCurrentWebRouteSync(replace: true);
  }

  @override
  void didPushNext() {
    _isCurrentRoute = false;
    // Comes back paused rather than already somewhere further down.
    _autoScroll.pause();
    // The selection toolbar lives in the enclosing Overlay, so it would
    // otherwise float over the route that just covered this one.
    _clearTextSelection();
    _syncWakelock();
  }

  @override
  void didPop() {
    _isCurrentRoute = false;
    _syncWakelock();
    final previousBrowserUri = _previousBrowserUri;
    if (previousBrowserUri != null && _circle == null) {
      syncWebRouteUri(previousBrowserUri, replace: true);
    }
  }

  /// Asks for an optional note, then files a mistake report quoting whatever
  /// the reader had selected when they tapped context.l10n.zikrSuggestCorrection in the
  /// selection toolbar - the same place Copy and Select All live, so
  /// flagging a typo needs nothing more than the press-and-hold a reader
  /// already reaches for to copy the text in the first place.
  Future<void> _reportZikrMistake() async {
    final selection = _lastSelectedText?.trim() ?? '';
    final note = await _promptForMistakeNote(selection);
    if (note == null || !mounted) return; // Cancelled.

    unawaited(
      AnalyticsService.feature(
        'zikr_mistake_reported',
        label: 'Correction suggested',
        parameters: {'zikr_uid': widget.item.getFirstUId()},
      ),
    );

    final submitted = await MistakeReportService.submit(
      zikrUid: widget.item.getFirstUId(),
      zikrTitle: _englishTitle(),
      selectedText: selection,
      note: note,
    );

    if (!mounted) return;
    showToast(
      submitted ? context.l10n.zikrReportThanks : context.l10n.zikrReportFailed,
    );
  }

  /// The dialog itself: shows what was selected, if anything, and a box for
  /// an optional note on what's actually wrong with it. Returns the note
  /// text on Submit (empty string counts as "no note"), or null on Cancel -
  /// distinct from an empty note, which is what tells [_reportZikrMistake]
  /// whether to file the report at all.
  Future<String?> _promptForMistakeNote(String selection) {
    final noteController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.zikrSuggestCorrection),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selection.isNotEmpty) ...[
                Text(
                  context.l10n.zikrSelectedText,
                  style: Theme.of(dialogContext).textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(dialogContext)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    selection,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: noteController,
                autofocus: true,
                maxLength: 500,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.zikrCorrectionHint,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          // With nothing selected and no note there is nothing for an admin
          // to act on, so Submit waits for one or the other.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: noteController,
            builder: (_, value, __) => FilledButton(
              onPressed: selection.isEmpty && value.text.trim().isEmpty
                  ? null
                  : () =>
                        Navigator.of(dialogContext)
                            .pop(noteController.text.trim()),
              child: Text(context.l10n.commonSubmit),
            ),
          ),
        ],
      ),
    );
  }

  void _shareFromActionBar() {
    if (_isSharingZikr) return;
    unawaited(
      AnalyticsService.feature(
        'zikr_shared',
        label: 'Zikr shared',
        parameters: {'zikr_uid': widget.item.getFirstUId()},
      ),
    );
    _shareCurrentZikr();
  }

  /// The top bar, sliding up as one with the rest of the reading chrome
  /// whenever [_chromeVisible] hides it. Like every other bar it floats over
  /// the reading list, so hiding it only uncovers text.
  ///
  /// The status bar band stays put on the reader's ground, so the system
  /// icons never end up over the reading text; the bar slides up beneath it.
  Widget _buildTopChrome(Widget bar) {
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    const slideExtent = ReaderTopBar.barHeight;
    return ValueListenableBuilder<bool>(
      valueListenable: _chromeVisible,
      builder: (context, visible, child) => TweenAnimationBuilder<double>(
        tween: Tween(end: visible ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, shown, _) => SizedBox(
          height: statusBarHeight + slideExtent,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: statusBarHeight - slideExtent * (1 - shown),
                // Fully hidden, the bar must not take taps meant for the
                // text now showing where it was.
                child: IgnorePointer(ignoring: shown == 0, child: child),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: statusBarHeight,
                child: const ReaderGlassBand(child: SizedBox.expand()),
              ),
            ],
          ),
        ),
      ),
      child: bar,
    );
  }

  /// What the top bar's sub-line says: how far through a zikr or surah the
  /// reader is ("12% read" - before they start, how long it takes), led on a
  /// multi-part zikr by which part is open ("Part 3 of 4 · 12% read"). The
  /// progress is the open part's, like the line under the part chips.
  ///
  /// Quran opened from a Khatm's card is led by the Khatm it counts for
  /// ("Khatm: Family · 12% read"): which Khatm a reading goes to depends on
  /// where it was opened from, so the reader says so rather than leaving
  /// it to be remembered. Without it, the reading is everyday reading.
  Widget _buildSubtitle({
    required int tabCount,
    required int selectedTabIndex,
    required String readingTimeLabel,
  }) {
    final l10n = context.l10n;
    final part = tabCount > 1
        ? l10n.readerPartOf(selectedTabIndex + 1, tabCount)
        : null;
    final label = widget.recitationLabel;
    final khatm = _isQuran && label != null && label != unlabeledRecitationLabel
        ? l10n.readerKhatmFor(recitationTrackName(label, l10n))
        : null;
    final lead = [?_circle?.circle?.name, ?khatm, ?part].join(' · ');
    return ValueListenableBuilder<double>(
      valueListenable: _readingProgress,
      builder: (context, progress, _) {
        final String status;
        if (_completedTabs.contains(selectedTabIndex)) {
          status = l10n.zikrProgressCompleted;
        } else {
          final percent = (progress.clamp(0.0, 1.0) * 100).floor();
          status = percent == 0
              ? readingTimeLabel
              : l10n.readerPercentRead(percent);
        }
        if (lead.isEmpty) return Text(status);
        return Text('$lead · $status');
      },
    );
  }

  /// What the top bar's heart keeps on web: the zikr or surah as the lists
  /// name it. None for a juz, which is not one entry of any list.
  UniversalData? get _favoriteData {
    if (widget.portion != null) return null;
    return UniversalData(widget.item.uid, widget.item.title, 0);
  }

  /// The top bar's round action on the right: the reminder bell, which
  /// replaced the heart there (favourites are still kept from the lists'
  /// own hearts) and is the reader's one way to set a reminder.
  ///
  /// The heart on web: ZikrReminderService.rescheduleAll() no-ops under
  /// kIsWeb (flutter_local_notifications has no web target), so a reminder
  /// set there would silently never fire. Settings hides its whole "Zikr
  /// Reminders" entry point on web for the same reason.
  /// The top bar's actions: Sections, on a part with headings, ahead of
  /// [_buildPrimaryTopBarAction].
  ///
  /// From tablet width up there is room for the slideshow's own button too,
  /// on the screens it is mostly for; a phone starts it from the Text sheet.
  Widget _buildTopBarAction(BuildContext context) {
    // A circle's own actions are in its bar.
    if (_circle != null) return const SizedBox(width: 44);
    final primary = _buildPrimaryTopBarAction(context);
    final showSlideshow =
        ScreenClass.of(context).atLeastTablet && _canStartSlideshow;
    return ListenableBuilder(
      listenable: _sections,
      builder: (context, _) {
        final actions = [
          if (_sections.sections.isNotEmpty)
            RoundIconButton(
              label: context.l10n.zikrSections,
              icon: OutlineIcon(
                OutlineGlyph.lines,
                size: 20,
                color: ShiaColors.of(context).accent,
              ),
              onPressed: () => unawaited(_openSectionsSheet()),
            ),
          if (showSlideshow)
            RoundIconButton(
              label: context.l10n.slideshowTitle,
              icon: OutlineIcon(
                OutlineGlyph.slideshow,
                size: 22,
                color: ShiaColors.of(context).accent,
              ),
              onPressed: () => unawaited(_startSlideshow()),
            ),
          ?primary,
        ];
        if (actions.isEmpty) return const SizedBox(width: 44);
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: actions,
        );
      },
    );
  }

  /// Lists the open part's headings, the one being read ticked, and scrolls
  /// to the one picked.
  Future<void> _openSectionsSheet() async {
    final sections = _sections.sections;
    if (sections.isEmpty) return;
    final tabIndex = _clampedSelectedTabIndex(_buildVisibleTabContents());
    final current = zikrSectionAt(
      sections,
      _currentTabTopLineIndexes[tabIndex],
    );
    final picked = await showChoiceSheet<int>(
      context,
      title: context.l10n.zikrSections,
      choices: [
        for (final section in sections)
          Choice(section.lineIndex, section.label),
      ],
      current: current?.lineIndex ?? -1,
      revealCurrent: true,
    );
    if (picked == null || !mounted) return;
    await _sections.jumpTo(picked);
  }

  Widget? _buildPrimaryTopBarAction(BuildContext context) {
    if (kIsWeb) {
      final favorite = _favoriteData;
      return favorite == null
          ? null
          : FavoriteHeartButton(
              favorite: favorite,
              source: FavoriteSource.reader,
              round: true,
            );
    }
    return RoundIconButton(
      label: context.l10n.readerSetReminder,
      icon: OutlineIcon(
        OutlineGlyph.bell,
        size: 20,
        color: ShiaColors.of(context).accent,
      ),
      onPressed: () => unawaited(_openReminderForm()),
    );
  }

  /// The Text & reading sheet.
  void _openTextSheet() {
    unawaited(
      AnalyticsService.feature(
        'zikr_text_opened',
        label: 'Text & reading sheet opened',
        parameters: {'zikr_uid': widget.item.uid.split('|').last.trim()},
      ),
    );
    _untranslated.value = _untranslatedZikr;
    unawaited(
      showReaderTextSheet(
        context,
        onChanged: refreshState,
        // The circle moves the page.
        onStartAutoScroll: _circle == null ? _startAutoScroll : null,
        onStartSlideshow: _canStartSlideshow && _circle == null
            ? () => unawaited(_startSlideshow())
            : null,
        untranslated: _untranslated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMerits = _merits().isNotEmpty;
    final tabContents = _buildVisibleTabContents();
    final pageTitle = _currentDisplayTitle();
    final hasAnyContent = tabContents.any(
      (content) => content.trim().isNotEmpty,
    );
    final selectedTabIndex = _clampedSelectedTabIndex(tabContents);
    _refreshReadingStats(tabContents, hideHeaderLine: tabContents.length > 1);
    final audioTracks = widget.portion != null
        ? const <ZikrAudioTrack>[]
        : ZikrAudioIndex.instance.tracksFor(_contentUid);
    final showActionBar = zikrData != null;
    final hasTabs = tabContents.length > 1;
    // Independent of showActionBar - a zikr with no estimable reading time
    // (still loading) can lack one while the other still applies.
    final showProgressBar = _readingStats.hasContent;
    // The open tab's time, like the progress beside it - see
    // [_computeReadingProgress].
    final readingTimeLabel = zikrReadingTimeLabel(
      _readingStats.tabs.length > 1 &&
              selectedTabIndex < _readingStats.tabs.length
          ? _readingStats.tabs[selectedTabIndex].duration
          : _readingStats.duration,
    );
    final colors = ShiaColors.of(context);
    final mediaPadding = MediaQuery.paddingOf(context);
    final statusBarHeight = mediaPadding.top;
    final bottomOffset = floatingBottomOffset(context);
    // How far the chrome reaches in from each edge while it is showing.
    final topChromeExtent = statusBarHeight + ReaderTopBar.barHeight;
    final bottomChromeExtent = showActionBar
        ? bottomOffset + ZikrActionBar.barHeight
        : mediaPadding.bottom;

    return SelectionArea(
      focusNode: _selectionFocusNode,
      onSelectionChanged: (content) => _lastSelectedText = content?.plainText,
      contextMenuBuilder: (context, selectableRegionState) {
        final suggestCorrection = ContextMenuButtonItem(
          label: context.l10n.zikrSuggestCorrection,
          onPressed: () {
            selectableRegionState.hideToolbar();
            unawaited(_reportZikrMistake());
          },
        );
        final buttonItems = <ContextMenuButtonItem>[
          for (final item in selectableRegionState.contextMenuButtonItems)
            if (item.type == ContextMenuButtonType.copy &&
                arabicFontFamilyOf(zikrData) == quranWbwFontFamily)
              item.copyWith(
                onPressed: () => _copyQuranWbwSelection(selectableRegionState),
              )
            else
              item,
        ];
        // Right after Copy, not last: Android's toolbar fits only a few
        // items and puts the rest behind its overflow button, where Suggest
        // a correction was hidden under Select all, Share and the rest.
        final copyIndex = buttonItems.indexWhere(
          (item) => item.type == ContextMenuButtonType.copy,
        );
        buttonItems.insert(copyIndex + 1, suggestCorrection);
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: selectableRegionState.contextMenuAnchors,
          buttonItems: buttonItems,
        );
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: colors.readerGround,
        body: Listener(
          // Covers the whole reading area, not just either bar: after the
          // idle timeout has hidden the chrome, the reader should not have to
          // hunt for exactly where to tap to get it back.
          //
          // On the finished tap, not on pointer-down: a scroll starts with a
          // pointer-down too, so revealing there flashed both bars onto the
          // screen at the start of every single scroll gesture, for the
          // scroll itself to slide them straight back out.
          onPointerDown: _handleChromePointerDown,
          onPointerMove: _handleChromePointerMove,
          onPointerCancel: _handleChromePointerCancel,
          onPointerUp: (_) {
            if (_consumeChromeTap()) _revealChrome();
          },
          behavior: HitTestBehavior.translucent,
          child: NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child: Stack(
              children: [
                // The reading list runs the full height of the screen, and
                // every bar - app bar, progress strip, action bar, tab strip -
                // floats over it. What keeps the text clear of them is
                // scrolling padding inside the list, not a fixed inset
                // around it, so showing or hiding the chrome only covers or
                // uncovers text at the edges and never relays the list out:
                // the line being read stays exactly where it is.
                Positioned.fill(
                  child: zikrData == null
                      ? Padding(
                          padding: EdgeInsets.only(top: topChromeExtent),
                          child: Center(
                            child: _didFailToLoadZikrData
                                ? Text(context.l10n.zikrUnableToOpen)
                                : const CircularProgressIndicator(),
                          ),
                        )
                      : !hasAnyContent
                      ? Padding(
                          padding: EdgeInsets.only(top: topChromeExtent),
                          child: Center(
                            child: Text(context.l10n.zikrComingSoon),
                          ),
                        )
                      : _withQuranSwipe(
                          hasTabs: tabContents.length > 1,
                          child: ResponsiveContent(
                            maxWidth: readerColumnWidth(context),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: ZikrContentViewerWidget(
                              translation: _translation,
                              autoScroll: _autoScroll,
                              sections: _sections,
                              tabContents: tabContents,
                              selectedTabIndex: selectedTabIndex,
                              onTabChanged: (index) {
                                // A swiped tab change is already
                                // covered by the scroll handler; this
                                // is the tab header being tapped,
                                // which animates the pager without
                                // ever reporting a user scroll.
                                _clearTextSelection();
                                _startTabDwell(index);
                                setState(() {
                                  _selectedZikrTabIndex = index;
                                });
                                _scheduleCurrentWebRouteSync(replace: true);
                                _updateReadingProgress();
                                _maybeRecordCompletion();
                              },
                              hasMerits: hasMerits,
                              onShowMerits: _showMeritsSheet,
                              onLinkTap: _handleZikrLinkTap,
                              initialBookmarkTabIndex: _savedBookmark?.tabIndex,
                              initialBookmarkScrollOffset:
                                  _savedBookmark?.scrollOffset,
                              initialBookmarkLineIndex:
                                  _savedBookmark?.lineIndex,
                              savedVerses: _savedVerses,
                              notedVerses: _notedVerses,
                              onScrollPositionChanged:
                                  _handleContentScrollPositionChanged,
                              surahNumber: _surahNumber,
                              initialVerse: _initialVerse,
                              ayahIndex: widget.portion?.index,
                              onAyahPositionChanged: _handleAyahPositionChanged,
                              onAyahAction: _isQuran ? _showAyahActions : null,
                              playingVerse: _playingVerse,
                              returnToPlayingVerse:
                                  widget.circle?.returnToVerse,
                              arabicFontFamily: arabicFontFamilyOf(zikrData),
                              onBookmarkLineResolved:
                                  _handleBookmarkLineResolved,
                              onBookmarkMoved: _isQuran
                                  ? null
                                  : _handleBookmarkMoved,
                              footer: _buildQuranSequenceFooter(),
                              // The fade above the action bar clears
                              // as the text reaches its end (see
                              // [zikrBottomFadeOpacity]), so the last
                              // line needs no room beyond a gap.
                              listPadding: EdgeInsets.only(
                                top: topChromeExtent + 16,
                                bottom:
                                    bottomChromeExtent +
                                    _actionBarContentGap +
                                    (PlaylistAudioService.instance.visible.value
                                        ? NowPlayingCapsule.contentClearance
                                        : 0),
                              ),
                              tabStripTop: topChromeExtent,
                              collapsedTopInset: statusBarHeight,
                              chromeVisible: _chromeVisible,
                              tabStripFooter: hasTabs && showProgressBar
                                  ? ReaderProgressLine(
                                      progress: _readingProgress,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                ),
                // The counter keeps the area below the top bar as its frame,
                // as it had when an app bar of the same height sat above the
                // body, so a position saved before still means the same
                // place.
                Positioned(
                  left: 0,
                  right: 0,
                  top: topChromeExtent,
                  bottom: 0,
                  child: LayoutBuilder(
                    builder: (context, bodyConstraints) => Stack(
                      children: [
                        ValueListenableBuilder<bool>(
                          valueListenable: _showCounter,
                          builder: (context, visible, _) {
                            if (!visible) return const SizedBox.shrink();
                            return ValueListenableBuilder<Offset>(
                              valueListenable: _counterOffset,
                              builder: (context, offset, __) {
                                final bottomInset = _counterBottomInset(
                                  context,
                                  showActionBar,
                                );
                                final resolvedOffset = _resolveCounterOffset(
                                  bodyConstraints,
                                  offset,
                                  bottomInset: bottomInset,
                                );
                                return Positioned(
                                  left: resolvedOffset.dx,
                                  top: resolvedOffset.dy,
                                  child: SelectionContainer.disabled(
                                    child: GestureDetector(
                                      onPanUpdate: (details) =>
                                          _handleCounterDragUpdate(
                                            details,
                                            bodyConstraints,
                                            bottomInset: bottomInset,
                                          ),
                                      child: _buildCounterCard(),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (showActionBar)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _chromeVisible,
                      builder: (context, visible, child) => FloatingBottomSlot(
                        enabled: visible,
                        extent: bottomOffset + ZikrActionBar.barHeight,
                        child: AnimatedSlide(
                          // Slides out of frame rather than collapsing: the
                          // capsule floats over the reading area, so its
                          // size never affects the text's layout either way.
                          offset: visible ? Offset.zero : const Offset(0, 1),
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: child,
                        ),
                      ),
                      child: SizedBox(
                        height:
                            bottomOffset +
                            ZikrActionBar.barHeight +
                            _actionBarFadeExtent,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ValueListenableBuilder<double>(
                                valueListenable: _bottomFadeOpacity,
                                builder: (context, opacity, child) =>
                                    Opacity(opacity: opacity, child: child),
                                child: const BottomFade(readerGround: true),
                              ),
                            ),
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: bottomOffset,
                              child: ValueListenableBuilder<bool>(
                                valueListenable: _showCounter,
                                builder: (context, counterVisible, _) => ZikrActionBar(
                                  // Every verse of the Quran has its
                                  // recitation, so a juz has Listen too.
                                  hasAudio: audioTracks.isNotEmpty || _isQuran,
                                  // Reading Quran there is no place to mark:
                                  // a recitation track resumes on its own,
                                  // and keeping a verse is the per-verse
                                  // menu's job.
                                  showBookmark: !_isQuran,
                                  canBookmark: hasAnyContent,
                                  isBookmarked: _savedBookmark != null,
                                  canShare: !_isSharingZikr,
                                  isCounterVisible: counterVisible,
                                  onBookmark: () => _toggleBookmark(
                                    pageTitle: pageTitle,
                                    tabContents: tabContents,
                                    selectedTabIndex: selectedTabIndex,
                                  ),
                                  onShare: _shareFromActionBar,
                                  onListen: () => _listen(audioTracks),
                                  onListenLongPress:
                                      _isQuran && audioTracks.isNotEmpty
                                      ? () => unawaited(
                                          _chooseQuranReciter(audioTracks),
                                        )
                                      : null,
                                  onText: _openTextSheet,
                                  onCounter: _toggleCounterFromActionBar,
                                  // In Bookmark's place.
                                  canAutoScroll: _isQuran ? _canScroll : null,
                                  onAutoScroll: () =>
                                      _startAutoScroll(source: 'tools'),
                                  controls: _autoScroll.active
                                      ? ZikrAutoScrollControls(
                                          controller: _autoScroll,
                                        )
                                      : widget.circle?.buildBar(
                                          context,
                                          onText: _openTextSheet,
                                        ),
                                  player:
                                      _showAudioPlayer && audioTracks.isNotEmpty
                                      ? ZikrAudioPlayer(
                                          tracks: audioTracks,
                                          partTitle: hasTabs
                                              ? ZikrContentParser.tabHeaderLine(
                                                  tabContents[selectedTabIndex],
                                                )
                                              : null,
                                          zikrUid: widget.item.getUId(),
                                          zikrTitle: pageTitle,
                                          onClose: _closeAudioPlayer,
                                          onChooseReciter: _isQuran
                                              ? () => unawaited(
                                                  _chooseQuranReciter(
                                                    audioTracks,
                                                  ),
                                                )
                                              : null,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: _buildTopChrome(
                    ReaderTopBar(
                      title: pageTitle,
                      subtitle: zikrData == null
                          ? null
                          : _buildSubtitle(
                              tabCount: tabContents.length,
                              selectedTabIndex: selectedTabIndex,
                              readingTimeLabel: readingTimeLabel,
                            ),
                      trailing: _buildTopBarAction(context),
                      // With parts, the line runs under their chips instead.
                      progress: showProgressBar && !hasTabs
                          ? _readingProgress
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void refreshState() {
    // Reading settings - font, size, transliteration - relay every line of the
    // column out from under whatever was selected in it.
    _clearTextSelection();
    _syncWakelock();
    _applyFocusModePreference();
    setState(() {});
    unawaited(_reloadQuranScriptIfStale());
  }
}
