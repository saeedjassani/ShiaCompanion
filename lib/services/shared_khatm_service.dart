import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/shared_khatm.dart';
import '../utils/shared_preferences.dart';
import 'shared_khatm_remote.dart';

/// A shared khatm this device has started or opened, and what only this
/// device knows about it.
@immutable
class JoinedKhatm {
  const JoinedKhatm({
    required this.khatm,
    required this.openedAt,
    this.organizerKey,
    this.claims = const {},
  });

  static JoinedKhatm? fromJson(dynamic value) {
    if (value is! Map) return null;
    final khatm = SharedKhatm.fromMap(
      value['id']?.toString() ?? '',
      value['khatm'] is Map ? value['khatm'] as Map : null,
    );
    if (khatm == null) return null;
    final claims = <String, DateTime>{};
    final rawClaims = value['claims'];
    if (rawClaims is Map) {
      for (final claim in rawClaims.entries) {
        final at = DateTime.tryParse(claim.value?.toString() ?? '');
        if (at != null) claims[claim.key.toString()] = at;
      }
    }
    final key = value['organizerKey']?.toString() ?? '';
    return JoinedKhatm(
      khatm: khatm,
      openedAt:
          DateTime.tryParse(value['openedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      organizerKey: key.isEmpty ? null : key,
      claims: claims,
    );
  }

  /// The khatm as last seen.
  final SharedKhatm khatm;

  /// When it was started or last opened here; the list is newest first.
  final DateTime openedAt;

  /// The key that lets this device rename, restart and delete the khatm:
  /// kept only where it was started.
  final String? organizerKey;

  /// The juz taken here for the reader themselves, by
  /// [SharedKhatmPart.claim], and when.
  final Map<String, DateTime> claims;

  String get id => khatm.id;
  bool get isOrganizer => organizerKey != null;

  bool isMine(int juz) => claims.containsKey(khatm.parts[juz]?.claim);

  /// The reader's own juz, in order.
  List<int> get myJuz => [
    for (var juz = 1; juz <= sharedKhatmJuzCount; juz++)
      if (isMine(juz)) juz,
  ];

  /// Those of [myJuz] still to be read.
  List<int> get myUnreadJuz => [
    for (final juz in myJuz)
      if (!khatm.parts[juz]!.done) juz,
  ];

  /// When the reader took [juz], or null if it is not theirs.
  DateTime? takenAt(int juz) => claims[khatm.parts[juz]?.claim];

  JoinedKhatm copyWith({
    SharedKhatm? khatm,
    DateTime? openedAt,
    Map<String, DateTime>? claims,
  }) => JoinedKhatm(
    khatm: khatm ?? this.khatm,
    openedAt: openedAt ?? this.openedAt,
    organizerKey: organizerKey,
    claims: claims ?? this.claims,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'khatm': khatm.toMap(),
    'openedAt': openedAt.toUtc().toIso8601String(),
    'organizerKey': ?organizerKey,
    'claims': {
      for (final claim in claims.entries)
        claim.key: claim.value.toUtc().toIso8601String(),
    },
  };
}

/// Khatm Together: khatms read by several people, a juz each.
///
/// The khatms are on the server ([SharedKhatmRemote]); which of them this
/// reader is part of, which juz are theirs and the name they go by stay on
/// the device, since nobody signs in for this.
class SharedKhatmService extends ChangeNotifier {
  SharedKhatmService({SharedKhatmRemote? remote, DateTime Function()? now})
    : _remote = remote ?? const SharedKhatmFirestore(),
      _hasOwnRemote = remote != null,
      _now = now ?? DateTime.now;

  /// Tests put one of their own here.
  static SharedKhatmService instance = SharedKhatmService();

  static const String _joinedKey = 'shared_khatms';
  static const String _nameKey = 'shared_khatm_reader_name';

  /// How long the list's copies are taken as they are before asking the
  /// server again.
  static const Duration refreshAfter = Duration(minutes: 10);

  /// Firestore throws at an id with a slash, which a hand-typed link can have.
  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  final SharedKhatmRemote _remote;
  final bool _hasOwnRemote;
  final DateTime Function() _now;
  final Map<String, JoinedKhatm> _joined = {};
  bool _restored = false;

  /// When each khatm was last heard of from the server, this run.
  final Map<String, DateTime> _checkedAt = {};

  /// Widget tests render pages without standing up Firebase.
  bool get _isLive => _hasOwnRemote || Firebase.apps.isNotEmpty;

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
        final joined = JoinedKhatm.fromJson(item);
        if (joined != null) _joined[joined.id] = joined;
      }
    } catch (error) {
      debugPrint('Unable to read shared khatms: $error');
    }
  }

  /// The khatms this reader started or opened, the last opened first.
  List<JoinedKhatm> get joined {
    restore();
    return _joined.values.toList()
      ..sort((a, b) => b.openedAt.compareTo(a.openedAt));
  }

  JoinedKhatm? byId(String id) {
    restore();
    return _joined[id];
  }

  /// The name the reader last took a juz under.
  String get readerName =>
      SP.isInitialized ? SP.prefs.getString(_nameKey) ?? '' : '';

  Future<void> _keep(JoinedKhatm joined) {
    _joined[joined.id] = joined;
    return _changed();
  }

  Future<void> _changed() async {
    notifyListeners();
    if (!SP.isInitialized) return;
    await SP.prefs.setString(
      _joinedKey,
      jsonEncode([for (final khatm in _joined.values) khatm.toJson()]),
    );
  }

  /// The khatm as it is, and as it changes, while a page shows it. Opening
  /// one puts it in the reader's list.
  Stream<SharedKhatmLookup> watch(String id) {
    if (!_idPattern.hasMatch(id)) return Stream.value(const SharedKhatmGone());
    if (!_isLive) return Stream.value(const SharedKhatmUnreachable());
    restore();
    var opened = false;
    return _remote.watch(id).map((lookup) {
      if (lookup case SharedKhatmFound(:final khatm)) {
        _checkedAt[id] = _now();
        _seen(khatm, opened: !opened);
        opened = true;
      }
      return lookup;
    });
  }

  /// Keeps [khatm] as the copy on the device; [opened] when the reader has
  /// just opened it, which joins it.
  void _seen(SharedKhatm khatm, {bool opened = false}) {
    final known = _joined[khatm.id];
    if (known == null && !opened) return;
    if (known != null && known.khatm == khatm && !opened) return;
    unawaited(
      _keep(
        known?.copyWith(khatm: khatm, openedAt: opened ? _now() : null) ??
            JoinedKhatm(khatm: khatm, openedAt: _now()),
      ),
    );
  }

  /// Brings [khatms] (all of [joined] when left out) up to date, each at
  /// most every [refreshAfter]. One the server no longer has is dropped.
  ///
  /// Every khatm asked about is a billed read, on each launch of every
  /// reader: a screen asks only for those it shows something of.
  Future<void> refresh([Iterable<JoinedKhatm>? khatms]) async {
    final due = [
      for (final khatm in khatms ?? joined)
        if (!_isFresh(khatm.id)) khatm.id,
    ];
    if (!_isLive || due.isEmpty) return;
    await Future.wait([for (final id in due) _refreshOne(id)]);
  }

  /// For Home, which only shows a juz still to be read.
  Future<void> refreshUnread() =>
      refresh(joined.where((khatm) => khatm.myUnreadJuz.isNotEmpty));

  bool _isFresh(String id) {
    final at = _checkedAt[id];
    return at != null && _now().difference(at) < refreshAfter;
  }

  Future<void> _refreshOne(String id) async {
    _checkedAt[id] = _now();
    switch (await _remote.read(id)) {
      case SharedKhatmFound(:final khatm):
        _seen(khatm);
      case SharedKhatmGone():
        await leave(id);
      case SharedKhatmUnreachable():
        _checkedAt.remove(id);
    }
  }

  /// Starts a khatm and returns it; throws a [SharedKhatmException] when it
  /// could not be saved.
  Future<SharedKhatm> start(SharedKhatmDetails details) async {
    _checkLive();
    final khatm = SharedKhatm(
      id: _remote.newId(),
      name: details.name,
      dedication: details.dedication,
      finishBy: details.finishBy,
    );
    final key = _randomToken(32);
    await _remote.create(khatm, organizerKey: key);
    await _keep(
      JoinedKhatm(khatm: khatm, openedAt: _now(), organizerKey: key),
    );
    return khatm;
  }

  /// Puts [name] down for [juz], as the reader's own unless it is
  /// [forSomeoneElse]. Throws [SharedKhatmFailure.taken] when someone was
  /// quicker.
  Future<void> take(
    String id,
    int juz, {
    required String name,
    bool forSomeoneElse = false,
  }) async {
    _checkLive();
    final part = SharedKhatmPart(name: name, claim: _randomToken(12));
    if (!forSomeoneElse) {
      if (SP.isInitialized) unawaited(SP.prefs.setString(_nameKey, name));
      // Before the server is asked, so a juz it gives is never left
      // unclaimed by the app closing in between. A claim that came to
      // nothing matches no juz, and is dropped below.
      await _setClaims(id, (claims) => claims[part.claim] = _now());
    }
    try {
      await _remote.changePart(id, juz, (current) {
        final holder = current.parts[juz];
        // Its own claim: a retry after the first try got through.
        if (holder != null && holder.claim != part.claim) {
          throw SharedKhatmException(
            SharedKhatmFailure.taken,
            takenBy: holder.name,
          );
        }
        return part;
      });
    } on SharedKhatmException catch (error) {
      if (!forSomeoneElse && error.failure != SharedKhatmFailure.failed) {
        await _setClaims(id, (claims) => claims.remove(part.claim));
      }
      rethrow;
    }
    _applyLocally(id, juz, part);
  }

  /// Ticks [juz] as read, or takes the tick off. [claim] is the
  /// [SharedKhatmPart.claim] on screen, so that a juz that has changed hands
  /// meanwhile is not ticked for its new reader.
  Future<void> setDone(
    String id,
    int juz, {
    required String claim,
    required bool done,
  }) async {
    _checkLive();
    late SharedKhatmPart changed;
    await _remote.changePart(id, juz, (current) {
      return changed = _held(current, juz, claim).withDone(done);
    });
    _applyLocally(id, juz, changed);
  }

  /// Opens [juz] again, for anyone to take.
  Future<void> free(String id, int juz, {required String claim}) async {
    _checkLive();
    await _remote.changePart(id, juz, (current) {
      _held(current, juz, claim);
      return null;
    });
    _applyLocally(id, juz, null);
    await _setClaims(id, (claims) => claims.remove(claim));
  }

  static SharedKhatmPart _held(SharedKhatm current, int juz, String claim) {
    final part = current.parts[juz];
    if (part == null || part.claim != claim) {
      throw const SharedKhatmException(SharedKhatmFailure.changed);
    }
    return part;
  }

  Future<void> edit(String id, SharedKhatmDetails details) async {
    _checkLive();
    await _remote.edit(id, details, organizerKey: _organizerKey(id));
    final joined = _joined[id];
    if (joined == null) return;
    await _keep(
      joined.copyWith(
        khatm: SharedKhatm(
          id: id,
          name: details.name,
          dedication: details.dedication,
          finishBy: details.finishBy,
          round: joined.khatm.round,
          parts: joined.khatm.parts,
        ),
      ),
    );
  }

  /// Opens every juz again, once all have been read.
  Future<void> startNextRound(String id) async {
    _checkLive();
    final joined = _joined[id];
    if (joined == null) return;
    await _remote.startRound(
      id,
      joined.khatm.round + 1,
      organizerKey: _organizerKey(id),
    );
  }

  /// Deletes the khatm for everyone.
  Future<void> delete(String id) async {
    _checkLive();
    await _remote.delete(id, organizerKey: _organizerKey(id));
    await leave(id);
  }

  /// Takes the khatm off this reader's list, and returns what
  /// [rejoin] puts back. The khatm itself is untouched.
  Future<JoinedKhatm?> leave(String id) async {
    restore();
    final joined = _joined.remove(id);
    if (joined != null) await _changed();
    return joined;
  }

  Future<void> rejoin(JoinedKhatm joined) => _keep(joined);

  String _organizerKey(String id) =>
      _joined[id]?.organizerKey ??
      (throw const SharedKhatmException(SharedKhatmFailure.failed));

  void _checkLive() {
    restore();
    if (!_isLive) throw const SharedKhatmException(SharedKhatmFailure.failed);
  }

  /// The change just made, on the device's copy, without waiting for the
  /// server to send it back.
  void _applyLocally(String id, int juz, SharedKhatmPart? part) {
    final joined = _joined[id];
    if (joined == null) return;
    final khatm = joined.khatm;
    final parts = {...khatm.parts};
    part == null ? parts.remove(juz) : parts[juz] = part;
    _seen(
      SharedKhatm(
        id: id,
        name: khatm.name,
        dedication: khatm.dedication,
        finishBy: khatm.finishBy,
        round: khatm.round,
        parts: parts,
      ),
    );
  }

  Future<void> _setClaims(
    String id,
    void Function(Map<String, DateTime> claims) change,
  ) async {
    final joined = _joined[id];
    if (joined == null) return;
    final claims = {...joined.claims};
    change(claims);
    await _keep(joined.copyWith(claims: claims));
  }

  static final Random _random = Random.secure();

  static String _randomToken(int length) {
    const letters =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    return String.fromCharCodes([
      for (var i = 0; i < length; i++)
        letters.codeUnitAt(_random.nextInt(letters.length)),
    ]);
  }
}
