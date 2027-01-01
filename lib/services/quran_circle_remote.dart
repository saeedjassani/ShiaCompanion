import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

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

/// Where Quran circles are kept. [QuranCircleServer] in the app; tests keep
/// them in memory.
///
/// A circle is connected to for as long as one of its streams is listened to.
/// Whoever [enter]ed is in it until then, or until the connection drops.
abstract class QuranCircleRemote {
  Future<void> create(
    QuranCircle circle, {
    required String hostKey,
    required QuranCirclePerson host,
  });

  /// The circle as it is, and as it changes. Says nothing until the server
  /// has answered. After a dropped connection it comes before
  /// [watchConnection] says that there is one again.
  Stream<QuranCircleSnapshot> watch(String id);

  /// Everyone in the circle now, their names by id; empty for no name.
  Stream<Map<String, String>> watchPeople(String id);

  /// Whether this device is connected to the circle.
  Stream<bool> watchConnection(String id);

  /// Finds out now whether the connection still works, and connects again at
  /// once if not.
  void checkConnection(String id);

  /// Puts [person] in the circle, or changes their name.
  Future<void> enter(String id, QuranCirclePerson person, String name);

  /// Changes [fields] of the circle, with the host's or the reciter's [key].
  Future<void> write(
    String id,
    Map<String, Object> fields, {
    required String key,
  });

  Future<void> delete(String id, {required String hostKey});
}

/// Quran circles on their own server, `cloudflare/circles/worker.js`, which
/// says what is sent. Each circle open here is one WebSocket.
///
/// Neither Firestore nor the Realtime Database, where every verse is paid for
/// once for each follower (docs/QURAN_CIRCLE.md).
class QuranCircleServer implements QuranCircleRemote {
  QuranCircleServer({
    Uri? address,
    this.pingAfter = const Duration(seconds: 45),
    this.answerWithin = const Duration(seconds: 10),
    this.retryAfter = const Duration(milliseconds: 500),
  }) : _address = address ?? Uri.parse(_defaultAddress);

  /// A server run on this computer, say: `cd cloudflare/circles && npx
  /// wrangler dev`, and `--dart-define=QURAN_CIRCLES_URL=ws://localhost:8787`.
  static const String _defaultAddress = String.fromEnvironment(
    'QURAN_CIRCLES_URL',
    defaultValue: 'wss://circles.shiacompanion.app',
  );

  final Uri _address;

  /// How long a connection is silent before it is tried: a phone that loses
  /// its signal is told nothing. The server takes a reciter silent for 50
  /// seconds to be away, and Cloudflare closes a connection after 100.
  final Duration pingAfter;

  /// How long an answer takes before the connection counts as lost.
  final Duration answerWithin;

  /// The wait before the first new attempt; it doubles up to [_retryAtMost].
  final Duration retryAfter;
  static const Duration _retryAtMost = Duration(seconds: 15);

  final Map<String, _Connection> _connections = {};

  Uri _addressOf(String id) => _address.replace(path: '/$id');

  _Connection _connection(String id) =>
      _connections[id] ??= _Connection(this, id);

  @override
  Stream<QuranCircleSnapshot> watch(String id) => _connection(id).circles;

  @override
  Stream<Map<String, String>> watchPeople(String id) => _connection(id).people;

  @override
  Stream<bool> watchConnection(String id) => _connection(id).isConnected;

  @override
  void checkConnection(String id) => _connections[id]?.check();

  @override
  Future<void> enter(String id, QuranCirclePerson person, String name) async {
    final connection = _connections[id];
    if (connection == null) throw const QuranCircleException();
    connection.me = person.id;
    await connection.ask({
      't': 'enter',
      'person': person.id,
      'key': person.key,
      'name': name,
    });
  }

  @override
  Future<void> write(
    String id,
    Map<String, Object> fields, {
    required String key,
  }) async {
    final connection = _connections[id];
    if (connection == null) throw const QuranCircleException();
    final version = fields['v'];
    await connection.ask({
      't': 'set',
      'key': key,
      'v': ?version,
      'f': {...fields}..remove('v'),
    });
  }

  @override
  Future<void> create(
    QuranCircle circle, {
    required String hostKey,
    required QuranCirclePerson host,
  }) => _askOnce(circle.id, {
    't': 'create',
    'hostKey': hostKey,
    'person': host.id,
    'key': host.key,
    'name': circle.name,
    'who': circle.reciterName,
    'p': '${circle.place}',
  });

  @override
  Future<void> delete(String id, {required String hostKey}) =>
      _askOnce(id, {'t': 'delete', 'key': hostKey});

