import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/services/library_progress_store.dart';
import 'package:shia_companion/services/library_service.dart';
import 'package:shia_companion/utils/deep_links.dart';
import 'package:shia_companion/utils/markdown_block.dart';
import 'package:shia_companion/utils/markdown_block_parser.dart';
import 'package:shia_companion/utils/reader_layout.dart';
import 'package:shia_companion/utils/reader_style.dart';
import 'package:shia_companion/utils/web_route_sync.dart';

import '../constants.dart';
import '../theme/shia_colors.dart';
import '../widgets/outline_icon.dart';
import '../widgets/page_chrome.dart';
import '../widgets/reader_content.dart';
import '../widgets/reader_top_bar.dart';
import '../widgets/responsive_content.dart';
import '../services/analytics_service.dart';
import '../services/library_audio_service.dart';
import '../services/playlist_audio_service.dart';
import '../widgets/now_playing_capsule.dart';
import '../l10n/l10n.dart';
import '../widgets/app_toast.dart';

class ChapterPage extends StatefulWidget {
  final String slug;
  final String title;
  final String? bookTitle;
  final String? bookSlug;
  final List<UidTitleData> chapters;
  final int chapterIndex;

  /// The block to open the chapter at (see [LibraryProgress.blockIndex]).
  final int initialBlockIndex;

  /// A text size to open at instead of the app's English size, for tests.
  /// The reader otherwise always follows the app's setting, so a book reads
  /// at the same size as a zikr, and changing it here changes it there too.
  final double? initialFontSize;

  const ChapterPage(
    this.slug,
    this.title, {
    this.bookTitle,
    this.bookSlug,
    this.chapters = const [],
    this.chapterIndex = -1,
    this.initialBlockIndex = 0,
    this.initialFontSize,
  });

  @override
  _ChapterPageState createState() => _ChapterPageState();
}

