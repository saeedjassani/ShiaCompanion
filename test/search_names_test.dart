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
