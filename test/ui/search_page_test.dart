import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/pages/prayer_notifications_page.dart';
import 'package:shia_companion/pages/search_page.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'firebase_test_doubles.dart';

void main() {
  setUpAll(setUpFirebaseForRenderTests);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
  });

  final defaultEntries = [
    UidTitleData('E1', 'Dua Kumayl'),
    UidTitleData('E2', 'Dua for Light'),
    // A5 holds surah 1; A4 is Ayat al-Kursi, filed with the Quran but not a
    // surah, so it counts as one of the duas & more.
    UidTitleData('A5', '1: Al-Fatihah الفاتحة'),
    UidTitleData('A4', 'Ayat al-Kursi'),
    UidTitleData('A28', '24: An-Nur النور'),
    UidTitleData('B1', 'Commentary on Dua Kumayl', author: 'Ansariyan'),
    UidTitleData('B2', 'Light Within Me', author: 'Ansariyan'),
  ];

  Future<void> openSearch(
    WidgetTester tester,
    String query, {
    List<UidTitleData>? entries,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchPage(
        entries: entries ?? defaultEntries,
        libraryUids: entries == null ? {'B1', 'B2'} : {},
      ),
    ));
    await tester.pump();
    if (query.isNotEmpty) {
      await tester.enterText(find.byType(TextField), query);
    }
    await tester.pumpAndSettle();
    // Let the debounced search record fire so no timer outlives the test.
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('library books are open by default, with their author',
      (tester) async {
    await openSearch(tester, 'kumayl');

    expect(find.text('Dua Kumayl', findRichText: true), findsOneWidget);
    expect(find.text('LIBRARY · 1'), findsOneWidget);
    expect(find.text('Commentary on Dua Kumayl', findRichText: true),
        findsOneWidget);
    expect(find.text('Ansariyan'), findsOneWidget);
    expect(find.text('1 match in Library'), findsNothing);
  });

  testWidgets('the old saved default no longer folds the library',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      SearchPage.legacySourcesPrefKey: ['zikr', 'quran'],
    });
    await SP.init();
    await openSearch(tester, 'kumayl');

    expect(find.text('LIBRARY · 1'), findsOneWidget);
    expect(SP.prefs.containsKey(SearchPage.legacySourcesPrefKey), isFalse);
  });

  testWidgets('a feature the query names comes first and opens',
      (tester) async {
    await openSearch(tester, 'azan', entries: [
      UidTitleData('F40', 'Azan & Iqamah'),
    ]);

    expect(find.text('FEATURES & SETTINGS'), findsOneWidget);
    expect(find.text('Azan'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Azan')).dy,
      lessThan(
        tester
            .getTopLeft(find.text('Azan & Iqamah', findRichText: true))
            .dy,
      ),
    );

    await tester.tap(find.text('Azan'));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerNotificationsPage), findsOneWidget);
  });

  testWidgets('a setting opens its sheet over the results', (tester) async {
    await openSearch(tester, 'hijri date');

    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Adjust Hijri date'));
    await tester.pumpAndSettle();
    expect(find.text('2 days ahead'), findsOneWidget);
    expect(find.byType(SearchPage), findsOneWidget);
  });

  testWidgets('a query only the app matches is not "Nothing called"',
      (tester) async {
    await openSearch(tester, 'qibla');

    expect(find.textContaining('Nothing called'), findsNothing);
    expect(find.text('Qibla Finder'), findsOneWidget);
  });

  testWidgets('the sub-lines follow a language changed from search',
      (tester) async {
    final wasItems = items;
    addTearDown(() => items = wasItems);
    items = {'E1': 'Dua Kumayl'};
    Future<void> show(String code) async {
      await tester.pumpWidget(MaterialApp(
        locale: Locale(code),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SearchPage(entries: defaultEntries, initialQuery: 'dua kumayl'),
      ));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
    }

    await show('en');
    expect(find.text('Duas'), findsOneWidget);
    await show('fr');
    expect(find.text('Duas'), findsNothing);
    expect(find.text('Douas'), findsOneWidget);
  });

  testWidgets('an ordinary search shows no features', (tester) async {
    await openSearch(tester, 'light');

    expect(find.text('FEATURES & SETTINGS'), findsNothing);
  });

  testWidgets('a hidden library stays hidden and shows again',
      (tester) async {
    await openSearch(tester, 'kumayl');

    await tester.tap(find.bySemanticsLabel('Hide Library'));
    await tester.pumpAndSettle();
    expect(find.text('Commentary on Dua Kumayl', findRichText: true),
        findsNothing);
    expect(SP.prefs.getStringList(SearchPage.foldedPrefKey), ['library']);

    await tester.tap(find.text('1 match in Library'));
    await tester.pumpAndSettle();
    expect(find.text('LIBRARY · 1'), findsOneWidget);
    expect(SP.prefs.getStringList(SearchPage.foldedPrefKey), isEmpty);
  });

  testWidgets('a search only a hidden library matches lists the books',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      SearchPage.foldedPrefKey: ['library'],
    });
    await SP.init();
    await openSearch(tester, 'ansariyan');

    expect(find.textContaining('Nothing called'), findsNothing);
    expect(find.text('LIBRARY · 2'), findsOneWidget);
    expect(find.text('Light Within Me', findRichText: true), findsOneWidget);
    expect(find.text('2 matches in Library'), findsNothing);
    // Nothing to hide it under, and the preference is left as it was.
    expect(find.bySemanticsLabel('Hide Library'), findsNothing);
    expect(SP.prefs.getStringList(SearchPage.foldedPrefKey), ['library']);
  });

  testWidgets('every source is a section, all open by default',
      (tester) async {
    await openSearch(tester, 'a');

    expect(find.text('DUAS & MORE · 3'), findsOneWidget);
    expect(find.text('QURAN · 2'), findsOneWidget);
    expect(find.text('LIBRARY · 2'), findsOneWidget);
    expect(find.text('Ayat al-Kursi', findRichText: true), findsOneWidget);
  });

  testWidgets('Hide folds a section to one row after the others',
      (tester) async {
    await openSearch(tester, 'a');

    await tester.tap(find.bySemanticsLabel('Hide Duas & more'));
    await tester.pumpAndSettle();

    expect(find.text('Dua Kumayl', findRichText: true), findsNothing);
    expect(find.text('3 matches in Duas & more'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('QURAN · 2')).dy,
      lessThan(tester.getTopLeft(find.text('3 matches in Duas & more')).dy),
    );
  });

  testWidgets('"fa" lists Al-Fatihah first, ahead of duas & more',
      (tester) async {
    await openSearch(tester, 'fa', entries: [
      for (var i = 1; i <= 30; i++)
        UidTitleData('D$i', 'Taqibaat of Namaz-e-Fajr $i'),
      UidTitleData('A5', '1: Al-Fatihah الفاتحة'),
    ]);

    expect(
      tester.getTopLeft(find.text('QURAN · 1')).dy,
      lessThan(tester.getTopLeft(find.text('DUAS & MORE · 30')).dy),
    );
  });

  testWidgets('on an equally good match, duas & more stay ahead',
      (tester) async {
    await openSearch(tester, 'fa', entries: [
      UidTitleData('A5', '1: Al-Fatihah الفاتحة'),
      UidTitleData('AA47', 'Farewell Prayer of Ramazan'),
    ]);

    expect(
      tester.getTopLeft(find.text('DUAS & MORE · 1')).dy,
      lessThan(tester.getTopLeft(find.text('QURAN · 1')).dy),
    );
  });

  testWidgets('a result says where it lives', (tester) async {
    final originalItems = items;
    addTearDown(() => items = originalItems);
    items = {
      'C~R9': 'Muharram',
      'R9': 'Aamal of Ashura',
      'G4': 'Ziyarat Ashura',
    };
    await openSearch(tester, 'ashura', entries: [
      UidTitleData('G4', 'Ziyarat Ashura'),
      UidTitleData('R9', 'Aamal of Ashura'),
    ]);

    expect(find.text('Ziyarats'), findsOneWidget);
    expect(find.text('Aamaal › Muharram'), findsOneWidget);
  });

  testWidgets('before typing it offers examples, which fill the field',
      (tester) async {
    await openSearch(tester, '');

    expect(find.text('Search'), findsOneWidget);
    expect(find.text('TRY'), findsOneWidget);
    expect(find.text('RECENT'), findsNothing);

    await tester.tap(find.text('Kumayl'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Kumayl'), findsOneWidget);
    expect(find.text('Dua Kumayl', findRichText: true), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('keeps the last three searches, the refined one only',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      SearchPage.recentPrefKey: ['ashura', 'nudba', 'warith'],
    });
    await SP.init();
    await openSearch(tester, 'kum');
    await tester.enterText(find.byType(TextField), 'kumayl');
    await tester.pump(const Duration(seconds: 1));

    expect(SP.prefs.getStringList(SearchPage.recentPrefKey),
        ['kumayl', 'ashura', 'nudba']);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('RECENT'), findsOneWidget);
    expect(find.text('kumayl'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Clear recent searches'));
    await tester.pumpAndSettle();
    expect(find.text('RECENT'), findsNothing);
    expect(SP.prefs.getStringList(SearchPage.recentPrefKey), isNull);
  });

  testWidgets('finding nothing suggests a word and offers a request',
      (tester) async {
    await openSearch(tester, 'dua jameel');

    expect(find.text('Nothing called “dua jameel”'), findsOneWidget);
    expect(
        find.textContaining('like jameel', findRichText: true), findsOneWidget);
    expect(find.text('Still can\'t find it?'), findsOneWidget);
    expect(find.text('Request “dua jameel”'), findsOneWidget);
  });

  testWidgets('Close leaves search', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SearchPage(entries: defaultEntries))),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close search'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsNothing);
  });

  group('a verse reference', () {
    setUp(() => items = {'A6': '2: Al-Baqarah البقرة'});
    tearDown(() => items = {});

    testWidgets('is offered first, as Go to verse', (tester) async {
      await openSearch(tester, 'baqarah 255');

      expect(find.text('GO TO VERSE'), findsOneWidget);
      expect(find.text('Al-Baqarah 2:255'), findsOneWidget);
      expect(find.text('Open verse 255'), findsOneWidget);
      // Found, so not a search that came up empty.
      expect(find.textContaining('Nothing called'), findsNothing);
    });

    testWidgets('is offered in its numeric form too', (tester) async {
      await openSearch(tester, '2:255');

      expect(find.text('Al-Baqarah 2:255'), findsOneWidget);
    });

    testWidgets('does not also list the surah its verse number names',
        (tester) async {
      await openSearch(tester, '2 55', entries: [
        UidTitleData('A6', '2: Al-Baqarah البقرة'),
        UidTitleData('A59', '55: Ar-Rahman الرحمن'),
      ]);

      expect(find.text('Al-Baqarah 2:55'), findsOneWidget);
      expect(find.textContaining('Ar-Rahman', findRichText: true), findsNothing);
      expect(find.textContaining('QURAN'), findsNothing);
    });
  });
}
