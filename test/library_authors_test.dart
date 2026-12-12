import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/utils/library_authors.dart';

void main() {
  group('libraryAuthorSlug', () {
    test('drops leading honorifics and the marks inside a name', () {
      expect(
        libraryAuthorSlug("Allamah Sayyid Sa'eed Akhtar Rizvi"),
        libraryAuthorSlug('Sayyid Saeed Akhtar Rizvi'),
      );
      expect(
        libraryAuthorSlug(
          'Ayatullah al-`Uzma al-Hajj ash-Shaykh Nasir Makarim Shirazi',
        ),
        'nasir-makarim-shirazi',
      );
      expect(libraryAuthorSlug('Muhammad Sa‘idi-Mihr'), 'muhammad-saidi-mihr');
      expect(
        libraryAuthorSlug('Sayyid ‘Alī al-Ḥusaynī'),
        'sayyid-ali-al-husayni',
      );
    });

    test('keeps an article that opens a real name', () {
      expect(libraryAuthorSlug('Al Balagh Foundation'), 'al-balagh-foundation');
      expect(libraryAuthorSlug('Al-Balagh Foundation'), 'al-balagh-foundation');
    });

    test('names no one for placeholders and websites', () {
      expect(libraryAuthorSlug(null), isNull);
      expect(libraryAuthorSlug('  '), isNull);
      expect(libraryAuthorSlug('N/A'), isNull);
      expect(libraryAuthorSlug('Islamshia-w.com'), isNull);
    });
  });

  test('libraryAuthorName picks the spelling most books use', () {
    expect(
      libraryAuthorName('al-balagh-foundation', [
        'Al-Balagh Foundation',
        'Al Balagh Foundation',
        'Al Balagh Foundation',
        'Someone Else',
        null,
      ]),
      'Al Balagh Foundation',
    );
    expect(libraryAuthorName('nobody', ['Someone Else']), isNull);
  });
}
