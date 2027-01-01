import '../../utils/quran_percent.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../data/universal_data.dart';
import '../../models/recitation_tracker_state.dart';
import '../../services/analytics_service.dart';
import '../../services/recitation_tracker_manager.dart';
import '../../services/saved_verses_manager.dart';
import '../../services/verse_notes_manager.dart';
import '../../models/saved_verse.dart';
import '../../utils/deep_links.dart';
import '../../utils/quran_index.dart';
import '../../utils/shared_preferences.dart';
import '../../utils/quran_script.dart';
import '../../utils/quran_text_index.dart';
import '../../utils/web_route_sync.dart';
import '../../theme/shia_colors.dart';
import '../../widgets/favorite_icon.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/page_chrome.dart';
import 'go_to_verse_sheet.dart';
import 'listen_and_follow_sheet.dart';
import 'quran_collections_tab.dart';
import 'quran_circles_page.dart';
import 'quran_navigation.dart';
import '../../data/quran_sajdah_verses.dart';
import 'recent_recitations_page.dart';
import 'recitation_track_sheet.dart';
import '../../l10n/l10n.dart';
import '../../widgets/responsive_content.dart' show MouseDragScroll;

/// The Quran screen: your recitation tracks, a way to jump to any verse, the
/// two ways of browsing - by surah and by juz - and the collections (duas,
/// verses about Imam Ali (as) and Imam al-Mahdi (atfs), the prophets'
/// stories, saved verses).
class QuranPage extends StatefulWidget {
  const QuranPage({super.key, this.initialTabIndex = 0});

  /// Which list opens: 0 surahs, 1 juz, 2 collections.
  final int initialTabIndex;

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage>
    with WebRoutePathSync<QuranPage> {
  late final List<SurahInfo> _surahs;
  late final List<Juz> _juz;
  late _QuranView _view;
  QuranCollection _collection = QuranCollection.readSelected();
  bool _prewarmed = false;

  @override
  String get webRoutePath => quranDeepLinkPath;

  @override
  void initState() {
    super.initState();
    trackScreen('Quran Page');
    _surahs = allSurahs();
    _juz = allJuz();
    _view = _QuranView
        .values[widget.initialTabIndex.clamp(0, _QuranView.values.length - 1)];
    unawaited(RecitationTrackerManager.instance.loadRecitations());
    unawaited(SavedVersesManager.instance.loadSavedVerses());
    unawaited(VerseNotesManager.instance.loadNotes());
  }

  /// Starts loading the Quran script, and for admins the verse text index,
  /// while the surah list is being read.
  ///
  /// The script is what every surah is drawn in, so the first one opened from
  /// here no longer waits on it being parsed.
  ///
  /// The index is only for admins, since that is who can reach
  /// context.l10n.listenTitle - nobody else should pay 114 document reads for a
  /// button they cannot see. Doing it here rather than on the tap moves the wait
  /// off the path between tapping the microphone and the microphone actually
  /// listening, which matters most on web where every document is a separate
  /// request.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prewarmed) return;
    _prewarmed = true;
    final bundle = DefaultAssetBundle.of(context);
    prewarmQuranScript(bundle);
    if (isUserAdmin) prewarmQuranTextIndex(bundle);
  }

  Future<void> _open(
    VerseKey verse, {
    String source = ZikrOpenSource.quran,
  }) async {
    await openQuranVerse(context, verse, source: source);
  }

  /// Listens to a recitation and opens the verse it turns out to be.
  ///
  /// Where the reader most recently was is handed to the matcher as context:
  /// someone following a recitation in al-Baqarah is most likely still in
  /// al-Baqarah, and a tie between two verses that read alike should break
  /// towards where they are. Deliberately not label-scoped - a recitation heard
  /// through the microphone belongs to whoever is reciting, not to a track.
  Future<void> _listenAndFollow() async {
    final verse = await showListenAndFollowSheet(
      context,
      readingAt: RecitationTrackerManager.instance.state.mostRecentPosition,
    );
    if (verse == null || !mounted) return;

    await _open(verse, source: ZikrOpenSource.quranListenAndFollow);
  }

