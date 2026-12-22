import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/zikr/zikr_content_viewer.dart';
import 'package:shia_companion/utils/quran_index.dart';

/// Three ayahs behind a Bismillah, in the triplet shape every surah uses.
String _surahContent({int ayahs = 3}) {
  final lines = <String>['بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ'];
  for (var ayah = 1; ayah <= ayahs; ayah++) {
    lines.add('اَلْحَمْدُ لِلّٰهِ رَبِّ الْعٰلَمِيْنَ ($ayah)');
    lines.add('TRANSLITERATION $ayah');
    lines.add('Translation of ayah $ayah');
  }
  return lines.join('\n');
}

Future<void> _pump(
  WidgetTester tester, {
  required String content,
  int? surahNumber,
  VerseKey? initialVerse,
  ValueChanged<QuranReadingPosition>? onAyahPosition,
  ValueChanged<AyahActionRequest>? onAyahAction,
  AyahIndex? ayahIndex,
  int? bookmarkLineIndex,
  Set<VerseKey> savedVerses = const {},
  Set<VerseKey> notedVerses = const {},
  EdgeInsets listPadding = EdgeInsets.zero,
  ValueNotifier<bool>? chromeVisible,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ZikrContentViewerWidget(
          tabContents: <String>[content],
          selectedTabIndex: 0,
          onTabChanged: (_) {},
          hasMerits: false,
          onShowMerits: () {},
          onLinkTap: (_) async {},
          surahNumber: surahNumber,
          initialVerse: initialVerse,
          ayahIndex: ayahIndex,
          initialBookmarkTabIndex: bookmarkLineIndex == null ? null : 0,
          initialBookmarkLineIndex: bookmarkLineIndex,
          savedVerses: savedVerses,
          notedVerses: notedVerses,
          listPadding: listPadding,
          chromeVisible: chromeVisible,
          onAyahPositionChanged: onAyahPosition,
          onAyahAction: onAyahAction,
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// The opacity the reading list is currently drawn at.
double _listOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .ancestor(of: find.byType(ListView), matching: find.byType(Opacity))
          .first,
    )
    .opacity;

/// Two short surahs stitched together, the way a juz portion arrives.
({String data, AyahIndex index}) _portion() {
  final lines = <String>[];
  final spans = <AyahSpan>[];

  for (final surah in [4, 5]) {
    for (var ayah = 1; ayah <= 6; ayah++) {
      final start = lines.length;
      lines.add('اَلْحَمْدُ لِلّٰهِ ($ayah)');
      lines.add('TRANSLITERATION $surah $ayah');
      lines.add('Translation of $surah:$ayah');
      spans.add(
        AyahSpan(
          surah: surah,
          ayah: ayah,
          start: start,
          end: lines.length,
          startsSurah: ayah == 1 ? surahInfoFor(surah) : null,
        ),
      );
    }
  }

  return (data: lines.join('\n'), index: AyahIndex.fromSpans(spans));
}

/// Drags the reading list until [finder] is actually on screen.
///
/// `scrollUntilVisible` cannot be used here: the viewer nests a ListView inside
/// a PageView, so it finds two scrollables and refuses to choose. Nor is "the
/// finder matches" enough on its own - a ListView builds a little beyond the
/// fold, so a match can still be below the viewport and untappable.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  bool onScreen() {
    if (finder.evaluate().isEmpty) return false;
    final centre = tester.getCenter(finder);
    return centre.dy >= 0 && centre.dy <= tester.view.physicalSize.height;
  }

  for (var attempt = 0; attempt < 20 && !onScreen(); attempt++) {
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
  }
}

/// The Imam Ali (as) watermark behind a verse, found by the asset it draws.
final _aliWatermark = find.byWidgetPredicate((widget) =>
    widget is Image &&
    widget.image is AssetImage &&
    (widget.image as AssetImage).assetName ==
        'assets/images/ali_watermark.png');

/// The Imam al-Mahdi (atfs) watermark, likewise.
final _mahdiWatermark = find.byWidgetPredicate((widget) =>
    widget is Image &&
    widget.image is AssetImage &&
    (widget.image as AssetImage).assetName ==
        'assets/images/mahdi_watermark.png');

