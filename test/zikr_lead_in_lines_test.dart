import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/app_language.dart';
import 'package:shia_companion/pages/zikr/zikr_content_parser.dart';
import 'package:shia_companion/pages/zikr/zikr_content_viewer.dart';
import 'package:shia_companion/services/zikr_translations.dart';

const _verse = 'اَللّٰهُمَّ الْعَنْهُمْ جَمِیْعًا';
const _verseLines = [_verse, 'ALLAAHUMMAL A\'NHUM', 'O Allah, curse them all'];
const _note = 'A note no verse follows.';
final _long = 'Recite this ${'slowly ' * 12}100 times:';

final _content = [
  _note, // 0
  'Then say 100 times:', // 1
  ..._verseLines, // 2-4
  '', // 5
  _long, // 6
  ..._verseLines, // 7-9
  '## Section 2', // 10
  ..._verseLines, // 11-13
  'Then go in Sajdah and say:', // 14
  '', // 15
  ..._verseLines, // 16-18
  'Closing remark.', // 19
].join('\n');

ParsedZikrContent _parse(String content) =>
    ZikrContentParser.parseContent(content, hideHeaderLine: false);

/// The style the text of [line] is drawn in.
TextStyle _styleOf(WidgetTester tester, String line) {
  final text = tester.widget<Text>(find.text(line, findRichText: false));
  return (text.textSpan! as TextSpan).style!;
}

void main() {
  test('only a short line straight above a verse leads into it', () {
    expect(_parse(_content).leadInLines, {1, 14});
  });

  test('a link counts as the text it shows', () {
    final line = 'After [Surah al-Fatihah](A5), recite ${'x' * 44}';
    expect(line.length, greaterThan(ZikrContentParser.maxLeadInLength));
    expect(_parse([line, ..._verseLines].join('\n')).leadInLines, {0});
  });

  test('a translated line leads in where its English does', () {
    final urdu = appLanguageFor('ur')!;
    final parsed = _parse(_content).localizedTo(
      urdu,
      ZikrDocumentTranslation(language: urdu, segments: {1: 'پھر کہیں:'}),
      firstSegment: 0,
    );
    expect(parsed.leadInLines, {1, 14});
  });

  testWidgets('notes follow the text size, and only lead-ins are bolder', (
    tester,
  ) async {
    final size = englishFontSize;
    addTearDown(() => englishFontSize = size);
    englishFontSize = 22;
    showTransliteration = true;
    showTranslation = true;
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZikrContentViewerWidget(
            tabContents: [_content],
            selectedTabIndex: 0,
            onTabChanged: (_) {},
            hasMerits: false,
            onShowMerits: () {},
            onLinkTap: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final line in [_note, 'Then say 100 times:', _long.trim()]) {
      expect(_styleOf(tester, line).fontSize, 22, reason: line);
    }
    expect(_styleOf(tester, 'Then say 100 times:').fontWeight, FontWeight.w600);
    expect(
      _styleOf(tester, 'Then go in Sajdah and say:').fontWeight,
      FontWeight.w600,
    );
    expect(_styleOf(tester, _note).fontWeight, isNull);
    expect(_styleOf(tester, _long.trim()).fontWeight, isNull);
  });
}
