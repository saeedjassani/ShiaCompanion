import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/l10n/app_language.dart';
import 'package:shia_companion/pages/zikr/zikr_slides.dart';
import 'package:shia_companion/services/zikr_translations.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/quran_portion.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Juz 1 opens on al-Fatihah and runs into al-Baqarah, whose text has notes
  // ahead of its first verse; juz 2 starts part-way through a surah; juz 30
  // runs over 37 of them.
  for (final juz in [1, 2, 30]) {
    test('juz $juz is translated verse for verse', () async {
      final persian = appLanguageFor('fa')!;
      final portion = (await loadJuzPortion(juz, rootBundle))!;
      final translation = (await portion.translationIn(persian, rootBundle))!;
      final spans = portion.index.spans;
      expect(portion.sources, hasLength(spans.length));

      final slides = [
        for (final slide in buildZikrSlides(
          [portion.data],
          names: {
            for (final span in spans) span.start: ?span.startsSurah?.fullTitle,
          },
        ))
          if (slide.name == null) slide,
      ];
      expect(slides, hasLength(spans.length));

      for (final (i, span) in spans.indexed) {
        expect(slides[i].segment, i);
        expect(slides[i].lineIndex, span.start);
        final ayah = span.ayah;
        if (ayah == null) continue;
        // Counted from the surah's end, which nothing but verses reaches.
        final surah = await ZikrTranslations.instance.documentIn(
          persian,
          uidForSurah(span.surah)!,
          rootBundle,
        );
        final numbers = surah!.segments.keys.toList()..sort();
        final fromEnd = ayahCountOf(span.surah)! - ayah;
        expect(
          translation.segment(i),
          surah.segment(numbers[numbers.length - 1 - fromEnd]),
          reason: '${span.surah}:$ayah',
        );
      }
    });
  }
}
