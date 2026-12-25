import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/services/content_request_service.dart';
import 'package:shia_companion/services/zikr_translations.dart';
import 'package:shia_companion/utils/content_search.dart';
import 'package:shia_companion/widgets/choice_sheet.dart';
import 'package:shia_companion/widgets/content_request_dialog.dart';

/// The request form offering what the app already has, over the real corpus
/// and library.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final index = json.decode(
    File('assets/zikr.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final books =
      json.decode(File('assets/books.json').readAsStringSync()) as List;
  final SearchableContent content = (
    entries: [
      for (final MapEntry(:key, :value) in index.entries)
        UidTitleData(key, (value as Map)['title'] as String? ?? ''),
      for (final book in books.cast<Map>())
        UidTitleData(
          'B${book['id']}',
          book['title'] as String,
          author: book['author'] as String?,
        ),
    ],
    libraryUids: {for (final book in books.cast<Map>()) 'B${book['id']}'},
  );

  setUpAll(() => ZikrTranslations.instance.loadSearchTitles(rootBundle));
  tearDownAll(ZikrTranslations.instance.debugReset);

  List<String?> uids(String title) => [
    for (final match in requestMatches(content, title)) match.entry?.uid,
  ];

  // Each was sent as a request for something the app had all along.
  for (final (title, uid) in [
    ('surah Yaseen', 'A40'),
    ('دعاء كميل', 'E31'),
    ('Dua e tawasul', 'E24'),
    ('sanamaiqoraish', 'E37'),
    ('Tahajjud', 'F2'),
    ('ziyara e ashura', 'G4'),
  ]) {
    test('"$title" offers $uid', () => expect(uids(title), contains(uid)));
  }

  test('a feature is offered too, but never the request form itself', () {
    final azan = requestMatches(content, 'azan');
    expect(azan.first.destination?.id, 'play_azan');
    expect(
      requestMatches(content, 'request dua').map((m) => m.destination?.id),
      isNot(contains('request_content')),
    );
  });

  test('asking to change the azan sound leads to its settings', () {
    for (final title in ['change sound of azan', 'change sound azan']) {
      expect(
        requestMatches(content, title).first.destination?.id,
        'play_azan',
        reason: title,
      );
    }
  });

  test('the kind being asked for comes first', () {
    expect(uids('kumayl').first, 'E31');
    final book = requestMatches(
      content,
      'kumayl',
      type: ContentRequestType.book,
    ).first;
    expect(content.libraryUids, contains(book.entry?.uid));
  });

  test('never more than three, and nothing for one or two letters', () {
    expect(requestMatches(content, 'dua'), hasLength(maxRequestMatches));
    expect(requestMatches(content, 'du '), isEmpty);
    expect(requestMatches(content, ''), isEmpty);
  });

  test('nothing the app lacks is claimed', () {
    expect(requestMatches(content, 'zzqxv'), isEmpty);
  });

  group('the form', () {
    Future<List<ContentRequestResult?>> open(
      WidgetTester tester, {
      String initialTitle = '',
      SearchableContent? content,
    }) async {
      final closed = <ContentRequestResult?>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => closed.add(
                await showRevampSheet<ContentRequestResult>(
                  context,
                  title: 'Request',
                  builder: (_) => ContentRequestForm(
                    initialTitle: initialTitle,
                    content: content,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return closed;
    }

    testWidgets('tapping a suggestion closes the form with it', (tester) async {
      final closed = await open(tester, content: content);
      expect(find.text('IS IT ONE OF THESE?'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'kumayl');
      await tester.pump(const Duration(milliseconds: 300)); // The pause.
      await tester.pumpAndSettle();
      expect(find.text('IS IT ONE OF THESE?'), findsOneWidget);

      await tester.tap(find.text('Dua Kumayl', findRichText: true).first);
      await tester.pumpAndSettle();
      expect(closed.single, isA<ContentRequestMatch>());
      expect((closed.single! as ContentRequestMatch).entry?.uid, 'E31');
    });

    testWidgets('a request can still be sent past the suggestions', (
      tester,
    ) async {
      final closed = await open(
        tester,
        content: content,
        initialTitle: 'kumayl commentary',
      );
      await tester.ensureVisible(find.text('Send'));
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(
        (closed.single! as ContentRequestDraft).title,
        'kumayl commentary',
      );
    });

    testWidgets('works without anything to look through', (tester) async {
      await open(tester, initialTitle: 'kumayl');
      expect(find.text('IS IT ONE OF THESE?'), findsNothing);
      expect(find.text('Send'), findsOneWidget);
    });

    testWidgets('fits a small phone at the largest text size', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, content: content, initialTitle: 'ziyarat');
      expect(tester.takeException(), isNull);
    });
  });
}
