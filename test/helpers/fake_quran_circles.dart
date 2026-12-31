import 'dart:async';

import 'package:shia_companion/models/quran_circle.dart';
import 'package:shia_companion/services/quran_circle_remote.dart';

/// The server that Quran circles are on, in memory. Each phone has its own
/// [FakeQuranCircleRemote] on it.
class FakeQuranCircles {
  final Map<String, QuranCircle> circles = {};
  final Map<String, Map<String, String>> people = {};
  final Map<String, String> hostKeys = {};

  /// The key each person in a circle came with.
  final Map<String, Map<String, String>> personKeys = {};

  /// Every change of a circle, as it was sent.
  final List<Map<String, Object>> writes = [];
  final _changes = StreamController<String>.broadcast();

  void put(QuranCircle circle) {
    circles[circle.id] = circle;
    _changes.add(circle.id);
  }

  void setPerson(String id, String person, String? name) {
    final here = people[id] ??= {};
    name == null ? here.remove(person) : here[person] = name;
    _changes.add(id);
  }

  void remove(String id) {
    circles.remove(id);
    people.remove(id);
    _changes.add(id);
  }

  Stream<T> _watch<T>(String id, T Function() read) async* {
    yield read();
    yield* _changes.stream.where((changed) => changed == id).map((_) => read());
  }
}

/// One phone's connection to [server].
class FakeQuranCircleRemote implements QuranCircleRemote {
  FakeQuranCircleRemote(this.server);

  final FakeQuranCircles server;
  final _connection = StreamController<bool>.broadcast();
  final Set<(String, String)> _here = {};
  bool _isConnected = true;

  /// Drops the connection, or brings it back. The server takes out whoever
  /// was on it, as the database's onDisconnect does.
  set isConnected(bool value) {
    _isConnected = value;
    if (!value) {
      for (final (id, person) in _here) {
        server.setPerson(id, person, null);
      }
      _here.clear();
    }
    _connection.add(value);
  }

  void _checkOnline() {
    if (!_isConnected) throw const QuranCircleException();
  }

  @override
  Future<void> create(
    QuranCircle circle, {
    required String hostKey,
    required QuranCirclePerson host,
  }) async {
    _checkOnline();
    server.hostKeys[circle.id] = hostKey;
    server.personKeys[circle.id] = {host.id: host.key};
    server.put(circle);
  }

  @override
  Stream<QuranCircleSnapshot> watch(String id) =>
      server._watch(id, () => (circle: server.circles[id])).distinct();

  @override
  Stream<Map<String, String>> watchPeople(String id) =>
      server._watch(id, () => {...?server.people[id]});

  @override
  Stream<bool> watchPerson(String id, String person) => server
      ._watch(id, () => server.people[id]?.containsKey(person) ?? false)
      .distinct();

  @override
  Stream<bool> watchConnection() async* {
    yield _isConnected;
    yield* _connection.stream;
  }

  @override
  Future<void> enter(String id, QuranCirclePerson person, String name) async {
    _checkOnline();
    (server.personKeys[id] ??= {})[person.id] = person.key;
    _here.add((id, person.id));
    server.setPerson(id, person.id, name);
  }

  @override
  Future<void> leave(String id, String person) async {
    _checkOnline();
    _here.remove((id, person));
    server.setPerson(id, person, null);
  }

  @override
  Future<void> write(
    String id,
    Map<String, Object> fields, {
    required String key,
  }) async {
    _checkOnline();
    final circle = server.circles[id];
    if (circle == null) throw const QuranCircleException();
    // As database.rules.json has it.
    final isHost = server.hostKeys[id] == key;
    if (!isHost && server.personKeys[id]?[circle.reciter] != key) {
      throw const QuranCircleException();
    }
    server.writes.add(fields);
    server.put(QuranCircle.fromMap(id, {...circle.toMap(), ...fields})!);
  }

  @override
  Future<void> delete(String id, {required String hostKey}) async {
    _checkOnline();
    if (server.hostKeys[id] != hostKey) throw const QuranCircleException();
    server.remove(id);
  }
}
