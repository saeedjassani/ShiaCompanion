import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../data/uid_title_data.dart';
import '../../data/universal_data.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';
import '../../services/location_service.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/prayer_calculation_method.dart';
import '../../utils/todays_recitation.dart';
import '../../widgets/home_glyph.dart';
import '../../widgets/responsive_content.dart' show MouseDragScroll;
import '../../widgets/zikr_list_row.dart' show splitTrailingArabic;
import '../todays_recitation_page.dart';
import 'continue_section.dart';
import 'home_section.dart';
import '../../services/library_progress_store.dart';
import '../../services/recitation_tracker_manager.dart';
import '../../services/zikr_bookmarks_manager.dart';

/// One card of Home's Today section: a recitation and the occasion it is for.
typedef TodayPick = ({TodaysRecitationKind kind, UidTitleData entry});

/// What kind of recitation a zikr is, for Today's order and glyph.
enum TodayRecitationType { dua, ziyarat, munajat, other }

final RegExp _leadingLetters = RegExp(r'^[A-Za-z]+');

/// Duas, ziyarats and munajat by category (E and AS, G, H) or, for those
/// filed with a month's aamal (Dua Iftitah, Ziyarat Rajabiyah, Munajat
/// Shabaniyah, Sahifa Sajjadiya 44), by title. Everything else is aamal,
/// rites and merits pages.
@visibleForTesting
TodayRecitationType todayRecitationType(UidTitleData entry) {
  final prefix = _leadingLetters.stringMatch(entry.uid) ?? '';
  final title = entry.title.trimLeft();
  if (prefix == 'G' || title.startsWith('Ziyarat ')) {
    return TodayRecitationType.ziyarat;
  }
  if (prefix == 'H' || title.startsWith('Munajat ')) {
    return TodayRecitationType.munajat;
  }
  // AS: Sahifa Sajjadiya, a group of the Duas list; its Ramazan duas are
  // filed with the month's aamal (Sahifa Sajjadiya 44 is AA48).
  if (prefix == 'E' ||
      prefix == 'AS' ||
      title.startsWith('Dua ') ||
      title.startsWith('Sahifa Sajjadiya ')) {
    return TodayRecitationType.dua;
  }
  return TodayRecitationType.other;
}

/// The weekday's and every day's recitations that centres recite - Kumayl
/// on Thursday, Nudba on Friday, Ziyarat Ashura and Warith daily - and,
/// with the weekday's own ziyarat, the only ones of theirs Home shows. The
/// rest (Jawshan Kabir on Friday, the weekday's supplication) wait in See
/// all.
@visibleForTesting
const Set<String> homeRoutineRecitations = {
  'E24', // Dua Tawassul, Tuesday
  'E31', // Dua Kumayl, Thursday
  'E34', // Dua Nudba, Friday
  'E26', // Dua Simat, Friday
  'G4', // Ziyarat Ashura
  'G6', // Ziyarat Warith
  'E18', // Dua Ahad
};

/// The best-known recitations, most recited first. On a day they lead the
/// cards of their occasion, month or weekday: Jawshan Kabir first on the
/// Nights of Qadr, Kumayl on the 15th of Shaban's night.
@visibleForTesting
const List<String> homeFamousRecitations = [
  'E29', // Dua Jawshan Kabir
  'E31', // Dua Kumayl
  'G4', // Ziyarat Ashura
  'AC12', // Dua Arafah
  'E34', // Dua Nudba
  'AA10', // Dua Iftitah
  'AA12', // Dua Abu Hamza Thumali
  'G3', // Ziyarat Arbaeen
  'E8', // Dua Alqama
  'G11', // Ziyarat Nahiya
  'G14', // Ziyarat of Imam Husayn on the Qadr Nights
  'Y4', // Munajat Shabaniyah
  'X4', // Ziyarat Rajabiyah
  'E28', // Dua Mujeer
  'E27', // Dua Mashlool
  'E24', // Dua Tawassul
  'G6', // Ziyarat Warith
  'E18', // Dua Ahad
];

