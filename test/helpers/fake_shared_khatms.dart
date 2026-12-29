import 'dart:async';

import 'package:shia_companion/models/shared_khatm.dart';
import 'package:shia_companion/services/shared_khatm_remote.dart';

/// Shared khatms in memory, as every device in a group sees them.
class FakeSharedKhatms implements SharedKhatmRemote {
  final Map<String, SharedKhatm> khatms = {};
  final Map<String, String> organizerKeys = {};
  final _changes = StreamController<String>.broadcast();
  bool offline = false;
  int reads = 0;
  int _ids = 0;

  void put(SharedKhatm khatm) {
    khatms[khatm.id] = khatm;
    _changes.add(khatm.id);
  }

  void _checkOnline() {
    if (offline) throw const SharedKhatmException(SharedKhatmFailure.failed);
  }

  void _checkKey(String id, String key) {
    _checkOnline();
    if (organizerKeys[id] != key) {
      throw const SharedKhatmException(SharedKhatmFailure.failed);
    }
  }

  SharedKhatmLookup _lookup(String id) {
    if (offline) return const SharedKhatmUnreachable();
    final khatm = khatms[id];
    return khatm == null ? const SharedKhatmGone() : SharedKhatmFound(khatm);
  }

  @override
  String newId() => 'khatm${++_ids}';

  @override
  Future<void> create(SharedKhatm khatm, {required String organizerKey}) async {
    _checkOnline();
    organizerKeys[khatm.id] = organizerKey;
    put(khatm);
  }

  @override
  Stream<SharedKhatmLookup> watch(String id) async* {
    yield _lookup(id);
    yield* _changes.stream.where((c) => c == id).map(_lookup);
  }

  @override
  Future<SharedKhatmLookup> read(String id) async {
    reads++;
    return _lookup(id);
  }

  @override
  Future<void> changePart(
    String id,
    int juz,
    SharedKhatmPart? Function(SharedKhatm current) update,
  ) async {
    _checkOnline();
    final khatm = khatms[id];
    if (khatm == null) throw const SharedKhatmException(SharedKhatmFailure.gone);
    final part = update(khatm);
    final parts = {...khatm.parts};
    part == null ? parts.remove(juz) : parts[juz] = part;
    put(_copy(khatm, parts: parts));
  }

  @override
  Future<void> edit(
    String id,
    SharedKhatmDetails details, {
    required String organizerKey,
  }) async {
    _checkKey(id, organizerKey);
    final khatm = khatms[id]!;
    put(
      SharedKhatm(
        id: id,
        name: details.name,
        dedication: details.dedication,
        finishBy: details.finishBy,
        round: khatm.round,
        parts: khatm.parts,
      ),
    );
  }

  @override
  Future<void> startRound(
    String id,
    int round, {
    required String organizerKey,
  }) async {
    _checkKey(id, organizerKey);
    put(_copy(khatms[id]!, round: round, parts: const {}));
  }

  @override
  Future<void> delete(String id, {required String organizerKey}) async {
    _checkKey(id, organizerKey);
    khatms.remove(id);
    _changes.add(id);
  }

  static SharedKhatm _copy(
    SharedKhatm khatm, {
    int? round,
    Map<int, SharedKhatmPart>? parts,
  }) => SharedKhatm(
    id: khatm.id,
    name: khatm.name,
    dedication: khatm.dedication,
    finishBy: khatm.finishBy,
    round: round ?? khatm.round,
    parts: parts ?? khatm.parts,
  );
}
