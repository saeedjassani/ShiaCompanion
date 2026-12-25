import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/zikr/zikr_content_viewer.dart';

const _verseLines = [
  'اَللّٰهُمَّ الْعَنْهُمْ جَمِیْعًا',
  'ALLAAHUMMAL A\'NHUM',
  'O Allah, curse them all',
];

void main() {
  testWidgets('instructions and notes follow the translation text size', (
    tester,
  ) async {
    final size = englishFontSize;
    addTearDown(() => englishFontSize = size);
    englishFontSize = 22;
    showTransliteration = true;
    showTranslation = true;

    // Two notes in a row share one block; the last stands alone.
    const notes = ['A note.', 'Then say 100 times:', 'Closing remark.'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZikrContentViewerWidget(
            tabContents: [
              [notes[0], notes[1], ..._verseLines, notes[2]].join('\n'),
            ],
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

    for (final note in notes) {
      final text = tester.widget<Text>(find.text(note));
      final style = (text.textSpan! as TextSpan).style!;
      expect(style.fontSize, 22, reason: note);
      expect(style.fontWeight, isNull, reason: note);
    }
  });
}
