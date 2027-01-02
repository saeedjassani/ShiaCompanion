import 'dart:convert';

import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/aamaal_plan.dart';
import 'package:shia_companion/models/daily_aamaal.dart';
import 'package:shia_companion/services/daily_aamaal_store.dart';
import 'package:shia_companion/utils/aamaal_day.dart';
import 'package:shia_companion/utils/night_window.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/fake_account.dart';
import 'ui/firebase_test_doubles.dart';

Future<void> main() async {
  final auth = FakeAuth();
  final firestore = FakeFirestore();
  await setUpFirebaseForRenderTests();
  FirebaseAuthPlatform.instance = auth;
  FirebaseFirestorePlatform.instance = firestore;

  var now = DateTime(2026, 12, 24, 13);
  late DailyAamaalStore store;

  /// The app started again on this device; or, with [fresh], on another.
  Future<DailyAamaalStore> launch({bool fresh = false}) async {
    if (fresh) {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
    }
    final started = DailyAamaalStore(clock: () => now);
    addTearDown(started.dispose);
    return started;
  }

  Map<String, Object> device() => {
    for (final key in SP.prefs.getKeys()) key: SP.prefs.get(key)!,
  };
  Future<void> restore(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    await SP.init();
  }

  Set<String> done(DailyAamaalStore store) => {
    for (final id in store.state.day(store.today).marks.keys)
      if (store.state.day(store.today).isDone(id)) id,
  };

  setUp(() async {
    firestore.reset();
    auth.userId = null;
    lat = long = null;
    now = DateTime(2026, 12, 24, 13);
    store = await launch(fresh: true);
  });

  test("starting the list keeps what is ticked of the special days", () async {
    await store.setOccasionDone('1448/rajab-last-day', 'fast', true);
    await store.start();
    expect(store.state.isStarted, isTrue);
    expect(
      store.state.occasions['1448/rajab-last-day']?.isDone('fast'),
      isTrue,
    );
  });

  const doc = 'users/a/stats/daily_aamaal';

  test('works signed out, and never touches the network', () async {
    await store.start();
    await store.setDone(aamaalSalawat, store.today, true);
    await store.sync();
    await store.flush();
    expect(firestore.reads, isEmpty);
    expect(firestore.transactions, 0);
    expect(done(await launch()), {aamaalSalawat});
  });

  test('closing a card on Home is for that one night, and turning the '
      'switch back on brings it back', () async {
    await store.setClosedOnHome(['1448/a'], true);
    store = await launch();
    expect(store.isClosedOnHome('1448/a'), isTrue);
    expect(store.isClosedOnHome('1448/b'), isFalse);
    await store.setTrackerShownOnHome(false);
    expect(store.showsTrackerOnHome, isFalse);
    await store.setTrackerShownOnHome(true, keepClosed: true);
    expect(store.showsTrackerOnHome, isTrue);
    expect(store.isClosedOnHome('1448/a'), isTrue);
    await store.setTrackerShownOnHome(true);
    expect(store.isClosedOnHome('1448/a'), isFalse);
  });

  test('a tick on a special night syncs without a daily list', () async {
    auth.userId = 'a';
    await store.setOccasionDone('1448/a', 'ghusl', true);
    await store.sync();
    expect(firestore.transactions, 1);
    expect(store.state.isStarted, isFalse);
    // The same account on another device.
    final other = await launch(fresh: true);
    await other.sync();
    expect(other.state.occasion('1448/a').isDone('ghusl'), isTrue);
  });

  test('a special night ticked signed out joins the account', () async {
    await store.setOccasionDone('1448/a', 'ghusl', true);
    auth.userId = 'a';
    await store.sync(force: true);
    final other = await launch(fresh: true);
    await other.sync();
    expect(other.state.occasion('1448/a').isDone('ghusl'), isTrue);
  });

  testWidgets('a surah counted slowly a hundred times is one write', (
    tester,
  ) async {
    auth.userId = 'a';
    const act = AamaalAct(id: 'tawhid', kind: AamaalActKind.surah, times: 100);
    for (var i = 0; i < 100; i++) {
      await store.countOccasion('1448/a', act, 1);
      await tester.pump(const Duration(seconds: 20));
    }
    expect(firestore.transactions, 0);
    // As the counter closes.
    await store.flush();
    expect(firestore.transactions, 1);
    await tester.pump(const Duration(minutes: 10));
    expect(firestore.transactions, 1);

    // Left open and put down, it is sent all the same.
    await store.countOccasion('1448/a', act, 1);
    await tester.pump(const Duration(minutes: 4));
    expect(firestore.transactions, 2);
  });

  test('a run of ticks goes up as one write', () async {
    auth.userId = 'a';
    await store.start();
    for (final id in defaultAamaalIds) {
      await store.setDone(id, store.today, true);
    }
    expect(firestore.transactions, 0);
    await store.flush();
    expect(firestore.transactions, 1);
    // Nothing left to send.
    await store.flush();
    await store.sync();
    expect(firestore.transactions, 1);

    // One string, so Firestore has no map of ticks to index.
    expect(firestore.docs[doc]!['state'], isA<String>());
    expect(done(await launch(fresh: true)), isEmpty);
    final other = await launch();
    await other.sync();
    expect(done(other), defaultAamaalIds.toSet());
  });

  test('reads the account at most once in a while', () async {
    auth.userId = 'a';
    await store.start();
    await store.flush();
    firestore.reads.clear();

    await store.sync();
    expect(firestore.reads, isEmpty);
    now = now.add(DailyAamaalStore.pullInterval);
    await store.sync();
    expect(firestore.reads, hasLength(1));
    // Not again because the app was restarted.
    final again = await launch();
    await again.sync();
    expect(firestore.reads, hasLength(1));
    // But at a sign-in.
    await again.sync(force: true);
    expect(firestore.reads, hasLength(2));
  });

  test('an account without a list is looked up once a day', () async {
    auth.userId = 'a';
    await store.sync();
    now = now.add(const Duration(hours: 5));
    await store.sync();
    expect(firestore.reads, hasLength(1));
    now = now.add(const Duration(hours: 20));
    await store.sync();
    expect(firestore.reads, hasLength(2));
  });

  test('two devices offline at once both keep their ticks', () async {
    auth.userId = 'a';
    await store.start();
    await store.setDone(aamaalSalawat, store.today, true);
    await store.flush();
    final phone = device();

    final tablet = await launch(fresh: true);
    await tablet.sync();
    now = now.add(const Duration(minutes: 1));
    await tablet.setDone(aamaalSalawat, tablet.today, false);
    await tablet.setDone(aamaalIstighfar, tablet.today, true);
    await tablet.flush();

    await restore(phone);
    final back = await launch();
    firestore.failTransactions = true;
    now = now.add(const Duration(minutes: 1));
    await back.setDone(aamaalQuran, back.today, true);
    await back.flush();
    expect(done(back), {aamaalSalawat, aamaalQuran});

    // Back online, after a restart: what waited goes up, the other
    // device's changes come in, and the tick it took back stays away.
    firestore.failTransactions = false;
    final online = await launch();
    await online.sync();
    expect(done(online), {aamaalIstighfar, aamaalQuran});
    expect(
      DailyAamaal.fromJson(jsonDecode(firestore.docs[doc]!['state'] as String)),
      online.state,
    );
  });

  test('a tick made while another goes up is sent too', () async {
    auth.userId = 'a';
    await store.start();
    firestore.holdWrites();
    final sending = store.flush();
    await Future<void>.delayed(Duration.zero);
    await store.setDone(aamaalSalawat, store.today, true);
    firestore.releaseWrites();
    await sending;
    await store.flush();
    final other = await launch(fresh: true);
    await other.sync();
    expect(done(other), {aamaalSalawat});
  });

  group('accounts', () {
    test(
      'a guest list joins the account, once, and leaves the device',
      () async {
        await store.start();
        await store.setDone(aamaalSalawat, store.today, true);
        auth.userId = 'a';
        await store.sync(force: true);
        expect(done(store), {aamaalSalawat});
        expect(firestore.docs, contains(doc));

        auth.userId = null;
        expect(store.state.isStarted, isFalse);
        auth.userId = 'b';
        await store.sync(force: true);
        expect(store.state.isStarted, isFalse);
        expect(firestore.docs.keys, [doc]);
      },
    );

    test('nothing shows, or is kept, as another account\'s', () async {
      auth.userId = 'a';
      await store.start();
      await store.setDone(aamaalSalawat, store.today, true);
      await store.flush();

      now = now.add(const Duration(hours: 1));
      firestore.holdReads();
      final syncing = store.sync();
      await Future<void>.delayed(Duration.zero);
      auth.userId = 'b';
      expect(store.state.isStarted, isFalse);
      await store.start();
      await store.setDone(aamaalDua, store.today, true);
      firestore.releaseReads();
      await syncing;
      expect(done(store), {aamaalDua});
      await store.flush();

      auth.userId = 'a';
      expect(done(store), {aamaalSalawat});
    });

    test('changes unsent at sign-out go up at the next sign-in', () async {
      auth.userId = 'a';
      await store.start();
      await store.setDone(aamaalSalawat, store.today, true);
      auth.userId = null;
      await store.sync(force: true);
      expect(firestore.docs, isEmpty);
      auth.userId = 'a';
      await store.sync();
      expect(firestore.docs, contains(doc));
    });

    test('deleting the account deletes its list', () async {
      auth.userId = 'a';
      await store.start();
      await store.flush();
      await store.deleteAccountData('a');
      expect(firestore.docs, isEmpty);
      await store.flush();
      expect(firestore.docs, isEmpty);
      expect((await launch()).state.isStarted, isFalse);
    });

    test('a copy from a newer app is left alone', () async {
      final newer = {'version': DailyAamaal.version + 1, 'state': '[]'};
      firestore.docs[doc] = {...newer};
      auth.userId = 'a';
      await store.start();
      await store.setDone(aamaalSalawat, store.today, true);
      await store.flush();
      expect(firestore.docs[doc], newer);
      expect(done(store), {aamaalSalawat});
    });
  });

  group('ticks of its own', () {
    setUp(() {
      items = {'E18': 'Dua Ahad', 'E31': 'Dua Kumayl', 'E92': 'Another dua'};
      itemMetadata = {
        'E18': <String, dynamic>{'title': 'Dua Ahad', 'day': '*-*'},
        'E31': <String, dynamic>{'title': 'Dua Kumayl', 'day': '*-*-5'},
        'E92': <String, dynamic>{'title': 'Another dua'},
      };
    });
    tearDown(() {
      items = {};
      itemMetadata = {};
    });

    test('only for someone who has a list', () async {
      await store.recordRecited('E18');
      await store.recordQuranRead();
      expect(store.state, DailyAamaal.empty);
    });

    test('for a recitation of today\'s, by itself or as an alias', () async {
      await store.start();
      await store.recordRecited('E92');
      expect(done(store), isEmpty);
      await store.put(AamaalItem(id: aamaalIdForZikr('E92')));
      await store.recordRecited('AB3|E92');
      expect(done(store), {'z:E92'});
      await store.recordRecited('E18');
      expect(done(store), {'z:E92', aamaalDua});
    });

    test('never back on after the reader took one off', () async {
      await store.start();
      await store.recordQuranRead();
      expect(done(store), {aamaalQuran});
      await store.setDone(aamaalQuran, store.today, false);
      await store.recordQuranRead();
      expect(done(store), isEmpty);
      now = now.add(const Duration(days: 1));
      await store.recordQuranRead();
      expect(done(store), {aamaalQuran});
    });
  });

  test('the list holds only so many', () async {
    await store.start();
    for (var i = 0; store.state.list.length < aamaalMaxItems; i++) {
      expect(await store.put(AamaalItem(id: 'c:$i', name: '$i')), isTrue);
    }
    expect(await store.put(AamaalItem(id: 'c:x', name: 'x')), isFalse);
    // Changing one already there still works.
    expect(await store.put(AamaalItem(id: 'c:1', name: 'y')), isTrue);
  });

  group('the day', () {
    test('turns at Fajr, not at midnight', () {
      lat = 32.6;
      long = 44.0;
      final day = DateTime(2026, 12, 24);
      final fajr = fajrAndMaghribOn(
        DateTime(2026, 12, 25),
        prayerTime: getPrayerTimeObject(),
        latitude: lat,
        longitude: long,
      )!.fajr;
      expect(aamaalDayAt(DateTime(2026, 12, 25, 0, 30)), day);
      expect(aamaalDayAt(fajr.subtract(const Duration(minutes: 1))), day);
      expect(aamaalDayAt(fajr), DateTime(2026, 12, 25));
      expect(aamaalDayAt(DateTime(2026, 12, 25, 23)), DateTime(2026, 12, 25));
    });

    test('turns in the small hours without a location', () {
      expect(aamaalDayAt(DateTime(2027, 1, 1, 1)), DateTime(2026, 12, 31));
      expect(aamaalDayAt(DateTime(2027, 1, 1, 6)), DateTime(2027, 1, 1));
    });
  });
}
