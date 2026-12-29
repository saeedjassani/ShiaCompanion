import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../constants.dart';
import '../../data/uid_title_data.dart';
import '../../l10n/hijri_l10n.dart' show civilDayMonth;
import '../../l10n/l10n.dart';
import '../../models/shared_khatm.dart';
import '../../services/analytics_service.dart';
import '../../services/recitation_tracker_manager.dart';
import '../../services/shared_khatm_remote.dart';
import '../../services/shared_khatm_service.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/deep_links.dart';
import '../../utils/quran_index.dart';
import '../../utils/web_route_sync.dart';
import '../../widgets/aamaal_tick.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../zikr/zikr_page.dart';
import 'quran_navigation.dart';
import 'recitation_track_sheet.dart' show describeRecitationPosition;
import 'shared_khatm_sheets.dart';
import 'shared_khatms_page.dart';

/// Opens a juz taken in a shared khatm; tests swap in a stand-in, since the
/// reader never settles in a widget test.
@visibleForTesting
Future<void> Function(BuildContext context, int juz, VerseKey at)
openSharedKhatmJuz = (context, juz, at) =>
    openQuranJuz(context, juz, at: at, source: ZikrOpenSource.sharedKhatm);

/// The message that carries [khatm]'s link: its name, how it stands, the juz
/// nobody has taken yet.
String sharedKhatmMessage(SharedKhatm khatm, AppLocalizations l10n) {
  final finishBy = khatm.finishBy;
  final open = khatm.openJuz;
  return [
    khatm.name,
    if (khatm.dedication.isNotEmpty)
      l10n.sharedKhatmDedicated(khatm.dedication),
    if (finishBy != null && !khatm.isComplete)
      l10n.sharedKhatmFinishBy(civilDayMonth(finishBy, l10n)),
    khatm.isComplete
        ? l10n.statsKhatmComplete
        : l10n.sharedKhatmProgress(khatm.doneCount, sharedKhatmJuzCount),
    if (open.isNotEmpty) l10n.sharedKhatmShareOpen(juzListLabel(open, l10n)),
    '',
    open.isEmpty ? l10n.sharedKhatmShareFollow : l10n.sharedKhatmShareInvite,
    buildKhatmDeepLinkUrl(khatm.id),
  ].join('\n');
}

/// One shared khatm: how far it has got, the reader's own juz, and all
/// thirty to take, tick or free. What `/khatm/<id>` opens.
class SharedKhatmPage extends StatefulWidget {
  const SharedKhatmPage({
    super.key,
    required this.khatmId,
    this.justStarted = false,
    this.openJuz,
  });

  final String khatmId;

  /// Opened straight from the form that started it: sharing the link is what
  /// comes next, so its button is the filled one.
  final bool justStarted;

  /// One of the reader's juz to open for reading at once, over this page.
  final int? openJuz;

  @override
  State<SharedKhatmPage> createState() => _SharedKhatmPageState();
}

