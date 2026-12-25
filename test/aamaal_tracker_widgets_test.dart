import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/models/aamaal_plan.dart';
import 'package:shia_companion/pages/aamaal_calendar_page.dart';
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
import 'package:shia_companion/widgets/aamaal_act_row.dart';
import 'package:shia_companion/widgets/aamaal_tick.dart';

import 'helpers/finders.dart';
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

  testWidgets('closing the card is undone from its toast', (tester) async {
    await show(tester, home(), now: _qadr);
    await tester.tap(findTooltip('Hide from Home'));
    await tester.pump(const Duration(milliseconds: 800));
    // The next thing that is on takes its place: Ramazan itself.
    expect(find.text('19th Night of Ramazan'), findsNothing);
    expect(find.text('Ramazan'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('19th Night of Ramazan'), findsOneWidget);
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

  for (final code in ['en', ...aamaalPlansLanguages]) {
    testWidgets('lays out in $code, on a small phone and a wide screen', (
      tester,
    ) async {
      final translated = plansIn(code);
      AamaalPlansRepository.instance.debugPlans = translated;
      final occurrence = currentAamaalOccasions(translated, _qadr).first;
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
