import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shia_companion/pages/admin/manage_admins_page.dart';

import 'helpers/finders.dart';

/// The "Add admin" picker. Firebase isn't running here, so a search answers
/// "Sign in first." at once - enough to check the dialog's own behaviour.
void main() {
  // The list's loading spinner never stops without Firestore, so pump a
  // fixed time rather than pumpAndSettle.
  Future<void> settle(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 1));

  Future<void> openPicker(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ManageAdminsPage()));
    await tester.tap(find.text('Add admin'));
    await tester.pump();
    await settle(tester);
  }

  testWidgets('a short query sends no search', (tester) async {
    await openPicker(tester);
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Sign in first.'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Add'), findsNothing);
  });

  testWidgets('part of a name searches after a pause', (tester) async {
    await openPicker(tester);
    await tester.enterText(find.byType(TextField), 'dad');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Sign in first.'), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('Sign in first.'), findsOneWidget);
  });

  testWidgets('a whole email can still be added directly', (tester) async {
    await openPicker(tester);
    await tester.enterText(find.byType(TextField), 'dad@example.com');
    await tester.pump(const Duration(seconds: 1));
    expect(find.widgetWithText(FilledButton, 'Add'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    await settle(tester);
    // The dialog closed and handed the email to the grant, which answers
    // "Sign in first." here.
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Sign in first.'), findsOneWidget);
    expect(findTooltip('Find existing admins'), findsOneWidget);
  });
}
