import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../data/uid_title_data.dart';
import '../../l10n/l10n.dart';
import '../../models/recitation_tracker_state.dart';
import '../../models/shared_khatm.dart';
import '../../services/analytics_service.dart';
import '../../services/library_progress_store.dart';
import '../../services/recitation_tracker_manager.dart';
import '../../services/shared_khatm_service.dart';
import '../../services/zikr_bookmark_store.dart';
import '../../services/zikr_bookmarks_manager.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/quran_index.dart';
import '../../widgets/home_glyph.dart';
import '../library_page.dart';
import '../quran/quran_navigation.dart';
import '../quran/recitation_track_sheet.dart' show openRecitationTrack;
import '../quran/shared_khatm_page.dart';
import '../zikr/zikr_page.dart';
import 'home_section.dart';
import '../../widgets/responsive_content.dart' show MouseDragScroll;

enum ContinueKind { quran, sharedKhatm, bookmark, library }

/// One Continue card: where the reader left off in one kind of reading.
@immutable
class ContinueEntry {
  const ContinueEntry({
    required this.kind,
    required this.caption,
    required this.glyph,
    required this.title,
    required this.subtitle,
    required this.updatedAt,
    this.progress,
    this.recitationLabel,
    this.verse,
    this.khatmId,
    this.juz,
    this.bookmark,
    this.library,
  });

  final ContinueKind kind;

  /// "Quran", "Dua · bookmark", "Library".
  final String caption;
  final HomeGlyphType glyph;
  final String title;
  final String subtitle;
  final DateTime updatedAt;

  /// 0-1 along the surah, for a Quran track; null otherwise.
  final double? progress;

  final String? recitationLabel;
  final VerseKey? verse;

  /// The shared khatm, and the reader's juz in it.
  final String? khatmId;
  final int? juz;

  final ZikrBookmark? bookmark;
  final LibraryProgress? library;
}

/// What a zikr category is called on a bookmark card, and its glyph, by uid
/// [prefix].
(String, HomeGlyphType) _bookmarkCategory(String prefix, AppLocalizations s) {
  return switch (prefix) {
    'A' => (s.homeCategoryQuran, HomeGlyphType.surahs),
    'C' => (s.homeCategoryAamaal, HomeGlyphType.aamaal),
    'D' => (s.homeCategoryTaqibaat, HomeGlyphType.taqeebat),
    'E' || 'AS' => (s.homeCategoryDua, HomeGlyphType.duas),
    'F' => (s.homeCategoryNamaz, HomeGlyphType.namaz),
    'G' => (s.homeCategoryZiyarat, HomeGlyphType.ziyaraat),
    'H' => (s.homeCategoryMunajat, HomeGlyphType.munajaat),
    'I' => (s.homeCategoryZikr, HomeGlyphType.baqeyaat),
    _ => (s.homeCategoryZikr, HomeGlyphType.duas),
  };
}

