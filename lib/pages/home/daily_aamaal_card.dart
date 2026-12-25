import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/daily_aamaal.dart';
import '../../services/analytics_service.dart';
import '../../services/daily_aamaal_store.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/aamaal_day.dart';
import '../../utils/aamaal_labels.dart';
import '../../widgets/aamaal_tick.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import 'home_section.dart';

/// The day's checklist on Home, under Today: every line a circle to tap,
/// with nothing to open first. To someone without a list it offers one,
/// until they start it or close the offer.
class DailyAamaalCard extends StatefulWidget {
  const DailyAamaalCard({super.key, required this.onOpen, this.topSpacing = 0});

  /// Opens the checklist's own page.
  final VoidCallback onOpen;

  /// Space above the card, only when it shows.
  final double topSpacing;

  @override
  State<DailyAamaalCard> createState() => _DailyAamaalCardState();
}

class _DailyAamaalCardState extends State<DailyAamaalCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Moves on by itself at Fajr, and as each prayer's time comes.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    unawaited(DailyAamaalStore.instance.start());
    showToast(context.l10n.aamaalStartedToast);
  }

  void _dismiss() {
    unawaited(DailyAamaalStore.instance.dismissInvite());
    unawaited(
      AnalyticsService.feature(
        'daily_aamaal_invite_dismissed',
        label: 'Daily Aamaal invite dismissed',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        DailyAamaalStore.instance,
        ZikrTranslations.instance,
      ]),
      builder: (context, _) {
        final store = DailyAamaalStore.instance;
        final Widget card;
        if (store.showsInvite) {
          card = _Invite(onStart: _start, onDismiss: _dismiss);
        } else {
          if (!store.state.isStarted || !store.showsOnHome) {
            return const SizedBox.shrink();
          }
          final day = store.today;
          final items = store.state.itemsOn(day);
          if (items.isEmpty) return const SizedBox.shrink();
          card = _Checklist(day: day, items: items, onOpen: widget.onOpen);
        }
        return Padding(
          padding: EdgeInsets.only(top: widget.topSpacing),
          child: card,
        );
      },
    );
  }
}

class _Invite extends StatelessWidget {
  const _Invite({required this.onStart, required this.onDismiss});

  final VoidCallback onStart;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return Semantics(
      container: true,
      child: HomeCard(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.dailyAamaalTitle,
                            style: ShiaText.cardTitle.copyWith(
                              color: colors.text,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.aamaalInviteBody,
                          style: ShiaText.secondary.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  onPressed: onDismiss,
                  icon: OutlineIcon(
                    OutlineGlyph.close,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: PageButton(
                label: l10n.aamaalInviteStart,
                filled: true,
                onPressed: onStart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({
    required this.day,
    required this.items,
    required this.onOpen,
  });

  final DateTime day;
  final List<AamaalItem> items;
  final VoidCallback onOpen;

  /// The narrowest a circle's cell is: five across on a phone, so the five
  /// prayers make a row of their own.
  static const double _cellWidth = 58;

  /// How many Home shows before leaving the rest to the page.
  static const int _maxCells = 10;

  @override
  Widget build(BuildContext context) {
    final store = DailyAamaalStore.instance;
    final now = store.now;
    final times = aamaalPrayerTimesOn(day);
    final progress = store.state.progressOn(day, current: true);
    final marks = store.state.day(day);
    final shown = items.length > _maxCells
        ? items.take(_maxCells - 1).toList()
        : items;

    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(progress: progress, onOpen: onOpen),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Fewer across at a larger text size, so names stay whole.
                final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
                final fit = constraints.maxWidth ~/ (_cellWidth * scale);
                final columns = fit.clamp(2, fit >= 8 ? 8 : 5);
                final cells = [
                  for (final item in shown)
                    _Cell(
                      item: item,
                      done: marks.isDone(item.id),
                      open: aamaalIsOpen(item.id, times, now),
                      day: day,
                    ),
                  if (shown.length < items.length)
                    _MoreCell(
                      count: items.length - shown.length,
                      onTap: onOpen,
                    ),
                ];
                return Column(
                  children: [
                    for (var i = 0; i < cells.length; i += columns)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var j = i; j < i + columns; j++)
                            Expanded(
                              child: j < cells.length
                                  ? cells[j]
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.progress, required this.onOpen});

  final ({int done, int total}) progress;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final allDone = progress.done == progress.total;
    return MergeSemantics(
      child: Semantics(
        button: true,
        header: true,
        child: InkWell(
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    // The count goes under the title where both do not fit
                    // on a line: a long language, or large text.
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          l10n.dailyAamaalTitle,
                          style: ShiaText.cardTitle.copyWith(
                            color: colors.text,
                          ),
                        ),
                        Text(
                          allDone
                              ? l10n.aamaalAllDone
                              : l10n.aamaalProgress(
                                  progress.done,
                                  progress.total,
                                ),
                          style: ShiaText.secondary.copyWith(
                            color: allDone ? colors.success : colors.textMuted,
                            fontWeight: allDone
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  OutlineIcon(
                    OutlineGlyph.chevronRight,
                    size: 16,
                    color: colors.chevron,
                    strokeWidth: 2.4,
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

class _Cell extends StatelessWidget {
  const _Cell({
    required this.item,
    required this.done,
    required this.open,
    required this.day,
  });

  final AamaalItem item;
  final bool done;

  /// False for a prayer whose time has not come: drawn lighter, but it can
  /// still be ticked.
  final bool open;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    void toggle() {
      unawaited(HapticFeedback.selectionClick());
      unawaited(DailyAamaalStore.instance.setDone(item.id, day, !done));
    }

    return Semantics(
      container: true,
      checked: done,
      label: aamaalTitle(item, l10n),
      excludeSemantics: true,
      onTap: toggle,
      child: InkWell(
        onTap: toggle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
          child: Column(
            children: [
              AamaalTick(done: done, faint: !open, size: 34),
              const SizedBox(height: 6),
              Text(
                aamaalShortTitle(item, l10n),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: ShiaText.caption.copyWith(
                  color: open || done ? colors.text : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The last cell of a long list: how many more there are, on the page.
class _MoreCell extends StatelessWidget {
  const _MoreCell({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Semantics(
      container: true,
      button: true,
      label: context.l10n.aamaalMore(count),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
          child: Column(
            children: [
              SizedBox.square(
                dimension: 34,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.well,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: OutlineIcon(
                      OutlineGlyph.more,
                      size: 18,
                      color: colors.accent,
                      strokeWidth: 2.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.aamaalMore(count),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: ShiaText.caption.copyWith(color: colors.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
