import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../data/uid_title_data.dart';
import '../../data/universal_data.dart';
import '../../l10n/l10n.dart';
import '../../models/prayer_guide.dart';
import '../../services/analytics_service.dart';
import '../../services/prayer_guide_repository.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/quran_script.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/zikr_list_row.dart';
import '../zikr/zikr_content_parser.dart';
import '../zikr/zikr_page.dart';

/// The zikrs the guide links to, by uid.
class PrayerGuideZikr {
  const PrayerGuideZikr._();

  static const String azanAndIqamah = 'F66';
  static const String wuduDuas = 'I4';
  static const String generalTaqibaat = 'D1';

  /// Holds the Tasbih of Lady Fatimah, on the tab [tasbihTab].
  static const String tasbih = 'I9';
  static const int tasbihTab = 0;

  static String taqibaatOf(DailyPrayer prayer) => switch (prayer) {
    DailyPrayer.fajr => 'D3',
    DailyPrayer.zuhr => 'D5',
    DailyPrayer.asr => 'D7',
    DailyPrayer.maghrib => 'D9',
    DailyPrayer.isha => 'D10',
  };
}

String prayerNameIn(AppLocalizations l10n, DailyPrayer prayer) =>
    switch (prayer) {
      DailyPrayer.fajr => l10n.prayerFajr,
      DailyPrayer.zuhr => l10n.prayerZuhr,
      DailyPrayer.asr => l10n.prayerAsr,
      DailyPrayer.maghrib => l10n.prayerMaghrib,
      DailyPrayer.isha => l10n.prayerIsha,
    };

/// Everything a step can show: the guide in the app's language, what the
/// recitations mean in the reader's translation language, and the surahs as
/// the reader shows them.
class PrayerGuideContent {
  const PrayerGuideContent({
    required this.guide,
    required this.meanings,
    this.surahs = const {},
  });

  final PrayerGuideText guide;
  final PrayerGuideText meanings;
  final Map<String, GuideSurah> surahs;

  static Future<PrayerGuideContent> load(AssetBundle bundle) async {
    final translations = ZikrTranslations.instance;
    final (guide, meanings, fatihah, qadr, ikhlas) = await (
      PrayerGuideRepository.load(),
      PrayerGuideRepository.load(languageCode: translations.language.code),
      GuideSurah.load('A5', bundle),
      GuideSurah.load('A101', bundle),
      GuideSurah.load('A116', bundle),
    ).wait;
    return PrayerGuideContent(
      guide: guide,
      meanings: meanings,
      surahs: {'A5': fatihah, 'A101': qadr, 'A116': ikhlas},
    );
  }
}

/// A surah from the app's own Quran text and translation.
class GuideSurah {
  const GuideSurah(this.content, this.fontFamily);

  final ParsedZikrContent content;
  final String fontFamily;

  static Future<GuideSurah> load(String uid, AssetBundle bundle) async {
    final translations = ZikrTranslations.instance;
    final document = await applyQuranScript(
      uid,
      Map<String, dynamic>.from(
        json.decode(await bundle.loadString('assets/zikr/$uid')) as Map,
      ),
      bundle,
    );
    return GuideSurah(
      ZikrContentParser.parseContent(
        document['data'] as String,
        hideHeaderLine: false,
      ).localizedTo(
        translations.language,
        await translations.documentFor(uid, bundle),
        firstSegment: 0,
      ),
      arabicFontFamilyOf(document),
    );
  }
}

/// One recitation of a step: when to say it and how often, over its Arabic,
/// transliteration and meaning, as the reader's own settings show them.
class RecitationCard extends StatelessWidget {
  const RecitationCard({
    super.key,
    required this.recitation,
    required this.content,
  });

