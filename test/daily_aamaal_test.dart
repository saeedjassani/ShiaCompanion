import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/models/daily_aamaal.dart';

final _day = DateTime(2026, 12, 24); // a Thursday
DateTime _at(int hour, [int minute = 0, int second = 0]) =>
    DateTime(2026, 12, 24, hour, minute, second);

DailyAamaal _tick(DailyAamaal s, String id, DateTime now, [bool done = true]) =>
    s.mark(id, _day, done: done, now: now);

/// Both ways round, twice over: one result, whatever the order.
DailyAamaal _merged(DailyAamaal a, DailyAamaal b) {
  final merged = a.merge(b);
  expect(b.merge(a), merged);
  expect(merged.merge(a), merged);
  expect(merged.merge(b), merged);
  return merged;
}

void main() {
  final starter = DailyAamaal.starter();

  test('a new list has the five prayers and three more, none ticked', () {
    expect([for (final i in starter.itemsOn(_day)) i.id], defaultAamaalIds);
    expect(starter.progressOn(_day, current: true), (done: 0, total: 8));
    expect(DailyAamaal.empty.isStarted, isFalse);
  });

  test('ticks and unticks', () {
    var s = _tick(starter, aamaalFajr, _at(6));
    expect(s.day(_day).isDone(aamaalFajr), isTrue);
    expect(s.progressOn(_day, current: true), (done: 1, total: 8));
    // In the same second, as a mistaken tap is.
    s = _tick(s, aamaalFajr, _at(6), false);
    expect(s.day(_day).isDone(aamaalFajr), isFalse);
    expect(_tick(s, aamaalFajr, _at(6), false), same(s));
  });

  test('survives being stored', () {
    var s = _tick(starter, aamaalFajr, _at(6));
    s = _tick(s, aamaalZuhr, _at(13));
    s = _tick(s, aamaalZuhr, _at(14), false);
    s = s
        .put(
          AamaalItem(id: 'c:1', name: 'والدین کو فون', weekdays: const {5}),
          _at(15),
        )
        .remove(aamaalDua, _at(16))
        .hidePrayers(true, _at(17));
    expect(DailyAamaal.fromJson(jsonDecode(jsonEncode(s.toJson()))), s);
  });

  test('drops what it cannot read instead of failing', () {
    final s = DailyAamaal.fromJson({
      'items': {'fajr': {}, 'isha': 3, 'future': {}},
      'order': 'x',
      'days': {
        '2026-12-24': {'fajr': 5, 'asr': 'x'},
        'nonsense': {'fajr': 5},
        '2026-12-25': 7,
      },
    });
    // An item from a newer version is kept, only not listed.
    expect(s.items.keys, {'fajr', 'future'});
    expect([for (final i in s.list) i.id], ['fajr']);
    expect(s.days.keys, ['2026-12-24']);
    expect(DailyAamaal.fromJson('x'), DailyAamaal.empty);
  });

  group('merging two devices', () {
    test('keeps the ticks of both', () {
      final s = _merged(
        _tick(starter, aamaalFajr, _at(6)),
        _tick(starter, aamaalZuhr, _at(13)),
      );
      expect(s.day(_day).isDone(aamaalFajr), isTrue);
      expect(s.day(_day).isDone(aamaalZuhr), isTrue);
    });

    test('a tick taken back does not return with an older copy', () {
      final offline = _tick(starter, aamaalFajr, _at(6));
      final undone = _tick(offline, aamaalFajr, _at(7), false);
      expect(_merged(offline, undone).day(_day).isDone(aamaalFajr), isFalse);
      final again = _tick(undone, aamaalFajr, _at(8));
      expect(_merged(undone, again).day(_day).isDone(aamaalFajr), isTrue);
    });

    test('an untick here wins over a tick from a clock running ahead', () {
      final ahead = _tick(starter, aamaalFajr, _at(23));
      final undone = _tick(ahead, aamaalFajr, _at(7), false);
      expect(_merged(ahead, undone).day(_day).isDone(aamaalFajr), isFalse);
    });

    test('keeps an item added on each, and one removed stays removed', () {
      final a = starter.put(AamaalItem(id: 'z:E18'), _at(9));
      final b = starter
          .put(AamaalItem(id: 'c:1', name: 'x'), _at(10))
          .remove(aamaalQuran, _at(11));
      final ids = [for (final i in _merged(a, b).list) i.id];
      expect(ids, containsAll(['z:E18', 'c:1']));
      expect(ids, isNot(contains(aamaalQuran)));
    });

    test('the later order and the later hiding of prayers win', () {
      final a = starter
          .reorder(defaultAamaalIds.reversed.toList(), _at(9))
          .hidePrayers(true, _at(9));
      final b = starter
          .reorder(defaultAamaalIds, _at(10))
          .hidePrayers(true, _at(8))
          .hidePrayers(false, _at(10));
      final s = _merged(a, b);
      expect(s.order, defaultAamaalIds);
      expect(s.prayersHidden, isFalse);
    });

    test('three devices agree whatever the order', () {
      final a = _tick(starter, aamaalFajr, _at(6)).remove(aamaalDua, _at(7));
      final b = _tick(
        starter,
        aamaalFajr,
        _at(8),
        true,
      ).put(AamaalItem(id: 'z:E31', weekdays: const {4}), _at(8));
      final c = _tick(
        _tick(starter, aamaalFajr, _at(7)),
        aamaalFajr,
        _at(9),
        false,
      );
      final expected = a.merge(b).merge(c);
      expect(c.merge(a).merge(b), expected);
      expect(b.merge(c).merge(a), expected);
      expect(a.merge(b.merge(c)), expected);
    });
  });

  group('importing what a guest kept', () {
    test('brings ticks and items, but undoes nothing in the account', () {
      final account = _tick(starter, aamaalZuhr, _at(13))
          .remove(aamaalTasbih, _at(9))
          .reorder(defaultAamaalIds.reversed.toList(), _at(9));
      var guest = _tick(starter, aamaalFajr, _at(20));
      guest = _tick(
        _tick(guest, aamaalZuhr, _at(20)),
        aamaalZuhr,
        _at(21),
        false,
      );
      guest = guest
          .remove(aamaalQuran, _at(20))
          .put(AamaalItem(id: 'c:1', name: 'x'), _at(20))
          .hidePrayers(true, _at(20));

      final s = account.merge(guest.forImport());
      expect(s.day(_day).isDone(aamaalFajr), isTrue);
      expect(s.day(_day).isDone(aamaalZuhr), isTrue);
      expect(s.prayersHidden, isTrue, reason: 'the account never chose');
      final ids = [for (final i in s.list) i.id];
      expect(ids, containsAll([aamaalQuran, 'c:1']));
      expect(ids, isNot(contains(aamaalTasbih)));
      expect(ids.first, aamaalDua, reason: "the account's own order");
    });

    test('is the whole list for an account that has none', () {
      final guest = _tick(starter, aamaalFajr, _at(20));
      final s = DailyAamaal.empty.merge(guest.forImport());
      expect([for (final i in s.list) i.id], defaultAamaalIds);
      expect(s.day(_day).isDone(aamaalFajr), isTrue);
    });
  });

  group('a day', () {
    test('lists only what is for its weekday', () {
      final s = starter.put(
        AamaalItem(id: 'z:E31', weekdays: const {DateTime.thursday}),
        _at(9),
      );
      bool listed(DateTime day) => s.itemsOn(day).any((i) => i.id == 'z:E31');
      expect(listed(_day), isTrue);
      expect(listed(DateTime(2026, 12, 25)), isFalse);
    });

    test('without the prayers while they are hidden, but any ticked', () {
      final s = _tick(starter, aamaalFajr, _at(6)).hidePrayers(true, _at(9));
      expect(
        [for (final i in s.itemsOn(_day)) i.id],
        [aamaalFajr, aamaalTasbih, aamaalQuran, aamaalDua],
      );
      expect(s.progressOn(_day, current: true), (done: 1, total: 4));
    });

    test('that has passed is measured by its own list, not today\'s', () {
      var s = starter;
      for (final id in defaultAamaalIds) {
        s = _tick(s, id, _at(20));
      }
      s = s.put(AamaalItem(id: 'z:E18'), DateTime(2026, 12, 30));
      expect(s.progressOn(_day), (done: 8, total: 8));
    });

    test('still shows something ticked and since removed', () {
      final s = _tick(starter, aamaalDua, _at(9)).remove(aamaalDua, _at(10));
      expect(s.itemsOn(_day).last.id, aamaalDua);
      expect(
        s.itemsOn(DateTime(2026, 12, 25)).any((i) => i.id == aamaalDua),
        isFalse,
      );
    });
  });

  test('removing and putting back restores the choice of days', () {
    final item = AamaalItem(id: 'z:E31', weekdays: const {4});
    final s = starter.put(item, _at(9)).remove(item.id, _at(10));
    expect(s.list.any((i) => i.id == item.id), isFalse);
    expect(
      s.put(item, _at(10)).list.singleWhere((i) => i.id == item.id).weekdays,
      {4},
    );
  });

  test('a year of ticks stays small, and older days go', () {
    var s = starter;
    for (var i = 0; i < 500; i++) {
      final day = DateTime(2025, 8, 11 + i);
      for (final id in defaultAamaalIds) {
        s = s.mark(id, day, done: true, now: day.add(const Duration(hours: 9)));
      }
    }
    final pruned = s.pruned(DateTime(2025, 8, 11 + 499));
    expect(pruned.days, hasLength(aamaalRetentionDays + 1));
    // Firestore's limit is 1 MiB a document.
    expect(jsonEncode(pruned.toJson()).length, lessThan(100 * 1024));
    expect(pruned.pruned(DateTime(2025, 8, 11 + 499)), same(pruned));
  });
}