  /// Asks one thing of a circle that is not open here.
  Future<void> _askOnce(String id, Map<String, Object> message) async {
    WebSocketChannel? channel;
    try {
      channel = WebSocketChannel.connect(_addressOf(id));
      await channel.ready.timeout(answerWithin);
      channel.sink.add(jsonEncode({...message, 'r': 1}));
      final answer = await channel.stream
          .map((text) => jsonDecode(text as String) as Map<String, dynamic>)
          .firstWhere((message) => message['r'] == 1)
          .timeout(answerWithin);
      if (answer['t'] != 'ok') throw const QuranCircleException();
    } catch (_) {
      throw const QuranCircleException();
    } finally {
      unawaited(channel?.sink.close().catchError((_) {}));
    }
  }
}

/// The WebSocket to one circle, made again whenever it drops, for as long as
/// anyone listens.
class _Connection {
  _Connection(this._server, this.id);

  final QuranCircleServer _server;
  final String id;
  static final Random _random = Random();

  /// The id this reader entered the circle under.
  String? me;

  WebSocketChannel? _channel;
  bool _isConnected = false;
  Map<String, Object?> _fields = {};
  QuranCircleSnapshot? _latest;
  Map<String, String>? _people;

  final _circleChanges = StreamController<QuranCircleSnapshot>.broadcast();
  final _peopleChanges = StreamController<Map<String, String>>.broadcast();
  final _connectionChanges = StreamController<bool>.broadcast();
  int _listeners = 0;
  int _peopleListeners = 0;

  final Map<int, Completer<void>> _asked = {};
  int _requests = 0;
  int _attempts = 0;
  Timer? _retryTimer;
  Timer? _quietTimer;
  Timer? _answerTimer;

  Stream<QuranCircleSnapshot> get circles =>
      _listen(_circleChanges, () => _latest);

  Stream<bool> get isConnected =>
      _listen(_connectionChanges, () => _isConnected);

  Stream<Map<String, String>> get people => _listen(
    _peopleChanges,
    () => _people,
    onListen: () {
      if (_peopleListeners++ == 0 && _isConnected) _watchPeople(true);
    },
    onCancel: () {
      if (--_peopleListeners > 0) return;
      _people = null;
      if (_isConnected) _watchPeople(false);
    },
  );

  /// What [changes] says, after what is [current]; connected to the circle
  /// while it is listened to.
  Stream<T> _listen<T>(
    StreamController<T> changes,
    T? Function() current, {
    void Function()? onListen,
    void Function()? onCancel,
  }) {
    late final StreamController<T> controller;
    StreamSubscription<T>? subscription;
    controller = StreamController<T>(
      onListen: () {
        subscription = changes.stream.listen(
          controller.add,
          onError: controller.addError,
        );
        if (current() case final value?) controller.add(value);
        if (_listeners++ == 0) unawaited(_connect());
        onListen?.call();
      },
      onCancel: () {
        unawaited(subscription?.cancel());
        onCancel?.call();
        if (--_listeners == 0) _close();
      },
    );
    return controller.stream;
  }

  bool get _isClosed => _listeners == 0;

  void _close() {
    if (_server._connections[id] == this) _server._connections.remove(id);
    _retryTimer?.cancel();
    _drop();
  }

  Future<void> _connect() async {
    _retryTimer?.cancel();
    final WebSocketChannel channel;
    try {
      channel = WebSocketChannel.connect(_server._addressOf(id));
    } catch (_) {
      _retry();
      return;
    }
    _channel = channel;
    try {
      await channel.ready.timeout(_server.answerWithin);
    } catch (_) {
      _lost(channel);
      return;
    }
    if (_channel != channel) return;
    channel.stream.listen(
      (text) => _handle(channel, text),
      onDone: () => _lost(channel),
      onError: (_) => _lost(channel),
    );
  }

  /// [channel] is no use any more; another takes its place.
  void _lost(WebSocketChannel channel) {
    if (_channel != channel) return;
    _drop();
    if (!_isClosed) _retry();
  }

  void _drop() {
    final channel = _channel;
    _channel = null;
    _quietTimer?.cancel();
    _answerTimer?.cancel();
    _answerTimer = null;
    unawaited(channel?.sink.close().catchError((_) {}));
    for (final asked in _asked.values) {
      asked.completeError(const QuranCircleException());
    }
    _asked.clear();
    if (_isConnected) {
      _isConnected = false;
      _connectionChanges.add(false);
    }
  }

