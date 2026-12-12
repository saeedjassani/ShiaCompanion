import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/theme/app_palette.dart';
import 'package:shia_companion/pages/account_page.dart';
import 'package:shia_companion/pages/settings_page.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:shia_companion/utils/app_text_scale.dart';
import 'package:shia_companion/utils/language_provider.dart';
import 'package:shia_companion/utils/calendar_tradition.dart';
import 'package:shia_companion/utils/prayer_calculation_method.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/theme_mode.dart';
import 'package:shia_companion/utils/theme_palette.dart';

import 'firebase_test_doubles.dart';

const _profile = AccountProfile(
  name: 'Zahra Ali',
  initials: 'ZA',
  email: 'zahra@example.com',
  provider: 'Google',
);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    await setUpFirebaseForRenderTests();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
  });

  testWidgets('signed out, the first card asks to sign in', (tester) async {
    await _pump(tester, const SettingsPage());

    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Keep your favorites safe'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Free. Takes a few seconds.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Maybe later shrinks the sign-in card to one row, for good', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());

    await tester.tap(find.text('Maybe later'));
    await tester.pumpAndSettle();
    expect(find.text('Keep your favorites safe'), findsNothing);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Back up and sync'), findsOneWidget);

    // Still one row the next time Settings opens.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, const SettingsPage());
    expect(find.text('Keep your favorites safe'), findsNothing);

    // The row opens the card again.
    await tester.tap(find.text('Back up and sync'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('signed in, the first card says who and that it is backed up', (
    tester,
  ) async {
    await _pump(
      tester,
      SettingsPage(profile: _profile, checkBackup: () async => true),
    );

    expect(find.text('Zahra Ali'), findsOneWidget);
    expect(find.text('zahra@example.com'), findsOneWidget);
    expect(find.text('Backed up'), findsOneWidget);
    expect(find.text('Keep your favorites safe'), findsNothing);
  });

  testWidgets('says so when the backup cannot be confirmed', (tester) async {
    await _pump(
      tester,
      SettingsPage(profile: _profile, checkBackup: () async => false),
    );

    expect(find.text('Offline · backs up when you reconnect'), findsOneWidget);
  });

  testWidgets('each row shows its current value', (tester) async {
    await _pump(tester, const SettingsPage());

    for (final label in ['APPEARANCE', 'PRAYER TIMES', 'READING', 'SUPPORT']) {
      await tester.scrollUntilVisible(find.text(label), 200);
      expect(find.text(label), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.text('Theme'), -200);
    expect(find.text('Same as phone'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('None'), findsOneWidget);
    expect(find.text('5 times'), findsOneWidget);
  });

  testWidgets('Theme opens the three choices and applies one', (tester) async {
    late ThemeModeProvider themes;
    await _pump(
      tester,
      const SettingsPage(),
      onThemes: (provider) => themes = provider,
    );

    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Light or dark, as your phone is set'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themes.themeMode, ThemeMode.dark);
    expect(find.text('Dark'), findsOneWidget, reason: 'the row shows it');
  });

  testWidgets('Color lists every color and applies one', (tester) async {
    await _pump(tester, const SettingsPage());
    expect(find.text('Brown'), findsOneWidget, reason: 'the row shows it');

    await tester.tap(find.text('Color'));
    await tester.pumpAndSettle();
    for (final name in ['Clear', 'Gray', 'Green', 'Teal', 'Purple']) {
      expect(find.text(name), findsOneWidget);
    }

    await tester.tap(find.text('Green'));
    await tester.pumpAndSettle();
    expect(SP.prefs.getString(ThemePaletteProvider.prefsKey), 'green');
    expect(find.text('Green'), findsOneWidget, reason: 'the row shows it');
  });

  testWidgets('Custom opens sliders that recolour the app and save', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());
    await tester.tap(find.text('Color'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();

    expect(find.text('Custom color'), findsOneWidget);
    expect(find.text('Hue'), findsOneWidget);
    expect(find.text('Intensity'), findsOneWidget);
    expect(find.byType(Slider), findsNWidgets(2));

    await tester.drag(find.byType(Slider).first, const Offset(80, 0));
    await tester.pumpAndSettle();
    final stored = SP.prefs.getString(ThemePaletteProvider.prefsKey);
    expect(stored, startsWith('custom:'));
    final palette = AppPalette.parse(stored)!;
    expect(palette.isCustom, isTrue);
    expect(palette.intensity, 100, reason: 'it started from the brown');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Custom'), findsOneWidget, reason: 'the row shows it');
  });

  testWidgets('a short value stays on one line, never broken mid-word', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());

    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    for (final value in ['Light', '100%']) {
      final text = find.text(value);
      await tester.ensureVisible(text);
      final paragraph = tester.renderObject<RenderParagraph>(text);
      expect(
        paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: value.length),
            )
            .map((box) => box.top)
            .toSet(),
        hasLength(1),
        reason: '"$value" fits on one line',
      );
    }
  });

  testWidgets('Adjust Hijri date moves the date and shows by how much', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());

    await _reveal(tester, find.text('Adjust Hijri date'));
    await tester.tap(find.text('Adjust Hijri date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 day ahead'));
    await tester.pumpAndSettle();

    expect(SP.prefs.getInt('adjust_hijri_date'), 1);
    expect(find.text('1 day ahead'), findsOneWidget);
  });

  testWidgets('Calculation method: Automatic, or one of the Shia methods', (
    tester,
  ) async {
    addTearDown(resetPrayerCalculationMethodForTest);
    await _pump(tester, const SettingsPage());

    await _reveal(tester, find.text('Calculation method'));
    // Calculation method's, and Event dates'.
    expect(find.text('Automatic'), findsNWidgets(2));
    await tester.tap(find.text('Calculation method'));
    await tester.pumpAndSettle();
    expect(find.text('By your location: Leva Institute, Qum'), findsOneWidget);
    expect(find.text('Holy shrines of Iraq'), findsOneWidget);
    await tester.tap(find.text('University of Tehran'));
    await tester.pumpAndSettle();

    expect(SP.prefs.getString(prayerCalculationMethodKey), 'tehran');
    expect(prayerCalculationMethod.value, PrayerCalculationMethod.tehran);
    expect(find.text('University of Tehran'), findsOneWidget);
  });

  testWidgets('Event dates: Automatic, or one tradition\'s dates', (
    tester,
  ) async {
    addTearDown(resetPrayerCalculationMethodForTest);
    addTearDown(resetCalendarTraditionForTest);
    await _pump(tester, const SettingsPage());

    await _reveal(tester, find.text('Event dates'));
    await tester.tap(find.text('Event dates'));
    await tester.pumpAndSettle();
    expect(
      find.text('Every date until your location is known'),
      findsOneWidget,
    );
    expect(find.text('Iran and Iraq'), findsOneWidget);
    await tester.tap(find.text('Indian subcontinent'));
    await tester.pumpAndSettle();

    expect(SP.prefs.getString(calendarTraditionKey), 'subcontinent');
    expect(calendarTradition.value, CalendarTradition.subcontinent);
    expect(find.text('Indian subcontinent'), findsOneWidget);
  });

  testWidgets('App text size opens a slider', (tester) async {
    await _pump(tester, const SettingsPage());

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App text size'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    expect(
      find.text('Makes all text bigger or smaller, including zikr.'),
      findsOneWidget,
    );
  });

  testWidgets('Text & reading opens the reader\'s reading settings', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());

    await tester.ensureVisible(find.text('Text & reading'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Text & reading'));
    await tester.pumpAndSettle();
    expect(find.text('Arabic size'), findsOneWidget);
    expect(find.text('Keep screen on'), findsOneWidget);
  });

  testWidgets('reflows at 1.5x text on a small phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(
      tester,
      SettingsPage(profile: _profile, checkBackup: () async => true),
    );
    expect(tester.takeException(), isNull);
  });
}

/// Scrolls [finder] to the middle of the page, clear of the app bar.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  void Function(ThemeModeProvider)? onThemes,
}) async {
  if (tester.view.physicalSize == const Size(2400, 1800)) {
    // A phone rather than the test default's 800 x 600 window.
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final provider = ThemeModeProvider();
            onThemes?.call(provider);
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => ThemePaletteProvider()),
        ChangeNotifierProvider(create: (_) => AppTextScaleProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: MaterialApp(theme: buildAppTheme(Brightness.light), home: page),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}