/// What Home's Today shows, in order, from [groups] (most specific occasion
/// first, as [buildTodaysRecitationGroups] gives them):
///
/// 1. Tonight's and today's occasion (the Night of Qadr, 15 Shaban), all of
///    it, its duas and ziyarats first.
/// 2. The month's duas, ziyarats and munajat (Ziyarat Rajabiyah, Dua
///    Iftitah).
/// 3. The weekday's and every day's [homeRoutineRecitations] - but not the
///    every-day ones when an occasion has a dua or ziyarat of its own.
/// 4. The weekday's ziyarat (Ziyarat on Thursday), always, last.
///
/// Within each, [homeFamousRecitations] lead. Aamal outside an occasion,
/// and the less recited weekday and every-day recitations, are left to See
/// all.
@visibleForTesting
List<TodayPick> todayPicks(List<TodaysRecitationGroup> groups) {
  bool isRecitation(UidTitleData entry) =>
      todayRecitationType(entry) != TodayRecitationType.other;
  bool isCatalogued(UidTitleData entry) => const {
    'E',
    'AS',
    'G',
    'H',
  }.contains(_leadingLetters.stringMatch(entry.uid));
  bool isOccasion(TodaysRecitationKind kind) =>
      kind == TodaysRecitationKind.night || kind == TodaysRecitationKind.date;
  int fame(UidTitleData entry) => homeFamousRecitations.indexOf(entry.uid);

  final occasionHasRecitation = groups.any(
    (group) => isOccasion(group.kind) && group.items.any(isRecitation),
  );

  final shown = <TodayPick>[];
  final ziyaratOfTheDay = <TodayPick>[];
  for (final group in groups) {
    if (group.kind == TodaysRecitationKind.everyDay && occasionHasRecitation) {
      continue;
    }
    final picks = [
      for (final entry in group.items) (kind: group.kind, entry: entry),
    ];
    final famous = picks.where((pick) => fame(pick.entry) >= 0).toList()
      ..sort((a, b) => fame(a.entry).compareTo(fame(b.entry)));
    final rest = picks.where((pick) => fame(pick.entry) < 0);
    // Then the Duas, Ziyarats and Munajat categories' own entries before
    // ones known only by title, and aamal last.
    final ordered = [
      ...famous,
      ...rest.where((pick) => isCatalogued(pick.entry)),
      ...rest.where(
        (pick) => isRecitation(pick.entry) && !isCatalogued(pick.entry),
      ),
      ...rest.where((pick) => !isRecitation(pick.entry)),
    ];
    if (group.kind == TodaysRecitationKind.weekday) {
      ziyaratOfTheDay.addAll(
        ordered.where(
          (pick) =>
              !homeRoutineRecitations.contains(pick.entry.uid) &&
              todayRecitationType(pick.entry) == TodayRecitationType.ziyarat,
        ),
      );
    }
    shown.addAll(switch (group.kind) {
      TodaysRecitationKind.night || TodaysRecitationKind.date => ordered,
      TodaysRecitationKind.month => ordered.where(
        (pick) => isRecitation(pick.entry),
      ),
      TodaysRecitationKind.weekday ||
      TodaysRecitationKind.everyDay => ordered.where(
        (pick) => homeRoutineRecitations.contains(pick.entry.uid),
      ),
    });
  }
  return [...shown, ...ziyaratOfTheDay];
}

/// "Today": today's recitations as a sideways strip of cards, in
/// [todayPicks]' order, each with what it is for, and See all for the full
/// Today's Recitations. Hidden until the zikr index has loaded, and when
/// nothing is for today.
///
/// Checked once a minute, so it moves on by itself at Maghrib (tonight's
/// recitations) and at midnight.
class TodaySection extends StatefulWidget {
  const TodaySection({
    super.key,
    required this.onSeeAll,
    this.topSpacing = 0,
    this.horizontalPadding = 16,
    this.grid = false,
  });

  /// Every card at once, in rows, instead of a sideways strip: for wide
  /// screens, where there is room and a mouse scrolls sideways badly.
  final bool grid;

  final VoidCallback onSeeAll;

  /// The page gutter, drawn inside the strip so its cards scroll to the
  /// screen's edge, as Continue's do.
  final double horizontalPadding;

  /// Space above the section, only when it shows.
  final double topSpacing;

  /// How wide a card is: narrower than Continue's, so a phone shows two
  /// and the start of a third, saying there is more to scroll.
  static const double cardWidth = 164;

  /// Lets tests pin "now".
  @visibleForTesting
  static DateTime Function() debugNow = DateTime.now;