/// The Quran cards: where the Khatm read (or started) most recently picks
/// up, and a surah left part-way outside any Khatm - each its own card, so
/// a reader with a Khatm on the go and a half-read surah on the side can
/// pick up either.
///
/// Outside a Khatm, only a surah left part-way: reading opened from the list
/// is a surah here and there, so after one is finished, "the next surah" is
/// a guess - Ya-Sin read on Thursday night is no reason to offer As-Saffat.
/// Surahs from the list open at their top, so without this a half-read
/// al-Baqarah would have no way back.
///
/// A juz being read for a shared khatm is no surah left part-way: its own
/// card ([sharedJuz]) leads back to it.
List<ContinueEntry> _quranEntries(
  RecitationTrackerState recitations,
  AppLocalizations s, {
  int? sharedJuz,
}) {
  ContinueEntry? entryFor({
    required String? label,
    required VerseKey verse,
    required DateTime updatedAt,
  }) {
    final info = surahInfoFor(verse.surah);
    if (info == null) return null;
    final ayah = verse.ayah ?? 1;
    return ContinueEntry(
      kind: ContinueKind.quran,
      caption: label == null
          ? s.homeCategoryQuran
          : s.homeContinueQuranTrack(label),
      glyph: HomeGlyphType.surahs,
      // "2: Al-Baqarah", numbered like the surah's zikr title.
      title: '${localizeDigits('${info.number}', s)}: ${info.displayName}',
      subtitle: s.homeContinueVerseOf(ayah, info.ayahCount),
      progress: ayah / info.ayahCount,
      updatedAt: updatedAt,
      recitationLabel: label,
      verse: verse,
    );
  }

  ContinueEntry? khatm;
  void consider(ContinueEntry? entry) {
    if (entry != null &&
        (khatm == null || entry.updatedAt.isAfter(khatm!.updatedAt))) {
      khatm = entry;
    }
  }

  for (final label in recitations.labels) {
    final read = recitations.lastRecitedFor(label);
    final started = recitations.settingsFor(label).startSetAt;
    // A Khatm made but neither started part-way nor read yet has nothing
    // to pick up.
    final at = read == null || (started != null && started.isAfter(read))
        ? started
        : read;
    if (at == null) continue;
    consider(
      entryFor(
        label: label,
        verse: recitations.resumeTargetFor(label).verse,
        updatedAt: at,
      ),
    );
  }

  ContinueEntry? partWay;
  final everyday = recitations.mostRecentFirst
      .where((entry) => entry.label == unlabeledRecitationLabel)
      .firstOrNull;
  if (everyday != null &&
      everyday.surah >= 1 &&
      everyday.surah <= surahAyahCounts.length &&
      everyday.toAyah < surahAyahCounts[everyday.surah - 1] &&
      juzOf(everyday.surah, everyday.toAyah) != sharedJuz) {
    partWay = entryFor(
      label: null,
      verse: VerseKey(everyday.surah, everyday.toAyah),
      updatedAt: everyday.recitedAt,
    );
  }
  return [?khatm, ?partWay];
}

/// The juz the reader has taken in a shared khatm and not finished: the one
/// read or taken last, of all of them.
ContinueEntry? _sharedKhatmEntry(
  Iterable<JoinedKhatm> khatms,
  RecitationTrackerState recitations,
  AppLocalizations s,
) {
  ContinueEntry? latest;
  for (final joined in khatms) {
    for (final juz in joined.myUnreadJuz) {
      final takenAt = joined.takenAt(juz)!;
      final reading = juzReadingSince(recitations, juz, takenAt);
      final updatedAt = reading.lastReadAt ?? takenAt;
      if (latest != null && !updatedAt.isAfter(latest.updatedAt)) continue;
      latest = ContinueEntry(
        kind: ContinueKind.sharedKhatm,
        caption: joined.khatm.name,
        glyph: HomeGlyphType.surahs,
        title: s.quranJuzNumber(juz),
        subtitle: reading.isStarted
            ? s.readerPercentRead(reading.percent)
            : s.quranStartReading,
        progress: reading.isStarted ? reading.fraction : null,
        updatedAt: updatedAt,
        khatmId: joined.id,
        juz: juz,
      );
    }
  }
  return latest;
}

