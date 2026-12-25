import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../services/analytics_service.dart';
import '../data/uid_title_data.dart';
import '../pages/zikr/zikr_page.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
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

/// One act: a circle that ticks it, and a row that opens how it is done. An
/// act of a night still to come has no circle.
class AamaalActRow extends StatelessWidget {
  const AamaalActRow({
    super.key,
    required this.act,
    required this.done,
    required this.onToggle,
    this.first = false,
    this.last = false,
    this.minHeight = 54,
  });

  final AamaalAct act;
  final bool done;
  final VoidCallback? onToggle;
  final bool first;
  final bool last;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final title = aamaalActTitle(act, l10n);
    final onToggle = this.onToggle;
    final onOpen = aamaalActOpener(context, act);

    Widget? circle;
    if (onToggle != null) {
      circle = SizedBox.square(
        dimension: 48,
        child: Center(child: AamaalTick(done: done)),
      );
      if (onOpen != null) {
        circle = Semantics(
          container: true,
          checked: done,
          label: title,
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
      subtitle: switch (act) {
        AamaalAct(:final arabic?) => Text(
          arabic,
          textDirection: TextDirection.rtl,
          style: ShiaText.secondary,
        ),
        AamaalAct(:final label?) when act.kind != AamaalActKind.custom => Text(
          label,
        ),
        _ => null,
      },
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
