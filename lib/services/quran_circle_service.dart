import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/quran_circle.dart';
import '../utils/quran_index.dart';
import '../utils/random_token.dart';
import '../utils/shared_preferences.dart';
import 'quran_circle_remote.dart';

/// A circle this device has started or opened, and what only this device
/// knows about it.
@immutable
class JoinedCircle {
  const JoinedCircle({
    required this.circle,
    required this.person,
    required this.openedAt,
    this.hostKey,
    this.myName = '',
  });

  static JoinedCircle? fromJson(dynamic value) {
    if (value is! Map) return null;
    final circle = QuranCircle.fromMap(
      value['id']?.toString() ?? '',
      value['circle'],
    );
    final person = value['person']?.toString() ?? '';
    final personKey = value['personKey']?.toString() ?? '';
    if (circle == null || person.isEmpty || personKey.isEmpty) return null;
    final hostKey = value['hostKey']?.toString() ?? '';
    return JoinedCircle(
      circle: circle,
      person: (id: person, key: personKey),
      openedAt:
          DateTime.tryParse(value['openedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      hostKey: hostKey.isEmpty ? null : hostKey,
      myName: value['myName']?.toString() ?? '',
    );
  }

  /// The circle as last seen.
  final QuranCircle circle;

  /// Who this reader is in it. The same each time they come back, so the
  /// turn is still theirs after a dropped connection.
  final QuranCirclePerson person;

  /// When it was started or last opened here; the list is newest first.
  final DateTime openedAt;

  /// The key that lets this device take the turn back, pause and delete the
  /// circle: kept only where it was started.
  final String? hostKey;

  /// The name given in this circle, empty for a guest.
  final String myName;

  String get id => circle.id;
  bool get isHost => hostKey != null;

  JoinedCircle copyWith({
    QuranCircle? circle,
    DateTime? openedAt,
    String? myName,
  }) => JoinedCircle(
    circle: circle ?? this.circle,
    person: person,
    openedAt: openedAt ?? this.openedAt,
    hostKey: hostKey,
    myName: myName ?? this.myName,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'circle': circle.toMap(),
    'person': person.id,
    'personKey': person.key,
    'openedAt': openedAt.toUtc().toIso8601String(),
    'hostKey': ?hostKey,
    'myName': myName,
  };
}

/// Quran circles: one person recites, and everyone else's page follows.
///
/// The circles are on the server ([QuranCircleRemote]); which of them this
/// reader has opened, and the keys and name they have there, stay on the
/// device, since nobody signs in for this. An open one is a
/// [QuranCircleSession].
class QuranCircleService extends ChangeNotifier {
  QuranCircleService({QuranCircleRemote? remote, DateTime Function()? now})
    : _remote = remote ?? QuranCircleServer(),
      _now = now ?? DateTime.now;

  /// Tests put one of their own here.
  static QuranCircleService instance = QuranCircleService();

  static const String _joinedKey = 'quran_circles';
  static const String _nameKey = 'quran_circle_person_name';

  /// A hand-typed link can have anything in it; the server need not be asked.
  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  final QuranCircleRemote _remote;
  final DateTime Function() _now;
  final Map<String, JoinedCircle> _joined = {};
  bool _restored = false;

  /// Reads what is kept on the device; cheap, and safe to call again.
  void restore() {
    if (_restored || !SP.isInitialized) return;
    _restored = true;
    final stored = SP.prefs.getString(_joinedKey);
    if (stored == null) return;
    try {
      final list = jsonDecode(stored);
      if (list is! List) return;
      for (final item in list) {
        final joined = JoinedCircle.fromJson(item);
        if (joined != null) _joined[joined.id] = joined;
      }
    } catch (error) {
      debugPrint('Unable to read Quran circles: $error');
    }
  }

  /// The circles this reader started or opened, the last opened first. As
  /// last seen: showing them asks the server nothing.
  List<JoinedCircle> get joined {
    restore();
    return _joined.values.toList()
      ..sort((a, b) => b.openedAt.compareTo(a.openedAt));
  }

  JoinedCircle? byId(String id) {
    restore();
    return _joined[id];
  }

  /// The name the reader last gave in a circle, to offer in the next.
  String get lastName =>
      SP.isInitialized ? SP.prefs.getString(_nameKey) ?? '' : '';

  Future<void> _keep(JoinedCircle joined) {
    _joined[joined.id] = joined;
    return _changed();
  }

  Future<void> _changed() async {
    notifyListeners();
    if (!SP.isInitialized) return;
    await SP.prefs.setString(
      _joinedKey,
      jsonEncode([for (final circle in _joined.values) circle.toJson()]),
    );
  }

  static QuranCirclePerson _newPerson() =>
      (id: randomToken(16), key: randomToken(32));

  /// Starts a circle at [place], with the turn this reader's. Throws a
  /// [QuranCircleException] when it could not be saved.
  Future<JoinedCircle> start({
    required String name,
    required String myName,
    required QuranCirclePlace place,
  }) async {
    restore();
    final person = _newPerson();
    final hostKey = randomToken(32);
    final joined = JoinedCircle(
      circle: QuranCircle(
        id: randomToken(20),
        name: name,
        host: person.id,
        reciter: person.id,
        reciterName: myName,
        place: place,
      ),
      person: person,
      openedAt: _now(),
      hostKey: hostKey,
      myName: myName,
    );
    await _remote.create(joined.circle, hostKey: hostKey, host: person);
    _rememberName(myName);
    await _keep(joined);
    return joined;
  }

  void _rememberName(String name) {
    if (name.isEmpty || !SP.isInitialized) return;
    unawaited(SP.prefs.setString(_nameKey, name));
  }

  /// Opens the circle [id]; the page that shows it closes the session.
  QuranCircleSession open(String id) => QuranCircleSession._(this, id);

  static bool _canAsk(String id) => _idPattern.hasMatch(id);

  /// Keeps [circle] as the copy on the device; [opened] when the reader has
  /// just opened it, which puts it in their list. The rest, a change with
  /// every verse, is only stored as the session closes.
  void _seen(QuranCircle circle, {bool opened = false}) {
    final known = byId(circle.id);
    final joined =
        known?.copyWith(circle: circle, openedAt: opened ? _now() : null) ??
        JoinedCircle(circle: circle, person: _newPerson(), openedAt: _now());
    _joined[joined.id] = joined;
    if (opened) unawaited(_changed());
  }

  void _setMyName(String id, String name) {
    final joined = _joined[id];
    if (joined == null) return;
    _rememberName(name);
    unawaited(_keep(joined.copyWith(myName: name)));
  }

  /// Takes the circle off this reader's list, and returns what [putBack]
  /// puts back. The circle itself is untouched.
  Future<JoinedCircle?> remove(String id) async {
    restore();
    final joined = _joined.remove(id);
    if (joined != null) await _changed();
    return joined;
  }

  Future<void> putBack(JoinedCircle joined) => _keep(joined);

  /// Deletes the circle for everyone.
  Future<void> delete(String id) async {
    final hostKey = byId(id)?.hostKey;
    if (hostKey == null) throw const QuranCircleException();
    await _remote.delete(id, hostKey: hostKey);
    await remove(id);
  }
}

/// How a circle is doing, for the line that says so.
enum QuranCircleStatus {
  /// The reciter is there, and the page follows them.
  live,

  /// The circle is between sittings.
  paused,

  /// It is on, but the reciter's phone has dropped out.
  reciterAway,

  /// This device has no connection.
  offline,
}

/// One circle while its page is open: follows it, or, for whoever's turn it
/// is, moves it.
class QuranCircleSession extends ChangeNotifier {
  QuranCircleSession._(this._service, this.id) {
    QuranCircleService._canAsk(id) ? _listen() : _isGone = true;
  }

  final QuranCircleService _service;
  final String id;

  QuranCircleRemote get _remote => _service._remote;

  /// The least time between two moves sent, so that a run of taps on "next
  /// verse" goes out as one or two.
  static const Duration sendEvery = Duration(milliseconds: 400);

  /// How long a dropped connection, the reciter's or this device's own, goes
  /// unremarked: most come straight back.
  static const Duration dropGrace = Duration(seconds: 5);

  /// How long opening a circle waits before saying there is no connection.
  static const Duration openTimeout = Duration(seconds: 12);

  final List<StreamSubscription<Object?>> _subscriptions = [];
  StreamSubscription<Map<String, String>>? _peopleWatch;
  Timer? _openTimer;
  Timer? _offlineTimer;
  Timer? _awayTimer;
  Timer? _sendTimer;

  QuranCircle? _circle;
  Map<String, String> _people = const {};
  bool _isGone = false;
  bool _isUnreachable = false;
  bool _isConnected = false;
  bool _isOffline = false;
  bool _isReciterAway = false;
  bool _hasEntered = false;
  bool _isClosed = false;
  int _peopleHolds = 0;

  /// Where this reader has moved the circle to and the server has not said
  /// back yet.
  QuranCirclePlace? _draft;
  bool _isDraftSent = false;
  DateTime? _sentAt;

  /// The circle, or null until the server has answered.
  QuranCircle? get circle => _circle;

  /// The server has no such circle: deleted, or a mistyped link.
  bool get isGone => _isGone;

  /// The server could not be asked.
  bool get isUnreachable => _isUnreachable && _circle == null;

  JoinedCircle? get _joined => _service.byId(id);

  QuranCirclePlace? get place => _draft ?? _circle?.place;

  /// Who this reader is in the circle.
  String? get me => _joined?.person.id;
  String get myName => _joined?.myName ?? '';
  bool get isHost => _joined?.isHost ?? false;

  /// Whether this reader is the one everyone follows.
  bool get isMyTurn => _circle != null && _circle!.reciter == me;

  /// Whether this reader's taps move the circle now.
  bool get setsVerse => isMyTurn && _circle!.isReciting;

  /// Who is here, their names by id; empty for no name. Kept up to date for
  /// the host, the reciter, and while [holdPeople] is on.
  Map<String, String> get people => _people;

  /// Everyone here, those with a name first. The same order on every phone,
  /// so that the turn can go round by it.
  List<String> get _inOrder {
    final named = _people.keys.where((id) => _people[id]!.isNotEmpty).toList()
      ..sort((a, b) {
        final byName = _people[a]!.compareTo(_people[b]!);
        return byName != 0 ? byName : a.compareTo(b);
      });
    return [...named, ..._guests];
  }

  List<String> get _guests =>
      _people.keys.where((id) => _people[id]!.isEmpty).toList()..sort();

  /// Which guest [person] is, from 1, among those who gave no name; null for
  /// someone who did, or is not here. The same on every phone, but it can
  /// change as guests come and go.
  int? guestNumber(String person) {
    final index = _guests.indexOf(person);
    return index < 0 ? null : index + 1;
  }

  /// Everyone the turn can be passed to, in the order it goes round: first
  /// whoever comes after the one who has it. Guests come last, as most only
  /// follow.
  List<String> get nextReciters {
    final reciter = _circle?.reciter;
    final order = _inOrder;
    final at = reciter == null ? -1 : order.indexOf(reciter);
    final round = [...order.skip(at + 1), ...order.take(at < 0 ? 0 : at)];
    return [
      ...round.where((id) => _people[id]!.isNotEmpty),
      ...round.where((id) => _people[id]!.isEmpty),
    ];
  }

  /// How many are here, this reader included.
  int get count => _circle?.count ?? 1;

  QuranCircleStatus get status {
    if (_isOffline) return QuranCircleStatus.offline;
    if (!(_circle?.isReciting ?? false)) return QuranCircleStatus.paused;
    return _isReciterAway && !isMyTurn
        ? QuranCircleStatus.reciterAway
        : QuranCircleStatus.live;
  }

  void _listen() {
    _openTimer = Timer(openTimeout, () {
      _isUnreachable = true;
      _notify();
    });
    _subscriptions
      ..add(
        _remote
            .watch(id)
            .listen(
              (snapshot) => _handleCircle(snapshot.circle),
              onError: _handleError,
            ),
      )
      ..add(
        _remote
            .watchConnection(id)
            .listen(_handleConnection, onError: _handleError),
      );
  }

  void _handleError(Object error) {
    debugPrint('Quran circle unavailable: $error');
    _isUnreachable = true;
    _notify();
  }

  /// Asks again, after [isUnreachable].
  void retry() {
    if (_isClosed || !QuranCircleService._canAsk(id)) return;
    _cancelWatches();
    _isUnreachable = false;
    _listen();
    _notify();
  }

  /// Looks at the connection now rather than at its next turn: the app is
  /// back in front, and the phone may have dropped it meanwhile.
  void checkConnection() => _remote.checkConnection(id);

  void _handleCircle(QuranCircle? latest) {
    _openTimer?.cancel();
    _isUnreachable = false;
    if (latest == null) {
      _isGone = true;
      _circle = null;
      unawaited(_service.remove(id));
      _notify();
      return;
    }
    final before = _circle;
    var circle = latest;
    if (before != null && latest.version < before.version) {
      // The server stores only some of the moves, and has lost the last few.
      // This phone saw them, and the reciter's tells it again.
      circle = latest.movedTo(before.place, version: before.version);
      if (circle.reciter == me) _draft ??= before.place;
    }
    _circle = circle;
    _service._seen(circle, opened: before == null);
    // The server has said back what was sent, or the turn has passed on.
    if (_draft != null &&
        (!isMyTurn || (_isDraftSent && circle.place == _draft))) {
      _dropDraft();
    }
    unawaited(_enterIfReady());
    _syncPeopleWatch();
    _syncReciterAway(circle);
    _notify();
  }

  void _handleConnection(bool isConnected) {
    _isConnected = isConnected;
    if (isConnected) {
      _offlineTimer?.cancel();
      _isOffline = false;
      unawaited(_enterIfReady());
      if (_draft != null) _send();
    } else {
      // The server takes this reader out of the circle when their connection
      // drops, so each new one puts them back.
      _hasEntered = false;
      _offlineTimer?.cancel();
      _offlineTimer = Timer(dropGrace, () {
        _isOffline = true;
        _notify();
      });
    }
    _notify();
  }

  Future<void> _enterIfReady() async {
    final joined = _joined;
    if (_hasEntered || !_isConnected || _circle == null || joined == null) {
      return;
    }
    _hasEntered = true;
    try {
      await _remote.enter(id, joined.person, joined.myName);
    } on QuranCircleException {
      _hasEntered = false;
    }
  }

  /// Watches who is here only where it is shown: in a large circle every
  /// arrival would otherwise be sent to everyone.
  void _syncPeopleWatch() {
    final circle = _circle;
    final wantsPeople =
        circle != null && (isHost || isMyTurn || _peopleHolds > 0);
    if (wantsPeople && _peopleWatch == null) {
      _peopleWatch = _remote
          .watchPeople(id)
          .listen(_handlePeople, onError: _handleError);
    } else if (!wantsPeople && _peopleWatch != null) {
      unawaited(_peopleWatch!.cancel());
      _peopleWatch = null;
      _people = const {};
    }
  }

  /// A reciter who is not there is not remarked on for [dropGrace].
  void _syncReciterAway(QuranCircle circle) {
    if (circle.isReciterHere) {
      _awayTimer?.cancel();
      _awayTimer = null;
      _isReciterAway = false;
    } else if (!_isReciterAway) {
      _awayTimer ??= Timer(dropGrace, () {
        _isReciterAway = true;
        _notify();
      });
    }
  }

  void _handlePeople(Map<String, String> people) {
    _people = people;
    _notify();
  }

  /// Keeps [people] up to date while a list of them is open.
  void holdPeople() {
    _peopleHolds++;
    _syncPeopleWatch();
  }

  void releasePeople() {
    _peopleHolds--;
    if (!_isClosed) _syncPeopleWatch();
  }

  // --- Reciting ---

  /// Moves the circle to [verse], for whoever's turn it is.
  void moveTo(VerseKey verse) {
    final current = place;
    if (!setsVerse || current == null) return;
    _move(current.at(verse));
  }

  void next() => _step(place?.next);

  void previous() => _step(place?.previous);

  void _step(QuranCirclePlace? to) {
    if (setsVerse && to != null) _move(to);
  }

  void _move(QuranCirclePlace to) {
    if (to == place) return;
    _draft = to;
    _isDraftSent = false;
    _notify();
    final since = _sentAt == null
        ? sendEvery
        : _service._now().difference(_sentAt!);
    if (_sendTimer?.isActive ?? false) return;
    if (since.isNegative || since >= sendEvery) {
      _send();
    } else {
      _sendTimer = Timer(sendEvery - since, _send);
    }
  }

  /// Sends where the reciter is now. Without a connection it waits for one,
  /// so that everyone is taken to the last verse passed meanwhile and not
  /// through them all.
  void _send() {
    final draft = _draft;
    if (draft == null || _isDraftSent || _isClosed) return;
    if (!_isConnected || !setsVerse) return;
    _isDraftSent = true;
    _sentAt = _service._now();
    unawaited(() async {
      try {
        await _write(_moveTo(draft));
        // Said back before the write was: nothing more is coming.
        if (_draft == draft && _circle?.place == draft) _dropDraft();
      } on QuranCircleException {
        // Still on the reciter's own page, and sent again with the next
        // move or connection.
        if (_draft == draft) _isDraftSent = false;
      }
    }());
  }

  void _dropDraft() {
    _draft = null;
    _isDraftSent = false;
  }

  /// With the last version seen, which the server numbers this move above.
  Map<String, Object> _moveTo(QuranCirclePlace place) => {
    'p': '$place',
    'v': _circle?.version ?? 0,
  };

  Future<void> _write(Map<String, Object> fields) async {
    final joined = _joined;
    if (joined == null || !_isConnected) throw const QuranCircleException();
    return _remote.write(id, fields, key: joined.hostKey ?? joined.person.key);
  }

  /// Starts the sitting, or ends it for now.
  Future<void> setReciting(bool isReciting) => _write({'on': isReciting});

  /// Gives the turn to [person], who is in the circle.
  Future<void> passTo(String person) =>
      _write({'by': person, 'who': _people[person] ?? ''});

  /// Takes the turn back, for the host.
  Future<void> takeTurn() async {
    final me = this.me;
    if (me == null || !isHost) throw const QuranCircleException();
    await _write({'by': me, 'who': myName, 'on': true});
  }

  /// Gives the turn back to the host; with no host there, the circle pauses
  /// until they return.
  Future<void> handBack() async {
    final host = _circle?.host;
    if (host == null) return;
    await _write({
      'by': host,
      'who': _people[host] ?? '',
      if (!_people.containsKey(host)) 'on': false,
    });
  }

  /// The name others see; empty for a guest again.
  Future<void> setMyName(String name) async {
    final person = _joined?.person;
    if (person == null || !_isConnected) throw const QuranCircleException();
    await _remote.enter(id, person, name);
    _service._setMyName(id, name);
    if (isMyTurn) await _write({'who': name});
    _notify();
  }

  /// Leaves the circle as its page closes, which closes the connection. A reciter leaves the turn with
  /// the host, or, being the host, pauses the circle.
  Future<void> close() async {
    if (_isClosed) return;
    final wasMyTurn = setsVerse;
    final draft = _draft;
    if (wasMyTurn && _isConnected) {
      try {
        if (draft != null && !_isDraftSent) await _write(_moveTo(draft));
        isHost ? await setReciting(false) : await handBack();
      } on QuranCircleException {
        // The others see the reciter drop out instead.
        debugPrint('Quran circle: left without a word');
      }
    }
    _isClosed = true;
    _cancelWatches();
    // Not waiting for the server to say a last move back.
    final circle = _circle;
    if (draft != null && circle != null) {
      _service._seen(circle.movedTo(draft));
    }
    unawaited(_service._changed());
  }

  void _cancelWatches() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    unawaited(_peopleWatch?.cancel());
    _peopleWatch = null;
    for (final timer in [_openTimer, _offlineTimer, _awayTimer, _sendTimer]) {
      timer?.cancel();
    }
    _awayTimer = null;
    _sendTimer = null;
  }

  void _notify() {
    if (!_isClosed && !_isDisposed) notifyListeners();
  }

  bool _isDisposed = false;

  /// Closes the session and lets go of it. Listeners must be gone.
  @override
  void dispose() {
    _isDisposed = true;
    unawaited(close());
    super.dispose();
  }
}
