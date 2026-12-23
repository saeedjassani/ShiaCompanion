import 'dart:math' as math;

import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/zikr_reminder.dart';
import 'package:shia_companion/utils/prayer_time_entries.dart';
import 'package:shia_companion/utils/prayer_times.dart';

/// Local-notification ids reserved per zikr reminder, starting at its
/// `notificationBaseId`. A fixed-time reminder uses one id per selected day;
/// a prayer-relative one uses up to [zikrReminderRelativeOccurrenceCount] ids
/// per selected day (one per upcoming occurrence). 100 comfortably covers the
/// worst case — all 7 days, [zikrReminderRelativeOccurrenceCount] occurrences
/// each is 70 ids — while leaving room to raise the occurrence count later
/// without a migration.
const int zikrReminderIdSlotsPerReminder = 100;

/// How many upcoming occurrences a prayer-relative reminder schedules per
/// selected day. Prayer times shift daily, so — unlike a fixed-time reminder,
/// which recurs forever from one `zonedSchedule` call — these have to be
/// precomputed as one-off notifications and refreshed periodically. The app
/// already reschedules on every cold start and on a meaningful location
/// change, so this only needs to outlast a reasonably long gap between opens.
const int zikrReminderRelativeOccurrenceCount = 5;

/// The same on iOS, which keeps only an app's soonest 64 notifications: five
/// weeks of one daily reminder would take 35 of them from the Azan, whose own
/// schedule reaches at most twelve days ahead. Two weeks outlasts that.
const int zikrReminderIosRelativeOccurrenceCount = 2;

/// How many weeks of a prayer-relative reminder to schedule: fewer only where
/// the Azan needs the room, on iOS with it turned on.
int zikrReminderRelativeOccurrences({
  required bool isIos,
  required bool azanOn,
}) => isIos && azanOn
    ? zikrReminderIosRelativeOccurrenceCount
    : zikrReminderRelativeOccurrenceCount;

/// The most iOS notifications kept free of the Azan for zikr reminders, so
/// that several daily ones never squeeze it down to a day or two.
const int zikrReminderIosMaxReservedSlots = 28;

/// How many iOS notifications [reminders] take up, for the Azan to leave
/// free: one for each day of a fixed-time reminder, which repeats by itself,
/// and [zikrReminderIosRelativeOccurrenceCount] for each day of one that
/// follows a prayer.
int zikrReminderIosSlots(Iterable<ZikrReminder> reminders) {
  var slots = 0;
  for (final reminder in reminders) {
    if (!reminder.enabled) continue;
    slots +=
        reminder.daysOfWeek.length *
        (reminder.mode == ZikrReminderTimeMode.fixedTime
            ? 1
            : zikrReminderIosRelativeOccurrenceCount);
  }
  return math.min(slots, zikrReminderIosMaxReservedSlots);
}

/// The local-notification id for one occurrence of a reminder.
///
/// [weekday] is `DateTime.monday`(1)..`DateTime.sunday`(7) and
/// [occurrenceIndex] is 0 for a fixed-time reminder (it needs only one id per
/// day) or 0..([zikrReminderRelativeOccurrenceCount] - 1) for a
/// prayer-relative one.
int zikrReminderNotificationId({
  required int baseId,
  required int weekday,
  required int occurrenceIndex,
}) {
  assert(weekday >= DateTime.monday && weekday <= DateTime.sunday);
  assert(occurrenceIndex >= 0 && occurrenceIndex < 10);
  return baseId + weekday * 10 + occurrenceIndex;
}

/// The next date/time, strictly after [now], that falls on [weekday] at
/// [hour]:[minute]. Used as the anchor for a `zonedSchedule` call with
/// `matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime`, which then
/// recurs on its own every week.
DateTime nextInstanceOfWeekdayAndTime(
  DateTime now,
  int weekday,
  int hour,
  int minute,
) {
  // By calendar day: 24-hour steps across a clock change land an hour off, and
  // since this anchors a weekly repeat it would stay an hour off.
  for (var day = 0; ; day++) {
    final scheduled = DateTime(
      now.year,
      now.month,
      now.day + day,
      hour,
      minute,
    );
    if (scheduled.weekday == weekday && scheduled.isAfter(now)) {
      return scheduled;
    }
  }
}

/// The next [count] times a given prayer (plus [offsetMinutes]) falls on
/// [weekday], starting from [now].
///
/// Reuses [buildPrayerNotificationEntriesForDay] — the same prayer-time
/// computation the Azan notifications schedule from — so a Maghrib-relative
/// zikr reminder and the Maghrib Azan notification always agree on when
/// Maghrib actually is.
List<DateTime> upcomingPrayerRelativeOccurrences({
  required PrayerTime prayerTime,
  required DateTime now,
  required int weekday,
  required String prayerName,
  required int offsetMinutes,
  required double latitude,
  required double longitude,
  required int count,
  int maxDaysToScan = 90,
}) {
  final results = <DateTime>[];

  for (
    // From the day before: its Midnight can still be ahead, after 00:00.
    var offset = -1;
    offset < maxDaysToScan && results.length < count;
    offset++
  ) {
    // By calendar day rather than 24-hour steps: the day the clocks go back
    // is 25 hours long, so stepping by 24 lands on it twice and schedules
    // that day's reminder twice.
    final date = dateTimeOnClockOf(now, now.year, now.month, now.day + offset);
    if (date.weekday != weekday) continue;

    final entries = buildPrayerNotificationEntriesForDay(
      prayerTime: prayerTime,
      date: date,
      latitude: latitude,
      longitude: longitude,
    );

    PrayerNotificationScheduleEntry? entry;
    for (final candidate in entries) {
      if (candidate.name == prayerName) {
        entry = candidate;
        break;
      }
    }
    if (entry == null) continue;

    final scheduled = entry.dateTime.add(Duration(minutes: offsetMinutes));
    if (scheduled.isAfter(now)) results.add(scheduled);
  }

  return results;
}
