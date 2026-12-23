import 'dart:async';

import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/data/universal_data.dart';
import 'package:shia_companion/models/qaza_tracker_state.dart';
import 'package:shia_companion/models/saved_verse.dart';
import 'package:shia_companion/services/favorites_manager.dart';
import 'package:shia_companion/services/qaza_tracker_manager.dart';
import 'package:shia_companion/services/recitation_tracker_manager.dart';
import 'package:shia_companion/services/saved_verses_manager.dart';
import 'package:shia_companion/services/synced_data.dart';
import 'package:shia_companion/services/verse_notes_manager.dart';
import 'package:shia_companion/services/zikr_bookmark_store.dart';
import 'package:shia_companion/services/zikr_bookmarks_manager.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/network_utils.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/fake_account.dart';
import 'ui/firebase_test_doubles.dart';

/// One synced manager, reduced to what these tests ask of all six: load,
/// keep item [n], and say which items show.
typedef _Synced = ({
  String name,
  Future<void> Function({bool force}) load,
  Future<void> Function(int n) add,
  Future<void> Function(int n) remove,
  Set<int> Function() items,
});

final List<_Synced> _managers = [
  (
    name: 'favorites',
    load: FavoritesManager.instance.loadFavorites,
    add: (n) =>
        FavoritesManager.instance.addFavorite(UniversalData('E$n', 'E$n', 0)),
    remove: (n) => FavoritesManager.instance.removeFavorite(
      UniversalData('E$n', 'E$n', 0),
    ),
    items: () => {
      for (final favorite in FavoritesManager.instance.favorites)
        int.parse(favorite.uid.substring(1)),
    },
  ),
  (
    name: 'qaza',
    load: QazaTrackerManager.instance.loadQaza,
    add: (n) => QazaTrackerManager.instance.addMissed(QazaEntryType.values[n]),
    remove: (n) => QazaTrackerManager.instance.setCount(
      QazaEntryType.values[n],
      remaining: 0,
      completed: 0,
    ),
    items: () => {
      for (final type in QazaEntryType.values)
        if (!QazaTrackerManager.instance.state.countFor(type).isEmpty)
          type.index,
    },
  ),
  (
    name: 'recitations',
    load: RecitationTrackerManager.instance.loadRecitations,
    add: (n) => RecitationTrackerManager.instance.logRecitation(
      label: 'Family',
      surah: n,
      fromAyah: 1,
      toAyah: 3,
      id: 'r$n',
    ),
    remove: (n) => RecitationTrackerManager.instance.removeEntry('r$n'),
    items: () => {
      for (final entry
          in RecitationTrackerManager.instance.state.entries.values)
        entry.surah,
    },
  ),
  (
    name: 'saved verses',
    load: SavedVersesManager.instance.loadSavedVerses,
    add: (n) => SavedVersesManager.instance.save(
      SavedVerse(
        surah: n,
        ayah: 1,
        surahName: 'Surah',
        excerpt: 'text',
        savedAt: DateTime.now(),
      ),
    ),
    remove: (n) => SavedVersesManager.instance.unsave(VerseKey(n, 1)),
    items: () => {
      for (final verse in SavedVersesManager.instance.state.verses.values)
        verse.surah,
    },
  ),
  (
    name: 'bookmarks',
    load: ZikrBookmarksManager.instance.loadBookmarks,
    add: (n) => ZikrBookmarksManager.instance.save(
      ZikrBookmark(
        uid: 'E$n',
        title: 'E$n',
        tabIndex: 0,
        scrollOffset: 0,
        lineIndex: 2,
        updatedAt: DateTime.now(),
      ),
    ),
    remove: (n) => ZikrBookmarksManager.instance.remove('E$n'),
    items: () => {
      for (final uid in ZikrBookmarksManager.instance.state.bookmarks.keys)
        int.parse(uid.substring(1)),
    },
  ),
  (
    name: 'notes',
    load: VerseNotesManager.instance.loadNotes,
    add: (n) => VerseNotesManager.instance.save(
      VerseNote(
        surah: n,
        ayah: 1,
        surahName: 'Surah',
        excerpt: 'text',
        text: 'note',
        updatedAt: DateTime.now(),
      ),
    ),
    remove: (n) => VerseNotesManager.instance.remove(VerseKey(n, 1)),
    items: () => {
      for (final note in VerseNotesManager.instance.state.notes.values)
        note.surah,
    },
  ),
];

