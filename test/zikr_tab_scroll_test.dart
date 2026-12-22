import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/zikr/zikr_content_viewer.dart';

void main() {
  final fontSize = arabicFontSize;
  tearDown(() => arabicFontSize = fontSize);

  String tab(String name) => [
    name,
    for (var i = 1; i <= 60; i++) ...[
      'اَلْحَمْدُ لِلّٰهِ رَبِّ الْعٰلَمِيْنَ',
      'TRANSLITERATION $i',
      '$name line $i',
    ],
  ].join('\n');

  Future<void> pump(WidgetTester tester, {int? bookmarkLine}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZikrContentViewerWidget(
            tabContents: [tab('First'), tab('Second'), tab('Third')],
            selectedTabIndex: 0,
            onTabChanged: (_) {},
            hasMerits: false,
            onShowMerits: () {},
            onLinkTap: (_) async {},
            initialBookmarkTabIndex: bookmarkLine == null ? null : 0,
            initialBookmarkLineIndex: bookmarkLine,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double offset(WidgetTester tester) =>
      tester.widget<ListView>(find.byType(ListView)).controller!.offset;

  Future<void> openTab(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  testWidgets('coming back to a part finds it where it was left', (
    tester,
  ) async {
    await pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final left = offset(tester);
    expect(left, greaterThan(500));

    await openTab(tester, 'Third');
    expect(
      offset(tester),
      0,
      reason: 'a part not opened yet starts at its top',
    );
    await openTab(tester, 'First');
    expect(offset(tester), left);
  });

  testWidgets('a bookmark is landed on once, not on every return', (
    tester,
  ) async {
    await pump(tester, bookmarkLine: 60);
    expect(offset(tester), greaterThan(0));
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();
    final left = offset(tester);

    await openTab(tester, 'Third');
    await openTab(tester, 'First');
    expect(offset(tester), left);
  });

  testWidgets('a part left before the text was resized opens at its top', (
    tester,
  ) async {
    // Its pixel offset is another verse at another size.
    await pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await openTab(tester, 'Third');

    arabicFontSize = fontSize * 2;
    await pump(tester);
    await openTab(tester, 'First');
    expect(offset(tester), 0);
  });
}