  void _retry() {
    final wait = min(
      _server.retryAfter.inMilliseconds * pow(2, min(_attempts++, 10)),
      QuranCircleServer._retryAtMost.inMilliseconds,
    );
    // Not all at once, when it was the server that went.
    _retryTimer = Timer(
      Duration(milliseconds: (wait * (0.5 + _random.nextDouble() / 2)).round()),
      _connect,
    );
  }

  void check() {
    final channel = _channel;
    if (_isConnected && channel != null) {
      _expectAnswer(channel, within: _server.answerWithin ~/ 3);
      channel.sink.add('ping');
    } else if (channel == null && !_isClosed) {
      _attempts = 0;
      unawaited(_connect());
    }
  }

  void _handle(WebSocketChannel channel, Object? text) {
    if (_channel != channel) return;
    _answerTimer?.cancel();
    _answerTimer = null;
    final message = text == 'pong' ? null : _decode(text);
    switch (message?['t']) {
      case 'circle':
        _handleCircle(message!..remove('t'));
      case 'gone':
        _latest = (circle: null);
        _circleChanges.add(_latest!);
      case 'people':
        final people = message!['people'];
        _setPeople({
          if (people is Map)
            for (final person in people.entries)
              '${person.key}': '${person.value ?? ''}',
        });
      case 'person':
        final people = {...?_people};
        final name = message!['name'];
        name == null
            ? people.remove(message['id'])
            : people['${message['id']}'] = '$name';
        _setPeople(people);
      case 'ok':
        _asked.remove(message!['r'])?.complete();
      case 'no':
        _asked
            .remove(message!['r'])
            ?.completeError(const QuranCircleException());
    }
    if (!_isReciter) _awaitQuiet();
  }

  static Map<String, dynamic>? _decode(Object? text) {
    try {
      final message = jsonDecode(text! as String);
      return message is Map<String, dynamic> ? message : null;
    } catch (error) {
      debugPrint('Quran circle: not understood: $error');
      return null;
    }
  }

  void _setPeople(Map<String, String> people) {
    if (_peopleListeners == 0) return;
    _peopleChanges.add(_people = people);
  }

  void _handleCircle(Map<String, dynamic> changes) {
    // The first message of a connection has all of it.
    _fields = _isConnected ? {..._fields, ...changes} : changes;
    final circle = QuranCircle.fromMap(id, _fields);
    if (circle == null) {
      // There, but not something this version can read: not the same as
      // deleted, which takes it off the reader's list.
      _circleChanges.addError(const QuranCircleException());
      return;
    }
    _circleChanges.add(_latest = (circle: circle));
    if (!_isConnected) {
      _isConnected = true;
      _attempts = 0;
      _connectionChanges.add(true);
      if (_peopleListeners > 0) _watchPeople(true);
    }
    _awaitQuiet();
  }

  bool get _isReciter => me != null && _fields['by'] == me;

  /// Tries the connection once it has been quiet for long enough: for the
  /// reciter since they last sent something, for the others since they last
  /// heard something. So while verses come and go, nothing else does.
  void _awaitQuiet() {
    _quietTimer?.cancel();
    final asksForReciter = !_isReciter && _fields['on'] == true;
    _quietTimer = Timer(
      // Later than the reciter's own ping, and not all at once: the answer
      // to the first goes to everyone.
      asksForReciter
          ? _server.pingAfter * (1.25 + _random.nextDouble() / 4)
          : _server.pingAfter,
      () {
        final channel = _channel;
        if (channel == null) return;
        // One still awaited keeps its own time.
        if (_answerTimer == null) {
          _expectAnswer(channel, within: _server.answerWithin);
        }
        _add(channel, asksForReciter ? '{"t":"check"}' : 'ping');
      },
    );
  }

  void _expectAnswer(WebSocketChannel channel, {required Duration within}) {
    _answerTimer?.cancel();
    _answerTimer = Timer(within, () => _lost(channel));
  }

  void _add(WebSocketChannel channel, String text) {
    channel.sink.add(text);
    _awaitQuiet();
  }

  void _watchPeople(bool on) => _add(_channel!, '{"t":"watch","on":$on}');

  /// Sends [message], and completes once the server has done it.
  Future<void> ask(Map<String, Object> message) async {
    final channel = _channel;
    if (channel == null || !_isConnected) throw const QuranCircleException();
    final request = ++_requests;
    final asked = _asked[request] = Completer<void>();
    _add(channel, jsonEncode({...message, 'r': request}));
    await asked.future.timeout(
      _server.answerWithin,
      onTimeout: () {
        _asked.remove(request);
        _lost(channel);
        throw const QuranCircleException();
      },
    );
  }
}
