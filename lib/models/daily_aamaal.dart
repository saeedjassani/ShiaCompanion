import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'activity_stats.dart' show activityDayKey, parseActivityDay;

/// Days of ticks kept, on the device and in the account. Older ones are
/// dropped, so the synced document stops growing after about a year.
const int aamaalRetentionDays = 400;

/// The most things a list can hold. Far more than anyone ticks in a day; it
/// only keeps the synced document small.
const int aamaalMaxItems = 40;

/// Removed items remembered, so that a device that was offline when they
/// were removed does not bring them back.
const int _maxRemovedItems = 60;

/// The longest name a reader can give an item of their own.
const int aamaalMaxNameLength = 80;

const String aamaalFajr = 'fajr';
const String aamaalZuhr = 'zuhr';
const String aamaalAsr = 'asr';
const String aamaalMaghrib = 'maghrib';
const String aamaalIsha = 'isha';

/// Tasbih al-Zahra.
const String aamaalTasbih = 'tasbih';

/// Some Quran, any amount.
const String aamaalQuran = 'quran';

/// Any one of Today's Recitations.
const String aamaalDua = 'dua';

const String aamaalNightPrayer = 'night';
const String aamaalSalawat = 'salawat';
const String aamaalIstighfar = 'istighfar';
const String aamaalSadaqah = 'sadaqah';
const String aamaalFridayGhusl = 'ghusl';

const Set<String> aamaalPrayers = {
  aamaalFajr,
  aamaalZuhr,
  aamaalAsr,
  aamaalMaghrib,
  aamaalIsha,
};

/// What a new list starts with, in order: the five prayers, then the three
/// the app itself can help with.
const List<String> defaultAamaalIds = [
  aamaalFajr,
  aamaalZuhr,
  aamaalAsr,
  aamaalMaghrib,
  aamaalIsha,
  aamaalTasbih,
  aamaalQuran,
  aamaalDua,
];

/// The app's own items, by id. Ids are stored and synced: never rename one.
const Set<String> builtInAamaalIds = {
  ...defaultAamaalIds,
  aamaalNightPrayer,
  aamaalSalawat,
  aamaalIstighfar,
  aamaalSadaqah,
  aamaalFridayGhusl,
};

const String _zikrPrefix = 'z:';
const String _customPrefix = 'c:';

String aamaalIdForZikr(String uid) => '$_zikrPrefix${uid.split('|').last}';

String aamaalIdForCustom(String key) => '$_customPrefix$key';

/// One line of the list: a prayer or another of the app's own, a dua,
/// ziyarat or surah, or something the reader wrote.
@immutable
class AamaalItem {
  AamaalItem({
    required this.id,
    this.name,
    Set<int> weekdays = const {},
    this.changedAt = 0,
    this.removed = false,
  }) : weekdays = Set.unmodifiable(weekdays.length == 7 ? <int>{} : weekdays);

  static AamaalItem? fromJson(String id, dynamic value) {
    if (id.isEmpty || value is! Map) return null;
    final days = value['d'];
    return AamaalItem(
      id: id,
      name: value['n']?.toString(),
      weekdays: {
        if (days is List)
          for (final day in days)
            if (day is int && day >= 1 && day <= 7) day,
      },
      changedAt: _int(value['t']),
      removed: value['x'] == 1,
    );
  }

  final String id;

  /// What the reader called it, or a zikr's English title to fall back on;
  /// null for the app's own items, which are named in the app language.
  final String? name;

  /// ISO weekdays (1 = Monday) it is for; empty means every day.
  final Set<int> weekdays;

  /// When it was last changed, in seconds since 1970; 0 for a default the
  /// reader has never touched, which so loses to any choice they made.
  final int changedAt;

  final bool removed;

  bool get isPrayer => aamaalPrayers.contains(id);
  bool get isCustom => id.startsWith(_customPrefix);

