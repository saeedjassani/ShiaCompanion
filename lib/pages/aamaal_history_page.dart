import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../models/daily_aamaal.dart';
import '../services/aamaal_plans_repository.dart';
import '../services/daily_aamaal_store.dart';
import '../utils/aamaal_occasions.dart';
import '../widgets/outline_icon.dart';
import '../widgets/page_chrome.dart';
import 'aamaal_calendar_page.dart';
import 'aamaal_period_page.dart';

/// A month of a past or present year, as far as it was ticked.
typedef _Month = ({AamaalPlan plan, DateTime end, int days, int fasts});

/// What was ticked in earlier nights, days and months, by Hijri year: each
/// opens as it was. One with nothing ticked is not listed.
class AamaalHistoryPage extends StatefulWidget {
  const AamaalHistoryPage({super.key});

  @override
  State<AamaalHistoryPage> createState() => _AamaalHistoryPageState();
}

class _AamaalHistoryPageState extends State<AamaalHistoryPage> {
  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Aamaal History Page'));
    unawaited(DailyAamaalStore.instance.sync());
  }

  /// Latest year first, and in each the latest first.
  static List<(int, List<_Month>, List<AamaalOccurrence>)> _years(
    AamaalPlans plans,
    DailyAamaal state,
    DateTime today,
  ) {
    final years = <int, Map<String, List<String>>>{};
    for (final MapEntry(:key, value: marks) in state.occasions.entries) {
      final year = int.tryParse(key.split('/').first);
      final plan = plans.planOf(key);
      if (year == null || plan == null || !marks.hasAnyDone) continue;
      ((years[year] ??= {})[plan.id] ??= []).add(key);
    }
    return [
      for (final year in years.keys.toList()..sort((a, b) => b - a))
        (
          year,
          [
            for (final plan in plans.periods)
              if (years[year]![plan.id] case final keys?)
                if (aamaalPeriodEnd(plan, year, today) case final end?)
                  (
                    plan: plan,
                    end: end,
                    // The month's own key has what is for any time in it.
                    days: keys
                        .where(
                          (key) =>
                              key.split('/').length > 2 &&
                              state.occasion(key).doneCount > 0,
                        )
                        .length,
                    fasts: aamaalFastsKept(plans, plan, end, state.occasion),
                  ),
          ]..sort((a, b) => b.end.compareTo(a.end)),
          [
            for (final plan in plans.occasions)
              for (final key in years[year]![plan.id] ?? const <String>[])
                ?aamaalOccurrenceOf(plans, key),
          ]..sort((a, b) => b.date.compareTo(a.date)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final repository = AamaalPlansRepository.instance;
    final store = DailyAamaalStore.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([repository, store]),
      builder: (context, _) {
        final l10n = context.l10n;
        final gutter = pageGutter(context);
        final years = _years(repository.plans, store.state, store.today);
        return LargeTitlePage(
          title: l10n.aamaalHistoryTitle,
          subtitle: l10n.aamaalHistorySubtitle,
          slivers: [
            if (years.isEmpty)
              SliverPadding(
                padding: gutter,
                sliver: SliverToBoxAdapter(
                  child: EmptyStateCard(
                    glyph: OutlineGlyph.checklist,
                    title: l10n.aamaalHistoryEmptyTitle,
                    body: l10n.aamaalHistoryEmptyBody,
                  ),
                ),
              ),
            for (final (year, months, occasions) in years)
              SliverPadding(
                padding: gutter.copyWith(bottom: 18),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GroupLabel(
                        l10n.homeHijriYear(localizeDigits('$year', l10n)),
                      ),
                      const SizedBox(height: 8),
                      if (months.isNotEmpty) ...[
                        CardList(
                          children: [
                            for (final (i, month) in months.indexed)
                              _MonthRow(
                                month: month,
                                first: i == 0,
                                last: i == months.length - 1,
                              ),
                          ],
                        ),
                        if (occasions.isNotEmpty) const SizedBox(height: 10),
                      ],
                      if (occasions.isNotEmpty)
                        AamaalOccasionList(occurrences: occasions),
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

class _MonthRow extends StatelessWidget {
  const _MonthRow({
    required this.month,
    required this.first,
    required this.last,
  });

  final _Month month;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = [
      if (month.days > 0) l10n.aamaalHistoryDays(month.days),
      if (month.fasts > 0) l10n.aamaalHistoryFasts(month.fasts),
    ];
    return CardListRow(
      first: first,
      last: last,
      title: Text(month.plan.name),
      subtitle: counts.isEmpty
          ? null
          : Text(localizeDigits(counts.join(' · '), l10n)),
      onTap: () => unawaited(
        pushPageRoute(
          context,
          AamaalPeriodPage(planId: month.plan.id, end: month.end),
        ),
      ),
    );
  }
}
