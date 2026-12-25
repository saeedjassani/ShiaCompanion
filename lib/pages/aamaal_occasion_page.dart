import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../services/aamaal_plans_repository.dart';
import '../services/daily_aamaal_store.dart';
import '../services/zikr_translations.dart';
import '../utils/aamaal_occasions.dart';
import '../widgets/aamaal_plan_card.dart';
import '../widgets/aamaal_widgets.dart';
import '../widgets/page_chrome.dart';

/// The aamaal of one special night or day: tonight's, one just passed that
/// can still be ticked, or one to come, to read ahead of.
class AamaalOccasionPage extends StatefulWidget {
  const AamaalOccasionPage({super.key, required this.occurrence});

  final AamaalOccurrence occurrence;

  @override
  State<AamaalOccasionPage> createState() => _AamaalOccasionPageState();
}

class _AamaalOccasionPageState extends State<AamaalOccasionPage> {
  final DailyAamaalStore _store = DailyAamaalStore.instance;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Aamaal Occasion Page'));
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
        final occurrence = widget.occurrence;
        // In the language now shown, which may have changed under the page.
        final AamaalPlan plan = repository.plans.occasions.firstWhere(
          (plan) => plan.id == occurrence.plan.id,
          orElse: () => occurrence.plan,
        );
        final hasBegun = hasAamaalOccasionBegun(occurrence, _store.now);
        return LargeTitlePage(
          title: plan.name,
          subtitle: [
            ?aamaalOccasionNote(occurrence, l10n),
            aamaalCivilDate(occurrence, l10n),
          ].join(' · '),
          slivers: [
            if (hasBegun)
              SliverPadding(
                padding: gutter.copyWith(bottom: 8),
                sliver: SliverToBoxAdapter(
                  child: AamaalProgressLine(
                    progress: aamaalProgressOf(
                      plan.acts,
                      _store.state.occasion(occurrence.key),
                    ),
                  ),
                ),
              ),
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(
                child: AamaalActsCard(
                  acts: plan.acts,
                  storeKey: occurrence.key,
                  canTick: hasBegun,
                ),
              ),
            ),
            SliverPadding(
              padding: gutter.copyWith(top: 14),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!hasBegun) AamaalNote(l10n.aamaalNotYet),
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