class _ChapterPageState extends State<ChapterPage>
    with WidgetsBindingObserver, RouteAware {
  static const double _minFontSize = 14;
  static const double _maxFontSize = 28;

  // A glance at a chapter (e.g. following a link and backing straight out)
  // shouldn't register as "reading" and surface a Continue Reading entry for
  // it. Progress is only persisted once the chapter has been actively open for
  // at least this long — short enough that anyone who actually started reading
  // gets their place back.
  static const Duration _minReadingDuration = Duration(seconds: 5);

  late Future<String> _chapterFuture;
  late String _slug;
  late String _title;
  late int _chapterIndex;

  double _readerFontSize = 18;
  bool _isSaved = false;
  bool _isSaving = false;
  bool _isSharing = false;
  bool _paginationReady = false;
  bool _isCurrentRoute = false;
  PageRoute? _pageRoute;
  Uri? _previousBrowserUri;

  /// The chapter's blocks, and the pages measured from the column they were
  /// laid out in. Both are replaced together whenever the chapter is measured
  /// again — at a new font size, or a new page size.
  List<MarkdownBlock> _blocks = const [];
  ReaderPagination? _pagination;

  /// The keys the measuring pass reads its geometry through. Non-null only
  /// while a measuring pass is in flight.
  GlobalKey? _measureColumnKey;
  List<GlobalKey> _measureBlockKeys = const [];

  /// The page size and system text size the current pages were measured at.
  /// Pages only hold for the layout they were cut from, so a change to either
  /// is a re-measure.
  ({Size size, TextScaler textScaler})? _measuredFor;
  PageController? _pageController;
  int _currentPageIndex = 0;
  int _savedBlockIndex = 0;
  double _pageHeight = 0;
  double _contentWidth = 400;

  /// Set while a neighbouring chapter is being opened, so a second swipe (or a
  /// button press) can't kick off a competing chapter change.
  bool _isChangingChapter = false;

  /// When we arrive in a chapter by paging *backwards* out of the next one, the
  /// reader should land on its last page rather than its first.
  bool _landOnLastPage = false;

  // Tap-to-turn. The page text is selectable, and SelectableText registers its
  // own tap recognizer — a descendant recognizer wins the gesture arena over an
  // ancestor GestureDetector, so taps landing on text would never reach one.
  // Listener sees raw pointer events regardless of the arena, so we recognise
  // the tap ourselves and leave selection untouched.
  static const double _tapTurnZoneFraction = 0.3;
  static const double _tapMoveSlop = 12;

  Offset? _pointerDownPosition;
  Duration? _pointerDownTimestamp;
  Duration? _lastTapTurnTimestamp;
  bool _hasTextSelection = false;

  /// Whether text was selected when the current tap started. Such a tap is the
  /// one that dismisses the selection, so it shouldn't also turn the page.
  bool _tapStartedWithSelection = false;

  final Stopwatch _activeReadingTime = Stopwatch();

  /// Whether the pages follow the voice while this book is read aloud: on
  /// until the reader pages somewhere else, back on when they return to it.
  bool _followVoice = true;

  /// Set while the page turns because the voice moved on, so the turn isn't
  /// taken for the reader paging away.
  bool _turningForVoice = false;

  /// Holds the keyboard for the reader, so the arrow keys turn pages on web and
  /// desktop instead of walking focus around the controls.
  final FocusNode _keyboardFocusNode = FocusNode(
    debugLabel: 'ChapterPage keyboard',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    trackScreen('Chapter Page');
    // Ranks books by chapters actually read, which is a truer signal than the
    // book list tap that ChapterListPage already records.
    unawaited(
      AnalyticsService.libraryView(
        bookUid: widget.bookSlug ?? widget.slug,
        bookTitle: widget.bookTitle ?? widget.title,
        chapterUid: widget.slug,
      ),
    );
    _readerFontSize = (widget.initialFontSize ?? englishFontSize).clamp(
      _minFontSize,
      _maxFontSize,
    );
    _slug = widget.slug;
    _title = widget.title;
    _chapterIndex = widget.chapterIndex;
    _savedBlockIndex = widget.initialBlockIndex;
    _chapterFuture = LibraryService.loadChapterMarkdown(_slug);
    _checkSaved();
    _activeReadingTime.start();
    LibraryAudioService.instance.position.addListener(_onVoiceMoved);
    if (_hasChapterList && widget.bookSlug != null) {
      LibraryAudioService.instance.warmUp();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    LibraryAudioService.instance.position.removeListener(_onVoiceMoved);
    if (_pageRoute != null) {
      routeObserver.unsubscribe(this);
    }
    _pageController?.dispose();
    _keyboardFocusNode.dispose();
    _saveProgress();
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

  String? get _chapterSlug {
    final segments = _slug.split('/');
    return segments.isNotEmpty ? segments.last : null;
  }

  String? get _bookSlug {
    final bookSlug = widget.bookSlug;
    if (bookSlug != null && bookSlug.trim().isNotEmpty) return bookSlug.trim();
    final separator = _slug.lastIndexOf('/');
    return separator > 0 ? _slug.substring(0, separator) : null;
  }

  /// Whether this chapter knows its siblings, i.e. whether reading can flow on
  /// past its edges.
  bool get _hasChapterList =>
      _chapterIndex >= 0 && _chapterIndex < widget.chapters.length;

  bool get _hasPreviousChapter => _hasChapterList && _chapterIndex > 0;

  bool get _hasNextChapter =>
      _hasChapterList && _chapterIndex < widget.chapters.length - 1;

  /// The PageView carries one extra leading page when a previous chapter
  /// exists, so swiping back off page one flows into it.
  int get _leadingSlotCount => _hasPreviousChapter ? 1 : 0;

  void _scheduleCurrentWebRouteSync({bool replace = false}) {
    final bookSlug = _bookSlug;
    final chapterSlug = _chapterSlug;
    if (bookSlug == null || chapterSlug == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isCurrentRoute) return;
      syncWebRoutePath(
        buildLibraryDeepLinkPath(bookSlug: bookSlug, chapterSlug: chapterSlug),
        replace: replace,
      );
    });
  }

  @override
  void didPush() {
    _isCurrentRoute = true;
    _previousBrowserUri ??= Uri.base;
    _scheduleCurrentWebRouteSync();
  }

  @override
  void didPopNext() {
    _isCurrentRoute = true;
    _scheduleCurrentWebRouteSync(replace: true);
  }

  @override
  void didPushNext() {
    _isCurrentRoute = false;
  }

  @override
  void didPop() {
    _isCurrentRoute = false;
    final previousBrowserUri = _previousBrowserUri;
    if (previousBrowserUri != null) {
      syncWebRouteUri(previousBrowserUri, replace: true);
    }
  }

  Future<void> _shareChapter() async {
    if (_isSharing) return;
    final bookSlug = _bookSlug;
    final chapterSlug = _chapterSlug;
    if (bookSlug == null || chapterSlug == null) {
      return;
    }

    setState(() => _isSharing = true);
    try {
      final deepLink = buildLibraryDeepLinkUrl(
        bookSlug: bookSlug,
        chapterSlug: chapterSlug,
      );
      await SharePlus.instance.share(ShareParams(text: '$_title\n$deepLink'));
      unawaited(
        AnalyticsService.feature(
          'library_shared',
          label: 'Library shared',
          parameters: {
            'book_uid': bookSlug,
            'chapter_uid': chapterSlug,
            'scope': 'chapter',
          },
        ),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_activeReadingTime.isRunning) _activeReadingTime.start();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        if (_activeReadingTime.isRunning) _activeReadingTime.stop();
        _saveProgress();
    }
  }

  Future<void> _checkSaved() async {
    final bookSlug = widget.bookSlug;
    if (bookSlug == null || bookSlug.trim().isEmpty) return;
    final saved = await LibraryService.isBookSaved(bookSlug);
    if (mounted) setState(() => _isSaved = saved);
  }

  Future<void> _toggleSave() async {
    final bookSlug = widget.bookSlug;
    if (bookSlug == null || bookSlug.trim().isEmpty || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      if (_isSaved) {
        await LibraryService.removeSavedBook(bookSlug);
        if (mounted) {
          showToast(context.l10n.libraryOfflineRemoved);
        }
      } else {
        final title = widget.bookTitle ?? _title;
        await LibraryService.saveBookForOffline(bookSlug, title);
        if (mounted) {
          showToast(context.l10n.librarySavedForOffline(title));
        }
      }
      await _checkSaved();
    } catch (e) {
      if (mounted) {
        showToast(context.l10n.librarySaveFailedShort('$e'));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _retry() {
    setState(() {
      _isChangingChapter = false;
      _chapterFuture = LibraryService.loadChapterMarkdown(_slug);
    });
  }

  /// The page that should be shown for the position we're restoring: the last
  /// page when paging backwards into a chapter, otherwise the page holding the
  /// block the reader last saw.
  int _resolveTargetPage(ReaderPagination pagination) {
    if (pagination.pageCount == 0) return 0;
    if (_landOnLastPage) return pagination.pageCount - 1;
    return pagination.pageForBlock(_savedBlockIndex);
  }

  int _blockIndexForPage(ReaderPagination pagination, int page) {
    if (page < 0 || page >= pagination.pageCount) return _savedBlockIndex;
    return pagination.pages[page].anchorBlock;
  }

  /// Throws the current pages away and lays the chapter out again, keeping the
  /// reader on the block they were on. Everything about a page — where it
  /// starts, where it ends — comes from a real layout at one font size and one
  /// page size, so a change to either can only be answered by measuring again.
  void _remeasure() {
    if (!_paginationReady) return;
    // The pages, and every Selectable in them, are gone by the end of this
    // frame.
    _clearTextSelection();
    final controller = _pageController;
    setState(() {
      _paginationReady = false;
      _pagination = null;
      _pageController = null;
      _measureColumnKey = null;
      _measureBlockKeys = const [];
      _measuredFor = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => controller?.dispose());
  }

  void _saveProgress() {
    if (_activeReadingTime.elapsed < _minReadingDuration) return;

    final bookSlug = widget.bookSlug;
    if (bookSlug == null || bookSlug.trim().isEmpty) return;

    final chapterSlug = _chapterSlug;
    if (chapterSlug == null || chapterSlug.isEmpty) return;

    // Until the chapter has been laid out there is no page to record, and
    // whatever was saved before - the place this chapter was opened at, or
    // the end of the chapter just paged out of - is still where the reader is.
    final pagination = _pagination;
    if (!_paginationReady || pagination == null || pagination.isEmpty) return;

    LibraryProgressStore.instance.save(
      LibraryProgress(
        bookSlug: bookSlug,
        bookTitle: widget.bookTitle ?? '',
        chapterSlug: chapterSlug,
        chapterTitle: _title,
        chapterIndex: _chapterIndex,
        pageIndex: _currentPageIndex.clamp(0, pagination.pageCount - 1),
        pageCount: pagination.pageCount,
        blockIndex: _savedBlockIndex,
        fontSize: _readerFontSize,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Warms the cache for the chapters either side of this one so paging across
  /// a chapter boundary is instant instead of hitting the network mid-swipe.
  void _prefetchAdjacentChapters() {
    final bookSlug = _bookSlug;
    if (bookSlug == null) return;

    if (_hasNextChapter) {
      LibraryService.prefetchChapterMarkdown(
        '$bookSlug/${widget.chapters[_chapterIndex + 1].uid}',
      );
    }
    if (_hasPreviousChapter) {
      LibraryService.prefetchChapterMarkdown(
        '$bookSlug/${widget.chapters[_chapterIndex - 1].uid}',
      );
    }
  }

  /// Continues reading into the chapter before or after this one, in place, so
  /// the book reads as one continuous flow and Back still returns to whatever
  /// opened the reader.
  void _openAdjacentChapter({required bool forward}) {
    if (!_turningForVoice && _voiceInBook != null) _followVoice = false;
    _switchChapter(
      _chapterIndex + (forward ? 1 : -1),
      landOnLastPage: !forward,
    );
  }

  /// Opens chapter [targetIndex] in place, at [blockIndex] or, with
  /// [landOnLastPage], at its end.
  void _switchChapter(
    int targetIndex, {
    bool landOnLastPage = false,
    int blockIndex = 0,
  }) {
    if (_isChangingChapter) return;
    if (targetIndex < 0 || targetIndex >= widget.chapters.length) return;

    final bookSlug = _bookSlug;
    if (bookSlug == null) return;

    _saveProgress();
    _clearTextSelection();

    final chapter = widget.chapters[targetIndex];
    final previousController = _pageController;

    setState(() {
      _isChangingChapter = true;
      _chapterIndex = targetIndex;
      _title = chapter.title;
      _slug = '$bookSlug/${chapter.uid}';
      _chapterFuture = LibraryService.loadChapterMarkdown(_slug);
      _pagination = null;
      _blocks = const [];
      _measureColumnKey = null;
      _measureBlockKeys = const [];
      _measuredFor = null;
      _paginationReady = false;
      _currentPageIndex = 0;
      _savedBlockIndex = blockIndex;
      _landOnLastPage = landOnLastPage;
      _pageController = null;
    });

    // The PageView is still mounted for this frame; disposing its controller
    // before it detaches would throw.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      previousController?.dispose();
    });

    _scheduleCurrentWebRouteSync(replace: true);
  }

  Widget _buildPagedReader(String chapterMarkdown) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _pageHeight = constraints.maxHeight;
        // The width the chapter is measured in has to be the width it is
        // rendered in, so both go through the same horizontal padding.
        _contentWidth = constraints.maxWidth - 32;

        // Reading the text scaler here is also what subscribes the reader to
        // it: a chapter measured at one system text size is not the chapter
        // that renders at another.
        final measuredFor = (
          size: Size(_contentWidth, _pageHeight),
          textScaler: MediaQuery.textScalerOf(context),
        );
        if (_paginationReady && _measuredFor != measuredFor) {
          // The reader was rotated, resized, or had its text size changed
          // under it. The pages belong to the layout before that.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _remeasure();
          });
        }

        if (!_paginationReady) {
          return _buildMeasuringPass(chapterMarkdown, measuredFor);
        }

        final pageCount = _pagination?.pageCount ?? 1;
        final slotCount =
            _leadingSlotCount + pageCount + (_hasNextChapter ? 1 : 0);

        return Listener(
          onPointerDown: _onPointerDown,
          onPointerCancel: _onPointerCancel,
          onPointerUp: (event) => _onPointerUp(event, constraints.maxWidth),
          child: PageView.builder(
            controller: _pageController,
            itemCount: slotCount,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final contentIndex = index - _leadingSlotCount;
              if (contentIndex < 0) {
                return _buildChapterHandoff(forward: false);
              }
              if (contentIndex >= pageCount) {
                return _buildChapterHandoff(forward: true);
              }
              return _buildPage(contentIndex);
            },
          ),
        );
      },
    );
  }

  /// Lays the whole chapter out as one column, off-screen, and reads the
  /// pages out of it once the frame is done.
  ///
  /// The reader shows a page by windowing onto this column, so the column is
  /// built exactly as the pages are: same width, same style sheet, same widget
  /// per block. Nothing about a page is predicted — where it may start and
  /// where it may end are read back from the text the engine actually laid
  /// out, which is the only way a page can be guaranteed to hold whole lines
  /// and to hold as many of them as it has room for.
  Widget _buildMeasuringPass(
    String chapterMarkdown,
    ({Size size, TextScaler textScaler}) measuredFor,
  ) {
    if (_measureColumnKey == null) {
      _blocks = MarkdownBlockParser.parse(chapterMarkdown);
      _measureColumnKey = GlobalKey();
      _measureBlockKeys = [
        for (var i = 0; i < _blocks.length; i++) GlobalKey(),
      ];

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final columnKey = _measureColumnKey;
        if (!mounted || _paginationReady || columnKey == null) return;
        if (_pageHeight <= 0) return;

        final pagination = paginateColumn(
          harvestColumnGeometry(
            columnKey: columnKey,
            blockKeys: _measureBlockKeys,
          ),
          pageHeight: _pageHeight,
        );
        final targetPage = _resolveTargetPage(pagination);

        setState(() {
          _pagination = pagination;
          _measuredFor = measuredFor;
          _paginationReady = true;
          _isChangingChapter = false;
          _landOnLastPage = false;
          _currentPageIndex = targetPage;
          _savedBlockIndex = _blockIndexForPage(pagination, targetPage);
          _pageController = PageController(
            initialPage: _leadingSlotCount + targetPage,
          );
          _measureColumnKey = null;
          _measureBlockKeys = const [];
        });
        _prefetchAdjacentChapters();
      });
    }

    return Stack(
      children: [
        const Center(child: CircularProgressIndicator()),
        // Laid out, never painted: an Opacity of zero skips its child's
        // painting entirely, and the reader only needs the layout.
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReaderMeasureColumn(
                  columnKey: _measureColumnKey!,
                  blocks: _blocks,
                  blockKeys: _measureBlockKeys,
                  styleSheet: readerStyleSheet(
                    context,
                    fontSize: _readerFontSize,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _onPageChanged(int index) {
    final result = _pagination;
    if (result == null) return;

    final contentIndex = index - _leadingSlotCount;
    if (contentIndex < 0) {
      _openAdjacentChapter(forward: false);
      return;
    }
    if (contentIndex >= result.pageCount) {
      _openAdjacentChapter(forward: true);
      return;
    }

    // Any selection belonged to the page we just left, and its text may be
    // disposed without reporting the change.
    _clearTextSelection();

    final voice = _voiceHere;
    setState(() {
      _currentPageIndex = contentIndex;
      _savedBlockIndex = _blockIndexForPage(result, contentIndex);
      // Paging away from the paragraph being read stops the pages following
      // the voice; paging back to it starts them again.
      if (voice != null && !_turningForVoice) {
        _followVoice = _pageHolds(result, contentIndex, voice.blockIndex);
      }
    });
    _saveProgress();

    // Reading up to an edge is the cue to have the neighbour ready.
    if (contentIndex <= 1 || contentIndex >= result.pageCount - 2) {
      _prefetchAdjacentChapters();
    }
  }

  /// Tracks whether any text on the page is currently selected. Read only by
  /// the tap handler, so there's nothing to rebuild.
  void _onSelectionChanged(SelectedContent? content) {
    _hasTextSelection = (content?.plainText.trim().isNotEmpty) ?? false;
  }

  /// Drops a live selection before the text it was made in is replaced.
  ///
  /// A page's [SelectionArea] keeps its handles and toolbar against the
  /// [Selectable]s the selection was made in; turning a page, re-measuring at
  /// a new font size, or flowing into the next chapter all take those out of
  /// the tree, and an overlay still pointing at them is what trips the
  /// framework's null checks (flutter/flutter#124078, #123378).
  ///
  /// Focus is handed back to the reader's own node rather than simply dropped:
  /// losing focus is how [SelectableRegion] clears itself, and the reader
  /// still needs the keyboard for the arrow keys afterwards.
  void _clearTextSelection() {
    if (!_hasTextSelection) return;
    _hasTextSelection = false;
    _keyboardFocusNode.requestFocus();
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointerDownPosition = event.localPosition;
    _pointerDownTimestamp = event.timeStamp;
    _tapStartedWithSelection = _hasTextSelection;
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _pointerDownPosition = null;
    _pointerDownTimestamp = null;
  }

  void _onPointerUp(PointerUpEvent event, double readerWidth) {
    final downPosition = _pointerDownPosition;
    final downTimestamp = _pointerDownTimestamp;
    _pointerDownPosition = null;
    _pointerDownTimestamp = null;

    if (downPosition == null || downTimestamp == null) return;
    if (!_paginationReady || _isChangingChapter) return;

    // A drag — a page swipe, or a selection drag on desktop.
    if ((event.localPosition - downPosition).distance > _tapMoveSlop) return;
    // Held long enough that the text is starting a selection instead.
    if (event.timeStamp - downTimestamp >= kLongPressTimeout) return;
    // The tap that clears an existing selection stops there.
    if (_tapStartedWithSelection) return;
    // The second half of a double tap selects a word; it shouldn't also turn a
    // second page.
    final lastTurn = _lastTapTurnTimestamp;
    if (lastTurn != null && event.timeStamp - lastTurn < kDoubleTapTimeout) {
      return;
    }

    final zoneWidth = readerWidth * _tapTurnZoneFraction;
    final x = event.localPosition.dx;
    if (x <= zoneWidth) {
      _lastTapTurnTimestamp = event.timeStamp;
      _isRtl ? _goToNextPage() : _goToPreviousPage();
    } else if (x >= readerWidth - zoneWidth) {
      _lastTapTurnTimestamp = event.timeStamp;
      _isRtl ? _goToPreviousPage() : _goToNextPage();
    }
    // The middle of the page is deliberately inert, so tapping to dismiss a
    // selection or to reach for a word never moves the reader by accident.
  }

  /// The page shown while a swipe carries the reader across a chapter
  /// boundary. It names the chapter being entered, so the handoff reads as
  /// part of the book rather than as a stall.
  Widget _buildChapterHandoff({required bool forward}) {
    final theme = Theme.of(context);
    final index = _chapterIndex + (forward ? 1 : -1);
    final title = index >= 0 && index < widget.chapters.length
        ? widget.chapters[index].title
        : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              forward
                  ? context.l10n.libraryNextChapter
                  : context.l10n.libraryPreviousChapter,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(int pageIndex) {
    final pagination = _pagination!;
    if (pageIndex >= pagination.pageCount) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SelectionArea(
        onSelectionChanged: _onSelectionChanged,
        child: ReaderPageWindow(
          blocks: _blocks,
          page: pagination.pages[pageIndex],
          pageHeight: _pageHeight,
          styleSheet: readerStyleSheet(context, fontSize: _readerFontSize),
          highlightedBlock: _voiceHere?.blockIndex,
        ),
      ),
    );
  }

  // --- Reading aloud -------------------------------------------------------

  /// Where the voice is, while it reads this book.
  LibraryListeningPosition? get _voiceInBook {
    final voice = LibraryAudioService.instance.position.value;
    final bookSlug = _bookSlug;
    return voice != null && bookSlug != null && voice.bookSlug == bookSlug
        ? voice
        : null;
  }

  /// Where the voice is, while it reads this chapter.
  LibraryListeningPosition? get _voiceHere {
    final voice = _voiceInBook;
    return voice != null && voice.chapterIndex == _chapterIndex ? voice : null;
  }

  static bool _pageHolds(ReaderPagination pagination, int page, int block) {
    if (page < 0 || page >= pagination.pageCount) return false;
    final p = pagination.pages[page];
    return block >= p.firstBlock && block <= p.lastBlock;
  }

  bool get _canListen =>
      LibraryAudioService.isSupported && _hasChapterList && _bookSlug != null;

  /// Starts the voice at the top of the page showing, or pauses and resumes
  /// it while it reads this chapter.
  Future<void> _listen() async {
    final audio = LibraryAudioService.instance;
    if (_voiceHere != null && audio.player != null) {
      await audio.togglePlay();
      return;
    }
    final pagination = _pagination;
    final bookSlug = _bookSlug;
    if (!_paginationReady || pagination == null || bookSlug == null) return;
    final page = _currentPageIndex.clamp(0, pagination.pageCount - 1);
    setState(() => _followVoice = true);
    await audio.start(
      bookSlug: bookSlug,
      bookTitle: widget.bookTitle ?? _title,
      chapters: widget.chapters,
      chapterIndex: _chapterIndex,
      blocks: _blocks,
      blockIndex: pagination.isEmpty ? 0 : pagination.pages[page].firstBlock,
    );
  }

  /// Keeps the page on the paragraph being read: turns to it, and on into
  /// the next chapter when the voice gets there.
  void _onVoiceMoved() {
    if (!mounted) return;
    final voice = _voiceInBook;
    // Repaints the highlight, and the chip back to the voice.
    setState(() {});
    if (voice == null || !_followVoice || _isChangingChapter) return;

    if (voice.chapterIndex != _chapterIndex) {
      if (voice.chapterIndex == _chapterIndex + 1) {
        _saveProgress();
        _switchChapter(voice.chapterIndex, blockIndex: voice.blockIndex);
      }
      return;
    }
    final pagination = _pagination;
    final controller = _pageController;
    if (!_paginationReady || pagination == null || controller == null) {
      _savedBlockIndex = voice.blockIndex;
      return;
    }
    if (_pageHolds(pagination, _currentPageIndex, voice.blockIndex)) return;
    unawaited(_turnTo(pagination.pageForBlock(voice.blockIndex)));
  }

  Future<void> _turnTo(int page) async {
    final controller = _pageController;
    if (controller == null || !controller.hasClients) return;
    _turningForVoice = true;
    try {
      await controller.animateToPage(
        _leadingSlotCount + page,
        duration: MediaQuery.disableAnimationsOf(context)
            ? const Duration(milliseconds: 1)
            : const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      _turningForVoice = false;
    }
  }

  /// Back to the paragraph being read, from wherever the reader paged to.
  void _returnToVoice() {
    final voice = _voiceInBook;
    if (voice == null) return;
    setState(() => _followVoice = true);
    if (voice.chapterIndex != _chapterIndex) {
      _saveProgress();
      _switchChapter(voice.chapterIndex, blockIndex: voice.blockIndex);
      return;
    }
    final pagination = _pagination;
    if (pagination != null && _paginationReady) {
      unawaited(_turnTo(pagination.pageForBlock(voice.blockIndex)));
    }
  }

  Widget _buildListenButton() {
    final audio = LibraryAudioService.instance;
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final here = _voiceHere != null && audio.player != null;
        final playing = here && audio.isPlaying;
        return RoundIconButton(
          label: playing
              ? l10n.libraryListenPause
              : here
              ? l10n.libraryListenResume
              : l10n.libraryListen,
          icon: OutlineIcon(
            playing ? OutlineGlyph.pause : OutlineGlyph.speaker,
            size: 20,
            color: colors.accent,
            strokeWidth: 2,
          ),
          onPressed: _paginationReady ? () => unawaited(_listen()) : null,
        );
      },
    );
  }

  /// Shown while the book is read aloud and the reader has paged away from
  /// the paragraph being read.
  Widget _buildReturnToVoice() {
    final colors = ShiaColors.of(context);
    final show = _voiceInBook != null && !_followVoice;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return IgnorePointer(
      ignoring: !show,
      child: AnimatedOpacity(
        opacity: show ? 1 : 0,
        duration: duration,
        child: AnimatedSlide(
          offset: show ? Offset.zero : const Offset(0, 0.3),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: Center(
            child: ExcludeSemantics(
              excluding: !show,
              child: ActionChip(
                avatar: OutlineIcon(
                  OutlineGlyph.speaker,
                  size: 16,
                  color: colors.accent,
                  strokeWidth: 2,
                ),
                label: Text(context.l10n.libraryListenReturn),
                backgroundColor: colors.surface,
                elevation: 3,
                shadowColor: Colors.black26,
                onPressed: _returnToVoice,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The pager runs right to left with the app, so the next page is then the
  /// one on the left.
  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  bool get _canGoBack =>
      _paginationReady && (_currentPageIndex > 0 || _hasPreviousChapter);

  bool get _canGoForward =>
      _paginationReady &&
      (_currentPageIndex < (_pagination?.pageCount ?? 1) - 1 ||
          _hasNextChapter);

  void _goToPreviousPage() {
    if (!_paginationReady) return;
    if (_currentPageIndex > 0) {
      _pageController?.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else if (_hasPreviousChapter) {
      _openAdjacentChapter(forward: false);
    }
  }

  void _goToNextPage() {
    if (!_paginationReady) return;
    if (_currentPageIndex < (_pagination?.pageCount ?? 1) - 1) {
      _pageController?.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else if (_hasNextChapter) {
      _openAdjacentChapter(forward: true);
    }
  }

  /// Turns pages from the keyboard. Arrow keys are what a reader on the web
  /// reaches for, and they carry across a chapter boundary exactly as the
  /// on-screen controls do.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final (backKey, forwardKey) = _isRtl
        ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
        : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
    if (key == backKey ||
        key == LogicalKeyboardKey.pageUp) {
      if (!_canGoBack) return KeyEventResult.ignored;
      _goToPreviousPage();
      return KeyEventResult.handled;
    }
    if (key == forwardKey ||
        key == LogicalKeyboardKey.pageDown) {
      if (!_canGoForward) return KeyEventResult.ignored;
      _goToNextPage();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// The title of the chapter reading flows into, in [forward]'s direction, or
  /// null when this is the first or last chapter of the book.
  String? _adjacentChapterTitle({required bool forward}) {
    if (forward ? !_hasNextChapter : !_hasPreviousChapter) return null;
    return widget.chapters[_chapterIndex + (forward ? 1 : -1)].title;
  }

  /// The control at either end of the reader's toolbar.
  ///
  /// In the middle of a chapter it is an arrow, because there is nothing to say
  /// beyond "one page further". On the edge pages the same press leaves the
  /// chapter altogether, so the arrow becomes a labelled button naming the
  /// chapter it lands in — nobody should have to guess that a chevron is about
  /// to take them somewhere else.
  Widget _buildPageNavControl({required bool forward, required int pageCount}) {
    final atEdge =
        _paginationReady &&
        (forward ? _currentPageIndex >= pageCount - 1 : _currentPageIndex == 0);
    final chapterTitle = atEdge
        ? _adjacentChapterTitle(forward: forward)
        : null;
    final onPressed = forward
        ? (_canGoForward ? _goToNextPage : null)
        : (_canGoBack ? _goToPreviousPage : null);

    if (chapterTitle == null) {
      return IconButton(
        tooltip: forward
            ? context.l10n.libraryNextPage
            : context.l10n.libraryPreviousPage,
        icon: _barGlyph(
          forward ? OutlineGlyph.chevronRight : OutlineGlyph.chevronLeft,
          enabled: onPressed != null,
        ),
        onPressed: onPressed,
      );
    }

    // One line, so the bar keeps its height as the reader crosses the edge,
    // and short-prefixed, so the room goes to the part that identifies the
    // chapter. The tooltip carries the untruncated title.
    return Flexible(
      child: Tooltip(
        message: forward
            ? context.l10n.libraryNextChapterNamed(chapterTitle)
            : context.l10n.libraryPreviousChapterNamed(chapterTitle),
        child: TextButton.icon(
          onPressed: onPressed,
          icon: _barGlyph(
            forward ? OutlineGlyph.chevronRight : OutlineGlyph.chevronLeft,
            enabled: onPressed != null,
            size: 18,
          ),
          iconAlignment: forward ? IconAlignment.end : IconAlignment.start,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            visualDensity: VisualDensity.compact,
          ),
          label: Text(
            forward
                ? context.l10n.libraryNextShort(chapterTitle)
                : context.l10n.libraryPreviousShort(chapterTitle),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: forward ? TextAlign.end : TextAlign.start,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ),
    );
  }

  /// A bottom-bar glyph in the accent, faded while its button is disabled.
  Widget _barGlyph(
    OutlineGlyph glyph, {
    required bool enabled,
    double size = 22,
  }) {
    final accent = ShiaColors.of(context).accent;
    return OutlineIcon(
      glyph,
      size: size,
      color: enabled ? accent : accent.withValues(alpha: 0.38),
      strokeWidth: 2,
    );
  }

  Widget _buildMessage({
    required OutlineGlyph glyph,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: EmptyStateCard(
            glyph: glyph,
            title: title,
            body: message,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final bookSlug = widget.bookSlug;
    final bookTitle = widget.bookTitle;
    final pageCount = _pagination?.pageCount ?? 1;
    final progress = pageCount <= 1 ? 1.0 : (_currentPageIndex + 1) / pageCount;
    final hasBook = bookSlug != null && bookSlug.trim().isNotEmpty;

    Widget spinner() => SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: colors.accent),
    );

    final topBar = ReaderTopBar(
      title: _title,
      subtitle: !_paginationReady
          ? (bookTitle == null ? null : Text(bookTitle))
          : Text(
              bookTitle == null
                  ? l10n.libraryPageOf(_currentPageIndex + 1, pageCount)
                  : l10n.libraryChapterPage(
                      bookTitle,
                      _currentPageIndex + 1,
                      pageCount,
                    ),
            ),
      trailing: hasBook
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_canListen) ...[
                  _buildListenButton(),
                  const SizedBox(width: 6),
                ],
                RoundIconButton(
                  label: _isSaved
                      ? l10n.libraryRemoveOffline
                      : l10n.librarySaveOffline,
                  icon: _isSaving
                      ? spinner()
                      : OutlineIcon(
                          _isSaved ? OutlineGlyph.check : OutlineGlyph.download,
                          size: 20,
                          color: colors.accent,
                          strokeWidth: 2,
                        ),
                  onPressed: _toggleSave,
                ),
                const SizedBox(width: 6),
                RoundIconButton(
                  label: l10n.libraryShareChapter,
                  icon: _isSharing
                      ? spinner()
                      : OutlineIcon(
                          OutlineGlyph.share,
                          size: 20,
                          color: colors.accent,
                        ),
                  onPressed: _isSharing ? null : _shareChapter,
                ),
              ],
            )
          : null,
      progress: _paginationReady
          ? AlwaysStoppedAnimation<double>(progress)
          : null,
    );

    return Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: Scaffold(
        backgroundColor: colors.readerGround,
        body: Column(
          children: [
            ReaderGlassBand(
              child: SizedBox(height: MediaQuery.paddingOf(context).top),
            ),
            topBar,
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: FutureBuilder<String>(
                  future: _chapterFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return _buildMessage(
                        glyph: OutlineGlyph.cloud,
                        title: context.l10n.libraryChapterUnavailable,
                        message: context.l10n.audioDownloadCheckConnection,
                        actionLabel: context.l10n.commonRetry,
                        onAction: _retry,
                      );
                    }
                    // Room under the text for the now-playing capsule, which
                    // floats over the bottom of the reader while anything
                    // plays: a new page height, so the chapter is paged
                    // again, keeping the reader's place. The way back to the
                    // voice floats just above it, over the text, so showing
                    // it never pages the chapter again.
                    return ListenableBuilder(
                      listenable: Listenable.merge([
                        LibraryAudioService.instance.visible,
                        PlaylistAudioService.instance.visible,
                      ]),
                      builder: (context, child) {
                        final clearance =
                            LibraryAudioService.instance.visible.value ||
                                PlaylistAudioService.instance.visible.value
                            ? NowPlayingCapsule.contentClearance
                            : 0.0;
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: clearance),
                                child: child,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: clearance + 8,
                              child: _buildReturnToVoice(),
                            ),
                          ],
                        );
                      },
                      child: ResponsiveContent(
                        maxWidth: readerColumnWidth(context),
                        padding: EdgeInsets.zero,
                        child: _buildPagedReader(snapshot.data ?? ''),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        // A floating slot, so the now-playing capsule sits above the bar.
        bottomNavigationBar: FloatingBottomSlot(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.readerGround,
              border: Border(top: BorderSide(color: colors.divider)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                    // No text-size buttons: the text follows the reading size
                    // set in a zikr's Text & reading sheet and the app's Text
                    // size, which a button here would change everywhere.
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPageNavControl(
                          forward: false,
                          pageCount: pageCount,
                        ),
                        if (_paginationReady)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              localizeDigits(
                                '${_currentPageIndex + 1} / $pageCount',
                                context.l10n,
                              ),
                              style: theme.textTheme.bodyMedium,
                            ),
                          )
                        else
                          const SizedBox(width: 48),
                        _buildPageNavControl(
                          forward: true,
                          pageCount: pageCount,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
