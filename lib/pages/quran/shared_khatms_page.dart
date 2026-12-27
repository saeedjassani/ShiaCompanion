import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../l10n/l10n.dart';
import '../../models/shared_khatm.dart';
import '../../services/shared_khatm_service.dart';
import '../../theme/shia_colors.dart';
import '../../utils/deep_links.dart';
import '../../utils/web_route_sync.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/responsive_content.dart' show compactContentWidth;
import 'shared_khatm_page.dart';
import 'shared_khatm_sheets.dart';

/// What a `/khatm/...` link opens: the khatm it names, or the list.
Widget sharedKhatmDestination(DeepLinkTarget target) => target.segments.isEmpty
    ? const SharedKhatmsPage()
    : SharedKhatmPage(khatmId: target.segments.first);

/// Khatm Together: the shared khatms the reader has started or opened, and
/// the way to start one.
class SharedKhatmsPage extends StatefulWidget {
  const SharedKhatmsPage({super.key});

  @override
  State<SharedKhatmsPage> createState() => _SharedKhatmsPageState();
}

class _SharedKhatmsPageState extends State<SharedKhatmsPage>
    with WebRoutePathSync<SharedKhatmsPage> {
  @override
  String get webRoutePath => khatmDeepLinkPath;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Khatm Together Page'));
    unawaited(SharedKhatmService.instance.refresh());
  }

  Future<void> _start() async {
    final started = await showSharedKhatmForm(context);
    if (started == null || !mounted) return;
    await pushPageRoute(
      context,
      SharedKhatmPage(khatmId: started.id, justStarted: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = pageGutter(context, maxWidth: compactContentWidth);
    return ListenableBuilder(
      listenable: SharedKhatmService.instance,
      builder: (context, _) {
        final khatms = SharedKhatmService.instance.joined;
        return LargeTitlePage(
          title: l10n.sharedKhatmTitle,
          subtitle: khatms.isEmpty ? null : l10n.sharedKhatmIntro,
          maxWidth: compactContentWidth,
          slivers: [
            SliverPadding(
              padding: gutter.copyWith(top: 4),
              sliver: SliverToBoxAdapter(
                child: khatms.isEmpty
                    ? EmptyStateCard(
                        glyph: OutlineGlyph.people,
                        title: l10n.sharedKhatmIntro,
                        body: l10n.sharedKhatmEmptyBody,
                        actionLabel: l10n.sharedKhatmStart,
                        onAction: _start,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CardList(
                            children: [
                              for (final (i, khatm) in khatms.indexed)
                                _KhatmRow(
                                  joined: khatm,
                                  first: i == 0,
                                  last: i == khatms.length - 1,
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          PageButton(
                            label: l10n.sharedKhatmStart,
                            glyph: OutlineGlyph.plus,
                            onPressed: _start,
                          ),
                        ],
                      ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        );
      },
    );
  }
}

/// "12 of 30 juz read · Your juz: 7, 12" - where [joined] stands, for a row
/// that leads to it.
String sharedKhatmSummary(JoinedKhatm joined, AppLocalizations l10n) {
  final khatm = joined.khatm;
  if (khatm.isComplete) return l10n.statsKhatmComplete;
  final mine = joined.myUnreadJuz;
  return [
    l10n.sharedKhatmProgress(khatm.doneCount, sharedKhatmJuzCount),
    if (mine.isNotEmpty) l10n.sharedKhatmYourJuzList(juzListLabel(mine, l10n)),
  ].join(' · ');
}

class _KhatmRow extends StatelessWidget {
  const _KhatmRow({
    required this.joined,
    required this.first,
    required this.last,
  });

  final JoinedKhatm joined;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final khatm = joined.khatm;
    return CardListRow(
      first: first,
      last: last,
      minHeight: 64,
      title: Text(khatm.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(sharedKhatmSummary(joined, context.l10n)),
          const SizedBox(height: 6),
          SharedKhatmBar(khatm: khatm, height: 4),
          const SizedBox(height: 2),
        ],
      ),
      trailing: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
        child: OutlineIcon(
          OutlineGlyph.chevronRight,
          size: 16,
          color: colors.chevron,
          strokeWidth: 2.4,
        ),
      ),
      onTap: () => pushPageRoute(context, SharedKhatmPage(khatmId: joined.id)),
    );
  }
}

/// Khatm Together on the Quran screen, under the reader's own Khatms: what
/// it is, or how the shared khatm opened last stands.
class SharedKhatmEntryCard extends StatefulWidget {
  const SharedKhatmEntryCard({super.key});

  @override
  State<SharedKhatmEntryCard> createState() => _SharedKhatmEntryCardState();
}

class _SharedKhatmEntryCardState extends State<SharedKhatmEntryCard> {
  @override
  void initState() {
    super.initState();
    final service = SharedKhatmService.instance;
    // Only the one it shows.
    unawaited(service.refresh(service.joined.take(1)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: SharedKhatmService.instance,
      builder: (context, _) {
        final latest = SharedKhatmService.instance.joined.firstOrNull;
        return CardList(
          children: [
            CardListRow(
              first: true,
              last: true,
              minHeight: 60,
              leading: OutlineIcon(
                OutlineGlyph.people,
                size: 24,
                color: colors.accent,
              ),
              title: Text(l10n.sharedKhatmTitle),
              subtitle: Text(
                latest == null
                    ? l10n.sharedKhatmIntro
                    : '${latest.khatm.name}: '
                          '${sharedKhatmSummary(latest, l10n)}',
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
              onTap: () => pushPageRoute(context, const SharedKhatmsPage()),
            ),
          ],
        );
      },
    );
  }
}
