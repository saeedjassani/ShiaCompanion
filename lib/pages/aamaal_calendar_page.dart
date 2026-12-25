import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/aamaal_plans_repository.dart';
import '../services/daily_aamaal_store.dart';
import '../utils/aamaal_labels.dart';
import '../utils/aamaal_occasions.dart';
import '../utils/zikr_occasions.dart';
import '../widgets/aamaal_plan_card.dart';
import '../widgets/page_chrome.dart';
import 'aamaal_occasion_page.dart';

/// Rows for [occurrences], each opening its page.
class AamaalOccasionList extends StatelessWidget {
  const AamaalOccasionList({super.key, required this.occurrences});

  final List<AamaalOccurrence> occurrences;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = DailyAamaalStore.instance;
    return CardList(
      children: [
        for (final (i, occurrence) in occurrences.indexed)
          CardListRow(
            first: i == 0,
            last: i == occurrences.length - 1,
            title: Text(occurrence.plan.name),
            subtitle: Text(
              [
                ?aamaalOccasionNote(occurrence, l10n),
                aamaalCivilDate(occurrence, l10n),
                if (store.state.occasion(occurrence.key).doneCount > 0)
                  () {
                    final progress = aamaalProgressOf(
                      occurrence.plan.acts,
                      store.state.occasion(occurrence.key),
                    );
                    return aamaalProgressText(
                      progress.done,
                      progress.total,
                      l10n,
                    );
                  }(),
              ].join(' · '),
            ),
            onTap: () => unawaited(
              pushPageRoute(
                context,
                AamaalOccasionPage(occurrence: occurrence),
              ),
            ),
          ),
      ],
    );
  }
}

/// Every special night and day of the coming year, by Hijri month.
class AamaalCalendarPage extends StatefulWidget {
  const AamaalCalendarPage({super.key});

  @override
  State<AamaalCalendarPage> createState() => _AamaalCalendarPageState();
}

class _AamaalCalendarPageState extends State<AamaalCalendarPage> {
  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Aamaal Calendar Page'));
  }

  @override
  Widget build(BuildContext context) {
    final repository = AamaalPlansRepository.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([repository, DailyAamaalStore.instance]),
      builder: (context, _) {
        final l10n = context.l10n;
        final gutter = pageGutter(context);
        final now = DailyAamaalStore.instance.now;
        final byMonth = <String, List<AamaalOccurrence>>{};
        for (final occurrence in [
          ...currentAamaalOccasions(repository.plans, now),
          ...upcomingAamaalOccasions(repository.plans, now),
        ]) {
          final hijri = occurrence.hijri;
          final month =
              '${zikrMonthName(hijri.hMonth, l10n)} '
              '${localizeDigits('${hijri.hYear}', l10n)}';
          byMonth.putIfAbsent(month, () => []).add(occurrence);
        }
        return LargeTitlePage(
          title: l10n.aamaalAllSpecial,
          slivers: [
            for (final MapEntry(key: month, value: occurrences)
                in byMonth.entries)
              SliverPadding(
                padding: gutter.copyWith(bottom: 18),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GroupLabel(month),
                      const SizedBox(height: 8),
                      AamaalOccasionList(occurrences: occurrences),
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
