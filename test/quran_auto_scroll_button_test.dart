import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/pages/zikr/zikr_page.dart';
import 'package:shia_companion/services/analytics_service.dart';
import 'package:shia_companion/services/playlist_audio_service.dart';
import 'package:shia_companion/services/zikr_audio_index.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/quran_script.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/zikr_action_bar.dart';
import 'package:shia_companion/widgets/zikr_auto_scroll.dart';
import 'package:shia_companion/widgets/zikr_counter.dart';
import 'package:wakelock_plus/wakelock_plus.dart' as wakelock;
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'ui/firebase_test_doubles.dart';

class _FakeWakelock extends WakelockPlusPlatformInterface {
  @override
  Future<void> toggle({required bool enable}) async {}

  @override
  Future<bool> get enabled async => false;
}

/// The ranges the tasbeeh's use was sent as.
class _CountedAnalytics extends FirebaseAnalyticsPlatform {
  final List<Object?> counted = [];

  @override
  FirebaseAnalyticsPlatform delegateFor({
    required FirebaseApp app,
    Map<String, dynamic>? webOptions,
  }) => this;

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
    AnalyticsCallOptions? callOptions,
  }) async {}

  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {
    if (parameters?['feature'] == 'zikr_counter_used') {
      counted.add(parameters?['counted']);
    }
  }
}

/// Auto-scroll's button in the reader's capsule: over the Quran, where
/// Bookmark is not.
void main() {
  final analytics = _CountedAnalytics();

  setUpAll(() async {
    await setUpFirebaseForRenderTests();
    FirebaseAnalyticsPlatform.instance = analytics;
    wakelock.wakelockPlusPlatformInstance = _FakeWakelock();
    // Parsed once per process: begun inside a test, it would hold up the next.
    await loadQuranScript(rootBundle);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    rootBundle.clear();
    // Loaded once for the app; a load begun in one test never ends in the next.
    ZikrAudioIndex.instance.setForTest(const {});
  });

  Future<void> open(
    WidgetTester tester,
    String uid,
    String title, {
    double height = 800,
  }) async {
    tester.view.physicalSize = Size(400, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ZikrPage(UidTitleData(uid, title), source: ZikrOpenSource.list),
      ),
    );
    // The content is read from the bundle, outside the test's own clock.
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(ZikrActionBar).evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ZikrActionBar), findsOneWidget);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a long surah starts scrolling from its button', (tester) async {
    await open(tester, 'A40', '36: Ya-Sin يس');
    expect(find.text('Bookmark'), findsNothing);
    await tester.tap(find.text('Scroll'));
    await tester.pump();
    expect(find.byType(ZikrAutoScrollControls), findsOneWidget);
    await close(tester);
  });

  testWidgets('a surah that fits the screen has nothing to scroll', (
    tester,
  ) async {
    // Tall, as the tests' own font is far wider than the app's.
    await open(tester, 'A112', '108: Al-Kawthar الكوثر', height: 1600);
    await tester.tap(find.text('Scroll'), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(ZikrAutoScrollControls), findsNothing);
    await close(tester);
  });

  testWidgets('a dua has Bookmark there instead', (tester) async {
    await open(tester, 'E18', 'Dua Ahad');
    expect(find.text('Bookmark'), findsOneWidget);
    expect(find.text('Scroll'), findsNothing);
    await close(tester);
  });

  double scrolled(WidgetTester tester) => tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => s.position.axis == Axis.vertical)
      .map((s) => s.position.pixels)
      .reduce((a, b) => a > b ? a : b);

  for (final scrolling in [false, true]) {
    testWidgets(
      scrolling
          ? 'auto-scroll is not pulled to the verse being recited'
          : 'the page follows the verse being recited',
      (tester) async {
        final playing = PlaylistAudioService.instance.playingVerse;
        addTearDown(() => playing.value = null);
        await open(tester, 'A40', '36: Ya-Sin يس');
        if (scrolling) {
          await tester.tap(find.text('Scroll'));
          await tester.pump();
        }
        playing.value = const VerseKey(36, 40);
        for (var i = 0; i < 20; i++) {
          // The jump waits for a frame, and a still page asks for none.
          tester.binding.scheduleFrame();
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(scrolled(tester), scrolling ? lessThan(100) : greaterThan(500));
        await close(tester);
      },
    );
  }

  testWidgets('counting is sent when the app is left, and not again', (
    tester,
  ) async {
    AnalyticsService.sendEventsInTest = true;
    addTearDown(() => AnalyticsService.sendEventsInTest = false);
    await open(tester, 'E18', 'Dua Ahad');
    await tester.tap(find.text('Tasbeeh'));
    await tester.pump(const Duration(milliseconds: 300));
    final counter = tester.widget<ZikrCounter>(find.byType(ZikrCounter));
    for (var i = 0; i < 5; i++) {
      counter.onIncrement();
    }
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(analytics.counted, ['3-9']);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await close(tester);
    expect(analytics.counted, ['3-9']);
  });
}
