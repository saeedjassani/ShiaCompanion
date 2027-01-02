import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/l10n/roman_urdu.dart';
import 'package:shia_companion/models/recitation_tracker_state.dart';
import 'package:shia_companion/models/shared_khatm.dart';
import 'package:shia_companion/pages/quran/shared_khatm_page.dart';
import 'package:shia_companion/pages/quran/shared_khatms_page.dart';
import 'package:shia_companion/services/recitation_tracker_manager.dart';
import 'package:shia_companion/services/shared_khatm_service.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/aamaal_tick.dart';

import 'helpers/fake_shared_khatms.dart';
import 'ui/firebase_test_doubles.dart';

late FakeSharedKhatms _remote;

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  double textScale = 1,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(393, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      // The app's own (main.dart), not the generated list, whose Material
      // delegate is flutter_localizations'.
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
  await tester.pumpAndSettle();
}

/// The juz's cell in the grid, by what a screen reader says of it.
Finder _cell(int juz, String state) =>
    find.bySemanticsLabel('Juz $juz, $state');

void main() {
  setUpAll(setUpFirebaseForRenderTests);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    _remote = FakeSharedKhatms();
    SharedKhatmService.instance = SharedKhatmService(remote: _remote);
  });

  testWidgets('starts a khatm from the empty list', (tester) async {
    await _pump(tester, const SharedKhatmsPage());
    await tester.tap(find.text('Start a Khatm'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Khatm'));
    await tester.pumpAndSettle();
    expect(find.text('Give the Khatm a name'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Nana');
    await tester.enterText(find.byType(TextField).last, 'Family Khatm');
    await tester.tap(find.text('Start Khatm'));
    await tester.pumpAndSettle();

    expect(find.text('Family Khatm'), findsWidgets);
    expect(find.text('Gifted to Nana'), findsOneWidget);
    expect(find.text('0 of 30 juz read'), findsOneWidget);
    expect(find.text('Open'), findsNWidgets(30));
    expect(_remote.khatms, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('takes a juz, ticks it and gives it back', (tester) async {
    _remote.put(SharedKhatm(id: 'k', name: 'Family'));
    await _pump(tester, const SharedKhatmPage(khatmId: 'k'));

    await tester.tap(_cell(7, 'Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take Juz 7'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.tap(find.text('Take Juz 7'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR JUZ'), findsOneWidget);
    expect(_cell(7, 'Ali is reading it'), findsOneWidget);
    expect(find.text('1 being read · 29 open'), findsOneWidget);

    await tester.tap(find.byType(AamaalTick));
    await tester.pumpAndSettle();
    expect(_cell(7, 'Ali has read it'), findsOneWidget);
    expect(find.text('1 of 30 juz read'), findsOneWidget);

    await tester.tap(_cell(7, 'Ali has read it'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Give this juz back'));
    await tester.pumpAndSettle();
    expect(_remote.khatms['k']!.parts, isEmpty);
    expect(find.text('YOUR JUZ'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('asks before taking someone else\'s name off', (tester) async {
    _remote.put(
      SharedKhatm(
        id: 'k',
        name: 'Family',
        parts: const {3: SharedKhatmPart(name: 'Zahra', claim: 'c')},
      ),
    );
    await _pump(tester, const SharedKhatmPage(khatmId: 'k'));
    await tester.tap(_cell(3, 'Zahra is reading it'));
    await tester.pumpAndSettle();
    expect(find.text('Start reading'), findsNothing);
    await tester.tap(find.text('Take their name off'));
    await tester.pumpAndSettle();
    expect(find.text("Take Zahra's name off Juz 3?"), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(_remote.khatms['k']!.parts, isNotEmpty);
  });

  testWidgets('says who was quicker', (tester) async {
    _remote.put(SharedKhatm(id: 'k', name: 'Family'));
    await _pump(tester, const SharedKhatmPage(khatmId: 'k'));
    await tester.tap(_cell(5, 'Open'));
    await tester.pumpAndSettle();
    await _remote.changePart(
      'k',
      5,
      (_) => const SharedKhatmPart(name: 'Zahra', claim: 'c'),
    );
    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.tap(find.text('Take Juz 5'));
    await tester.pumpAndSettle();
    expect(_cell(5, 'Zahra is reading it'), findsOneWidget);
    expect(SharedKhatmService.instance.byId('k')!.myJuz, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back from the last verse, offers to mark the juz read', (
    tester,
  ) async {
    _remote.put(SharedKhatm(id: 'k', name: 'Family'));
    await _pump(tester, const SharedKhatmPage(khatmId: 'k'));
    await SharedKhatmService.instance.take('k', 30, name: 'Ali');
    await tester.pumpAndSettle();

    final original = openSharedKhatmJuz;
    addTearDown(() => openSharedKhatmJuz = original);
    VerseKey? openedAt;
    openSharedKhatmJuz = (context, juz, at) async {
      openedAt = at;
      for (var surah = 78; surah <= 114; surah++) {
        // Not waited for: the manager is shared between tests, and its queue of
        // saves belongs to whichever ran first.
        unawaited(
          RecitationTrackerManager.instance.logRecitation(
            id: 'surah$surah',
            label: unlabeledRecitationLabel,
            surah: surah,
            fromAyah: 1,
            toAyah: surahAyahCounts[surah - 1],
          ),
        );
      }
    };
    await tester.tap(find.textContaining('Start reading'));
    await tester.pumpAndSettle();
    expect(openedAt, const VerseKey(78, 1));
    expect(find.text('Finished Juz 30?'), findsOneWidget);
    await tester.tap(find.text('Mark as read'));
    await tester.pumpAndSettle();
    expect(_remote.khatms['k']!.parts[30]!.done, isTrue);
    expect(find.text('Finished Juz 30?'), findsNothing);
  });

  testWidgets(
    'complete: the dua, and only the organizer starts another round',
    (tester) async {
      final khatm = await SharedKhatmService.instance.start(
        const SharedKhatmDetails(name: 'Family'),
      );
      _remote.put(
        SharedKhatm(
          id: khatm.id,
          name: 'Family',
          parts: {
            for (var juz = 1; juz <= 30; juz++)
              juz: SharedKhatmPart(name: 'Ali', claim: 'c$juz', done: true),
          },
        ),
      );
      await _pump(tester, SharedKhatmPage(khatmId: khatm.id));
      expect(find.text('Khatm complete - may it be accepted'), findsOneWidget);
      expect(find.text('Dua Khatm al-Quran'), findsOneWidget);
      await tester.tap(find.text('Start another round'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start another round').last);
      await tester.pumpAndSettle();
      expect(find.text('Round 2'), findsOneWidget);
      expect(find.text('Open'), findsNWidgets(30));
    },
  );

  testWidgets('a dead link says so; offline, the last copy shows', (
    tester,
  ) async {
    await _pump(tester, const SharedKhatmPage(khatmId: 'gone'));
    expect(find.text("This Khatm isn't here"), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    _remote.put(SharedKhatm(id: 'k', name: 'Family'));
    await SharedKhatmService.instance.watch('k').first;
    _remote.offline = true;
    await _pump(tester, const SharedKhatmPage(khatmId: 'k'));
    expect(
      find.text('No connection. This is how the Khatm looked last time.'),
      findsOneWidget,
    );
    expect(find.text('Open'), findsNWidgets(30));
  });

  testWidgets('holds together at large text and right to left', (tester) async {
    _remote.put(
      SharedKhatm(
        id: 'k',
        name: 'خاندان کا ختم',
        dedication: 'نانا جان',
        finishBy: DateTime(2027, 3, 8),
        parts: const {
          1: SharedKhatmPart(
            name: 'A very long name that will not fit',
            claim: 'a',
          ),
          2: SharedKhatmPart(name: 'Zahra', claim: 'b', done: true),
        },
      ),
    );
    await SharedKhatmService.instance.watch('k').first;
    await SharedKhatmService.instance.take('k', 4, name: 'Ali');
    for (final locale in AppLocalizations.supportedLocales) {
      await _pump(
        tester,
        const SharedKhatmPage(khatmId: 'k'),
        textScale: 2,
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  test('the message sent out names the open juz and ends with the link', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final khatm = SharedKhatm(
      id: 'abc',
      name: 'Family Khatm',
      dedication: 'Nana',
      finishBy: DateTime(2027, 3, 8),
      parts: {
        for (var juz = 1; juz <= 20; juz++)
          if (juz != 4)
            juz: SharedKhatmPart(name: 'A', claim: '$juz', done: juz < 4),
      },
    );
    expect(
      sharedKhatmMessage(khatm, l10n),
      'Family Khatm\n'
      'Gifted to Nana\n'
      'Finish by 8 March\n'
      '3 of 30 juz read\n'
      'Still open: 4, 21–30\n'
      '\n'
      'Take a juz here, in the latest Shia Companion app or any browser:\n'
      'https://shiacompanion.app/khatm/abc',
    );
  });
}