  /// The zikr it opens, for a dua, ziyarat or surah.
  String? get zikrUid =>
      id.startsWith(_zikrPrefix) ? id.substring(_zikrPrefix.length) : null;

  /// Whether this build can show it: a newer version may have built-in items
  /// this one does not know. They are kept and synced, only not listed.
  bool get isKnown =>
      isCustom || zikrUid != null || builtInAamaalIds.contains(id);

  bool isForWeekday(int weekday) =>
      weekdays.isEmpty || weekdays.contains(weekday);

  AamaalItem copyWith({
    String? name,
    Set<int>? weekdays,
    int? changedAt,
    bool? removed,
  }) => AamaalItem(
    id: id,
    name: name ?? this.name,
    weekdays: weekdays ?? this.weekdays,
    changedAt: changedAt ?? this.changedAt,
    removed: removed ?? this.removed,
  );

  Map<String, Object> toJson() => {
    if (name != null) 'n': name!,
    if (weekdays.isNotEmpty) 'd': weekdays.toList()..sort(),
    if (changedAt != 0) 't': changedAt,
    if (removed) 'x': 1,
  };

  String get _encoded => jsonEncode(toJson());

  /// The later of two copies. Equal times fall back to comparing the content,
  /// so two devices settle on the same one whichever way round they merge.
  AamaalItem latest(AamaalItem other) {
    if (changedAt != other.changedAt) {
      return changedAt > other.changedAt ? this : other;
    }
    return _encoded.compareTo(other._encoded) >= 0 ? this : other;
  }

  @override
  bool operator ==(Object other) =>
      other is AamaalItem && other.id == id && other._encoded == _encoded;

  @override
  int get hashCode => Object.hash(id, _encoded);
}

/// One day's ticks.
///
/// Each is the time it was last changed, in seconds since 1970: positive
/// when ticked, negative when the tick was taken back. Keeping the second
/// is what stops an old tick, saved offline on another device, from coming
/// back after it was undone.
@immutable
class AamaalDay {
  AamaalDay({Map<String, int> marks = const {}, this.planned = 0})
    : marks = Map.unmodifiable(marks);

  static AamaalDay fromJson(dynamic value) {
    if (value is! Map) return AamaalDay();
    final marks = <String, int>{};
    value.forEach((key, mark) {
      if (key != _plannedKey && mark is int && mark != 0) marks['$key'] = mark;
    });
    return AamaalDay(marks: marks, planned: _int(value[_plannedKey]));
  }

  /// No item's id starts with this.
  static const String _plannedKey = '#';

  final Map<String, int> marks;

  /// How many things were on the list when the day was last changed, so that
  /// adding something next month does not make this day look incomplete.
  final int planned;

  bool isDone(String id) => (marks[id] ?? 0) > 0;

  int get doneCount => marks.values.where((mark) => mark > 0).length;

  int get _lastChange =>
      marks.values.fold(0, (latest, mark) => math.max(latest, mark.abs()));

  AamaalDay withMark(
    String id, {
    required bool done,
    required int at,
    required int planned,
  }) {
    // After the change it replaces, even one dated by a clock running ahead.
    final stamp = math.max(at, (marks[id]?.abs() ?? 0) + 1);
    return AamaalDay(
      marks: {...marks, id: done ? stamp : -stamp},
      planned: planned,
    );
  }

  AamaalDay merge(AamaalDay other) {
    final merged = Map<String, int>.of(marks);
    other.marks.forEach((id, mark) {
      final mine = merged[id];
      if (mine == null ||
          mark.abs() > mine.abs() ||
          (mark.abs() == mine.abs() && mark > mine)) {
        merged[id] = mark;
      }
    });
    final change = _lastChange.compareTo(other._lastChange);
    return AamaalDay(
      marks: merged,
      planned: change == 0
          ? math.max(planned, other.planned)
          : (change > 0 ? planned : other.planned),
    );
  }

