import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/models/aamaal_plan.dart';
import 'package:shia_companion/pages/aamaal_calendar_page.dart';
import 'package:shia_companion/pages/aamaal_counter_page.dart';
import 'package:shia_companion/pages/aamaal_history_page.dart';
import 'package:shia_companion/pages/aamaal_occasion_page.dart';
import 'package:shia_companion/pages/aamaal_period_page.dart';
import 'package:shia_companion/pages/aamaal_tracker_page.dart';
import 'package:shia_companion/pages/home/aamaal_tracker_card.dart';
import 'package:shia_companion/services/aamaal_plans_repository.dart';
import 'package:shia_companion/services/daily_aamaal_store.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:shia_companion/utils/aamaal_occasions.dart';
import 'package:shia_companion/utils/hijri_date.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/page_chrome.dart';
import 'package:shia_companion/widgets/aamaal_act_row.dart';
import 'package:shia_companion/widgets/aamaal_tick.dart';

import 'ui/firebase_test_doubles.dart';

/// Dates are Umm al-Qura's: the eve of 19 Ramazan 1448, and a plain day.
final _qadr = DateTime(2027, 2, 25, 21);
final _plainDay = DateTime(2026, 11, 2, 13);
final _rajab = DateTime(2026, 12, 26, 13);

void main() {
  setUpAll(setUpFirebaseForRenderTests);

  final source = jsonDecode(File(aamaalPlansAssetPath).readAsStringSync());
  final store = DailyAamaalStore.instance;

  AamaalPlans plansIn(String code) => AamaalPlans.fromJson(
    source,
    translations: code == 'en'
        ? const {}
        : (jsonDecode(
            File(aamaalPlansTranslationPath(code)).readAsStringSync(),
          ) as Map).cast<String, String>(),
  );
  final plans = plansIn('en');

  setUp(() async {
    lat = long = null;
    hijriAutomatic = false;
    hijriDate = 0;
    useHijriMonthStarts(const {});
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    store.resetForTesting();
    final index = jsonDecode(
      File('assets/zikr.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    items = {for (final e in index.entries) e.key: e.value['title']};
    itemMetadata = index;
    zikrIndexReady.value = true;
    AamaalPlansRepository.instance.debugPlans = plans;
  });

  tearDown(() {
    DailyAamaalStore.debugNow = DateTime.now;
    AamaalPlansRepository.instance.debugPlans = null;
    store.resetForTesting();
  });

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    required DateTime now,
    Size size = const Size(390, 2400),
    String code = 'en',
    double scale = 1,
  }) async {
    DailyAamaalStore.debugNow = () => now;
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        locale: Locale(code),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorKey: appNavigatorKey,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: page,
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Lets the periodic timers of the page go.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  Widget home() => Scaffold(
    body: SingleChildScrollView(child: AamaalTrackerCard(onOpen: () {})),
  );

  AamaalOccurrence tonight(DateTime now) =>
      currentAamaalOccasions(plans, now).first;

  testWidgets("Home does not tag a day's card: it stands under Today", (
    tester,
  ) async {
    final day = upcomingAamaalOccasions(
      plans,
      _qadr,
    ).firstWhere((occurrence) => !occurrence.isNight);
    final noon = day.date.add(const Duration(hours: 12));
    await show(tester, home(), now: noon);
    expect(find.text(day.plan.name), findsOneWidget);
    expect(find.text('TODAY'), findsNothing);
    await close(tester);
  });

  testWidgets("Home shows tonight's main aamaal, and ticks one", (
    tester,
  ) async {
    await show(tester, home(), now: _qadr);
    expect(find.text('19th Night of Ramazan'), findsOneWidget);
    expect(find.text('TONIGHT'), findsOneWidget);
    expect(find.byType(AamaalActRow), findsNWidgets(AamaalTrackerCard.maxActs));

    await tester.tap(find.byType(AamaalTick).first);
    await tester.pump(const Duration(milliseconds: 400));
    final occurrence = tonight(_qadr);
    expect(occurrence.plan.id, 'ramazan-19-night');
    expect(
      store.state
          .occasion(occurrence.key)
          .isDone(occurrence.plan.mainActs.first.id),
      isTrue,
    );
    await close(tester);
  });

  testWidgets('Home shows nothing on an ordinary day', (tester) async {
    await show(tester, home(), now: _plainDay);
    expect(find.byType(AamaalActRow), findsNothing);
    await close(tester);
  });

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.byType(MoreButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(label));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('hiding the card for today leaves nothing in its place, and is '
      'undone from its toast', (tester) async {
    await show(tester, home(), now: _qadr);
    await choose(tester, 'Hide for today');
    // Not even Ramazan's own list.
    expect(find.byType(AamaalActRow), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('19th Night of Ramazan'), findsOneWidget);
    await close(tester);
  });

  testWidgets('hidden for today, a card is back the next day', (tester) async {
    await show(tester, home(), now: _rajab);
    await choose(tester, 'Hide for today');
    expect(find.byType(AamaalActRow), findsNothing);
    await close(tester);
    await show(tester, home(), now: _rajab.add(const Duration(days: 1)));
    expect(find.byType(AamaalActRow), findsWidgets);
    await close(tester);
  });

  Switch homeSwitch(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch).first);

  testWidgets('the switch is off while the card is hidden, and one tap '
      'brings it back', (tester) async {
    DailyAamaalStore.debugNow = () => _rajab;
    await store.closeTrackerForNow();
    await show(tester, const AamaalTrackerPage(), now: _rajab);
    expect(homeSwitch(tester).value, isFalse);
    expect(
      find.text('Hidden for now. Turn on to show it again.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(Switch).first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(homeSwitch(tester).value, isTrue);
    await close(tester);
    await show(tester, home(), now: _rajab);
    expect(find.byType(AamaalActRow), findsWidgets);
    await close(tester);
  });

  testWidgets('a month closed in 4.5 stays closed, and the switch says so', (
    tester,
  ) async {
    await store.setClosedOnHome(['1448/rajab'], true);
    await show(tester, home(), now: _rajab);
    expect(find.byType(AamaalActRow), findsNothing);
    await close(tester);
    await show(tester, const AamaalTrackerPage(), now: _rajab);
    expect(homeSwitch(tester).value, isFalse);
    await close(tester);
  });

  testWidgets('hidden for good from the card, only the switch brings it back', (
    tester,
  ) async {
    await show(tester, home(), now: _qadr);
    await choose(tester, 'Hide from Home');
    expect(find.byType(AamaalActRow), findsNothing);
    expect(store.showsTrackerOnHome, isFalse);
    await close(tester);
  });

  testWidgets('a night keeps the rest of its aamaal behind More', (
    tester,
  ) async {
    final occurrence = tonight(_qadr);
    final acts = occurrence.plan.acts.length;
    final main = occurrence.plan.mainActs.length;
    await show(tester, AamaalOccasionPage(occurrence: occurrence), now: _qadr);
    expect(find.byType(AamaalActRow), findsNWidgets(main));
    await tester.tap(find.textContaining('${acts - main} more'));
    await tester.pump();
    expect(find.byType(AamaalActRow), findsNWidgets(acts));
    await close(tester);
  });

  testWidgets('a night still to come can be read, not ticked', (tester) async {
    final occurrence = upcomingAamaalOccasions(
      plans,
      _rajab,
    ).firstWhere((o) => o.plan.id == 'shaban-15-night');
    await show(tester, AamaalOccasionPage(occurrence: occurrence), now: _rajab);
    expect(find.byType(AamaalActRow), findsWidgets);
    expect(find.byType(AamaalTick), findsNothing);
    await close(tester);
  });

  testWidgets("at Maghrib a special day gives way to the month's night", (
    tester,
  ) async {
    // 1 Ramazan, then 27 Rajab, whose fast stays.
    DateTime dayOf(String id) => upcomingAamaalOccasions(
      plans,
      _rajab,
    ).firstWhere((occurrence) => occurrence.plan.id == id).date;
    final first = dayOf('ramazan-1-day');
    await show(tester, home(), now: first.add(const Duration(hours: 13)));
    expect(find.text('1st of Ramazan'), findsOneWidget);
    await close(tester);
    await show(tester, home(), now: first.add(const Duration(hours: 21)));
    expect(find.text('1st of Ramazan'), findsNothing);
    expect(find.text('Dua Iftitah'), findsOneWidget);
    await close(tester);

    final mabath = dayOf('rajab-27-day');
    await show(tester, home(), now: mabath.add(const Duration(hours: 21)));
    expect(find.text("Eid al-Mab'ath"), findsOneWidget);
    expect(find.text('Fast'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Home counts Ya Man Arjuhu after each prayer', (tester) async {
    await show(tester, home(), now: _rajab);
    final row = find.ancestor(
      of: find.text('Dua Ya Man Arjuhu'),
      matching: find.byType(AamaalActRow),
    );
    final circle = find.descendant(of: row, matching: find.byType(AamaalTick));
    expect(find.text('After each prayer · 0 of 5'), findsOneWidget);
    await tester.tap(circle);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(circle);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('After each prayer · 2 of 5'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('After each prayer · 1 of 5'), findsOneWidget);
    expect(tester.widget<AamaalTick>(circle).done, isFalse);
    await close(tester);
  });

  testWidgets('a long dhikr is counted, a tap at a time', (tester) async {
    await show(tester, const AamaalPeriodPage(planId: 'rajab'), now: _rajab);
    final row = find.text('Istighfar Dhal Jalali wal-Ikram, 1,000 times');
    // One of the lesser ones, or simply there.
    if (row.evaluate().isEmpty) {
      await tester.tap(find.textContaining(' more').last);
      await tester.pump();
    }
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(AamaalCounterPage), findsOneWidget);
    await tester.tap(find.text('Tap anywhere'));
    await tester.pump();
    await tester.tap(find.text('Add 100'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('101'), findsOneWidget);
    expect(find.text('of 1,000'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('101'), findsNothing);

    await tester.tap(find.text('−1'));
    await tester.pump();
    await tester.tap(find.text('Tap anywhere'));
    await tester.pump();
    Navigator.of(tester.element(find.byType(AamaalCounterPage))).pop();
    await tester.pumpAndSettle();
    expect(find.text('1 of 1,000 · 1 today'), findsOneWidget);
    await close(tester);
  });

  testWidgets('past aamaal are listed by year, and open as they were', (
    tester,
  ) async {
    DailyAamaalStore.debugNow = () => _qadr;
    final rajab = plans.periods.firstWhere((plan) => plan.id == 'rajab');
    for (final day in [20, 21]) {
      await store.setOccasionDone(
        aamaalPeriodDay(rajab, DateTime(2026, 12, day))!.key,
        'fast',
        true,
      );
    }
    await store.setOccasionDone('1447/dhul-hijjah-18-day', 'ghusl', true);
    await show(tester, const AamaalHistoryPage(), now: _qadr);
    expect(find.text('1448 AH'), findsOneWidget);
    expect(find.text('1447 AH'), findsOneWidget);
    await tester.tap(find.text('2 days ticked · 2 fasts kept'));
    await tester.pumpAndSettle();
    expect(find.text('Rajab 1448'), findsWidgets);
    expect(find.text('Last 7 days'), findsNothing);
    expect(find.text('2 fasts kept'), findsOneWidget);
    await close(tester);
  });

  testWidgets('before anything is ticked, the past says so', (tester) async {
    await show(tester, const AamaalHistoryPage(), now: _qadr);
    expect(find.text('Nothing here yet'), findsOneWidget);
    await close(tester);
  });

  for (final code in ['en', ...aamaalPlansLanguages]) {
    testWidgets('lays out in $code, on a small phone and a wide screen', (
      tester,
    ) async {
      final translated = plansIn(code);
      AamaalPlansRepository.instance.debugPlans = translated;
      final occurrence = currentAamaalOccasions(translated, _qadr).first;
      final rajab = translated.periods.firstWhere((p) => p.id == 'rajab');
      final tahlil = rajab.acts.firstWhere((act) => act.id == 'tahlil-1000');
      final tasbih = rajab.acts.firstWhere((act) => act.insteadOf != null);
      DailyAamaalStore.debugNow = () => _rajab;
      final rajabDay = aamaalPeriodDay(rajab, store.today)!.key;
      await store.countOccasion('1448/rajab', tahlil, 340);
      await store.countOccasion(rajabDay, tasbih, 100);
      for (final (size, scale) in [
        (const Size(320, 640), 1.6),
        (const Size(1280, 900), 1.0),
      ]) {
        for (final (page, now) in [
          (home(), _qadr),
          (home(), _rajab),
          (const AamaalTrackerPage(), _qadr),
          (const AamaalPeriodPage(planId: 'ramazan'), _qadr),
          (AamaalOccasionPage(occurrence: occurrence), _qadr),
          (const AamaalCalendarPage(), _rajab),
          (const AamaalPeriodPage(planId: 'rajab'), _rajab),
          (AamaalCounterPage(act: tahlil, storeKey: '1448/rajab'), _rajab),
          (AamaalCounterPage(act: tasbih, storeKey: rajabDay), _rajab),
          (const AamaalHistoryPage(), _qadr),
        ]) {
          await show(
            tester,
            page,
            now: now,
            size: size,
            scale: scale,
            code: code,
          );
          expect(tester.takeException(), isNull, reason: '$page $size');
          await close(tester);
        }
      }
    });
  }
}