  final PrayerRecitation recitation;
  final PrayerGuideContent content;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final strings = context.l10n;
    final cue = recitation.cue;
    final repeat = switch (recitation.repeat) {
      RecitationRepeat.once => null,
      RecitationRepeat.onceOrThrice => strings.prayerGuideOnceOrThrice,
      RecitationRepeat.upToThrice => strings.prayerGuideUpToThrice,
    };
    final surah = content.surahs[recitation.surahUid];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(SliverCardList.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cue != null || recitation.recommended)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (cue != null)
                  Text(
                    content.guide.text('cue.$cue'),
                    style: ShiaText.secondary.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                if (recitation.recommended) const RecommendedTag(),
              ],
            ),
          if (repeat != null)
            Padding(
              padding: EdgeInsets.only(top: cue == null ? 0 : 2),
              child: Text(
                repeat,
                style: ShiaText.secondary.copyWith(color: colors.textMuted),
              ),
            ),
          if (surah != null)
            ..._surahLines(context, surah)
          else
            for (final (i, line)
                in (content.guide.recitations[recitation.id] ??
                        const <RecitationLine>[])
                    .indexed) ...[
              _arabic(line.arabic, arabicFont),
              if (transliterationShown) _transliteration(line.transliteration),
              if (translationShown)
                _meaning(
                  context,
                  content.meanings.meaning(recitation.id, i),
                  ZikrTranslations.instance.language.textDirection,
                ),
            ],
        ],
      ),
    );
  }

  List<Widget> _surahLines(BuildContext context, GuideSurah surah) {
    final content = surah.content;
    return [
      for (var i = 0; i < content.lines.length; i++)
        if (content.lines[i].trim().isEmpty)
          const SizedBox.shrink()
        else if (content.arabicCodes.contains(i))
          _arabic(content.lines[i].trim(), surah.fontFamily)
        else if (content.isHiddenEnglish(i))
          const SizedBox.shrink()
        else if (content.transliCodes.contains(i))
          transliterationShown
              ? _transliteration(content.lines[i].trim())
              : const SizedBox.shrink()
        else if (translationShown)
          _meaning(
            context,
            content.displayLine(i).trim(),
            content.directionOf(i),
          ),
    ];
  }

  // The three lines look as they do in the reader (`ZikrContentViewer`).

  Widget _arabic(String text, String fontFamily) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Text(
      ZikrContentParser.formatArabicText(text),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: const ['Qalam'],
        fontSize: arabicFontSize,
        letterSpacing: 0,
      ),
    ),
  );

  Widget _transliteration(String text) => Text(
    text.toUpperCase(),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    style: TextStyle(
      fontSize: englishFontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
  );

  Widget _meaning(BuildContext context, String text, TextDirection direction) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          text,
          textAlign: TextAlign.center,
          textDirection: direction,
          style: TextStyle(
            fontSize: englishFontSize,
            color: ShiaColors.of(context).translation,
          ),
        ),
      );
}

/// Marks what may be left out.
class RecommendedTag extends StatelessWidget {
  const RecommendedTag({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: colors.tintedNotice,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        context.l10n.prayerGuideRecommended,
        style: ShiaText.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: colors.accent,
        ),
      ),
    );
  }
}

/// A zikr of the app as a row, opened from the guide.
class PrayerGuideZikrRow extends StatelessWidget {
  const PrayerGuideZikrRow({
    super.key,
    required this.uid,
    this.title,
    this.subtitle,
    this.initialTab,
    this.first = false,
    this.last = false,
  });

  final String uid;
  final String? title;
  final String? subtitle;
  final int? initialTab;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final englishTitle = items[uid]?.toString() ?? uid;
    return ZikrListRow(
      favoriteSource: FavoriteSource.prayerGuide,
      item: UniversalData(uid, englishTitle, 0),
      title: title,
      subtitle: subtitle,
      first: first,
      last: last,
      onTap: () => pushPageRoute(
        context,
        ZikrPage(
          UidTitleData(uid, englishTitle),
          source: ZikrOpenSource.prayerGuide,
          initialTab: initialTab,
        ),
      ),
    );
  }
}

/// The guide's text could not be read: say so, and offer to try again.
class PrayerGuideLoadError extends StatelessWidget {
  const PrayerGuideLoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyStateCard(
    glyph: OutlineGlyph.alert,
    title: context.l10n.prayerGuideLoadFailed,
    actionLabel: context.l10n.commonRetry,
    onAction: onRetry,
  );
}
