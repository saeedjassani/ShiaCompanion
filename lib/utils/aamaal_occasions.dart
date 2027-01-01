import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';

import '../constants.dart';
import '../models/activity_stats.dart' show activityDayKey, parseActivityDay;
import '../models/aamaal_plan.dart';
import '../models/daily_aamaal.dart' show AamaalDay;
import 'aamaal_day.dart';
import 'lunar_date_matcher.dart';
import 'night_window.dart';

/// One time an occasion comes round: the 19th night of this Ramazan.
@immutable
class AamaalOccurrence {
  const AamaalOccurrence(this.plan, this.date, this.hijri);

  final AamaalPlan plan;

  /// The civil day it is, or, for a night, the day it leads into: its
  /// evening is the one before.
  final DateTime date;
  final HijriCalendar hijri;

  bool get isNight => plan.isNight;

  /// The civil day it begins on.
  DateTime get startsOn =>
      isNight ? DateTime(date.year, date.month, date.day - 1) : date;

  /// What its ticks are kept under. By Hijri year rather than by date, so a
  /// month sighted a day apart on two devices is still the same night. An
  /// occasion of every week has its day as well.
  String get key {
    final weekly = plan.when.any((p) => p.contains('*') && !p.contains('#'));
    return '${hijri.hYear}/${plan.id}${weekly ? '/${activityDayKey(date)}' : ''}';
  }
}

/// One day of a month that has daily aamaal.
@immutable
class AamaalPeriodDay {
  const AamaalPeriodDay({
    required this.plan,
    required this.date,
    required this.hijri,
    required this.hasDay,
    required this.hasNight,
  });

  final AamaalPlan plan;

  /// The checklist's day, Fajr to Fajr (see [aamaalDayAt]).
  final DateTime date;

  /// The Hijri date of the part of it that is in the month.
  final HijriCalendar hijri;

  /// Whether its daytime is in the month, and the night after it: the month
  /// begins with a night, so the day before its first has only the night,
  /// and its last day only the day.
  final bool hasDay;
  final bool hasNight;

  /// What the ticks of its day and night are kept under.
  String get key => '$monthKey/${activityDayKey(date)}';

  /// What is ticked once for the whole month.
  String get monthKey => '${hijri.hYear}/${plan.id}';

  List<AamaalAct> _acts(AamaalRepeat repeat, DateTime date) => [
    for (final act in plan.acts)
      if (act.repeat == repeat &&
          act.isForWeekday(this.date.weekday) &&
          (act.when.isEmpty ||
              matchesAnyLunarPattern(act.when, day: _lunarDay(date))))
        act,
  ];

  /// Fajr, Zuhr and Asr of its day; Maghrib and Isha of its night.
  int get _prayers => (hasDay ? 3 : 0) + (hasNight ? 2 : 0);

  /// What is begun by day and goes on into the night.
  List<AamaalAct> get _dayAndNightActs => [
    for (final act in plan.acts)
      if (act.repeat == AamaalRepeat.prayer) act.withTimes(_prayers),
    if (hasDay) ..._acts(AamaalRepeat.evening, date),
  ];

  /// The day's fast, and what may be done instead of it: ticked once it is
  /// over, so listed until midnight.
  List<AamaalAct> get _fastActs {
    final acts = hasDay ? _acts(AamaalRepeat.day, date) : const <AamaalAct>[];
    final fasts = {
      for (final act in acts)
        if (act.kind == AamaalActKind.fast) act.id,
    };
    return [
      for (final act in acts)
        if (fasts.contains(act.id) || fasts.contains(act.insteadOf)) act,
    ];
  }

  /// In the order of the plan, whatever part of the day each is for.
  List<AamaalAct> _inOrder(List<AamaalAct> acts) {
    final order = {for (final (i, act) in plan.acts.indexed) act.id: i};
    return acts..sort((a, b) => order[a.id]!.compareTo(order[b.id]!));
  }

  List<AamaalAct> get dayActs => hasDay
      ? _inOrder([..._acts(AamaalRepeat.day, date), ..._dayAndNightActs])
      : const [];

  /// Those of the night leading into the next day. What goes on from the day
  /// is among [dayActs], but for the month's first night, which has none.
  List<AamaalAct> get nightActs => hasNight
      ? _inOrder([
          ..._acts(AamaalRepeat.night, _addDays(date, 1)),
          if (!hasDay) ..._dayAndNightActs,
        ])
      : const [];

  /// The acts of the part of it open at [now]: the night's from Maghrib to
  /// Fajr, with what goes on from the day, and the day's before.
  List<AamaalAct> actsAt(DateTime now) {
    if (_openNight(now) != _addDays(date, 1)) return dayActs;
    if (!hasDay || !hasNight) return nightActs;
    return _inOrder([
      ...nightActs,
      ..._dayAndNightActs,
      if (civilDateOf(now) == civilDateOf(date)) ..._fastActs,
    ]);
  }

