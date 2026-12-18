import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/pages/chapter_page.dart';
import 'package:shia_companion/services/library_audio_service.dart';
import 'package:shia_companion/services/library_service.dart';
import 'package:shia_companion/utils/library_speech.dart';
import 'package:shia_companion/utils/markdown_block_parser.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/reader_content.dart';
import 'package:shia_companion/utils/reader_style.dart';

import 'firebase_test_doubles.dart';
import '../helpers/finders.dart';

/// The reader's side of reading a book aloud: the button that starts it,
/// the paragraph marked as the voice reads it, the pages following the
/// voice, and the way back to it after paging away. The voice's position
/// is set directly - what the player would report - so no audio plays.
void main() {
  const bookSlug = 'a-book';
  const chapterSlug = 'read-aloud';
  const chapterPath = '$bookSlug/$chapterSlug';
  final audio = LibraryAudioService.instance;

  late Directory documentsDir;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    await setUpFirebaseForRenderTests();
    documentsDir = await Directory.systemTemp.createTemp('read_aloud_test');
    PathProviderPlatform.instance = _TempDirPathProvider(documentsDir.path);
    LibraryAudioService.supportedForTesting = true;
    LibraryAudioService.synthesizerFactory = _SilentSynthesizer.new;
  });

  tearDown(() async {
    audio.position.value = null;
    LibraryAudioService.supportedForTesting = null;
    if (documentsDir.existsSync()) await documentsDir.delete(recursive: true);
  });

  Future<int> openReader(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final file = File(
      '${documentsDir.path}/offline_library/$bookSlug/$chapterSlug.md',
    );
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      File('test/fixtures/library_chapters/setext_headings.md')
          .readAsStringSync(),
    );
    await tester.runAsync(
      () => LibraryService.loadChapterMarkdown(chapterPath),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChapterPage(
          chapterPath,
          'A Chapter',
          bookSlug: bookSlug,
          bookTitle: 'A Book',
          chapters: [UidTitleData(chapterSlug, 'A Chapter')],
          chapterIndex: 0,
          initialFontSize: 16,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byType(PageView), findsOneWidget);
    final counter = find.textContaining(RegExp(r'^1 / \d+$'));
    return int.parse(tester.widget<Text>(counter).data!.split('/').last.trim());
  }

  int? highlighted(WidgetTester tester) {
    final views = tester
        .widgetList<ReaderBlockView>(find.byType(ReaderBlockView))
        .where((v) => v.highlighted)
        .toList();
    return views.isEmpty ? null : views.length;
  }

  /// The chip back to the voice is always built, faded out while hidden.
  bool chipShown(WidgetTester tester) =>
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text("Back to where it's reading"),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity ==
      1;

  testWidgets('offers Listen in the reader\'s top bar', (tester) async {
    await openReader(tester);
    expect(findTooltip('Listen'), findsOneWidget);
  });

  testWidgets('marks the paragraph read aloud and follows it page to page', (
    tester,
  ) async {
    final pages = await openReader(tester);
    expect(pages, greaterThan(2));
    expect(highlighted(tester), isNull);

    // The voice reaches a paragraph a few pages in.
    final blocks = MarkdownBlockParser.parse(
      File('test/fixtures/library_chapters/setext_headings.md')
          .readAsStringSync(),
    );
    final target = (blocks.length * 0.6).floor();
    audio.position.value = const LibraryListeningPosition(
      bookSlug: bookSlug,
      chapterIndex: 0,
      blockIndex: 0,
    );
    await tester.pumpAndSettle();
    expect(highlighted(tester), 1, reason: 'the first paragraph is marked');

    audio.position.value = LibraryListeningPosition(
      bookSlug: bookSlug,
      chapterIndex: 0,
      blockIndex: target,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'^1 / ')),
      findsNothing,
      reason: 'the page turned to where the voice is',
    );
    expect(highlighted(tester), 1);
    expect(chipShown(tester), isFalse);

    // Paging away stops the pages following, and offers the way back.
    for (var i = 0; i < 2; i++) {
      await tester.tap(findTooltip('Previous page'));
      await tester.pumpAndSettle();
    }
    expect(chipShown(tester), isTrue);

    await tester.tap(find.text("Back to where it's reading"));
    await tester.pumpAndSettle();
    expect(highlighted(tester), 1);
    expect(chipShown(tester), isFalse);
  });

  testWidgets('marking a paragraph does not move the text', (tester) async {
    final block = MarkdownBlockParser.parse(
      'A paragraph of text that wraps '
      'over more than one line in the column it is given.',
    ).single;
    Future<Size> sizeOf({required bool highlighted}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Center(
              child: SizedBox(
                width: 240,
                child: ReaderBlockView(
                  block: block,
                  styleSheet: readerStyleSheet(context, fontSize: 18),
                  highlighted: highlighted,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(ReaderBlockView));
    }

    expect(await sizeOf(highlighted: true), await sizeOf(highlighted: false));
  });
}

class _SilentSynthesizer implements SpeechSynthesizer {
  @override
  String get fileExtension => 'wav';

  @override
  Future<Set<SpeechLanguage>> prepare() async => {SpeechLanguage.english};

  @override
  Future<bool> synthesize(
    String text,
    SpeechLanguage language,
    String path,
  ) async => false;
}

class _TempDirPathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _TempDirPathProvider(this.path);

  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationSupportPath() async => path;

  @override
  Future<String?> getTemporaryPath() async => path;
}
