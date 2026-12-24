import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/prayer_notifications_page.dart';
import 'package:shia_companion/services/azaan_opt_in_service.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/timezone_database.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    // The fingerprint names the local zone, which is otherwise uninitialised
    // outside the app.
    ensureTimeZoneDatabaseInitialized();
    tz.setLocalLocation(tz.UTC);
    // No coordinates, so setUpNotifications returns before it reaches the
    // notification plugin — these are about preferences, not the scheduler.
    lat = null;
    long = null;
  });

  group('per-prayer preference keys', () {
    test('normalize names, treating Zuhr and Dhuhr as one prayer', () {
      expect(notificationPreferenceKeyForPrayer('Fajr'), 'fajr_notification');
      expect(soundPreferenceKeyForPrayer('Zuhr'), 'dhuhr_notification_sound');
      expect(soundPreferenceKeyForPrayer('Dhuhr'), 'dhuhr_notification_sound');
      expect(
        customAudioPathKeyForPrayer('Zuhr'),
        'dhuhr_notification_sound_custom_path',
      );
      expect(
        customAudioPathKeyForPrayer('Isha'),
        'isha_notification_sound_custom_path',
      );
    });

    test('a prayer follows the app default until it is given a sound',
        () async {
      expect(hasCustomAzaanPreferenceForPrayer('Fajr'), isFalse);
      expect(getAzaanOptionForPrayer('Fajr').id, getSelectedAzaan().id);

      await saveAzaanPreferenceForPrayer('Fajr', 'takbir');
      expect(hasCustomAzaanPreferenceForPrayer('Fajr'), isTrue);
      expect(getAzaanOptionForPrayer('Fajr').id, 'takbir');

      await saveAzaanPreferenceForPrayer('Fajr', 'app_default');
      expect(hasCustomAzaanPreferenceForPrayer('Fajr'), isFalse);
      expect(getAzaanOptionForPrayer('Fajr').id, getSelectedAzaan().id);
    });

    test('silent is selectable per prayer', () async {
      await saveAzaanPreferenceForPrayer('Asr', 'silent');
      expect(getAzaanOptionForPrayer('Asr').id, 'silent');
    });
  });

  group('a notification tap', () {
    NotificationResponse tap(int id, String payload) => NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          id: id,
          payload: payload,
        );

    test('is acted on once, however many times it is reported', () {
      // The plugin's callback, then Home's check on resume, for one tap.
      final first = tap(101, '2026-10-07T05:12:00.000');
      expect(markNotificationTapHandled(first), isTrue);
      expect(markNotificationTapHandled(tap(101, '2026-10-07T05:12:00.000')),
          isFalse);
    });

    test('of the next day\'s notification for that prayer still counts', () {
      expect(markNotificationTapHandled(tap(102, '2026-10-08T05:13:00.000')),
          isTrue);
      expect(markNotificationTapHandled(tap(102, '2026-10-09T05:14:00.000')),
          isTrue);
    });
  });

  group('previewing a sound', () {
    test('always plays the option tapped, not the prayer\'s saved choice',
        () async {
      // Fajr is set to Full Azan, but previewing System Default for it -
      // e.g. from the per-prayer sound picker - must play System Default,
      // not the Full Azan Fajr already has saved. Regression test for a bug
      // where tapping "preview" on any option in the per-prayer picker
      // ignored the tapped option and replayed whatever that prayer was
      // already configured to, which meant previewing a short/silent sound
      // could unexpectedly start the full azan playing.
      await saveAzaanPreferenceForPrayer('Fajr', 'azaan');
      expect(getAzaanOptionForPrayer('Fajr').id, 'azaan');

      expect(
        azaanOptionForPreview(azaanId: 'system_default', prayerName: 'Fajr').id,
        'system_default',
      );
      expect(
        azaanOptionForPreview(azaanId: 'takbir', prayerName: 'Fajr').id,
        'takbir',
      );
    });

    test('falls back to the prayer\'s own sound with no explicit option',
        () async {
      await saveAzaanPreferenceForPrayer('Fajr', 'takbir');
      expect(
        azaanOptionForPreview(prayerName: 'Fajr').id,
        'takbir',
      );
    });

    test('falls back to the app default with neither an option nor a prayer',
        () async {
      expect(
        azaanOptionForPreview().id,
        getSelectedAzaan().id,
      );
    });
  });

  group('per-prayer custom audio', () {
    test('resolves to the file that prayer recorded for itself', () async {
      await saveCustomAudioFilePathForPrayer('Maghrib', '/tmp/my-azan.mp3');
      await saveAzaanPreferenceForPrayer('Maghrib', 'custom');

      expect(getAzaanOptionForPrayer('Maghrib').id, 'custom');
      expect(getCustomAudioFilePathForPrayer('Maghrib'), '/tmp/my-azan.mp3');
    });

    test('two prayers can point at two different files', () async {
      await saveCustomAudioFilePathForPrayer('Fajr', '/tmp/quiet.mp3');
      await saveAzaanPreferenceForPrayer('Fajr', 'custom');
      await saveCustomAudioFilePathForPrayer('Isha', '/tmp/loud.mp3');
      await saveAzaanPreferenceForPrayer('Isha', 'custom');

      expect(getCustomAudioFilePathForPrayer('Fajr'), '/tmp/quiet.mp3');
      expect(getCustomAudioFilePathForPrayer('Isha'), '/tmp/loud.mp3');
    });

    test('falls back to the app default when no file backs the choice',
        () async {
      // 'custom' with nothing recorded has no sound to play, so honouring it
      // would schedule a silent notification the user never asked for.
      await saveAzaanPreferenceForPrayer('Fajr', 'custom');

      expect(getCustomAudioFilePathForPrayer('Fajr'), isNull);
      expect(getAzaanOptionForPrayer('Fajr').id, isNot('custom'));
      expect(getAzaanOptionForPrayer('Fajr').id, getSelectedAzaan().id);
    });

    test('a prayer following the default inherits the global custom file',
        () async {
      await saveCustomAudioFilePath('/tmp/global.mp3');
      await saveAzaanPreference('custom');

      // Asr has no sound of its own, so it uses whatever the default points at.
      expect(getCustomAudioFilePathForPrayer('Asr'), '/tmp/global.mp3');
    });

    test('the custom file is part of the schedule fingerprint', () async {
      await SP.prefs.setBool(notificationPreferenceKeyForPrayer('Fajr'), true);
      await saveCustomAudioFilePathForPrayer('Fajr', '/tmp/first.mp3');
      await saveAzaanPreferenceForPrayer('Fajr', 'custom');
      final before = buildPrayerNotificationScheduleFingerprint(
        scheduleDate: DateTime(2026, 9, 16),
      );

      await saveCustomAudioFilePathForPrayer('Fajr', '/tmp/second.mp3');
      final after = buildPrayerNotificationScheduleFingerprint(
        scheduleDate: DateTime(2026, 9, 16),
      );

      // Swapping the file without swapping the option must still force a
      // rebuild, or the old sound stays scheduled.
      expect(after, isNot(before));
    });
  });

  group('the master switch is reversible', () {
    test('restores the exact set it muted, not the default three', () async {
      // A hand-picked selection: two times the defaults would never include.
      await SP.prefs.setBool(notificationPreferenceKeyForPrayer('Isha'), true);
      await SP.prefs
          .setBool(notificationPreferenceKeyForPrayer('Midnight'), true);
      expect(AzaanOptInService.isEnabled, isTrue);

      await AzaanOptInService.setEnabled(false);
      expect(AzaanOptInService.isEnabled, isFalse);

      await AzaanOptInService.setEnabled(true);

      expect(
          SP.prefs.getBool(notificationPreferenceKeyForPrayer('Isha')), isTrue);
      expect(SP.prefs.getBool(notificationPreferenceKeyForPrayer('Midnight')),
          isTrue);
      // And nothing the user never chose was switched on for them.
      expect(SP.prefs.getBool(notificationPreferenceKeyForPrayer('Fajr')),
          isFalse);
      expect(SP.prefs.getBool(notificationPreferenceKeyForPrayer('Zuhr')),
          isFalse);
    });

    test('falls back to the defaults when there is nothing to restore',
        () async {
      await SP.prefs.setBool(AzaanOptInService.askedKey, true);
      expect(AzaanOptInService.isEnabled, isFalse);

      await AzaanOptInService.setEnabled(true);

      expect(
        AzaanOptInService.allPrayerKeys
            .where((k) => SP.prefs.getBool(k) == true)
            .toSet(),
        AzaanOptInService.defaultEnabledPrayerKeys.toSet(),
      );
    });

    test('per-prayer sounds survive a mute and unmute', () async {
      await SP.prefs.setBool(notificationPreferenceKeyForPrayer('Isha'), true);
      await saveAzaanPreferenceForPrayer('Isha', 'takbir');

      await AzaanOptInService.setEnabled(false);
      await AzaanOptInService.setEnabled(true);

      expect(getAzaanOptionForPrayer('Isha').id, 'takbir');
    });
  });

  group('PrayerNotificationsPage', () {
    Future<void> pumpPage(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: PrayerNotificationsPage()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('lists every time in chronological order, ungrouped',
        (tester) async {
      await pumpPage(tester);

      for (final prayer in kPrayerNotificationList) {
        expect(find.text(prayer), findsOneWidget, reason: prayer);
      }
      // One flat list: the "prayers vs other times" split would have reordered
      // Sunrise, Sunset and Midnight away from where every other screen puts
      // them.
      expect(find.text('Prayers'), findsNothing);
      expect(find.text('Other times'), findsNothing);
    });

    testWidgets('says Azan waits for a city only while there is none',
        (tester) async {
      await pumpPage(tester);
      expect(find.text('Azan starts once you choose a city.'), findsOneWidget);

      lat = 21.4225;
      long = 39.8262;
      addTearDown(() {
        lat = null;
        long = null;
      });
      await tester.pumpWidget(const SizedBox());
      await pumpPage(tester);
      expect(find.text('Azan starts once you choose a city.'), findsNothing);
    });

    testWidgets('can play the azan, beside the sound it plays',
        (tester) async {
      await pumpPage(tester);
      expect(find.text('Play Azan'), findsOneWidget);
    });

    testWidgets('a switch writes immediately, with no Done button',
        (tester) async {
      await pumpPage(tester);

      expect(find.text('Done'), findsNothing);

      // The first row switch is Fajr.
      final switches = find.byType(Switch);
      await tester.tap(switches.at(0));
      await tester.pumpAndSettle();

      expect(
        SP.prefs.getBool(notificationPreferenceKeyForPrayer('Fajr')),
        isTrue,
      );
    });

    testWidgets('heads the times with how many are on', (tester) async {
      await pumpPage(tester);
      expect(find.text('TIMES · 0 ON'), findsOneWidget);

      await tester.tap(find.byType(Switch).at(0));
      await tester.pumpAndSettle();
      expect(find.text('TIMES · 1 ON'), findsOneWidget);
    });

    testWidgets('an on time names its sound, and says when it is its own',
        (tester) async {
      await SP.prefs.setBool(notificationPreferenceKeyForPrayer('Fajr'), true);
      await SP.prefs.setBool(notificationPreferenceKeyForPrayer('Isha'), true);
      await saveAzaanPreferenceForPrayer('Isha', 'takbir');
      await pumpPage(tester);

      expect(find.text(getSelectedAzaan().name), findsWidgets);
      expect(
        find.text('${getAzaanOptionForPrayer('Isha').name} · its own sound'),
        findsOneWidget,
      );
      // The six times left off say so.
      expect(find.text('Off'), findsNWidgets(6));
    });

    testWidgets('an explicit change counts as answering the opt-in question',
        (tester) async {
      expect(AzaanOptInService.hasBeenAsked, isFalse);

      await pumpPage(tester);
      await tester.tap(find.byType(Switch).at(0));
      await tester.pumpAndSettle();

      // So nothing treats someone who has already configured their
      // notifications by hand as never having answered.
      expect(AzaanOptInService.hasBeenAsked, isTrue);
    });
  });
}