  List<AamaalAct> get monthActs => [
    for (final act in plan.acts)
      if (act.repeat == AamaalRepeat.month) act,
  ];
}

LunarDay _lunarDay(DateTime date) =>
    LunarDay(date, hijriOffsetDays: hijriOffsetInEffect);

DateTime _addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Whether [plan] is for a month's last day or night - on the 29th and the
/// 30th - and [day] is the 29th of a month that has a 30th.
bool _isBeforeTheLast(AamaalPlan plan, LunarDay day) {
  if (day.hijri.hDay != 29 || plan.when.length != 2) return false;
  final days = {for (final pattern in plan.when) pattern.split('-').last};
  return days.containsAll(const {'29', '30'}) &&
      _lunarDay(_addDays(day.civilDate, 1)).hijri.hDay == 30;
}

/// The occasions of [night] when [night], else of [day] itself.
List<AamaalOccurrence> _occurrencesOn(
  AamaalPlans plans,
  DateTime date, {
  required bool night,
}) {
  final day = _lunarDay(date);
  return [
    for (final plan in plans.occasions)
      if (plan.isNight == night &&
          matchesAnyLunarPattern(plan.when, day: day, night: day) &&
          !_isBeforeTheLast(plan, day))
        AamaalOccurrence(plan, day.civilDate, day.hijri),
  ];
}

/// The night open at [now], as the civil day it leads into; null by day.
DateTime? _openNight(DateTime now) => resolveNightLunarDay(
  now: now,
  prayerTime: getPrayerTimeObject(),
  latitude: lat,
  longitude: long,
  hijriDateOffsetDays: hijriOffsetInEffect,
)?.civilDate;

/// The special nights and days at [now], tonight's before today's.
///
/// A day's stays until midnight, past the Maghrib it ends at: a fast is only
/// ticked once it is over.
List<AamaalOccurrence> currentAamaalOccasions(AamaalPlans plans, DateTime now) {
  final night = _openNight(now);
  final today = civilDateOf(now);
  // Before Fajr the night is still last night's, and the day has not begun.
  final dayHasBegun = aamaalDayAt(now).day == now.day;
  return [
    if (night != null) ..._occurrencesOn(plans, night, night: true),
    if (dayHasBegun) ..._occurrencesOn(plans, today, night: false),
  ];
}

/// Whether [occurrence] is a day whose Maghrib has passed by [now], and which
/// [currentAamaalOccasions] still gives for its fast.
bool isAamaalDayOver(AamaalOccurrence occurrence, DateTime now) =>
    !occurrence.isNight && _openNight(now) == _addDays(occurrence.date, 1);

/// The next [limit] occasions after those of [now], soonest first, each once.
List<AamaalOccurrence> upcomingAamaalOccasions(
  AamaalPlans plans,
  DateTime now, {
  int limit = 1000,
}) {
  final current = {
    for (final occurrence in currentAamaalOccasions(plans, now))
      occurrence.plan.id,
  };
  final today = civilDateOf(now);
  final beforeMaghrib = _openNight(now) != _addDays(today, 1);
  final found = <AamaalOccurrence>[];
  final seen = {...current};
  void take(Iterable<AamaalOccurrence> occurrences) {
    for (final occurrence in occurrences) {
      if (seen.add(occurrence.plan.id)) found.add(occurrence);
    }
  }

  // Tomorrow's night first: it begins this evening.
  for (var i = 1; i <= 356 && found.length < limit; i++) {
    final date = _addDays(today, i);
    if (i > 1 || beforeMaghrib) {
      take(_occurrencesOn(plans, date, night: true));
    }
    take(_occurrencesOn(plans, date, night: false));
  }
  return found.take(limit).toList();
}

/// The occasions of the last [days] days that are over, latest first.
List<AamaalOccurrence> recentAamaalOccasions(
  AamaalPlans plans,
  DateTime now, {
  int days = 30,
}) {
  final current = {
    for (final occurrence in currentAamaalOccasions(plans, now)) occurrence.key,
  };
  final today = civilDateOf(now);
  final seen = <String>{};
  return [
    for (var i = 0; i <= days; i++)
      for (final occurrence in [
        ..._occurrencesOn(plans, _addDays(today, -i), night: false),
        ..._occurrencesOn(plans, _addDays(today, -i), night: true),
      ])
        if (!current.contains(occurrence.key) &&
            // Today's own day, before its Fajr, is still to come.
            !(i == 0 && !occurrence.isNight) &&
            seen.add(occurrence.key))
          occurrence,
  ];
}

/// The checklist day [date] in [plan]'s month; null when no part of it is.
AamaalPeriodDay? aamaalPeriodDay(AamaalPlan plan, DateTime date) {
  final day = _lunarDay(date);
  final next = _lunarDay(_addDays(date, 1));
  final hasDay = matchesAnyLunarPattern(plan.when, day: day);
  final hasNight = matchesAnyLunarPattern(plan.when, day: next);
  if (!hasDay && !hasNight) return null;
  return AamaalPeriodDay(
    plan: plan,
    date: day.civilDate,
    hijri: hasDay ? day.hijri : next.hijri,
    hasDay: hasDay,
    hasNight: hasNight,
  );
}

