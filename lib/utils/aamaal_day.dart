import '../constants.dart';
import '../models/daily_aamaal.dart';
import 'night_window.dart';
import 'prayer_time_entries.dart';

/// When the day turns without a location to work Fajr out from.
const int _fallbackTurnHour = 4;

/// The day whose checklist is open at [now]: a day runs from Fajr to Fajr,
/// so Isha ticked at half past midnight, or the night prayer before dawn,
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

/// When each of the five prayers falls on [day], by item id; empty with no
/// location, and without any the engine has no time for.
Map<String, DateTime> aamaalPrayerTimesOn(DateTime day) {
  final latitude = lat, longitude = long;
  if (latitude == null || longitude == null) return const {};
  final prayers = getPrayerTimeObject();
  final format = prayers.getTimeFormat();
  prayers.setTimeFormat(prayers.getTime24());
  final List<String> times;
  try {
    times = prayers.getPrayerTimes(
      day,
      latitude,
      longitude,
      prayerTimeZoneFor(day),
    );
  } finally {
    prayers.setTimeFormat(format);
  }
  return {
    for (final (id, index) in const [
      (aamaalFajr, prayerIndexFajr),
      (aamaalZuhr, prayerIndexZuhr),
      (aamaalAsr, prayerIndexAsr),
      (aamaalMaghrib, prayerIndexMaghrib),
      (aamaalIsha, prayerIndexIsha),
    ])
      if (prayerDateTimeAt(day, times, index) case final time?) id: time,
  };
}

/// Whether the prayer [id] can already be prayed at [now], given its day's
/// [times]. Asr goes by Zuhr and Isha by Maghrib, as the two are often
/// prayed together. True for anything that is not a prayer, or not known.
bool aamaalIsOpen(String id, Map<String, DateTime> times, DateTime now) {
  final time = switch (id) {
    aamaalZuhr || aamaalAsr => times[aamaalZuhr],
    aamaalMaghrib || aamaalIsha => times[aamaalMaghrib],
    _ => null,
  };
  return time == null || !now.isBefore(time);
}
