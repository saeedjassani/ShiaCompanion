import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/utils/calendar_events.dart';
import 'package:shia_companion/utils/calendar_tradition.dart';
import 'package:shia_companion/utils/prayer_calculation_method.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

void main() {
  final english = (json.decode(
    File('assets/events.json').readAsStringSync(),
  ) as Map).cast<String, dynamic>();
  // The events remembered on different days in different places, by the
  // events.json days they fall on.
  const split = {
    "Imam Reza's martyrdom": ['02-17', '02-29', '11-23'],
    "Imam Hadi's birth": ['07-02', '07-05', '12-15'],
    "Imam Sajjad's birth": ['05-15', '08-05'],
    "Lady Zainab's birth": ['05-05', '08-01'],
    "Abu Talib's death": ['07-26', '09-07'],
    "Lady Masuma's death": ['03-04', '04-10'],
  };

  group('events.json traditions', () {
    final known = {
      for (final tradition in CalendarTradition.values)
        if (tradition != CalendarTradition.all) tradition.storageId,
    };

    test('mark exactly the split events\' days', () {
      expect(
        {
          for (final MapEntry(:key, :value) in english.entries)
            if ((value as Map).containsKey('traditions')) key,
        },
        {for (final days in split.values) ...days},
      );
    });

    test('name only known traditions', () {
      for (final MapEntry(:key, :value) in english.entries) {
        final traditions = (value as Map)['traditions'];
        if (traditions == null) continue;
        expect(traditions, isA<List>(), reason: key);
        for (final tradition in traditions as List) {
          expect(known, contains(tradition), reason: '$key: $tradition');
        }
      }
    });

    for (final tradition in [
      CalendarTradition.subcontinent,
      CalendarTradition.iranIraq,
    ]) {
      test('${tradition.storageId} dates each split event once', () {
        final kept = CalendarEvents.inTradition(english, tradition);
        for (final MapEntry(key: event, value: days) in split.entries) {
          expect(days.where(kept.containsKey), hasLength(1), reason: event);
        }
      });
    }

    test('every date keeps every day', () {
      expect(
        CalendarEvents.inTradition(english, CalendarTradition.all),
        same(english),
      );
    });

    test('a day without traditions is kept in each', () {
      final events = {
        '01-10': {'content': 'Ashura', 'color': 0},
        '02-17': {
          'content': 'Martyrdom',
          'color': 0,
          'traditions': ['subcontinent'],
        },
        '02-29': {
          'content': 'Martyrdom',
          'color': 0,
          'traditions': ['iran_iraq'],
        },
        '11-23': {'content': 'Martyrdom', 'color': 0, 'traditions': []},
      };
      expect(
        CalendarEvents.inTradition(events, CalendarTradition.subcontinent).keys,
        ['01-10', '02-17'],
      );
      expect(
        CalendarEvents.inTradition(events, CalendarTradition.iranIraq).keys,
        ['01-10', '02-29'],
      );
      expect(
        CalendarEvents.inTradition(events, CalendarTradition.all).keys,
        events.keys,
      );
    });
  });

  group('CalendarTradition', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      resetPrayerCalculationMethodForTest();
      resetCalendarTraditionForTest();
    });

    test('Automatic goes by the prayer location\'s country', () {
      expect(
        CalendarTradition.defaultFor('IN'),
        CalendarTradition.subcontinent,
      );
      expect(
        CalendarTradition.defaultFor('PK'),
        CalendarTradition.subcontinent,
      );
      expect(CalendarTradition.defaultFor('IQ'), CalendarTradition.iranIraq);
      expect(CalendarTradition.defaultFor('GB'), CalendarTradition.iranIraq);
      expect(CalendarTradition.defaultFor(''), CalendarTradition.all);
      expect(CalendarTradition.defaultFor(null), CalendarTradition.all);
    });

    test('follows the country until a choice is saved', () async {
      restoreCalendarTradition();
      expect(calendarTradition.value, CalendarTradition.all);

      await setPrayerLocationCountry('IN');
      expect(updateCalendarTradition(), isTrue);
      expect(calendarTradition.value, CalendarTradition.subcontinent);

      expect(
        await setCalendarTraditionChoice(CalendarTradition.iranIraq),
        isTrue,
      );
      expect(SP.prefs.getString(calendarTraditionKey), 'iran_iraq');
      await setPrayerLocationCountry('BD');
      expect(updateCalendarTradition(), isFalse);
      expect(calendarTradition.value, CalendarTradition.iranIraq);

      expect(await setCalendarTraditionChoice(null), isTrue);
      expect(SP.prefs.containsKey(calendarTraditionKey), isFalse);
      expect(calendarTradition.value, CalendarTradition.subcontinent);
    });

    test('restores a saved choice, and ignores one it doesn\'t know', () async {
      SharedPreferences.setMockInitialValues({
        calendarTraditionKey: 'subcontinent',
      });
      await SP.init();
      restoreCalendarTradition();
      expect(calendarTraditionChoice, CalendarTradition.subcontinent);

      SharedPreferences.setMockInitialValues({calendarTraditionKey: 'mars'});
      await SP.init();
      restoreCalendarTradition();
      expect(calendarTraditionChoice, isNull);
    });
  });
}
