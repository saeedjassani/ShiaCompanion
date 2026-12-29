import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/models/zikr_reminder.dart';
import 'package:shia_companion/pages/zikr_reminder_form_page.dart';
import 'package:shia_companion/pages/zikr_reminders_page.dart';
import 'package:shia_companion/services/zikr_reminder_service.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/zikr_occasions.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    await ZikrReminderService.instance.clearAll();
    items = {'Z1': 'Dua Tawassul', 'Z2': 'Dua Kumail'};
  });

  tearDown(() => items = {});

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ZikrRemindersPage()));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state with no reminders', (tester) async {
    await pump(tester);

    expect(find.text('No reminders yet'), findsOneWidget);
  });

  testWidgets('Urdu names the days, not the English letters', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ur'),
        // As main.dart: before Flutter 3.50.2 the generated list had no
        // material_ui strings in it.
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ZikrReminderFormPage(),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = lookupAppLocalizations(const Locale('ur'));
    expect(find.text('W'), findsNothing);
    expect(find.text(l10n.weekdayShortWed), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adding a reminder shows it in the list', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Add a reminder'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Dua Tawassul');
    await tester.tap(find.bySemanticsLabel('Tuesday'));
    await tester.pumpAndSettle();
    // What it will do, in words, above the button.
    expect(find.text('Tuesdays, at 9:00 pm'), findsOneWidget);

    await tester.tap(find.text('Add reminder'));
    await tester.pumpAndSettle();

    expect(find.text('No reminders yet'), findsNothing);
    expect(find.text('Dua Tawassul'), findsOneWidget);
    expect(find.textContaining('Tue'), findsOneWidget);
    expect(ZikrReminderService.instance.reminders, hasLength(1));
  });

  group('the days a new reminder starts on', () {
    tearDown(() => itemMetadata = {});

    Future<void> openForm(WidgetTester tester, {String? uid}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ZikrReminderFormPage(
            initialZikrUid: uid,
            initialTitle: 'Dua Kumail',
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('every day, so it can be saved as it opens', (tester) async {
      await openForm(tester);
      expect(find.text('Every day, at 9:00 pm'), findsOneWidget);

      await tester.tap(find.text('Add reminder'));
      await tester.pumpAndSettle();
      expect(
        ZikrReminderService.instance.reminders.single.daysOfWeek,
        hasLength(7),
      );
    });

    testWidgets('a first tap picks only that day, and says so',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await openForm(tester);
      await tester.tap(find.bySemanticsLabel('Friday'));
      await tester.pumpAndSettle();
      // Read out as it changes: six days were cleared unseen.
      expect(
        tester.getSemantics(find.text('Fridays, at 9:00 pm')),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });

    testWidgets('the zikr\'s own day, and tapping another adds it',
        (tester) async {
      itemMetadata = {
        'Z2': {
          'day': ['N08-15', '*-*-4'],
        },
      };
      await openForm(tester, uid: 'Z2');
      expect(find.text('Thursdays, at 9:00 pm'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Friday'));
      await tester.tap(find.text('Add reminder'));
      await tester.pumpAndSettle();
      expect(ZikrReminderService.instance.reminders.single.daysOfWeek, {
        DateTime.thursday,
        DateTime.friday,
      });
    });

    testWidgets('once Every day is chosen, a tap leaves a day out',
        (tester) async {
      await openForm(tester);
      await tester.tap(find.text('Every day'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Friday'));
      await tester.tap(find.text('Add reminder'));
      await tester.pumpAndSettle();
      final days = ZikrReminderService.instance.reminders.single.daysOfWeek;
      expect(days, hasLength(6));
      expect(days, isNot(contains(DateTime.friday)));
    });
  });

  test('reminderWeekdaysFor reads the day patterns', () {
    const everyDay = {1, 2, 3, 4, 5, 6, 7};
    expect(reminderWeekdaysFor(['*-*-0']), {DateTime.sunday});
    // The night leading into Friday is Thursday's.
    expect(reminderWeekdaysFor(['N*-*-5']), {DateTime.thursday});
    expect(reminderWeekdaysFor(['N*-*-0']), {DateTime.saturday});
    expect(reminderWeekdaysFor(['10-01', '*-*-5']), {DateTime.friday});
    expect(reminderWeekdaysFor(['*-*', '*-*-5']), everyDay);
    expect(reminderWeekdaysFor(['07-*']), everyDay);
    expect(reminderWeekdaysFor([]), everyDay);
  });

  testWidgets('toggling the switch updates the stored reminder',
      (tester) async {
    await ZikrReminderService.instance.addReminder(
      title: 'Dua Tawassul',
      daysOfWeek: {DateTime.tuesday},
      mode: ZikrReminderTimeMode.fixedTime,
      hour: 21,
      minute: 0,
    );

    await pump(tester);
    expect(ZikrReminderService.instance.reminders.single.enabled, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(ZikrReminderService.instance.reminders.single.enabled, isFalse);
  });

  testWidgets('deleting a reminder removes it after confirmation',
      (tester) async {
    await ZikrReminderService.instance.addReminder(
      title: 'Dua Tawassul',
      daysOfWeek: {DateTime.tuesday},
      mode: ZikrReminderTimeMode.fixedTime,
      hour: 21,
      minute: 0,
    );

    await pump(tester);
    expect(find.text('Dua Tawassul'), findsOneWidget);

    // Removing is on the reminder's own page.
    await tester.tap(find.text('Dua Tawassul'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Remove reminder'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Remove reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Dua Tawassul'), findsNothing);
    expect(ZikrReminderService.instance.reminders, isEmpty);
  });

  testWidgets('picking a zikr from the library prefills the title',
      (tester) async {
    await pump(tester);

    await tester.tap(find.text('Add a reminder'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose from the zikr library'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dua Kumail'));
    await tester.pumpAndSettle();

    final titleField = tester.widget<TextField>(find.byType(TextField).first);
    expect(titleField.controller?.text, 'Dua Kumail');
  });

  group('byId', () {
    test('finds a reminder created earlier by its id', () async {
      final reminder = await ZikrReminderService.instance.addReminder(
        title: 'Dua Tawassul',
        zikrUid: 'Z1',
        daysOfWeek: {DateTime.tuesday},
        mode: ZikrReminderTimeMode.fixedTime,
        hour: 21,
        minute: 0,
      );

      final found = await ZikrReminderService.instance.byId(reminder.id);

      expect(found, isNotNull);
      expect(found!.id, reminder.id);
      expect(found.zikrUid, 'Z1');
    });

    test('returns null for an id that was never created or was deleted',
        () async {
      expect(await ZikrReminderService.instance.byId('nope'), isNull);

      final reminder = await ZikrReminderService.instance.addReminder(
        title: 'Dua Kumail',
        daysOfWeek: {DateTime.thursday},
        mode: ZikrReminderTimeMode.fixedTime,
      );
      await ZikrReminderService.instance.deleteReminder(reminder.id);

      expect(await ZikrReminderService.instance.byId(reminder.id), isNull);
    });
  });
}
