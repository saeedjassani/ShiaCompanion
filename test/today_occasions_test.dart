import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/pages/home/today_section.dart';
import 'package:shia_companion/services/session_refresh_service.dart';
import 'package:shia_companion/utils/hijri_date.dart';
import 'package:shia_companion/utils/lunar_date_matcher.dart';
import 'package:shia_companion/utils/recitation_ranking.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/todays_recitation.dart';

/// The civil day of [day] [month] 1448, in Umm al-Qura as published.
DateTime _civil(int month, int day) {
  for (var i = 0; i < 400; i++) {
    final date = DateTime(2026, 6, 1 + i);
    final hijri = hijriForCivilDate(date);
    if (hijri.hYear == 1448 && hijri.hMonth == month && hijri.hDay == day) {
      return date;
    }
  }
  throw StateError('no $day/$month 1448');
}

/// Home's cards at noon of the day, and on the evening and in the small
/// hours of the night leading into it. No location: the night is 16:00-8:00.
List<String> _at(DateTime now) => [
  for (final pick in todayPicks(buildTodaysRecitationGroups(now: now)))
    pick.entry.uid,
];
List<String> _noon(int month, int day) =>
    _at(_civil(month, day).add(const Duration(hours: 12)));
DateTime _eve(int month, int day) {
  final date = _civil(month, day);
  return DateTime(date.year, date.month, date.day - 1, 21);
}

List<String> _evening(int month, int day) => _at(_eve(month, day));
List<String> _smallHours(int month, int day) =>
    _at(_civil(month, day).add(const Duration(hours: 3)));

/// A place at Karbala's latitude whose sun keeps this machine's clock, so
/// Maghrib is known and falls in the evening in any time zone.
void _locate() {
  lat = 32.6;
  long = DateTime(2026, 12, 25).timeZoneOffset.inMinutes / 4;
}

