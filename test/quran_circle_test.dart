import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/models/quran_circle.dart';
import 'package:shia_companion/services/quran_circle_remote.dart';
import 'package:shia_companion/services/quran_circle_service.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/fake_quran_circles.dart';

const _start = QuranCirclePlace(VerseKey(1, 1), byJuz: true);

QuranCirclePlace _at(int surah, int ayah, {bool byJuz = true}) =>
    QuranCirclePlace(VerseKey(surah, ayah), byJuz: byJuz);

void main() {
  group('QuranCirclePlace', () {
    test('reads back what it writes', () {
      for (final place in [_at(2, 255), _at(114, 6, byJuz: false)]) {
        expect(QuranCirclePlace.tryParse('$place'), place);
      }
      expect('${_at(2, 255)}', '2:255/3');
      expect('${_at(2, 255, byJuz: false)}', '2:255');
    });

    test('refuses what is not a verse', () {
      for (final value in [null, '', '2', '2:0', '2:287', '115:1', '2:1/x']) {
        expect(QuranCirclePlace.tryParse(value), isNull, reason: '$value');
      }
    });

    test('steps across surahs and stops at the ends', () {
      expect(_at(1, 7).next, _at(2, 1));
      expect(_at(2, 1).previous, _at(1, 7));
      expect(_at(114, 6).next, isNull);
      expect(_at(1, 1).previous, isNull);
    });

    test('knows when the reader has to open another page', () {
      expect(_at(1, 7).sharesPageWith(_at(2, 1)), isTrue);
      expect(_at(2, 141).sharesPageWith(_at(2, 142)), isFalse);
      expect(
        _at(2, 141, byJuz: false).sharesPageWith(_at(2, 142, byJuz: false)),
        isTrue,
      );
    });
  });

  test('a circle this version cannot read is no circle', () {
    const circle = QuranCircle(
      id: 'c',
      name: 'Thursday',
      host: 'h',
      reciter: 'h',
      place: _start,
    );
    expect(QuranCircle.fromMap('c', circle.toMap()), circle);
    expect(QuranCircle.fromMap('c', {...circle.toMap(), 'p': '0:0'}), isNull);
    expect(QuranCircle.fromMap('c', 'x'), isNull);
  });

  group('a circle of two phones', () {
    late FakeQuranCircles server;
    late FakeQuranCircleRemote hostPhone;
    late FakeQuranCircleRemote guestPhone;
    late QuranCircleService hostService;
    late QuranCircleService guestService;
    late QuranCircleSession host;
    late QuranCircleSession guest;
    late String id;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
    });

    void run(void Function(FakeAsync async) body) => fakeAsync((async) {
      final startedAt = DateTime(2027, 2, 8, 20);
      DateTime now() => startedAt.add(async.elapsed);
      server = FakeQuranCircles();
      hostPhone = FakeQuranCircleRemote(server);
      guestPhone = FakeQuranCircleRemote(server);
      hostService = QuranCircleService(remote: hostPhone, now: now)..restore();
      // Before the host keeps anything: the two share one phone's storage.
      guestService = QuranCircleService(remote: guestPhone, now: now)
        ..restore();
      JoinedCircle? started;
      hostService
          .start(name: 'Thursday', myName: 'Ali', place: _start)
          .then((joined) => started = joined);
      async.flushMicrotasks();
      id = started!.id;
      host = hostService.open(id);
      guest = guestService.open(id);
      async.elapse(const Duration(seconds: 1));
      body(async);
    });

    test('follows the host verse by verse', () {
      run((async) {
        expect(host.setsVerse, isTrue);
        expect(guest.setsVerse, isFalse);
        expect(guest.status, QuranCircleStatus.live);
        expect(guest.circle!.reciterName, 'Ali');

        host.next();
        async.elapse(const Duration(seconds: 1));
        expect(guest.place, _at(1, 2));

        host.moveTo(const VerseKey(2, 142));
        async.elapse(const Duration(seconds: 1));
        expect(guest.place, _at(2, 142));
      });
    });

    test('the turn goes round by name, guests last', () {
      run((async) {
        final me = host.me!;
        final other = guest.me!; // No name: a guest.
        server
          ..setPerson(id, 'z', 'Zahra')
          ..setPerson(id, 'b', 'Baqir')
          ..setPerson(id, 'a', 'Baqir')
          ..setPerson(id, '0', '');
        async.elapse(const Duration(seconds: 1));
        final guests = ['0', other]..sort();
        void turnTo(String person) {
          server.put(
            QuranCircle.fromMap(id, {
              ...server.circles[id]!.toMap(),
              'by': person,
            })!,
          );
          async.elapse(const Duration(seconds: 1));
        }

        expect(host.nextReciters, ['a', 'b', 'z', ...guests]);
        turnTo('b');
        expect(host.nextReciters, ['z', me, 'a', ...guests]);
        turnTo('z');
        expect(host.nextReciters, [me, 'a', 'b', ...guests]);
        turnTo(guests.first);
        expect(host.nextReciters, [me, 'a', 'b', 'z', guests.last]);
        turnTo('gone');
        expect(host.nextReciters, [me, 'a', 'b', 'z', ...guests]);

        // The same on both phones.
        guest.holdPeople();
        async.elapse(const Duration(seconds: 1));
        for (final session in [host, guest]) {
          expect(session.guestNumber(guests.first), 1);
          expect(session.guestNumber(guests.last), 2);
          expect(session.guestNumber('z'), isNull);
        }
      });
    });

    test('only the reciter moves it', () {
      run((async) {
        guest.next();
        async.elapse(const Duration(seconds: 1));
        expect(guest.place, _start);
        expect(host.place, _start);
      });
    });

    test('a run of taps is not a write each', () {
      run((async) {
        server.writes.clear();
        for (var i = 0; i < 6; i++) {
          host.next();
          async.elapse(const Duration(milliseconds: 50));
        }
        expect(host.place, _at(1, 7), reason: 'at once on their own page');
        async.elapse(const Duration(seconds: 1));
        expect(
          server.writes.where((write) => write.containsKey('p')).length,
          2,
        );
        expect(guest.place, _at(1, 7));
      });
    });

    test('says how many are here, and who only where it is shown', () {
      run((async) {
        expect(host.count, 2);
        expect(guest.count, 2);
        expect(host.people, hasLength(2));
        expect(guest.people, isEmpty, reason: 'not watched by a follower');
        guest.holdPeople();
        async.elapse(const Duration(seconds: 1));
        expect(guest.people, hasLength(2));
      });
    });

    test('a server that lost the last verses is told them again', () {
      run((async) {
        final saved = server.circles[id]!;
        for (var i = 0; i < 3; i++) {
          host.next();
          async.elapse(const Duration(seconds: 1));
        }
        expect(guest.place, _at(1, 4));

        // It starts again from what it had stored, and everyone comes back.
        guestPhone.isConnected = false;
        hostPhone.isConnected = false;
        server.put(saved);
        guestPhone.isConnected = true;
        async.elapse(const Duration(seconds: 1));
        expect(guest.place, _at(1, 4), reason: 'not taken back');

        hostPhone.isConnected = true;
        async.elapse(const Duration(seconds: 1));
        expect('${server.circles[id]!.place}', '1:4/1');
        host.next();
        async.elapse(const Duration(seconds: 1));
        expect(guest.place, _at(1, 5));
      });
    });

    test('passes the turn, and takes it back', () {
      run((async) {
        guest.setMyName('Zahra');
        async.elapse(const Duration(seconds: 1));
        expect(host.people.values, containsAll(['Ali', 'Zahra']));

        host.passTo(guest.me!);
        async.elapse(const Duration(seconds: 1));
        expect(guest.setsVerse, isTrue);
        expect(host.setsVerse, isFalse);
        expect(host.circle!.reciterName, 'Zahra');

        guest.next();
        async.elapse(const Duration(seconds: 1));
        expect(host.place, _at(1, 2));

        host.takeTurn();
        async.elapse(const Duration(seconds: 1));
        expect(host.setsVerse, isTrue);
        expect(guest.setsVerse, isFalse);
        expect(host.circle!.reciterName, 'Ali');
      });
    });

    test('goes back to the host when whoever has the turn leaves', () {
      run((async) {
        host.passTo(guest.me!);
        async.elapse(const Duration(seconds: 1));
        guest.next();
        guest.close();
        async.elapse(const Duration(seconds: 1));
        expect(host.setsVerse, isTrue);
        expect(host.place, _at(1, 2));
        expect(server.people[id], hasLength(1));
      });
    });

    test('stops when the host leaves, and goes on from there', () {
      run((async) {
        host.next();
        host.close();
        async.elapse(const Duration(seconds: 1));
        expect(guest.status, QuranCircleStatus.paused);

        final again = hostService.open(id);
        async.elapse(const Duration(seconds: 1));
        expect(again.isMyTurn, isTrue);
        expect(again.setsVerse, isFalse, reason: 'until they say so');
        expect(again.place, _at(1, 2));
        again.setReciting(true);
        async.elapse(const Duration(seconds: 1));
        expect(guest.status, QuranCircleStatus.live);
      });
    });

    test('says when the reciter has dropped out, but not for a blip', () {
      run((async) {
        hostPhone.isConnected = false;
        async.elapse(const Duration(seconds: 2));
        expect(guest.status, QuranCircleStatus.live);
        hostPhone.isConnected = true;
        async.elapse(const Duration(seconds: 10));
        expect(guest.status, QuranCircleStatus.live);

        hostPhone.isConnected = false;
        async.elapse(const Duration(seconds: 6));
        expect(guest.status, QuranCircleStatus.reciterAway);
        expect(host.status, QuranCircleStatus.offline);
      });
    });

    test('verses passed without a connection go as one', () {
      run((async) {
        hostPhone.isConnected = false;
        server.writes.clear();
        for (var i = 0; i < 4; i++) {
          host.next();
          async.elapse(const Duration(seconds: 1));
        }
        expect(host.place, _at(1, 5));
        expect(guest.place, _start);

        hostPhone.isConnected = true;
        async.elapse(const Duration(seconds: 1));
        expect(guest.place, _at(1, 5));
        expect(
          server.writes.where((write) => write.containsKey('p')).length,
          1,
        );
      });
    });

    test('the turn passed on meanwhile is not overwritten', () {
      run((async) {
        host.passTo(guest.me!);
        async.elapse(const Duration(seconds: 1));
        guestPhone.isConnected = false;
        guest.next();
        host.takeTurn();
        async.elapse(const Duration(seconds: 1));
        guestPhone.isConnected = true;
        async.elapse(const Duration(seconds: 1));
        expect(host.place, _start);
        expect(guest.place, _start);
      });
    });

    test('a change without a connection fails at once', () {
      run((async) {
        hostPhone.isConnected = false;
        async.flushMicrotasks();
        Object? error;
        host.setReciting(false).catchError((Object e) {
          error = e;
        });
        async.flushMicrotasks();
        expect(error, isA<QuranCircleException>());
      });
    });

    test('is gone for everyone once deleted', () {
      run((async) {
        hostService.delete(id);
        async.elapse(const Duration(seconds: 1));
        expect(guest.isGone, isTrue);
        expect(guestService.joined, isEmpty);
        expect(hostService.joined, isEmpty);
      });
    });

    test('is kept on the phone, with who the reader is in it', () {
      run((async) {
        host.next();
        host.close();
        async.elapse(const Duration(seconds: 1));
        final restored = QuranCircleService(remote: hostPhone).byId(id)!;
        expect(restored.isHost, isTrue);
        expect(restored.person, hostService.byId(id)!.person);
        expect(restored.circle.place, _at(1, 2));
        expect(hostService.lastName, 'Ali');
      });
    });
  });

  test('a mistyped link asks the server nothing', () async {
    final service = QuranCircleService(
      remote: FakeQuranCircleRemote(FakeQuranCircles()),
    );
    expect(service.open('a.b').isGone, isTrue);
  });
}
