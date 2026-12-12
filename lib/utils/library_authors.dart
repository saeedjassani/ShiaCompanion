// Who wrote a library book, as one URL slug per person.
//
// Pure Dart (no Flutter imports): scripts/library_seo_index.dart imports it
// too, so the /library/author/<slug> pages the web build writes and the
// author filter the app opens them with agree on every slug.

/// Honorifics that open a name and say nothing about who it is. The library's
/// metadata credits one man as "Allamah Sayyid Sa'eed Akhtar Rizvi" on some
/// books and "Sayyid Saeed Akhtar Rizvi" on others.
const _leadingHonorifics = {
  'ayatullah',
  'ayatollah',
  'ayatullahil',
  'ayatollahil',
  'grand',
  'allamah',
  'allama',
  'allameh',
  'shaykh',
  'sheikh',
  'shaikh',
  'hajj',
  'haj',
  'uzma',
  'dr',
  'prof',
  'professor',
  'maulana',
  'mawlana',
  'mr',
};

/// Article tokens that only ever lead into an honorific here: "al-`Uzma",
/// "al-Hajj", "ash-Shaykh". Kept when a real name follows ("Al Balagh").
const _articles = {'al', 'ash', 'as', 'ad', 'an', 'ar', 'at', 'az'};

const _folds = {
  'ā': 'a', 'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', //
  'ī': 'i', 'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ū': 'u', 'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ē': 'e', 'é': 'e', 'è': 'e', 'ê': 'e', 'ō': 'o', 'ó': 'o', 'ô': 'o', //
  'ḥ': 'h', 'ṣ': 's', 'ḍ': 'd', 'ṭ': 't', 'ẓ': 'z', 'ḏ': 'dh', 'ṯ': 'th', //
  'ġ': 'gh', 'š': 'sh', 'ç': 'c', 'ñ': 'n',
};

/// Marks that sit inside a romanized name and are dropped rather than split
/// on: "Sa'eed" and "Saeed" are the same name.
final _apostrophes = RegExp('[\'`‘’ʿʾ´]');
final _separators = RegExp('[^a-z0-9]+');

/// The slug for [author], or null when there is no one to name: no author,
/// a placeholder such as "N/A", or a website credited as the author.
String? libraryAuthorSlug(String? author) {
  final raw = author?.trim().toLowerCase() ?? '';
  if (raw.isEmpty || raw.contains('.com') || raw.contains('www.')) return null;

  final folded = StringBuffer();
  for (final char in raw.replaceAll(_apostrophes, '').split('')) {
    folded.write(_folds[char] ?? char);
  }
  final tokens = folded
      .toString()
      .split(_separators)
      .where((token) => token.isNotEmpty)
      .toList();

  var start = 0;
  while (start < tokens.length) {
    final token = tokens[start];
    if (_leadingHonorifics.contains(token)) {
      start += 1;
    } else if (_articles.contains(token) &&
        start + 1 < tokens.length &&
        _leadingHonorifics.contains(tokens[start + 1])) {
      start += 2;
    } else {
      break;
    }
  }

  final name = tokens.sublist(start);
  if (name.isEmpty) return null;
  final slug = name.join('-');
  return slug == 'n-a' || slug == 'unknown' ? null : slug;
}

/// The name to show for the author behind [slug] among [authors]: the
/// spelling most of their books use, the longest of equally common ones.
String? libraryAuthorName(String slug, Iterable<String?> authors) {
  final counts = <String, int>{};
  for (final author in authors) {
    if (author == null || libraryAuthorSlug(author) != slug) continue;
    final name = author.trim();
    counts[name] = (counts[name] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  final names = counts.keys.toList()
    ..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      if (byCount != 0) return byCount;
      final byLength = b.length.compareTo(a.length);
      return byLength != 0 ? byLength : a.compareTo(b);
    });
  return names.first;
}
