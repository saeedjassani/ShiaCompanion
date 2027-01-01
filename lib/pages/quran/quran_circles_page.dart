import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../l10n/l10n.dart';
import '../../services/quran_circle_service.dart';
import '../../theme/shia_colors.dart';
import '../../utils/deep_links.dart';
import '../../utils/web_route_sync.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/responsive_content.dart' show compactContentWidth;
import 'quran_circle_bar.dart' show quranVerseLabel;
import 'quran_circle_page.dart';
import 'quran_circle_sheets.dart';

/// What a `/circle/...` link opens: the circle it names, or the list.
Widget quranCircleDestination(DeepLinkTarget target) => target.segments.isEmpty
    ? const QuranCirclesPage()
    : QuranCirclePage(circleId: target.segments.first);

/// Quran Circle: the circles the reader has started or opened, and the way to
/// start one. As they were last seen, so the list costs the server nothing.
class QuranCirclesPage extends StatefulWidget {
  const QuranCirclesPage({super.key});

  @override
  State<QuranCirclesPage> createState() => _QuranCirclesPageState();
}

class _QuranCirclesPageState extends State<QuranCirclesPage>
    with WebRoutePathSync<QuranCirclesPage> {
  @override
  String get webRoutePath => circleDeepLinkPath;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Quran Circles Page'));
  }

  Future<void> _start() async {
    final started = await showQuranCircleForm(context);
    if (started == null || !mounted) return;
    await pushPageRoute(
      context,
      QuranCirclePage(circleId: started.id, justStarted: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: QuranCircleService.instance,
      builder: (context, _) {
        final circles = QuranCircleService.instance.joined;
        return LargeTitlePage(
          title: l10n.quranCircleTitle,
          subtitle: circles.isEmpty ? null : l10n.quranCircleIntro,
          maxWidth: compactContentWidth,
          slivers: [
            SliverPadding(
              padding: pageGutter(
                context,
                maxWidth: compactContentWidth,
              ).copyWith(top: 4, bottom: 32),
              sliver: SliverToBoxAdapter(
                child: circles.isEmpty
                    ? EmptyStateCard(
                        glyph: OutlineGlyph.reciter,
                        title: l10n.quranCircleIntro,
                        body: l10n.quranCircleEmptyBody,
                        actionLabel: l10n.quranCircleStart,
                        onAction: _start,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CardList(
                            children: [
                              for (final (i, joined) in circles.indexed)
                                _CircleRow(
                                  joined: joined,
                                  first: i == 0,
                                  last: i == circles.length - 1,
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          PageButton(
                            label: l10n.quranCircleStart,
                            glyph: OutlineGlyph.plus,
                            onPressed: _start,
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _CircleAction { share, delete, remove }

class _CircleRow extends StatelessWidget {
  const _CircleRow({
    required this.joined,
    required this.first,
    required this.last,
  });

  final JoinedCircle joined;
  final bool first;
  final bool last;

  Future<void> _openMenu(BuildContext anchor) async {
    final l10n = anchor.l10n;
    final chosen = await showMenuAt<_CircleAction>(anchor, [
      PopupMenuItem(
        value: _CircleAction.share,
        child: Text(l10n.sharedKhatmShareLink),
      ),
      joined.isHost
          ? PopupMenuItem(
              value: _CircleAction.delete,
              child: Text(l10n.sharedKhatmDelete),
            )
          : PopupMenuItem(
              value: _CircleAction.remove,
              child: Text(l10n.sharedKhatmLeave),
            ),
    ]);
    if (!anchor.mounted) return;
    switch (chosen) {
      case _CircleAction.share:
        shareQuranCircle(joined.circle, l10n);
      case _CircleAction.delete:
        await _delete(anchor);
      case _CircleAction.remove:
        await _remove(l10n);
      case null:
        return;
    }
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showRevampDialog<bool>(
      context,
      title: l10n.trackDeleteTitle(joined.circle.name),
      body: l10n.quranCircleDeleteBody,
      answers: [
        DialogAnswer(false, l10n.commonCancel),
        DialogAnswer(true, l10n.sharedKhatmDelete, danger: true),
      ],
    );
    if (confirmed != true) return;
    await changeQuranCircle(
      l10n,
      () => QuranCircleService.instance.delete(joined.id),
    );
  }

  Future<void> _remove(AppLocalizations l10n) async {
    final service = QuranCircleService.instance;
    final removed = await service.remove(joined.id);
    if (removed == null) return;
    showToast(
      l10n.sharedKhatmLeft(removed.circle.name),
      actionLabel: l10n.commonUndo,
      onAction: () => unawaited(service.putBack(removed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final circle = joined.circle;
    return CardListRow(
      first: first,
      last: last,
      minHeight: 60,
      title: Text(circle.name),
      subtitle: Text(
        [
          if (joined.isHost) l10n.quranCircleHost,
          quranVerseLabel(circle.place.verse, l10n),
        ].join(' · '),
      ),
      trailing: Builder(
        builder: (anchor) => MoreButton(
          label: l10n.trackMoreOptions,
          onPressed: () => unawaited(_openMenu(anchor)),
        ),
      ),
      onTap: () => pushPageRoute(context, QuranCirclePage(circleId: joined.id)),
    );
  }
}

/// Quran Circle on the Quran screen, under the reader's own Khatms: what it
/// is, or the circle opened last, a tap away.
class QuranCircleEntryRow extends StatelessWidget {
  const QuranCircleEntryRow({super.key, this.first = true});

  /// Whether it tops its card.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: QuranCircleService.instance,
      builder: (context, _) {
        final latest = QuranCircleService.instance.joined.firstOrNull?.circle;
        return CardListRow(
          first: first,
          last: true,
          minHeight: 60,
          leading: OutlineIcon(
            OutlineGlyph.reciter,
            size: 24,
            color: colors.accent,
          ),
          title: Text(l10n.quranCircleTitle),
          subtitle: Text(
            latest == null
                ? l10n.quranCircleIntro
                : '${latest.name}: '
                      '${quranVerseLabel(latest.place.verse, l10n)}',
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
          onTap: () => pushPageRoute(context, const QuranCirclesPage()),
        );
      },
    );
  }
}
