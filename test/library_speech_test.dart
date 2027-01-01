import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/utils/library_speech.dart';
import 'package:shia_companion/utils/markdown_block_parser.dart';

List<SpeechSegment> segmentsOf(String markdown, {int maxChars = 600}) =>
    speechSegmentsFor(MarkdownBlockParser.parse(markdown), maxChars: maxChars);

void main() {
  group('honorifics', () {
    test('are read as words, in every spelling', () {
      for (final written in ['(a.s.)', '(as)', '(A.S)', '( a.s. )', '(a.s)']) {
        expect(
          spokenEnglish('Imam Ali $written said'),
          'Imam Ali, peace be upon him, said',
          reason: written,
        );
      }
    });

    test('follow who they are for', () {
      expect(
        spokenEnglish('Lady Fatimah (a.s.) said'),
        'Lady Fatimah, peace be upon her, said',
      );
      expect(
        spokenEnglish('the Imams (a.s.) taught'),
        'the Imams, peace be upon them, taught',
      );
      expect(
        spokenEnglish('the Holy Prophet (s.a.w.a.) said'),
        'the Holy Prophet, peace be upon him and his family, said',
      );
      expect(
        spokenEnglish('Allah (swt) says'),
        'Allah, glorified and exalted is He, says',
      );
      expect(
        spokenEnglish('Imam al-Mahdi (a.t.f.s.) will'),
        'Imam al-Mahdi, may Allah hasten his reappearance, will',
      );
      expect(spokenEnglish('(pbuh)'), 'peace be upon him');
    });

    test('at the end of a sentence leave no stray comma', () {
      expect(
        spokenEnglish('This was narrated from Imam Sadiq (a.s.).'),
        'This was narrated from Imam Sadiq, peace be upon him.',
      );
    });

    test('single letters only count after a name', () {
      expect(
        spokenEnglish('The Prophet (S) said'),
        'The Prophet, peace be upon him and his family, said',
      );
      expect(
        spokenEnglish('Imam Husayn (a) went'),
        'Imam Husayn, peace be upon him, went',
      );
      expect(
        spokenEnglish('two conditions: (a) intention and (b) purity'),
        'two conditions: (a) intention and (b) purity',
      );
    });
  });

  group('markup', () {
    test('footnotes, images, links and emphasis are not read', () {
      final segments = segmentsOf(
        'He said it **twice**[^3], see [the book](/books/x).\n\n'
        '[](/sites/default/files/a.jpg)\n\n'
        '---\n\n'
        '[^3]: Al-Kafi, vol. 2, p. 15.',
      );
      expect(segments.map((s) => s.text), ['He said it twice, see the book.']);
      expect(segments.single.blockIndex, 0);
    });

    test('headings are marked and keep their block', () {
      final segments = segmentsOf('The First Contradiction\n=====\n\nText.');
      expect(segments.first.isHeading, isTrue);
      expect(segments.first.text, 'The First Contradiction');
      expect(segments.last.blockIndex, 1);
    });
  });

  group('Arabic', () {
    test('a quoted verse goes to its own voice', () {
      final segments = segmentsOf(
        'Allah says: بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ meaning In the name '
        'of Allah.',
      );
      expect(segments.map((s) => s.language), [
        SpeechLanguage.english,
        SpeechLanguage.arabic,
        SpeechLanguage.english,
      ]);
      expect(segments[1].text, 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ');
    });

    test('a word or two inside English is left out', () {
      final segments = segmentsOf('The word تقوى means God-consciousness.');
      expect(segments.single.language, SpeechLanguage.english);
      expect(segments.single.text, 'The word means God-consciousness.');
    });

    test('an Arabic paragraph is Arabic, Persian is Persian', () {
      expect(
        segmentsOf('اللهم صل على محمد').single.language,
        SpeechLanguage.arabic,
      );
      expect(
        segmentsOf('ای خدا چگونه').single.language,
        SpeechLanguage.persian,
      );
    });
  });

  test('long paragraphs are cut at sentence ends', () {
    final sentence = 'This is one sentence of the paragraph. ';
    final segments = segmentsOf(sentence * 20, maxChars: 200);
    expect(segments.length, greaterThan(3));
    for (final s in segments) {
      expect(s.text.length, lessThanOrEqualTo(200));
      expect(s.text, endsWith('.'));
      expect(s.blockIndex, 0);
    }
  });
}
