import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/services/zikr_translations.dart';
import 'package:shia_companion/utils/data_search_filter.dart';
import 'package:shia_companion/utils/search_names.dart';

/// Search over the real corpus and library, as an English reader has it,
/// for names that are not in the English title.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final index =
      json.decode(File('assets/zikr.json').readAsStringSync())
          as Map<String, dynamic>;
  final books = json.decode(File('assets/books.json').readAsStringSync()) as List;
  final entries = [
    for (final MapEntry(:key, :value) in index.entries)
      UidTitleData(key, (value as Map)['title'] as String? ?? ''),
    for (final book in books.cast<Map>())
      UidTitleData(
        'B${book['id']}',
        book['title'] as String,
        author: book['author'] as String?,
      ),
  ];
  Iterable<String> slugsFor(String uid) => [
    if ((index[uid] as Map?)?['slug'] case final String slug) slug,
  ];

  List<UidTitleData> search(String query) => filterDataSearchResults(
    entries,
    query,
    slugsFor: slugsFor,
    otherNamesFor: searchNamesFor(query),
  );

  setUpAll(() => ZikrTranslations.instance.loadSearchTitles(rootBundle));
  tearDownAll(ZikrTranslations.instance.debugReset);

  // Each query was a request for something the app had all along, or the
  // same kind of name.
  for (final (query, uid) in [
    ('Tahajjud', 'F2'),
    ('tahajud namaz', 'F2'),
    ('duae umme daood', 'X14'),
    ('ziyara e ashura', 'G4'),
    ('duwae roze chahar shanba', 'O1'),
    ('surat alm nashra', 'A98'),
    ('bani israil', 'A21'),
    ('shab e barat', 'Y9'),
    ('baraat', 'Y9'),
    ('surah baraat', 'A13'),
    ('سورہ برائت', 'A13'),
    ('شب برات', 'Y9'),
    ('دعاء كميل', 'E31'),
    ('دعاء العهد', 'E18'),
    ('دعا فرج', 'E20'),
    ('دعا ع توسل', 'E24'),
    ('نماز شب', 'F2'),
    ('اية الكرسي', 'A4'),
    ('زيارة ال يس', 'G1'),
    ('દુઆએ કુમૈલ', 'E31'),
  ]) {
    test('"$query" finds ${(index[uid] as Map)['title']} near the top', () {
      expect(search(query).take(3).map((e) => e.uid), contains(uid));
    });
  }

  for (final (query, wanted) in [
    ('نہج البلاغہ', 'Balagha'),
    ('مکیال المکارم', 'Mikyal'),
    ('مطهري', 'Muta'),
    ('عبد الحسين دستغيب', 'Dastgh'),
    ('اصول کافی', 'Kafi'),
  ]) {
    test('"$query" finds the library\'s books', () {
      final books = search(query).where((e) => e.author != null);
      expect(books, isNotEmpty);
      expect('${books.first.title} ${books.first.author}', contains(wanted));
    });
  }

  // The other names only add results: whatever language the reader is in, a
  // title typed as it is shown stays as high as it was without them. The
  // prayers and ziyarats are the ones at risk: their generic word says which
  // entry it is ("نماز امام حسین", not whatever else names him).
  for (final code in ['ur', 'fa', 'ar', 'gu']) {
    test('$code titles keep their place', () {
      final titles =
          (json.decode(
                    File('assets/zikr_i18n/$code/index.json').readAsStringSync(),
                  )
                  as Map)['titles']
              as Map;
      List<String> shown(
        String query, {
        Iterable<String> Function(UidTitleData)? names,
      }) => [
        for (final entry in filterDataSearchResults(
          entries,
          query,
          slugsFor: slugsFor,
          translatedTitleFor: (uid) => titles[uid] as String?,
          otherNamesFor: names,
        ))
          entry.uid,
      ];

      final dropped = <String>[];
      for (final MapEntry(key: uid, value: title) in titles.entries) {
        if (!RegExp(r'^[FG]\d+$').hasMatch(uid as String)) continue;
        final before = shown(title as String).indexOf(uid);
        final after = shown(title, names: searchNamesFor(title)).indexOf(uid);
        if (after > before) dropped.add('$uid $title: $before -> $after');
      }
      expect(dropped, isEmpty);
    });
  }

  test('"surah" alone names no surah in particular', () {
    expect(search('surah').take(3).map((e) => e.uid), isNot(contains('A13')));
    expect(search('سورہ').take(3).map((e) => e.uid), isNot(contains('A13')));
  });

  test('"surah baraat" lists At-Tawbah first, "shab e baraat" the night', () {
    for (final query in ['surah baraat', 'سورہ برائت']) {
      expect(search(query).first.uid, 'A13', reason: query);
    }
    for (final query in ['shab e barat', 'shab e baraat', 'شب برات']) {
      expect(search(query).first.uid, 'Y9', reason: query);
    }
  });

  test('the hand-picked names are all of live entries', () {
    for (final uid in otherNameUids) {
      expect(index, contains(uid));
    }
  });

  test('a Latin query is not matched against other languages\' titles', () {
    final names = searchNamesFor('kumayl')(UidTitleData('E31', 'Dua Kumayl'));
    expect(names, isEmpty);
  });
}
