import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/aamaal_plan.dart';
import 'package:shia_companion/models/daily_aamaal.dart';
import 'package:shia_companion/services/aamaal_plans_repository.dart';
import 'package:shia_companion/services/daily_aamaal_store.dart';
import 'package:shia_companion/utils/aamaal_occasions.dart';
import 'package:shia_companion/utils/hijri_date.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/aamaal_plan_card.dart';

/// Dates here are Umm al-Qura's, without a location: nights run from 4 pm to
/// 8 am by the clock fallback, and a day begins at 4 am.
void main() {
  final source = jsonDecode(
    File('assets/aamaal_tracker.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final plans = AamaalPlans.fromJson(source);

  setUp(() {
    lat = long = null;
    hijriAutomatic = false;
    hijriDate = 0;
    useHijriMonthStarts(const {});
  });

  /// The civil day of [day] [month] in the Hijri year 1448.
  DateTime civil(int month, int day) {
    for (var i = 0; i < 360; i++) {
      final date = DateTime(2026, 6, 10 + i);
      final hijri = hijriForCivilDate(date);
      if (hijri.hYear == 1448 && hijri.hMonth == month && hijri.hDay == day) {
        return date;
      }
    }
    throw StateError('no $day/$month');
  }

  DateTime at(DateTime date, int hour) =>
      DateTime(date.year, date.month, date.day, hour);

  List<String> current(DateTime now) => [
    for (final occurrence in currentAamaalOccasions(plans, now))
      occurrence.plan.id,
  ];

  group('the data', () {
    Map<String, dynamic> zikr(String uid) =>
        jsonDecode(File('assets/zikr/$uid').readAsStringSync())
            as Map<String, dynamic>;
    final index = jsonDecode(
      File('assets/zikr.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final all = [
      for (final group in ['occasions', 'periods'])
        for (final plan in source[group] as List)
          for (final act in (plan as Map)['acts'] as List)
            (plan['id'] as String, (act as Map).cast<String, dynamic>()),
    ];

    test('quotes lines that are still in the app', () {
      for (final (plan, act) in all) {
        final from = act['from'] as Map;
        final uid = from['uid'] as String;
        expect(index, contains(uid), reason: '$plan/${act['id']}');
        final line = from['line'] as String?;
        if (line == null) continue;
        final entry = zikr(uid);
        final tabs = [entry['data'] ?? '', ...?entry['tabs'] as List?];
        expect(
          (tabs[from['tab'] as int? ?? 0] as String)
              .split('\n')
              .map((line) => line.trim()),
          contains(line.trim()),
          reason: '$plan/${act['id']}: its source line changed',
        );
      }
    });

    test('opens pages and tabs that exist', () {
      for (final (plan, act) in all) {
        final open = act['open'] as Map?;
        final uid = open?['uid'] ?? act['uid'];
        if (uid == null) continue;
        expect(index, contains(uid), reason: '$plan/${act['id']}');
        final entry = zikr(uid as String);
        final tabs = [
          if ((entry['data'] as String? ?? '').isNotEmpty) entry['data'],
          ...?entry['tabs'] as List?,
        ];
        final tab = open?['tab'] as int?;
        if (tab != null) {
          expect(tab, lessThan(tabs.length), reason: '$plan/${act['id']}');
        }
        if (act['ar'] case final String arabic) {
          for (final line in arabic.split('\n')) {
            expect(tabs[tab ?? 0], contains(line), reason: '$plan/$act');
          }
        }
      }
    });

    test('has unique ids, and never mixes nights with days', () {
      for (final plan in [...plans.occasions, ...plans.periods]) {
        final ids = [for (final act in plan.acts) act.id];
        expect(ids.toSet(), hasLength(ids.length), reason: plan.id);
        expect(plan.when.map((p) => p.startsWith('N')).toSet(), hasLength(1));
      }
      final ids = [for (final plan in plans.occasions) plan.id];
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('asks for no fast on an Eid, nor a daily one in Ramazan', () {
      for (final plan in plans.occasions) {
        if (plan.when.any((p) => p == '10-01' || p == '12-10')) {
          expect(
            plan.acts.where((act) => act.kind == AamaalActKind.fast),
            isEmpty,
            reason: plan.id,
          );
        }
      }
      for (final day in [
        for (var i = 1; i <= 29; i++)
          aamaalPeriodDay(
            plans.periods.firstWhere((plan) => plan.id == 'ramazan'),
            civil(9, i),
          )!,
        aamaalPeriodDay(
          plans.periods.firstWhere((plan) => plan.id == 'dhul-hijjah-ten'),
          civil(12, 10),
        )!,
      ]) {
        expect(
          day.dayActs.where((act) => act.kind == AamaalActKind.fast),
          isEmpty,
        );
      }
    });

    test("gives each day of Ramazan its own short dua, and only one", () {
      final ramazan = plans.periods.firstWhere((plan) => plan.id == 'ramazan');
      for (var day = 1; day <= 29; day++) {
        expect(
          aamaalPeriodDay(ramazan, civil(9, day))!.dayActs
              .where((act) => act.id.startsWith('short-dua-'))
              .map((act) => act.id),
          ['short-dua-$day'],
        );
      }
    });

    test('is translated in full wherever it is translated', () {
      final keys = {
        for (final group in ['occasions', 'periods'])
          for (final plan in source[group] as List) ...[
            'name.${plan['id']}',
            if ((plan as Map)['note'] != null) 'note.${plan['id']}',
          ],
        for (final (_, act) in all)
          if (act['label'] case final String label) aamaalLabelKey(label),
      };
      for (final code in aamaalPlansLanguages) {
        final translated = (jsonDecode(
          File(aamaalPlansTranslationPath(code)).readAsStringSync(),
        ) as Map).cast<String, String>();
        expect(keys.difference(translated.keys.toSet()), isEmpty, reason: code);
        expect(translated.keys.toSet().difference(keys), isEmpty, reason: code);
        expect(translated.values.every((v) => v.trim().isNotEmpty), isTrue);
      }
    });
  });

  group('when', () {
    test('a night is on from Maghrib on its eve until Fajr', () {
      final date = civil(9, 19);
      final eve = DateTime(date.year, date.month, date.day - 1);
      expect(current(at(eve, 12)), isNot(contains('ramazan-19-night')));
      expect(current(at(eve, 21)), contains('ramazan-19-night'));
      expect(current(at(date, 2)), contains('ramazan-19-night'));
      expect(current(at(date, 12)), isNot(contains('ramazan-19-night')));
    });

    test('a day is on from Fajr until midnight', () {
      final date = civil(12, 18);
      final id = plans.occasions
          .firstWhere((plan) => plan.when.contains('12-18'))
          .id;
      expect(current(at(date, 2)), isNot(contains(id)));
      expect(current(at(date, 9)), contains(id));
      expect(current(at(date, 22)), contains(id));
      expect(
        current(DateTime(date.year, date.month, date.day + 1, 1)),
        isNot(contains(id)),
      );
    });

    test('a night keeps one key before and after midnight', () {
      final date = civil(9, 19);
      final eve = DateTime(date.year, date.month, date.day - 1);
      String key(DateTime now) => currentAamaalOccasions(
        plans,
        now,
      ).firstWhere((o) => o.plan.id == 'ramazan-19-night').key;
      expect(key(at(eve, 21)), '1448/ramazan-19-night');
      expect(key(at(date, 2)), key(at(eve, 21)));
    });

    test("a month's last day is its 30th, or its 29th when it has no more", () {
      final lasts = {
        for (final plan in plans.occasions)
          if (plan.when.length == 2 &&
              plan.when.every((p) => p.endsWith('-29') || p.endsWith('-30')))
            plan,
      };
      expect(lasts, hasLength(5));
      for (final plan in lasts) {
        final month = int.parse(
          plan.when.first.replaceFirst('N', '').split('-').first,
        );
        var last = civil(month, 25);
        for (var next = last; ;) {
          next = DateTime(next.year, next.month, next.day + 1);
          if (hijriForCivilDate(next).hMonth != month) break;
          last = next;
        }
        // From the 25th, so that both the 29th and the 30th are ahead.
        final now = at(civil(month, 25), 12);
        final next = upcomingAamaalOccasions(
          plans,
          now,
        ).firstWhere((o) => o.plan.id == plan.id);
        expect(next.date, last, reason: plan.id);
      }
    });

    test('what is coming up leaves out what is on, and is in order', () {
      final now = at(civil(9, 18), 21);
      final upcoming = upcomingAamaalOccasions(plans, now);
      expect(
        upcoming.map((o) => o.plan.id),
        isNot(contains('ramazan-19-night')),
      );
      for (var i = 1; i < upcoming.length; i++) {
        expect(
          upcoming[i].startsOn.isBefore(upcoming[i - 1].startsOn),
          isFalse,
        );
      }
      expect(upcoming.length + current(now).length, plans.occasions.length);
    });

    test('one just passed can still be found', () {
      final now = at(civil(9, 20), 12);
      expect(
        recentAamaalOccasions(plans, now, days: 3).map((o) => o.plan.id),
        contains('ramazan-19-night'),
      );
    });

    test('a month begins with its first night and ends with its last day', () {
      final ramazan = plans.periods.firstWhere((plan) => plan.id == 'ramazan');
      final first = civil(9, 1);
      final eve = DateTime(first.year, first.month, first.day - 1);
      final before = aamaalPeriodDay(ramazan, eve)!;
      expect((before.hasDay, before.hasNight), (false, true));
      expect(before.dayActs, isEmpty);
      List<String> periods(DateTime now) => [
        for (final day in currentAamaalPeriods(plans, now)) day.plan.id,
      ];
      expect(periods(at(eve, 12)), isNot(contains('ramazan')));
      expect(periods(at(eve, 21)).first, 'ramazan');

      final eid = civil(10, 1);
      final last = aamaalPeriodDay(
        ramazan,
        DateTime(eid.year, eid.month, eid.day - 1),
      )!;
      expect((last.hasDay, last.hasNight), (true, false));
      expect(aamaalPeriodDay(ramazan, eid), isNull);
    });
  });

  group("what goes on from a month's day into its night", () {
    AamaalPlan month(String id) =>
        plans.periods.firstWhere((plan) => plan.id == id);
    List<String> ids(List<AamaalAct> acts) => [for (final act in acts) act.id];
    int prayersOf(List<AamaalAct> acts) =>
        acts.singleWhere((act) => act.isAfterEachPrayer).times!;

    test("Rajab's evening keeps the dua after prayers and the istighfar", () {
      final date = civil(7, 10);
      final day = aamaalPeriodDay(month('rajab'), date)!;
      expect(
        ids(day.actsAt(at(date, 12))),
        containsAllInOrder([
          'ya-man-arjuhu',
          'istighfar-70-morning',
          'istighfar-70-evening',
        ]),
      );
      expect(ids(day.actsAt(at(date, 21))), [
        'fast',
        'tasbih-instead-of-fast',
        'ya-man-arjuhu',
        'istighfar-70-evening',
        'sixty-unit-prayer',
        'daily-surahs-and-litanies-night',
      ]);
      // The month's page lists each once.
      expect(ids(day.nightActs), [
        'sixty-unit-prayer',
        'daily-surahs-and-litanies-night',
      ]);
    });

    test("Ramazan's Quran stays open through the night", () {
      final ramazan = month('ramazan');
      final first = civil(9, 1);
      final eve = DateTime(first.year, first.month, first.day - 1);
      final day = aamaalPeriodDay(ramazan, first)!;
      expect(ids(day.actsAt(at(first, 12))), contains('quran'));
      expect(ids(day.actsAt(at(first, 21))), contains('quran'));
      // One tick for the day and the night after it, so not before the first.
      expect(
        ids(aamaalPeriodDay(ramazan, eve)!.actsAt(at(eve, 21))),
        isNot(contains('quran')),
      );
    });

    test('a fast can be ticked until midnight, and not at suhoor', () {
      final date = civil(8, 6);
      final day = aamaalPeriodDay(month('shaban'), date)!;
      expect(ids(day.actsAt(at(date, 21))), [
        'fast',
        'daily-surahs-and-litanies-night',
      ]);
      final next = DateTime(date.year, date.month, date.day + 1);
      expect(ids(day.actsAt(at(next, 3))), ['daily-surahs-and-litanies-night']);
    });

    test("only the month's own prayers are counted", () {
      final ramazan = month('ramazan');
      final first = civil(9, 1);
      final eve = DateTime(first.year, first.month, first.day - 1);
      expect(prayersOf(aamaalPeriodDay(ramazan, eve)!.actsAt(at(eve, 21))), 2);
      expect(prayersOf(aamaalPeriodDay(ramazan, first)!.dayActs), 5);
      final eid = civil(10, 1);
      final last = DateTime(eid.year, eid.month, eid.day - 1);
      final lastDay = aamaalPeriodDay(ramazan, last)!;
      expect(prayersOf(lastDay.dayActs), 3);
      expect(lastDay.actsAt(at(last, 21)), isEmpty);
    });
  });

  group('ticks', () {
    final now = DateTime(2027, 2, 25, 21);

    test('of two devices merge, the later winning', () {
      final one = DailyAamaal.empty
          .markOccasion('1448/a', 'ghusl', done: true, now: now)
          .markOccasion('1448/a', 'dua', done: true, now: now);
      final two = DailyAamaal.empty.markOccasion(
        '1448/a',
        'prayer',
        done: true,
        now: now,
      );
      final later = one.markOccasion(
        '1448/a',
        'ghusl',
        done: false,
        now: now.add(const Duration(minutes: 1)),
      );
      final merged = later.merge(two).merge(one);
      expect(merged, one.merge(two).merge(later));
      final marks = merged.occasion('1448/a');
      expect(marks.isDone('ghusl'), isFalse);
      expect(marks.isDone('dua'), isTrue);
      expect(marks.isDone('prayer'), isTrue);
      expect(
        DailyAamaal.fromJson(jsonDecode(jsonEncode(merged.toJson()))),
        merged,
      );
    });

    test('stay off the daily list, and are dropped after three years', () {
      final state = DailyAamaal.empty.markOccasion(
        '1448/a',
        'ghusl',
        done: true,
        now: now,
      );
      expect(state.isStarted, isFalse);
      expect(state.isUnused, isFalse);
      expect(state.forImport().occasion('1448/a').isDone('ghusl'), isTrue);
      expect(state.pruned(now.add(const Duration(days: 1100))), state);
      expect(
        state.pruned(now.add(const Duration(days: 1210))).isUnused,
        isTrue,
      );
    });

    test('are made by finishing a text, unless taken back', () async {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      final store = DailyAamaalStore.instance..resetForTesting();
      final night = at(civil(9, 18), 21);
      DailyAamaalStore.debugNow = () => night;
      AamaalPlansRepository.instance.debugPlans = plans;
      addTearDown(() {
        DailyAamaalStore.debugNow = DateTime.now;
        AamaalPlansRepository.instance.debugPlans = null;
        store.resetForTesting();
      });
      final jawshan = currentAamaalOccasions(
        plans,
        night,
      ).firstWhere((o) => o.plan.id == 'ramazan-19-night');
      final act = jawshan.plan.acts.firstWhere((act) => act.uid == 'E29');
      expect(act.isDoneByReading, isTrue);

      await store.recordRecited('E29');
      expect(store.state.occasion(jawshan.key).isDone(act.id), isTrue);
      await store.setOccasionDone(jawshan.key, act.id, false);
      await store.recordRecited('E29');
      expect(store.state.occasion(jawshan.key).isDone(act.id), isFalse);
      // Reading how a prayer is offered is not offering it.
      await store.recordRecited('AA29');
      expect(store.state.occasion(jawshan.key).doneCount, 0);
    });

    test('counts add up over days and devices, the later winning a day', () {
      final day1 = DateTime(2026, 12, 20);
      final day2 = DateTime(2026, 12, 21);
      DailyAamaal count(DailyAamaal state, int by, DateTime day, int minute) =>
          state.countOccasion(
            '1448/rajab',
            'tahlil',
            by: by,
            day: day,
            now: now.add(Duration(minutes: minute)),
          );
      final phone = count(DailyAamaal.empty, 100, day1, 0);
      final tablet = count(DailyAamaal.empty, 30, day2, 1);
      final both = phone.merge(tablet);
      expect(both, tablet.merge(phone));
      expect(both.merge(phone), both);
      expect(both.occasion('1448/rajab').countOf('tahlil'), 130);
      expect(both.occasion('1448/rajab').countOn('tahlil', '2026-12-21'), 30);

      // Taken back on one, and not brought back by the other's older copy.
      final less = count(both, -500, day2, 2);
      expect(less.occasion('1448/rajab').countOf('tahlil'), 100);
      expect(less.merge(both), less);
      // Counted and not ticked: still something to keep and to sign in with.
      expect(phone.isUnused, isFalse);
      expect(phone.forImport().occasion('1448/rajab').countOf('tahlil'), 100);
      expect(DailyAamaal.fromJson(jsonDecode(jsonEncode(less.toJson()))), less);
    });

    group('in the store', () {
      final rajab = plans.periods.firstWhere((plan) => plan.id == 'rajab');
      final noon = at(civil(7, 10), 12);
      final store = DailyAamaalStore.instance;
      late String key;

      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        await SP.init();
        store.resetForTesting();
        DailyAamaalStore.debugNow = () => noon;
        AamaalPlansRepository.instance.debugPlans = plans;
        key = aamaalPeriodDay(rajab, civil(7, 10))!.key;
      });
      tearDown(() {
        DailyAamaalStore.debugNow = DateTime.now;
        AamaalPlansRepository.instance.debugPlans = null;
        store.resetForTesting();
      });

      test(
        'reaching the number ticks it, and falling back unticks it',
        () async {
          final act = rajab.acts.firstWhere((act) => act.id == 'tahlil-1000');
          const month = '1448/rajab';
          await store.countOccasion(month, act, 999);
          expect(store.state.occasion(month).isDone(act.id), isFalse);
          await store.countOccasion(month, act, 1);
          expect(store.state.occasion(month).isDone(act.id), isTrue);
          await store.countOccasion(month, act, 5);
          expect(store.state.occasion(month).isDone(act.id), isTrue);
          await store.countOccasion(month, act, -6);
          expect(store.state.occasion(month).isDone(act.id), isFalse);
          expect(store.occasionCountToday(month, act), 999);
        },
      );

      test('a day is fasted or its tasbih said, not both', () async {
        final acts = aamaalPeriodDay(rajab, civil(7, 10))!.dayActs;
        final none = aamaalProgressOf(acts, store.state.occasion(key));
        await store.setOccasionDone(key, 'tasbih-instead-of-fast', true);
        var marks = store.state.occasion(key);
        expect(aamaalProgressOf(acts, marks), (
          done: none.done + 1,
          total: none.total,
        ));
        await store.setOccasionDone(key, 'fast', true);
        marks = store.state.occasion(key);
        expect(marks.isDone('fast'), isTrue);
        expect(marks.isDone('tasbih-instead-of-fast'), isFalse);
        expect(aamaalProgressOf(acts, marks).done, 1);

        // Counting the tasbih to its end is saying it, too.
        await store.countOccasion(
          key,
          acts.firstWhere((act) => act.insteadOf == 'fast'),
          100,
        );
        marks = store.state.occasion(key);
        expect(marks.isDone('fast'), isFalse);
        expect(marks.isDone('tasbih-instead-of-fast'), isTrue);
      });

      group('a dua after each prayer', () {
        final act = aamaalPeriodDay(
          rajab,
          civil(7, 10),
        )!.dayActs.firstWhere((act) => act.id == 'ya-man-arjuhu');
        (int, bool) shown([AamaalAct? of]) => (
          store.countAfterPrayers(key, of ?? act),
          store.state.occasion(key).isDone(act.id),
        );

        test('is done after the fifth', () async {
          expect((act.times, act.isCounted), (5, false));
          for (var i = 1; i <= 4; i++) {
            await store.countAfterPrayer(key, act, 1);
            expect(shown(), (i, false));
          }
          await store.countAfterPrayer(key, act, 1);
          expect(shown(), (5, true));
          await store.countAfterPrayer(key, act, -1);
          expect(shown(), (4, false));
        });

        test('keeps its count where 4.5.0 does not look', () async {
          await store.countAfterPrayer(key, act, 1);
          expect(store.state.occasion(key).countOf(act.id), 0);
        });

        test('ticked whole by an older build, is unticked in one', () async {
          await store.setOccasionDone(key, act.id, true);
          expect(shown(), (5, true));
          await store.countAfterPrayer(key, act, -1);
          expect(shown(), (0, false));
        });

        test('unticked by an older build, is ticked in one', () async {
          for (var i = 0; i < 5; i++) {
            await store.countAfterPrayer(key, act, 1);
          }
          await store.setOccasionDone(key, act.id, false);
          await store.countAfterPrayer(key, act, 1);
          expect(shown(), (5, true));
        });

        test('can be finished when the day has fewer prayers', () async {
          for (var i = 0; i < 3; i++) {
            await store.countAfterPrayer(key, act, 1);
          }
          final last = act.withTimes(3);
          await store.countAfterPrayer(key, last, 1);
          expect(shown(last), (3, true));
        });

        test('can be corrected on a later day', () async {
          for (var i = 0; i < 5; i++) {
            await store.countAfterPrayer(key, act, 1);
          }
          DailyAamaalStore.debugNow = () => at(civil(7, 12), 12);
          await store.countAfterPrayer(key, act, -1);
          expect(shown(), (4, false));
          await store.countAfterPrayer(key, act, -1);
          expect(shown(), (3, false));
        });
      });
    });

    test('every key finds its night, day or month again', () {
      final start = DateTime(2025, 6, 1);
      final seen = <String>{};
      for (var i = 0; i < 740; i++) {
        final date = DateTime(start.year, start.month, start.day + i);
        for (final occurrence in [
          ...currentAamaalOccasions(plans, at(date, 12)),
          ...currentAamaalOccasions(plans, at(date, 21)),
        ]) {
          if (!seen.add(occurrence.key)) continue;
          final found = aamaalOccurrenceOf(plans, occurrence.key);
          expect(found?.date, occurrence.date, reason: occurrence.key);
        }
      }
      expect(
        {for (final key in seen) key.split('/')[1]},
        {for (final plan in plans.occasions) plan.id},
      );
      for (final plan in plans.periods) {
        final end = aamaalPeriodEnd(plan, 1448, DateTime(2028))!;
        expect(aamaalPeriodDay(plan, end)!.hijri.hYear, 1448);
        expect(
          aamaalPeriodDay(plan, DateTime(end.year, end.month, end.day + 1)),
          isNull,
          reason: plan.id,
        );
      }
      // What an account should never hold is left out rather than fatal.
      for (final key in ['9/rajab-1-day', '1448/gone', 'x', '']) {
        expect(aamaalOccurrenceOf(plans, key), isNull);
      }
    });

    test('count each day fasted once', () {
      final fasting = AamaalPlans(
        periods: [
          const AamaalPlan(
            id: 'rajab',
            name: 'Rajab',
            when: ['07-*'],
            acts: [
              AamaalAct(
                id: 'fast',
                kind: AamaalActKind.fast,
                repeat: AamaalRepeat.day,
              ),
            ],
          ),
        ],
        occasions: const [
          AamaalPlan(
            id: 'mabath',
            name: '27',
            when: ['07-27'],
            acts: [AamaalAct(id: 'fast', kind: AamaalActKind.fast)],
          ),
        ],
      );
      final rajab = fasting.periods.single;
      var state = DailyAamaal.empty;
      for (final day in [3, 27]) {
        state = state.markOccasion(
          aamaalPeriodDay(rajab, civil(7, day))!.key,
          'fast',
          done: true,
          now: now,
        );
      }
      state = state.markOccasion('1448/mabath', 'fast', done: true, now: now);
      int kept(int day) =>
          aamaalFastsKept(fasting, rajab, civil(7, day), state.occasion);
      expect(kept(26), 1);
      expect(kept(28), 2);
    });
  });
}
