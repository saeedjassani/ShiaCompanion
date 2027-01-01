import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/models/quran_listening.dart';
import 'package:shia_companion/models/zikr_audio_track.dart';
import 'package:shia_companion/pages/playlists_page.dart';
import 'package:shia_companion/services/exclusive_audio.dart';
import 'package:shia_companion/services/playlist_audio_service.dart';
import 'package:shia_companion/services/zikr_audio_index.dart';
import 'package:shia_companion/services/zikr_playlist_store.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/finders.dart';

/// A store with [values] in storage and, unless a test says otherwise, the
/// starter playlists already handed out - so it starts empty.
Future<void> _freshStore([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues({
    ZikrPlaylistStore.seededKey: true,
    ZikrPlaylistStore.seededV2Key: true,
    ZikrPlaylistStore.seededV3Key: true,
    ...values,
  });
  await SP.init();
  ZikrPlaylistStore.instance.resetForTest();
}

/// Moves [drag] [distance] px down a few px at a time, as a finger does -
/// a reorderable list follows the moves, not just where the drag ends.
Future<void> _dragDown(
  WidgetTester tester,
  TestGesture drag,
  double distance,
) async {
  for (var moved = 0.0; moved < distance; moved += 10) {
    await drag.moveBy(const Offset(0, 10));
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  group('an edit while the playlist plays', () {
    PlaylistQueueEntry entry(String uid) => PlaylistQueueEntry(
      zikrUid: uid,
      zikrTitle: uid,
      track: ZikrAudioTrack(url: 'https://example.com/$uid.mp3'),
    );
    (String, String) around(String old, int index, String edited) {
      List<PlaylistQueueEntry> queue(String uids) => [
        for (final uid in uids.split('')) entry(uid),
      ];
      final (before, after) = PlaylistAudioService.splitAround(
        old: queue(old),
        index: index,
        edited: queue(edited),
      );
      String uids(List<PlaylistQueueEntry> entries) =>
          entries.map((entry) => entry.zikrUid).join();
      return (uids(before), uids(after));
    }

    test('keeps the recording that is on, in its new place', () {
      expect(around('abcd', 1, 'dabc'), ('da', 'c'));
      expect(around('abcd', 1, 'bd'), ('', 'd'));
    });

    test('goes on to what followed the recording that was removed', () {
      expect(around('abcd', 1, 'acd'), ('a', 'cd'));
      expect(around('abcd', 1, 'da'), ('', 'da'));
      expect(around('abcd', 3, 'abc'), ('abc', ''));
    });
  });

  group('ZikrPlaylistStore', () {
    setUp(_freshStore);

    test('creates, renames and deletes, persisting each change', () async {
      final store = ZikrPlaylistStore.instance;
      final morning = await store.create('  Morning ', zikrUids: ['E18', 'G4']);
      expect(morning.name, 'Morning');
      expect(morning.zikrUids, ['E18', 'G4']);

      await store.rename(morning.id, 'Fajr');
      store.resetForTest();
      expect(
        store.playlists.single.name,
        'Fajr',
        reason: 'survives a reload from storage',
      );

      await store.delete(morning.id);
      store.resetForTest();
      expect(store.playlists, isEmpty);
    });

    test('adds each zikr once, removes and reorders', () async {
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create('Morning');
      await store.addZikr(playlist.id, 'E18');
      await store.addZikr(playlist.id, 'G4');
      await store.addZikr(playlist.id, 'E18');
      await store.addZikr(playlist.id, 'E31');
      expect(store.byId(playlist.id)!.zikrUids, ['E18', 'G4', 'E31']);

      await store.move(playlist.id, 2, 0);
      expect(store.byId(playlist.id)!.zikrUids, ['E31', 'E18', 'G4']);
      await store.move(playlist.id, 0, 2);
      expect(store.byId(playlist.id)!.zikrUids, ['E18', 'G4', 'E31']);

      await store.removeAt(playlist.id, 1);
      expect(store.byId(playlist.id)!.zikrUids, ['E18', 'E31']);
    });

    test(
      'plays only the chosen recordings of a zikr, first by default',
      () async {
        final audio = ZikrAudioIndex.parse({
          'G1': [
            {'file': 'yasin.mp3', 'label': 'Ziyarat'},
            {'file': 'yasin with dua.mp3', 'label': 'Ziyarat with Dua'},
          ],
        });
        final available = audio['G1']!;
        final store = ZikrPlaylistStore.instance;
        final playlist = await store.create('Morning', zikrUids: ['G1']);
        expect(store.byId(playlist.id)!.tracksFor('G1', available), [
          available.first,
        ]);

        await store.setTrackFiles(playlist.id, 'G1', [
          'yasin.mp3',
          'yasin with dua.mp3',
        ]);
        store.resetForTest();
        expect(
          store.byId(playlist.id)!.tracksFor('G1', available),
          available,
          reason: 'the choice survives a reload from storage',
        );

        await store.setTrackFiles(playlist.id, 'G1', ['gone.mp3']);
        expect(store.byId(playlist.id)!.tracksFor('G1', available), [
          available.first,
        ], reason: 'a recording that no longer exists falls back to the first');

        await store.removeAt(playlist.id, 0);
        await store.addZikr(playlist.id, 'G1', trackFile: 'yasin with dua.mp3');
        expect(store.byId(playlist.id)!.tracksFor('G1', available), [
          available.last,
        ], reason: 'adding one recording from the zikr page picks just it');
      },
    );

    test('ignores unreadable storage rather than throwing', () async {
      await _freshStore({ZikrPlaylistStore.storageKey: 'not json'});
      expect(ZikrPlaylistStore.instance.playlists, isEmpty);
    });
  });

  group('starter playlists', () {
    test('a first run gets the full set', () async {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      final store = ZikrPlaylistStore.instance..resetForTest();

      expect(store.playlists.map((playlist) => playlist.name), [
        'Daily Quran',
        'Morning',
        'Daily Surahs',
        'Thursday Night',
        'Friday Morning',
        'Friday Afternoon',
        'Mahe Ramazan Nights',
        'Mahe Ramazan Suhoor',
        'Shaban',
      ]);
      expect(store.byId('default-morning')!.zikrUids, [
        'E18',
        'G4',
        'G1',
        'G13',
      ]);
    });

    test('are added alongside playlists the reader already made', () async {
      await _freshStore();
      await ZikrPlaylistStore.instance.create('Mine');
      final stored = SP.prefs.getString(ZikrPlaylistStore.storageKey)!;

      SharedPreferences.setMockInitialValues({
        ZikrPlaylistStore.storageKey: stored,
      });
      await SP.init();
      final store = ZikrPlaylistStore.instance..resetForTest();
      expect(store.playlists.map((playlist) => playlist.name), [
        'Mine',
        'Daily Quran',
        'Morning',
        'Daily Surahs',
        'Thursday Night',
        'Friday Morning',
        'Friday Afternoon',
        'Mahe Ramazan Nights',
        'Mahe Ramazan Suhoor',
        'Shaban',
      ]);
    });

    test('a deleted starter playlist stays deleted', () async {
      SharedPreferences.setMockInitialValues({});
      await SP.init();
      final store = ZikrPlaylistStore.instance..resetForTest();
      await store.delete('default-thursday');

      store.resetForTest();
      expect(store.playlists.map((playlist) => playlist.name), [
        'Daily Quran',
        'Morning',
        'Daily Surahs',
        'Friday Morning',
        'Friday Afternoon',
        'Mahe Ramazan Nights',
        'Mahe Ramazan Suhoor',
        'Shaban',
      ]);
    });

    group('a reader who got the first set', () {
      Future<ZikrPlaylistStore> upgrade(
        List<Map<String, Object>> stored,
      ) async {
        SharedPreferences.setMockInitialValues({
          ZikrPlaylistStore.seededKey: true,
          ZikrPlaylistStore.storageKey: jsonEncode(stored),
        });
        await SP.init();
        return ZikrPlaylistStore.instance..resetForTest();
      }

      Map<String, Object> firstSet(
        String id,
        String name,
        List<String> uids, {
        String updatedAt = '2026-09-25T00:00:00.000Z',
      }) => {'id': id, 'name': name, 'zikrUids': uids, 'updatedAt': updatedAt};

      test(
        'has an untouched Friday split and Thursday renamed, in place',
        () async {
          final store = await upgrade([
            firstSet('default-morning', 'Morning', ['E18', 'G4', 'G1', 'G13']),
            firstSet('default-thursday', 'Thursday', ['E31', 'G6', 'G54']),
            {
              'id': 'mine',
              'name': 'Mine',
              'zikrUids': ['E1'],
              'updatedAt': '2026-10-01T00:00:00.000Z',
            },
            firstSet('default-friday', 'Friday', ['E34', 'J3', 'E26', 'E144']),
          ]);
          expect(store.playlists.map((playlist) => playlist.name), [
            'Daily Quran',
            'Morning',
            'Thursday Night',
            'Mine',
            'Friday Morning',
            'Friday Afternoon',
            'Daily Surahs',
            'Mahe Ramazan Nights',
            'Mahe Ramazan Suhoor',
            'Shaban',
          ]);
          expect(store.byId('default-friday-morning')!.zikrUids, [
            'E34',
            'J3',
            'A66',
          ]);
          expect(SP.prefs.getBool(ZikrPlaylistStore.seededV2Key), isTrue);
          expect(SP.prefs.getBool(ZikrPlaylistStore.seededV3Key), isTrue);

          store.resetForTest();
          expect(store.playlists, hasLength(10), reason: 'upgrades only once');
        },
      );

      test(
        'keeps an edited Friday and a renamed Thursday as they are',
        () async {
          final store = await upgrade([
            firstSet('default-thursday', 'Kumayl night', ['E31']),
            firstSet('default-friday', 'Friday', [
              'E34',
            ], updatedAt: '2026-10-02T00:00:00.000Z'),
          ]);
          expect(store.playlists.map((playlist) => playlist.name), [
            'Daily Quran',
            'Kumayl night',
            'Friday',
            'Daily Surahs',
            'Mahe Ramazan Nights',
            'Mahe Ramazan Suhoor',
            'Shaban',
          ]);
        },
      );

      test('does not bring back a Friday they deleted', () async {
        final store = await upgrade([
          firstSet('default-morning', 'Morning', ['E18']),
        ]);
        expect(store.byId('default-friday-morning'), isNull);
        expect(store.byId('default-friday-afternoon'), isNull);
        expect(store.byId('default-shaban'), isNotNull);
      });
    });

    group('a reader who got the second set', () {
      Future<ZikrPlaylistStore> upgrade(
        List<Map<String, Object>> stored,
      ) async {
        SharedPreferences.setMockInitialValues({
          ZikrPlaylistStore.seededKey: true,
          ZikrPlaylistStore.seededV2Key: true,
          ZikrPlaylistStore.storageKey: jsonEncode(stored),
        });
        await SP.init();
        return ZikrPlaylistStore.instance..resetForTest();
      }

      test('gets Daily Quran at the top, once', () async {
        final store = await upgrade([
          {
            'id': 'mine',
            'name': 'Mine',
            'zikrUids': ['E1'],
            'updatedAt': '2026-10-01T00:00:00.000Z',
          },
        ]);
        expect(store.playlists.map((playlist) => playlist.name), [
          'Daily Quran',
          'Mine',
        ]);
        expect(store.playlists.first.zikrUids, [quranDailyUid]);
        expect(SP.prefs.getBool(ZikrPlaylistStore.seededV3Key), isTrue);

        await store.delete(ZikrPlaylistStore.quranDayByDay.id);
        store.resetForTest();
        expect(store.playlists.map((playlist) => playlist.name), [
          'Mine',
        ], reason: 'deleted, it stays deleted');
      });
    });

    test(
      'Daily Quran (four surahs) becomes Daily Surahs unless renamed',
      () async {
        Map<String, Object> dailyQuran(String name) => {
          'id': 'default-daily-quran',
          'name': name,
          'zikrUids': ['A40', 'A59', 'A60', 'A71'],
          'updatedAt': '2026-10-13T00:00:00.000Z',
        };
        await _freshStore({
          ZikrPlaylistStore.storageKey: jsonEncode([dailyQuran('Daily Quran')]),
        });
        final store = ZikrPlaylistStore.instance;
        expect(store.playlists.single.name, 'Daily Surahs');
        expect(store.playlists.single.zikrUids, ['A40', 'A59', 'A60', 'A71']);
        store.resetForTest();
        expect(store.playlists.single.name, 'Daily Surahs', reason: 'saved');

        await _freshStore({
          ZikrPlaylistStore.storageKey: jsonEncode([dailyQuran('My surahs')]),
        });
        expect(store.playlists.single.name, 'My surahs');
      },
    );

    test('Quran, Day by Day becomes Daily Quran unless renamed', () async {
      Map<String, Object> dayByDay(String name) => {
        'id': ZikrPlaylistStore.quranDayByDay.id,
        'name': name,
        'zikrUids': [quranDailyUid],
        'updatedAt': '2026-11-20T00:00:00.000Z',
      };
      await _freshStore({
        ZikrPlaylistStore.storageKey: jsonEncode([
          dayByDay('Quran, Day by Day'),
        ]),
      });
      final store = ZikrPlaylistStore.instance;
      expect(store.playlists.single.name, 'Daily Quran');
      expect(store.playlists.single.zikrUids, [quranDailyUid]);

      await _freshStore({
        ZikrPlaylistStore.storageKey: jsonEncode([dayByDay('My Quran')]),
      });
      expect(store.playlists.single.name, 'My Quran');
    });

    test('every recording of a zikr with several has a label', () {
      // The playlist page shows such a recording by its label alone, so the
      // label has to say what it is without the zikr's title beside it.
      final audio =
          jsonDecode(File(ZikrAudioIndex.assetPath).readAsStringSync()) as Map;
      for (final MapEntry(:key, :value) in audio.entries) {
        final tracks = value as List;
        if (tracks.length < 2) continue;
        for (final track in tracks) {
          expect(
            (track as Map)['label']?.toString().trim(),
            isNotEmpty,
            reason: '$key: ${track['file']} has no label',
          );
        }
      }
    });

    test('hold only zikrs that have a recording', () {
      final audio =
          jsonDecode(File(ZikrAudioIndex.assetPath).readAsStringSync()) as Map;
      for (final playlist in ZikrPlaylistStore.defaultPlaylists) {
        // The day-by-day Quran is verses, not a zikr recording.
        for (final uid in playlist.zikrUids.where((u) => u != quranDailyUid)) {
          expect(
            audio.containsKey(uid),
            isTrue,
            reason: '${playlist.name}: $uid has no audio',
          );
        }
      }
    });
  });

  group('PlaylistAudioService.buildQueue', () {
    test('queues every track of every zikr in order, skipping silent ones', () {
      final audio = ZikrAudioIndex.parse({
        'E18': [
          {'file': 'ahad.mp3', 'reciter': 'Ali Fani'},
        ],
        'F11': [
          {'file': 'salat.mp3', 'label': 'Salat'},
          {'file': 'dua.mp3', 'label': 'Dua after'},
        ],
      });
      final queue = PlaylistAudioService.buildQueue(
        ['E18', 'I24', 'MISSING', 'F11'],
        tracksFor: (uid) => audio[uid] ?? const [],
        titleFor: (uid) => uid == 'E18' ? 'Dua e Ahad' : uid,
      );

      expect(queue.map((entry) => entry.zikrUid), ['E18', 'F11', 'F11']);
      expect(queue.map((entry) => entry.title), [
        'Dua e Ahad',
        'Salat',
        'Dua after',
      ]);
      expect(queue.map((entry) => entry.track.artist), [
        'Ali Fani',
        'Shia Companion',
        'Shia Companion',
      ]);
    });

    test('offline, keeps only downloaded recitations and the start point', () {
      final audio = ZikrAudioIndex.parse({
        'A': [
          {'file': 'a.mp3'},
        ],
        'B': [
          {'file': 'b.mp3'},
        ],
        'C': [
          {'file': 'c.mp3'},
        ],
      });
      final queue = PlaylistAudioService.buildQueue(
        ['A', 'B', 'C'],
        tracksFor: (uid) => audio[uid] ?? const [],
        titleFor: (uid) => uid,
      );
      bool savedAC(track) => !track.url.endsWith('b.mp3');

      // Starting on B, which is not saved, starts on the next saved one.
      final (kept, start) = PlaylistAudioService.downloadedOnly(
        queue,
        1,
        isDownloaded: savedAC,
      );
      expect(kept.map((entry) => entry.zikrUid), ['A', 'C']);
      expect(start, 1);

      // Starting past the last saved one falls back to the top.
      final (_, wrapped) = PlaylistAudioService.downloadedOnly(
        queue,
        2,
        isDownloaded: (track) => track.url.endsWith('a.mp3'),
      );
      expect(wrapped, 0);

      final (none, _) = PlaylistAudioService.downloadedOnly(
        queue,
        0,
        isDownloaded: (_) => false,
      );
      expect(none, isEmpty);
    });

    test('a playlist with nothing playable does not start', () async {
      final service = PlaylistAudioService.instance;
      ZikrAudioIndex.instance.setForTest(const {});
      await _freshStore();
      final playlist = await ZikrPlaylistStore.instance.create(
        'Silent',
        zikrUids: ['I24'],
      );
      expect(await service.play(playlist), PlaylistStartResult.nothingToPlay);
      expect(service.isActive, isFalse);
    });
  });

  group('ExclusiveAudio', () {
    test('releases the previous owner before the new one proceeds', () async {
      final a = Object();
      final b = Object();
      final events = <String>[];

      await ExclusiveAudio.claim(a, () async => events.add('a released'));
      await ExclusiveAudio.claim(b, () async => events.add('b released'));
      events.add('b loads');
      expect(events, ['a released', 'b loads']);
      expect(ExclusiveAudio.isOwnedBy(b), isTrue);

      // A stale relinquish from the old owner must not clear the new claim.
      ExclusiveAudio.relinquish(a);
      expect(ExclusiveAudio.isOwnedBy(b), isTrue);
      ExclusiveAudio.relinquish(b);
      expect(ExclusiveAudio.isOwnedBy(b), isFalse);
    });
  });

  group('pages', () {
    setUp(() async {
      await _freshStore();
      items = {'E18': 'Dua e Ahad', 'G4': 'Ziyarat Ashura', 'E31': 'Kumayl'};
      ZikrAudioIndex.instance.setForTest(
        ZikrAudioIndex.parse({
          for (final uid in ['E18', 'G4', 'E31'])
            uid: [
              {'file': '$uid.mp3'},
            ],
        }),
      );
    });

    testWidgets('the playlists page invites a first playlist', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PlaylistsPage()));
      expect(find.textContaining('Make a playlist'), findsOneWidget);
      expect(find.text('New playlist'), findsOneWidget);
    });

    testWidgets('lists playlists with a play button each', (tester) async {
      await ZikrPlaylistStore.instance.create(
        'Morning',
        zikrUids: ['E18', 'G4'],
      );
      await ZikrPlaylistStore.instance.create(
        'Thursday night',
        zikrUids: ['E18', 'G4', 'E31'],
      );
      await tester.pumpWidget(const MaterialApp(home: PlaylistsPage()));
      expect(find.text('Morning'), findsOneWidget);
      // One or two zikr go by name; more, by how many.
      expect(find.text('Dua e Ahad, Ziyarat Ashura'), findsOneWidget);
      expect(find.text('3 zikr'), findsOneWidget);
      expect(findTooltip('Play'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Play Morning'), findsOneWidget);
    });

    testWidgets('the picker ticks recitations into the playlist', (
      tester,
    ) async {
      final playlist = await ZikrPlaylistStore.instance.create(
        'Morning',
        zikrUids: ['G4'],
      );
      await tester.pumpWidget(
        MaterialApp(home: AddRecitationsPage(playlistId: playlist.id)),
      );

      await tester.tap(find.text('Dua e Ahad'));
      await tester.pump();
      expect(ZikrPlaylistStore.instance.byId(playlist.id)!.zikrUids, [
        'G4',
        'E18',
      ]);

      await tester.tap(find.text('Ziyarat Ashura'));
      await tester.pump();
      expect(ZikrPlaylistStore.instance.byId(playlist.id)!.zikrUids, ['E18']);
    });

    testWidgets('the picker lists each recording of a zikr with several', (
      tester,
    ) async {
      items = {...items, 'G1': 'Ziyarat Aal e Yasin'};
      ZikrAudioIndex.instance.setForTest(
        ZikrAudioIndex.parse({
          'G1': [
            {'file': 'yasin.mp3', 'label': 'Ziyarat'},
            {'file': 'yasin-dua.mp3', 'label': 'Ziyarat with Dua'},
          ],
        }),
      );
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create('Morning');
      await tester.pumpWidget(
        MaterialApp(home: AddRecitationsPage(playlistId: playlist.id)),
      );
      final available = ZikrAudioIndex.instance.tracksFor('G1');
      List<String> chosen() => [
        for (final track in store.byId(playlist.id)!.tracksFor('G1', available))
          track.file,
      ];

      await tester.tap(find.text('Ziyarat with Dua'));
      await tester.pump();
      expect(store.byId(playlist.id)!.zikrUids, ['G1']);
      expect(chosen(), ['yasin-dua.mp3']);

      await tester.tap(find.text('Ziyarat Aal e Yasin'));
      await tester.pump();
      expect(chosen(), [
        'yasin.mp3',
        'yasin-dua.mp3',
      ], reason: "the zikr's own box fills in the rest");

      await tester.tap(find.text('Ziyarat'));
      await tester.pump();
      expect(chosen(), ['yasin-dua.mp3']);
      await tester.tap(find.text('Ziyarat with Dua'));
      await tester.pump();
      expect(
        store.byId(playlist.id)!.zikrUids,
        isEmpty,
        reason: 'unticking the last recording takes the zikr out',
      );
    });

    testWidgets('the picker names each recording\'s reciter, and its title '
        'ticks the first of one text', (tester) async {
      items = {...items, 'E14': 'Hadith al-Kisa'};
      ZikrAudioIndex.instance.setForTest(
        ZikrAudioIndex.parse({
          'E14': [
            {'file': 'kisa.mp3', 'label': 'Hadith Kisa', 'reciter': 'Ali Fani'},
            {
              'file': 'kisa-wasi.mp3',
              'label': 'Hadith Kisa',
              'reciter': 'Muhammad Wasi',
            },
          ],
        }),
      );
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create('Morning');
      await tester.pumpWidget(
        MaterialApp(home: AddRecitationsPage(playlistId: playlist.id)),
      );

      expect(find.text('Ali Fani'), findsOneWidget);
      expect(find.text('Muhammad Wasi'), findsOneWidget);

      await tester.tap(find.text('Hadith al-Kisa'));
      await tester.pump();
      final available = ZikrAudioIndex.instance.tracksFor('E14');
      List<String> chosen() => [
        for (final track
            in store.byId(playlist.id)!.tracksFor('E14', available))
          track.file,
      ];
      expect(chosen(), [
        'kisa.mp3',
      ], reason: 'the same text twice over is not wanted in a row');

      await tester.tap(find.text('Muhammad Wasi'));
      await tester.pump();
      expect(chosen(), ['kisa.mp3', 'kisa-wasi.mp3']);

      await tester.tap(find.text('Ali Fani'));
      await tester.pump();
      expect(chosen(), [
        'kisa-wasi.mp3',
      ], reason: 'a reciter\'s row unticks just that recording');
    });

    testWidgets('the picker keeps surahs in one Quran section, in order', (
      tester,
    ) async {
      items = {
        ...items,
        'A40': '36: Ya-Sin يس',
        'A5': '1: Al-Fatihah الفاتحة',
        'A4': 'Ayat al-Kursi',
        'A6': '2: Al-Baqarah البقرة',
      };
      ZikrAudioIndex.instance.setForTest(
        ZikrAudioIndex.parse({
          for (final uid in ['E18', 'A40', 'A5', 'A4', 'A6'])
            uid: [
              {'file': '$uid.mp3'},
            ],
        }),
      );
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create('Morning');
      await tester.pumpWidget(
        MaterialApp(home: AddRecitationsPage(playlistId: playlist.id)),
      );

      expect(find.text('Quran'), findsOneWidget);
      expect(find.text('Dua e Ahad'), findsOneWidget);
      expect(
        find.textContaining('Ya-Sin'),
        findsNothing,
        reason: 'the section starts closed',
      );

      await tester.tap(find.text('Quran'));
      await tester.pumpAndSettle();
      double top(String text) =>
          tester.getTopLeft(find.textContaining(text)).dy;
      expect(top('Al-Fatihah'), lessThan(top('Al-Baqarah')));
      expect(top('Al-Baqarah'), lessThan(top('Ayat al-Kursi')));
      expect(top('Ayat al-Kursi'), lessThan(top('Ya-Sin')));

      await tester.tap(find.textContaining('Ya-Sin'));
      await tester.pump();
      expect(store.byId(playlist.id)!.zikrUids, ['A40']);
    });

    testWidgets('a zikr playing one of several recordings goes by its label', (
      tester,
    ) async {
      items = {...items, 'G1': 'Ziyarat Aal e Yasin'};
      ZikrAudioIndex.instance.setForTest(
        ZikrAudioIndex.parse({
          'G1': [
            {'file': 'yasin.mp3', 'label': 'Ziyarat Aal e Yasin (short)'},
            {'file': 'yasin-dua.mp3', 'label': 'Ziyarat Aal e Yasin with Dua'},
          ],
        }),
      );
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create(
        'Morning',
        zikrUids: ['G1'],
        trackFiles: {
          'G1': ['yasin-dua.mp3'],
        },
      );
      await tester.pumpWidget(
        MaterialApp(home: PlaylistDetailPage(playlistId: playlist.id)),
      );
      await tester.pump();
      expect(find.text('Ziyarat Aal e Yasin with Dua'), findsOneWidget);
      expect(find.text('Ziyarat Aal e Yasin'), findsNothing);

      await store.setTrackFiles(playlist.id, 'G1', [
        'yasin.mp3',
        'yasin-dua.mp3',
      ]);
      await tester.pump();
      expect(find.text('Ziyarat Aal e Yasin'), findsOneWidget);
      expect(find.textContaining('2 of 2 recordings'), findsOneWidget);
    });

    testWidgets('the detail page shows the queue in order', (tester) async {
      final playlist = await ZikrPlaylistStore.instance.create(
        'Morning',
        zikrUids: ['E18', 'G4'],
      );
      await tester.pumpWidget(
        MaterialApp(home: PlaylistDetailPage(playlistId: playlist.id)),
      );
      expect(find.text('Play all'), findsOneWidget);
      expect(
        find.textContaining('Download all'),
        findsOneWidget,
        reason: 'every playlist offers to save itself for offline',
      );
      final ahad = tester.getTopLeft(find.text('Dua e Ahad'));
      final ashura = tester.getTopLeft(find.text('Ziyarat Ashura'));
      expect(ahad.dy, lessThan(ashura.dy));
    });

    testWidgets('a long press drags a zikr to a new place', (tester) async {
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create('Morning', zikrUids: ['E18', 'G4']);
      await tester.pumpWidget(
        MaterialApp(home: PlaylistDetailPage(playlistId: playlist.id)),
      );

      final drag = await tester.startGesture(
        tester.getCenter(find.text('Dua e Ahad')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await _dragDown(tester, drag, 90);
      await drag.up();
      await tester.pumpAndSettle();

      expect(store.byId(playlist.id)!.zikrUids, ['G4', 'E18']);
    });

    testWidgets('editing drags by the handle and removes with the minus', (
      tester,
    ) async {
      final store = ZikrPlaylistStore.instance;
      final playlist = await store.create(
        'Morning',
        zikrUids: ['E18', 'G4', 'E31'],
      );
      await tester.pumpWidget(
        MaterialApp(home: PlaylistDetailPage(playlistId: playlist.id)),
      );

      await tester.tap(find.text('Edit'));
      await tester.pump();
      expect(find.text('Done'), findsOneWidget);
      expect(
        find.bySemanticsLabel('More for Dua e Ahad'),
        findsNothing,
        reason: 'the drag handle takes the place of the menu',
      );

      // Straight away by the handle - no long press.
      final handle = find.descendant(
        of: find.ancestor(
          of: find.text('Dua e Ahad'),
          matching: find.byType(ReorderableDelayedDragStartListener),
        ),
        matching: find.byType(ReorderableDragStartListener),
      );
      final drag = await tester.startGesture(tester.getCenter(handle));
      await _dragDown(tester, drag, 50);
      await drag.up();
      await tester.pumpAndSettle();
      expect(store.byId(playlist.id)!.zikrUids, ['G4', 'E18', 'E31']);

      await tester.tap(
        find.bySemanticsLabel('Remove Ziyarat Ashura from playlist'),
      );
      await tester.pump();
      expect(store.byId(playlist.id)!.zikrUids, ['E18', 'E31']);
    });
  });
}
