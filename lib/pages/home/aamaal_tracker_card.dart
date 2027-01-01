import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../l10n/l10n.dart';
import '../../models/aamaal_plan.dart';
import '../../services/aamaal_plans_repository.dart';
import '../../services/daily_aamaal_store.dart';
import '../../services/location_service.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/aamaal_labels.dart';
import '../../utils/aamaal_occasions.dart';
import '../../widgets/aamaal_act_row.dart';
import '../../widgets/aamaal_plan_card.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import 'home_section.dart';

/// Tonight's or today's aamaal on Home, when it is a special one; otherwise
/// the month's, in Rajab, Shaban, Ramazan and the first ten days of Dhul
/// Hijjah. Nothing at all the rest of the year.
///
/// At Maghrib a special day gives way to the month's night, unless it has a
/// fast, which is ticked once it is over, or no month has anything for the
/// night: then it stays until midnight.
class AamaalTrackerCard extends StatefulWidget {
  const AamaalTrackerCard({
    super.key,
    required this.onOpen,
    this.topSpacing = 0,
  });

  final VoidCallback onOpen;

  /// Space above the card, only when it shows.
  final double topSpacing;

  /// The most acts it shows; the rest are on the page.
  static const int maxActs = 4;

  @override
  State<AamaalTrackerCard> createState() => _AamaalTrackerCardState();
}

/// What the card is about.
typedef _Shown = ({
  String name,
  String? note,
  bool? isNight,
  List<AamaalAct> acts,
  String key,
  String closeKey,
});

class _AamaalTrackerCardState extends State<AamaalTrackerCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Moves on by itself at Maghrib and Fajr.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  _Shown? _shown() {
    final store = DailyAamaalStore.instance;
    if (!store.showsTrackerOnHome || !zikrIndexReady.value) return null;
    final plans = AamaalPlansRepository.instance.plans;
    final now = store.now;
    final occasions = [
      for (final occurrence in currentAamaalOccasions(plans, now))
        if (!store.isClosedOnHome(occurrence.key)) occurrence,
    ];
    _Shown ofOccasion(AamaalOccurrence occurrence) => (
      name: occurrence.plan.name,
      note: occurrence.plan.note,
      isNight: occurrence.isNight,
      acts: occurrence.plan.acts,
      key: occurrence.key,
      closeKey: occurrence.key,
    );
    for (final occurrence in occasions) {
      final hasFast = occurrence.plan.acts.any(
        (act) => act.kind == AamaalActKind.fast,
      );
      if (hasFast || !isAamaalDayOver(occurrence, now)) {
        return ofOccasion(occurrence);
      }
    }
    for (final day in currentAamaalPeriods(plans, now)) {
      final acts = day.actsAt(now);
      if (acts.isEmpty || store.isClosedOnHome(day.monthKey)) continue;
      return (
        name: day.plan.name,
        note: null,
        isNight: null,
        acts: acts,
        key: day.key,
        closeKey: day.monthKey,
      );
    }
    return occasions.isEmpty ? null : ofOccasion(occasions.first);
  }

  void _close(_Shown shown) {
    final store = DailyAamaalStore.instance;
    unawaited(store.setClosedOnHome(shown.closeKey, true));
    showToast(
      context.l10n.aamaalHiddenFromHome,
      actionLabel: context.l10n.commonUndo,
      onAction: () => store.setClosedOnHome(shown.closeKey, false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        DailyAamaalStore.instance,
        AamaalPlansRepository.instance,
        ZikrTranslations.instance,
        LocationService.instance,
        zikrIndexReady,
      ]),
      builder: (context, _) {
        final shown = _shown();
        if (shown == null) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(top: widget.topSpacing),
          child: _Card(
            shown: shown,
            onOpen: widget.onOpen,
            onClose: () => _close(shown),
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.shown,
    required this.onOpen,
    required this.onClose,
  });

  final _Shown shown;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final marks = DailyAamaalStore.instance.state.occasion(shown.key);
    final progress = aamaalProgressOf(shown.acts, marks);
    final allDone = progress.total > 0 && progress.done == progress.total;
    final main = shown.acts.where((act) => act.main).toList();
    final acts = (main.isEmpty ? shown.acts : main)
        .take(AamaalTrackerCard.maxActs)
        // A day not fasted shows the tasbih said instead.
        .map((act) => aamaalDoneInstead(shown.acts, act, marks) ?? act)
        .toList();

    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Semantics(
                    button: true,
                    header: true,
                    child: InkWell(
                      onTap: onOpen,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          14,
                          12,
                          4,
                          8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // A day's needs no tag: the card stands under
                            // Home's Today.
                            if (shown.isNight ?? false) ...[
                              const AamaalNowTag(isNight: true),
                              const SizedBox(height: 6),
                            ],
                            Text(
                              shown.name,
                              style: ShiaText.cardTitle.copyWith(
                                color: colors.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (shown.note case final note?) note,
                                allDone
                                    ? l10n.aamaalAllDone
                                    : aamaalProgressText(
                                        progress.done,
                                        progress.total,
                                        l10n,
                                      ),
                              ].join(' · '),
                              style: ShiaText.secondary.copyWith(
                                color: allDone
                                    ? colors.success
                                    : colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.aamaalHideFromHome,
                onPressed: onClose,
                icon: OutlineIcon(
                  OutlineGlyph.close,
                  size: 18,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          for (final act in acts)
            AamaalActRow(
              key: ValueKey(act.id),
              act: act,
              storeKey: shown.key,
              minHeight: 48,
            ),
          CardListRow(
            last: true,
            minHeight: 46,
            title: Text(l10n.homeTodaySeeAll),
            titleStyle: ShiaText.secondary.copyWith(
              fontWeight: FontWeight.w600,
            ),
            onTap: onOpen,
          ),
        ],
      ),
    );
  }
}