Future<void> main() async {
  final auth = FakeAuth();
  final firestore = FakeFirestore();

  /// Lets anything already on its way finish.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 30));

  // Before the managers, which take hold of both as they are made.
  await setUpFirebaseForRenderTests();
  FirebaseAuthPlatform.instance = auth;
  FirebaseFirestorePlatform.instance = firestore;

  /// Signs in [userId] (null signs out) and loads, as Settings does.
  Future<void> switchTo(_Synced manager, String? userId) async {
    auth.userId = userId;
    await manager.load(force: true);
    await settle();
  }

  for (final manager in _managers) {
    group(manager.name, () {
      setUp(() async {
        firestore.reset();
        SharedPreferences.setMockInitialValues({});
        await SP.init();
        await switchTo(manager, null);
        expect(manager.items(), isEmpty);

        // Two accounts, each with something of its own.
        await switchTo(manager, 'a');
        await manager.add(1);
        await settle();
        await switchTo(manager, 'b');
        expect(manager.items(), isEmpty);
        await manager.add(2);
        await settle();
        await switchTo(manager, null);
        expect(manager.items(), isEmpty);
      });

      test('signing out during a slow load leaves nothing of the account '
          'behind', () async {
        auth.userId = 'a';
        firestore.holdReads();
        final loading = manager.load(force: true);
        await settle();
        auth.userId = null;
        final afterSignOut = manager.load(force: true);
        await settle();
        firestore.releaseReads();
        await Future.wait([loading, afterSignOut]);
        await settle();

        expect(manager.items(), isEmpty);
        await manager.add(3);
        await settle();
        expect(manager.items(), {3});

        // What was kept while signed out joins the next account; the first
        // account's data does not.
        await switchTo(manager, 'b');
        expect(manager.items(), {2, 3});
        await switchTo(manager, 'a');
        expect(manager.items(), {1});
      });

      test('something added before the slow load ends is not kept with what '
          'the account left behind', () async {
        auth.userId = 'a';
        firestore.holdReads();
        final loads = [manager.load(force: true)];
        await settle();

        auth.userId = null;
        loads.add(manager.load(force: true));
        expect(manager.items(), isEmpty);
        await manager.add(3);
        // Again, as another page might: what was just added stays.
        loads.add(manager.load(force: true));
        expect(manager.items(), {3});

        firestore.releaseReads();
        await Future.wait(loads);
        await settle();
        expect(manager.items(), {3});

        await switchTo(manager, 'b');
        expect(manager.items(), {2, 3});
        await switchTo(manager, 'a');
        expect(manager.items(), {1});
      });

      test('so is something added in the next account', () async {
        auth.userId = 'a';
        firestore.holdReads();
        final loads = [manager.load(force: true)];
        await settle();

        auth.userId = 'b';
        loads.add(manager.load(force: true));
        expect(manager.items(), {2});
        await manager.add(4);
        expect(manager.items(), {2, 4});

        firestore.releaseReads();
        await Future.wait(loads);
        await settle();
        expect(manager.items(), {2, 4});
        await switchTo(manager, 'a');
        expect(manager.items(), {1});
        await switchTo(manager, 'b');
        expect(manager.items(), {2, 4});
      });

      test(
        'a snapshot still being dealt with at sign-out is not shown',
        () async {
          // Kept while signed out, and only taken in once the account can be
          // reached: the snapshot that says so waits for the import.
          await manager.add(3);
          firestore
            ..failReads = true
            ..holdWrites(showPending: false);
          await switchTo(manager, 'a');
          auth.userId = null;
          await manager.load(force: true);
          firestore.failReads = false;
          final signedOut = manager.items();
          expect(signedOut, isNot(contains(1)));

          firestore.releaseWrites();
          await settle();
          expect(manager.items(), signedOut);
          await manager.add(4);
          await switchTo(manager, 'b');
          expect(manager.items(), isNot(contains(1)));
          // Qaza hands the guest's counts over as it queues them, in one step.
          if (manager.name != 'qaza') expect(manager.items(), {2, 3, 4});
        },
      );

      if (manager.name != 'qaza') {
        test('what a guest adds while their import goes up is kept', () async {
          await manager.add(3);
          firestore.holdWrites(showPending: false);
          auth.userId = 'a';
          final loading = manager.load(force: true);
          await settle();
          auth.userId = null;
          final afterSignOut = manager.load(force: true);
          await settle();
          await manager.add(4);
          firestore.releaseWrites();
          await Future.wait([loading, afterSignOut]);
          await settle();

          expect(manager.items(), {3, 4});
          await switchTo(manager, 'b');
          expect(manager.items(), {2, 3, 4});
          await switchTo(manager, 'a');
          expect(manager.items(), {1, 3});
        });
      }

      test('a load the account changes under loads the new one', () async {
        auth.userId = 'a';
        firestore.holdReads();
        final loading = manager.load(force: true);
        await settle();
        auth.userId = 'b';
        firestore.releaseReads();
        await loading;
        await settle();
        expect(manager.items(), {2});

        await manager.add(4);
        await settle();
        await switchTo(manager, 'a');
        expect(manager.items(), {1});
        await switchTo(manager, 'b');
        expect(manager.items(), {2, 4});
      });

      test('a forced load during another waits and reads again', () async {
        await switchTo(manager, 'a');
        firestore
          ..reads.clear()
          ..holdReads();
        final loading = manager.load(force: true);
        await settle();
        final again = [manager.load(force: true), manager.load(force: true)];
        final joined = manager.load();
        firestore.releaseReads();
        await Future.wait([loading, joined, ...again]);
        expect(firestore.reads, hasLength(2));
        expect(manager.items(), {1});
      });
    });
  }

  // The three that write in transactions: a queue of thirty used to cost
  // thirty reads and thirty writes on the next launch.
  for (final manager in _managers.skip(3)) {
    test('${manager.name} changed offline go up in one transaction', () async {
      firestore.reset();
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      await switchTo(manager, null);
      await switchTo(manager, 'a');
      for (final n in [1, 2, 3]) {
        await manager.add(n);
      }
      await settle();

      firestore.failTransactions = true;
      for (final n in [4, 5, 6]) {
        await manager.add(n);
      }
      await manager.remove(1);
      await manager.remove(5);
      await settle();
      expect(manager.items(), {2, 3, 4, 6});

      firestore
        ..failTransactions = false
        ..transactions = 0;
      await switchTo(manager, 'a');
      expect(firestore.transactions, 1);
      expect(manager.items(), {2, 3, 4, 6});

      // What the account holds, read back on a device with nothing kept;
      // and nothing is left in the queue to go up again.
      await SP.prefs.clear();
      await switchTo(manager, 'a');
      expect(manager.items(), {2, 3, 4, 6});
      expect(firestore.transactions, 1);
    });

    test('${manager.name} removed on another device stay removed when an '
        'earlier offline save goes up', () async {
      firestore.reset();
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      await switchTo(manager, null);
      await switchTo(manager, 'a');
      await manager.add(1);
      await manager.add(2);

      // This device, offline, saves the first again.
      firestore.failTransactions = true;
      await manager.add(1);
      await settle();
      final thisDevice = {
        for (final key in SP.prefs.getKeys()) key: SP.prefs.getString(key)!,
      };

      // Another device removes it.
      firestore.failTransactions = false;
      await SP.prefs.clear();
      await switchTo(manager, 'a');
      await manager.remove(1);
      expect(manager.items(), {2});

      // This one comes back online.
      await SP.prefs.clear();
      for (final entry in thisDevice.entries) {
        await SP.prefs.setString(entry.key, entry.value);
      }
      await switchTo(manager, 'a');
      expect(manager.items(), {2});
    });
  }

  group('favorites', () {
    final manager = FavoritesManager.instance;

    List<Object?> remoteUids(String userId) => [
      for (final entry
          in firestore.docs['users/$userId/favorites/index']!['entries']
              as List)
        (entry as Map)['uid'],
    ];

    setUp(() async {
      firestore.reset();
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      await switchTo(_managers.first, null);
      await switchTo(_managers.first, 'a');
      for (final n in [1, 2, 3]) {
        await _managers.first.add(n);
      }
      await settle();
    });

    // Offline, a write's future never completes, and Home waits for these
    // loads before it re-arms azan, reminders and widgets.
    test(
      'a change still waiting for the server does not hold up the load',
      () async {
        firestore.holdWrites();
        manager.addFavorite(UniversalData('E4', 'E4', 0)).ignore();
        manager.moveFavorite(3, 0).ignore();
        await settle();

        await manager
            .loadFavorites(force: true)
            .timeout(const Duration(seconds: 2));
        expect(manager.favorites.map((f) => f.uid), ['E4', 'E1', 'E2', 'E3']);

        firestore.releaseWrites();
        await settle();
        expect(remoteUids('a'), ['E4', 'E1', 'E2', 'E3']);
      },
    );

    test('nor does a first write of the account, or a guest import', () async {
      await switchTo(_managers.first, null);
      await _managers.first.add(5);
      firestore.holdWrites();

      auth.userId = 'a';
      await manager
          .loadFavorites(force: true)
          .timeout(const Duration(seconds: 10));
      expect(manager.favorites.map((f) => f.uid), ['E1', 'E2', 'E3', 'E5']);

      auth.userId = 'new';
      await manager
          .loadFavorites(force: true)
          .timeout(const Duration(seconds: 10));
      expect(manager.favorites.map((f) => f.uid), ['E5']);
    });

    test('signing out while the old database is asked for the account\'s '
        'favorites leaves none of them', () async {
      const channel =
          'dev.flutter.pigeon.firebase_database_platform_interface'
          '.FirebaseDatabaseHostApi.queryGet';
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final asked = Completer<void>();
      final answer = Completer<void>();
      messenger.setMockMessageHandler(channel, (_) async {
        if (!asked.isCompleted) asked.complete();
        await answer.future;
        return null;
      });
      addTearDown(() => messenger.setMockMessageHandler(channel, null));

      // Only an account with no list yet has the old database asked.
      firestore.docs.remove('users/a/favorites/index');
      final loading = manager.loadFavorites(force: true);
      await asked.future;
      auth.userId = null;
      final afterSignOut = manager.loadFavorites(force: true);
      var leaked = false;
      void check() => leaked |= manager.favorites.isNotEmpty;
      manager.addListener(check);
      addTearDown(() => manager.removeListener(check));
      answer.complete();
      await Future.wait([loading, afterSignOut]);
      expect(leaked, isFalse);
      expect(manager.favorites, isEmpty);
    });

    test(
      'a reorder keeps a favorite added on another device meanwhile',
      () async {
        // Written by the other device; this one has not heard of it yet.
        firestore.docs['users/a/favorites/index'] = {
          'version': 3,
          'entries': [
            for (final uid in ['E1', 'E2', 'E3', 'E9']) {'uid': uid, 'type': 0},
          ],
        };
        await manager.moveFavorite(2, 0);
        await settle();

        expect(remoteUids('a'), ['E3', 'E1', 'E2', 'E9']);
        expect(manager.favorites.map((f) => f.uid), ['E3', 'E1', 'E2', 'E9']);
      },
    );

    test(
      'a reorder made offline goes up when the connection is back',
      () async {
        firestore.failTransactions = true;
        await manager.moveFavorite(2, 0);
        await settle();
        expect(remoteUids('a'), ['E1', 'E2', 'E3']);
        expect(manager.favorites.map((f) => f.uid), ['E3', 'E1', 'E2']);

        firestore.failTransactions = false;
        NetworkUtils().debugComeBackOnline();
        await settle();
        expect(remoteUids('a'), ['E3', 'E1', 'E2']);
      },
    );

    test(
      'so does one left from an earlier launch that starts offline',
      () async {
        firestore.failTransactions = true;
        await manager.moveFavorite(2, 0);
        firestore.failReads = true;
        await manager.loadFavorites(force: true);
        await settle();

        firestore.failReads = false;
        firestore.failTransactions = false;
        NetworkUtils().debugComeBackOnline();
        await settle();
        expect(remoteUids('a'), ['E3', 'E1', 'E2']);
      },
    );

    test('an order given on another device after that is kept', () async {
      firestore.failTransactions = true;
      await manager.moveFavorite(2, 0);
      firestore.failTransactions = false;
      await manager.sendPendingOrder();

      final sent = firestore.transactions;
      firestore.docs['users/a/favorites/index']!['entries'] = [
        for (final uid in ['E2', 'E1', 'E3']) {'uid': uid, 'type': 0},
      ];
      firestore.releaseWrites(); // Tells the listener.
      await settle();
      expect(remoteUids('a'), ['E2', 'E1', 'E3']);
      expect(manager.favorites.map((f) => f.uid), ['E2', 'E1', 'E3']);
      expect(firestore.transactions, sent);
    });

    test('two reorders in a row land on the last', () async {
      firestore.holdWrites();
      final first = manager.moveFavorite(2, 0);
      final second = manager.moveFavorite(2, 0);
      await settle();
      firestore.releaseWrites();
      await Future.wait([first, second]);
      await settle();
      expect(remoteUids('a'), ['E2', 'E3', 'E1']);
      expect(manager.favorites.map((f) => f.uid), ['E2', 'E3', 'E1']);
    });

    test('a reorder keeps a change the server does not have yet', () async {
      firestore.holdWrites();
      final adding = _managers.first.add(4);
      final moving = manager.moveFavorite(3, 0);
      // The server's copy, without the addition.
      firestore.docs['users/a/favorites/index']!['entries'] = [
        for (final uid in ['E1', 'E2', 'E3']) {'uid': uid, 'type': 0},
      ];
      await settle();
      firestore.releaseWrites();
      await Future.wait([adding, moving]);
      await settle();
      expect(remoteUids('a'), ['E4', 'E1', 'E2', 'E3']);
    });

    test('an account whose list is not up yet gets the whole of it', () async {
      firestore.docs.remove('users/a/favorites/index');
      await manager.moveFavorite(2, 0);
      await settle();
      expect(remoteUids('a'), ['E3', 'E1', 'E2']);
    });
  });

  test('one manager that never finishes does not hold up the others', () async {
    firestore.reset();
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    auth.userId = null;
    await SyncedData.pullAll(force: true);
    // A guest import into an account, which waits for its transaction.
    await VerseNotesManager.instance.save(
      VerseNote(
        surah: 1,
        ayah: 1,
        surahName: 'Surah',
        excerpt: 'text',
        text: 'note',
        updatedAt: DateTime.now(),
      ),
    );
    auth.userId = 'a';
    firestore.holdWrites();
    addTearDown(firestore.releaseWrites);
    await SyncedData.pullAll(force: true).timeout(const Duration(seconds: 20));
  });
}