  Future<void> _goToVerse() async {
    final verse = await showGoToVerseSheet(context);
    if (verse == null || !mounted) return;
    await _open(verse);
  }

  /// A surah or juz tapped in the lists, opened where it starts. If a
  /// Khatm is up to it, a toast says where the Khatm is, with a button to
  /// carry it on ([offerKhatmPlace]): opened from the list, the reading
  /// does not count towards it.
  Future<void> _openFromList({int? surah, int? juz}) async {
    final label = khatmToOffer(
      RecitationTrackerManager.instance.state,
      surah: surah,
      juz: juz,
    );
    // Once the reader is on screen, so the toast belongs to it.
    void offer() {
      if (label != null) offerKhatmPlace(label);
    }

    if (surah != null) {
      await openQuranVerse(context, VerseKey(surah), onOpened: offer);
    } else {
      await openQuranJuz(context, juz!, onOpened: offer);
    }
  }

  Future<void> _removeSaved(SavedVerse saved) {
    return SavedVersesManager.instance.unsave(saved.verse);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final gutter = pageGutter(context, maxWidth: widePageWidth);

    return LargeTitlePage(
      maxWidth: widePageWidth,
      title: context.l10n.quranTitle,
      actions: [
        RoundIconButton(
          label: context.l10n.quranRecentSessions,
          icon: OutlineIcon(
            OutlineGlyph.history,
            size: 22,
            color: colors.accent,
          ),
          onPressed: () =>
              pushPageRoute(context, const RecentRecitationsPage()),
        ),
        // Still dark-launched to admins, so the microphone prompt reaches
        // nobody until the matching is known to be worth the interruption.
        if (isUserAdmin)
          RoundIconButton(
            label: context.l10n.listenTitle,
            icon: Icon(Icons.mic_none, size: 22, color: colors.accent),
            onPressed: _listenAndFollow,
          ),
      ],
      slivers: [
        // Runs to the screen's edge, so the cards scroll out from under the
        // gutter rather than being cut off at it.
        SliverToBoxAdapter(child: _RecitationTrackCards(gutter: gutter)),
        const SliverToBoxAdapter(child: _MyReadingPortNotice()),
        SliverPadding(
          padding: gutter.copyWith(top: 10),
          sliver: SliverToBoxAdapter(
            child: ListenableBuilder(
              listenable: RecitationTrackerManager.instance,
              builder: (context, _) => CardList(
                children: [
                  if (_startsKhatmFromRow(context)) const _StartKhatmRow(),
                  QuranCircleEntryRow(first: !_startsKhatmFromRow(context)),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _TrackingHint()),
        SliverPadding(
          padding: gutter.copyWith(top: 14, bottom: 14),
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final goToVerse = _GoToVerseButton(onPressed: _goToVerse);
                final switcher = SegmentedSwitcher<_QuranView>(
                  segments: [
                    Segment(_QuranView.surahs, context.l10n.quranTabSurahs),
                    Segment(_QuranView.juz, context.l10n.quranTabJuz),
                    Segment(
                      _QuranView.collections,
                      context.l10n.quranTabCollections,
                    ),
                  ],
                  selected: _view,
                  onChanged: (view) => setState(() => _view = view),
                );
                // Where the list goes two columns, neither needs the whole
                // width: they share a line, the switcher over the list's
                // first column.
                if (WideColumns.splits(constraints.maxWidth)) {
                  return Row(
                    children: [
                      Expanded(child: switcher),
                      const SizedBox(width: 32),
                      Expanded(child: goToVerse),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [goToVerse, const SizedBox(height: 14), switcher],
                );
              },
            ),
          ),
        ),
        switch (_view) {
          _QuranView.surahs => SliverPadding(
            padding: gutter,
            sliver: _SurahList(
              surahs: _surahs,
              onOpen: (verse) => _openFromList(surah: verse.surah),
            ),
          ),
          _QuranView.juz => SliverPadding(
            padding: gutter,
            sliver: _JuzList(
              juz: _juz,
              onOpenJuz: (juz) => _openFromList(juz: juz),
            ),
          ),
          // Saved verses and notes sync, so the lists follow them -
          // including a verse saved on another device. The gutter is applied
          // inside, so the pills can scroll out from under the screen's edge.
          _QuranView.collections => ListenableBuilder(
            listenable: Listenable.merge([
              SavedVersesManager.instance,
              VerseNotesManager.instance,
            ]),
            builder: (context, _) => QuranCollectionsSliver(
              gutter: gutter,
              selected: _collection,
              onSelect: (collection) {
                setState(() => _collection = collection);
                collection.remember();
              },
              saved: SavedVersesManager.instance.state.inMushafOrder,
              onOpenVerse: _open,
              onRemoveSaved: _removeSaved,
              notes: VerseNotesManager.instance.state.inMushafOrder,
            ),
          ),
        },
      ],
    );
  }
}

/// The three ways the Quran screen lists the Quran.
enum _QuranView { surahs, juz, collections }

/// One card per Khatm the reader started, the one read most recently first,
/// and a card to start one.
///
/// Only Khatms: the everyday reading (the [unlabeledRecitationLabel] track,
/// "Other reading" elsewhere) is everything opened from the lists, search
/// or a link - a surah on Thursday night, another on Friday - and a card for
/// it beside the Khatms read as one more Khatm, with a "next surah" that was
/// only a guess. A surah left part-way is picked up from Home instead
/// (continueEntries). Until someone starts a Khatm, the card that would has
/// room to say what one is.
///
/// On a wide screen that one small card would sit alone on a long empty
/// line, so there it is a row of the card below ([_StartKhatmRow]).
class _RecitationTrackCards extends StatelessWidget {
  const _RecitationTrackCards({required this.gutter});

  final EdgeInsets gutter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: RecitationTrackerManager.instance,
      builder: (context, _) {
        final state = RecitationTrackerManager.instance.state;
        final labels = khatmsByRecency(state);
        if (_startsKhatmFromRow(context)) return const SizedBox.shrink();

        return MouseDragScroll(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: gutter,
            // Every card as tall as the tallest, whatever the text size.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final label in labels) ...[
                    _TrackCard(
                      label: label,
                      state: state,
                      prominent: label == labels.first,
                    ),
                    const SizedBox(width: 10),
                  ],
                  _AddTrackCard(
                    first: state.labels.isEmpty,
                    onTap: () => showRecitationTrackSheet(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Whether the first Khatm is started from a [_StartKhatmRow].
bool _startsKhatmFromRow(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 600 &&
    RecitationTrackerManager.instance.state.labels.isEmpty;

/// Starts the first Khatm, on a wide screen.
class _StartKhatmRow extends StatelessWidget {
  const _StartKhatmRow();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CardListRow(
      first: true,
      minHeight: 60,
      leading: OutlineIcon(
        OutlineGlyph.plus,
        size: 24,
        color: ShiaColors.of(context).accent,
      ),
      title: Text(l10n.quranStartKhatm),
      subtitle: Text(l10n.quranStartKhatmHint),
      onTap: () => showRecitationTrackSheet(context),
    );
  }
}

/// How long [offerKhatmPlace]'s toast stays: a little longer than most,
/// as it is read while the surah opens.
const Duration khatmToastDuration = Duration(seconds: 6);

/// The Khatm to offer when [surah] (or [juz]) is opened from the Quran
/// screen's lists: the one read most recently whose next verse is in it,
/// unless it is finished.
@visibleForTesting
String? khatmToOffer(RecitationTrackerState state, {int? surah, int? juz}) {
  for (final label in khatmsByRecency(state)) {
    if (state.percentCompleteFor(label) >= 100) continue;
    final target = state.resumeTargetFor(label);
    if (surah != null ? target.verse.surah == surah : target.juz == juz) {
      return label;
    }
  }
  return null;
}

/// Says, in a toast over the surah just opened from the list, where the
/// Khatm [label] is up to, with "Continue Khatm" to swap this reading for
/// the Khatm's - opened from the list, a surah does not count towards it,
/// which a reader carrying on their Khatm that way would otherwise find
/// out only when it has not moved. A toast rather than a question, so
/// someone just reading the surah is not stopped.
void offerKhatmPlace(String label) {
  final l10n = L10n.current;
  final target = RecitationTrackerManager.instance.state.resumeTargetFor(label);
  showToast(
    l10n.quranKhatmToast(
      recitationTrackName(label, l10n),
      describeRecitationPosition(target.verse, byJuz: target.inJuz),
    ),
    actionLabel: l10n.quranKhatmToastContinue,
    duration: khatmToastDuration,
    onAction: () {
      unawaited(
        AnalyticsService.feature(
          'quran_khatm_toast_continued',
          label: 'Quran list toast continued a Khatm',
        ),
      );
      final navigator = appNavigatorKey.currentContext;
      if (navigator == null) return;
      unawaited(openRecitationTrack(navigator, label, replace: true));
    },
  );
}

/// The Khatms, the one read (or started) most recently first; the rest keep
/// the order they were made in.
List<String> khatmsByRecency(RecitationTrackerState state) {
  DateTime? lastActive(String label) {
    final read = state.lastRecitedFor(label);
    final started = state.settingsFor(label).startSetAt;
    if (read == null) return started;
    if (started == null) return read;
    return started.isAfter(read) ? started : read;
  }

  final labels = state.labels.toList();
  String? latest;
  DateTime? latestAt;
  for (final label in labels) {
    final at = lastActive(label);
    if (at != null && (latestAt == null || at.isAfter(latestAt))) {
      latest = label;
      latestAt = at;
    }
  }
  if (latest != null) {
    labels
      ..remove(latest)
      ..insert(0, latest);
  }
  return labels;
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.label,
    required this.state,
    required this.prominent,
  });

  final String label;
  final RecitationTrackerState state;

  /// The Khatm read most recently, which is the dark card.
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final target = state.resumeTargetFor(label);
    final percent = state.percentCompleteFor(label);
    final position = describeRecitationPosition(
      target.verse,
      byJuz: target.inJuz,
      compact: true,
    );
    final progress = percent > 0
        ? context.l10n.quranPercentRead(
            localizeDigits(quranPercentDigits(percent), context.l10n),
          )
        : target.isStart
        ? context.l10n.quranStartReading
        : null;
    final name = recitationTrackName(label, context.l10n);

    // The Khatm read last is the likeliest to be picked up, so it is the
    // dark card; the rest sit on the surface.
    final fill = prominent ? colors.prayerCard : colors.surface;
    final border = prominent ? colors.prayerCardBorder : colors.line;
    final labelColor = prominent ? colors.onPrayerCardMuted : colors.textMuted;
    final titleColor = prominent ? colors.onPrayerCard : colors.text;
    final progressColor = prominent ? colors.gold : colors.textMuted;

    return SizedBox(
      width: 200,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _resume(context),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ShiaText.caption.copyWith(
                          fontSize: 13,
                          color: labelColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        position,
                        style: ShiaText.cardTitle.copyWith(color: titleColor),
                      ),
                      if (progress != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          progress,
                          style: ShiaText.caption.copyWith(
                            color: progressColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Tooltip(
                  message: context.l10n.quranEditTrack(label),
                  excludeFromSemantics: true,
                  child: Semantics(
                    button: true,
                    label: context.l10n.quranEditTrack(label),
                    excludeSemantics: true,
                    onTap: () =>
                        showRecitationTrackSheet(context, label: label),
                    child: InkResponse(
                      onTap: () =>
                          showRecitationTrackSheet(context, label: label),
                      radius: 20,
                      child: SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          Icons.more_horiz,
                          size: 20,
                          color: labelColor,
                        ),
                      ),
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

  Future<void> _resume(BuildContext context) =>
      openRecitationTrack(context, label);
}

/// Says, once, that the reading done straight through the old "My reading"
/// card is now a Khatm of that name (RecitationTrackerManager's
/// _maybePortMyReading), with an Undo that deletes it - offered only until
/// something is read in it, so an Undo can never take reading with it.
///
/// Its reader had nothing to do with it, and from now on a surah opened
/// from the list no longer moves their place on - the one change they could
/// trip over, so it is the one the note spells out.
class _MyReadingPortNotice extends StatelessWidget {
  const _MyReadingPortNotice();

  @override
  Widget build(BuildContext context) {
    final manager = RecitationTrackerManager.instance;
    return ListenableBuilder(
      listenable: manager,
      builder: (context, _) {
        final name = manager.myReadingPortNotice;
        if (name == null) return const SizedBox.shrink();
        final colors = ShiaColors.of(context);
        final gutter = pageGutter(context, maxWidth: widePageWidth);

        return Padding(
          padding: gutter.copyWith(top: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: OutlineIcon(
                  OutlineGlyph.info,
                  size: 16,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.quranMyReadingPorted(name),
                      style: ShiaText.caption.copyWith(color: colors.text),
                    ),
                    if (manager.canUndoMyReadingPort(name))
                      TextButton(
                        onPressed: () => unawaited(
                          manager.dismissMyReadingPortNotice(undo: true),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          context.l10n.commonUndo,
                          style: ShiaText.caption.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Tooltip(
                message: context.l10n.commonClose,
                child: InkResponse(
                  onTap: () => unawaited(manager.dismissMyReadingPortNotice()),
                  radius: 20,
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: OutlineIcon(
                        OutlineGlyph.close,
                        size: 16,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A short note under the track cards that the place is kept on its own,
/// and that reading counts for a Khatm only when opened from its card.
///
/// The surah reader used to have a bookmark button, and the Quran reader has
/// none - so someone used to bookmarking needs telling, once or twice, that
/// there is nothing to do. Shown the first [_maxViews] times the screen
/// opens, or until closed, then never again.
class _TrackingHint extends StatefulWidget {
  const _TrackingHint();

  static const String viewsKey = 'quran_tracking_hint_views';
  static const int _maxViews = 5;

  @override
  State<_TrackingHint> createState() => _TrackingHintState();
}

class _TrackingHintState extends State<_TrackingHint> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (!SP.isInitialized) return;
    final views = SP.prefs.getInt(_TrackingHint.viewsKey) ?? 0;
    if (views >= _TrackingHint._maxViews) return;
    // Not beside the note that "My reading" became a Khatm, which says more.
    if (RecitationTrackerManager.instance.myReadingPortNotice != null) return;
    if (RecitationTrackerManager.instance.state.labels.isEmpty) return;
    _visible = true;
    unawaited(SP.prefs.setInt(_TrackingHint.viewsKey, views + 1));
  }

  void _dismiss() {
    setState(() => _visible = false);
    unawaited(
      AnalyticsService.feature(
        'quran_tracking_hint_dismissed',
        label: 'Quran tracking hint dismissed',
      ),
    );
    unawaited(SP.prefs.setInt(_TrackingHint.viewsKey, _TrackingHint._maxViews));
  }

  @override
  Widget build(BuildContext context) {
    // It points at a Khatm's card, so it waits for there to be one.
    if (!_visible || RecitationTrackerManager.instance.state.labels.isEmpty) {
      return const SizedBox.shrink();
    }
    final colors = ShiaColors.of(context);
    final gutter = pageGutter(context, maxWidth: widePageWidth);

    return Padding(
      padding: gutter.copyWith(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: OutlineIcon(
              OutlineGlyph.info,
              size: 16,
              color: colors.accent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.quranTrackingHint,
              style: ShiaText.caption.copyWith(color: colors.textMuted),
            ),
          ),
          Tooltip(
            message: context.l10n.commonClose,
            child: InkResponse(
              onTap: _dismiss,
              radius: 20,
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: OutlineIcon(
                    OutlineGlyph.close,
                    size: 16,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Starts a Khatm. Before the first one it is as wide as a track card and
/// says in a line what a Khatm is for; after, a plain "New Khatm".
class _AddTrackCard extends StatelessWidget {
  const _AddTrackCard({required this.first, required this.onTap});

  /// Whether no Khatm has been started yet.
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);

    return SizedBox(
      width: first ? 200 : 120,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlineIcon(
                  OutlineGlyph.plus,
                  size: 22,
                  color: colors.accent,
                  strokeWidth: 2,
                ),
                const SizedBox(height: 4),
                Text(
                  first
                      ? context.l10n.quranStartKhatm
                      : context.l10n.quranNewTrack,
                  textAlign: TextAlign.center,
                  style: ShiaText.caption.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (first) ...[
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.quranStartKhatmHint,
                    textAlign: TextAlign.center,
                    style: ShiaText.caption.copyWith(color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [showGoToVerseSheet].
class _GoToVerseButton extends StatelessWidget {
  const _GoToVerseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: OutlineIcon(
        OutlineGlyph.search,
        size: 20,
        color: colors.accent,
        strokeWidth: 2,
      ),
      label: Text(context.l10n.goToVerseTitle),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: colors.surface,
        foregroundColor: colors.accent,
        side: BorderSide(color: colors.accent),
        shape: const StadiumBorder(),
        textStyle: buttonTextStyle(
          context,
          ShiaText.body,
        ).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({required this.surahs, required this.onOpen});

  final List<SurahInfo> surahs;
  final void Function(VerseKey verse) onOpen;

  @override
  Widget build(BuildContext context) {
    return SliverCardList(
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        final surah = surahs[index];
        // The same UniversalData shape the category lists build, so
        // favouriting a surah here is the same favourite as anywhere else.
        final itemData = UniversalData(
          surah.uid,
          items[surah.uid]?.toString() ?? surah.fullTitle,
          0,
        );

        return CardListRow(
          first: index == 0,
          last: index == surahs.length - 1,
          minHeight: 60,
          leading: NumberWell(surah.number),
          title: Text(surah.displayName),
          subtitle: Text(
            isAzaimSurah(surah.number)
                ? '${context.l10n.quranVerseCount(surah.ayahCount)} • ۩ ${azaimSurahBadgeLabel(context.l10n.localeName)}'
                : context.l10n.quranVerseCount(surah.ayahCount),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (surah.arabicName.isNotEmpty)
                // Capped, so a long name can never push the heart off.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                  ),
                  child: SurahArabicName(surah.arabicName),
                ),
              FavoriteHeartButton(
                favorite: itemData,
                source: FavoriteSource.quran,
              ),
            ],
          ),
          onTap: () => onOpen(VerseKey(surah.number)),
        );
      },
    );
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList({required this.juz, required this.onOpenJuz});

  final List<Juz> juz;
  final void Function(int juz) onOpenJuz;

  @override
  Widget build(BuildContext context) {
    return SliverCardList(
      itemCount: juz.length,
      itemBuilder: (context, index) {
        final part = juz[index];
        return CardListRow(
          first: index == 0,
          last: index == juz.length - 1,
          minHeight: 60,
          leading: NumberWell(part.number),
          title: Text(context.l10n.quranJuzNumber(part.number)),
          subtitle: Text(
            '${_verseLabel(part.start)} → ${_verseLabel(part.end)}',
          ),
          onTap: () => onOpenJuz(part.number),
        );
      },
    );
  }

  String _verseLabel(VerseKey verse) {
    final name =
        surahInfoFor(verse.surah)?.displayName ??
        L10n.current.quranSurahNumber(verse.surah);
    return L10n.current.quranSurahAyah(name, verse.ayah ?? 1);
  }
}
