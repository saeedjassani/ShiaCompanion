import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/services/library_service.dart';

/// The library's chapters come from GitHub. A connection that stalls rather
/// than fails must end in the reader's error and Retry, not a spinner that
/// stays up for as long as the platform takes to give up.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;

  setUp(() {
    // An empty documents directory: no book is saved for offline reading.
    documents = Directory.systemTemp.createTempSync('library_test');
    addTearDown(() => documents.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => documents.path,
        );
  });

  tearDown(() {
    LibraryService.requestTimeout = const Duration(seconds: 20);
  });

  test('a chapter that never arrives fails instead of loading forever', () {
    LibraryService.requestTimeout = const Duration(milliseconds: 50);
    final stalled = MockClient((_) => Completer<http.Response>().future);

    return http.runWithClient(() async {
      await expectLater(
        LibraryService.loadChapterMarkdown('a-book/stalled-chapter'),
        throwsA(isA<LibraryLoadException>()),
      );
    }, () => stalled);
  });

  test('a book whose chapter list never arrives fails too', () {
    LibraryService.requestTimeout = const Duration(milliseconds: 50);
    final stalled = MockClient((_) => Completer<http.Response>().future);

    return http.runWithClient(() async {
      await expectLater(
        LibraryService.loadChapters('a-stalled-book'),
        throwsA(isA<LibraryLoadException>()),
      );
    }, () => stalled);
  });

  test('opening a chapter being prefetched waits for that request', () {
    var requests = 0;
    final answer = Completer<http.Response>();
    final client = MockClient((_) {
      requests++;
      return answer.future;
    });

    return http.runWithClient(() async {
      final prefetch = LibraryService.prefetchChapterMarkdown('a-book/next');
      // Past the offline-copy lookup, so the prefetch's request is out.
      for (var i = 0; requests == 0 && i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(requests, 1);
      final open = LibraryService.loadChapterMarkdown('a-book/next');
      // And the second load past that lookup too, before the answer lands.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      answer.complete(http.Response('# Next', 200));

      expect(await open, '# Next');
      await prefetch;
      expect(requests, 1);
    }, () => client);
  });

  group('saving a book for offline', () {
    List<String> savedDirs() => [
      for (final entry in Directory(
        '${documents.path}/offline_library',
      ).listSync())
        entry.path.split('/').last,
    ];

    void seedBook(String slug) => LibraryService.seedChaptersForTesting(slug, [
      UidTitleData('one', 'One'),
      UidTitleData('two', 'Two'),
    ]);

    test('keeps the chapter list and every chapter', () {
      seedBook('whole-book');
      return http.runWithClient(
        () async {
          await LibraryService.saveBookForOffline('whole-book', 'Whole');

          expect(await LibraryService.isBookSaved('whole-book'), isTrue);
          expect(
            (await LibraryService.loadSavedChapters('whole-book'))
                .map((chapter) => chapter.uid),
            ['one', 'two'],
          );
          expect(
            await LibraryService.loadSavedChapterMarkdown('whole-book', 'two'),
            contains('two.md'),
          );
          expect(savedDirs(), ['whole-book']);

          await LibraryService.removeSavedBook('whole-book');
          expect(await LibraryService.isBookSaved('whole-book'), isFalse);
        },
        () =>
            MockClient((request) async => http.Response('${request.url}', 200)),
      );
    });

    test('one dropped request does not lose the book', () {
      seedBook('bumpy-book');
      var dropped = false;
      return http.runWithClient(
        () async {
          await LibraryService.saveBookForOffline('bumpy-book', 'Bumpy');
          expect(dropped, isTrue);
          expect(await LibraryService.isBookSaved('bumpy-book'), isTrue);
          await LibraryService.removeSavedBook('bumpy-book');
        },
        () => MockClient((request) async {
          if (!dropped && request.url.path.endsWith('two.md')) {
            dropped = true;
            return http.Response('', 500);
          }
          return http.Response('text', 200);
        }),
      );
    });

    test('a download that fails part-way leaves nothing saved', () {
      seedBook('broken-book');
      return http.runWithClient(
        () async {
          await expectLater(
            LibraryService.saveBookForOffline('broken-book', 'Broken'),
            throwsA(isA<LibraryLoadException>()),
          );
          expect(await LibraryService.isBookSaved('broken-book'), isFalse);
          expect(savedDirs(), isEmpty);
        },
        () => MockClient(
          (request) async => request.url.path.endsWith('two.md')
              ? http.Response('', 500)
              : http.Response('text', 200),
        ),
      );
    });

    test('a copy an earlier version left half-done is not saved, and saving '
        'again completes it', () {
      seedBook('half-book');
      final bookDir = Directory('${documents.path}/offline_library/half-book')
        ..createSync(recursive: true);
      File('${bookDir.path}/manifest.json').writeAsStringSync(
        jsonEncode({
          'bookSlug': 'half-book',
          'title': 'Half',
          'chapters': [
            {'slug': 'one', 'title': 'One'},
            {'slug': 'two', 'title': 'Two'},
          ],
        }),
      );
      // Cut short as the app was closed.
      File('${bookDir.path}/one.md').writeAsStringSync('te');

      return http.runWithClient(() async {
        expect(await LibraryService.isBookSaved('half-book'), isFalse);

        await LibraryService.saveBookForOffline('half-book', 'Half');
        expect(await LibraryService.isBookSaved('half-book'), isTrue);
        expect(
          await LibraryService.loadSavedChapterMarkdown('half-book', 'one'),
          'text',
        );
      }, () => MockClient((_) async => http.Response('text', 200)));
    });

    test('a book whose chapter list is empty is not said to be saved', () {
      LibraryService.seedChaptersForTesting('empty-book', []);
      return expectLater(
        LibraryService.saveBookForOffline('empty-book', 'Empty'),
        throwsA(isA<LibraryLoadException>()),
      );
    });

    test('saving from two pages at once downloads the book once', () {
      seedBook('twice-book');
      var requests = 0;
      return http.runWithClient(
        () async {
          await Future.wait([
            LibraryService.saveBookForOffline('twice-book', 'Twice'),
            LibraryService.saveBookForOffline('twice-book', 'Twice'),
          ]);
          expect(await LibraryService.isBookSaved('twice-book'), isTrue);
          expect(requests, 2);
        },
        () => MockClient((_) async {
          requests++;
          return http.Response('text', 200);
        }),
      );
    });
  });
}
