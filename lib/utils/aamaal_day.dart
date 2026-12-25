import '../constants.dart';
import 'night_window.dart';
import 'prayer_time_entries.dart';

/// When the day turns without a location to work Fajr out from.
const int _fallbackTurnHour = 4;

/// The day whose checklist is open at [now]: a day runs from Fajr to Fajr,
/// so a dua read at half past midnight, or the night prayer before dawn,
/// still counts for the day that began the morning before.
DateTime aamaalDayAt(DateTime now) {
  final today = civilDateOf(now);
  final fajr =
      fajrAndMaghribOn(
        today,
        prayerTime: getPrayerTimeObject(),
        latitude: lat,
        longitude: long,
      )?.fajr ??
      dateTimeOnClockOf(
        today,
        today.year,
        today.month,
        today.day,
        _fallbackTurnHour,
      );
  if (!now.isBefore(fajr)) return DateTime(now.year, now.month, now.day);
  return DateTime(now.year, now.month, now.day - 1);
}