/// The first civil day of [month] in the Hijri [year], or its [day]th, give
/// or take a day or two: by the calendar's own table, whichever month starts
/// are in effect.
DateTime _roughCivilDate(int year, int month, int day) =>
    civilDateOf(HijriCalendar().hijriToGregorian(year, month, day));

/// Whether the calendar's table covers the Hijri [year]: ticks come from the
/// account, where an odd one must not break the page.
bool _hasTable(int year) => year >= 1400 && year < 1500;

/// The month and day of a plan's pattern; the first day of a month for a
/// pattern of all its days.
(int, int) _monthAndDay(String pattern) {
  final parts = pattern.replaceFirst('N', '').split('-');
  return (int.parse(parts[0]), int.tryParse(parts[1]) ?? 1);
}

/// The occasion whose ticks [key] holds, with its date; null when [key] is a
/// month's, or this build does not have it.
AamaalOccurrence? aamaalOccurrenceOf(AamaalPlans plans, String key) {
  final parts = key.split('/');
  final year = int.tryParse(parts.first);
  final plan = plans.planOf(key);
  if (year == null ||
      !_hasTable(year) ||
      plan == null ||
      !plans.occasions.contains(plan)) {
    return null;
  }
  final alone = AamaalPlans(occasions: [plan]);
  final day = parts.length > 2 ? parseActivityDay(parts[2]) : null;
  final from = [
    if (day != null)
      day
    else
      for (final pattern in plan.when)
        () {
          final (month, day) = _monthAndDay(pattern);
          return _roughCivilDate(year, month, day);
        }(),
  ];
  for (final start in from) {
    // A month long for a pattern that is a weekday of it.
    for (var i = -3; i <= 32; i++) {
      for (final occurrence in _occurrencesOn(
        alone,
        _addDays(start, i),
        night: plan.isNight,
      )) {
        if (occurrence.key == key) return occurrence;
      }
    }
  }
  return null;
}

/// The last day of [plan]'s month in the Hijri [year], or [today] while it
/// is on; null when there is none.
DateTime? aamaalPeriodEnd(AamaalPlan plan, int year, DateTime today) {
  if (!_hasTable(year)) return null;
  final (month, first) = _monthAndDay(plan.when.first);
  final start = _roughCivilDate(year, month, first);
  DateTime? end;
  for (var i = -3; i <= 33; i++) {
    final date = _addDays(start, i);
    if (date.isAfter(today)) break;
    final day = aamaalPeriodDay(plan, date);
    if (day != null && day.hijri.hYear == year) end = day.date;
  }
  return end;
}

/// The months with daily aamaal at [now]. On the eve of one, from Maghrib;
/// the one beginning comes before the one ending.
List<AamaalPeriodDay> currentAamaalPeriods(AamaalPlans plans, DateTime now) {
  final date = aamaalDayAt(now);
  final isEvening = _openNight(now) == _addDays(date, 1);
  final days = [
    for (final plan in plans.periods)
      if (aamaalPeriodDay(plan, date) case final day?)
        if (day.hasDay || isEvening) day,
  ];
  return [
    ...days.where((day) => !day.hasDay),
    ...days.where((day) => day.hasDay),
  ];
}

/// Whether [occurrence] has begun by [now]: a night at Maghrib, a day at
/// Fajr.
bool hasAamaalOccasionBegun(AamaalOccurrence occurrence, DateTime now) {
  final today = civilDateOf(now);
  final begins = occurrence.startsOn;
  if (begins.isBefore(today)) return true;
  if (begins.isAfter(today)) return false;
  return occurrence.isNight
      ? _openNight(now) == occurrence.date
      : aamaalDayAt(now).day == now.day;
}

/// The days of [plan]'s month up to [today] ticked as fasted, whether in the
/// month's own list or in a special day's.
int aamaalFastsKept(
  AamaalPlans plans,
  AamaalPlan plan,
  DateTime today,
  AamaalDay Function(String key) marksOf,
) {
  bool isTicked(String key, Iterable<AamaalAct> acts) {
    final marks = marksOf(key);
    return acts.any(
      (act) => act.kind == AamaalActKind.fast && marks.isDone(act.id),
    );
  }

  var fasts = 0;
  for (var i = 0; i < 30; i++) {
    final date = _addDays(today, -i);
    final day = aamaalPeriodDay(plan, date);
    if (day == null) break;
    if (!day.hasDay) continue;
    if (isTicked(day.key, day.dayActs) ||
        _occurrencesOn(
          plans,
          date,
          night: false,
        ).any((o) => isTicked(o.key, o.plan.acts))) {
      fasts++;
    }
  }
  return fasts;
}
