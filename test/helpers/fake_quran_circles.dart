import 'dart:async';
import 'dart:math';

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

  /// The circle [id] as the server tells it: with who is here counted.
  QuranCircle? _view(String id) {
    final circle = circles[id];
    final here = people[id] ?? const {};
    return circle == null
        ? null
        : QuranCircle.fromMap(id, {
            ...circle.toMap(),
            'n': here.length,
            'here': here.containsKey(circle.reciter),
          });
  }

  Stream<T> _watch<T>(String id, T Function() read) {
    late final StreamController<T> controller;
    StreamSubscription<String>? changes;
    controller = StreamController(
      onListen: () {
        controller.add(read());
        changes = _changes.stream
            .where((changed) => changed == id)
            .listen((_) => controller.add(read()));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }
}

/// One phone's connection to [server].
class FakeQuranCircleRemote implements QuranCircleRemote {
  FakeQuranCircleRemote(this.server);

  final FakeQuranCircles server;
  final _connection = StreamController<bool>.broadcast();
  final Set<(String, String)> _here = {};
  bool _isConnected = true;

  /// How long the server takes to answer a change.
  Duration writeDelay = Duration.zero;

  /// Drops the connection, or brings it back. The server takes out whoever
  /// was on it, as it does when a socket closes.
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
      server._watch(id, () => (circle: server._view(id))).distinct();

  @override
  Stream<Map<String, String>> watchPeople(String id) =>
      server._watch(id, () => {...?server.people[id]});

  /// Whoever entered is out again once nobody listens, as when the socket
  /// closes.
  @override
  Stream<bool> watchConnection(String id) {
    late final StreamController<bool> controller;
    StreamSubscription<bool>? changes;
    controller = StreamController(
      onListen: () {
        controller.add(_isConnected);
        changes = _connection.stream.listen(controller.add);
      },
      onCancel: () {
        changes?.cancel();
        for (final here in _here.where((here) => here.$1 == id).toList()) {
          _here.remove(here);
          server.setPerson(id, here.$2, null);
        }
      },
    );
    return controller.stream;
  }

  @override
  void checkConnection(String id) {}

  @override
  Future<void> enter(String id, QuranCirclePerson person, String name) async {
    _checkOnline();
    (server.personKeys[id] ??= {})[person.id] = person.key;
    _here.add((id, person.id));
    server.setPerson(id, person.id, name);
  }

  @override
  Future<void> write(
    String id,
    Map<String, Object> fields, {
    required String key,
  }) async {
    _checkOnline();
    if (writeDelay > Duration.zero) await Future<void>.delayed(writeDelay);
    final circle = server.circles[id];
    if (circle == null) throw const QuranCircleException();
    // As cloudflare/circles/worker.js has it.
    final isHost = server.hostKeys[id] == key;
    if (!isHost && server.personKeys[id]?[circle.reciter] != key) {
      throw const QuranCircleException();
    }
    server.writes.add(fields);
    final seen = fields['v'] as int? ?? 0;
    final version = max(circle.version, seen) + 1;
    server.put(
      QuranCircle.fromMap(id, {
        ...circle.toMap(),
        ...fields,
        'v': fields.containsKey('p') ? version : circle.version,
      })!,
    );
  }

  @override
  Future<void> delete(String id, {required String hostKey}) async {
    _checkOnline();
    if (server.hostKeys[id] != hostKey) throw const QuranCircleException();
    server.remove(id);
  }
}
