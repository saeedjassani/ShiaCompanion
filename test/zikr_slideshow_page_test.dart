import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart' show arabicFont;
import 'package:shia_companion/l10n/app_language.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/pages/zikr/slide_backgrounds.dart';
import 'package:shia_companion/pages/zikr/zikr_slides.dart';
import 'package:shia_companion/pages/zikr/zikr_slideshow_page.dart';
import 'package:shia_companion/services/zikr_translations.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/finders.dart';

const _count = 6;
String _arabic(int i) => 'اَللّٰهُمَّ ${'صَلِّ ' * (i + 1)}'.trim();

String _content({String extra = ''}) => [
  for (var i = 0; i < _count; i++) ...[
    _arabic(i),
    'TRANSLIT $i',
    'English $i$extra',
  ],
].join('\n');

final _pixel = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
    'WjR9awAAAABJRU5ErkJggg==',
  ),
);

SlideBackground _photo(String id) => SlideBackground(
  id: id,
  label: (_) => 'Photo $id',
  author: 'Someone',
  license: 'CC0',
  commonsFile: 'x.jpg',
  dim: 0.5,
  imageOverride: _pixel,
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'slideshow_hint_shown': true});
    await SP.init();
    await SP.prefs.clear();
    await SP.prefs.setBool('slideshow_hint_shown', true);
  });

  Future<List<ZikrSlide>> pump(
    WidgetTester tester, {
    Size size = const Size(1280, 720),
    Locale locale = const Locale('en'),
    String? content,
    int? initialLine,
    List<String> defaults = const ['ar', 'en'],
    List<SlideBackground> backgrounds = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final moved = <ZikrSlide>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ZikrSlideshowPage(
                    uid: 'E1',
                    title: 'Dua',
                    script: SlideScript(
                      tabContents: [content ?? _content()],
                      arabicFontFamily: arabicFont,
                    ),
                    // As a surah's words differ from script to script.
                    loadScript: (font) async => SlideScript(
                      tabContents: [
                        (content ?? _content()).replaceAll('صَلِّ', 'سَلِّمْ'),
                      ],
                      arabicFontFamily: font,
                    ),
                    backgrounds: backgrounds,
                    languages: [appLanguageFor('fa')!, appLanguageFor('gu')!],
                    defaultLines: defaults,
                    loadTranslation: (language) async =>
                        ZikrDocumentTranslation(
                          language: language,
                          segments: {
                            for (var i = 0; i < _count; i++)
                              i: '${language.code} $i',
                          },
                        ),
                    initialLine: initialLine,
                    onMoved: moved.add,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return moved;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('opens where the reader is, one segment on screen', (t) async {
    await pump(t, initialLine: 6);
    expect(find.text('English 2'), findsOneWidget);
    expect(find.text('English 1'), findsNothing);
    expect(find.text('TRANSLIT 2'), findsNothing);
    expect(find.text('3 / 6').hitTestable(), findsOneWidget);
  });

  testWidgets('arrow keys, space and a remote\'s page keys move', (t) async {
    final moved = await pump(t);
    await press(t, LogicalKeyboardKey.arrowRight);
    expect(find.text('English 1'), findsOneWidget);
    await press(t, LogicalKeyboardKey.space);
    await press(t, LogicalKeyboardKey.pageDown);
    expect(find.text('English 3'), findsOneWidget);
    await press(t, LogicalKeyboardKey.pageUp);
    await press(t, LogicalKeyboardKey.arrowLeft);
    expect(find.text('English 1'), findsOneWidget);
    await press(t, LogicalKeyboardKey.end);
    expect(find.text('English 5'), findsOneWidget);
    await press(t, LogicalKeyboardKey.arrowRight);
    expect(find.text('English 5'), findsOneWidget, reason: 'the last slide');
    expect(moved.last.segment, 5);
    await press(t, LogicalKeyboardKey.home);
    expect(find.text('English 0'), findsOneWidget);
  });

  testWidgets('presses faster than the slides move all count', (t) async {
    await pump(t);
    for (var i = 0; i < 3; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump(const Duration(milliseconds: 30));
    }
    await t.pumpAndSettle();
    expect(find.text('English 3'), findsOneWidget);
  });

  testWidgets('a tap goes on, a tap at the start edge goes back', (t) async {
    await pump(t);
    await t.tapAt(const Offset(900, 360));
    await t.pumpAndSettle();
    expect(find.text('English 1'), findsOneWidget);
    await t.tapAt(const Offset(60, 360));
    await t.pumpAndSettle();
    expect(find.text('English 0'), findsOneWidget);
  });

  testWidgets('a swipe turns the slide', (t) async {
    await pump(t, size: const Size(390, 844));
    await t.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await t.pumpAndSettle();
    expect(find.text('English 1'), findsOneWidget);
    await press(t, LogicalKeyboardKey.arrowRight);
    expect(find.text('English 2'), findsOneWidget);
  });

  testWidgets('in a right-to-left app the left arrow goes on', (t) async {
    await pump(t, locale: const Locale('ur'));
    await press(t, LogicalKeyboardKey.arrowLeft);
    expect(find.text('English 1'), findsOneWidget);
    await t.tapAt(const Offset(1220, 360));
    await t.pumpAndSettle();
    expect(find.text('English 0'), findsOneWidget);
  });

  testWidgets('languages are added live, kept in place and remembered', (
    t,
  ) async {
    await pump(t, initialLine: 6);
    await t.tap(find.bySemanticsLabel('Languages and display'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('slide-line-fa')));
    await t.pumpAndSettle();
    expect(find.text('English 2'), findsOneWidget);
    expect(find.text('fa 2'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('slide-line-en')));
    await t.pumpAndSettle();
    expect(find.text('English 2'), findsNothing);
    expect(SP.prefs.getStringList(slideshowLinesKey), ['ar', 'fa']);

    // The last line on the slide cannot be taken off.
    await t.tap(find.byKey(const ValueKey('slide-line-ar')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('slide-line-fa')));
    await t.pumpAndSettle();
    expect(find.text('fa 2'), findsOneWidget);

    // Esc closes the panel, then the slideshow is still there.
    await press(t, LogicalKeyboardKey.escape);
    expect(find.byKey(const ValueKey('slide-line-fa')), findsNothing);
    expect(find.text('fa 2'), findsOneWidget);
  });

  testWidgets('a choice this zikr cannot show is not forgotten', (t) async {
    await SP.prefs.setStringList(slideshowLinesKey, ['ar', 'ur']);
    await pump(t);
    await t.tap(find.bySemanticsLabel('Languages and display'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('slide-line-gu')));
    await t.pumpAndSettle();
    expect(
      SP.prefs.getStringList(slideshowLinesKey),
      unorderedEquals(['ur', 'ar', 'gu']),
    );
  });

  Future<void> openPanel(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Languages and display'));
    await t.pumpAndSettle();
  }

  testWidgets('translations stand one below another, however wide', (t) async {
    await SP.prefs.setStringList(slideshowLinesKey, ['ar', 'en', 'fa']);
    await pump(t, size: const Size(1920, 1080));
    expect(
      t.getTopLeft(find.text('fa 0')).dy,
      greaterThan(t.getBottomLeft(find.text('English 0')).dy),
    );
  });

  testWidgets('a long slide is set smaller to fit', (t) async {
    await pump(t, content: _content(extra: ' long line' * 60));
    final scroll = t.state<ScrollableState>(
      find.descendant(
        of: find.byType(ZikrSlideView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, lessThan(1));
  });

  testWidgets('one too long at any size is read through first', (t) async {
    await pump(
      t,
      size: const Size(390, 600),
      content: _content(extra: ' long line' * 150),
    );
    final scroll = t
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ZikrSlideView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    expect(scroll.maxScrollExtent, greaterThan(100));
    await press(t, LogicalKeyboardKey.arrowRight);
    expect(find.text('1 / 6').hitTestable(), findsOneWidget);
    expect(scroll.pixels, greaterThan(100));
    for (var i = 0; i < 20 && find.text('1 / 6').evaluate().isNotEmpty; i++) {
      await press(t, LogicalKeyboardKey.arrowRight);
    }
    expect(find.text('2 / 6').hitTestable(), findsOneWidget);
  });

  double chromeOpacity(WidgetTester t) => t
      .widget<AnimatedOpacity>(
        find
            .ancestor(
              of: find.byType(Slider),
              matching: find.byType(AnimatedOpacity),
            )
            .first,
      )
      .opacity;

  double placeOpacity(WidgetTester t) => t
      .widget<AnimatedOpacity>(find.byKey(const ValueKey('slide-place')))
      .opacity;

  // Where it is, on the controls' own count and the one left without them.
  Finder standingPlace(String text) => find.descendant(
    of: find.byKey(const ValueKey('slide-place')),
    matching: find.text(text),
  );

  testWidgets('the controls fade under a finger, and stay usable', (t) async {
    await pump(t);
    expect(chromeOpacity(t), 1);
    await t.pump(const Duration(seconds: 4));
    expect(chromeOpacity(t), inExclusiveRange(0, 1));
    // The count alone stays bright, just where the faded controls have it.
    expect(placeOpacity(t), 1);
    final counts = find.text('1 / 6');
    expect(counts, findsNWidgets(2));
    expect(
      (t.getTopLeft(counts.first) - t.getTopLeft(counts.last)).distance,
      lessThan(1),
    );
    await t.tap(findTooltip('Next'));
    await t.pumpAndSettle();
    expect(find.text('English 1'), findsOneWidget);
  });

  testWidgets('with a mouse they go, and come back as it moves', (t) async {
    await pump(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(600, 300));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(const Offset(610, 300));
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(chromeOpacity(t), 0);
    expect(placeOpacity(t), 1);
    expect(standingPlace('1 / 6'), findsOneWidget);
    expect(t.getCenter(standingPlace('1 / 6')).dx, closeTo(640, 1));
    await press(t, LogicalKeyboardKey.arrowRight);
    expect(standingPlace('2 / 6'), findsOneWidget);
    expect(chromeOpacity(t), 0);
    await mouse.moveTo(const Offset(640, 320));
    await t.pumpAndSettle();
    expect(chromeOpacity(t), 1);
    expect(placeOpacity(t), 0);
  });

  testWidgets('dark background is the slideshow\'s own', (t) async {
    await pump(t);
    await t.tap(find.bySemanticsLabel('Languages and display'));
    await t.pumpAndSettle();
    await t.tap(find.text('Dark background'));
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.byType(ZikrSlideView))).brightness,
      Brightness.dark,
    );
    expect(SP.prefs.getBool(slideshowDarkKey), isTrue);
  });

  testWidgets('the Arabic script is the slideshow\'s own', (t) async {
    await pump(t, initialLine: 6);
    expect(find.text(_arabic(2)), findsOneWidget);
    await openPanel(t);
    await t.tap(find.byKey(const ValueKey('slide-font-Scheherazade')));
    await t.pumpAndSettle();
    final other = find.text(_arabic(2).replaceAll('صَلِّ', 'سَلِّمْ'));
    expect(other, findsOneWidget, reason: 'the same verse, in its script');
    expect(t.widget<Text>(other).style!.fontFamily, 'Scheherazade');
    expect(SP.prefs.getString(slideshowFontKey), 'Scheherazade');
    expect(arabicFont, 'Qalam', reason: 'the reader keeps its own');

    await t.tap(find.byKey(const ValueKey('slide-font-Qalam')));
    await t.pumpAndSettle();
    expect(find.text(_arabic(2)), findsOneWidget);
  });

  testWidgets('a photo goes behind light text, and is remembered', (t) async {
    await pump(t, backgrounds: [_photo('a'), _photo('b')]);
    expect(find.byType(SlidePhoto), findsNothing);
    await openPanel(t);
    // Light and dark are two of the backgrounds, not a switch besides.
    expect(find.text('Dark background'), findsNothing);
    await t.tap(find.byKey(const ValueKey('slide-background-b')));
    await t.pumpAndSettle();
    expect(t.widget<SlidePhoto>(find.byType(SlidePhoto)).photo.id, 'b');
    expect(find.text('Photo b · Photo: Someone, CC0'), findsOneWidget);
    expect(t.widget<Text>(find.text(_arabic(0))).style!.color, Colors.white);
    expect(SP.prefs.getString(slideshowBackgroundKey), 'b');

    await t.tap(find.byKey(const ValueKey('slide-background-light')));
    await t.pumpAndSettle();
    expect(find.byType(SlidePhoto), findsNothing);
    expect(
      Theme.of(t.element(find.byType(ZikrSlideView))).brightness,
      Brightness.light,
    );
    expect(SP.prefs.getString(slideshowBackgroundKey), isNull);
  });

  testWidgets('a photo chosen before is there on opening', (t) async {
    await SP.prefs.setString(slideshowBackgroundKey, 'a');
    await pump(t, backgrounds: [_photo('a')]);
    expect(find.byType(SlidePhoto), findsOneWidget);
  });
}
