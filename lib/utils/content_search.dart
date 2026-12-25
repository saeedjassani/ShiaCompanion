import '../constants.dart';
import '../data/uid_title_data.dart';
import '../services/library_service.dart';
import '../services/zikr_translations.dart';
import 'data_search_filter.dart';
import 'search_names.dart';

/// Everything search looks through, and which of it are books.
typedef SearchableContent = ({
  List<UidTitleData> entries,
  Set<String> libraryUids,
});

/// Every zikr and surah, then every book.
Future<SearchableContent> loadSearchableContent() async {
  final books = await LibraryService.loadBooks();
  // Ties in search rank keep this order, so give it the one the lists use:
  // by category, then as each category's list shows it. Plain key order put
  // A117 (Al-Falaq) ahead of A5 (Al-Fatihah).
  final zikrEntries =
      items.entries
          .map((entry) => UidTitleData(entry.key, entry.value))
          .toList()
        ..sort(_compareSearchOrder);
  return (
    entries: [...zikrEntries, ...books],
    libraryUids: books.map((book) => book.uid).toSet(),
  );
}

final RegExp _categoryPattern = RegExp(r'^[A-Za-z]*');

int _compareSearchOrder(UidTitleData a, UidTitleData b) {
  final byCategory = _categoryPattern
      .stringMatch(a.uid)!
      .compareTo(_categoryPattern.stringMatch(b.uid)!);
  if (byCategory != 0) return byCategory;
  final byOrder = getItemOrderValue(a.uid).compareTo(getItemOrderValue(b.uid));
  if (byOrder != 0) return byOrder;
  final byId = a.getId().compareTo(b.getId());
  if (byId != 0) return byId;
  return a.uid.compareTo(b.uid);
}

/// What in [entries] answers [query], best match first: by title, in any of
/// the app's languages, by old spelling and by its other names (see
/// [filterDataSearchResults]). Shared by the search page and the request
/// form, so neither finds what the other misses.
List<UidTitleData> searchContent(
  List<UidTitleData> entries,
  Set<String> libraryUids,
  String query,
) => filterDataSearchResults(
  entries,
  query,
  matchUid: isUserAdmin,
  translatedTitleFor: (uid) => libraryUids.contains(uid)
      ? null
      : ZikrTranslations.instance.titleFor(uid),
  slugsFor: (uid) => [
    if (itemSlugs[uid] != null) itemSlugs[uid]!,
    ...?itemSlugAliases[uid],
  ],
  otherNamesFor: searchNamesFor(query),
);
