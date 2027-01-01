import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../l10n/l10n.dart';
import '../../models/prayer_guide.dart';
import '../../services/prayer_guide_repository.dart';
import '../../theme/shia_colors.dart';
import '../../widgets/page_chrome.dart';
import '../ziyarat_guide/ziyarat_guide_widgets.dart';
import 'prayer_guide_widgets.dart';

/// How to do wudu, step by step. The duas recommended around it are a zikr
/// of their own, linked at the end.
class WuduPage extends StatefulWidget {
  const WuduPage({super.key, this.guide});

  /// Injected by tests; otherwise loaded from the bundle.
  final PrayerGuideText? guide;

  @override
  State<WuduPage> createState() => _WuduPageState();
}

class _WuduPageState extends State<WuduPage> {
  late Future<PrayerGuideText> _guide;

  @override
  void initState() {
    super.initState();
    trackScreen('Prayer Guide Wudu');
    _guide = _load();
  }

  Future<PrayerGuideText> _load() => widget.guide != null
      ? Future.value(widget.guide)
      : PrayerGuideRepository.load();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<PrayerGuideText>(
      future: _guide,
      builder: (context, snapshot) {
        final guide = snapshot.data;
        return LargeTitlePage(
          maxWidth: widePageWidth,
          title: l10n.prayerGuideWudu,
          slivers: [
            if (snapshot.hasError)
              SliverPadding(
                padding: pageGutter(context, maxWidth: widePageWidth),
                sliver: SliverToBoxAdapter(
                  child: PrayerGuideLoadError(
                    onRetry: () => setState(() {
                      _guide = _load();
                    }),
                  ),
                ),
              )
            else if (guide != null) ...[
              SliverPadding(
                padding: pageGutter(context, maxWidth: widePageWidth),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    guide.text('wudu.intro'),
                    style: ShiaText.body.copyWith(
                      height: 1.45,
                      color: ShiaColors.of(context).text,
                    ),
                  ),
                ),
              ),
              GuideSection(
                label: l10n.prayerGuideWuduSteps,
                sliver: SliverToBoxAdapter(
                  child: CardList(
                    children: [
                      for (final step in WuduStep.values)
                        _WuduStepRow(step: step, guide: guide),
                    ],
                  ),
                ),
              ),
              GuideSection(
                label: l10n.prayerGuideGoodToKnow,
                sliver: SliverToBoxAdapter(
                  child: GuideTextCard(bullets: guide.list('wudu.note')),
                ),
              ),
              GuideSection(
                label: l10n.prayerGuideWuduBreaks,
                sliver: SliverToBoxAdapter(
                  child: GuideTextCard(bullets: guide.list('wudu.breaks')),
                ),
              ),
              GuideSection(
                label: l10n.prayerGuideWuduDuas,
                sliver: const SliverToBoxAdapter(
                  child: CardList(
                    children: [
                      PrayerGuideZikrRow(
                        uid: PrayerGuideZikr.wuduDuas,
                        first: true,
                        last: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ],
        );
      },
    );
  }
}

class _WuduStepRow extends StatelessWidget {
  const _WuduStepRow({required this.step, required this.guide});

  final WuduStep step;
  final PrayerGuideText guide;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final first = step == WuduStep.values.first;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: first
            ? null
            : BoxDecoration(
                border: Border(top: BorderSide(color: colors.line)),
              ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: colors.tintedNotice,
                shape: const StadiumBorder(),
              ),
              child: Text(
                localizeDigits('${step.index + 1}'),
                style: ShiaText.secondary.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guide.text('wudu.${step.name}.title'),
                    style: ShiaText.cardTitle.copyWith(color: colors.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    guide.text('wudu.${step.name}.text'),
                    style: ShiaText.body.copyWith(
                      height: 1.45,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
