import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/models/quran_circle.dart';
import 'package:shia_companion/services/quran_circle_remote.dart';
import 'package:shia_companion/utils/quran_index.dart';

/// A server on this computer that says what it is told to: what the real one
/// does is tested where it is (cloudflare/circles/worker.test.js).
class _Server {
  _Server(this._http);

  static Future<_Server> start() async {
    final server = _Server(await HttpServer.bind('127.0.0.1', 0));
    server._http.listen((request) async {
      server.paths.add(request.uri.path);
      final socket = await WebSocketTransformer.upgrade(request);
      server.sockets.add(socket);
      if (server.greeting case final greeting?)
        socket.add(jsonEncode(greeting));
      socket.listen((text) => server._hear(socket, text as String));
    });
    return server;
  }

  final HttpServer _http;
  final List<String> paths = [];
  final List<WebSocket> sockets = [];
  final List<String> heard = [];

  /// Sent to each phone that connects.
  Map<String, Object?>? greeting = {
    't': 'circle',
    'name': 'Thursday',
    'host': 'h',
    'by': 'h',
    'who': 'Ali',
    'p': '1:1/1',
    'on': true,
    'v': 1,
    'n': 1,
    'here': true,
  };

  /// What a request is answered with; null for silence.
  String? answer = 'ok';
  bool answersPings = true;

  void _hear(WebSocket socket, String text) {
    heard.add(text);
    if (text == 'ping') {
      if (answersPings) socket.add('pong');
      return;
    }
    final request = (jsonDecode(text) as Map)['r'];
    if (request != null && answer != null) {
      socket.add(jsonEncode({'t': answer, 'r': request}));
    }
  }

  void tell(Map<String, Object?> message) =>
      sockets.last.add(jsonEncode(message));

  Uri get address => Uri.parse('ws://127.0.0.1:${_http.port}');
  Future<void> stop() => _http.close(force: true);
}

