import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/l10n/roman_urdu.dart';
import 'package:shia_companion/models/quran_circle.dart';
import 'package:shia_companion/pages/quran/quran_circle_bar.dart';
import 'package:shia_companion/pages/quran/quran_circle_page.dart';
import 'package:shia_companion/pages/quran/quran_circles_page.dart';
import 'package:shia_companion/pages/zikr/zikr_content_viewer.dart';
import 'package:shia_companion/pages/zikr/zikr_page.dart';
import 'package:shia_companion/services/quran_circle_service.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/quran_script.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/page_chrome.dart';
import 'package:wakelock_plus/wakelock_plus.dart' as wakelock;
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'helpers/fake_quran_circles.dart';
import 'helpers/finders.dart';
import 'ui/firebase_test_doubles.dart';

class _FakeWakelock extends WakelockPlusPlatformInterface {
  @override
  Future<void> toggle({required bool enable}) async {}

  @override
  Future<bool> get enabled async => false;
}

final Map<String, dynamic> _titles = {
  for (final MapEntry(:key, :value) in (jsonDecode(
    File('assets/zikr.json').readAsStringSync(),
  ) as Map<String, dynamic>).entries)
    key: (value as Map)['title'],
};

late FakeQuranCircles _server;
late FakeQuranCircleRemote _phone;

/// Someone else's circle, `c`, with them there and reciting.
void _putCircle({
  String place = '1:1/1',
  bool isReciting = true,
  String who = 'Ahmed',
}) {
  _server
    ..hostKeys['c'] = 'theirs'
    ..put(
      QuranCircle(
        id: 'c',
        name: 'Thursday night',
        host: 'ahmed',
        reciter: 'ahmed',
        reciterName: who,
        place: QuranCirclePlace.tryParse(place)!,
        isReciting: isReciting,
        count: 12,
      ),
    )
    ..setPerson('c', 'ahmed', who);
}

/// The reciter's phone moves on.
void _moveTo(String place) => _server.put(
  QuranCircle.fromMap('c', {..._server.circles['c']!.toMap(), 'p': place})!,
);

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(393, 852),
  double textScale = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...romanUrduFlutterDelegates,
        ...GlobalMaterialLocalizations.delegates,
        IntlSymbolsDelegate(),
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: page,
    ),
  );
  await _settle(tester);
}

/// The reader's own files load in real time, and something in it is always
/// moving, so it is given a while rather than waited for.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 4)),
    );
    await tester.pump(const Duration(milliseconds: 30));
  }
}

/// Takes the page down and lets the timers it leaves run out.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}

VerseKey? _markedVerse(WidgetTester tester) => tester
    .widget<ZikrContentViewerWidget>(find.byType(ZikrContentViewerWidget).last)
    .playingVerse;

Future<QuranCircle> _startMine({int surah = 1, int ayah = 1}) async {
  final joined = await QuranCircleService.instance.start(
    name: 'My circle',
    myName: 'Ali',
    place: QuranCirclePlace(VerseKey(surah, ayah), byJuz: true),
  );
  return joined.circle;
}

