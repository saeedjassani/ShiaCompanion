import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/l10n/app_language.dart';
import 'package:shia_companion/pages/zikr/zikr_content_parser.dart';
import 'package:shia_companion/pages/zikr/zikr_form_helpers.dart';
import 'package:shia_companion/pages/zikr/zikr_slides.dart';
import 'package:shia_companion/services/zikr_translations.dart';

const _verse1 = 'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ';
const _verse2 = 'اَللّٰهُمَّ اغْفِرْ لِيْ';
const _content =
    'Say [this](https://example.com) first:\n'
    '\n'
    '$_verse1\nALLAAHUMMA SALLE\nO Allah, bless Muhammad\n'
    '## The second section\n'
    '$_verse2\nALLAAHUMMAGH FIR LEE\nO Allah, forgive me';

ZikrDocumentTranslation _doc(String code, Map<int, String> segments) =>
    ZikrDocumentTranslation(
      language: appLanguageFor(code)!,
      segments: segments,
    );

void main() {
  test('a zikr becomes one slide per segment, in reading order', () {
    final slides = buildZikrSlides([_content]);
    expect(slides.map((s) => s.kind), [
      ZikrSlideKind.note,
      ZikrSlideKind.verse,
      ZikrSlideKind.heading,
      ZikrSlideKind.verse,
    ]);
    expect(slides.map((s) => s.segment), [0, 1, 2, 3]);
    expect(slides[0].english, 'Say this first:');
    expect(slides[1].arabic, _verse1);
    expect(slides[1].transliteration, 'ALLAAHUMMA SALLE');
    expect(slides[1].english, 'O Allah, bless Muhammad');
    expect(slides[2].english, 'The second section');
  });

  test('a verse shows every chosen language, in the order chosen', () {
    final verse = buildZikrSlides([_content])[1];
    final translations = {
      'fa': _doc('fa', {1: 'خدایا بر محمد درود فرست'}),
      'ur': _doc('ur', {1: 'اے اللہ'}),
    };
    final text = verse.textFor(['ar', 'fa', 'en'], translations)!;
    expect(text.arabic, _verse1);
    expect(text.transliteration, isNull);
    expect(text.translations.map((t) => t.language.code), ['fa', 'en']);
    expect(text.translations.first.text, 'خدایا بر محمد درود فرست');

    // Without the Arabic, only what was asked for.
    final urdu = verse.textFor(['ur'], translations)!;
    expect(urdu.arabic, isNull);
    expect(urdu.translations.single.text, 'اے اللہ');
  });

  test('a verse with nothing in the chosen language keeps its Arabic', () {
    final verse = buildZikrSlides([_content])[1];
    expect(verse.textFor(['gu'], const {})!.arabic, _verse1);
  });

  test('an instruction in none of the languages on screen is passed over', () {
    final slides = buildZikrSlides([_content]);
    expect(slides[0].textFor(['ar'], const {}), isNull);
    expect(
      visibleZikrSlides(slides, ['ar'], const {}).slides.map((s) => s.segment),
      [1, 3],
    );
    // Its Arabic stands in when Arabic is all there is on screen, not
    // beside a language that already says it.
    final arabic = {
      'ar': _doc('ar', {0: 'قل أولًا'}),
    };
    expect(
      slides[0].textFor(['ar'], arabic)!.translations.single.text,
      'قل أولًا',
    );
    expect(
      slides[0]
          .textFor(['ar', 'en'], arabic)!
          .translations
          .map((t) => t.language.code),
      ['en'],
    );
  });

  test('a zikr of prose alone falls back to English over nothing', () {
    final slides = buildZikrSlides(['Give charity.\nVisit the sick.']);
    final visible = visibleZikrSlides(slides, ['ar'], const {});
    expect(visible.slides, hasLength(2));
    expect(visible.lines, ['ar', 'en']);
  });

  test('each part opens with its label, and segments run on', () {
    const parts = [
      'First part\n$_verse1\nA\nOne',
      '$_verse2\n$_verse1\nB\nTwo',
    ];
    final slides = buildZikrSlides(parts);
    expect(slides.map((s) => s.kind), [
      ZikrSlideKind.title,
      ZikrSlideKind.verse,
      ZikrSlideKind.title,
      ZikrSlideKind.verse,
    ]);
    expect(slides.map((s) => s.segment), [0, 1, 2, 3]);
    expect(slides[0].textFor(['ar'], const {})!.isEmpty, isTrue);
    expect(slides[2].textFor(['en'], const {})!.arabic, _verse2);
  });

  test('names are added before their line, outside the numbering', () {
    final slides = buildZikrSlides(
      ['$_verse1\nA\nOne\n$_verse2\nB\nTwo'],
      names: {3: 'An-Nas'},
    );
    expect(slides.map((s) => s.kind), [
      ZikrSlideKind.verse,
      ZikrSlideKind.title,
      ZikrSlideKind.verse,
    ]);
    expect(slides[1].textFor(['ur'], const {})!.name, 'An-Nas');
    expect(slides[2].segment, 1);
  });

  test('starts where the reader is', () {
    final slides = buildZikrSlides([
      'First\n$_verse1\nA\nOne\n$_verse2\nB\nTwo',
      'Second\n$_verse1\nA\nOne\n$_verse2\nB\nTwo',
    ]);
    expect(zikrSlideIndexAt(slides, 0, null), 0);
    expect(zikrSlideIndexAt(slides, 1, null), 3);
    expect(zikrSlideIndexAt(slides, 1, 0), 3, reason: 'its title');
    expect(zikrSlideIndexAt(slides, 1, 3), 5);
    expect(zikrSlideIndexAt(slides, 1, 5), 5, reason: 'its translation line');
    expect(zikrSlideIndexAt(slides, 0, 99), 2, reason: 'the part\'s last');
    expect(zikrSlideIndexAt(const [], 0, null), 0);
  });

  test('chosen lines keep their order and skip what is not offered', () {
    expect(
      shownSlideLines(
        chosen: ['fa', 'ar', 'gu'],
        offered: ['ar', 'en', 'fa'],
        fallback: ['ar', 'en'],
      ),
      ['fa', 'ar'],
    );
    expect(
      shownSlideLines(
        chosen: ['gu'],
        offered: ['ar', 'en'],
        fallback: ['ar', 'en'],
      ),
      ['ar', 'en'],
    );
    expect(
      shownSlideLines(chosen: null, offered: ['ar', 'en'], fallback: ['xx']),
      ['ar'],
    );
    expect(orderedSlideLines(['fa', 'en', 'translit', 'ar']), [
      'ar',
      'translit',
      'fa',
      'en',
    ]);
  });

  // The slides number segments themselves; every zikr has to agree with the
  // numbering its translations are written to.
  test('every zikr is numbered as its translations are', () {
    var checked = 0;
    for (final file in Directory('assets/zikr').listSync().whereType<File>()) {
      final Object? data;
      try {
        data = json.decode(file.readAsStringSync());
      } on FormatException {
        continue;
      }
      if (data is! Map) continue;
      final tabs = data['tabs'];
      final contents = buildVisibleZikrTabContents(
        primary: data['data']?.toString() ?? '',
        extraTabs: tabs is List
            ? tabs.map((tab) => tab?.toString() ?? '')
            : const <String>[],
      );
      final slides = buildZikrSlides(contents);
      expect(
        {
          for (final slide in slides)
            if (slide.kind == ZikrSlideKind.verse) slide.segment,
        },
        ZikrContentParser.verseSegmentNumbers(contents),
        reason: file.path,
      );
      checked++;
    }
    expect(checked, greaterThan(700));
  });
}
