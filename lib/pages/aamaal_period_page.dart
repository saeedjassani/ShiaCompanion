import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/hijri_l10n.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../services/aamaal_plans_repository.dart';
import '../services/daily_aamaal_store.dart';
import '../services/zikr_translations.dart';
import '../utils/aamaal_occasions.dart';
import '../widgets/aamaal_plan_card.dart';
import '../widgets/aamaal_widgets.dart';
import '../widgets/khatm_row.dart';
import '../widgets/page_chrome.dart';

/// A month with daily aamaal: the last days as rings, the picked day's acts
/// and its night's, and what is for any time in the month.
class AamaalPeriodPage extends StatefulWidget {
  const AamaalPeriodPage({super.key, required this.planId, this.end});

  final String planId;

  /// The last day of a month gone by; null for the one that is on.
  final DateTime? end;

  @override
  State<AamaalPeriodPage> createState() => _AamaalPeriodPageState();
}

class _AamaalPeriodPageState extends State<AamaalPeriodPage> {
  final DailyAamaalStore _store = DailyAamaalStore.instance;

  /// The day on show; null for today.
  DateTime? _picked;
  int _weeksBack = 0;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Aamaal Month Page'));
  }

  ({int done, int total}) _progressOn(AamaalPlan plan, DateTime date) {
    final day = aamaalPeriodDay(plan, date);
    if (day == null) return (done: 0, total: 0);
    return aamaalProgressOf([
      ...day.dayActs,
      ...day.nightActs,
    ], _store.state.occasion(day.key));
  }

  @override
  Widget build(BuildContext context) {
    final repository = AamaalPlansRepository.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([
        _store,
        repository,
        ZikrTranslations.instance,
        zikrIndexReady,
      ]),
      builder: (context, _) {
        final l10n = context.l10n;
        final gutter = pageGutter(context);
        final plan = repository.plans.periods
            .where((plan) => plan.id == widget.planId)
            .firstOrNull;
        if (plan == null) {
          return const LargeTitlePage(title: '', slivers: []);
        }
        final today = _store.today;
        final end = widget.end ?? today;
        final isPast = end != today;
        final date = _picked ?? end;
        final day = aamaalPeriodDay(plan, date);

        Widget section(String label, List<AamaalAct> acts, String key) =>
            SliverPadding(
              padding: gutter.copyWith(bottom: 18),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GroupLabel(label),
                    const SizedBox(height: 8),
                    AamaalActsCard(
                      key: ValueKey('$key/$label'),
                      acts: acts,
                      storeKey: key,
                    ),
                  ],
                ),
              ),
            );

        final fasts = plan.acts.any((act) => act.kind == AamaalActKind.fast)
            ? aamaalFastsKept(
                repository.plans,
                plan,
                end,
                _store.state.occasion,
              )
            : 0;
        // Whether the week before the one on show has a day of the month.
        final earlier = DateTime(
          end.year,
          end.month,
          end.day - _weeksBack * 7 - 7,
        );

        return LargeTitlePage(
          title: isPast && day != null
              ? '${plan.name} ${localizeDigits('${day.hijri.hYear}', l10n)}'
              : plan.name,
          subtitle: civilDayMonth(date, l10n, true),
          slivers: [
            SliverPadding(
              padding: gutter.copyWith(bottom: 14),
              sliver: SliverToBoxAdapter(
                child: AamaalWeekCard(
                  progressOn: (date) => _progressOn(plan, date),
                  isStartedOn: (date) {
                    final day = aamaalPeriodDay(plan, date);
                    return day != null &&
                        _store.state.occasion(day.key).marks.isNotEmpty;
                  },
                  today: today,
                  end: end,
                  picked: date,
                  weeksBack: _weeksBack,
                  onPick: (date) =>
                      setState(() => _picked = date == end ? null : date),
                  onEarlier: aamaalPeriodDay(plan, earlier) == null
                      ? null
                      : () => setState(() => _weeksBack++),
                  onLater: _weeksBack == 0
                      ? null
                      : () => setState(() => _weeksBack--),
                ),
              ),
            ),
            if (day == null)
              SliverPadding(
                padding: gutter.copyWith(bottom: 18),
                sliver: SliverToBoxAdapter(
                  child: AamaalNote(l10n.aamaalNotInMonth),
                ),
              )
            else ...[
              if (day.dayActs.isNotEmpty)
                section(l10n.aamaalEachDay, day.dayActs, day.key),
              if (day.nightActs.isNotEmpty)
                section(l10n.aamaalEachNight, day.nightActs, day.key),
              if (day.monthActs.isNotEmpty)
                section(l10n.aamaalAnyTime, day.monthActs, day.monthKey),
            ],
            // Reading the Quran through is what many set out to do in a month.
            if (!isPast)
              SliverPadding(
                padding: gutter.copyWith(bottom: 18),
                sliver: const SliverToBoxAdapter(
                  child: CardList(
                    children: [KhatmRow(first: true, last: true)],
                  ),
                ),
              ),
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (fasts > 0)
                      AamaalNote(
                        localizeDigits(
                          isPast
                              ? l10n.aamaalHistoryFasts(fasts)
                              : l10n.aamaalFastsKept(fasts),
                          l10n,
                        ),
                      ),
                    AamaalNote(l10n.aamaalRecommendedNote),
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
