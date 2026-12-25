import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/models/prayer_guide.dart';
import 'package:shia_companion/pages/prayer_guide/prayer_guide_page.dart';
import 'package:shia_companion/pages/prayer_guide/prayer_guide_widgets.dart';
import 'package:shia_companion/pages/prayer_guide/prayer_steps_page.dart';
import 'package:shia_companion/pages/prayer_guide/wudu_page.dart';
import 'package:shia_companion/services/prayer_guide_repository.dart';
import 'package:shia_companion/services/zikr_translations.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/prayer_posture_photo.dart';

import 'ui/firebase_test_doubles.dart';

const _phone = Size(393, 852);
const _smallPhone = Size(320, 568);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(setUpFirebaseForRenderTests);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    items.addAll({
      for (final uid in ['F66', 'I4', 'I9', 'D1', 'D3', 'D5', 'D7', 'D9'])
        uid: 'Zikr $uid',
      'D10': 'Zikr D10',
    });
    PrayerGuideRepository.clearCache();
  });

  tearDown(() async {
    showTransliteration = false;
    L10n.current = lookupAppLocalizations(const Locale('en'));
    await ZikrTranslations.instance.setLanguage('en', rootBundle);
  });

  Future<PrayerGuideContent> setLanguage(
    WidgetTester tester,
    String code,
  ) async {
    L10n.current = lookupAppLocalizations(Locale(code));
    return (await tester.runAsync(() async {
      await ZikrTranslations.instance.setLanguage(code, rootBundle);
      return PrayerGuideContent.load(rootBundle);
    }))!;
  }

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    String language = 'en',
    Size size = _phone,
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the front page is a table of rakaat', (tester) async {
    final content = await setLanguage(tester, 'en');
    await pump(tester, PrayerGuidePage(guide: content.guide));

    for (final row in ['Fajr', 'Zuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(find.text(row), findsOneWidget);
    }
    expect(find.text('2 rakaat · surahs aloud'), findsOneWidget);
    expect(find.text('3 rakaat · surahs aloud'), findsOneWidget);
    expect(find.text('4 rakaat · surahs aloud'), findsOneWidget);
    expect(find.text('4 rakaat · surahs quietly'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.textContaining('Ayatollah Sayyid Ali al-Sistani'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
  });

  testWidgets('a prayer is followed step by step', (tester) async {
    final content = await setLanguage(tester, 'en');
    await pump(
      tester,
      PrayerStepsPage(prayer: DailyPrayer.fajr, content: content),
    );

    final steps = prayerSteps(DailyPrayer.fajr);
    for (var i = 0; i < steps.length; i++) {
      final title = content.guide.text('step.${steps[i].kind.name}.title');
      expect(find.text('Step ${i + 1} of 21'), findsOneWidget);
      expect(find.text('Rakaat ${steps[i].rakaat} of 2'), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      if (i < steps.length - 1) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('Next'), findsNothing);
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('Step 20 of 21'), findsOneWidget);
  });

  testWidgets('the list jumps to a step', (tester) async {
    final content = await setLanguage(tester, 'en');
    await pump(
      tester,
      PrayerStepsPage(prayer: DailyPrayer.maghrib, content: content),
    );
    await tester.tap(find.text('All steps'));
    await tester.pumpAndSettle();
    expect(find.text('RAKAAT 1 OF 3'), findsOneWidget);
    await tester.ensureVisible(find.text('Qunut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qunut'));
    await tester.pumpAndSettle();
    expect(find.text('Rakaat 2 of 3'), findsOneWidget);
    expect(find.text('Step 14 of 29'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
  });

  testWidgets('shows the Quran and the reader\'s own aids', (tester) async {
    final content = await setLanguage(tester, 'en');
    await pump(
      tester,
      PrayerStepsPage(
        prayer: DailyPrayer.fajr,
        initialStep: 2,
        content: content,
      ),
    );
    // Seven verses from the app's own Surah al-Fatihah.
    await tester.scrollUntilVisible(
      find.text('Guide us on the straight path,'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('BISMIL', skipOffstage: false), findsNothing);
    final show = find.text('Show how to say it in English letters');
    await tester.scrollUntilVisible(
      show,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(showTransliteration, isTrue);
    expect(show, findsNothing);
    expect(find.textContaining('BISMIL', skipOffstage: false), findsOneWidget);
  });

  test('every posture has its photo', () async {
    for (final posture in PrayerPosture.values) {
      final photo = await rootBundle.load(
        PrayerPosturePhoto.assetPath(posture),
      );
      expect(photo.lengthInBytes, greaterThan(10000), reason: posture.name);
    }
  });

  testWidgets('the photo and the progress are read out', (tester) async {
    final handle = tester.ensureSemantics();
    final content = await setLanguage(tester, 'en');
    await pump(
      tester,
      PrayerStepsPage(
        prayer: DailyPrayer.fajr,
        initialStep: 4,
        content: content,
      ),
    );
    expect(
      find.bySemanticsLabel(
        'Photo: worshippers bowing with their hands on their knees',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Ruku (bowing). Step 5 of 21. Rakaat 1 of 2'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('in Urdu, nothing is English and the photo is not mirrored', (
    tester,
  ) async {
    final content = await setLanguage(tester, 'ur');
    await pump(
      tester,
      PrayerStepsPage(
        prayer: DailyPrayer.fajr,
        initialStep: 6,
        content: content,
      ),
      language: 'ur',
    );
    final photo = find.byType(PrayerPosturePhoto);
    expect(Directionality.of(tester.element(photo)), TextDirection.rtl);
    final image = tester.widget<Image>(
      find.descendant(of: photo, matching: find.byType(Image)),
    );
    expect(image.matchTextDirection, isFalse);
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final shown = text.data ?? text.textSpan?.toPlainText() ?? '';
      expect(shown, isNot(matches(RegExp('[A-Za-z]{3}'))));
    }
  });

  testWidgets('a transliteration set on stays out of Urdu', (tester) async {
    showTransliteration = true;
    final content = await setLanguage(tester, 'ur');
    await pump(
      tester,
      PrayerStepsPage(
        prayer: DailyPrayer.fajr,
        initialStep: 4,
        content: content,
      ),
      language: 'ur',
    );
    expect(find.textContaining('SUBHAAN', skipOffstage: false), findsNothing);
  });

  // Every step kind in the longest prayer, where a line has least room.
  for (final (language, scale) in [
    ('en', 1.0),
    ('en', 2.0),
    ('ur', 1.6),
    ('ar', 1.6),
    ('fa', 1.6),
    ('gu', 1.6),
    ('fr', 2.0),
  ]) {
    testWidgets('fits a 320 px phone in $language at ${scale}x', (
      tester,
    ) async {
      showTransliteration = true;
      final content = await setLanguage(tester, language);
      final dark = scale > 1 ? Brightness.dark : Brightness.light;
      final steps = prayerSteps(DailyPrayer.isha);
      final seen = <PrayerStepKind>{};
      for (var i = 0; i < steps.length; i++) {
        if (!seen.add(steps[i].kind)) continue;
        await pump(
          tester,
          PrayerStepsPage(
            key: ValueKey(i),
            prayer: DailyPrayer.isha,
            initialStep: i,
            content: content,
          ),
          language: language,
          size: _smallPhone,
          textScale: scale,
          brightness: dark,
        );
        expect(tester.takeException(), isNull, reason: steps[i].kind.name);
      }
      expect(seen, PrayerStepKind.values.toSet());

      for (final page in [
        PrayerGuidePage(guide: content.guide),
        WuduPage(guide: content.guide),
      ]) {
        await pump(
          tester,
          page,
          language: language,
          size: _smallPhone,
          textScale: scale,
          brightness: dark,
        );
        for (var i = 0; i < 12; i++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -500),
          );
          await tester.pump();
        }
        expect(tester.takeException(), isNull, reason: '$page');
      }
    });
  }
}
