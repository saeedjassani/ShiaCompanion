import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../data/uid_title_data.dart';
import '../models/aamaal_plan.dart';
import '../pages/aamaal_counter_page.dart';
import '../services/analytics_service.dart';
import '../services/daily_aamaal_store.dart';
import '../pages/zikr/zikr_page.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
import 'aamaal_plan_card.dart' show countAfterPrayer, toggleAamaalAct;
import 'aamaal_tick.dart';
import 'outline_icon.dart';
import 'page_chrome.dart';

/// Opens where [act] is written out: its own text, or the tab that explains
/// it. Null when there is nothing to open.
VoidCallback? aamaalActOpener(BuildContext context, AamaalAct act) {
  final uid = act.opensUid;
  final title = items[uid];
  if (uid == null || title is! String) return null;
  return () => pushPageRoute(
    context,
    ZikrPage(
      UidTitleData(uid, title),
      source: ZikrOpenSource.aamaalTracker,
      initialTab: act.openTab,
    ),
  );
}

/// One act: a circle that ticks it, or counts one said after each prayer, and a row that opens how it is done, or
/// the counter of one said many times over. An act of a night still to come
/// has no circle, and is only read.
class AamaalActRow extends StatelessWidget {
  const AamaalActRow({
    super.key,
    required this.act,
    required this.storeKey,
    this.canTick = true,
    this.first = false,
    this.last = false,
    this.minHeight = 54,
  });

  final AamaalAct act;

  /// What its tick is kept under.
  final String storeKey;
  final bool canTick;
  final bool first;
  final bool last;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final title = aamaalActTitle(act, l10n);
    final store = DailyAamaalStore.instance;
    final marks = store.state.occasion(storeKey);
    final done = marks.isDone(act.id);
    final afterPrayers = act.isAfterEachPrayer;
    final onToggle = !canTick
        ? null
        : afterPrayers
        ? () => countAfterPrayer(context, storeKey, act)
        : () => toggleAamaalAct(storeKey, act, !done);
    final onOpen = act.isCounted && canTick
        ? () => pushPageRoute(
            context,
            AamaalCounterPage(act: act, storeKey: storeKey),
          )
        : aamaalActOpener(context, act);
    // None for an act this build does not count, whatever is stored.
    final count = afterPrayers
        ? store.countAfterPrayers(storeKey, act)
        : act.times == null
        ? 0
        : marks.countOf(act.id);
    final label = act.kind == AamaalActKind.custom ? null : act.label;
    // A counter shows the words of anything longer than a line of dhikr.
    final arabic = label == null && act.kind != AamaalActKind.custom
        ? act.arabic
        : null;

    Widget? circle;
    if (onToggle != null) {
      circle = SizedBox.square(
        dimension: 48,
        child: Center(
          child: AamaalTick(
            done: done,
            count: afterPrayers ? count : 0,
            goal: afterPrayers ? act.times! : 1,
          ),
        ),
      );
      if (onOpen != null) {
        circle = Semantics(
          container: true,
          checked: afterPrayers ? null : done,
          button: afterPrayers ? true : null,
          label: title,
          value: afterPrayers
              ? aamaalCountText(count, act.times!, 0, l10n)
              : null,
          excludeSemantics: true,
          onTap: onToggle,
          child: InkResponse(onTap: onToggle, radius: 24, child: circle),
        );
      }
      // The 48 px target reaches the card's edge; the circle itself lines up
      // with other lists' icons.
      circle = Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? 8 : -8,
          0,
        ),
        child: circle,
      );
    }

    final row = CardListRow(
      first: first,
      last: last,
      minHeight: minHeight,
      leading: circle,
      leadingGap: circle == null ? 12 : 0,
      title: Text(title),
      subtitle: arabic == null && label == null && count == 0 && !afterPrayers
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (arabic != null)
                  Text(
                    arabic,
                    textDirection: TextDirection.rtl,
                    style: ShiaText.secondary,
                  ),
                if (label != null) Text(label),
                if (afterPrayers)
                  Text(
                    [
                      l10n.aamaalAfterEachPrayer,
                      if (canTick) aamaalCountText(count, act.times!, 0, l10n),
                    ].join(' · '),
                  )
                else if (count > 0)
                  Text(
                    aamaalCountText(
                      count,
                      act.times!,
                      act.repeat == AamaalRepeat.month
                          ? store.occasionCountToday(storeKey, act)
                          : 0,
                      l10n,
                    ),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.accent,
                    ),
                  ),
              ],
            ),
      trailing: onOpen == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
              child: OutlineIcon(
                OutlineGlyph.chevronRight,
                size: 16,
                color: colors.chevron,
                strokeWidth: 2.4,
              ),
            ),
      onTap: onOpen ?? onToggle,
    );
    return onOpen == null && onToggle != null
        ? MergeSemantics(
            child: Semantics(checked: done, child: row),
          )
        : row;
  }
}
