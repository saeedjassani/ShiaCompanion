import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/models/prayer_guide.dart';
import 'package:shia_companion/services/prayer_guide_repository.dart';

// The order of each prayer, and that every language says every step of it
// (docs/PRAYER_GUIDE.md).

Map<String, dynamic> _readJson(String path) =>
    json.decode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _placeholder = RegExp(r'\{\w+\}');
final _link = RegExp(r'\]\(([^)]+)\)');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<PrayerStepKind> kindsIn(DailyPrayer prayer, int rakaat) => [
    for (final step in prayerSteps(prayer))
      if (step.rakaat == rakaat) step.kind,
  ];

  int countOf(DailyPrayer prayer, PrayerStepKind kind) =>
      prayerSteps(prayer).where((step) => step.kind == kind).length;

  group('the sequence', () {
    test('each prayer has its rakaat, seventeen in all', () {
      expect(
        {for (final p in DailyPrayer.values) p.name: p.rakaats},
        {'fajr': 2, 'zuhr': 4, 'asr': 4, 'maghrib': 3, 'isha': 4},
      );
      for (final prayer in DailyPrayer.values) {
        final rakaats = [for (final s in prayerSteps(prayer)) s.rakaat];
        expect(rakaats.toSet(), {for (var i = 1; i <= prayer.rakaats; i++) i});
        expect(rakaats, [...rakaats]..sort());
      }
    });

    test('Fajr, step by step', () {
      expect(kindsIn(DailyPrayer.fajr, 1), [
        PrayerStepKind.intention,
        PrayerStepKind.openingTakbir,
        PrayerStepKind.fatihah,
        PrayerStepKind.surah,
        PrayerStepKind.ruku,
        PrayerStepKind.standAfterRuku,
        PrayerStepKind.firstSajdah,
        PrayerStepKind.sitBetween,
        PrayerStepKind.secondSajdah,
        PrayerStepKind.sitAfter,
      ]);
      expect(kindsIn(DailyPrayer.fajr, 2), [
        PrayerStepKind.rise,
        PrayerStepKind.fatihah,
        PrayerStepKind.surah,
        PrayerStepKind.qunut,
        PrayerStepKind.ruku,
        PrayerStepKind.standAfterRuku,
        PrayerStepKind.firstSajdah,
        PrayerStepKind.sitBetween,
        PrayerStepKind.secondSajdah,
        PrayerStepKind.tashahhud,
        PrayerStepKind.salam,
      ]);
    });

    test('the third and fourth rakaat', () {
      const third = [
        PrayerStepKind.rise,
        PrayerStepKind.tasbihat,
        PrayerStepKind.ruku,
        PrayerStepKind.standAfterRuku,
        PrayerStepKind.firstSajdah,
        PrayerStepKind.sitBetween,
        PrayerStepKind.secondSajdah,
      ];
      for (final prayer in [
        DailyPrayer.zuhr,
        DailyPrayer.asr,
        DailyPrayer.isha,
      ]) {
        expect(kindsIn(prayer, 2).last, PrayerStepKind.tashahhud);
        expect(kindsIn(prayer, 3), [...third, PrayerStepKind.sitAfter]);
        expect(kindsIn(prayer, 4), [
          ...third,
          PrayerStepKind.tashahhud,
          PrayerStepKind.salam,
        ]);
      }
      expect(kindsIn(DailyPrayer.maghrib, 3), [
        ...third,
        PrayerStepKind.tashahhud,
        PrayerStepKind.salam,
      ]);
    });

    test('what every prayer has, and how often', () {
      for (final prayer in DailyPrayer.values) {
        final steps = prayerSteps(prayer);
        final reason = prayer.name;
        expect(steps.first.kind, PrayerStepKind.intention, reason: reason);
        expect(steps.last.kind, PrayerStepKind.salam, reason: reason);
        for (var rakaat = 1; rakaat <= prayer.rakaats; rakaat++) {
          final kinds = kindsIn(prayer, rakaat);
          expect(
            kinds.where(
              (k) =>
                  k == PrayerStepKind.firstSajdah ||
                  k == PrayerStepKind.secondSajdah,
            ),
            hasLength(2),
            reason: '$reason, rakaat $rakaat',
          );
          expect(kinds.where((k) => k == PrayerStepKind.ruku), hasLength(1));
        }
        expect(countOf(prayer, PrayerStepKind.openingTakbir), 1);
        expect(countOf(prayer, PrayerStepKind.salam), 1);
        expect(countOf(prayer, PrayerStepKind.rise), prayer.rakaats - 1);
        expect(countOf(prayer, PrayerStepKind.fatihah), 2);
        expect(countOf(prayer, PrayerStepKind.surah), 2);
        expect(countOf(prayer, PrayerStepKind.tasbihat), prayer.rakaats - 2);
        expect(
          countOf(prayer, PrayerStepKind.tashahhud),
          prayer.rakaats == 2 ? 1 : 2,
          reason: reason,
        );

        final qunut = [
          for (var i = 0; i < steps.length; i++)
            if (steps[i].kind == PrayerStepKind.qunut) i,
        ];
        expect(qunut, hasLength(1), reason: reason);
        expect(steps[qunut.single].rakaat, 2);
        expect(steps[qunut.single - 1].kind, PrayerStepKind.surah);
        expect(steps[qunut.single + 1].kind, PrayerStepKind.ruku);
      }
      expect(prayerSteps(DailyPrayer.fajr), hasLength(21));
      expect(prayerSteps(DailyPrayer.maghrib), hasLength(29));
      expect(prayerSteps(DailyPrayer.isha), hasLength(37));
    });

    test('aloud in Fajr, Maghrib and Isha, quietly otherwise', () {
      for (final prayer in DailyPrayer.values) {
        final expected = switch (prayer) {
          DailyPrayer.zuhr || DailyPrayer.asr => PrayerVoice.quiet,
          _ => PrayerVoice.aloud,
        };
        for (final step in prayerSteps(prayer)) {
          expect(step.voice, switch (step.kind) {
            PrayerStepKind.fatihah || PrayerStepKind.surah => expected,
            PrayerStepKind.tasbihat => PrayerVoice.quiet,
            PrayerStepKind.qunut => PrayerVoice.aloudRecommended,
            _ => null,
          }, reason: '${prayer.name} ${step.kind.name}');
        }
      }
    });

    test('what must be said is not marked recommended', () {
      List<String> required(PrayerStepKind kind) => [
        for (final r in PrayerStep(DailyPrayer.fajr, 1, kind).recitations)
          if (!r.recommended) r.id,
      ];
      expect(required(PrayerStepKind.openingTakbir), ['takbir']);
      expect(required(PrayerStepKind.fatihah), ['fatihah']);
      expect(required(PrayerStepKind.surah), ['qadr']);
      expect(required(PrayerStepKind.ruku), ['ruku']);
      expect(required(PrayerStepKind.firstSajdah), ['sajdah']);
      expect(required(PrayerStepKind.secondSajdah), ['sajdah']);
      expect(required(PrayerStepKind.tashahhud), ['tashahhud']);
      expect(required(PrayerStepKind.tasbihat), ['tasbihat']);
      // The first of the two is optional, which its cue says (Ruling 1091).
      expect(required(PrayerStepKind.salam), ['salamUs', 'salamAll']);
      expect(PrayerStepKind.qunut.recommended, isTrue);
      expect(PrayerStepKind.values.where((kind) => kind.recommended), [
        PrayerStepKind.qunut,
      ]);
    });

    test('al-Qadr in the first rakaat, al-Ikhlas in the second', () {
      for (final prayer in DailyPrayer.values) {
        final surahs = [
          for (final step in prayerSteps(prayer))
            if (step.kind == PrayerStepKind.surah) step,
        ];
        expect(
          [
            for (final step in surahs) [for (final r in step.recitations) r.id],
          ],
          [
            ['qadr'],
            // Said after al-Ikhlas, so only just before qunut.
            ['ikhlas', 'kadhalika'],
          ],
          reason: prayer.name,
        );
        expect(surahs.map((step) => step.textKey), [
          'step.surah.firstText',
          'step.surah.text',
        ]);
      }
    });

    test('refuge is sought before the first Fatihah only', () {
      for (final step in prayerSteps(DailyPrayer.maghrib)) {
        if (step.kind != PrayerStepKind.fatihah) continue;
        expect(
          step.recitations.any((r) => r.id == 'istiadha'),
          step.rakaat == 1,
        );
      }
    });
  });

  group('the text', () {
    final guide = _readJson(prayerGuideAssetPath);
    final english = (guide['text'] as Map).cast<String, String>();
    final recitations = guide['recitations'] as Map<String, dynamic>;
    final allRecitations = [
      for (final prayer in DailyPrayer.values)
        for (final step in prayerSteps(prayer)) ...step.recitations,
    ];

    /// Every key the screens read.
    Set<String> keysUsed() => {
      'page.intro',
      'page.source',
      'wudu.intro',
      'step.surah.firstText',
      for (final kind in PrayerStepKind.values) ...[
        'step.${kind.name}.title',
        'step.${kind.name}.text',
        for (var i = 0; i < kind.notes; i++) 'step.${kind.name}.note.$i',
      ],
      for (final step in WuduStep.values) ...[
        'wudu.${step.name}.title',
        'wudu.${step.name}.text',
      ],
      for (final r in allRecitations) ...[
        if (r.cue != null) 'cue.${r.cue}',
        if (r.surahUid == null)
          for (var i = 0; i < r.lines; i++) 'recite.${r.id}.$i',
      ],
    };

    test('has every step, and nothing the screens do not show', () {
      final lists = RegExp(r'^(before|know|wudu\.note|wudu\.breaks)\.\d+$');
      expect({
        for (final key in english.keys)
          if (!lists.hasMatch(key)) key,
      }, keysUsed());
      for (final prefix in ['before', 'know', 'wudu.note', 'wudu.breaks']) {
        expect(english, contains('$prefix.0'));
      }
    });

    test('has the Arabic and transliteration of every recitation', () {
      expect(recitations.keys.toSet(), {
        for (final r in allRecitations)
          if (r.surahUid == null) r.id,
      });
      for (final r in allRecitations) {
        if (r.surahUid case final uid?) {
          expect(File('assets/zikr/$uid').existsSync(), isTrue);
          continue;
        }
        final lines = recitations[r.id] as List;
        expect(lines, hasLength(r.lines), reason: r.id);
        for (final line in lines) {
          expect((line as Map)['ar'], matches(RegExp(r'[\u0621-\u064A]')));
          expect(line['tr'], matches(RegExp(r"^[A-Z' -]+$")));
        }
      }
    });

    for (final code in prayerGuideLanguages) {
      test('is complete in $code', () {
        final overlay = _readJson(prayerGuideTranslationPath(code));
        final wanted = {
          for (final key in english.keys)
            // The recitations are Arabic already, and an Arabic reader is
            // shown no meanings.
            if (code != 'ar' || !key.startsWith('recite.')) key,
        };
        expect(overlay.keys.toSet(), wanted);
        for (final MapEntry(:key, :value) in overlay.entries) {
          final source = english[key]!;
          expect((value as String).trim(), isNotEmpty, reason: key);
          // A title can be the same word ("Qunut"); a sentence cannot.
          if (!key.endsWith('.title')) {
            expect(value, isNot(source), reason: key);
          }
          Set<String?> found(RegExp pattern, String text) => {
            for (final match in pattern.allMatches(text)) match[0],
          };
          expect(
            found(_placeholder, value),
            found(_placeholder, source),
            reason: key,
          );
          expect(found(_link, value), found(_link, source), reason: key);
        }
      });
    }

    test('links only to zikrs that exist', () {
      final uids = _readJson('assets/zikr.json').keys.toSet();
      for (final text in english.values) {
        for (final match in _link.allMatches(text)) {
          expect(uids, contains(match[1]));
        }
      }
    });

    test('loads laid over the English', () async {
      final urdu = await PrayerGuideRepository.load(
        languageCode: 'ur',
        bundle: rootBundle,
      );
      expect(urdu.text('step.ruku.title'), 'رکوع');
      expect(
        urdu.text('step.intention.text', prayer: 'فجر'),
        contains('نمازِ فجر'),
      );
      expect(urdu.list('step.firstSajdah.note'), hasLength(5));
      expect(urdu.recitations['tashahhud'], hasLength(3));
      final unknown = await PrayerGuideRepository.load(
        languageCode: 'de',
        bundle: rootBundle,
      );
      expect(unknown.text('step.salam.title'), 'Salam');
    });
  });
}