/// Up to five cards, newest first: the most recent Khatm, a juz taken in a
/// shared one, a surah left part-way outside either, the latest zikr
/// bookmark and library book - one of each, so a busy week in one never
/// pushes the others off Home. The first is also what the app icon's
/// "Continue reading" shortcut opens (AppShortcutsService).
List<ContinueEntry> continueEntries({
  required RecitationTrackerState recitations,
  required Iterable<ZikrBookmark> bookmarks,
  required List<LibraryProgress> library,
  Iterable<JoinedKhatm> sharedKhatms = const [],
  bool includeQuran = true,
  Map<dynamic, dynamic> titles = const {},
  AppLocalizations? l10n,
}) {
  final s = l10n ?? L10n.current;
  final entries = <ContinueEntry>[];
  if (includeQuran) {
    final shared = _sharedKhatmEntry(sharedKhatms, recitations, s);
    entries.addAll([
      ..._quranEntries(recitations, s, sharedJuz: shared?.juz),
      ?shared,
    ]);
  }

  ZikrBookmark? latestBookmark;
  for (final bookmark in bookmarks) {
    if (latestBookmark == null ||
        bookmark.updatedAt.isAfter(latestBookmark.updatedAt)) {
      latestBookmark = bookmark;
    }
  }
  if (latestBookmark != null) {
    final prefix = RegExp(r'^[A-Za-z]+').stringMatch(latestBookmark.uid) ?? '';
    final (word, glyph) = _bookmarkCategory(prefix, s);
    final tab = latestBookmark.tabTitle?.trim() ?? '';
    final englishTitle = titles[latestBookmark.uid]?.toString() ?? '';
    final title = zikrDisplayTitle(
      latestBookmark.uid,
      englishTitle.isEmpty ? latestBookmark.title : englishTitle,
    );
    entries.add(
      ContinueEntry(
        kind: ContinueKind.bookmark,
        caption: s.homeContinueBookmarkCaption(word),
        glyph: glyph,
        title: title,
        subtitle: tab.isEmpty
            ? s.homeContinueAtBookmark
            : s.homeContinueInTab(tab),
        updatedAt: latestBookmark.updatedAt,
        bookmark: latestBookmark,
      ),
    );
  }

  final latestBook = library.firstOrNull;
  if (latestBook != null) {
    final book = latestBook.bookTitle.trim();
    entries.add(
      ContinueEntry(
        kind: ContinueKind.library,
        caption: s.menuLibrary,
        glyph: HomeGlyphType.library,
        title: book.isEmpty ? latestBook.chapterTitle : book,
        subtitle: book.isEmpty
            ? s.homeContinueWhereStopped
            : latestBook.chapterTitle,
        updatedAt: latestBook.updatedAt,
        library: latestBook,
      ),
    );
  }

  entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return entries;
}

/// Opens what [entry] continues: the Quran at the track's verse, the zikr at
/// its bookmark, or the library book at its chapter. Shared by the Continue
/// cards and the app icon's "Continue reading" shortcut; [bookmarkSource]
/// tells their bookmark opens apart. (A Quran track resumed from either
/// counts as [ZikrOpenSource.quranResume], as from the Quran screen.)
Future<void> openContinueEntry(
  BuildContext context,
  ContinueEntry entry, {
  String bookmarkSource = ZikrOpenSource.homeContinue,
}) async {
  switch (entry.kind) {
    case ContinueKind.quran:
      final label = entry.recitationLabel;
      if (label != null) {
        // A Khatm opens as from its card, in its own view (surah or juz).
        await openRecitationTrack(context, label);
      } else {
        await openQuranVerse(
          context,
          entry.verse!,
          source: ZikrOpenSource.quranResume,
        );
      }
    case ContinueKind.sharedKhatm:
      // Over the khatm's own page, so that coming back from the last verse
      // lands where the juz can be marked as read.
      await pushPageRoute(
        context,
        SharedKhatmPage(khatmId: entry.khatmId!, openJuz: entry.juz),
      );
    case ContinueKind.bookmark:
      final bookmark = entry.bookmark!;
      // The reader resumes at the bookmark on its own (ZikrPage reads it).
      await pushPageRoute(
        context,
        ZikrPage(
          UidTitleData(bookmark.uid, entry.title),
          source: bookmarkSource,
        ),
      );
    case ContinueKind.library:
      await resumeLibraryReading(context, entry.library!);
  }
}

/// "Continue": pick up the latest Quran track, bookmark or book. Hidden when
/// there is nothing to continue.
class ContinueSection extends StatelessWidget {
  const ContinueSection({
    super.key,
    this.horizontalPadding = 16,
    this.topSpacing = 0,
  });

  /// Space above the section, only when it shows - so a Home with nothing
  /// to continue has no gap where it would be.
  final double topSpacing;

  /// The page gutter. On phones the cards scroll sideways to the screen's
  /// edge, so the section draws its own gutter inside the scroller instead
  /// of being padded by the page.
  final double horizontalPadding;

