import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/zikr/zikr_content_viewer.dart';
import 'package:shia_companion/utils/font_preferences.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/zikr_wakelock.dart';
import 'package:shia_companion/widgets/page_chrome.dart';
import 'package:shia_companion/widgets/reader_text_sheet.dart';
import 'package:shia_companion/widgets/zikr_reading_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart' as wakelock;
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

class _FakeWakelockPlatform extends WakelockPlusPlatformInterface {
  bool isEnabled = false;
  bool refuses = false;
  final List<bool> toggles = <bool>[];

  @override
  Future<void> toggle({required bool enable}) async {
    toggles.add(enable);
    if (refuses) throw Exception('Wake Lock permission request denied');
    isEnabled = enable;
  }

  @override
  Future<bool> get enabled async => isEnabled;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WakelockPlusPlatformInterface originalWakelockPlatform;
  late _FakeWakelockPlatform fakeWakelock;
  late Object wakelockOwner;

  setUp(() async {
    originalWakelockPlatform = wakelock.wakelockPlusPlatformInstance;
    fakeWakelock = _FakeWakelockPlatform();
    wakelock.wakelockPlusPlatformInstance = fakeWakelock;
    wakelockOwner = Object();
    _resetReadingGlobals();
  });

  tearDown(() {
    syncZikrWakelockPreference(owner: wakelockOwner, isActive: false);
    wakelock.wakelockPlusPlatformInstance = originalWakelockPlatform;
    _resetReadingGlobals();
  });

  testWidgets('keep screen on preference controls active zikr wakelock',
      (tester) async {
    await _initPrefs(<String, Object>{});

    syncZikrWakelockPreference(owner: wakelockOwner, isActive: true);

    expect(fakeWakelock.isEnabled, isTrue);
    expect(fakeWakelock.toggles, <bool>[true]);

    fakeWakelock.toggles.clear();
    await _pumpPreferences(
      tester,
      onChanged: () =>
          syncZikrWakelockPreference(owner: wakelockOwner, isActive: true),
    );

    await _tapPreference(tester, 'Keep screen on');
    expect(SP.prefs.getBool('keep_awake'), isFalse);
    expect(fakeWakelock.isEnabled, isFalse);
    expect(fakeWakelock.toggles.last, isFalse);

    await _tapPreference(tester, 'Keep screen on');
    expect(SP.prefs.getBool('keep_awake'), isTrue);
    expect(fakeWakelock.isEnabled, isTrue);
    expect(fakeWakelock.toggles.last, isTrue);
  });

  testWidgets('a refused wakelock is not an uncaught error', (tester) async {
    await _initPrefs(<String, Object>{});
    fakeWakelock.refuses = true;

    syncZikrWakelockPreference(owner: wakelockOwner, isActive: true);
    syncZikrWakelockPreference(owner: wakelockOwner, isActive: false);
    await tester.pump();

    expect(fakeWakelock.toggles, <bool>[true, false]);
  });

  testWidgets('boolean reading preferences persist and update runtime flags',
      (tester) async {
    await _initPrefs(<String, Object>{
      'share_zikr_image': false,
      'showTransliteration': false,
      'showTranslation': false,
    });
    showTransliteration = false;
    showTranslation = false;

    await _pumpPreferences(tester);

    await _tapPreference(tester, 'Share as image');
    expect(SP.prefs.getBool('share_zikr_image'), isTrue);

    await _tapPreference(tester, 'Transliteration');
    expect(SP.prefs.getBool('showTransliteration'), isTrue);
    expect(showTransliteration, isTrue);

    await _tapPreference(tester, 'Translation');
    expect(SP.prefs.getBool('showTranslation'), isTrue);
    expect(showTranslation, isTrue);
  });

  testWidgets('font preferences persist and update reader globals',
      (tester) async {
    await _initPrefs(<String, Object>{});
    await _pumpPreferences(tester);

    await _tapPreference(tester, 'A+', occurrence: 0);
    expect(arabicFontSize, 34);
    expect(SP.prefs.getDouble('ara_font_size'), 34);

    await _tapPreference(tester, 'A+', occurrence: 1);
    expect(englishFontSize, 17);
    expect(SP.prefs.getDouble('eng_font_size'), 17);

    await _tapPreference(tester, 'Scheherazade');

    expect(arabicFont, 'Scheherazade');
    expect(await FontPreferences.getSelectedFont(), 'Scheherazade');
  });

  testWidgets('invalid saved Arabic font falls back to default',
      (tester) async {
    await _initPrefs(<String, Object>{'arabic_font': 'MissingFont'});

    expect(
        await FontPreferences.getSelectedFont(), FontPreferences.defaultFont);
    expect(SP.prefs.getString('arabic_font'), FontPreferences.defaultFont);
  });

