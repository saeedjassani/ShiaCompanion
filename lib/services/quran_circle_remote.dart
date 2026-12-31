import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../models/quran_circle.dart';

/// A circle, or null once the server says there is none.
typedef QuranCircleSnapshot = ({QuranCircle? circle});

/// The connection failed, or the server refused.
class QuranCircleException implements Exception {
  const QuranCircleException();

  @override
  String toString() => 'QuranCircleException';
}

/// How one person is known in one circle: an id everyone sees, and the key
/// that proves a write is theirs.
typedef QuranCirclePerson = ({String id, String key});

/// Where Quran circles are kept. [QuranCircleDatabase] in the app; tests keep
/// them in memory.
abstract class QuranCircleRemote {
  Future<void> create(
    QuranCircle circle, {
    required String hostKey,
    required QuranCirclePerson host,
  });

  /// The circle as it is, and as it changes. Says nothing until the server
  /// has answered.
  Stream<QuranCircleSnapshot> watch(String id);

  /// Everyone in the circle now, their names by id; empty for no name.
  Stream<Map<String, String>> watchPeople(String id);

  /// Whether one person has the circle open now.
  Stream<bool> watchPerson(String id, String person);

  /// Whether this device is connected to the server.
  Stream<bool> watchConnection();

  /// Puts [person] in the circle, until they [leave] or their connection
  /// drops.
  Future<void> enter(String id, QuranCirclePerson person, String name);

  Future<void> leave(String id, String person);

  /// Changes [fields] of the circle, with the host's or the reciter's [key].
  Future<void> write(
    String id,
    Map<String, Object> fields, {
    required String key,
  });

  Future<void> delete(String id, {required String hostKey});
}

/// Quran circles in the Realtime Database.
///
/// There rather than in Firestore, where a khatm is: every verse goes to
/// everyone in the circle, which Firestore bills as a read each, and this
/// database as about a hundred bytes (docs/QURAN_CIRCLE.md).
///
/// Three nodes, so that each is sent only to who needs it:
/// - `quran_circles/{id}`: the circle, which everyone in it watches;
/// - `quran_circle_people/{id}`: who is there, which the host, the reciter
///   and an open list of people watch;
/// - `quran_circle_keys/{id}`: the keys, which nobody can read. A change
///   writes its key there, as `proof`, in the same update, and the rules
///   compare it.
class QuranCircleDatabase implements QuranCircleRemote {
  const QuranCircleDatabase();

  /// The database keeps retrying while offline; someone waiting on a tap is
  /// told sooner.
  static const Duration _timeout = Duration(seconds: 12);

  DatabaseReference get _root => FirebaseDatabase.instance.ref();

  static Map<String, Object> _proof(String id, String key) => {
    'quran_circle_keys/$id/proof': {'key': key, 'at': ServerValue.timestamp},
  };

  @override
  Future<void> create(
    QuranCircle circle, {
    required String hostKey,
    required QuranCirclePerson host,
  }) => _run(
    _root.update({
      'quran_circles/${circle.id}': circle.toMap(),
      'quran_circle_keys/${circle.id}/host': hostKey,
      'quran_circle_keys/${circle.id}/people/${host.id}': host.key,
      ..._proof(circle.id, hostKey),
    }),
  );

  @override
  Stream<QuranCircleSnapshot> watch(String id) =>
      _root.child('quran_circles/$id').onValue.map((event) {
        if (!event.snapshot.exists) return (circle: null);
        final circle = QuranCircle.fromMap(id, event.snapshot.value);
        // There, but not something this version can read: not the same as
        // deleted, which takes it off the reader's list.
        if (circle == null) throw const QuranCircleException();
        return (circle: circle);
      }).distinct();

  @override
  Stream<Map<String, String>> watchPeople(String id) =>
      _root.child('quran_circle_people/$id').onValue.map((event) {
        final value = event.snapshot.value;
        return {
          if (value is Map)
            for (final person in value.entries)
              person.key.toString(): person.value?.toString() ?? '',
        };
      });

  @override
  Stream<bool> watchPerson(String id, String person) => _root
      .child('quran_circle_people/$id/$person')
      .onValue
      .map((event) => event.snapshot.exists)
      .distinct();

  @override
  Stream<bool> watchConnection() => FirebaseDatabase.instance
      .ref('.info/connected')
      .onValue
      .map((event) => event.snapshot.value == true)
      .distinct();

  @override
  Future<void> enter(String id, QuranCirclePerson person, String name) async {
    final place = _root.child('quran_circle_people/$id/${person.id}');
    // First, so that a connection lost in between leaves nobody behind.
    await _run(place.onDisconnect().remove());
    await _run(
      _root.update({
        'quran_circle_keys/$id/people/${person.id}': person.key,
        'quran_circle_people/$id/${person.id}': name,
      }),
    );
  }

  @override
  Future<void> leave(String id, String person) async {
    final place = _root.child('quran_circle_people/$id/$person');
    await _run(place.remove());
    await _run(place.onDisconnect().cancel());
  }

  @override
  Future<void> write(
    String id,
    Map<String, Object> fields, {
    required String key,
  }) => _run(
    _root.update({
      for (final field in fields.entries)
        'quran_circles/$id/${field.key}': field.value,
      ..._proof(id, key),
    }),
  );

  @override
  Future<void> delete(String id, {required String hostKey}) async {
    await _run(
      _root.update({
        'quran_circles/$id': null,
        'quran_circle_people/$id': null,
        ..._proof(id, hostKey),
      }),
    );
    // The keys can only go once the circle they guard has. Left behind, they
    // hold nobody's name, and pruneQuranCircles takes them.
    try {
      await _run(_root.child('quran_circle_keys/$id').remove());
    } on QuranCircleException {
      return;
    }
  }

  static Future<void> _run(Future<void> work) async {
    try {
      await work.timeout(_timeout);
    } catch (_) {
      throw const QuranCircleException();
    }
  }
}
