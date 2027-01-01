import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/recitation_tracker_state.dart';
import 'package:shia_companion/navigation/home_menu.dart';
import 'package:shia_companion/pages/all_features_page.dart';
import 'package:shia_companion/pages/home/coming_up_section.dart';
import 'package:shia_companion/utils/islamic_day.dart';
import 'package:shia_companion/utils/lunar_date_matcher.dart';
import 'package:shia_companion/pages/home/continue_section.dart';
import 'package:shia_companion/pages/home/get_app_card.dart';
import 'package:shia_companion/pages/home/hadith_card.dart';
import 'package:shia_companion/pages/home/shortcuts_section.dart';
import 'package:shia_companion/services/home_shortcuts_store.dart';
import 'package:shia_companion/services/library_progress_store.dart';
import 'package:shia_companion/services/zikr_bookmark_store.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

Future<void> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  await SP.init();
}

Widget _app(Widget child) => MaterialApp(
  theme: buildAppTheme(Brightness.light),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('HomeShortcutsStore', () {
    setUp(() => _prefs());

    test('starts with the agreed defaults', () {
      expect(HomeShortcutsStore.instance.ids, HomeShortcutsStore.defaultIds);
      expect(
        HomeShortcutsStore.instance.idsFor(wide: true),
        HomeShortcutsStore.wideDefaultIds,
      );
      expect(
        HomeShortcutsStore.wideDefaultIds,
        hasLength(HomeShortcutsStore.maxShortcuts),
      );
      expect(HomeShortcutsStore.instance.isCustomized, isFalse);
    });

    test('a saved choice wins over both sets of defaults', () async {
      await HomeShortcutsStore.instance.save(['duas']);
      expect(HomeShortcutsStore.instance.idsFor(wide: true), ['duas']);
      expect(HomeShortcutsStore.instance.idsFor(wide: false), ['duas']);
    });

    test('saves a choice, without repeats and at most eleven', () async {
      var notified = 0;
      void listener() => notified++;
      HomeShortcutsStore.instance.addListener(listener);
      addTearDown(() => HomeShortcutsStore.instance.removeListener(listener));

      await HomeShortcutsStore.instance.save([
        'duas',
        'duas',
        '',
        'a',
        'b',
        'c',
        'd',
        'e',
        'f',
        'g',
        'h',
        'i',
        'j',
        'k',
        'l',
      ]);

      expect(HomeShortcutsStore.instance.ids, [
        'duas',
        'a',
        'b',
        'c',
        'd',
        'e',
        'f',
        'g',
        'h',
        'i',
        'j',
      ]);
      expect(HomeShortcutsStore.instance.isCustomized, isTrue);
      expect(notified, 1);
    });

    test('an empty choice is a choice, not the defaults', () async {
      await HomeShortcutsStore.instance.save(const []);
      expect(HomeShortcutsStore.instance.ids, isEmpty);
    });

    test('applies a choice synced from another device', () async {
      await HomeShortcutsStore.instance.applySynced(['qibla_finder']);
      expect(HomeShortcutsStore.instance.ids, ['qibla_finder']);
    });
  });

  group('splitHadith', () {
    test('takes the reference off its own last line', () {
      final parts = splitHadith(
        "Imam Ali (AS) said, 'Be patient.'\n[Ghurar al-Hikam, no. 2746]",
      );
      expect(parts.text, "Imam Ali (AS) said, 'Be patient.'");
      expect(parts.source, 'Ghurar al-Hikam, no. 2746');
    });

    test('takes an inline reference that has a number in it', () {
      final parts = splitHadith(
        "Imam Ali (AS) said, ‘Cheerfulness is the trait of the free.’ "
        '[Ghurar al-Hikam, no. 656]',
      );
      expect(parts.source, 'Ghurar al-Hikam, no. 656');
      expect(parts.text, endsWith('free.’'));
    });

    test('leaves an honorific in brackets in the text', () {
      const hadith = 'Said Imam al-Sadiq [a.s.]';
      expect(splitHadith(hadith).source, isNull);
      expect(splitHadith(hadith).text, hadith);
    });

    test('a hadith with no reference is all text', () {
      expect(splitHadith('Patience is a light.').source, isNull);
    });
  });

  group('Coming up', () {
    test('says Today only for today', () {
      final now = DateTime(2026, 10, 4, 15);
      ComingUpEvent on(DateTime date) =>
          ComingUpEvent(date: date, title: '', hijri: '');
      expect(on(DateTime(2026, 10, 4)).whenFrom(now), 'Today');
      expect(on(DateTime(2026, 10, 5)).whenFrom(now), 'Tomorrow');
      expect(on(DateTime(2026, 10, 17)).whenFrom(now), 'In 13 days');
    });

    test('says Tonight once the event\'s eve has begun at Maghrib', () {
      // Thursday 8 pm, after Maghrib: Friday's Islamic day has begun.
      final now = DateTime(2026, 10, 15, 20);
      final eve = IslamicDay(
        day: LunarDay(DateTime(2026, 10, 16)),
        isEve: true,
      );
      final day = IslamicDay(
        day: LunarDay(DateTime(2026, 10, 16)),
        isEve: false,
      );
      ComingUpEvent on(DateTime date) =>
          ComingUpEvent(date: date, title: '', hijri: '');
      expect(on(DateTime(2026, 10, 16)).whenFrom(now, null, eve), 'Tonight');
      expect(on(DateTime(2026, 10, 16)).isCurrent(eve), isTrue);
      expect(on(DateTime(2026, 10, 16)).whenFrom(now, null, day), 'Today');
      // Saturday still counts in civil days from Thursday.
      expect(on(DateTime(2026, 10, 17)).whenFrom(now, null, eve), 'In 2 days');
      expect(on(DateTime(2026, 10, 17)).isCurrent(eve), isFalse);
    });

    test('shows the next event, saying what happened', () {
      // 1 Muharram 1448 falls on 16 June 2026.
      final events = upcomingEvents(
        now: DateTime(2026, 6, 10),
        offsetDays: 0,
        events: {
          '01-01': {'content': 'Beginning of Moharram', 'color': 0},
          '01-03': {'content': 'Birth of Imam Someone (a.s.)', 'color': 0},
        },
      );
      expect(events, hasLength(1));
      expect(events.single.title, 'Beginning of Moharram');
      expect(events.single.hijri, startsWith('1 '));
    });

    test('joins two events on one day into one title', () {
      // 17 Rabi' al-Awwal 1448 falls in late August 2026.
      final events = upcomingEvents(
        now: DateTime(2026, 8, 20),
        offsetDays: 0,
        events: {
          '03-17': {
            'content':
                'Birth of Prophet Muhammad(sawaw)\n\n'
                'Birth of Imam Jafer Sadiq(a.s.)',
            'color': 1,
          },
        },
      );
      expect(
        events.single.title,
        'Birth of Prophet Muhammad (sawaw) · Imam Jafer Sadiq (a.s.)',
      );
    });

    testWidgets('a tap opens the calendar on the event\'s day, not today', (
      tester,
    ) async {
      final now = DateTime(2026, 9, 28, 12);
      ComingUpRow.debugNow = () => now;
      addTearDown(() => ComingUpRow.debugNow = DateTime.now);
      DateTime? opened;
      await tester.pumpWidget(
        _app(ComingUpRow(onOpenCalendar: (day) => opened = day)),
      );
      await tester.runAsync(() => tester.pumpAndSettle());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(InkWell));
      expect(opened, isNotNull);
      // Mid Rabi' al-Thani 1448: the next event, 5 Jumada al-Awwal, is weeks away.
      expect(opened!.isAfter(now), isTrue, reason: '$opened');
      expect(opened, DateTime(opened!.year, opened!.month, opened!.day));
      expect(find.text('${opened!.day}'), findsOneWidget);
    });
  });

  group('Continue', () {
    // Surah names come from the zikr index, loaded at startup in the app.
    setUp(() => items[uidForSurah(2)!] = '2: Al-Baqarah البقرة');
    tearDown(() => items.remove(uidForSurah(2)));

    final recitations = RecitationTrackerState({
      'r1': RecitationEntry(
        id: 'r1',
        label: unlabeledRecitationLabel,
        recitedAt: DateTime(2026, 10, 3),
        surah: 2,
        fromAyah: 130,
        toAyah: 141,
      ),
    });
    final bookmark = ZikrBookmark(
      uid: 'E1',
      title: 'Dua Kumayl',
      tabIndex: 0,
      scrollOffset: 0,
      lineIndex: 4,
      updatedAt: DateTime(2026, 10, 4),
    );
    final library = LibraryProgress(
      bookSlug: 'book',
      bookTitle: 'A Book',
      chapterSlug: 'ch1',
      chapterTitle: 'Chapter 1',
      chapterIndex: 0,
      pageIndex: 0,
      pageCount: 3,
      blockIndex: 0,
      fontSize: 18,
      updatedAt: DateTime(2026, 10, 1),
    );

    test('one card per kind, newest first', () {
      final entries = continueEntries(
        recitations: recitations,
        bookmarks: [bookmark],
        library: [library],
        includeQuran: true,
      );
      expect(entries.map((e) => e.kind), [
        ContinueKind.bookmark,
        ContinueKind.quran,
        ContinueKind.library,
      ]);
      expect(entries[0].caption, 'Dua · bookmark');
      expect(entries[1].title, '2: Al-Baqarah');
      expect(entries[1].subtitle, 'Verse 141 of 286');
      expect(entries[1].progress, closeTo(141 / 286, 1e-9));
      expect(entries[2].title, 'A Book');
    });

    test('offers no "next surah" after everyday reading finished one', () {
      final finished = RecitationTrackerState({
        'r1': RecitationEntry(
          id: 'r1',
          label: unlabeledRecitationLabel,
          recitedAt: DateTime(2026, 10, 3),
          surah: 2,
          fromAyah: 1,
          toAyah: 286,
        ),
      });
      final entries = continueEntries(
        recitations: finished,
        bookmarks: const [],
        library: const [],
      );
      expect(entries, isEmpty);
    });

    test('picks up the Khatm read most recently, where it carries on', () {
      final withKhatm = RecitationTrackerState(
        {
          ...recitations.entries,
          'k1': RecitationEntry(
            id: 'k1',
            label: 'Family',
            recitedAt: DateTime(2026, 10, 5),
            surah: 2,
            fromAyah: 1,
            toAyah: 20,
          ),
        },
        {'Family'},
      );
      final entries = continueEntries(
        recitations: withKhatm,
        bookmarks: const [],
        library: const [],
      );
      expect(entries.first.caption, 'Quran · Family');
      expect(entries.first.recitationLabel, 'Family');
      expect(entries.first.subtitle, 'Verse 20 of 286');
    });

    test('a Khatm and a surah left part-way are two cards, newest first', () {
      final withKhatm = RecitationTrackerState(
        {
          ...recitations.entries,
          'k1': RecitationEntry(
            id: 'k1',
            label: 'Family',
            recitedAt: DateTime(2026, 10, 2),
            surah: 18,
            fromAyah: 1,
            toAyah: 30,
          ),
        },
        {'Family'},
      );
      final entries = continueEntries(
        recitations: withKhatm,
        bookmarks: [bookmark],
        library: [library],
      );
      expect(entries.map((e) => (e.kind, e.recitationLabel)), [
        (ContinueKind.bookmark, null),
        // The everyday surah (Oct 3) is newer than the Khatm (Oct 2).
        (ContinueKind.quran, null),
        (ContinueKind.quran, 'Family'),
        (ContinueKind.library, null),
      ]);
      expect(entries[1].title, '2: Al-Baqarah');
      expect(entries[1].caption, 'Quran');
      expect(entries[2].caption, 'Quran · Family');
      expect(entries[2].subtitle, 'Verse 30 of 110');
    });

    test('a Khatm started part-way and not read yet waits at its start', () {
      final started = RecitationTrackerState(
        {},
        {'Ramazan'},
        {
          'Ramazan': RecitationTrackSettings(
            startAt: const VerseKey(2, 142),
            startSetAt: DateTime(2026, 10, 6),
          ),
        },
      );
      final entries = continueEntries(
        recitations: started,
        bookmarks: const [],
        library: const [],
      );
      expect(entries.single.caption, 'Quran · Ramazan');
      expect(entries.single.subtitle, 'Verse 142 of 286');
    });

    test('keeps the Quran card for whoever has the Quran screen', () {
      final entries = continueEntries(
        recitations: recitations,
        bookmarks: const [],
        library: const [],
        includeQuran: false,
      );
      expect(entries, isEmpty);
    });

    test('names a bookmark by its current title', () {
      final entries = continueEntries(
        recitations: RecitationTrackerState(),
        bookmarks: [bookmark],
        library: const [],
        includeQuran: false,
        titles: {'E1': 'Dua Kumayl (new title)'},
      );
      expect(entries.single.title, 'Dua Kumayl (new title)');
    });
  });

  group('Shortcuts', () {
    setUp(() => _prefs());

    testWidgets('shows the seven shortcuts, then All features', (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var allFeatures = 0;
      await tester.pumpWidget(
        _app(
          ShortcutsSection(
            onOpen: (_) {},
            onOpenAllFeatures: () => allFeatures++,
          ),
        ),
      );

      for (final label in [
        'Duas',
        'Ziyarats',
        'Taqibaat',
        'Namaz',
        'Calendar',
        'Tasbeeh',
        'Qibla',
        'All features',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tester.tap(find.text('All features'));
      expect(allFeatures, 1);
    });

    testWidgets('has no heading and grows to a third row past seven', (
      tester,
    ) async {
      await HomeShortcutsStore.instance.save([
        'duas',
        'ziyarats',
        'namaz',
        'munajaat',
        'calendar_prayer_times',
        'tasbeeh_counter',
        'qibla_finder',
        'library',
      ]);
      await tester.pumpWidget(
        _app(ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {})),
      );

      expect(find.text('Shortcuts'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      // Eight picks and All features: two full rows, then All features alone.
      final duas = tester.getCenter(find.text('Duas'));
      final library = tester.getCenter(find.text('Library'));
      final allFeatures = tester.getCenter(find.text('All features'));
      expect(library.dy, greaterThan(duas.dy));
      expect(allFeatures.dy, greaterThan(library.dy));
      expect(allFeatures.dx, closeTo(duas.dx, 1));
    });

    testWidgets('a wide screen starts with eleven, in three rows', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {})),
      );

      for (final label in ['Qaza', 'Playlists', 'Library', 'My Stats']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      // Qaza ends the second row; My Stats and All features end the third.
      final duas = tester.getCenter(find.text('Duas'));
      final calendar = tester.getCenter(find.text('Calendar'));
      final playlists = tester.getCenter(find.text('Playlists'));
      final allFeatures = tester.getCenter(find.text('All features'));
      expect(calendar.dy, greaterThan(duas.dy));
      expect(playlists.dy, greaterThan(calendar.dy));
      expect(playlists.dx, closeTo(duas.dx, 1));
      expect(allFeatures.dy, closeTo(playlists.dy, 1));
      expect(HomeShortcutsStore.instance.isCustomized, isFalse);
    });

    testWidgets(
      'a wide screen with room shows every feature, the picks first in '
      'their order',
      (tester) async {
        tester.view.physicalSize = const Size(820, 1180);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await HomeShortcutsStore.instance.save([
          'qibla_finder',
          'news',
          'duas',
        ]);
        await tester.pumpWidget(
          _app(ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {})),
        );

        for (final item in shortcutCandidateMenuItems) {
          expect(
            find.text(item.displayShortLabel),
            findsOneWidget,
            reason: item.analyticsId,
          );
        }
        expect(find.text('All features'), findsNothing);
        expect(find.text('Edit shortcuts'), findsNothing);

        // Qibla, News, Duas lead the first row, in the reader's order.
        final qibla = tester.getCenter(find.text('Qibla'));
        final news = tester.getCenter(find.text('News'));
        final duas = tester.getCenter(find.text('Duas'));
        expect(news.dy, closeTo(qibla.dy, 1));
        expect(duas.dy, closeTo(qibla.dy, 1));
        expect(qibla.dx, lessThan(news.dx));
        expect(news.dx, lessThan(duas.dx));
      },
    );

    Future<void> pumpEditor(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Column(
              children: [
                ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {}),
                TextButton(
                  onPressed: () => showShortcutsEditor(context),
                  child: const Text('Open editor'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
    }

    testWidgets('the editor removes, adds and saves on Done', (tester) async {
      await pumpEditor(tester);

      expect(find.text('ON YOUR HOME · 7 OF 11'), findsOneWidget);

      // Each row reads as one stop, "Remove Qibla" first; activating it
      // removes, as a screen reader's double-tap would.
      tester.semantics.tap(find.semantics.byLabel(RegExp(r'^Remove Qibla')));
      await tester.pump();
      expect(find.text('ON YOUR HOME · 6 OF 11'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Add Library'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(HomeShortcutsStore.instance.ids, [
        'duas',
        'ziyarats',
        'taqeebat_e_namaz',
        'namaz',
        'calendar_prayer_times',
        'tasbeeh_counter',
        'library',
      ]);
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('Qibla'), findsNothing);
    });

    testWidgets('the editor stops adding at eleven', (tester) async {
      await HomeShortcutsStore.instance.save([
        for (final item in shortcutCandidateMenuItems.take(11))
          item.analyticsId,
      ]);
      await pumpEditor(tester);

      expect(find.text('ON YOUR HOME · 11 OF 11'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(RegExp(r'^Add ')).first)
            .flagsCollection
            .isEnabled,
        isNot(true),
      );
    });

    testWidgets('an admin tool appears once the admin claim lands', (
      tester,
    ) async {
      addTearDown(() => adminState.value = false);
      await HomeShortcutsStore.instance.save(['duas', 'usage']);
      await tester.pumpWidget(
        _app(ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {})),
      );
      expect(find.text('Usage'), findsNothing);

      // Read after Home is up, and nothing rebuilds Home for it.
      adminState.value = true;
      await tester.pump();
      expect(find.text('Usage'), findsOneWidget);
    });

    testWidgets('Manage Admins appears when an admin is made super admin', (
      tester,
    ) async {
      addTearDown(() {
        superAdminState.value = false;
        adminState.value = false;
      });
      adminState.value = true;
      await HomeShortcutsStore.instance.save(['duas', 'manage_admins']);
      await tester.pumpWidget(
        _app(ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {})),
      );
      expect(find.text('Manage Admins'), findsNothing);

      // Only the super admin claim changes: they were an admin already.
      superAdminState.value = true;
      await tester.pump();
      expect(find.text('Manage Admins'), findsOneWidget);
    });

    testWidgets('the editor keeps a shortcut it cannot show', (tester) async {
      // An admin tool, saved while the claim had not yet landed.
      await HomeShortcutsStore.instance.save(['duas', 'usage']);
      await pumpEditor(tester);

      await tester.tap(find.bySemanticsLabel('Add Library'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(HomeShortcutsStore.instance.ids, ['duas', 'library', 'usage']);
    });

    testWidgets('Cancel leaves the shortcuts as they were', (tester) async {
      await pumpEditor(tester);
      tester.semantics.tap(find.semantics.byLabel(RegExp(r'^Remove Duas')));
      await tester.pump();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(HomeShortcutsStore.instance.isCustomized, isFalse);
      expect(find.text('Duas'), findsOneWidget);
    });
  });

  group('All features', () {
    setUp(() => _prefs());

    testWidgets('marks what is already on Home', (tester) async {
      tester.view.physicalSize = const Size(390, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(Brightness.light),
          home: const AllFeaturesPage(),
        ),
      );

      // The large title, and the bar it folds into on scrolling.
      expect(find.text('All features'), findsWidgets);
      expect(find.bySemanticsLabel('Duas, on your Home'), findsOneWidget);
      expect(find.bySemanticsLabel('Library'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Favorites'), findsNothing);
      // Every feature on the page, so none is lost with the old grid.
      for (final item in allFeaturesMenuItems) {
        expect(
          find.text(homeMenuDisplayLabel(item.shortLabel)),
          findsOneWidget,
          reason: item.shortLabel,
        );
      }
    });
  });

  group('All features (admin)', () {
    setUp(() => _prefs());
    tearDown(() => adminState.value = false);

    testWidgets('adds the admin tools when the claim lands', (tester) async {
      tester.view.physicalSize = const Size(390, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(Brightness.light),
          home: const AllFeaturesPage(),
        ),
      );
      expect(find.text('Usage'), findsNothing);

      adminState.value = true;
      await tester.pump();
      expect(find.text('Usage'), findsOneWidget);
    });
  });

  group('Get the app', () {
    testWidgets('offers both stores, each read out as a link', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(const GetAppCard()));

      expect(find.text('Get the app'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Download on the App Store'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Get it on Google Play'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Get it on Google Play'))
            .flagsCollection
            .isLink,
        isTrue,
      );
      semantics.dispose();
    });
  });
}
