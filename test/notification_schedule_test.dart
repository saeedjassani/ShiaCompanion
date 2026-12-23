import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/zikr_reminder.dart';
import 'package:shia_companion/services/home_screen_widget_service.dart';
import 'package:shia_companion/services/schedule_refresh_service.dart';
import 'package:shia_companion/utils/night_window.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/widget_prayer_time_selection.dart';
import 'package:shia_companion/utils/zikr_reminder_scheduling.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;


void main() {
  tzdata.initializeTimeZones();
  final newYork = tz.getLocation('America/New_York');
  const dearborn = (latitude: 42.32, longitude: -83.18);
  const reykjavik = (latitude: 64.15, longitude: -21.94);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
  });

  List<({int id, PrayerNotificationScheduleEntry entry})> plan(DateTime now) =>
      upcomingPrayerNotifications(
        prayerTime: getPrayerTimeObject(),
        now: now,
        days: 12,
        latitude: dearborn.latitude,
        longitude: dearborn.longitude,
      );

  group('the prayer notifications to schedule', () {
    test('keep a Midnight still to come after 00:00', () {
      final now = tz.TZDateTime(newYork, 2027, 6, 22, 0, 10);
      final first = plan(now).first;
      expect(first.entry.name, 'Midnight');
      expect(first.entry.dateTime.isAfter(now), isTrue);
      expect(first.entry.dateTime.day, 22);
      expect(first.entry.dateTime.hour, 0);
      expect(prayerNameForNotificationId(first.id), 'Midnight');
    });

    test('are all under ids that get cancelled, none twice', () {
      final ids = [
        for (final (:id, entry: _) in plan(
          tz.TZDateTime(newYork, 2027, 6, 22, 0, 10),
        ))
          id,
      ];
      expect(ids.toSet().length, ids.length);
      expect(prayerNotificationIds().toSet(), containsAll(ids));
    });

    for (final (change, now) in [
      ('forward', tz.TZDateTime(newYork, 2027, 3, 9, 23, 30)),
      ('back', tz.TZDateTime(newYork, 2026, 10, 25, 0, 30)),
    ]) {
      test('have one Zuhr a day across the clocks going $change', () {
        final days = [
          for (final (id: _, :entry) in plan(now))
            if (entry.name == 'Zuhr') (entry.dateTime.month, entry.dateTime.day),
        ];
        expect(days.toSet().length, days.length);
        final first = tz.TZDateTime(newYork, now.year, now.month, now.day, 12);
        for (final (index, day) in days.indexed) {
          final offset = now.hour > 12 ? index + 1 : index;
          final expected = DateTime.utc(
            first.year,
            first.month,
            first.day + offset,
          );
          expect(day, (expected.month, expected.day));
        }
      });
    }
  });

  test('a prayer-relative reminder keeps tonight\'s Midnight after 00:00', () {
    final now = tz.TZDateTime(newYork, 2027, 6, 22, 0, 10); // a Tuesday
    final next = upcomingPrayerRelativeOccurrences(
      prayerTime: getPrayerTimeObject(),
      now: now,
      weekday: DateTime.monday,
      prayerName: 'Midnight',
      offsetMinutes: 0,
      latitude: dearborn.latitude,
      longitude: dearborn.longitude,
      count: 1,
    ).single;
    expect(next.difference(now), lessThan(const Duration(hours: 1)));
  });

  test('a weekly reminder keeps its time across a clock change', () {
    // Meaningful where the machine's own zone has one (TZ=America/New_York).
    for (final now in [DateTime(2026, 10, 29, 9), DateTime(2027, 3, 11, 9)]) {
      final next = nextInstanceOfWeekdayAndTime(now, DateTime.tuesday, 21, 0);
      expect((next.weekday, next.hour, next.minute), (DateTime.tuesday, 21, 0));
      expect(next.day, DateTime(now.year, now.month, now.day + 5).day);
    }
  });

  test('zikr reminders leave the Azan its share of iOS notifications', () {
    ZikrReminder reminder(ZikrReminderTimeMode mode, {bool enabled = true}) =>
        ZikrReminder(
          id: '$mode$enabled',
          notificationBaseId: 1000,
          title: 'Dua Ahad',
          daysOfWeek: const {1, 2, 3, 4, 5, 6, 7},
          mode: mode,
          enabled: enabled,
        );
    final fixed = reminder(ZikrReminderTimeMode.fixedTime);
    final relative = reminder(ZikrReminderTimeMode.relativeToPrayer);
    expect(zikrReminderIosSlots([fixed]), 7);
    expect(zikrReminderIosSlots([fixed, relative]), 21);
    expect(
      zikrReminderIosSlots([
        reminder(ZikrReminderTimeMode.relativeToPrayer, enabled: false),
      ]),
      0,
    );
    expect(
      zikrReminderIosSlots([relative, relative, relative]),
      zikrReminderIosMaxReservedSlots,
    );
  });

  test('a prayer-relative reminder gives up weeks only to an Azan on iOS', () {
    int weeks({required bool isIos, required bool azanOn}) =>
        zikrReminderRelativeOccurrences(isIos: isIos, azanOn: azanOn);
    expect(weeks(isIos: true, azanOn: true), 2);
    expect(weeks(isIos: true, azanOn: false), 5);
    expect(weeks(isIos: false, azanOn: true), 5);
  });

  test('the evening the clocks go back is the next day\'s night', () {
    final london = tz.getLocation('Europe/London');
    final night = resolveKnownNightLunarDay(
      now: tz.TZDateTime(london, 2026, 10, 25, 20),
      prayerTime: getPrayerTimeObject(),
      latitude: 51.5,
      longitude: -0.12,
    );
    expect((night!.civilDate.month, night.civilDate.day), (10, 26));
  });

  test('a sun that sets after 00:00 sets at the end of its day', () {
    final day = DateTime.utc(2027, 6, 21);
    final entries = {
      for (final entry in buildPrayerNotificationEntriesForDay(
        prayerTime: getPrayerTimeObject(),
        date: day,
        latitude: reykjavik.latitude,
        longitude: reykjavik.longitude,
      ))
        entry.name: entry.dateTime,
    };
    expect(entries['Sunset']!.day, 22);
    expect(entries['Maghrib']!.isBefore(entries['Sunset']!), isFalse);
    expect(entries['Midnight']!.day, 22);
    expect(entries['Midnight']!.hour, lessThan(4));
    expect(
      resolveKnownNightLunarDay(
        now: DateTime.utc(2027, 6, 21, 14),
        prayerTime: getPrayerTimeObject(),
        latitude: reykjavik.latitude,
        longitude: reykjavik.longitude,
      ),
      isNull,
    );
  });

  test('Up next still lists a Midnight that falls after 00:00', () {
    final now = tz.TZDateTime(newYork, 2027, 6, 22, 0, 10);
    final next = nextWidgetPrayerTimeReadings(
      prayerTime: getPrayerTimeObject(),
      latitude: dearborn.latitude,
      longitude: dearborn.longitude,
      count: 2,
      now: now,
      times: widgetPrayerTimes,
    );
    expect(next.map((reading) => reading.time.name), ['Midnight', 'Fajr']);
  });

  group('the recitations widget', () {
    late Map savedItems;
    late Map<String, dynamic> savedMetadata;
    setUp(() {
      savedItems = items;
      savedMetadata = Map.of(itemMetadata);
      items = {'K1': 'Thursday night dua'};
      itemMetadata
        ..clear()
        ..['K1'] = {'day': 'N*-*-5'};
    });
    tearDown(() {
      items = savedItems;
      itemMetadata
        ..clear()
        ..addAll(savedMetadata);
    });

    test('shows Thursday night\'s dua on Thursday night only', () {
      final snapshot = HomeScreenWidgetService.instance
          .buildTodaysRecitationsSnapshot(now: DateTime(2026, 12, 24, 10));
      final schedule = [
        for (final entry
            in jsonDecode(
                  snapshot[HomeScreenWidgetService.recitationScheduleKey]!,
                )
                as List)
          entry as Map,
      ];
      List shownAt(DateTime moment) =>
          schedule
                  .lastWhere(
                    (entry) =>
                        (entry['start'] as int) <=
                        moment.millisecondsSinceEpoch,
                  )['items']
              as List;

      expect(shownAt(DateTime(2026, 12, 24, 12)), isEmpty);
      expect(shownAt(DateTime(2026, 12, 24, 21)), hasLength(1));
      expect(shownAt(DateTime(2026, 12, 25, 2)), hasLength(1));
      expect(shownAt(DateTime(2026, 12, 25, 12)), isEmpty);
    });
  });

  test('schedules are refreshed again on a later day, not before launch', () {
    final now = DateTime(2026, 12, 24, 8);
    expect(ScheduleRefreshService.isDueAgain(null, now), isFalse);
    expect(
      ScheduleRefreshService.isDueAgain(DateTime(2026, 12, 24, 1), now),
      isFalse,
    );
    expect(
      ScheduleRefreshService.isDueAgain(DateTime(2026, 12, 23, 23), now),
      isTrue,
    );
  });
}