/// What Home's Today shows from Rajab to Eid, with the app's own index.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(const {});
    await SP.init();
    lat = null;
    long = null;
    hijriDate = 0;
    useHijriMonthStarts(const {});
    await SessionRefreshService.loadItemsFromAssets();
  });

  const rajab = ['X19|X5', 'X4', 'X3', 'X2'];
  const shaban = ['Y3', 'Y4', 'Y2'];

  test(
    '13 Rajab is over on the 15th, with the White Nights prayer instead',
    () {
      // A reader's report: "Thirteenth of Rajab" showed on the 15th's night.
      expect(_noon(7, 13).take(3), ['G51', 'G2', 'X11']);
      expect(_evening(7, 13).first, 'X11');
      for (final cards in [_smallHours(7, 14), _evening(7, 15), _noon(7, 15)]) {
        expect(cards, isNot(contains('X11')));
      }
      expect(_smallHours(7, 14).first, 'X21|X11');
      expect(_evening(7, 15), containsAllInOrder(['X12', 'X13', 'X21|X11']));
      expect(_noon(7, 15), containsAllInOrder(['X14', 'G73', 'X12', 'X10']));
    },
  );

  test('Rajab leads with what readers open, Ya Man Arjuhu first', () {
    // The month's first two, the ziyarat of the day, the month's rest, then
    // every day's.
    expect(_noon(7, 18), [
      ...rajab.take(2),
      'L3',
      ...rajab.skip(2),
      'G4',
      'E18',
      'G6',
    ]);
    expect(_noon(7, 25).take(4), ['G67', ...rajab.take(2), 'L3']);
    expect(_evening(7, 27).take(3), ['X15', 'X17', 'AK19']);
    expect(_noon(7, 27).take(3), ['X18', 'X17', 'G50']);
    expect(_noon(7, 29).first, 'X10');
  });

  test('Shaban begins at Maghrib, with its salawat and munajat', () {
    final eve = _evening(8, 1);
    expect(eve.first, 'Y5');
    expect(eve, containsAllInOrder(shaban));
    expect(eve.toSet().intersection(rajab.toSet()), isEmpty);
    expect(eve, isNot(contains('X20|X5')));
    expect(_noon(8, 3).take(6), ['Y7', 'G54', 'Y3', 'Y4', 'M3', 'Y2']);
    expect(_evening(8, 15).take(7), [
      'Y9',
      'E31',
      'Y11',
      'G1',
      'F11',
      'G74',
      'X21|X11',
    ]);
    expect(_noon(8, 15).take(3), ['G72', 'Y11', 'G1']);
    expect(_noon(8, 20).take(3), ['Y13|Y10', 'Y3', 'Y4']);
    expect(_noon(8, 20), containsAllInOrder(shaban));
  });

  test('Ramazan: Iftitah in the evening, suhoor\'s duas after midnight', () {
    expect(_evening(9, 5).where((uid) => uid.startsWith('AA')), [
      'AA5',
      'AA10',
      'AA50|AA3',
      'AA14',
      'AA11',
      'AA15',
    ]);
    expect(_smallHours(9, 5).where((uid) => uid.startsWith('AA')), [
      'AA14',
      'AA11',
      'AA12',
      'AA13',
      'AA17',
      'AA5',
    ]);
    expect(_noon(9, 5).take(3), ['Z6', 'AA5', 'AA50|AA3']);
    // The day's short dua is no reason to hide the every-day cards.
    expect(_noon(9, 5), containsAll(['G4', 'E18', 'G6']));
  });

  test('weekday recitations keep to their civil weekday up to Eid, however '
      'the Hijri date is moved', () {
    const ziyarats = ['M3', 'N3', 'O3', 'Q3', 'J3', 'K3', 'L3'];
    _locate();
    addTearDown(() {
      lat = long = null;
      hijriDate = 0;
    });
    for (hijriDate = -2; hijriDate <= 2; hijriDate++) {
      for (
        var day = DateTime(2027);
        day.isBefore(DateTime(2027, 3, 12));
        day = DateTime(day.year, day.month, day.day + 1)
      ) {
        for (final hour in const [3, 12, 21]) {
          final now = DateTime(day.year, day.month, day.day, hour);
          final cards = _at(now);
          final reason = '$now, moved $hijriDate';
          expect(cards.where(ziyarats.contains), [
            ziyarats[day.weekday - 1],
          ], reason: reason);
          // Until Friday's Maghrib, and never on Saturday.
          expect(
            cards.contains('E26'),
            day.weekday == DateTime.friday && hour != 21,
            reason: reason,
          );
        }
      }
    }
  });

  test('Ramazan\'s own days and nights', () {
    expect(_evening(9, 1).first, 'AA20');
    for (final day in [13, 14, 15]) {
      expect(_evening(9, day).first, 'E28', reason: '$day Ramazan');
      expect(_noon(9, day).first, 'E28', reason: '$day Ramazan');
    }
    expect(_evening(9, 19).take(4), ['E29', 'AA30', 'AA29', 'G14']);
    expect(_evening(9, 21).take(4), ['E29', 'AA31', 'AA29', 'G14']);
    expect(_noon(9, 21).take(2), ['G51', 'G2']);
    expect(_evening(9, 23).take(8), [
      'E29',
      'AA34',
      'AA29',
      'G14',
      'A33',
      'A34',
      'A48',
      'AA35',
    ]);
    final eidEve = _evening(10, 1);
    expect(eidEve.first, 'AD1');
    expect(eidEve, isNot(contains('AA5')));
    expect(_noon(10, 1).take(2), ['AD4', 'AD3']);
  });

  test('a day\'s acts end at its Maghrib, its ziyarat stays the evening', () {
    // Without a location the day is left whole (4 pm is a guess).
    _locate();
    addTearDown(() => lat = long = null);
    final evening = _evening(7, 16);
    expect(evening, containsAll(['G73', 'X13', 'G74']));
    for (final uid in ['X14', 'X12', 'X10']) {
      expect(evening, isNot(contains(uid)), reason: uid);
    }
    expect(_evening(9, 6), isNot(contains('Z6')));
  });

  test('the week: what comes with its ziyarat, and when each ends', () {
    // 21 June 2026 was a Sunday, in Muharram.
    _locate();
    addTearDown(() => lat = long = null);
    List<String> weekdays(int day, int hour) => [
      for (final uid in _at(DateTime(2026, 6, day, hour)))
        if (uid.contains(RegExp(r'^[J-Q]\d')) ||
            const {'E24', 'E31', 'E34', 'E26'}.contains(uid))
          uid,
    ];

    // Tawassul and Kumayl are opened more than the ziyarat of their day, and
    // it more than Nudba and Simat.
    expect(weekdays(23, 12), ['E24', 'N3']);
    expect(weekdays(25, 12), ['E31', 'Q3']);
    expect(weekdays(26, 12), ['J3', 'E34', 'E26']);

    // Tawassul is most recited on Tuesday evening, and Kumayl through
    // Thursday's night to Fajr; Nudba and Simat end with Friday's daytime.
    expect(weekdays(23, 22), ['E24', 'N3']);
    expect(weekdays(25, 22), ['E31', 'Q3']);
    expect(weekdays(26, 1), ['E31', 'J3', 'E34', 'E26']);
    expect(weekdays(26, 22), ['J3']);
  });

  test('every day from Rajab to Eid has cards, none twice', () {
    for (final (month, days) in [(7, 29), (8, 29), (9, 29), (10, 1)]) {
      for (var day = 1; day <= days; day++) {
        for (final cards in [
          _evening(month, day),
          _smallHours(month, day),
          _noon(month, day),
        ]) {
          expect(cards.length, inInclusiveRange(3, 20), reason: '$day/$month');
          expect(cards.toSet().length, cards.length, reason: '$day/$month');
        }
      }
    }
  });

  test('a title that names one day of the month is tagged only that day', () {
    const words = {'first': 1, 'third': 3, 'thirteenth': 13, 'fifteenth': 15};
    final ordinal = RegExp(
      r'\b(?:(first|third|thirteenth|fifteenth)|(\d{1,2})(?:st|nd|rd|th))\b',
      caseSensitive: false,
    );
    final date = RegExp(r'^N?\d\d-(\d\d)$');
    var checked = 0;
    itemMetadata.forEach((uid, value) {
      final title = '${items[uid]}';
      // "Last" is the 29th or 30th; the others name a run of days.
      if (title.contains(RegExp('Last|First Ten|th to '))) return;
      final named = {
        for (final match in ordinal.allMatches(title))
          words[match.group(1)?.toLowerCase()] ?? int.parse(match.group(2)!),
      };
      if (named.isEmpty) return;
      for (final pattern in lunarPatternsFrom((value as Map)['day'])) {
        final tagged = date.firstMatch(pattern)?.group(1);
        if (tagged == null) continue;
        checked++;
        expect(
          named,
          contains(int.parse(tagged)),
          reason: '$uid $title: $pattern',
        );
      }
    });
    expect(checked, greaterThan(50));
  });

  test('every ranked recitation is one the index has', () {
    for (final uid in [...rankedRecitations, ...suhoorRecitations]) {
      expect(items, contains(uid));
    }
    expect(rankedRecitations.toSet().length, rankedRecitations.length);
  });
}
