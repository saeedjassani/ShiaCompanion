import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/pages/chapter_list_page.dart';
import 'package:shia_companion/pages/library_page.dart';
import 'package:shia_companion/services/library_progress_store.dart';
import 'package:shia_companion/services/library_service.dart';
import 'package:shia_companion/utils/library_authors.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/zikr_list_row.dart';

import 'ui/firebase_test_doubles.dart';

void main() {
  setUpAll(setUpFirebaseForRenderTests);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
  });

  LibraryProgress progress({int chapterIndex = 3}) => LibraryProgress(
        bookSlug: 'man-and-his-destiny',
        bookTitle: 'Man and His Destiny',
        chapterSlug: 'part-2',
        chapterTitle: 'Part 2: Evil Effects',
        chapterIndex: chapterIndex,
        pageIndex: 3,
        pageCount: 9,
        // A different number from the page, so a test that shows the block
        // where a page belongs fails.
        blockIndex: 41,
        fontSize: 18,
        updatedAt: DateTime(2026, 10, 1),
      );

  Future<void> pumpPushed(WidgetTester tester, Widget page) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
        MaterialApp(navigatorKey: navigator, home: const Scaffold()));
    navigator.currentState!.push(MaterialPageRoute(builder: (_) => page));
    await tester.pumpAndSettle();
  }

  group('LibraryPage', () {
    testWidgets('counts the books and lists them with their authors',
        (tester) async {
      final books = await tester.runAsync(LibraryService.loadBooks);
      await pumpPushed(tester, LibraryPage());

      expect(find.textContaining(' books'), findsOneWidget);
      expect(find.text('ALL BOOKS'), findsOneWidget);
      expect(find.text('Request a book'), findsOneWidget);
      final withAuthor = books!.firstWhere((book) => book.author != null);
      await tester.enterText(find.byType(TextField), withAuthor.title);
      await tester.pumpAndSettle();
      expect(find.text(withAuthor.author!), findsWidgets);
    });

    testWidgets('finds a book by its author', (tester) async {
      final books = await tester.runAsync(LibraryService.loadBooks);
      final author = books!.firstWhere((book) => book.author != null).author!;
      await pumpPushed(tester, LibraryPage());

      await tester.enterText(find.byType(TextField), author);
      await tester.pumpAndSettle();

      expect(find.byType(ZikrListRow), findsWidgets);
      for (final row
          in tester.widgetList<ZikrListRow>(find.byType(ZikrListRow))) {
        expect(row.subtitle, contains(author));
      }
    });

    testWidgets('an author link lists that author alone, under their name',
        (tester) async {
      final books = (await tester.runAsync(LibraryService.loadBooks))!;
      final slug = libraryAuthorSlug('Ayatullah Murtadha Mutahhari')!;
      final theirs = books
          .where((book) => libraryAuthorSlug(book.author) == slug)
          .toList();
      expect(theirs.length, greaterThan(3));
      final name = libraryAuthorName(slug, theirs.map((b) => b.author))!;

      await pumpPushed(tester, LibraryPage(authorSlug: slug));

      expect(find.text(name.toUpperCase()), findsOneWidget);
      expect(find.text('ALL BOOKS'), findsNothing);
      final rows = tester.widgetList<ZikrListRow>(find.byType(ZikrListRow));
      expect(rows, isNotEmpty);
      for (final row in rows) {
        expect(libraryAuthorSlug(row.subtitle), slug);
      }

      // "All books" goes back to the whole library.
      await tester.tap(find.text('All books'));
      await tester.pumpAndSettle();
      expect(find.text('ALL BOOKS'), findsOneWidget);
      expect(find.text('Request a book'), findsOneWidget);
    });

    testWidgets('an author link no book has opens the whole library',
        (tester) async {
      await pumpPushed(tester, LibraryPage(authorSlug: 'nobody-at-all'));
      expect(find.text('ALL BOOKS'), findsOneWidget);
    });

    testWidgets('offers a request when nothing matches', (tester) async {
      await pumpPushed(tester, LibraryPage());

      await tester.enterText(find.byType(TextField), 'zzqqxx');
      await tester.pumpAndSettle();

      expect(find.byType(ZikrListRow), findsNothing);
      expect(find.text('Nothing called “zzqqxx” here'), findsOneWidget);
      expect(find.text('Request a book'), findsNWidgets(2));
    });

    testWidgets('shows where the reader left off, and forgets it on ×',
        (tester) async {
      await LibraryProgressStore.instance.save(progress());
      await pumpPushed(tester, LibraryPage());

      expect(find.text('Continue reading'), findsOneWidget);
      expect(find.text('Man and His Destiny'), findsOneWidget);
      expect(find.text('Part 2: Evil Effects · page 4 of 9'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(
          'Remove Man and His Destiny from Continue reading'));
      await tester.pumpAndSettle();

      expect(find.text('Continue reading'), findsNothing);
      expect(LibraryProgressStore.instance.readAll(), isEmpty);
    });

    testWidgets('an entry saved before pages were stored shows no page',
        (tester) async {
      // Version 1 kept the block under `pageIndex`; showing it as a page
      // gave "page 42 of 9".
      await SP.prefs.setString(
        'library_recent_reads_v1',
        jsonEncode([
          {
            'version': 1,
            'bookSlug': 'man-and-his-destiny',
            'bookTitle': 'Man and His Destiny',
            'chapterSlug': 'part-2',
            'chapterTitle': 'Part 2: Evil Effects',
            'chapterIndex': 3,
            'pageIndex': 41,
            'pageCount': 9,
            'fontSize': 18,
            'updatedAt': '2026-10-01T00:00:00.000Z',
          }
        ]),
      );
      await pumpPushed(tester, LibraryPage());

      expect(find.text('Part 2: Evil Effects'), findsOneWidget);
      expect(find.textContaining('page'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });

  group('LibraryProgress', () {
    test('keeps the page and the block apart', () {
      final read = LibraryProgress.fromJson(progress().toJson());
      expect(read.pageIndex, 3);
      expect(read.pageCount, 9);
      expect(read.blockIndex, 41);
      expect(read.hasPage, isTrue);
      expect(read.displayPage, 4);
    });

    test('reads a version 1 entry as a block with no page', () {
      final read = LibraryProgress.fromJson({
        'version': 1,
        'bookSlug': 'b',
        'chapterSlug': 'c',
        'pageIndex': 41,
        'pageCount': 9,
      });
      expect(read.blockIndex, 41);
      expect(read.hasPage, isFalse);
    });
  });

  group('ChapterListPage', () {
    final chapters = [
      UidTitleData('biography', 'Short Biography of the Author'),
      UidTitleData('prologue', 'Prologue'),
      UidTitleData('part-1', 'Part 1: Fate and Destiny'),
      UidTitleData('part-2', 'Part 2: Evil Effects'),
      UidTitleData('part-3', 'Part 3: Onslaught'),
    ];

    setUp(() =>
        LibraryService.seedChaptersForTesting('man-and-his-destiny', chapters));

    testWidgets('a book not yet started offers to start it', (tester) async {
      await pumpPushed(tester,
          const ChapterListPage('man-and-his-destiny', 'Man and His Destiny'));

      expect(find.text('Start reading'), findsOneWidget);
      expect(find.text('Save for offline'), findsOneWidget);
      expect(find.text('CHAPTERS'), findsOneWidget);
      expect(find.textContaining('5 chapters'), findsOneWidget);
      expect(find.textContaining('Reading ·'), findsNothing);
    });

    testWidgets('a started book continues where the reader left off',
        (tester) async {
      await LibraryProgressStore.instance.save(progress());
      await pumpPushed(tester,
          const ChapterListPage('man-and-his-destiny', 'Man and His Destiny'));

      expect(find.text('Continue · chapter 4, page 4'), findsOneWidget);
      expect(find.text('Reading · page 4 of 9'), findsOneWidget);
    });

    testWidgets('finds the current chapter by slug if chapters moved',
        (tester) async {
      await LibraryProgressStore.instance.save(progress(chapterIndex: 0));
      await pumpPushed(tester,
          const ChapterListPage('man-and-his-destiny', 'Man and His Destiny'));

      expect(find.text('Continue · chapter 4, page 4'), findsOneWidget);
    });

    testWidgets('a progress entry with no page leaves the page out',
        (tester) async {
      await LibraryProgressStore.instance.save(LibraryProgress.fromJson({
        ...progress().toJson()..remove('blockIndex'),
        'version': 1,
      }));
      await pumpPushed(tester,
          const ChapterListPage('man-and-his-destiny', 'Man and His Destiny'));

      expect(find.text('Continue reading'), findsOneWidget);
      expect(find.textContaining('page'), findsNothing);
    });
  });
}
