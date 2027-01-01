import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/hijri_l10n.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../models/daily_aamaal.dart';
import '../services/analytics_service.dart';
import '../services/daily_aamaal_store.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
import '../utils/aamaal_occasions.dart';
import '../utils/zikr_occasions.dart';
import 'aamaal_act_row.dart';
import 'app_toast.dart';
import 'outline_icon.dart';
import 'page_chrome.dart';

/// How much of [acts] is done, against its main ones: one more from under
/// More adds to both, so doing extra never looks like falling short. An act
/// done in another's place counts as that one.
({int done, int total}) aamaalProgressOf(
  List<AamaalAct> acts,
  AamaalDay marks,
) {
  final main = acts.where((act) => act.main).isEmpty
      ? acts
      : acts.where((act) => act.main);
  final extra = acts.where(
    (act) =>
        act.insteadOf == null && !main.contains(act) && marks.isDone(act.id),
  );
  bool isDone(AamaalAct act) =>
      marks.isDone(act.id) || aamaalDoneInstead(acts, act, marks) != null;
  return (
    done: main.where(isDone).length + extra.length,
    total: main.length + extra.length,
  );
}

/// What of [acts] was done in place of [act], if anything.
AamaalAct? aamaalDoneInstead(
  List<AamaalAct> acts,
  AamaalAct act,
  AamaalDay marks,
) => acts
    .where((other) => other.insteadOf == act.id && marks.isDone(other.id))
    .firstOrNull;

void toggleAamaalAct(String key, AamaalAct act, bool done) {
  unawaited(HapticFeedback.selectionClick());
  unawaited(DailyAamaalStore.instance.setOccasionDone(key, act.id, done));
  if (done) _logTicked(key);
}

/// Counts [act] after one more prayer, with Undo for a tap too many; once
/// all are counted, takes the last one back.
void countAfterPrayer(BuildContext context, String key, AamaalAct act) {
  final store = DailyAamaalStore.instance;
  final l10n = context.l10n;
  unawaited(HapticFeedback.selectionClick());
  final wasDone = store.state.occasion(key).isDone(act.id);
  unawaited(store.countAfterPrayer(key, act, wasDone ? -1 : 1));
  if (wasDone) return;
  if (store.state.occasion(key).isDone(act.id)) _logTicked(key);
  final count = store.countAfterPrayers(key, act);
  showToast(
    '${aamaalActTitle(act, l10n)} · '
    '${aamaalCountText(count, act.times!, 0, l10n)}',
    actionLabel: l10n.commonUndo,
    onAction: () => unawaited(store.countAfterPrayer(key, act, -1)),
  );
}

void _logTicked(String key) => unawaited(
  AnalyticsService.feature(
    'aamaal_tracker_ticked',
    label: 'Aamaal Tracker act ticked',
    parameters: {'occasion': key.split('/')[1]},
  ),
);

/// What [occurrence] is known for, or else its Hijri date, unless its name is
/// already that date: "Laylat al-Qadr", "18 Dhul Hijjah", null for "1st of
/// Rajab".
String? aamaalOccasionNote(AamaalOccurrence occurrence, AppLocalizations l10n) {
  final AamaalOccurrence(:plan, :hijri) = occurrence;
  final month = zikrMonthName(hijri.hMonth, l10n);
  if (plan.note != null || plan.name.contains(month)) return plan.note;
  return '${dayOfMonthLabel(hijri.hDay, l10n)} $month';
}

/// When [occurrence] is, by the civil calendar: "Friday 25 June", or
/// "Thursday 24 June, from Maghrib" for a night.
String aamaalCivilDate(AamaalOccurrence occurrence, AppLocalizations l10n) {
  final date = civilDayMonth(occurrence.startsOn, l10n, true);
  return occurrence.isNight ? l10n.aamaalFromMaghrib(date) : date;
}

/// "TONIGHT" or "TODAY", gold as Home's event row is on its day.
class AamaalNowTag extends StatelessWidget {
  const AamaalNowTag({super.key, required this.isNight});

  final bool isNight;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        (isNight ? l10n.homeEventTonight : l10n.commonToday).toUpperCase(),
        maxLines: 1,
        style: ShiaText.caption.copyWith(
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: colors.onGold,
        ),
      ),
    );
  }
}

/// A card of acts to tick: the main ones, and the rest behind a More line.
class AamaalActsCard extends StatefulWidget {
  const AamaalActsCard({
    super.key,
    required this.acts,
    required this.storeKey,
    this.canTick = true,
  });

  final List<AamaalAct> acts;

  /// What the ticks are kept under; see [DailyAamaal.occasions].
  final String storeKey;

  /// False for a night still to come: its acts can be read, not ticked.
  final bool canTick;

  @override
  State<AamaalActsCard> createState() => _AamaalActsCardState();
}

class _AamaalActsCardState extends State<AamaalActsCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final marks = DailyAamaalStore.instance.state.occasion(widget.storeKey);
    final hasMain = widget.acts.any((act) => act.main);
    // One or two left over are simply shown: a line to open them would take
    // as much room.
    //
    // What can be done in place of another is always beside it, and what has
    // been begun stays in sight.
    final rest = widget.acts.where(
      (act) => hasMain && !act.main && act.insteadOf == null,
    );
    final folds = rest.length > 2;
    final shown = [
      for (final act in widget.acts)
        if (!folds ||
            _open ||
            act.main ||
            act.insteadOf != null ||
            marks.isDone(act.id) ||
            marks.countOf(act.id) > 0)
          act,
    ];
    final hidden = widget.acts.length - shown.length;
    final showsToggle = folds && (_open || hidden > 0);

    return CardList(
      children: [
        for (final (i, act) in shown.indexed)
          AamaalActRow(
            key: ValueKey(act.id),
            act: act,
            storeKey: widget.storeKey,
            canTick: widget.canTick,
            first: i == 0,
            last: i == shown.length - 1 && !showsToggle,
          ),
        if (showsToggle)
          Semantics(
            button: true,
            child: CardListRow(
              last: true,
              minHeight: 48,
              title: Text(
                _open ? l10n.aamaalFewer : aamaalMoreText(hidden, l10n),
              ),
              titleStyle: ShiaText.body.copyWith(fontWeight: FontWeight.w600),
              trailing: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
                child: RotatedBox(
                  quarterTurns: _open ? 2 : 0,
                  child: OutlineIcon(
                    OutlineGlyph.chevronDown,
                    size: 18,
                    color: colors.accent,
                    strokeWidth: 2.2,
                  ),
                ),
              ),
              onTap: () => setState(() => _open = !_open),
            ),
          ),
      ],
    );
  }
}
