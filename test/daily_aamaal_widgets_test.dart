import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/models/daily_aamaal.dart';
import 'package:shia_companion/pages/daily_aamaal_edit_page.dart';
import 'package:shia_companion/pages/daily_aamaal_page.dart';
import 'package:shia_companion/pages/home/daily_aamaal_card.dart';
import 'package:shia_companion/services/daily_aamaal_store.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/aamaal_tick.dart';
import 'package:shia_companion/widgets/page_chrome.dart';

import 'ui/firebase_test_doubles.dart';

void main() {
  final store = DailyAamaalStore.instance;
  setUpAll(() async {
    await setUpFirebaseForRenderTests();
    // Letters of their real width: the test font's are all as wide as they
    // are tall, about twice that, and overflow where the app does not.
    final roboto = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
      'material_fonts/Roboto-Regular.ttf',
    );
    await (FontLoader(
      'Roboto',
    )..addFont(roboto.readAsBytes().then(ByteData.sublistView))).load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    store.resetForTesting();
    lat = long = null;
    items = {'E18': 'Dua Ahad', 'E31': 'Dua Kumayl'};
    itemMetadata = {
      'E18': <String, dynamic>{'day': '*-*'},
      'E31': <String, dynamic>{'day': '*-*-4'},
    };
    DailyAamaalStore.debugNow = () => DateTime(2026, 12, 24, 13);
  });

  tearDown(() {
    DailyAamaalStore.debugNow = DateTime.now;
    items = {};
    itemMetadata = {};
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(360, 760),
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: appNavigatorKey,
        theme: buildAppTheme(Brightness.light),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    );
    await tester.pump();
  }

  Widget card({VoidCallback? onOpen}) => Scaffold(
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DailyAamaalCard(onOpen: onOpen ?? () {}),
      ),
    ),
  );

  Finder circle(String label) => find.bySemanticsLabel(label);
  bool done(String id) => store.state.day(store.today).isDone(id);

  group('on Home', () {
    testWidgets('is there once a list is started, each circle a tap', (
      tester,
    ) async {
      await pump(tester, card());
      expect(find.byType(AamaalTick), findsNothing);
      await store.start();
      await tester.pumpAndSettle();
      expect(find.byType(AamaalTick), findsNWidgets(5));
      expect(find.text('0 of 5 done'), findsOneWidget);

      await tester.tap(circle('Salawat'));
      await tester.pumpAndSettle();
      expect(done(aamaalSalawat), isTrue);
      expect(find.text('1 of 5 done'), findsOneWidget);
      await tester.tap(circle('Salawat'));
      await tester.pumpAndSettle();
      expect(done(aamaalSalawat), isFalse);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('puts a new list on one row', (tester) async {
      await store.start();
      await pump(tester, card());
      double top(String name) => tester.getTopLeft(circle(name)).dy;
      expect(top('Istighfar'), top('Tasbih al-Zahra'));
    });

    testWidgets('goes away when turned off', (tester) async {
      await store.start();
      await pump(tester, card());
      expect(find.text('Daily Aamaal'), findsOneWidget);
      await store.setShownOnHome(false);
      await tester.pumpAndSettle();
      expect(find.text('Daily Aamaal'), findsNothing);
    });

    testWidgets('its menu hides it for today, or for good', (tester) async {
      await store.start();
      await pump(tester, card());
      Future<void> choose(String label) async {
        await tester.tap(find.byType(MoreButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await choose('Hide for today');
      expect(find.text('Daily Aamaal'), findsNothing);
      expect(store.showsOnHome, isTrue);
      expect(store.isListClosedForToday, isTrue);
      final now = store.now;
      DailyAamaalStore.debugNow = () => now.add(const Duration(days: 1));
      addTearDown(() => DailyAamaalStore.debugNow = DateTime.now);
      expect(store.isListClosedForToday, isFalse);
      DailyAamaalStore.debugNow = () => now;

      // What the switch does.
      await store.setShownOnHome(true);
      await tester.pumpAndSettle();
      expect(find.text('Daily Aamaal'), findsOneWidget);

      await choose('Hide from Home');
      expect(find.text('Daily Aamaal'), findsNothing);
      expect(store.showsOnHome, isFalse);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('says so when all is done, and leaves the rest of a long '
        'list to the page', (tester) async {
      await store.start();
      for (var i = 0; i < 7; i++) {
        await store.put(AamaalItem(id: 'c:$i', name: 'Own $i'));
      }
      var opened = 0;
      await pump(tester, card(onOpen: () => opened++));
      expect(find.byType(AamaalTick), findsNWidgets(9));
      await tester.tap(find.text('3 more'));
      expect(opened, 1);
      for (final item in store.state.list) {
        await store.setDone(item.id, store.today, true);
      }
      await tester.pumpAndSettle();
      expect(find.text('All done'), findsOneWidget);
    });
  });

  group('the page', () {
    testWidgets('ticks a line that opens nothing from anywhere on its row, and a dua only '
        'from its circle', (tester) async {
      await store.start();
      await pump(tester, const DailyAamaalPage(), size: const Size(400, 1200));
      await tester.tap(find.text('Istighfar'));
      await tester.pumpAndSettle();
      expect(done(aamaalIstighfar), isTrue);
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('Tasbih al-Zahra'),
            matching: find.byType(CardListRow),
          ),
          matching: find.byType(AamaalTick),
        ),
      );
      await tester.pumpAndSettle();
      expect(done(aamaalTasbih), isTrue);
      expect(find.text('2 of 5 done'), findsOneWidget);
    });

    testWidgets('ticks a day gone by', (tester) async {
      await store.start();
      await pump(tester, const DailyAamaalPage(), size: const Size(400, 1200));
      await tester.tap(circle('Wednesday 23 December'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Istighfar'));
      await tester.pumpAndSettle();
      expect(
        store.state.day(DateTime(2026, 12, 23)).isDone(aamaalIstighfar),
        isTrue,
      );
      expect(done(aamaalIstighfar), isFalse);
      expect(circle('Wednesday 23 December, 1 of 5 done'), findsOneWidget);
    });

    testWidgets('after midnight stays on the day until Fajr, and says so', (
      tester,
    ) async {
      DailyAamaalStore.debugNow = () => DateTime(2026, 12, 25, 0, 30);
      await store.start();
      await pump(tester, const DailyAamaalPage(), size: const Size(400, 1200));
      expect(find.text('Thursday 24 December'), findsOneWidget);
      expect(
        find.text("This day's list stays open until Fajr."),
        findsOneWidget,
      );
    });

    testWidgets('starts a list for someone who opens it first', (tester) async {
      await pump(tester, const DailyAamaalPage());
      await tester.tap(find.text('Start my list'));
      await tester.pumpAndSettle();
      expect(store.state.isStarted, isTrue);
      expect(find.text('Salawat'), findsOneWidget);
    });
  });

  group('editing', () {
    testWidgets('removes a line, and Undo puts it back in its place', (
      tester,
    ) async {
      await store.start();
      await pump(
        tester,
        const DailyAamaalEditPage(),
        size: const Size(400, 1400),
      );
      await tester.tap(circle('Remove Istighfar'));
      await tester.pumpAndSettle();
      expect(find.text('Istighfar'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect([for (final i in store.state.list) i.id], defaultAamaalIds);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('adds a suggestion on its own day, and the reader\'s own '
        'words', (tester) async {
      await store.start();
      await pump(
        tester,
        const DailyAamaalEditPage(),
        size: const Size(400, 1400),
      );
      await tester.tap(find.text('Add to my list'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dua Kumayl'));
      await tester.pumpAndSettle();
      expect(store.state.list.last.weekdays, {DateTime.thursday});

      await tester.tap(find.text('Write your own'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Call my parents ');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(store.state.list.last.name, 'Call my parents');
      expect(find.text('Call my parents'), findsOneWidget);
    });

    testWidgets('has the five prayers only for a reader who adds them', (
      tester,
    ) async {
      await store.start();
      expect(
        store.state.list.any((item) => aamaalPrayerIds.contains(item.id)),
        isFalse,
      );
      await pump(
        tester,
        const DailyAamaalEditPage(),
        size: const Size(400, 1400),
      );
      await tester.tap(find.text('Add to my list'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('The five daily prayers'));
      await tester.pumpAndSettle();
      expect(
        [for (final item in store.state.list) item.id],
        [...defaultAamaalIds, ...aamaalPrayerIds],
      );
    });

    testWidgets('chooses the days a line is for', (tester) async {
      await store.start();
      await pump(
        tester,
        const DailyAamaalEditPage(),
        size: const Size(400, 1400),
      );
      await tester.tap(find.text('Quran'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fri'));
      await tester.pumpAndSettle();
      expect(store.state.items[aamaalQuran]!.weekdays, {DateTime.friday});
      // The last one off means every day again, not never.
      await tester.tap(find.text('Fri'));
      await tester.pumpAndSettle();
      expect(store.state.items[aamaalQuran]!.weekdays, isEmpty);
    });
  });

  // Nothing overflows, in any language, on a small phone with large text or
  // on a wide screen.
  for (final locale in AppLocalizations.supportedLocales) {
    for (final (size, scale) in const [
      (Size(320, 640), 1.0),
      (Size(320, 640), 2.0),
      (Size(1200, 800), 1.0),
    ]) {
      testWidgets('lays out in $locale at $size, text $scale', (tester) async {
        await pump(
          tester,
          card(),
          size: size,
          textScale: scale,
          locale: locale,
        );
        await store.start();
        await store.put(AamaalItem(id: 'z:E31', weekdays: const {4}));
        await store.setDone(aamaalSalawat, store.today, true);
        await tester.pumpAndSettle();
        for (final page in const [DailyAamaalPage(), DailyAamaalEditPage()]) {
          // Pushed, as the app opens them: with a back button, the title on
          // a line of its own.
          unawaited(
            appNavigatorKey.currentState!.push(
              MaterialPageRoute<void>(builder: (_) => page),
            ),
          );
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(Scrollable).last,
            const Offset(0, -900),
          );
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