Future<void> _until(bool Function() isSo, {String? reason}) async {
  for (var i = 0; i < 400 && !isSo(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(isSo(), isTrue, reason: reason);
}

const QuranCirclePerson _ali = (id: 'a', key: 'key');

void main() {
  late _Server server;
  late QuranCircleServer remote;
  late List<QuranCircle?> circles;
  late List<Object> errors;
  late List<bool> connection;
  final subscriptions = <StreamSubscription<Object?>>[];

  QuranCircleServer phone({Duration pingAfter = const Duration(seconds: 45)}) =>
      QuranCircleServer(
        address: server.address,
        pingAfter: pingAfter,
        answerWithin: const Duration(milliseconds: 150),
        retryAfter: const Duration(milliseconds: 10),
      );

  void open() {
    subscriptions
      ..add(
        remote
            .watch('c')
            .listen((it) => circles.add(it.circle), onError: errors.add),
      )
      ..add(remote.watchConnection('c').listen(connection.add));
  }

  Future<void> close() async {
    await Future.wait([for (final it in subscriptions) it.cancel()]);
    subscriptions.clear();
  }

  setUp(() async {
    server = await _Server.start();
    remote = phone();
    circles = [];
    errors = [];
    connection = [];
  });

  tearDown(() async {
    await close();
    await server.stop();
  });

  test('follows the circle over one connection', () async {
    open();
    await _until(() => connection.contains(true));
    expect(connection, [false, true]);
    expect(circles.single!.reciterName, 'Ali');

    server.tell({'t': 'circle', 'p': '1:2/1', 'v': 2, 'n': 7});
    await _until(() => circles.length == 2);
    expect('${circles.last!.place}', '1:2/1');
    expect(circles.last!.count, 7);
    expect(circles.last!.name, 'Thursday', reason: 'kept from before');
    expect(server.paths, ['/c']);
  });

  test('a circle that is not there is none', () async {
    server.greeting = {'t': 'gone'};
    open();
    await _until(() => circles.isNotEmpty);
    expect(circles, [null]);
  });

  test('a circle it cannot read is not a deleted one', () async {
    server.greeting = {'t': 'circle', 'name': 'Thursday', 'p': 'x'};
    open();
    await _until(() => errors.isNotEmpty);
    expect(circles, isEmpty);
  });

  test('sends a move with the key, and hears that it was refused', () async {
    open();
    await _until(() => connection.contains(true));
    await remote.enter('c', _ali, 'Ali');
    await remote.write('c', {'p': '1:2/1', 'v': 4}, key: 'K');
    expect(jsonDecode(server.heard.last), {
      't': 'set',
      'key': 'K',
      'v': 4,
      'f': {'p': '1:2/1'},
      'r': 2,
    });

    server.answer = 'no';
    await expectLater(
      remote.write('c', {'on': false}, key: 'K'),
      throwsA(isA<QuranCircleException>()),
    );
    expect(connection.last, isTrue, reason: 'refused is not disconnected');
  });

  test('connects again after a drop, and says the circle first', () async {
    open();
    await _until(() => connection.contains(true));
    final said = <String>[];
    subscriptions
      ..add(remote.watch('c').skip(1).listen((_) => said.add('circle')))
      ..add(
        remote.watchConnection('c').skip(1).listen((it) => said.add('$it')),
      );
    await Future<void>.delayed(Duration.zero);

    await server.sockets.last.close();
    await _until(() => said.length == 3);
    expect(said, ['false', 'circle', 'true']);
    expect(server.paths, hasLength(2));
  });

  test('a write with no connection fails at once', () async {
    await expectLater(
      remote.write('c', {'on': true}, key: 'K'),
      throwsA(isA<QuranCircleException>()),
    );
    open();
    await expectLater(
      remote.write('c', {'on': true}, key: 'K'),
      throwsA(isA<QuranCircleException>()),
    );
  });

  test('a write under way when the connection drops fails', () async {
    open();
    await _until(() => connection.contains(true));
    server.answer = null;
    final write = expectLater(
      remote.write('c', {'on': true}, key: 'K'),
      throwsA(isA<QuranCircleException>()),
    );
    await _until(() => server.heard.isNotEmpty);
    await server.sockets.last.close();
    await write;
  });

  test('a connection that has died quietly is found out', () async {
    remote = phone(pingAfter: const Duration(milliseconds: 100));
    server.greeting = {...server.greeting!, 'on': false};
    open();
    await _until(() => server.heard.contains('ping'));
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(connection, [false, true], reason: 'answered');

    server.answersPings = false;
    await _until(() => connection.length >= 4);
    expect(connection.take(4), [false, true, false, true]);
  });

  test('a follower asks after the reciter, who says they are there', () async {
    remote = phone(pingAfter: const Duration(milliseconds: 100));
    open();
    await _until(() => server.heard.contains('{"t":"check"}'));
    expect(server.heard, isNot(contains('ping')));

    server.heard.clear();
    await remote.enter('c', (id: 'h', key: 'key'), 'Ali');
    server.tell({'t': 'circle', 'here': true});
    await _until(() => server.heard.contains('ping'));
    expect(server.heard, isNot(contains('{"t":"check"}')));
  });

  test('back in front, the app finds a dead connection quickly', () async {
    open();
    await _until(() => connection.contains(true));
    server.answersPings = false;
    remote.checkConnection('c');
    await _until(() => connection.length == 4);
    expect(connection, [false, true, false, true]);
  });

  test('asks who is here only while that is listened to', () async {
    open();
    await _until(() => connection.contains(true));
    final people = <Map<String, String>>[];
    final watch = remote.watchPeople('c').listen(people.add);
    await _until(() => server.heard.contains('{"t":"watch","on":true}'));
    server
      ..tell({
        't': 'people',
        'people': {'h': 'Ali'},
      })
      ..tell({'t': 'person', 'id': 'z', 'name': ''})
      ..tell({'t': 'person', 'id': 'h', 'name': null});
    await _until(() => people.length == 3);
    expect(people, [
      {'h': 'Ali'},
      {'h': 'Ali', 'z': ''},
      {'z': ''},
    ]);

    // Asked again on a new connection.
    server.heard.clear();
    await server.sockets.last.close();
    await _until(() => server.heard.contains('{"t":"watch","on":true}'));
    await watch.cancel();
    await _until(() => server.heard.contains('{"t":"watch","on":false}'));
  });

  test('hangs up once nobody listens, and stays so', () async {
    open();
    await _until(() => connection.contains(true));
    await close();
    await _until(() => server.sockets.single.closeCode != null);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(server.paths, hasLength(1));
  });

  test('starts and deletes a circle without opening it', () async {
    server.greeting = {'t': 'gone'};
    const circle = QuranCircle(
      id: 'c',
      name: 'Thursday',
      host: 'a',
      reciter: 'a',
      reciterName: 'Ali',
      place: QuranCirclePlace(VerseKey(2, 255), byJuz: true),
    );
    await remote.create(circle, hostKey: 'K', host: _ali);
    expect(jsonDecode(server.heard.single), {
      't': 'create',
      'hostKey': 'K',
      'person': 'a',
      'key': 'key',
      'name': 'Thursday',
      'who': 'Ali',
      'p': '2:255/3',
      'r': 1,
    });
    await remote.delete('c', hostKey: 'K');
    server.answer = 'no';
    await expectLater(
      remote.delete('c', hostKey: 'x'),
      throwsA(isA<QuranCircleException>()),
    );
    await server.stop();
    await expectLater(
      remote.create(circle, hostKey: 'K', host: _ali),
      throwsA(isA<QuranCircleException>()),
    );
  });
}