class _SharedKhatmPageState extends State<SharedKhatmPage>
    with WebRoutePathSync<SharedKhatmPage> {
  final _service = SharedKhatmService.instance;
  StreamSubscription<SharedKhatmLookup>? _watch;
  SharedKhatmLookup? _lookup;

  /// The juz with a change on its way to the server.
  final Set<int> _busy = {};

  /// The juz opened for reading from here, to ask about once all of it has
  /// been read; each is asked about once.
  final Set<int> _reading = {};

  @override
  String get webRoutePath => buildKhatmDeepLinkPath(widget.khatmId);

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Shared Khatm Page'));
    unawaited(RecitationTrackerManager.instance.loadRecitations());
    // The last verses of a juz are logged as the reader closes, after this
    // page is back on top.
    RecitationTrackerManager.instance.addListener(_offerToMarkRead);
    _listen();
    final openJuz = widget.openJuz;
    if (openJuz != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final joined = _service.byId(widget.khatmId);
        if (mounted && joined != null) unawaited(_read(joined, openJuz));
      });
    }
  }

  void _listen() {
    unawaited(_watch?.cancel());
    _watch = _service.watch(widget.khatmId).listen(
      (lookup) {
        if (mounted) setState(() => _lookup = lookup);
      },
      onError: (Object error) {
        debugPrint('Shared khatm unavailable: $error');
        if (mounted) {
          setState(() => _lookup = const SharedKhatmUnreachable());
        }
      },
    );
  }

  @override
  void dispose() {
    RecitationTrackerManager.instance.removeListener(_offerToMarkRead);
    unawaited(_watch?.cancel());
    super.dispose();
  }

  @override
  void didPopNext() {
    super.didPopNext();
    _offerToMarkRead();
  }

  JuzReading? _readingOf(JoinedKhatm joined, int juz) {
    final takenAt = joined.takenAt(juz);
    return takenAt == null
        ? null
        : juzReadingSince(RecitationTrackerManager.instance.state, juz, takenAt);
  }

  /// Runs [change] on [juz], showing it as busy, and says so if it fails.
  Future<bool> _change(int juz, Future<void> Function() change) async {
    if (!_busy.add(juz)) return false;
    setState(() {});
    final l10n = context.l10n;
    try {
      await change();
      return true;
    } on SharedKhatmException catch (error) {
      showSharedKhatmFailure(error, l10n, juz: juz);
      return false;
    } finally {
      _busy.remove(juz);
      if (mounted) setState(() {});
    }
  }

  Future<void> _setDone(int juz, SharedKhatmPart part, bool done) async {
    final l10n = context.l10n;
    final changed = await _change(
      juz,
      () => _service.setDone(
        widget.khatmId,
        juz,
        claim: part.claim,
        done: done,
      ),
    );
    if (!changed || !done) return;
    unawaited(
      AnalyticsService.feature(
        'shared_khatm_juz_read',
        label: 'Khatm Together juz marked as read',
      ),
    );
    showToast(
      l10n.sharedKhatmMarkedRead(juz),
      actionLabel: l10n.commonUndo,
      onAction: () {
        if (mounted) unawaited(_setDone(juz, part, false));
      },
    );
  }

  Future<void> _free(int juz, SharedKhatmPart part, {required bool mine}) async {
    final l10n = context.l10n;
    // One's own is a tap away from being taken again.
    if (!mine) {
      final confirmed = await showRevampDialog<bool>(
        context,
        title: l10n.sharedKhatmFreeTitle(part.name, juz),
        body: l10n.sharedKhatmFreeBody,
        answers: [
          DialogAnswer(false, l10n.commonCancel),
          DialogAnswer(true, l10n.sharedKhatmFree, danger: true),
        ],
      );
      if (confirmed != true || !mounted) return;
    }
    final freed = await _change(
      juz,
      () => _service.free(widget.khatmId, juz, claim: part.claim),
    );
    if (!freed) return;
    unawaited(
      AnalyticsService.feature(
        'shared_khatm_juz_freed',
        label: 'Khatm Together juz given back',
        parameters: {'whose': mine ? 'own' : 'someone_else'},
      ),
    );
  }

  Future<void> _read(JoinedKhatm joined, int juz) async {
    _reading.add(juz);
    final next = _readingOf(joined, juz)?.next ?? allJuz()[juz - 1].start;
    await openSharedKhatmJuz(context, juz, next);
  }

  /// Back from a juz with all of it read: asks to mark it, so nobody has to
  /// remember to.
  Future<void> _offerToMarkRead() async {
    if (_reading.isEmpty || !mounted) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final joined = _service.byId(widget.khatmId);
    if (joined == null) return;
    for (final juz in _reading.toList()) {
      final part = joined.khatm.parts[juz];
      if (part == null || part.done || !joined.isMine(juz)) {
        _reading.remove(juz);
        continue;
      }
      if (!(_readingOf(joined, juz)?.isComplete ?? false)) continue;
      _reading.remove(juz);
      final l10n = context.l10n;
      final finished = await showRevampDialog<bool>(
        context,
        title: l10n.sharedKhatmFinishedTitle(juz),
        body: l10n.sharedKhatmFinishedBody,
        answers: [
          DialogAnswer(true, l10n.sharedKhatmMarkRead, primary: true),
          DialogAnswer(false, l10n.sharedKhatmNotYet),
        ],
      );
      if (finished == true && mounted) await _setDone(juz, part, true);
      return;
    }
  }

  Future<void> _openJuz(JoinedKhatm joined, int juz) async {
    if (_busy.contains(juz)) return;
    final part = joined.khatm.parts[juz];
    if (part == null) {
      await showTakeJuzSheet(context, khatmId: widget.khatmId, juz: juz);
      return;
    }
    final mine = joined.isMine(juz);
    final action = await showTakenJuzSheet(
      context,
      juz: juz,
      part: part,
      isMine: mine,
    );
    if (action == null || !mounted) return;
    switch (action) {
      case TakenJuzAction.read:
        await _read(joined, juz);
      case TakenJuzAction.markRead:
        await _setDone(juz, part, true);
      case TakenJuzAction.markUnread:
        await _setDone(juz, part, false);
      case TakenJuzAction.free:
        await _free(juz, part, mine: mine);
    }
  }

  void _share(SharedKhatm khatm) {
    unawaited(
      AnalyticsService.feature(
        'shared_khatm_link_shared',
        label: 'Khatm Together link shared',
      ),
    );
    unawaited(
      SharePlus.instance.share(
        ShareParams(text: sharedKhatmMessage(khatm, context.l10n)),
      ),
    );
  }

  Future<void> _openMenu(BuildContext anchor, JoinedKhatm joined) async {
    final l10n = context.l10n;
    final chosen = await showMenuAt<_MenuAction>(anchor, [
      if (joined.isOrganizer) ...[
        PopupMenuItem(value: _MenuAction.edit, child: Text(l10n.commonEdit)),
        PopupMenuItem(
          value: _MenuAction.delete,
          child: Text(l10n.sharedKhatmDelete),
        ),
      ] else
        PopupMenuItem(
          value: _MenuAction.leave,
          child: Text(l10n.sharedKhatmLeave),
        ),
    ]);
    if (chosen == null || !mounted) return;
    switch (chosen) {
      case _MenuAction.edit:
        await showSharedKhatmForm(context, editing: joined.khatm);
      case _MenuAction.delete:
        await _delete(joined.khatm);
      case _MenuAction.leave:
        await _leave(joined.khatm);
    }
  }

  Future<void> _delete(SharedKhatm khatm) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final confirmed = await showRevampDialog<bool>(
      context,
      title: l10n.trackDeleteTitle(khatm.name),
      body: l10n.sharedKhatmDeleteBody,
      answers: [
        DialogAnswer(false, l10n.commonCancel),
        DialogAnswer(true, l10n.sharedKhatmDelete, danger: true),
      ],
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.delete(khatm.id);
      if (mounted) unawaited(navigator.maybePop());
    } on SharedKhatmException catch (error) {
      showSharedKhatmFailure(error, l10n);
    }
  }

  Future<void> _leave(SharedKhatm khatm) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    await _watch?.cancel();
    final left = await _service.leave(khatm.id);
    if (mounted) await navigator.maybePop();
    if (left == null) return;
    showToast(
      l10n.sharedKhatmLeft(khatm.name),
      actionLabel: l10n.commonUndo,
      onAction: () => unawaited(_service.rejoin(left)),
    );
  }

  Future<void> _startNextRound(SharedKhatm khatm) async {
    final l10n = context.l10n;
    final confirmed = await showRevampDialog<bool>(
      context,
      title: l10n.sharedKhatmNewRound,
      body: l10n.sharedKhatmNewRoundBody,
      answers: [
        DialogAnswer(true, l10n.sharedKhatmNewRound, primary: true),
        DialogAnswer(false, l10n.commonCancel),
      ],
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.startNextRound(khatm.id);
      unawaited(
        AnalyticsService.feature(
          'shared_khatm_round_started',
          label: 'Khatm Together started over',
        ),
      );
    } on SharedKhatmException catch (error) {
      showSharedKhatmFailure(error, l10n);
    }
  }

  void _openDua() {
    unawaited(
      AnalyticsService.feature(
        'shared_khatm_dua',
        label: 'Khatm Together: Dua Khatm al-Quran',
      ),
    );
    unawaited(
      pushPageRoute(
        context,
        ZikrPage(
          UidTitleData(duaKhatmQuranUid, _duaTitle),
          source: ZikrOpenSource.sharedKhatm,
        ),
      ),
    );
  }

  String get _duaTitle =>
      items[duaKhatmQuranUid]?.toString() ?? 'Dua Khatm al-Quran';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _service,
        RecitationTrackerManager.instance,
        ZikrTranslations.instance,
      ]),
      builder: (context, _) {
        final joined = _service.byId(widget.khatmId);
        if (_lookup is SharedKhatmGone || joined == null) {
          return _buildWithoutKhatm(context);
        }
        return _buildKhatm(context, joined);
      },
    );
  }

  Widget _buildWithoutKhatm(BuildContext context) {
    final l10n = context.l10n;
    final gutter = pageGutter(context, maxWidth: widePageWidth);
    return LargeTitlePage(
      title: l10n.sharedKhatmTitle,
      maxWidth: widePageWidth,
      slivers: [
        SliverPadding(
          padding: gutter.copyWith(top: 4, bottom: 32),
          sliver: SliverToBoxAdapter(
            child: switch (_lookup) {
              SharedKhatmGone() => EmptyStateCard(
                glyph: OutlineGlyph.link,
                title: l10n.sharedKhatmGoneTitle,
                body: l10n.sharedKhatmGoneBody,
                actionLabel: l10n.sharedKhatmTitle,
                onAction: () =>
                    replacePageRoute(context, const SharedKhatmsPage()),
              ),
              SharedKhatmUnreachable() => EmptyStateCard(
                glyph: OutlineGlyph.cloud,
                title: l10n.commonNetworkError,
                actionLabel: l10n.commonTryAgain,
                onAction: () {
                  setState(() => _lookup = null);
                  _listen();
                },
              ),
              _ => const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ),
        ),
      ],
    );
  }

  Widget _buildKhatm(BuildContext context, JoinedKhatm joined) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final khatm = joined.khatm;
    final gutter = pageGutter(context, maxWidth: widePageWidth);
    final mine = joined.myJuz;
    return LargeTitlePage(
      title: khatm.name,
      maxWidth: widePageWidth,
      actions: [
        RoundIconButton(
          label: l10n.sharedKhatmShareLink,
          icon: OutlineIcon(
            OutlineGlyph.share,
            size: 22,
            color: colors.accent,
          ),
          onPressed: () => _share(khatm),
        ),
        Builder(
          builder: (anchor) => RoundIconButton(
            label: l10n.trackMoreOptions,
            icon: OutlineIcon(
              OutlineGlyph.more,
              size: 22,
              color: colors.accent,
              strokeWidth: 2.6,
            ),
            onPressed: () => _openMenu(anchor, joined),
          ),
        ),
      ],
      slivers: [
        SliverPadding(
          padding: gutter.copyWith(top: 4, bottom: 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_lookup is SharedKhatmUnreachable) ...[
                  Text(
                    l10n.sharedKhatmLastSeen,
                    style: ShiaText.secondary.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                _SummaryCard(khatm: khatm),
                if (khatm.isComplete) ...[
                  const SizedBox(height: 12),
                  PageButton(
                    label: zikrDisplayTitle(duaKhatmQuranUid, _duaTitle),
                    filled: true,
                    onPressed: _openDua,
                  ),
                  if (joined.isOrganizer) ...[
                    const SizedBox(height: 10),
                    PageButton(
                      label: l10n.sharedKhatmNewRound,
                      glyph: OutlineGlyph.repeat,
                      onPressed: () => _startNextRound(khatm),
                    ),
                  ],
                ] else ...[
                  const SizedBox(height: 12),
                  PageButton(
                    label: l10n.sharedKhatmShareLink,
                    glyph: OutlineGlyph.share,
                    filled: widget.justStarted && khatm.parts.isEmpty,
                    onPressed: () => _share(khatm),
                  ),
                ],
                if (mine.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  GroupLabel(l10n.sharedKhatmYourJuz),
                  const SizedBox(height: 8),
                  CardList(
                    children: [
                      for (final (i, juz) in mine.indexed)
                        _MyJuzRow(
                          juz: juz,
                          done: khatm.parts[juz]!.done,
                          reading: _readingOf(joined, juz)!,
                          busy: _busy.contains(juz),
                          first: i == 0,
                          last: i == mine.length - 1,
                          onTick: () => _setDone(
                            juz,
                            khatm.parts[juz]!,
                            !khatm.parts[juz]!.done,
                          ),
                          onOpen: () => _read(joined, juz),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                GroupLabel(l10n.sharedKhatmAllJuz),
                if (khatm.openJuz.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: Text(
                      l10n.sharedKhatmTapToTake,
                      style: ShiaText.caption.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                _JuzGrid(
                  joined: joined,
                  busy: _busy,
                  onTap: (juz) => _openJuz(joined, juz),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.sharedKhatmPrivacy,
                  style: ShiaText.caption.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum _MenuAction { edit, delete, leave }

/// Who the khatm is for, when it is to be finished, and how far it has got.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.khatm});

  final SharedKhatm khatm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final finishBy = khatm.finishBy;
    final about = [
      if (khatm.dedication.isNotEmpty)
        l10n.sharedKhatmDedicated(khatm.dedication),
      if (finishBy != null && !khatm.isComplete)
        l10n.sharedKhatmFinishBy(civilDayMonth(finishBy, l10n)),
      if (khatm.round > 1) l10n.sharedKhatmRound(khatm.round),
    ];
    return CardList(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in about)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    line,
                    style: ShiaText.secondary.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              if (about.isNotEmpty) const SizedBox(height: 4),
              Text(
                khatm.isComplete
                    ? l10n.statsKhatmComplete
                    : l10n.sharedKhatmProgress(
                        khatm.doneCount,
                        sharedKhatmJuzCount,
                      ),
                style: ShiaText.sectionTitle.copyWith(color: colors.text),
              ),
              const SizedBox(height: 10),
              SharedKhatmBar(khatm: khatm),
              const SizedBox(height: 8),
              Text(
                khatm.isComplete
                    ? l10n.sharedKhatmCompleteBody
                    : l10n.sharedKhatmCounts(
                        khatm.readingCount,
                        khatm.openJuz.length,
                      ),
                style: ShiaText.secondary.copyWith(color: colors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One of the reader's own juz: its circle ticks it, the row reads on from
/// where they stopped.
class _MyJuzRow extends StatelessWidget {
  const _MyJuzRow({
    required this.juz,
    required this.done,
    required this.reading,
    required this.busy,
    required this.first,
    required this.last,
    required this.onTick,
    required this.onOpen,
  });

  final int juz;
  final bool done;
  final JuzReading reading;
  final bool busy;
  final bool first;
  final bool last;
  final VoidCallback onTick;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final started = !done && reading.isStarted && !reading.isComplete;
    return CardListRow(
      first: first,
      last: last,
      minHeight: 64,
      leadingGap: 0,
      leading: Semantics(
        button: true,
        checked: done,
        label: l10n.quranJuzNumber(juz),
        hint: done ? l10n.sharedKhatmMarkUnread : l10n.sharedKhatmMarkRead,
        excludeSemantics: true,
        onTap: busy ? null : onTick,
        child: InkResponse(
          onTap: busy ? null : onTick,
          radius: 26,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : AamaalTick(done: done),
            ),
          ),
        ),
      ),
      title: Text(l10n.quranJuzNumber(juz)),
      // What the row does goes under it rather than at its end, where a long
      // translation or large text has no room.
      subtitle: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: started
                  ? [
                      describeRecitationPosition(reading.next, byJuz: false),
                      l10n.readerPercentRead(reading.percent),
                    ].join(' · ')
                  : juzRangeLabel(juz, l10n),
            ),
            if (!done)
              TextSpan(
                text:
                    '\n${started ? l10n.libraryContinueReading : l10n.quranStartReading}',
                style: TextStyle(
                  color: colors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
      trailing: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
        child: OutlineIcon(
          OutlineGlyph.chevronRight,
          size: 16,
          color: colors.chevron,
          strokeWidth: 2.4,
        ),
      ),
      onTap: onOpen,
    );
  }
}

/// All thirty juz: open ones to take, and who has the others.
class _JuzGrid extends StatelessWidget {
  const _JuzGrid({
    required this.joined,
    required this.busy,
    required this.onTap,
  });

  final JoinedKhatm joined;
  final Set<int> busy;
  final ValueChanged<int> onTap;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    // Room for a name at the reader's own text size.
    final cellWidth = MediaQuery.textScalerOf(context).scale(100);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + _gap) / (cellWidth + _gap))
            .floor()
            .clamp(2, 10);
        return Column(
          children: [
            for (var row = 0; row * columns < sharedKhatmJuzCount; row++) ...[
              if (row > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: _gap),
                      Expanded(child: _cell(row * columns + column + 1)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _cell(int juz) => juz > sharedKhatmJuzCount
      ? const SizedBox.shrink()
      : _JuzCell(
          juz: juz,
          part: joined.khatm.parts[juz],
          isMine: joined.isMine(juz),
          busy: busy.contains(juz),
          onTap: () => onTap(juz),
        );
}

class _JuzCell extends StatelessWidget {
  const _JuzCell({
    required this.juz,
    required this.part,
    required this.isMine,
    required this.busy,
    required this.onTap,
  });

  final int juz;
  final SharedKhatmPart? part;
  final bool isMine;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final part = this.part;
    final done = part?.done ?? false;
    return Semantics(
      container: true,
      button: true,
      label: [
        l10n.quranJuzNumber(juz),
        part == null
            ? l10n.sharedKhatmOpen
            : done
            ? l10n.sharedKhatmDoneBy(part.name)
            : l10n.sharedKhatmReadingBy(part.name),
      ].join(l10n.listSeparator),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: done
            ? Color.alphaBlend(
                colors.accent.withValues(alpha: 0.14),
                colors.surface,
              )
            : part == null
            ? colors.surface
            : colors.well,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isMine
              ? BorderSide(color: colors.accent, width: 2)
              : BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        localizeDigits('$juz', l10n),
                        style: ShiaText.cardTitle.copyWith(color: colors.text),
                      ),
                    ),
                    if (busy)
                      const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (done)
                      OutlineIcon(
                        OutlineGlyph.check,
                        size: 18,
                        color: colors.accent,
                        strokeWidth: 2.6,
                      ),
                  ],
                ),
                Text(
                  part?.name ?? l10n.sharedKhatmOpen,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ShiaText.caption.copyWith(
                    color: part == null ? colors.accent : colors.textMuted,
                    fontWeight: part == null ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
