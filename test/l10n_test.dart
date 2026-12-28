import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show MaterialLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/l10n/app_language.dart';
import 'package:shia_companion/l10n/hijri_l10n.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/l10n/roman_urdu.dart';
import 'package:shia_companion/services/zikr_translations.dart';
import 'package:shia_companion/utils/language_provider.dart';
import 'package:shia_companion/utils/prayer_times.dart';
import 'package:shia_companion/widgets/legacy_material_bridge.dart';

/// Serves [files] as assets, with an AssetManifest.bin listing them - all
/// [ZikrTranslations] needs to discover a language and load its titles.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<Object?, Object?>{
        for (final path in files.keys)
          path: <Object?>[
            <Object?, Object?>{'asset': path},
          ],
      })!;
    }
    final content = files[key];
    if (content == null) throw FlutterError('Unable to load asset: $key');
    return ByteData.sublistView(utf8.encode(content));
  }
}

final _arabicTitles = _FakeBundle({
  zikrTranslationIndexPath('ar'): '{"titles": {"G4": "زيارة عاشوراء"}}',
});

void main() {
  group('app text', () {
    test('every shipped ARB file is a language the app knows', () {
      for (final locale in AppLocalizations.supportedLocales) {
        expect(appLanguageFor(locale.toString()), isNotNull,
            reason: 'Add $locale to appLanguages in '
                'lib/l10n/app_language.dart');
      }
      expect(LanguageProvider.appTextLanguages.first.code, 'en');
    });

    test('no translation uses a placeholder English does not declare', () {
      final english = _arb('lib/l10n/app_en.arb');
      final translations = Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .where((f) => RegExp(r'app_\w+\.arb$').hasMatch(f.path))
          .where((f) => !f.path.endsWith('app_en.arb'));
      for (final file in translations) {
        final translated = _arb(file.path);
        for (final entry in translated.entries) {
          if (entry.key.startsWith('@')) continue;
          expect(english.containsKey(entry.key), isTrue,
              reason: '${file.path}: ${entry.key} is not in app_en.arb');
          final declared =
              ((english['@${entry.key}'] as Map?)?['placeholders'] as Map?)
                      ?.keys
                      .toSet() ??
                  const <String>{};
          expect(_placeholders(entry.value as String).difference(declared),
              isEmpty,
              reason: '${file.path}: ${entry.key} - a misspelt placeholder '
                  'would show literally on screen');
        }
      }
    });

    testWidgets('context.l10n falls back to English without delegates',
        (tester) async {
      late String text;
      await tester.pumpWidget(Builder(builder: (context) {
        text = context.l10n.commonCancel;
        return const SizedBox();
      }));
      expect(text, 'Cancel');
    });
  });

  group('names that double as identifiers', () {
    test('every prayer name has a display name', () {
      final names = [...PrayerTime().getTimeNames(), 'Midnight'];
      for (final name in names) {
        expect(localizedPrayerName(name), isNotEmpty);
      }
      // English shows the identifiers themselves.
      expect(names.map(localizedPrayerName), names);
      expect(localizedPrayerName('Unknown'), 'Unknown');
    });

    test('weekday and Hijri month names cover every value', () {
      expect(
        [for (var day = 1; day <= 7; day++) shortWeekdayName(day)],
        ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      );
      expect(hijriMonthName(1), 'Muharram');
      expect(hijriMonthName(12), 'Dhu Al-Hijjah');
      expect(
        {for (var month = 1; month <= 12; month++) hijriMonthShortName(month)},
        hasLength(12),
      );
    });
  });

  group('digits', () {
    test('English keeps 0-9', () {
      expect(
          localizeDigits('5:25 am', lookupAppLocalizations(const Locale('en'))),
          '5:25 am');
    });

    testWidgets('Arabic writes numbers in Arabic-Indic digits', (tester) async {
      SharedPreferences.setMockInitialValues(
          {LanguageProvider.appLanguagePrefsKey: 'ar'});
      final provider = LanguageProvider();
      addTearDown(() async {
        await provider.setAppLanguage(englishLanguageCode);
        provider.dispose();
      });
      await tester.runAsync(() async {
        while (provider.appLanguage.code != 'ar') {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });

      // Hand-built strings, int placeholders, and intl dates and numbers.
      expect(localizeDigits('5:25 am'), '٥:٢٥ am');
      expect(L10n.current.calendarDaysAgo(5), contains('٥'));
      expect(DateFormat('d').format(DateTime(2026, 10, 18)), '١٨');
      expect(NumberFormat.decimalPattern().format(1448), '١٬٤٤٨');
    });

    testWidgets('a new app language has its zikr titles loaded by the rebuild',
        (tester) async {
      SharedPreferences.setMockInitialValues(const {});
      // An earlier test's provider left the bundle listing pending in its
      // own fake-async zone; start from a clean slate.
      ZikrTranslations.instance.debugReset();
      addTearDown(ZikrTranslations.instance.debugReset);
      late LanguageProvider provider;
      String? titleAtRebuild;
      await tester.runAsync(() async {
        provider = LanguageProvider(bundle: _arabicTitles);
        while (provider.translationLanguages.length < 2) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        void firstRebuild() {
          titleAtRebuild = ZikrTranslations.instance.titleFor('G4');
          provider.removeListener(firstRebuild);
        }

        provider.addListener(firstRebuild);
        await provider.setAppLanguage('ar');
        await provider.setAppLanguage(englishLanguageCode);
        provider.dispose();
      });

      // What the Today cards and every other title redraw with.
      expect(titleAtRebuild, 'زيارة عاشوراء');
    });

    test('Urdu and Gujarati write their own digits, not intl\'s 0-9', () {
      final ur = lookupAppLocalizations(const Locale('ur'));
      final gu = lookupAppLocalizations(const Locale('gu'));
      expect(localizeDigits('5:25', ur), '۵:۲۵');
      expect(localizeDigits('5:25', gu), '૫:૨૫');
      expect(asciiDigits('۳۳:۳۳ ٢ ૧૮'), '33:33 2 18');
    });

    test('a prayer time gets the language\'s am/pm', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final ur = lookupAppLocalizations(const Locale('ur'));
      final fa = lookupAppLocalizations(const Locale('fa'));
      expect(localizeClockTime('05:12 pm', en), '05:12 pm');
      expect(localizeClockTime('05:12 am', ur), '۰۵:۱۲ ${ur.timeAm}');
      expect(localizeClockTime('7:45 PM', fa), '۷:۴۵ ${fa.timePm}');
    });

    testWidgets('Urdu dates and numbers come out in Urdu digits and am/pm',
        (tester) async {
      SharedPreferences.setMockInitialValues(
          {LanguageProvider.appLanguagePrefsKey: 'ur'});
      final provider = LanguageProvider();
      addTearDown(() async {
        await provider.setAppLanguage(englishLanguageCode);
        provider.dispose();
      });
      await tester.runAsync(() async {
        // Past the provider's own load, which would otherwise land after.
        while (provider.translationLanguages.isEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        await provider.setAppLanguage('ur');
      });

      expect(L10n.current.calendarDaysAgo(5), contains('۵'));
      expect(DateFormat('h:mm a').format(DateTime(2026, 10, 18, 19, 5)),
          '۷:۰۵ ${L10n.current.timePm}');
      expect(NumberFormat.decimalPattern().format(1448), '۱,۴۴۸');
    });

    testWidgets('Material\'s locale load does not undo the Urdu digits',
        (tester) async {
      String? shown;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ur'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
          IntlSymbolsDelegate(),
        ],
        home: Builder(builder: (context) {
          shown = DateFormat('h:mm a', 'ur').format(DateTime(2026, 1, 1, 5));
          return const SizedBox();
        }),
      ));
      expect(
          shown, '۵:۰۰ ${lookupAppLocalizations(const Locale('ur')).timeAm}');
    });
  });

  group('Roman Urdu', () {
    const locale = Locale.fromSubtags(languageCode: 'ur', scriptCode: 'Latn');

    test('a phone in either Urdu gets its own', () {
      expect(appLanguageForLocale(const Locale('ur'))?.code, 'ur');
      expect(appLanguageForLocale(const Locale('ur', 'PK'))?.code, 'ur');
      expect(appLanguageForLocale(locale)?.code, 'ur_Latn');
      expect(appLanguageForLocale(const Locale('de')), isNull);
      expect(appLanguageFor('ur_Latn')?.locale, locale);
      expect(
        LanguageProvider.appTextLanguages.map((l) => l.code),
        containsAll(['ur', 'ur_Latn']),
      );
    });

    test('has no Urdu script in the app text', () {
      final arabicScript = RegExp('[\u0600-\u06FF]');
      for (final entry in _arb('lib/l10n/app_ur_Latn.arb').entries) {
        expect(arabicScript.hasMatch('${entry.value}'), isFalse,
            reason: entry.key);
      }
    });

    testWidgets('reads left to right, with its own dates and 0-9',
        (tester) async {
      late TextDirection direction;
      late String okLabel;
      late String legacyLabel;
      late String date;
      late String time;
      late String number;
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...romanUrduFlutterDelegates,
          ...GlobalMaterialLocalizations.delegates,
          IntlSymbolsDelegate(),
        ],
        // As in main.dart: the bridge has localizations of its own.
        builder: (context, child) => LegacyMaterialBridge(child: child!),
        home: Builder(builder: (context) {
          direction = Directionality.of(context);
          okLabel = MaterialLocalizations.of(context).cancelButtonLabel;
          legacyLabel =
              legacy.MaterialLocalizations.of(context).cancelButtonLabel;
          final when = DateTime(2026, 12, 24, 17, 5);
          date = DateFormat('EEEE d MMMM', 'ur_Latn').format(when);
          time = DateFormat('h:mm a', 'ur_Latn').format(when);
          number = NumberFormat.decimalPattern('ur_Latn').format(1448);
          return Text(context.l10n.commonToday);
        }),
      ));
      expect(direction, TextDirection.ltr);
      expect(okLabel, 'Cancel');
      expect(legacyLabel, 'Cancel');
      expect(date, 'Jumerat 24 December');
      expect(time, '5:05 pm');
      expect(number, '1,448');
      expect(find.text('Aaj'), findsOneWidget);
      // Urdu's and English's own are left alone.
      expect(DateFormat('MMMM', 'en').format(DateTime(2026, 1)), 'January');
      expect(DateFormat('MMMM', 'ur').format(DateTime(2026, 1)), 'جنوری');
    });
  });

  testWidgets('every language reads its own way under the legacy bridge',
      (tester) async {
    for (final language in LanguageProvider.appTextLanguages) {
      late TextDirection direction;
      await tester.pumpWidget(MaterialApp(
        locale: language.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...romanUrduFlutterDelegates,
          ...GlobalMaterialLocalizations.delegates,
          IntlSymbolsDelegate(),
        ],
        builder: (context, child) => LegacyMaterialBridge(child: child!),
        home: Builder(builder: (context) {
          direction = Directionality.of(context);
          return const SizedBox();
        }),
      ));
      await tester.pumpAndSettle();
      expect(direction, language.textDirection, reason: language.code);
    }
  });

  test('the language catalog has the languages the app is prepared for', () {
    expect(appLanguages.map((l) => l.code), ['en', 'ur', 'ur_Latn', 'fa', 'ar', 'gu', 'fr']);
    expect(
      appLanguages.where((l) => l.isRtl).map((l) => l.code),
      ['ur', 'fa', 'ar'],
    );
  });
}

Map<String, dynamic> _arb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// The `{name}` / `{name, plural, ...}` placeholders a message uses.
/// `{name}` and `{name, plural, ...}` - not a select or plural branch such
/// as `1{Premier}` or `one{jour}`, whose brace follows its selector.
Set<String> _placeholders(String message) =>
    RegExp(r'(?<![\w=])\{([A-Za-z_]\w*)\s*[,}]')
    .allMatches(message)
    .map((m) => m.group(1)!)
    .toSet();
