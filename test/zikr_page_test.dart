import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/models/recitation_tracker_state.dart';
import 'package:shia_companion/pages/zikr/zikr_page.dart';
import 'package:shia_companion/services/recitation_tracker_manager.dart';
import 'package:shia_companion/services/zikr_audio_index.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/quran_indopak.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/l10n/app_localizations.dart';

import 'package:wakelock_plus/wakelock_plus.dart' as wakelock;
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'ui/firebase_test_doubles.dart';

class _FakeWakelock extends WakelockPlusPlatformInterface {
  @override
  Future<void> toggle({required bool enable}) async {}

  @override
  Future<bool> get enabled async => false;
}

/// The reader page itself, over the real content assets.
void main() {
  setUpAll(() async {
    await setUpFirebaseForRenderTests();
    wakelock.wakelockPlusPlatformInstance = _FakeWakelock();
    // Kept for the life of the app once loaded - so loaded here, outside any
    // one test's zone.
    await ZikrAudioIndex.instance.load();
    await IndoPakQuran.load(rootBundle);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    // A string cached by an earlier test completes in that test's zone, which
    // no longer runs.
    rootBundle.clear();
    items = {'A6': '2: Al-Baqarah البقرة'};
  });

  tearDown(() => items = {});

  Future<void> open(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => page));
    // The content is read off the real asset bundle, outside fake time.
    for (var i = 0; i < 40 && find.byType(ListView).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  /// Lets [time] really pass - what is on screen counts by the clock.
  Future<void> wait(WidgetTester tester, Duration time) async {
    await tester.runAsync(() => Future<void>.delayed(time));
    await tester.pump(const Duration(seconds: 5));
  }

  ScrollPosition listPosition(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  Future<void> close(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  void expectOnlyBothEnds(List<RecitationEntry> entries) {
    expect(entries.first.fromAyah, lessThan(5));
    expect(entries.first.toAyah, lessThan(12));
    // Newest, so a track resumes there.
    expect(entries.last.fromAyah, greaterThan(60));
    // A frame slow enough to hold a screen for a second may count it, so
    // what is checked is that the surah between was not.
    expect(
      entries.fold(0, (sum, entry) => sum + entry.versesRecited),
      lessThan(30),
    );
  }

  group('jumping ahead in a surah', () {
    /// Reads the first screen of al-Baqarah, has [jump] scroll far down it,
    /// reads there and leaves. What the tracker logged, oldest first.
    Future<List<RecitationEntry>> readAround(
      WidgetTester tester,
      Future<void> Function(ScrollPosition position) jump,
    ) async {
      final tracker = RecitationTrackerManager.instance;
      final before = tracker.state.entries.keys.toSet();
      await open(tester, ZikrPage(UidTitleData('A6', items['A6'] as String)));

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await wait(tester, const Duration(seconds: 2));
      await jump(listPosition(tester));
      await wait(tester, const Duration(seconds: 3));
      await close(tester);

      return [
        for (final entry in tracker.state.entries.values)
          if (!before.contains(entry.id)) entry,
      ]..sort((a, b) => a.recitedAt.compareTo(b.recitedAt));
    }

    testWidgets('in one go logs only what was read', (tester) async {
      expectOnlyBothEnds(
        await readAround(tester, (position) async {
          position.jumpTo(30000);
          await tester.pump();
        }),
      );
    });

    testWidgets('by the scrollbar logs only what was read', (tester) async {
      expectOnlyBothEnds(
        await readAround(tester, (position) async {
          // A screen a frame, so every verse shows on the way.
          for (var i = 0; i < 60; i++) {
            position.jumpTo(position.pixels + 500);
            await tester.pump(const Duration(milliseconds: 16));
          }
        }),
      );
    });
  });

  /// Reads the first screen of al-Baqarah, jumps to [fromEnd] above its end,
  /// and leaves after a few seconds there.
  Future<List<RecitationEntry>> readStartAndEnd(
    WidgetTester tester, {
    double fromEnd = 0,
  }) async {
    final tracker = RecitationTrackerManager.instance;
    final before = tracker.state.entries.keys.toSet();
    await open(tester, ZikrPage(UidTitleData('A6', items['A6'] as String)));
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await wait(tester, const Duration(seconds: 2));
    final position = listPosition(tester);
    // The extent is an estimate until the end is laid out.
    for (var i = 0; i < 5; i++) {
      position.jumpTo(position.maxScrollExtent - fromEnd);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await wait(tester, const Duration(seconds: 6));
    await close(tester);
    return [
      for (final entry in tracker.state.entries.values)
        if (!before.contains(entry.id)) entry,
    ]..sort((a, b) => a.recitedAt.compareTo(b.recitedAt));
  }

  for (final fromEnd in [0.0, 150.0, 250.0]) {
    testWidgets('jumping to $fromEnd from the end does not log the surah', (
      tester,
    ) async {
      final entries = await readStartAndEnd(tester, fromEnd: fromEnd);
      expectOnlyBothEnds(entries);
      expect(entries.last.toAyah, 286);
    });
  }

  testWidgets('a surah read to its end is logged to its last verse', (
    tester,
  ) async {
    items = {'A97': '93: Ad-Duha الضحى'};
    await open(tester, ZikrPage(UidTitleData('A97', items['A97'] as String)));
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await wait(tester, const Duration(milliseconds: 1200));
    }
    await close(tester);

    final entries = RecitationTrackerManager.instance.state.entries.values
        .where((entry) => entry.surah == 93)
        .toList();
    expect(entries, hasLength(1));
    expect(entries.single.toAyah, 11);
  });

  /// Opens surah [uid] on a track of its own, scrolls to each of [stops] -
  /// from the end when negative - reading for a moment at each, and leaves.
  Future<({List<(int, int)> runs, VerseKey? resume})> read(
    WidgetTester tester,
    String uid,
    List<double> stops,
  ) async {
    items = {'A82': '78: An-Naba النبإ', 'A97': '93: Ad-Duha الضحى'};
    final label = '$uid $stops';
    await open(
      tester,
      ZikrPage(UidTitleData(uid, items[uid] as String), recitationLabel: label),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -60));
    await wait(tester, const Duration(milliseconds: 1500));
    final position = listPosition(tester);
    for (final stop in stops) {
      // The extent is an estimate until the end is laid out.
      for (var i = 0; i < 5; i++) {
        position.jumpTo(stop < 0 ? position.maxScrollExtent + stop : stop);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await wait(tester, const Duration(milliseconds: 1500));
    }
    await close(tester);
    final state = RecitationTrackerManager.instance.state;
    return (
      runs: [
        for (final entry in state.entries.values)
          if (entry.label == label) (entry.fromAyah, entry.toAyah),
      ],
      resume: state.resumePositionFor(label),
    );
  }

  testWidgets('scrolling back to read what was flung past leaves one entry', (
    tester,
  ) async {
    final (:runs, :resume) = await read(tester, 'A82', [900, 300, 600, 900]);
    expect(runs, hasLength(1));
    expect(runs.single.$1, lessThan(4));
    expect(resume, VerseKey(78, runs.single.$2));
  });

  testWidgets('a surah finished after a look at its end is finished', (
    tester,
  ) async {
    final (:runs, :resume) = await read(tester, 'A97', [
      -1, 200, 400, 600, 800, 1000, 1200, -1, //
    ]);
    expect(runs, hasLength(1));
    expect(resume, const VerseKey(94, 1));
  });

  for (final short in [100.0, 220.0]) {
    testWidgets('stopping $short short of the bottom finishes the surah', (
      tester,
    ) async {
      final (runs: _, :resume) = await read(tester, 'A82', [-short]);
      expect(resume, const VerseKey(79, 1));
    });
  }
}
