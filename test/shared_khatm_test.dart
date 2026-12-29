import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/models/recitation_tracker_state.dart';
import 'package:shia_companion/models/shared_khatm.dart';
import 'package:shia_companion/pages/home/continue_section.dart';
import 'package:shia_companion/services/shared_khatm_remote.dart';
import 'package:shia_companion/services/shared_khatm_service.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/fake_shared_khatms.dart';

RecitationTrackerState _read(
  List<(int surah, int from, int to)> sessions, {
  DateTime? at,
}) => RecitationTrackerState({
  for (final (i, (surah, from, to)) in sessions.indexed)
    'r$i': RecitationEntry(
      id: 'r$i',
      label: unlabeledRecitationLabel,
      recitedAt: at ?? DateTime(2027, 2, 10, 20),
      surah: surah,
      fromAyah: from,
      toAyah: to,
    ),
});

Matcher _fails(SharedKhatmFailure failure, {String? takenBy}) => throwsA(
  isA<SharedKhatmException>()
      .having((e) => e.failure, 'failure', failure)
      .having((e) => e.takenBy, 'takenBy', takenBy),
);

void main() {
  group('juzRuns', () {
    test('joins what follows on', () {
      expect(juzRuns([30, 1, 2, 3, 9, 29]), [(1, 3), (9, 9), (29, 30)]);
      expect(juzRuns(const []), isEmpty);
    });
  });

  group('SharedKhatm', () {
    test('survives a trip through its document', () {
      final khatm = SharedKhatm(
        id: 'a',
        name: 'Family',
        dedication: 'Grandfather',
        finishBy: DateTime(2027, 3, 8),
        round: 2,
        parts: const {
          7: SharedKhatmPart(name: 'Ali', claim: 'c1', done: true),
          9: SharedKhatmPart(name: 'Zahra', claim: 'c2'),
        },
      );
      final data = jsonDecode(jsonEncode(khatm.toMap())) as Map;
      expect(data['finishBy'], '2027-03-08');
      expect(SharedKhatm.fromMap('a', data), khatm);
      expect((khatm.doneCount, khatm.readingCount), (1, 1));
      expect(khatm.openJuz, hasLength(28));
      expect(khatm.isComplete, isFalse);
    });

    test('skips what no app would have written', () {
      final khatm = SharedKhatm.fromMap('a', {
        'name': 'Family',
        'juz': {
          '31': {'name': 'A', 'claim': 'c'},
          'x': {'name': 'A', 'claim': 'c'},
          '2': 'Ali',
          '3': {'name': '', 'claim': 'c'},
        },
      })!;
      expect(khatm.parts, isEmpty);
      expect(khatm.round, 1);
      expect(SharedKhatm.fromMap('a', null), isNull);
      expect(SharedKhatm.fromMap('a', {'name': ' '}), isNull);
    });
  });

  group('juzReadingSince', () {
    final since = DateTime(2027, 2, 10, 9);

    test('counts only the verses of the juz, once each', () {
      // Juz 1 is al-Fatihah and 2:1-141: 148 verses.
      final reading = juzReadingSince(
        _read([(1, 1, 7), (2, 1, 20), (2, 15, 40), (3, 1, 10)]),
        1,
        since,
      );
      expect((reading.read, reading.total), (47, 148));
      expect(reading.next, const VerseKey(2, 41));
      expect(reading.percent, 32);
      expect(reading.lastReadAt, DateTime(2027, 2, 10, 20));
    });

    test('is complete once the last verse is in', () {
      final reading = juzReadingSince(
        _read([(1, 1, 7), (2, 1, 160)]),
        1,
        since,
      );
      expect(reading.isComplete, isTrue);
      expect(reading.percent, 100);
      expect(reading.next, const VerseKey(1, 1));
    });

    test('goes back to a gap', () {
      final reading = juzReadingSince(_read([(2, 1, 141)]), 1, since);
      expect(reading.isComplete, isFalse);
      expect(reading.next, const VerseKey(1, 1));
    });

    test('leaves out what was read before the juz was taken', () {
      final reading = juzReadingSince(
        _read([(1, 1, 7)], at: DateTime(2027, 2, 10, 8)),
        1,
        since,
      );
      expect(reading.isStarted, isFalse);
      expect(reading.percent, 0);
      expect(reading.lastReadAt, isNull);
    });
  });

  group('SharedKhatmService', () {
    late FakeSharedKhatms remote;
    late DateTime now;
    late SharedKhatmService organizer;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      remote = FakeSharedKhatms();
      now = DateTime(2027, 2, 8, 12);
      organizer = SharedKhatmService(remote: remote, now: () => now);
    });

    Future<SharedKhatm> start() =>
        organizer.start(const SharedKhatmDetails(name: 'Family'));

    test('whoever starts one organizes it; a new device finds it kept',
        () async {
      final khatm = await start();
      expect(organizer.byId(khatm.id)!.isOrganizer, isTrue);
      final reopened = SharedKhatmService(remote: remote, now: () => now);
      expect(reopened.joined.single.id, khatm.id);
      expect(reopened.byId(khatm.id)!.isOrganizer, isTrue);
    });

    test('a juz taken is the reader\'s own, and first come first served',
        () async {
      final khatm = await start();
      await organizer.take(khatm.id, 7, name: 'Ali');
      expect(organizer.byId(khatm.id)!.myJuz, [7]);
      expect(organizer.byId(khatm.id)!.takenAt(7), now);
      expect(organizer.readerName, 'Ali');
      await expectLater(
        organizer.take(khatm.id, 7, name: 'Zahra'),
        _fails(SharedKhatmFailure.taken, takenBy: 'Ali'),
      );
      expect(organizer.byId(khatm.id)!.claims, hasLength(1));
      expect(remote.khatms[khatm.id]!.parts[7]!.name, 'Ali');
    });

    test('a juz taken for someone else is not', () async {
      final khatm = await start();
      await organizer.take(khatm.id, 8, name: 'Nani', forSomeoneElse: true);
      expect(organizer.byId(khatm.id)!.myJuz, isEmpty);
      expect(organizer.byId(khatm.id)!.khatm.parts[8]!.name, 'Nani');
      expect(organizer.readerName, isEmpty);
    });

    test('ticks, unticks and frees, but not a juz that changed hands',
        () async {
      final khatm = await start();
      await organizer.take(khatm.id, 7, name: 'Ali');
      final claim = organizer.byId(khatm.id)!.khatm.parts[7]!.claim;
      await organizer.setDone(khatm.id, 7, claim: claim, done: true);
      expect(remote.khatms[khatm.id]!.doneCount, 1);
      expect(organizer.byId(khatm.id)!.myUnreadJuz, isEmpty);
      await organizer.setDone(khatm.id, 7, claim: claim, done: false);
      await organizer.free(khatm.id, 7, claim: claim);
      expect(remote.khatms[khatm.id]!.parts, isEmpty);
      expect(organizer.byId(khatm.id)!.claims, isEmpty);

      await organizer.take(khatm.id, 7, name: 'Ali');
      await expectLater(
        organizer.setDone(khatm.id, 7, claim: claim, done: true),
        _fails(SharedKhatmFailure.changed),
      );
      await expectLater(
        organizer.free(khatm.id, 7, claim: claim),
        _fails(SharedKhatmFailure.changed),
      );
    });

    test('offline, a change fails and says so', () async {
      final khatm = await start();
      remote.offline = true;
      await expectLater(
        organizer.take(khatm.id, 7, name: 'Ali'),
        _fails(SharedKhatmFailure.failed),
      );
      await expectLater(start(), _fails(SharedKhatmFailure.failed));
      expect(organizer.byId(khatm.id)!.khatm.parts, isEmpty);
    });

    test('opening a link joins it, without the organizer\'s powers', () async {
      final khatm = await start();
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      final member = SharedKhatmService(remote: remote, now: () => now);
      expect(member.joined, isEmpty);
      await member.watch(khatm.id).first;
      expect(member.joined.single.khatm.name, 'Family');
      expect(member.byId(khatm.id)!.isOrganizer, isFalse);
      await expectLater(
        member.delete(khatm.id),
        _fails(SharedKhatmFailure.failed),
      );

      final left = await member.leave(khatm.id);
      expect(member.joined, isEmpty);
      await member.rejoin(left!);
      expect(member.joined, hasLength(1));
      expect(remote.khatms, contains(khatm.id));
    });

    test('a link that leads nowhere joins nothing', () async {
      expect(await organizer.watch('nope').first, isA<SharedKhatmGone>());
      expect(await organizer.watch('a/b').first, isA<SharedKhatmGone>());
      expect(organizer.joined, isEmpty);
    });

    test('a new round opens every juz', () async {
      final khatm = await start();
      await organizer.take(khatm.id, 7, name: 'Ali');
      final updates = organizer.watch(khatm.id).listen((_) {});
      await organizer.startNextRound(khatm.id);
      await pumpEventQueue();
      final joined = organizer.byId(khatm.id)!;
      expect(joined.khatm.round, 2);
      expect(joined.khatm.parts, isEmpty);
      expect(joined.myJuz, isEmpty);
      await updates.cancel();
    });

    test('refreshing drops what is gone, and is not done twice running',
        () async {
      final kept = await start();
      final deleted = await start();
      remote.khatms.remove(deleted.id);
      await organizer.refresh();
      expect(organizer.joined.map((k) => k.id), [kept.id]);
      expect(remote.reads, 2);
      await organizer.refresh();
      expect(remote.reads, 2);
      now = now.add(SharedKhatmService.refreshAfter);
      await organizer.refresh();
      expect(remote.reads, 3);
      now = now.add(SharedKhatmService.refreshAfter);
      remote.offline = true;
      await organizer.refresh();
      expect(organizer.joined, hasLength(1));
    });

    test('Home asks only about khatms with a juz still to read', () async {
      final reading = await start();
      final finished = await start();
      await start();
      await organizer.take(reading.id, 7, name: 'Ali');
      await organizer.take(finished.id, 7, name: 'Ali');
      await organizer.setDone(
        finished.id,
        7,
        claim: organizer.byId(finished.id)!.khatm.parts[7]!.claim,
        done: true,
      );
      await organizer.refreshUnread();
      expect(remote.reads, 1);
      // The list then asks about the two Home left out.
      await organizer.refresh();
      expect(remote.reads, 3);
    });

    test('a khatm just open on its page is not asked about again', () async {
      final khatm = await start();
      await organizer.watch(khatm.id).first;
      await organizer.refresh();
      expect(remote.reads, 0);
    });

    test('Home offers the juz last read or taken, not its surah twice',
        () async {
      final khatm = await start();
      await organizer.take(khatm.id, 1, name: 'Ali');
      now = now.add(const Duration(hours: 1));
      await organizer.take(khatm.id, 9, name: 'Ali');
      ContinueEntry only(RecitationTrackerState recitations) => continueEntries(
        recitations: recitations,
        bookmarks: const [],
        library: const [],
        sharedKhatms: organizer.joined,
      ).single;

      final unread = only(RecitationTrackerState());
      expect((unread.kind, unread.juz), (ContinueKind.sharedKhatm, 9));
      expect((unread.title, unread.subtitle), ('Juz 9', 'Start reading'));
      expect(unread.progress, isNull);

      final begun = only(_read([(1, 1, 7), (2, 1, 40)]));
      expect((begun.juz, begun.caption), (1, 'Family'));
      expect(begun.subtitle, '32% read');
    });
  });

  test('an organizer\'s key is checked by its hash in lower-case hex', () {
    expect(
      sharedKhatmKeyHash('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
  });
}