void main() {
  setUpAll(() async {
    await setUpFirebaseForRenderTests();
    wakelock.wakelockPlusPlatformInstance = _FakeWakelock();
    // Kept for the whole run once loaded: outside any one test's clock.
    await loadQuranScript(rootBundle);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    rootBundle.clear();
    items = _titles;
    _server = FakeQuranCircles();
    _phone = FakeQuranCircleRemote(_server);
    QuranCircleService.instance = QuranCircleService(remote: _phone);
  });

  tearDown(() => items = {});

  testWidgets('starts a circle from the empty list', (tester) async {
    await _pump(tester, const QuranCirclesPage());
    await tester.tap(find.text('Start a Quran Circle'));
    await _settle(tester);
    await tester.tap(find.text('Start a Quran Circle').last);
    await _settle(tester);
    expect(find.text('Give the circle a name'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Family');
    await tester.enterText(find.byType(TextField).last, 'Ali');
    await tester.tap(find.text('Start a Quran Circle').last);
    await _settle(tester);

    // Straight to inviting people.
    expect(find.text('Share the link'), findsOneWidget);
    expect(find.text('Ali (you)'), findsOneWidget);
    expect(_server.circles.values.single.name, 'Family');
    expect(_server.circles.values.single.reciterName, 'Ali');
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('follows the reciter, on to the next juz', (tester) async {
    _putCircle();
    await _pump(tester, const QuranCirclePage(circleId: 'c'));
    expect(find.text('Al-Fatihah 1'), findsOneWidget);
    expect(find.text('Ahmed is reciting'), findsOneWidget);
    expect(find.text('Next verse'), findsNothing);
    expect(_markedVerse(tester), const VerseKey(1, 1));

    _moveTo('2:30/1');
    await _settle(tester);
    expect(find.text('Al-Baqarah 30'), findsOneWidget);
    expect(_markedVerse(tester), const VerseKey(2, 30));

    _moveTo('2:142/2');
    await _settle(tester);
    expect(find.byType(ZikrPage), findsOneWidget);
    expect(tester.widget<ZikrPage>(find.byType(ZikrPage)).portion!.juz, 2);
    expect(_markedVerse(tester), const VerseKey(2, 142));
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('says when the recitation has stopped', (tester) async {
    _putCircle(isReciting: false);
    await _pump(tester, const QuranCirclePage(circleId: 'c'));
    expect(find.text('Not reciting now'), findsOneWidget);
    expect(find.text('Start reciting'), findsNothing);
    await _close(tester);
  });

  testWidgets('the reciter goes on verse by verse, and stops on the way out', (
    tester,
  ) async {
    final mine = await _startMine();
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => QuranCirclePage(circleId: mine.id),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await _settle(tester);
    expect(find.text("You're reciting"), findsOneWidget);

    await tester.tap(findTooltip('Next verse'));
    await _settle(tester);
    expect('${_server.circles[mine.id]!.place}', '1:2/1');
    expect(_markedVerse(tester), const VerseKey(1, 2));
    await tester.tap(findTooltip('Previous verse'));
    await _settle(tester);
    expect('${_server.circles[mine.id]!.place}', '1:1/1');

    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('Stop for now?'), findsOneWidget);
    await tester.tap(find.text('Stop for now'));
    await _settle(tester);
    expect(find.text('open'), findsOneWidget);
    expect(_server.circles[mine.id]!.isReciting, isFalse);
    expect(_server.people[mine.id], isEmpty);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('a tap on a verse takes the circle to it', (tester) async {
    final mine = await _startMine();
    await _pump(tester, QuranCirclePage(circleId: mine.id));
    tester
        .widget<ZikrContentViewerWidget>(find.byType(ZikrContentViewerWidget))
        .onAyahAction!(
      const AyahActionRequest(verse: VerseKey(1, 4), text: '', lineIndex: 3),
    );
    await _settle(tester);
    expect('${_server.circles[mine.id]!.place}', '1:4/1');
    await _close(tester);
  });

  testWidgets('the host gives the turn and takes it back', (tester) async {
    final mine = await _startMine();
    await _pump(tester, QuranCirclePage(circleId: mine.id));
    _server
      ..setPerson(mine.id, 'z', 'Zahra')
      ..setPerson(mine.id, 'g', '');
    await _settle(tester);

    await tester.tap(find.bySemanticsLabel(RegExp('^People in the circle')));
    await _settle(tester);
    expect(find.text('Host · Reciting'), findsOneWidget);
    expect(find.text('1 guest'), findsOneWidget);
    await tester.tap(find.text('Pass the turn').last);
    await _settle(tester);
    await tester.tap(find.text('Pass the turn to Zahra'));
    await _settle(tester);
    expect(_server.circles[mine.id]!.reciter, 'z');
    expect(find.text('Zahra is reciting'), findsWidgets);
    expect(findTooltip('Next verse'), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp('^People in the circle')));
    await _settle(tester);
    await tester.tap(find.text('Take the turn back'));
    await _settle(tester);
    expect(_server.circles[mine.id]!.reciterName, 'Ali');
    expect(findTooltip('Next verse'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('whoever recites passes the turn from the top bar, to a guest '
      'too', (tester) async {
    final mine = await _startMine();
    await _pump(tester, QuranCirclePage(circleId: mine.id));
    await tester.tap(find.text('Pass the turn'));
    await _settle(tester);
    expect(find.text('Who recites next?'), findsOneWidget);
    expect(find.textContaining('No one else is here yet'), findsOneWidget);

    // Someone opens the link while the sheet is up.
    _server.setPerson(mine.id, 'g', '');
    await _settle(tester);
    await tester.tap(find.text('Pass the turn to Guest 1'));
    await _settle(tester);
    expect(_server.circles[mine.id]!.reciter, 'g');
    expect(_server.circles[mine.id]!.isReciting, isTrue);
    // No longer this reader's to pass.
    expect(find.text('Pass the turn'), findsNothing);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('the turn can go to someone other than the next', (tester) async {
    final mine = await _startMine();
    await _pump(tester, QuranCirclePage(circleId: mine.id));
    _server
      ..setPerson(mine.id, 'b', 'Baqir')
      ..setPerson(mine.id, 'z', 'Zahra');
    await _settle(tester);
    await tester.tap(find.text('Pass the turn'));
    await _settle(tester);
    expect(find.text('Pass the turn to Baqir'), findsOneWidget);
    await tester.tap(find.text('Zahra'));
    await _settle(tester);
    expect(_server.circles[mine.id]!.reciterName, 'Zahra');
    await _close(tester);
  });

  for (final (then, action) in [
    ('another tap', 'Pass the turn to Zahra'),
    ('Cancel', 'Cancel'),
  ]) {
    testWidgets('$then while the turn is being passed leaves the reader open', (
      tester,
    ) async {
      final mine = await _startMine();
      await _pump(tester, const Text('before'));
      unawaited(
        Navigator.of(tester.element(find.text('before'))).push(
          MaterialPageRoute<void>(
            builder: (_) => QuranCirclePage(circleId: mine.id),
          ),
        ),
      );
      await _settle(tester);
      _server.setPerson(mine.id, 'z', 'Zahra');
      await _settle(tester);
      _phone.writeDelay = const Duration(milliseconds: 150);
      await tester.tap(find.text('Pass the turn'));
      await _settle(tester);
      // Where it is: once busy, the button has no words to find it by.
      final second = tester.getCenter(find.text(action));
      _server.writes.clear();
      await tester.tap(find.text('Pass the turn to Zahra'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(second);
      await _settle(tester);
      expect(_server.writes, hasLength(1));
      expect(_server.circles[mine.id]!.reciter, 'z');
      expect(find.text('Who recites next?'), findsNothing);
      expect(find.byType(QuranCircleBar), findsOneWidget);
      await _close(tester);
    });
  }

  testWidgets('the sheet closes when the host takes the turn back', (
    tester,
  ) async {
    _putCircle();
    await _pump(tester, const QuranCirclePage(circleId: 'c'));
    final me = QuranCircleService.instance.byId('c')!.person.id;
    void giveTo(String person) => _server.put(
      QuranCircle.fromMap('c', {
        ..._server.circles['c']!.toMap(),
        'by': person,
      })!,
    );
    giveTo(me);
    await _settle(tester);
    await tester.tap(find.text('Pass the turn'));
    await _settle(tester);
    expect(find.text('Who recites next?'), findsOneWidget);
    giveTo('ahmed');
    await _settle(tester);
    expect(find.text('Who recites next?'), findsNothing);
    expect(find.byType(QuranCircleBar), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the button is as wide as its words on a wide screen', (
    tester,
  ) async {
    final mine = await _startMine();
    await _pump(
      tester,
      QuranCirclePage(circleId: mine.id),
      size: const Size(1280, 900),
    );
    final button = tester.getSize(find.byType(QuranCirclePassButton)).width;
    final words = tester.getSize(find.text('Pass the turn')).width;
    expect(button, lessThanOrEqualTo(words + 28.5));
    await _close(tester);
  });

  testWidgets('a follower adds a name', (tester) async {
    _putCircle();
    await _pump(tester, const QuranCirclePage(circleId: 'c'));
    await tester.tap(find.bySemanticsLabel(RegExp('^People in the circle')));
    await _settle(tester);
    expect(find.text('Pass the turn'), findsNothing);
    await tester.tap(find.text('Add your name'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), 'Zahra');
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.text('Zahra (you)'), findsOneWidget);
    expect(_server.people['c']!.values, contains('Zahra'));
    await _close(tester);
  });

  testWidgets('a link to a deleted circle says so', (tester) async {
    await _pump(tester, const QuranCirclePage(circleId: 'nothing'));
    expect(find.text("This circle isn't here"), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the list keeps a circle, and can let it go', (tester) async {
    _putCircle();
    await _pump(tester, const QuranCirclePage(circleId: 'c'));
    await _close(tester);
    await _pump(tester, const QuranCirclesPage());
    expect(find.text('Thursday night'), findsOneWidget);
    expect(find.text('Al-Fatihah 1'), findsOneWidget);

    await tester.tap(find.byType(MoreButton));
    await _settle(tester);
    await tester.tap(find.text(L10n.current.sharedKhatmLeave));
    await _settle(tester);
    expect(find.text('Thursday night'), findsNothing);
    await _close(tester);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a narrow phone with large text in $locale', (
      tester,
    ) async {
      final mine = await _startMine(surah: 77, ayah: 50);
      await _pump(
        tester,
        QuranCirclePage(circleId: mine.id),
        size: const Size(320, 640),
        textScale: 2,
        locale: locale,
      );
      expect(find.byType(QuranCircleBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      _server.setPerson(mine.id, 'z', 'Syeda Fatimah Zahra Rizvi-Naqvi');
      _server.setPerson(mine.id, 'g', '');
      final bar = tester.widget<QuranCircleBar>(find.byType(QuranCircleBar));
      bar.onPeople();
      await _settle(tester);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(QuranCircleBar))).pop();
      await _settle(tester);
      tester
          .widget<QuranCirclePassButton>(find.byType(QuranCirclePassButton))
          .onPressed();
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  }
}
