import 'dart:math';

import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/utils/fuzzy_search.dart';
import 'package:shia_companion/utils/slug_registry.dart';

/// The entries in [entries] whose title contains [query].
///
/// [slugsFor], when given, also lets a query match an entry's URL slugs.
/// Titles get respelled over time (Ziyarat e Waaresa became Ziyarat Warith)
/// while the slugs keep the old spelling so existing links still work, so
/// matching slugs too means a search for the spelling someone learned still
/// finds the zikr.
///
/// [translatedTitleFor], when given, also matches the title an entry is shown
/// under in the reader's translation language, so a zikr is found by the name
/// on screen as well as by its English one.
///
/// [otherNamesFor], when given, gives the other names an entry is known by,
/// already folded (`searchNamesFor`): "tahajjud" for Namaz-e-Shab, or its
/// title in a language the app is not in. The query's generic words are left
/// out for these, so "duae umme daood" finds the name "umme daood"; such a
/// match comes after every match on the whole query.
///
/// A book also matches on its author, so someone who remembers who wrote a
/// book but not what it is called still finds it.
///
/// When none of that matches, an entry can still match by sound
/// ([FuzzyQuery]) - "sanamaiqoraish" for Dua Sanamay Quraish, "bakra" for
/// Al-Baqarah. Those come after every exact match, closest spelling first.
///
/// Results come best match first (see [searchMatchRank]), and in the order of
/// [entries] among equally good matches. "fa" matches 65 titles; ranked by
/// position alone, Al-Fatihah sat below "Dua No. 43 of Sahifa al-Kamila".
List<UidTitleData> filterDataSearchResults(
  Iterable<UidTitleData> entries,
  String query, {
  bool matchUid = false,
  Iterable<String> Function(String uid)? slugsFor,
  String? Function(String uid)? translatedTitleFor,
  Iterable<String> Function(UidTitleData entry)? otherNamesFor,
}) {
  final normalizedQuery = foldSearchText(query);
  if (normalizedQuery.isEmpty) {
    return const [];
  }
  final slugQuery = normalizeSlug(normalizedQuery);
  final joinedQuery = _joinHyphenated(normalizedQuery);

  bool matchesSlug(UidTitleData entry) =>
      slugsFor != null &&
      slugQuery.isNotEmpty &&
      slugsFor(entry.uid).any((slug) => slug.contains(slugQuery));

  String? foldedTranslatedTitle(UidTitleData entry) {
    final title = translatedTitleFor?.call(entry.uid);
    return title == null ? null : foldSearchText(title);
  }

  bool matchesTranslatedTitle(UidTitleData entry) =>
      foldedTranslatedTitle(entry)?.contains(normalizedQuery) ?? false;

  final nameQuery = withoutGenericWords(normalizedQuery);

  /// How well the closest of [entry]'s other names matches [wanted], or null.
  int? otherNameRank(UidTitleData entry, String wanted) {
    int? best;
    for (final name in otherNamesFor?.call(entry) ?? const <String>[]) {
      if (!name.contains(wanted)) continue;
      final rank = searchMatchRank(name, wanted);
      best = best == null ? rank : min(best, rank);
    }
    return best;
  }

  /// As [otherNameRank], for the query without its generic words.
  int? shortenedNameRank(UidTitleData entry) =>
      nameQuery.length > 2 && nameQuery != normalizedQuery
      ? otherNameRank(entry, nameQuery)
      : null;

  bool matchesExactly(UidTitleData entry) =>
      entry.title.toLowerCase().contains(normalizedQuery) ||
      (joinedQuery.isNotEmpty &&
          _joinHyphenated(entry.title.toLowerCase()).contains(joinedQuery)) ||
      (entry.author?.toLowerCase().contains(normalizedQuery) ?? false) ||
      matchesSlug(entry) ||
      matchesTranslatedTitle(entry) ||
      otherNameRank(entry, normalizedQuery) != null ||
      (matchUid && entry.uid.toLowerCase().contains(normalizedQuery));

  int rankOf(UidTitleData entry) {
    var english = searchMatchRank(entry.title, normalizedQuery);
    if (joinedQuery.isNotEmpty) {
      english = min(
        english,
        searchMatchRank(_joinHyphenated(entry.title), joinedQuery),
      );
    }
    final translated = foldedTranslatedTitle(entry);
    if (translated == null) return english;
    return min(english, searchMatchRank(translated, normalizedQuery));
  }

  /// [rankOf], or better by another name; `score` puts the title on screen
  /// first when both match as well.
  ({int rank, int score}) placeOf(UidTitleData entry) {
    final rank = rankOf(entry);
    final other = otherNameRank(entry, normalizedQuery);
    return other != null && other < rank
        ? (rank: other, score: 1)
        : (rank: rank, score: 0);
  }

  final matches = <UidTitleData>[];
  final ranked = <({int rank, int score, int index})>[];
  final unmatched = <UidTitleData>[];
  for (final entry in entries) {
    if (entry.uid.contains('|')) continue;
    if (matchesExactly(entry)) {
      final (:rank, :score) = placeOf(entry);
      ranked.add((rank: rank, score: score, index: matches.length));
      matches.add(entry);
    } else if (shortenedNameRank(entry) case final score?) {
      ranked.add((rank: _shortenedRank, score: score, index: matches.length));
      matches.add(entry);
    } else {
      unmatched.add(entry);
    }
  }

  final fuzzy = FuzzyQuery.parse(normalizedQuery);
  final anyExact = matches.isNotEmpty;
  if (fuzzy != null && !(fuzzy.weak && anyExact)) {
    for (final entry in unmatched) {
      final score = fuzzy.score([
        entry.title,
        ...?slugsFor?.call(entry.uid),
        foldedTranslatedTitle(entry),
        ...?otherNamesFor?.call(entry),
      ], allowPrefix: !anyExact);
      if (score == null) continue;
      ranked.add((rank: _fuzzyRank, score: score, index: matches.length));
      matches.add(entry);
    }
  }

  // Fuzzy matches stay near the closest one - or, beside exact matches,
  // near the query itself, so "mashhad" is not followed by every "Masjid".
  final fuzzyLimit = anyExact
      ? FuzzyQuery.besideExact
      : ranked
            .where((r) => r.rank == _fuzzyRank)
            .fold<int?>(
              null,
              (best, r) => best == null ? r.score : min(best, r.score),
            );
  if (fuzzy != null && fuzzyLimit != null) {
    final limit = anyExact ? fuzzyLimit : fuzzyLimit + fuzzy.slack;
    ranked.removeWhere((r) => r.rank == _fuzzyRank && r.score > limit);
  }

  // List.sort is not stable, so ties fall back to position explicitly.
  ranked.sort((a, b) {
    if (a.rank != b.rank) return a.rank - b.rank;
    if (a.score != b.score) return a.score - b.score;
    return a.index - b.index;
  });
  return [for (final r in ranked) matches[r.index]];
}

