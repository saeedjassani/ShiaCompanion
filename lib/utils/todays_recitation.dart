import 'package:shia_companion/constants.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/utils/lunar_date_matcher.dart';
import 'package:shia_companion/utils/night_window.dart';
import 'package:shia_companion/utils/recitation_ranking.dart';

/// Today as the `day` patterns read it: the civil day with its Hijri date,
/// and the night open right now (Maghrib to Fajr), if one is.
///
/// Weekdays come from the civil date and lunar dates from the
/// moon-sighting-adjusted one - see LunarDay.
({LunarDay day, LunarDay? night}) todaysLunarDays({DateTime? now}) {
  final today = now ?? DateTime.now();
  return (
    day: LunarDay(today, hijriOffsetDays: hijriOffsetInEffect),
    night: resolveNightLunarDay(
      now: today,
      prayerTime: getPrayerTimeObject(),
      latitude: lat,
      longitude: long,
      hijriDateOffsetDays: hijriOffsetInEffect,
    ),
  );
}

/// Builds today's recitation list purely from each zikr's `day` patterns in
/// `assets/zikr.json` (see [matchesLunarDatePattern]) - occasions, whole
/// months, weekdays ("*-*-5") and every-day recitations ("*-*") alike.
///
/// A canonical zikr carries a `day`, and so may an alias that shows only some
/// tabs of its target ("X19|X5", Dua Ya Man Arjuhu) - a recitation of its own.
/// An alias of a whole zikr never does, so each recitation appears exactly
/// once without any de-duplication here.
///
/// Items are ordered most specific occasion first (a date or night, then a
/// month, then a weekday, then every day - see [lunarPatternSpecificity]),
/// and within that the most sought first (see [recitationRank]), then by
/// each zikr's order value.
List<UidTitleData> buildTodaysRecitationItems({DateTime? now}) => [
  for (final group in buildTodaysRecitationGroups(now: now)) ...group.items,
];

/// What a group of today's recitations is for.
enum TodaysRecitationKind {
  /// Tonight's date: the Night of Qadr, the 15th of Shaban's night.
  night,

  /// Today's date, or a once-a-year weekday ("the first Thursday of Rajab").
  date,

  /// The current month, all of it or some of its weekdays.
  month,

  /// Today's weekday.
  weekday,

  /// Every day.
  everyDay,
}

/// Today's recitations of one [kind], as Today's Recitations heads them.
class TodaysRecitationGroup {
  const TodaysRecitationGroup(this.kind, this.items);

  final TodaysRecitationKind kind;
  final List<UidTitleData> items;
}

/// Today's recitations in groups, most specific first (see
/// [buildTodaysRecitationItems]): tonight's and today's dates, the month,
/// the weekday, every day. A zikr sits in the group of its most specific
/// pattern that matches, so Dua Kumayl on the 15th of Shaban's night is
/// listed for that night rather than for Thursday.
List<TodaysRecitationGroup> buildTodaysRecitationGroups({DateTime? now}) {
  final today = todaysLunarDays(now: now);
  final matches = matchTodaysZikrPatterns(
    itemMetadata,
    day: today.day,
    night: today.night,
  );

  final dayIsOver = _isAfterMaghrib(now ?? DateTime.now());
  final byKind = <TodaysRecitationKind, List<UidTitleData>>{};
  matches.forEach((uid, pattern) {
    final title = items[uid];
    if (title is! String || title.trim().isEmpty) return;
    final entry = UidTitleData(uid, title);
    // Its fasts, prayers and duas end with the day at Maghrib; a ziyarat for
    // whoever it marks is still recited that evening.
    if (dayIsOver &&
        (_isForOneDay(pattern) || _fridayDaytimeDuas.contains(uid)) &&
        todayRecitationType(entry) != TodayRecitationType.ziyarat) {
      return;
    }
    byKind.putIfAbsent(_kindOf(pattern), () => []).add(entry);
  });

  // From midnight to Fajr the night open is the civil day's own.
  final beforeDawn = today.night?.civilDate == today.day.civilDate;

  int compare(UidTitleData a, UidTitleData b) {
    final byRank = recitationRank(
      a,
      beforeDawn: beforeDawn,
    ).compareTo(recitationRank(b, beforeDawn: beforeDawn));
    if (byRank != 0) return byRank;
    final byOrder = getItemOrderValue(a.uid)
        .compareTo(getItemOrderValue(b.uid));
    if (byOrder != 0) return byOrder;
    final byId = a.getId().compareTo(b.getId());
    if (byId != 0) return byId;
    return a.uid.compareTo(b.uid);
  }

  return [
    for (final kind in TodaysRecitationKind.values)
      if (byKind[kind] case final items?)
        TodaysRecitationGroup(kind, items..sort(compare)),
  ];
}

/// Dua Nudba and Dua Simat are for Friday's daytime, and readers stop opening
/// them at its Maghrib. Not a rule for every weekday dua: Tawassul is recited
/// most on Tuesday evening. (Kumayl has a night pattern, "N*-*-5".)
const Set<String> _fridayDaytimeDuas = {'E34', 'E26'};

/// Whether [now] is past today's Maghrib and before midnight. Only where
/// Maghrib is known: the night's clock fallback begins at 4 pm, too early to
/// take Dua Arafah away.
bool _isAfterMaghrib(DateTime now) {
  final night = resolveKnownNightLunarDay(
    now: now,
    prayerTime: getPrayerTimeObject(),
    latitude: lat,
    longitude: long,
    hijriDateOffsetDays: hijriOffsetInEffect,
  );
  return night != null && night.civilDate.isAfter(civilDateOf(now));
}

/// Whether [pattern] is for a day of one lunar month - "07-15", or "07-*-5",
/// Rajab's Fridays - rather than a night, a whole month or a weekday all year.
bool _isForOneDay(String pattern) =>
    RegExp(r'^\d+-(\d+$|\*-)').hasMatch(pattern.trim());

TodaysRecitationKind _kindOf(String pattern) =>
    switch (lunarPatternSpecificity(pattern)) {
      0 =>
        pattern.trim().startsWith('N')
            ? TodaysRecitationKind.night
            : TodaysRecitationKind.date,
      1 => TodaysRecitationKind.month,
      2 => TodaysRecitationKind.weekday,
      _ => TodaysRecitationKind.everyDay,
    };