  Future<void> _open(BuildContext context, ContinueEntry entry) =>
      openContinueEntry(context, entry);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        RecitationTrackerManager.instance,
        ZikrBookmarksManager.instance,
        SharedKhatmService.instance,
        // The titles, when the app language changes or they load.
        ZikrTranslations.instance,
      ]),
      builder: (context, _) {
        final entries = continueEntries(
          recitations: RecitationTrackerManager.instance.state,
          bookmarks: ZikrBookmarksManager.instance.state.bookmarks.values,
          library: LibraryProgressStore.instance.readAll(),
          sharedKhatms: SharedKhatmService.instance.joined,
          titles: items,
          l10n: context.l10n,
        );
        if (entries.isEmpty) return const SizedBox.shrink();

        final wide = isHomeWide(context);
        final gutter = EdgeInsets.symmetric(horizontal: horizontalPadding);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: topSpacing),
            Padding(
              padding: gutter,
              child: HomeSectionHeader(title: context.l10n.homeContinueTitle),
            ),
            SizedBox(height: wide ? 10 : 8),
            if (wide)
              Padding(
                padding: gutter,
                child: Column(
                  children: [
                    for (var i = 0; i < entries.length; i += 2) ...[
                      if (i > 0) const SizedBox(height: 10),
                      // Two to a row, each pair as tall as its taller card.
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _ContinueCard(
                                entry: entries[i],
                                onTap: () => _open(context, entries[i]),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: i + 1 < entries.length
                                  ? _ContinueCard(
                                      entry: entries[i + 1],
                                      onTap: () =>
                                          _open(context, entries[i + 1]),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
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
                        for (var i = 0; i < entries.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          SizedBox(
                            width: _CompactContinueCard.width,
                            child: _CompactContinueCard(
                              entry: entries[i],
                              onTap: () => _open(context, entries[i]),
                            ),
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

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.entry, required this.onTap});

  final ContinueEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final progress = entry.progress;

    return HomeCard(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HomeGlyph(type: entry.glyph, size: 18, color: colors.accent),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      entry.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ShiaText.caption.copyWith(
                        height: 16 / 13,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                entry.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ShiaText.cardTitle.copyWith(
                  height: 21 / 17,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                entry.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ShiaText.caption.copyWith(
                  fontSize: 14,
                  height: 18 / 14,
                  color: colors.textMuted,
                ),
              ),
              if (progress != null) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 4,
                    color: colors.accent,
                    backgroundColor: colors.divider,
                    semanticsLabel: context.l10n.homeContinueSurahProgress,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A phone's Continue card, one line of text tall: glyph, title, and where
/// to pick up, with a Quran track's progress as a hairline along its foot.
/// Wide screens keep [_ContinueCard], which has room for the caption.
class _CompactContinueCard extends StatelessWidget {
  const _CompactContinueCard({required this.entry, required this.onTap});

  static const double width = 236;

  final ContinueEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final progress = entry.progress;
    final label = entry.recitationLabel;
    // A bookmark's caption names its category ("Dua · bookmark"), which the
    // glyph alone leaves unsaid; a Quran track says whose it is when named,
    // and a shared khatm always is.
    final subtitle = entry.kind == ContinueKind.bookmark
        ? entry.caption
        : entry.kind == ContinueKind.sharedKhatm
        ? '${entry.caption} · ${entry.subtitle}'
        : label == null
        ? entry.subtitle
        : '$label · ${entry.subtitle}';

    return HomeCard(
      radius: 14,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              child: Row(
                children: [
                  HomeGlyph(type: entry.glyph, size: 22, color: colors.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ShiaText.cardTitle.copyWith(
                            fontSize: 15,
                            height: 20 / 15,
                            color: colors.text,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ShiaText.caption.copyWith(
                            height: 17 / 13,
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (progress != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 3,
                  color: colors.accent,
                  backgroundColor: Colors.transparent,
                  semanticsLabel: context.l10n.homeContinueSurahProgress,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