void main() {
  group('a juz portion', () {
    setUp(() {
      items = {'A8': '4: An-Nisa النساء', 'A9': '5: Al-Maidah المائدة'};
    });

    tearDown(() => items = {});

    testWidgets('draws no rule of its own above the first surah name',
        (tester) async {
      // A divider here sat with nothing above it at the top of a juz, and
      // stacked under the previous verse's separator at a boundary.
      final portion = _portion();
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
      );

      final heading = find.text('4. An-Nisa');
      expect(heading, findsOneWidget);
      // The heading's own Column is the innermost one around it; the outer
      // ones belong to the block and the list, which do draw separators.
      expect(
        find.descendant(
          of: find.ancestor(of: heading, matching: find.byType(Column)).first,
          matching: find.byType(Divider),
        ),
        findsNothing,
      );
    });

    testWidgets('names each surah where the reading crosses into it',
        (tester) async {
      final portion = _portion();
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
      );

      expect(find.text('4. An-Nisa'), findsOneWidget);
      // The join is below the fold on a phone-sized viewport, so reach it the
      // way a reader would.
      await _scrollTo(tester, find.text('5. Al-Maidah'));
      expect(find.text('5. Al-Maidah'), findsOneWidget);
    });

    testWidgets('draws no separate verse numbers across the boundary',
        (tester) async {
      final portion = _portion();
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
      );

      // The verse's own end marker in the Arabic is its number; a second
      // badge above each verse only duplicated it.
      expect(find.text('Translation of 4:1'), findsOneWidget);
      expect(find.text('1'), findsNothing);

      await _scrollTo(tester, find.text('Translation of 5:1'));
      expect(find.text('1'), findsNothing);
    });

    testWidgets('a tapped verse reports the surah it actually belongs to',
        (tester) async {
      final portion = _portion();
      AyahActionRequest? request;
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
        onAyahAction: (value) => request = value,
      );

      await _scrollTo(tester, find.text('Translation of 5:2'));
      await tester.tap(find.text('Translation of 5:2'));
      await tester.pumpAndSettle();

      expect(request!.verse, const VerseKey(5, 2));
    });

    testWidgets('opens at the right surah, not just the right ayah number',
        (tester) async {
      // Ayah 2 exists in both surahs of this portion. Resuming at 5:2 must
      // land in al-Maidah - carrying only the number would land in an-Nisa.
      final portion = _portion();
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
        initialVerse: const VerseKey(5, 2),
      );

      expect(find.text('Translation of 5:2'), findsOneWidget);
      expect(find.text('Translation of 4:2'), findsNothing);
    });

    testWidgets('the reported reading position changes surah across the join',
        (tester) async {
      final portion = _portion();
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
        onAyahPosition: reports.add,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(reports, isNotEmpty);
      expect(
        reports.last.verse.surah,
        5,
        reason: 'scrolling past the join is reading al-Maidah, not an-Nisa',
      );
    });
  });

  group('saved verses', () {
    setUp(() {
      items = {'A8': '4: An-Nisa النساء', 'A9': '5: Al-Maidah المائدة'};
    });

    tearDown(() => items = {});

    testWidgets('a kept verse is marked as the reader passes it',
        (tester) async {
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        savedVerses: {const VerseKey(1, 2)},
      );

      // One mark, on the one saved verse - not a wash over the block, so a
      // page of saved verses still reads calmly.
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });

    testWidgets('nothing is marked when nothing is kept', (tester) async {
      await _pump(tester, content: _surahContent(), surahNumber: 1);

      expect(find.byIcon(Icons.bookmark), findsNothing);
      expect(find.byIcon(Icons.edit_note), findsNothing);
    });

    testWidgets('a verse with a note is marked, saved or not', (tester) async {
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        savedVerses: {const VerseKey(1, 2)},
        notedVerses: {const VerseKey(1, 2), const VerseKey(1, 3)},
      );

      expect(find.byIcon(Icons.edit_note), findsNWidgets(2));
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });

    testWidgets('several verses of one surah are all marked', (tester) async {
      // The point of a collection: keeping 1:2 does not displace 1:1.
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        savedVerses: {const VerseKey(1, 1), const VerseKey(1, 2)},
      );

      expect(find.byIcon(Icons.bookmark), findsNWidgets(2));
    });

    testWidgets('a verse of another surah is not marked here', (tester) async {
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        savedVerses: {const VerseKey(5, 2)},
      );

      expect(find.byIcon(Icons.bookmark), findsNothing);
    });

    testWidgets('in a juz the right surah is marked', (tester) async {
      // 4:2 and 5:2 share an ayah number, so this only works because saved
      // verses are keyed by surah and ayah together.
      final portion = _portion();
      await _pump(
        tester,
        content: portion.data,
        ayahIndex: portion.index,
        savedVerses: {const VerseKey(4, 2)},
      );

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.text('Translation of 4:2'), findsOneWidget);
    });
  });

  group('Imam Ali (as) watermark', () {
    testWidgets('marks a curated verse and nothing else', (tester) async {
      // Surah 98 (al-Bayyina) has only 8 ayahs, and 98:7 is one of the
      // curated verses - short enough to render whole in a widget test, but
      // still below the fold, so it has to be scrolled to like any other.
      await _pump(
        tester,
        content: _surahContent(ayahs: 8),
        surahNumber: 98,
      );

      await _scrollTo(tester, find.text('Translation of ayah 7'));
      expect(_aliWatermark, findsOneWidget);
      // It is drawn behind the verse, not as a seal in a row above it.
      expect(find.text('علي'), findsNothing);
    });

    testWidgets('an uncurated surah shows no watermark at all', (tester) async {
      await _pump(
        tester,
        content: _surahContent(ayahs: 3),
        surahNumber: 1,
      );

      expect(_aliWatermark, findsNothing);
      expect(_mahdiWatermark, findsNothing);
    });
  });

  group('Imam al-Mahdi (atfs) watermark', () {
    testWidgets('marks a verse in his collection', (tester) async {
      // 81:15 is in the collection; at-Takwir has 29 ayahs.
      await _pump(
        tester,
        content: _surahContent(ayahs: 29),
        surahNumber: 81,
      );

      await _scrollTo(tester, find.text('Translation of ayah 15'));
      expect(_mahdiWatermark, findsOneWidget);
      expect(_aliWatermark, findsNothing);
    });
  });

  group('non-surah zikrs are untouched', () {
    // The whole compatibility guarantee of ayah mode is that it is opt-in.
    // Every other zikr must keep the line-by-line rendering it has always had.
    testWidgets('no surah number means no ayah blocks and no badges',
        (tester) async {
      await _pump(tester, content: _surahContent());

      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsNothing);
      // Each line is still its own item, so the translation lines are separate
      // widgets rather than children of a verse block.
      expect(find.text('Translation of ayah 1'), findsOneWidget);
      // No ayah blocks, but the same paragraph divider ayah mode uses still
      // closes off each triplet - every one but the last, which has nothing
      // left to separate it from. (The Bismillah's own would-be triplet gets
      // no divider: its "translation" member points at ayah 1's
      // transliteration line, and ayah 1's own triplet claims that line for
      // itself right after, so nothing left in the map still points back to
      // the Bismillah's group by the time rendering reads it.)
      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('a verse cannot be tapped when there is no ayah index',
        (tester) async {
      var actions = 0;
      await _pump(
        tester,
        content: _surahContent(),
        onAyahAction: (_) => actions++,
      );

      await tester.tap(find.text('Translation of ayah 1'));
      await tester.pumpAndSettle();

      expect(actions, 0);
    });
  });

  group('ayah mode', () {
    testWidgets('leaves verse numbers to the end markers', (tester) async {
      await _pump(tester, content: _surahContent(), surahNumber: 1);

      for (final ayah in ['1', '2', '3']) {
        expect(find.text(ayah), findsNothing);
      }
      // Four Arabic lines, but only three of them are ayahs.
      expect(find.byType(Divider), findsNWidgets(4));
    });

    testWidgets('a verse and its translation are one item', (tester) async {
      showTransliteration = true;
      addTearDown(() => showTransliteration = false);
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        onAyahAction: (_) {},
      );

      final block = find.ancestor(
        of: find.text('Translation of ayah 2'),
        matching: find.byType(InkWell),
      );
      expect(block, findsOneWidget);
      expect(
        find.descendant(of: block, matching: find.text('TRANSLITERATION 2')),
        findsOneWidget,
      );
    });

    testWidgets('tapping a verse reports it with its text', (tester) async {
      int? tappedAyah;
      String? tappedText;
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        onAyahAction: (request) {
          tappedAyah = request.verse.ayah;
          tappedText = request.text;
        },
      );

      await tester.tap(find.text('Translation of ayah 2'));
      await tester.pumpAndSettle();

      expect(tappedAyah, 2);
      expect(tappedText, contains('Translation of ayah 2'));
      expect(tappedText, contains('(2)'));
    });

    testWidgets('a tapped verse carries where it sits, so it can be bookmarked',
        (tester) async {
      AyahActionRequest? request;
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        onAyahAction: (value) => request = value,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Translation of ayah').first);
      await tester.pumpAndSettle();

      expect(request, isNotNull);
      expect(
        request!.lineIndex,
        greaterThan(0),
        reason: 'a verse scrolled to must report a line past the first',
      );
    });

    testWidgets('the Bismillah offers no verse actions', (tester) async {
      var actions = 0;
      await _pump(
        tester,
        content: _surahContent(),
        surahNumber: 1,
        onAyahAction: (_) => actions++,
      );

      await tester.tap(find.text('بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ'));
      await tester.pumpAndSettle();

      expect(actions, 0, reason: 'the Bismillah is not a numbered verse');
    });
  });

  group('reading position', () {
    testWidgets('a lookup is not reported as reading', (tester) async {
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        initialVerse: const VerseKey(1, 20),
        onAyahPosition: reports.add,
      );

      // Jumping to a linked verse scrolls the list, but nothing here came
      // from the reader's hand, so nothing may claim it did.
      expect(
        reports.every((report) => !report.fromUserScroll),
        isTrue,
        reason: 'a programmatic jump must never look like reading',
      );
    });

    testWidgets('dragging is reported as reading', (tester) async {
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        onAyahPosition: reports.add,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(reports, isNotEmpty);
      expect(reports.last.fromUserScroll, isTrue);
      expect(reports.last.verse.ayah!, greaterThan(1));
    });

    testWidgets('a mouse-wheel or trackpad scroll is reported as reading too',
        (tester) async {
      // Desktop and web readers rarely drag; they turn the wheel or swipe a
      // trackpad, which arrives as a PointerScrollEvent rather than a drag
      // gesture. That must count as reading just as much as a touch drag.
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        onAyahPosition: reports.add,
      );

      final listCentre = tester.getCenter(find.byType(ListView));
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(listCentre));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 600)));
      await tester.pumpAndSettle();

      expect(reports, isNotEmpty);
      expect(reports.last.fromUserScroll, isTrue);
      expect(reports.last.verse.ayah!, greaterThan(1));
    });

    testWidgets('reports how far down the screen the reader can have read',
        (tester) async {
      // Resuming used to land on the verse that had been at the top, sending
      // someone who had read to the bottom of the screen back up it.
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        onAyahPosition: reports.add,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      final report = reports.last;
      final last = report.lastVisibleVerse.ayah!;
      expect(last, greaterThan(report.verse.ayah!));
      final screenBottom = tester.getRect(find.byType(ListView)).bottom;
      expect(
        tester.getRect(find.text('Translation of ayah $last')).bottom,
        lessThanOrEqualTo(screenBottom),
        reason: 'the last verse reported is wholly on screen',
      );
      final next = find.text('Translation of ayah ${last + 1}');
      if (next.evaluate().isNotEmpty) {
        expect(tester.getRect(next).bottom, greaterThan(screenBottom),
            reason: 'the verse the bottom edge cuts has not been read');
      }
    });

    for (final chromeShown in [true, false]) {
      testWidgets(
          'a verse behind the bottom bar has not been read, '
          'with the bars ${chromeShown ? 'showing' : 'hidden'}',
          (tester) async {
        final chromeVisible = ValueNotifier(chromeShown);
        addTearDown(chromeVisible.dispose);
        final reports = <QuranReadingPosition>[];
        await _pump(
          tester,
          content: _surahContent(ayahs: 40),
          surahNumber: 1,
          listPadding: const EdgeInsets.symmetric(vertical: 100),
          chromeVisible: chromeVisible,
          onAyahPosition: reports.add,
        );

        final screenBottom = tester.getRect(find.byType(ListView)).bottom -
            (chromeShown ? 100 : 0);
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();
        // Wherever the edge falls in a verse.
        for (var i = 0; i < 6; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -45));
          await tester.pumpAndSettle();
          final last = reports.last.lastVisibleVerse.ayah!;
          expect(
            tester.getRect(find.text('Translation of ayah $last')).bottom,
            lessThanOrEqualTo(screenBottom),
          );
          if (find.textContaining('(${last + 2})').evaluate().isEmpty) continue;
          expect(
            tester.getRect(find.textContaining('(${last + 2})')).top,
            greaterThan(screenBottom),
            reason: 'every verse clear of the bar counts',
          );
        }

        for (var i = 0; i < 20; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -400));
          await tester.pumpAndSettle();
        }
        expect(reports.last.lastVisibleVerse, const VerseKey(1, 40));
      });
    }

    testWidgets('at the end of the surah every verse has been on screen',
        (tester) async {
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        onAyahPosition: reports.add,
      );

      await _scrollTo(tester, find.text('Translation of ayah 40'));
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -250));
        await tester.pumpAndSettle();
      }

      expect(reports.last.lastVisibleVerse, const VerseKey(1, 40));
    });

    testWidgets('a lookup that turns into reading becomes the position',
        (tester) async {
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        initialVerse: const VerseKey(1, 10),
        onAyahPosition: reports.add,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(reports.last.fromUserScroll, isTrue);
    });

    testWidgets('nothing is reported for a zikr that is not a surah',
        (tester) async {
      final reports = <QuranReadingPosition>[];
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        onAyahPosition: reports.add,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(reports, isEmpty);
    });
  });

  group('opening at a verse', () {
    testWidgets('scrolls to the requested ayah', (tester) async {
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        initialVerse: const VerseKey(1, 25),
      );

      expect(find.text('Translation of ayah 25'), findsOneWidget);
      expect(find.text('Translation of ayah 1'), findsNothing);
    });

    testWidgets('lands on the start of the verse, not partway through it',
        (tester) async {
      // The bug this guards: the loop used to stop as soon as the target was
      // "the top item", which is true of a verse 95% scrolled past - so it
      // settled with only the verse's last line showing.
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        initialVerse: const VerseKey(1, 25),
      );

      final arabic = find.textContaining('(25)');
      expect(arabic, findsOneWidget);

      // Every line of the verse is on screen, in order, starting near the top.
      final arabicTop = tester.getTopLeft(arabic).dy;
      expect(arabicTop, greaterThanOrEqualTo(0));
      expect(arabicTop, lessThan(120), reason: 'the verse starts at the top');
      expect(
        tester.getTopLeft(find.text('Translation of ayah 25')).dy,
        greaterThan(arabicTop),
      );
    });

    testWidgets('is hidden while it lands, and shown once it has',
        (tester) async {
      // The landing takes several frames of jumps through unrelated verses;
      // those must not be seen. But a list left hidden is a blank page, so
      // it has to come back.
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        initialVerse: const VerseKey(1, 25),
        settle: false,
      );
      expect(_listOpacity(tester), 0, reason: 'the first frame is hidden');

      await tester.pumpAndSettle();
      expect(_listOpacity(tester), 1);
      expect(find.text('Translation of ayah 25'), findsOneWidget);
    });

    testWidgets('a bookmark is hidden while it lands, and shown once it has',
        (tester) async {
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        // Ayah 25's Arabic line: the Bismillah, then 24 triplets.
        bookmarkLineIndex: 1 + 24 * 3,
        settle: false,
      );
      expect(_listOpacity(tester), 0, reason: 'the first frame is hidden');

      await tester.pumpAndSettle();
      expect(_listOpacity(tester), 1);
      expect(find.text('Translation of ayah 25'), findsOneWidget);
    });

    testWidgets('is never hidden when no verse is asked for', (tester) async {
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
        settle: false,
      );
      expect(_listOpacity(tester), 1);
    });

    testWidgets('opens at the top when no verse is asked for', (tester) async {
      await _pump(
        tester,
        content: _surahContent(ayahs: 40),
        surahNumber: 1,
      );

      expect(find.text('Translation of ayah 1'), findsOneWidget);
    });
  });
}