  Map<String, int> toJson() => {
    if (planned > 0) _plannedKey: planned,
    for (final id in marks.keys.toList()..sort()) id: marks[id]!,
  };

  @override
  bool operator ==(Object other) =>
      other is AamaalDay &&
      other.planned == planned &&
      mapEquals(other.marks, marks);

  @override
  int get hashCode => Object.hash(
    planned,
    Object.hashAllUnordered(
      marks.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// The reader's whole checklist: what is on it, and what was ticked when.
///
/// Every part carries the time it was last changed, so two copies [merge]
/// into one without either being "the" copy: in any order, any number of
/// times, with the same result. That is all syncing needs - no queue of
/// operations, and nothing to replay after a dropped connection.
@immutable
class DailyAamaal {
  DailyAamaal({
    Map<String, AamaalItem> items = const {},
    List<String> order = const [],
    this.orderedAt = 0,
    this.prayersHidden = false,
    this.prayersHiddenAt = 0,
    Map<String, AamaalDay> days = const {},
  }) : items = Map.unmodifiable(items),
       order = List.unmodifiable(order),
       days = Map.unmodifiable(days);

  /// Changed only if an older build could no longer read what is stored.
  static const int version = 1;

  static final DailyAamaal empty = DailyAamaal();

  /// A new list. Stamped 0 throughout, so merging it into a list the reader
  /// already keeps in their account changes none of their choices.
  factory DailyAamaal.starter() => DailyAamaal(
    items: {for (final id in defaultAamaalIds) id: AamaalItem(id: id)},
    order: defaultAamaalIds,
  );

  factory DailyAamaal.fromJson(dynamic value) {
    if (value is! Map) return empty;
    final items = <String, AamaalItem>{};
    if (value['items'] case final Map raw) {
      raw.forEach((key, item) {
        final parsed = AamaalItem.fromJson('$key', item);
        if (parsed != null) items[parsed.id] = parsed;
      });
    }
    final days = <String, AamaalDay>{};
    if (value['days'] case final Map raw) {
      raw.forEach((key, day) {
        if (parseActivityDay('$key') == null) return;
        final parsed = AamaalDay.fromJson(day);
        if (parsed.marks.isNotEmpty) days['$key'] = parsed;
      });
    }
    return DailyAamaal(
      items: items,
      order: [
        if (value['order'] case final List raw)
          for (final id in raw) '$id',
      ],
      orderedAt: _int(value['orderAt']),
      prayersHidden: value['hide'] == 1,
      prayersHiddenAt: _int(value['hideAt']),
      days: days,
    );
  }

  /// By id, removed ones included.
  final Map<String, AamaalItem> items;
  final List<String> order;
  final int orderedAt;

  /// Whether the five prayers are off the list for now - for days they are
  /// not prayed, without having to remove and re-add them.
  final bool prayersHidden;
  final int prayersHiddenAt;

  /// By local `yyyy-MM-dd`.
  final Map<String, AamaalDay> days;

  /// Whether the reader has ever set up a list.
  bool get isStarted => items.isNotEmpty;

  /// What is on the list, in the reader's order; hidden prayers included.
  List<AamaalItem> get list {
    final ordered = [
      ...order,
      ...items.keys.where((id) => !order.contains(id)).toList()..sort(),
    ];
    final seen = <String>{};
    return [
      for (final id in ordered)
        if (seen.add(id))
          if (items[id] case final item? when !item.removed && item.isKnown)
            item,
    ];
  }

  AamaalDay day(DateTime date) => days[activityDayKey(date)] ?? AamaalDay();

  /// What to show for [date]: what is on the list for that weekday, and
  /// anything ticked that day that has since been hidden or removed.
  List<AamaalItem> itemsOn(DateTime date) {
    final marks = day(date);
    final due = [
      for (final item in list)
        if (_isDue(item, date) || marks.isDone(item.id)) item,
    ];
    return [
      ...due,
      for (final id in marks.marks.keys.toList()..sort())
        if (marks.isDone(id))
          if (items[id] case final item? when item.removed && item.isKnown)
            item,
    ];
  }

  bool _isDue(AamaalItem item, DateTime date) =>
      item.isForWeekday(date.weekday) && !(prayersHidden && item.isPrayer);

  /// How much of [date] is done. For the [current] day that is against the
  /// list as it stands; for a past one, against the list as it was then.
  ({int done, int total}) progressOn(DateTime date, {bool current = false}) {
    final day = this.day(date);
    final shown = itemsOn(date);
    if (current || day.planned == 0) {
      return (
        done: shown.where((item) => day.isDone(item.id)).length,
        total: shown.length,
      );
    }
    final done = day.doneCount;
    return (done: done, total: math.max(done, day.planned));
  }

  DailyAamaal _copyWith({
    Map<String, AamaalItem>? items,
    List<String>? order,
    int? orderedAt,
    bool? prayersHidden,
    int? prayersHiddenAt,
    Map<String, AamaalDay>? days,
  }) => DailyAamaal(
    items: items ?? this.items,
    order: order ?? this.order,
    orderedAt: orderedAt ?? this.orderedAt,
    prayersHidden: prayersHidden ?? this.prayersHidden,
    prayersHiddenAt: prayersHiddenAt ?? this.prayersHiddenAt,
    days: days ?? this.days,
  );

  DailyAamaal mark(
    String id,
    DateTime date, {
    required bool done,
    required DateTime now,
  }) {
    final key = activityDayKey(date);
    final current = days[key] ?? AamaalDay();
    if (current.isDone(id) == done) return this;
    final marked = current.withMark(
      id,
      done: done,
      at: _seconds(now),
      planned: 0,
    );
    final next = _copyWith(days: {...days, key: marked});
    // Counted with the mark in place: ticking a hidden prayer lists it.
    return next._copyWith(
      days: {
        ...next.days,
        key: AamaalDay(marks: marked.marks, planned: next.itemsOn(date).length),
      },
    );
  }

  /// Puts [item] on the list, at the end if it is not there yet.
  DailyAamaal put(AamaalItem item, DateTime now) {
    final existing = items[item.id];
    final onList = existing != null && !existing.removed;
    final next = _copyWith(
      items: {
        ...items,
        item.id: item.copyWith(
          removed: false,
          changedAt: _after(now, existing?.changedAt),
        ),
      },
    );
    if (onList) return next;
    return next.reorder([
      for (final other in list)
        if (other.id != item.id) other.id,
      item.id,
    ], now);
  }

  DailyAamaal remove(String id, DateTime now) {
    final existing = items[id];
    if (existing == null || existing.removed) return this;
    return _copyWith(
      items: {
        ...items,
        id: existing.copyWith(
          removed: true,
          changedAt: _after(now, existing.changedAt),
        ),
      },
    );
  }

  DailyAamaal reorder(List<String> ids, DateTime now) =>
      _copyWith(order: ids, orderedAt: _after(now, orderedAt));

  DailyAamaal hidePrayers(bool hidden, DateTime now) => hidden == prayersHidden
      ? this
      : _copyWith(
          prayersHidden: hidden,
          prayersHiddenAt: _after(now, prayersHiddenAt),
        );

  DailyAamaal merge(DailyAamaal other) {
    final mergedItems = Map<String, AamaalItem>.of(items);
    other.items.forEach((id, item) {
      mergedItems[id] = mergedItems[id]?.latest(item) ?? item;
    });
    final mergedDays = Map<String, AamaalDay>.of(days);
    other.days.forEach((key, day) {
      mergedDays[key] = mergedDays[key]?.merge(day) ?? day;
    });
    final byOrder = orderedAt != other.orderedAt
        ? orderedAt.compareTo(other.orderedAt)
        : order.join('\n').compareTo(other.order.join('\n'));
    final byHidden = prayersHiddenAt != other.prayersHiddenAt
        ? prayersHiddenAt.compareTo(other.prayersHiddenAt)
        : (prayersHidden ? 1 : 0).compareTo(other.prayersHidden ? 1 : 0);
    return DailyAamaal(
      items: mergedItems,
      order: byOrder >= 0 ? order : other.order,
      orderedAt: math.max(orderedAt, other.orderedAt),
      prayersHidden: byHidden >= 0 ? prayersHidden : other.prayersHidden,
      prayersHiddenAt: math.max(prayersHiddenAt, other.prayersHiddenAt),
      days: mergedDays,
    );
  }

  /// What a list kept while signed out brings to the account signed in to:
  /// its items and ticks. Not what was removed or unticked - those were the
  /// guest's own, never the account's - nor its order, which counts only
  /// for an account that has none.
  DailyAamaal forImport() => DailyAamaal(
    items: {
      for (final item in items.values)
        if (!item.removed) item.id: item,
    },
    order: order,
    orderedAt: math.min(orderedAt, 1),
    prayersHidden: prayersHidden,
    prayersHiddenAt: math.min(prayersHiddenAt, 1),
    days: {
      for (final MapEntry(:key, value: day) in days.entries)
        if (day.doneCount > 0)
          key: AamaalDay(
            marks: {
              for (final MapEntry(key: id, value: mark) in day.marks.entries)
                if (mark > 0) id: mark,
            },
            planned: day.planned,
          ),
    },
  );

  /// Without days past [aamaalRetentionDays], nor the oldest of a long list
  /// of removed items.
  DailyAamaal pruned(DateTime now) {
    // Keys sort as dates do.
    final oldest = activityDayKey(
      DateTime(now.year, now.month, now.day - aamaalRetentionDays),
    );
    final removed = items.values.where((item) => item.removed).toList()
      ..sort((a, b) {
        final byTime = b.changedAt.compareTo(a.changedAt);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    final forgotten = {
      for (final item in removed.skip(_maxRemovedItems)) item.id,
    };
    if (forgotten.isEmpty && !days.keys.any((k) => k.compareTo(oldest) < 0)) {
      return this;
    }
    return _copyWith(
      items: {
        for (final item in items.values)
          if (!forgotten.contains(item.id)) item.id: item,
      },
      days: {
        for (final entry in days.entries)
          if (entry.key.compareTo(oldest) >= 0) entry.key: entry.value,
      },
    );
  }

  Map<String, Object> toJson() => {
    'items': {
      for (final id in items.keys.toList()..sort()) id: items[id]!.toJson(),
    },
    'order': order,
    if (orderedAt != 0) 'orderAt': orderedAt,
    if (prayersHidden) 'hide': 1,
    if (prayersHiddenAt != 0) 'hideAt': prayersHiddenAt,
    'days': {
      for (final key in days.keys.toList()..sort()) key: days[key]!.toJson(),
    },
  };

  @override
  bool operator ==(Object other) =>
      other is DailyAamaal &&
      other.orderedAt == orderedAt &&
      other.prayersHidden == prayersHidden &&
      other.prayersHiddenAt == prayersHiddenAt &&
      listEquals(other.order, order) &&
      mapEquals(other.items, items) &&
      mapEquals(other.days, days);

  @override
  int get hashCode => Object.hash(
    orderedAt,
    prayersHidden,
    prayersHiddenAt,
    Object.hashAll(order),
    Object.hashAllUnordered(items.values),
    Object.hashAllUnordered(days.values),
  );
}

int _seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

/// [now], or just after [previous] when that was dated later by a device
/// whose clock runs ahead.
int _after(DateTime now, int? previous) =>
    math.max(_seconds(now), (previous ?? 0) + 1);

int _int(dynamic value) => value is int ? value : 0;