  testWidgets('retired fonts migrate to Scheherazade, not back to Qalam',
      (tester) async {
    // Someone on MeQuran or Uthmani had already declined the default, so
    // dropping those fonts must not silently hand them Qalam.
    for (final retired in <String>['MeQuran', 'Uthmani']) {
      await _initPrefs(<String, Object>{'arabic_font': retired});

      expect(await FontPreferences.getSelectedFont(), 'Scheherazade',
          reason: '$retired should migrate to its replacement');
      expect(SP.prefs.getString('arabic_font'), 'Scheherazade');
    }
  });

  testWidgets('the old Show Reading Progress row is gone', (tester) async {
    await _initPrefs(<String, Object>{});
    await _pumpPreferences(tester);

    expect(find.textContaining('Reading Progress'), findsNothing);
    expect(find.text('Focus mode'), findsOneWidget);
  });

  testWidgets('Focus mode defaults off with no prefs set at all',
      (tester) async {
    await _initPrefs(<String, Object>{});
    await _pumpPreferences(tester);

    expect(
      tester
          .widget<CardSwitchRow>(find.ancestor(
            of: find.text('Focus mode'),
            matching: find.byType(CardSwitchRow),
          ))
          .value,
      isFalse,
    );
  });

  testWidgets('Focus mode toggles and persists zikr_focus_mode',
      (tester) async {
    await _initPrefs(<String, Object>{});
    await _pumpPreferences(tester);

    await _tapPreference(tester, 'Focus mode');
    expect(SP.prefs.getBool(zikrFocusModeKey), isTrue);

    await _tapPreference(tester, 'Focus mode');
    expect(SP.prefs.getBool(zikrFocusModeKey), isFalse);
  });

  testWidgets(
      'a seeded show_zikr_progress: false renders Focus mode on, before '
      'the migration has run', (tester) async {
    await _initPrefs(<String, Object>{legacyShowZikrProgressKey: false});
    await _pumpPreferences(tester);

    expect(
      tester
          .widget<CardSwitchRow>(find.ancestor(
            of: find.text('Focus mode'),
            matching: find.byType(CardSwitchRow),
          ))
          .value,
      isTrue,
    );
  });

  testWidgets(
      'Show Arabic as Paragraph is disabled while either English aid is on',
      (tester) async {
    await _initPrefs(<String, Object>{});
    await _pumpPreferences(tester);

    CardSwitchRow switchTile() => tester.widget<CardSwitchRow>(
          find.ancestor(
            of: find.text('Arabic as one paragraph'),
            matching: find.byType(CardSwitchRow),
          ),
        );

    expect(switchTile().onChanged, isNull);

    await _tapPreference(tester, 'Arabic as one paragraph');
    expect(SP.prefs.getBool('showArabicAsParagraph'), isNull,
        reason: 'a disabled switch must not respond to a tap');

    // Transliteration starts off, but Translation is still on, so the
    // paragraph switch stays disabled.
    expect(SP.prefs.getBool('showTransliteration'), isNull);
    expect(switchTile().onChanged, isNull);

    await _tapPreference(tester, 'Translation');
    // Now both aids are off, so the paragraph switch becomes usable.
    expect(switchTile().onChanged, isNotNull);

    await _tapPreference(tester, 'Arabic as one paragraph');
    expect(SP.prefs.getBool('showArabicAsParagraph'), isTrue);
    expect(showArabicAsParagraph, isTrue);

    // Turning either aid back on disables it again, without losing the
    // saved preference underneath.
    await _tapPreference(tester, 'Translation');
    expect(switchTile().onChanged, isNull);
    expect(SP.prefs.getBool('showArabicAsParagraph'), isTrue);
  });

  testWidgets('translation flags hide and show reader content', (tester) async {
    await _initPrefs(<String, Object>{});
    const content = 'اللهم صل\nTransliteration line\nTranslation line';

    showTransliteration = false;
    showTranslation = true;
    await _pumpContentViewer(tester, content);

    expect(
      find.text('TRANSLITERATION LINE', findRichText: true),
      findsNothing,
    );
    expect(find.text('Translation line', findRichText: true), findsOneWidget);

    showTransliteration = true;
    showTranslation = false;
    await _pumpContentViewer(tester, content);

    expect(
      find.text('TRANSLITERATION LINE', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Translation line', findRichText: true), findsNothing);
  });
}

Future<void> _initPrefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  await SP.init();
}

Future<void> _pumpPreferences(
  WidgetTester tester, {
  VoidCallback? onChanged,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ReaderTextSheet(onChanged: onChanged ?? () {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapPreference(WidgetTester tester, String label,
    {int? occurrence}) async {
  final finder =
      occurrence == null ? find.text(label) : find.text(label).at(occurrence);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pumpContentViewer(WidgetTester tester, String content) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ZikrContentViewerWidget(
          tabContents: <String>[content],
          selectedTabIndex: 0,
          onTabChanged: (_) {},
          hasMerits: false,
          onShowMerits: () {},
          onLinkTap: (_) async {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _resetReadingGlobals() {
  arabicFontSize = 32;
  englishFontSize = 16;
  arabicFont = FontPreferences.defaultFont;
  showTranslation = true;
  showTransliteration = true;
  showArabicAsParagraph = false;
}
