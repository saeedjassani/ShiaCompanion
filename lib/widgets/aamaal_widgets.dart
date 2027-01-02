import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/hijri_l10n.dart';
import '../l10n/l10n.dart';
import '../services/daily_aamaal_store.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
import 'aamaal_tick.dart';
import 'outline_icon.dart';
import 'page_chrome.dart';

/// Seven days as rings, the last of them today or [end], with arrows to the
/// weeks before.
class AamaalWeekCard extends StatelessWidget {
  const AamaalWeekCard({
    super.key,
    required this.progressOn,
    required this.isStartedOn,
    required this.today,
    required this.picked,
    required this.weeksBack,
    required this.onPick,
    required this.onEarlier,
    required this.onLater,
    this.end,
  });

  final ({int done, int total}) Function(DateTime date) progressOn;

  /// Whether anything was ticked on a day at all.
  final bool Function(DateTime date) isStartedOn;
  final DateTime today;

  /// The last day there is, when that is not [today]: of a month gone by.
  final DateTime? end;
  final DateTime picked;
  final int weeksBack;
  final ValueChanged<DateTime> onPick;
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final end = this.end ?? today;
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(end.year, end.month, end.day - weeksBack * 7 - i),
    ];

    Widget arrow(OutlineGlyph glyph, String label, VoidCallback? onTap) =>
        IconButton(
          tooltip: label,
          onPressed: onTap,
          icon: OutlineIcon(
            glyph,
            size: 20,
            color: onTap == null ? colors.line : colors.accent,
            strokeWidth: 2.2,
          ),
        );

    return CardList(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Row(
            children: [
              arrow(
                OutlineGlyph.chevronLeft,
                l10n.aamaalEarlierDays,
                onEarlier,
              ),
              Expanded(
                child: Text(
                  weeksBack == 0 && end == today
                      ? l10n.aamaalLastSevenDays
                      : '${civilDayMonth(days.first, l10n)} – '
                            '${civilDayMonth(days.last, l10n)}',
                  textAlign: TextAlign.center,
                  style: ShiaText.secondary.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ),
              arrow(OutlineGlyph.chevronRight, l10n.aamaalLaterDays, onLater),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
          child: Row(
            children: [
              for (final date in days)
                Expanded(
                  child: _DayButton(
                    date: date,
                    isToday: date == today,
                    selected: date == picked,
                    progress: progressOn(date),
                    started: isStartedOn(date),
                    onTap: () => onPick(date),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.date,
    required this.isToday,
    required this.selected,
    required this.progress,
    required this.started,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final bool selected;
  final ({int done, int total}) progress;

  /// Whether anything was ticked that day at all.
  final bool started;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final name = isToday ? l10n.commonToday : civilDayMonth(date, l10n, true);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: started
          ? l10n.aamaalDaySemantics(
              name,
              aamaalProgressText(progress.done, progress.total, l10n),
            )
          : name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.selectedTint : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    shortWeekdayName(date.weekday, l10n),
                    style: ShiaText.caption.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      color: isToday ? colors.accent : colors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AamaalDayRing(
                day: date.day,
                progress: progress.total == 0
                    ? 0
                    : progress.done / progress.total,
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "3 of 8 done", or the day's dua once it all is.
class AamaalProgressLine extends StatelessWidget {
  const AamaalProgressLine({super.key, required this.progress});

  final ({int done, int total}) progress;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final allDone = progress.done == progress.total;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Semantics(
        liveRegion: true,
        child: Text(
          allDone
              ? l10n.aamaalAllDoneLine
              : aamaalProgressText(progress.done, progress.total, l10n),
          style: ShiaText.secondary.copyWith(
            fontWeight: FontWeight.w600,
            color: allDone ? colors.success : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class AamaalNote extends StatelessWidget {
  const AamaalNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Text(
        text,
        style: ShiaText.caption.copyWith(
          color: ShiaColors.of(context).textMuted,
        ),
      ),
    );
  }
}

/// A note with something to do about it.
class AamaalNoteAction extends StatelessWidget {
  const AamaalNoteAction({
    super.key,
    required this.text,
    required this.action,
    required this.onAction,
  });

  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: ShiaText.caption.copyWith(
                color: ShiaColors.of(context).textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Large text wraps the action rather than squeezing the note out.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: PageTextAction(label: action, onPressed: onAction),
          ),
        ],
      ),
    );
  }
}

/// Whether the reader's daily list shows on Home; its line in a card, the
/// last one. Called [label], or by the list's own name.
class DailyAamaalHomeSwitch extends StatelessWidget {
  const DailyAamaalHomeSwitch({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = DailyAamaalStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final isClosed = store.isListClosedForToday;
        return CardSwitchRow(
          label: label ?? l10n.dailyAamaalTitle,
          hint: store.showsOnHome && isClosed ? l10n.aamaalHiddenForNow : null,
          value: store.showsOnHome && !isClosed,
          onChanged: (value) => unawaited(store.setShownOnHome(value)),
          last: true,
        );
      },
    );
  }
}
