import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/uid_title_data.dart';
import '../services/deep_link_resolver.dart';
import '../services/library_service.dart';
import 'library_page.dart';
import '../services/session_refresh_service.dart';
import '../services/synced_data.dart';
import '../utils/deep_links.dart';
import '../utils/language_provider.dart';
import '../utils/quran_index.dart';
import '../utils/quran_portion.dart';
import '../utils/shared_preferences.dart';
import '../widgets/zikr_reading_preferences.dart';
import '../constants.dart';
import 'chapter_list_page.dart';
import 'chapter_page.dart';
import 'deep_link_not_found_page.dart';
import 'quran/quran_circles_page.dart';
import 'quran/quran_page.dart';
import 'quran/shared_khatms_page.dart';
import 'zikr/zikr_page.dart';

import 'package:shia_companion/services/analytics_service.dart';

/// The route the web app boots into when someone opens a shared link.
///
/// Before this existed, `/zikr/<slug>` generated no route, so Navigator fell
/// back to `onUnknownRoute`, which mounts home and then removes itself.
/// Removing a route above home fires its `didPopNext`, which rewrites the
/// address bar to "/" — and the real page could only be pushed once the zikr
/// index had loaded. A shared link therefore showed the home screen, reset the
/// URL, and only then arrived at the zikr.
///
/// Generating this route for the launch URL keeps the address bar on the
/// shared link throughout and puts the destination on screen the moment the
/// index is in. The index load is still unavoidable — the slug-to-uid map
/// lives there — but it now happens behind a neutral screen rather than behind
/// the home page.
class DeepLinkLaunchPage extends StatefulWidget {
  const DeepLinkLaunchPage({super.key, required this.target});

  final DeepLinkTarget target;

  @override
  State<DeepLinkLaunchPage> createState() => _DeepLinkLaunchPageState();
}

class _DeepLinkLaunchPageState extends State<DeepLinkLaunchPage> {
  Widget? _destination;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  Future<void> _resolve() async {
    Widget destination;
    try {
      // A search result in Urdu led to /ur/zikr/<slug>: read on in Urdu.
      final language = widget.target.language;
      if (kIsWeb && language != null) {
        await context.read<LanguageProvider>().followLinkTranslationLanguage(
          language,
        );
      }
      await SessionRefreshService.refreshSessionState();
      await _loadReaderData();
      destination =
          await _resolveDestination() ??
          DeepLinkNotFoundPage(target: widget.target.segments.join('/'));
    } catch (error) {
      // A shared link is often someone's first contact with the app. Failing
      // to a named page beats an error screen or an indefinite spinner.
      debugPrint('Unable to resolve launch deep link: $error');
      destination = DeepLinkNotFoundPage(
        target: widget.target.segments.join('/'),
      );
    }

    if (!mounted) return;
    setState(() => _destination = destination);
  }

  /// What the reader has set and saved, which Home loads when the app opens
  /// there: without it a dua opened from a link shows nothing as saved, and
  /// the first favorite or bookmark added on it would replace the lot.
  ///
  /// What this device has is in at once; an account's own copy can take
  /// seconds, and a shared link does not wait for it.
  Future<void> _loadReaderData() async {
    await SP.init();
    await restoreReadingPreferences();
    await Future.any([
      SyncedData.pullAll(),
      Future<void>.delayed(const Duration(seconds: 1)),
    ]);
  }

  Future<Widget?> _resolveDestination() async {
    // A bare /quran or /library has nothing after it - it names the screen
    // itself rather than anything inside it.
    if (widget.target.type == quranDeepLinkType) {
      return await _resolveQuranDestination();
    }
    if (widget.target.type == libraryDeepLinkType) {
      return await _resolveLibraryDestination();
    }
    if (widget.target.type == khatmDeepLinkType) {
      return sharedKhatmDestination(widget.target);
    }
    if (widget.target.type == circleDeepLinkType) {
      return quranCircleDestination(widget.target);
    }
    if (widget.target.segments.isEmpty) return null;

    switch (widget.target.type) {
      case zikrDeepLinkType:
        final item = await DeepLinkResolver.resolveZikrItem(widget.target);
        return item == null
            ? null
            : ZikrPage(
                item,
                source: widget.target.source ?? ZikrOpenSource.deepLink,
                initialVerse: zikrLinkVerse(widget.target, item),
                initialTab: zikrDeepLinkTab(widget.target),
              );
      default:
        return null;
    }
  }

  Future<Widget?> _resolveQuranDestination() async {
    final destination = DeepLinkResolver.resolveQuranDestination(widget.target);
    if (destination == null) return null;
    if (destination.isHome) return const QuranPage();

    final juz = destination.juz;
    if (juz != null) {
      // A juz is assembled rather than loaded - it spans surahs.
      final portion = await loadJuzPortion(juz, DefaultAssetBundle.of(context));
      if (portion == null || portion.isEmpty) return null;
      return ZikrPage(
        UidTitleData(quranJuzUid(juz), portion.title),
        source: ZikrOpenSource.deepLink,
        portion: portion,
      );
    }

    final verse = destination.verse!;
    final info = surahInfoFor(verse.surah);
    if (info == null) return null;

    return ZikrPage(
      UidTitleData(info.uid, items[info.uid]?.toString() ?? info.fullTitle),
      source: ZikrOpenSource.deepLink,
      initialVerse: verse,
    );
  }

  Future<Widget?> _resolveLibraryDestination() async {
    if (widget.target.segments.isEmpty) return LibraryPage();
    final authorSlug = libraryAuthorSlugOf(widget.target);
    if (authorSlug != null) return LibraryPage(authorSlug: authorSlug);

    // A retired duplicate's slug still resolves, to the copy that survived, so
    // old links and saved positions do not dead-end.
    final bookSlug = await LibraryService.resolveBookSlug(
      widget.target.segments.first,
    );
    final chapterSlug = widget.target.segments.length > 1
        ? widget.target.segments[1]
        : null;

    final books = await LibraryService.loadBooks();
    UidTitleData? book;
    for (final candidate in books) {
      if (candidate.uid == bookSlug) {
        book = candidate;
        break;
      }
    }
    if (book == null) return null;
    final resolvedBook = book;

    if (chapterSlug == null) {
      return ChapterListPage(resolvedBook.uid, resolvedBook.title);
    }

    List<UidTitleData> chapters;
    try {
      chapters = await LibraryService.loadChapters(bookSlug);
    } on LibraryLoadException {
      chapters = const [];
    }

    final chapterIndex = chapters.indexWhere(
      (chapter) => chapter.uid == chapterSlug,
    );
    if (chapterIndex == -1) {
      // Same fallback the home page uses: an unknown chapter lands in the book
      // rather than on a not-found page.
      return ChapterListPage(resolvedBook.uid, resolvedBook.title);
    }

    final chapter = chapters[chapterIndex];
    return ChapterPage(
      '$bookSlug/${chapter.uid}',
      chapter.title,
      bookTitle: resolvedBook.title,
      chapters: chapters,
      chapterIndex: chapterIndex,
      bookSlug: bookSlug,
    );
  }

  @override
  Widget build(BuildContext context) {
    final destination = _destination;
    if (destination != null) {
      return destination;
    }

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
