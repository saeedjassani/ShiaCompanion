import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../l10n/l10n.dart';
import '../../models/prayer_guide.dart';
import '../../services/analytics_service.dart';
import '../../services/prayer_guide_repository.dart';
import '../../theme/shia_colors.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/prayer_glyph.dart';
import '../list_items.dart';
import '../ziyarat_guide/ziyarat_guide_widgets.dart';
import 'prayer_guide_widgets.dart';
import 'prayer_steps_page.dart';
import 'wudu_page.dart';

/// Learn Namaz (docs/PRAYER_GUIDE.md): the five daily prayers with their
/// rakaat, what comes before and after them, and whose rulings are followed.
class PrayerGuidePage extends StatefulWidget {
  const PrayerGuidePage({super.key, this.guide});

  /// Injected by tests; otherwise loaded from the bundle.
  final PrayerGuideText? guide;

  @override
  State<PrayerGuidePage> createState() => _PrayerGuidePageState();
}

class _PrayerGuidePageState extends State<PrayerGuidePage> {
  late Future<PrayerGuideText> _guide;

  @override
  void initState() {
    super.initState();
    trackScreen('Prayer Guide');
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
          title: l10n.menuPrayerGuide,
          subtitle: l10n.prayerGuideSubtitle,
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
            else if (guide == null)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else
              ..._sections(l10n, guide),
          ],
        );
      },
    );
  }

  List<Widget> _sections(AppLocalizations l10n, PrayerGuideText guide) {
    const prayers = DailyPrayer.values;
    return [
      SliverPadding(
        padding: pageGutter(context, maxWidth: widePageWidth),
        sliver: SliverToBoxAdapter(
          child: Text(
            guide.text('page.intro'),
            style: ShiaText.body.copyWith(
              height: 1.45,
              color: ShiaColors.of(context).text,
            ),
          ),
        ),
      ),
      GuideSection(
        label: l10n.prayerGuideFivePrayers,
        sliver: SliverCardList(
          itemCount: prayers.length,
          itemBuilder: (context, i) => _PrayerRow(
            prayer: prayers[i],
            first: i == 0,
            last: i == prayers.length - 1,
          ),
        ),
      ),
      GuideSection(
        label: l10n.prayerGuideBefore,
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GuideTextCard(
                bullets: guide.list('before'),
                source: ZikrOpenSource.prayerGuide,
              ),
              const SizedBox(height: 10),
              CardList(
                children: [
                  _LinkRow(
                    title: l10n.prayerGuideWudu,
                    subtitle: l10n.prayerGuideWuduSubtitle,
                    first: true,
                    onTap: () {
                      AnalyticsService.feature(
                        'prayer_guide_wudu',
                        label: 'Learn Namaz: wudu',
                      );
                      pushPageRoute(context, const WuduPage());
                    },
                  ),
                  PrayerGuideZikrRow(
                    uid: PrayerGuideZikr.azanAndIqamah,
                    subtitle: l10n.prayerGuideAzanNote,
                    last: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      GuideSection(
        label: l10n.prayerGuideAfter,
        sliver: SliverToBoxAdapter(
          child: CardList(
            children: [
              PrayerGuideZikrRow(
                uid: PrayerGuideZikr.tasbih,
                title: l10n.tasbeehModeZahra,
                initialTab: PrayerGuideZikr.tasbihTab,
                first: true,
              ),
              const PrayerGuideZikrRow(uid: PrayerGuideZikr.generalTaqibaat),
              _LinkRow(
                title: l10n.menuTaqeebat,
                last: true,
                onTap: () =>
                    pushPageRoute(context, ItemList('D', l10n.menuTaqeebat)),
              ),
            ],
          ),
        ),
      ),
      GuideSection(
        label: l10n.prayerGuideGoodToKnow,
        sliver: SliverToBoxAdapter(
          child: GuideTextCard(
            bullets: guide.list('know'),
            source: ZikrOpenSource.prayerGuide,
          ),
        ),
      ),
      GuideSection(
        label: l10n.prayerGuideRulings,
        sliver: SliverToBoxAdapter(
          child: GuideTextCard(
            paragraph: guide.text('page.source'),
            source: ZikrOpenSource.prayerGuide,
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 32)),
    ];
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.first,
    required this.last,
  });

  final DailyPrayer prayer;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final voice = prayer.aloud
        ? l10n.prayerGuideSurahsAloud
        : l10n.prayerGuideSurahsQuiet;
    return CardListRow(
      first: first,
      last: last,
      minHeight: 64,
      leading: PrayerGlyph(
        name: prayer.englishName,
        size: 26,
        color: colors.accent,
      ),
      title: Text(prayerNameIn(l10n, prayer)),
      titleStyle: ShiaText.cardTitle.copyWith(color: colors.text),
      subtitle: Text('${l10n.prayerGuideRakaatCount(prayer.rakaats)} · $voice'),
      trailing: OutlineIcon(
        OutlineGlyph.chevronRight,
        size: 18,
        color: colors.chevron,
      ),
      onTap: () {
        AnalyticsService.feature(
          'prayer_guide_prayer',
          label: 'Learn Namaz: a prayer opened',
          parameters: {'prayer': prayer.name},
        );
        pushPageRoute(context, PrayerStepsPage(prayer: prayer));
      },
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.title,
    this.subtitle,
    required this.onTap,
    this.first = false,
    this.last = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) => CardListRow(
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    first: first,
    last: last,
    trailing: OutlineIcon(
      OutlineGlyph.chevronRight,
      size: 18,
      color: ShiaColors.of(context).chevron,
    ),
    onTap: onTap,
  );
}
