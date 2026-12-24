import 'package:flutter/foundation.dart' show visibleForTesting;

import '../data/uid_title_data.dart';
import '../services/zikr_translations.dart';
import 'data_search_filter.dart' show foldSearchText;

/// The names an entry goes by besides its title and slugs, for
/// `filterDataSearchResults`'s `otherNamesFor`.
///
/// Every query gets the hand-picked [_otherNames]. One typed in Arabic or
/// Gujarati script also gets the zikr's titles in Urdu, Persian, Arabic and
/// Gujarati, whatever the app language: someone with English menus still
/// types "دعاء كميل". A book, whose title and author are only in English, gets
/// its [_libraryNames]. A Latin query is spared all of these, since none could
/// match.
///
/// The translated titles are there once
/// [ZikrTranslations.loadSearchTitles] has run; until then only the
/// hand-picked names are.
Iterable<String> Function(UidTitleData entry) searchNamesFor(String query) {
  final translated = _translatedScript.hasMatch(query);
  return (entry) => [
    ...?_foldedOtherNames[entry.uid],
    if (translated) ...[
      ...ZikrTranslations.instance.searchTitlesFor(entry.uid),
      ..._bookNames(entry),
    ],
  ];
}

/// [entry]'s [_libraryNames], worked out once: search asks on every
/// keystroke. Only books have an author, so a zikr called after one of these
/// books keeps to its own names.
List<String> _bookNames(UidTitleData entry) {
  if (entry.author == null) return const [];
  return _bookNamesCache[entry.uid] ??= [
    for (final MapEntry(:key, :value) in _libraryNames.entries)
      if (key.hasMatch('${entry.title} ${entry.author}'))
        for (final name in value) foldSearchText(name),
  ];
}

final Map<String, List<String>> _bookNamesCache = {};

/// Arabic script (Arabic, Persian, Urdu) and Gujarati.
final RegExp _translatedScript = RegExp(
  '[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF\u0A80-\u0AFF]',
);

/// The entries [_otherNames] names.
@visibleForTesting
Iterable<String> get otherNameUids => _otherNames.keys;

final Map<String, List<String>> _foldedOtherNames = {
  for (final MapEntry(:key, :value) in _otherNames.entries)
    key: [for (final name in value) foldSearchText(name)],
};

/// Names readers know an entry by that share nothing with its title, so
/// neither its spelling nor its sound finds it. Most reached the "Request a
/// Zikr" queue as requests for something the app already had. Only names for
/// the very same text belong here; a spelling of the title does not
/// (`FuzzyQuery` finds those).
const Map<String, List<String>> _otherNames = {
  // Namaz-e-Shab.
  'F2': ['tahajjud', 'tahajud', 'salat al-layl', 'salatul layl', 'تہجد'],
  'F3': ['tahajjud', 'tahajud', 'salat al-layl', 'salatul layl', 'تہجد'],
  // Ziyarat Aal-e-Yasin, written with the surah's letters.
  'G1': ['آل يس'],
  // Aamal & Dua of Umm Dawood.
  'X14': ['umme daood', 'umme daud', 'umme dawood', 'umm dawud', 'ام داوود'],
  // The night of mid-Shaban.
  'Y9': ['shab e barat', 'shab e baraat', 'shabe barat', 'شب برات', 'شب برائت'],
  // Surahs with a second name.
  'A13': ['surah baraat', "bara'ah", 'سوره برائت', 'سورة براءة'],
  'A21': ['bani israil', 'bani israel', 'banee israeel'],
  'A44': ["al-mu'min", 'al-momin'],
  'A45': ['ha mim sajdah', 'ha meem sajda'],
  'A80': ['ad-dahr', 'hal ata'],
  'A98': ['alam nashrah', 'al-inshirah'],
  'A115': ['al-lahab', 'tabbat'],
  'A116': ['at-tawhid', 'qul huwallah', 'قل هو الله'],
  // The days' supplications, by the days' Persian and Urdu names.
  'L1': ['roze yakshanba', 'yak shanba', 'itwar'],
  'M1': ['roze doshanba', 'do shanba'],
  'N1': ['roze seshanba', 'seh shanba', 'mangal'],
  'O1': ['roze chahar shanba', 'chaharshanba', 'budh'],
  'Q1': ['roze panj shanba', 'panjshanba', 'jumerat'],
};

/// How the library's best-known books and authors are written in Arabic,
/// Persian and Urdu, by what their English title or author contains.
final Map<RegExp, List<String>> _libraryNames = {
  _name('balagha'): ['نهج البلاغه', 'نهجلبلاغه'],
  _name(r'\bkafi\b'): ['اصول کافی', 'الکافی'],
  _name('sajjadiyya'): ['صحیفه سجادیه', 'الصحیفه السجادیه'],
  _name('mikyal'): ['مکیال المکارم'],
  _name('muta(hh?arr?i)'): ['مرتضی مطهری'],
  _name('dastgh'): ['عبد الحسین دستغیب', 'عبدالحسین دستغیب'],
  _name('jawadi amuli'): ['جوادی آملی'],
  _name("tabataba'?i"): ['علامه طباطبایی', 'علامه طباطبائی'],
  _name('al-mufid'): ['شیخ مفید', 'الشیخ المفید'],
  _name('saduq'): ['شیخ صدوق', 'الشیخ الصدوق'],
  _name('majlisi'): ['علامه مجلسی', 'المجلسی'],
  _name('abbas qummi'): ['شیخ عباس قمی'],
  _name('kulayni'): ['کلینی'],
  _name('sistani'): ['سیستانی'],
  _name('khomeini'): ['خمینی'],
  _name("khamene'i"): ['خامنه ای', 'خامنه‌ای'],
  _name('makar[ie]m shirazi'): ['مکارم شیرازی'],
  _name('shariati'): ['علی شریعتی'],
};

RegExp _name(String pattern) => RegExp(pattern, caseSensitive: false);
