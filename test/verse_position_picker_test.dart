import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/pages/quran/verse_position_picker.dart';
import 'package:shia_companion/utils/quran_index.dart';

void main() {
  VerseKey? chosen;
  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    bool byJuz = false,
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => chosen = await showVersePositionPicker(
              context,
              initial: const VerseKey(2, 142),
              browseByJuz: byJuz,
              describe: (verse) => '$verse',
              confirmVerb: 'Start at',
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a screen reader can choose an ayah', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.text('Surah 2'));
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.bySemanticsLabel('Ayah 142'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('Choose takes a verse typed but not gone to', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '5:3');
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(chosen, const VerseKey(5, 3));

    // What can't be read keeps the picker open and says so.
    await open(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  for (final byJuz in [false, true]) {
    testWidgets('fits a small phone at twice the text size, by '
        '${byJuz ? 'juz' : 'surah'}', (tester) async {
      await open(tester, textScale: 2, byJuz: byJuz);
      expect(tester.takeException(), isNull);
      // And the ayahs inside the one chosen.
      await tester.tap(find.text(byJuz ? 'Juz 2' : 'Surah 2'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