  @override
  State<TodaySection> createState() => _TodaySectionState();
}

class _TodaySectionState extends State<TodaySection> {
  Timer? _timer;

  /// What the section last showed, to rebuild only when the day moves on.
  String _shown = '';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && _signature(_today()) != _shown) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// The cards Home shows, and how many of today's recitations there are
  /// in all - more than the cards when See all has something to add.
  ({List<TodayPick> picks, int total}) _today() {
    if (!zikrIndexReady.value) return (picks: const [], total: 0);
    final groups = buildTodaysRecitationGroups(now: TodaySection.debugNow());
    return (
      picks: todayPicks(groups),
      total: groups.fold(0, (sum, group) => sum + group.items.length),
    );
  }

  static String _signature(({List<TodayPick> picks, int total}) today) => [
    today.total,
    for (final pick in today.picks) '${pick.kind.name}:${pick.entry.uid}',
  ].join(',');

  @override
  Widget build(BuildContext context) {
    // The location moves when the night begins.
    return ListenableBuilder(
      listenable: Listenable.merge([
        zikrIndexReady,
        LocationService.instance,
        // ...and with the calculation method.
        prayerCalculationMethod,
        // The titles, when the app language changes or they load.
        ZikrTranslations.instance,
        // PREVIEW b: Continue's cards lead the strip.
        RecitationTrackerManager.instance,
        ZikrBookmarksManager.instance,
      ]),
      builder: (context, _) {
        final l10n = context.l10n;
        final today = _today();
        _shown = _signature(today);
        final rows = today.picks;
        final merged = homeMock == 'b' && !widget.grid;
        final resume = merged
            ? continueEntries(
                recitations: RecitationTrackerManager.instance.state,
                bookmarks: ZikrBookmarksManager.instance.state.bookmarks.values,
                library: LibraryProgressStore.instance.readAll(),
                titles: items,
                l10n: l10n,
              )
            : const <ContinueEntry>[];
        if (rows.isEmpty && resume.isEmpty) return const SizedBox.shrink();
        final compact = homeMock.isNotEmpty && !widget.grid;
        // Only when Home leaves some of today's recitations out.
        final more = today.total > rows.length;
        final gutter = EdgeInsets.symmetric(
          horizontal: widget.horizontalPadding,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: widget.topSpacing),
            Padding(
              padding: gutter,
              child: HomeSectionHeader(
                title: merged ? 'For you' : l10n.homeTodayTitle,
                actionLabel: more ? l10n.homeTodaySeeAll : null,
                actionSemanticsLabel: l10n.homeTodaySeeAllSemantics,
                onAction: more ? widget.onSeeAll : null,
              ),
            ),
            SizedBox(height: compact ? 8 : 10),
            if (widget.grid)
              Padding(
                padding: gutter,
                child: _TodayGrid(rows: rows),
              )
            else
              MouseDragScroll(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: gutter,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < resume.length; i++) ...[
                          if (i > 0) const SizedBox(width: _spacing),
                          SizedBox(
                            width: CompactContinueCard.width,
                            child: CompactContinueCard(
                              entry: resume[i],
                              onTap: () =>
                                  openContinueEntry(context, resume[i]),
                            ),
                          ),
                        ],
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0 || resume.isNotEmpty)
                            const SizedBox(width: _spacing),
                          if (compact)
                            _TodayChip(pick: rows[i], twoLine: merged)
                          else
                            SizedBox(
                              width: TodaySection.cardWidth,
                              child: _TodayCard(pick: rows[i]),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

const double _spacing = 10;

/// Today's cards in rows as even as they can be: as many to a row as fit at
/// [TodaySection.cardWidth] or wider, and the cards shared out so no row is
/// left with empty slots - ten cards three to a row are rows of 3, 3, 2 and
/// 2, each card as wide as its row allows.
class _TodayGrid extends StatelessWidget {
  const _TodayGrid({required this.rows});

  final List<TodayPick> rows;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fit =
            ((constraints.maxWidth + _spacing) /
                    (TodaySection.cardWidth + _spacing))
                .floor()
                .clamp(1, rows.length);
        final rowCount = (rows.length / fit).ceil();
        final sizes = todayGridRowSizes(rows.length, rowCount);
        final starts = [0];
        for (final size in sizes) {
          starts.add(starts.last + size);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < sizes.length; r++) ...[
              if (r > 0) const SizedBox(height: _spacing),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < sizes[r]; i++) ...[
                      if (i > 0) const SizedBox(width: _spacing),
                      Expanded(child: _TodayCard(pick: rows[starts[r] + i])),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// How many of [count] cards go in each of [rowCount] rows: as even as
/// can be, the fuller rows first.
@visibleForTesting
List<int> todayGridRowSizes(int count, int rowCount) {
  if (count <= 0 || rowCount <= 0) return const [];
  final base = count ~/ rowCount;
  final extra = count % rowCount;
  return [for (var r = 0; r < rowCount; r++) base + (r < extra ? 1 : 0)];
}

/// One of today's recitations: its glyph and title. Tonight's or today's
/// occasion (the Night of Qadr, 15 Shaban) also carries a Tonight or Today
/// tag, the one thing worth saying about when; a weekday's or every day's
/// says nothing, as the heading already says Today.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.pick});

  final TodayPick pick;

  static HomeGlyphType _glyph(UidTitleData entry) =>
      switch (todayRecitationType(entry)) {
        TodayRecitationType.dua => HomeGlyphType.duas,
        TodayRecitationType.ziyarat => HomeGlyphType.ziyaraat,
        TodayRecitationType.munajat => HomeGlyphType.munajaat,
        TodayRecitationType.other => HomeGlyphType.aamaal,
      };

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final entry = pick.entry;
    final title = splitTrailingArabic(
      UniversalData(entry.uid, entry.title, 0).displayTitle,
    ).text;
    final tag = switch (pick.kind) {
      TodaysRecitationKind.night => context.l10n.homeEventTonight,
      TodaysRecitationKind.date => context.l10n.commonToday,
      _ => null,
    };

    return HomeCard(
      child: InkWell(
        onTap: () => openTodaysRecitation(
          context,
          entry,
          source: ZikrOpenSource.homeToday,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HomeGlyph(
                    type: _glyph(entry),
                    size: 22,
                    color: colors.accent,
                  ),
                  if (tag != null) ...[const Spacer(), _OccasionTag(tag)],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ShiaText.cardTitle.copyWith(
                  height: 21 / 17,
                  color: colors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "TONIGHT", gold as the prayer card's event row is on its day.
class _OccasionTag extends StatelessWidget {
  const _OccasionTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        style: ShiaText.caption.copyWith(
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: colors.onGold,
        ),
      ),
    );
  }
}

/// PREVIEW: one of today's recitations as a chip as wide as its title.
class _TodayChip extends StatelessWidget {
  const _TodayChip({required this.pick, this.twoLine = false});

  final TodayPick pick;

  /// In the merged strip, the chip says it is for today, under the title,
  /// to stand as tall as the Continue cards beside it.
  final bool twoLine;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final entry = pick.entry;
    final title = splitTrailingArabic(
      UniversalData(entry.uid, entry.title, 0).displayTitle,
    ).text;
    final tag = switch (pick.kind) {
      TodaysRecitationKind.night => context.l10n.homeEventTonight,
      TodaysRecitationKind.date => context.l10n.commonToday,
      _ => null,
    };
    final titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ShiaText.cardTitle.copyWith(
        fontSize: 15,
        height: 20 / 15,
        color: colors.text,
      ),
    );

    return HomeCard(
      radius: 14,
      child: InkWell(
        onTap: () => openTodaysRecitation(
          context,
          entry,
          source: ZikrOpenSource.homeToday,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, maxWidth: 236),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              twoLine ? 9 : 0,
              14,
              twoLine ? 10 : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HomeGlyph(
                  type: _TodayCard._glyph(entry),
                  size: 22,
                  color: colors.accent,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: twoLine
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            titleText,
                            Text(
                              tag ?? context.l10n.commonToday,
                              maxLines: 1,
                              style: ShiaText.caption.copyWith(
                                height: 17 / 13,
                                color: tag != null
                                    ? colors.accent
                                    : colors.textMuted,
                                fontWeight: tag != null
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ],
                        )
                      : titleText,
                ),
                if (tag != null && !twoLine) ...[
                  const SizedBox(width: 8),
                  _OccasionTag(tag),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
