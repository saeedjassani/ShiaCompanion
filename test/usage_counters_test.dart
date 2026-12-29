import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/services/usage_counters.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

void main() {
  late List<Map<String, dynamic>> sent;
  late int status;
  late DateTime now;

  /// What a launch of the app starts with: the same storage, nothing in memory.
  UsageCounters launch({Future<void> Function()? whileSending}) =>
      UsageCounters(
        now: () => now,
        endpoint: Uri.parse('https://db.test/usage.json?print=silent'),
        client: MockClient((request) async {
          expect(request.method, 'PATCH');
          await whileSending?.call();
          if (status == 0) throw http.ClientException('offline');
          sent.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response('', status);
        }),
      );

  Map<String, Object> plus(int by) => {
    '.sv': {'increment': by},
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    sent = [];
    status = 204;
    now = DateTime(2026, 12, 29, 9);
  });

  test('adds counts up and sends them in one request', () async {
    final counters = launch()
      ..add('zikr', 'E31', day: '2026-12-29', label: 'Dua Kumayl')
      ..add('zikr', 'E31', day: '2026-12-29')
      ..add('screen', 'Home', day: '2026-12-29');
    await counters.sendIfDue();
    expect(sent, [
      {
        'totals/zikr/E31': plus(2),
        'daily/2026-12-29/zikr/E31': plus(2),
        'totals/screen/Home': plus(1),
        'daily/2026-12-29/screen/Home': plus(1),
        'labels/zikr/E31': 'Dua Kumayl',
      },
    ]);
    expect(counters.pending, isEmpty);
  });

  test('waits six hours between requests, across launches', () async {
    await (launch()..add('zikr', 'A', day: '2026-12-29')).sendIfDue();
    now = now.add(const Duration(hours: 5));
    await (launch()..add('zikr', 'B', day: '2026-12-29')).sendIfDue();
    expect(sent, hasLength(1));

    now = now.add(const Duration(hours: 1));
    await launch().sendIfDue();
    expect(sent, hasLength(2));
    expect(sent.last.keys, contains('totals/zikr/B'));
    expect(sent.last.keys, isNot(contains('totals/zikr/A')));
  });

  test('a clock set back does not hold the counts', () async {
    await (launch()..add('zikr', 'A', day: '2026-12-29')).sendIfDue();
    now = now.subtract(const Duration(days: 40));
    await (launch()..add('zikr', 'B', day: '2026-11-19')).sendIfDue();
    expect(sent, hasLength(2));
  });

  test('keeps what could not be sent, and tries again at once', () async {
    for (final failure in [0, 503]) {
      status = failure;
      await (launch()..add('zikr', 'A', day: '2026-12-29')).sendIfDue();
    }
    sent.clear();
    status = 204;
    await launch().sendIfDue();
    expect(sent.single['totals/zikr/A'], plus(2));
  });

  test('lets go of counts the rules refuse', () async {
    status = 401;
    final counters = launch()..add('zikr', 'A', day: '2026-12-29');
    await counters.sendIfDue();
    expect(counters.pending, isEmpty);
  });

  test('keeps what is counted while a request is on its way', () async {
    late final UsageCounters counters;
    counters = launch(
      whileSending: () async => counters.add('zikr', 'A', day: '2026-12-29'),
    )..add('zikr', 'A', day: '2026-12-29');
    await counters.sendIfDue();
    expect(sent.single['totals/zikr/A'], plus(1));
    expect(counters.pending['totals/zikr/A'], 1);
  });

  test('never adds more at once than the rules allow', () async {
    final counters = launch();
    for (var i = 0; i < UsageCounters.maxStep + 5; i++) {
      counters.add('zikr', 'A', day: '2026-12-29');
    }
    await counters.sendIfDue();
    expect(sent.single['totals/zikr/A'], plus(UsageCounters.maxStep));
    expect(counters.pending['totals/zikr/A'], 5);
  });

  test('the rules allow the step it sends', () {
    final rules = File('database.rules.json').readAsStringSync();
    const step = 'newData.val() <= data.val() + ${UsageCounters.maxStep})';
    expect(step.allMatches(rules), hasLength(2));
  });
}