/// Below [searchMatchRank]'s worst: only the query without its generic words
/// matches, so "نماز امام حسین" lists the prayer of that name before whatever
/// else mentions Imam Husayn.
const int _shortenedRank = 4;

/// Last of all: a match by sound only.
const int _fuzzyRank = 5;

/// [text] without hyphens and apostrophes, so "yasin" finds "36: Ya-Sin" and
/// "ya-sin" finds it too.
String _joinHyphenated(String text) =>
    text.replaceAll(RegExp(r"[-'\u2019\u02BC`]"), '');

/// [text] as search compares it: lowercased, and - for Arabic, Urdu and
/// Persian - without what people type one way or another: harakat and
/// Quranic marks, tatweel, hamza seats (أ إ آ -> ا), the Arabic, Persian and
/// Urdu forms of ya, kaf and ha (ي ى ئ ے -> ی, ك -> ک, ة ۀ ہ ھ -> ه), and
/// Arabic-Indic, Persian and Gujarati digits. A zero-width non-joiner (Persian
/// half-space) counts as a space, so "نمازها" and "نماز‌ها" find each other
/// only where the reader typed the space too - as they would see it.
String foldSearchText(String text) {
  final buffer = StringBuffer();
  for (final rune in text.trim().toLowerCase().runes) {
    if ((rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        (rune >= 0x06D6 && rune <= 0x06ED) ||
        rune == 0x0640 ||
        rune == 0x200E ||
        rune == 0x200F) {
      continue;
    }
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
    } else if (rune >= 0x0AE6 && rune <= 0x0AEF) {
      buffer.writeCharCode(0x30 + rune - 0x0AE6);
    } else {
      buffer.writeCharCode(_searchFolds[rune] ?? rune);
    }
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}

const Map<int, int> _searchFolds = {
  0x0623: 0x0627, // أ
  0x0625: 0x0627, // إ
  0x0622: 0x0627, // آ
  0x0671: 0x0627, // ٱ
  0x064A: 0x06CC, // ي
  0x0649: 0x06CC, // ى
  0x0626: 0x06CC, // ئ
  0x06D2: 0x06CC, // ے
  0x0643: 0x06A9, // ك
  0x0629: 0x0647, // ة
  0x06C0: 0x0647, // ۀ
  0x06C1: 0x0647, // ہ
  0x06C3: 0x0647, // ۃ
  0x06BE: 0x0647, // ھ
  0x0624: 0x0648, // ؤ
  0x200C: 0x0020, // zero-width non-joiner
};

/// How well the best of a section's entries, [title], matches [query], to
/// order the sections by. Also by the title without its hyphens, as the
/// entries themselves are ranked: "yasin" starts "36: Ya-Sin"; and by
/// [translatedTitle], the name it is shown under.
///
/// A book ([isLibrary]) goes after any other entry with a word that starts
/// with the query: "kumayl" starts "Kumayl's Supplication", but whoever types
/// it wants Dua Kumayl.
int sectionMatchRank(
  String title,
  String query, {
  String? translatedTitle,
  bool isLibrary = false,
}) {
  final folded = foldSearchText(query);
  final joined = _joinHyphenated(folded);
  final rank = [
    searchMatchRank(title, folded),
    if (joined.isNotEmpty) searchMatchRank(_joinHyphenated(title), joined),
    if (translatedTitle != null)
      searchMatchRank(foldSearchText(translatedTitle), folded),
  ].reduce(min);
  return (isLibrary ? const [2, 2, 4, 6] : const [0, 1, 3, 5])[rank];
}

/// Leading surah number and Arabic article: the "1: Al-" of "1: Al-Fatihah".
final RegExp _titleLeadPattern = RegExp(r'^(\d+:\s*)?(a[a-z]{1,2}-)?');
final RegExp _wordStartPattern = RegExp(r'[^a-z0-9]');

/// How well [title] matches [query] (lowercased and trimmed); lower is better.
///
///  0. The title starts with it, ignoring a surah number and an "Al-"-style
///     article - "fa" for "1: Al-Fatihah", "kum" for "Dua Kumayl".
///  1. A word in the title starts with it - "kum" for "Commentary on Dua
///     Kumayl".
///  2. It appears mid-word - "fa" for "8: Al-Anfal".
///  3. Only the slug, author or uid matched.
int searchMatchRank(String title, String query) {
  final lower = title.toLowerCase();
  final lead = _titleLeadPattern.matchAsPrefix(lower)?.end ?? 0;
  if (lower.startsWith(query) || lower.startsWith(query, lead)) return 0;

  var index = lower.indexOf(query);
  if (index < 0) return 3;
  while (index >= 0) {
    if (index == 0 || _wordStartPattern.hasMatch(lower[index - 1])) return 1;
    index = lower.indexOf(query, index + 1);
  }
  return 2;
}

/// Whether [term] is a search in its own right, or just more of [previous].
///
/// Someone typing "kumayl" pauses on the way, and narrowing with the backspace
/// key is the same move in reverse. Both are one search being refined, so a
/// term that extends — or is extended by — the one already recorded does not
/// count again.
bool isNewSearchTerm({required String? previous, required String term}) {
  if (previous == null) return true;

  final recorded = previous.trim().toLowerCase();
  final candidate = term.trim().toLowerCase();
  if (candidate.isEmpty) return false;

  return !recorded.startsWith(candidate) && !candidate.startsWith(recorded);
}
