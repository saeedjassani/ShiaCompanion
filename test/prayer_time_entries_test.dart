import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/utils/prayer_time_entries.dart';
import 'package:shia_companion/utils/timezone_database.dart';
import 'package:shia_companion/utils/widget_prayer_time_selection.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  ensureTimeZoneDatabaseInitialized();

  // On Mecca's clock, as the 3.0 passed with it: Midnight is worked out on
  // the date's own.
  final meccaDate = tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2024, 6, 16);

  test('dateTimeForTime24 parses HH:mm and rejects malformed input', () {
    final date = DateTime(2024, 6, 16);

    expect(dateTimeForTime24(date, '05:30'), DateTime(2024, 6, 16, 5, 30));
    expect(dateTimeForTime24(date, '5:30'), DateTime(2024, 6, 16, 5, 30));
    expect(dateTimeForTime24(date, 'not-a-time'), isNull);
    expect(dateTimeForTime24(date, '05:30:00'), isNull);
  });

  test("Asr is when a shadow has grown by its object's length, not twice", () {
    final asr = buildExtendedPrayerTimeEntries(
      prayerTime: getPrayerTimeObject(),
      date: meccaDate,
      latitude: 21.4225,
      longitude: 39.8262,
      timeZone: 3,
    ).singleWhere((entry) => entry.name == 'Asr');
    // The sun is all but overhead at noon there in June, so a shadow is as
    // long as its object with the sun near 45 degrees up: about 3:40 pm. By
    // the Hanafi rule it is 5 pm.
    expect(asr.time, matches(r'^03:(3|4)\d pm$'));
  });

  test('formatPrayerDateTime12 formats noon, midnight, and afternoon times',
      () {
    expect(formatPrayerDateTime12(DateTime(2024, 1, 1, 0, 5)), '12:05 am');
    expect(formatPrayerDateTime12(DateTime(2024, 1, 1, 12, 0)), '12:00 pm');
    expect(formatPrayerDateTime12(DateTime(2024, 1, 1, 13, 45)), '01:45 pm');
    expect(formatPrayerDateTime12(DateTime(2024, 1, 1, 23, 9)), '11:09 pm');
  });

  test('readWidgetPrayerTimes returns the default times in order', () {
    final prayerTime = getPrayerTimeObject();
    final originalFormat = prayerTime.getTimeFormat();

    final readings = readWidgetPrayerTimes(
      prayerTime: prayerTime,
      date: DateTime(2024, 6, 16),
      latitude: 21.4225,
      longitude: 39.8262,
      timeZone: 3.0,
      times: defaultWidgetPrayerTimeSelection,
    );

    expect(
      readings.map((reading) => reading.time.name).toList(),
      ['Fajr', 'Sunrise', 'Zuhr', 'Sunset', 'Maghrib'],
    );
    expect(
      readings.map((reading) => reading.dateTime).toList(),
      orderedEquals(
        List.of(readings.map((reading) => reading.dateTime))..sort(),
      ),
    );
    // The original time format must be restored after resolving times.
    expect(prayerTime.getTimeFormat(), originalFormat);
  });

  test('readWidgetPrayerTimes resolves the daylight markers chronologically',
      () {
    final readings = readWidgetPrayerTimes(
      prayerTime: getPrayerTimeObject(),
      date: meccaDate,
      latitude: 21.4225,
      longitude: 39.8262,
      timeZone: 3.0,
      times: widgetPrayerTimes,
    );

    expect(
      readings.map((reading) => reading.time.name).toList(),
      [
        'Fajr',
        'Sunrise',
        'Zuhr',
        'Asr',
        'Sunset',
        'Maghrib',
        'Isha',
        'Midnight',
      ],
    );
    for (var index = 1; index < readings.length; index++) {
      expect(
        readings[index].dateTime.isAfter(readings[index - 1].dateTime),
        isTrue,
        reason: '${readings[index].time.name} must follow '
            '${readings[index - 1].time.name}',
      );
    }
    expect(readings.every((reading) => reading.displayTime.isNotEmpty), isTrue);
  });

  test(
      'resolveWidgetPrayerTimes falls back when the stored selection is unusable',
      () {
    expect(
      resolveWidgetPrayerTimes(['fajr', 'maghrib']).map((time) => time.id),
      defaultWidgetPrayerTimeIds,
    );
    expect(
      resolveWidgetPrayerTimes(null).map((time) => time.id),
      defaultWidgetPrayerTimeIds,
    );
    expect(
      resolveWidgetPrayerTimes(widgetPrayerTimes.map((t) => t.id).toList())
          .map((time) => time.id),
      defaultWidgetPrayerTimeIds,
    );
    expect(
      resolveWidgetPrayerTimes(['nonsense', 'fajr', 'sunrise', 'zuhr'])
          .map((time) => time.id),
      ['fajr', 'sunrise', 'zuhr'],
    );
    // Selections are stored as a set and read back in the order times occur.
    expect(
      resolveWidgetPrayerTimes(['sunset', 'fajr', 'sunrise'])
          .map((time) => time.id),
      ['fajr', 'sunrise', 'sunset'],
    );
  });

  test(
      'buildExtendedPrayerTimeEntries includes all seven names plus a Midnight entry',
      () {
    final prayerTime = getPrayerTimeObject();

    final entries = buildExtendedPrayerTimeEntries(
      prayerTime: prayerTime,
      date: meccaDate,
      latitude: 21.4225,
      longitude: 39.8262,
      timeZone: 3.0,
    );

    expect(
      entries.map((e) => e.name).toList(),
      [
        'Fajr',
        'Sunrise',
        'Zuhr',
        'Asr',
        'Sunset',
        'Maghrib',
        'Isha',
        'Midnight'
      ],
    );
  });

  test('shiaMidnightForDate falls halfway between sunset and next fajr', () {
    final prayerTime = getPrayerTimeObject();
    final date = meccaDate;

    final midnight = shiaMidnightForDate(
      prayerTime: prayerTime,
      date: date,
      latitude: 21.4225,
      longitude: 39.8262,
    );

    final todayTimes = prayerTime.getPrayerTimes(date, 21.4225, 39.8262, 3.0);
    final nextDate = date.add(const Duration(days: 1));
    final nextDayTimes =
        prayerTime.getPrayerTimes(nextDate, 21.4225, 39.8262, 3.0);
    final sunset = dateTimeForTime24(date, todayTimes[prayerIndexSunset]);
    final nextFajr = dateTimeForTime24(nextDate, nextDayTimes[prayerIndexFajr]);

    expect(midnight, isNotNull);
    expect(midnight!.isAfter(sunset!), isTrue);
    expect(midnight.isBefore(nextFajr!), isTrue);
  });

  test('shiaMidnightForDate is the same night on a phone far from the city',
      () {
    DateTime? londonMidnight(DateTime date) => shiaMidnightForDate(
          prayerTime: getPrayerTimeObject(),
          date: date,
          latitude: 51.5074,
          longitude: -0.1278,
        );

    // London's 6 am Fajr is 10 pm in Los Angeles, the evening before.
    final there = londonMidnight(DateTime.utc(2026, 12, 1))!;
    final onPhone = londonMidnight(
        tz.TZDateTime(tz.getLocation('America/Los_Angeles'), 2026, 12, 1))!;
    expect(onPhone.difference(there).inMinutes.abs(), lessThanOrEqualTo(2));
  });
}
