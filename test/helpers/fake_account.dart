import 'dart:async';

import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';

/// Firebase Auth with whoever [userId] says is signed in.
class FakeAuth extends FirebaseAuthPlatform {
  /// The signed-in account, or null when signed out.
  String? userId;

  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseAuthPlatform setInitialValues({
    InternalUserDetails? currentUser,
    String? languageCode,
  }) => this;

  @override
  UserPlatform? get currentUser => switch (userId) {
    final id? => _FakeUser(this, id),
    null => null,
  };
}

class _FakeUser extends UserPlatform {
  _FakeUser(FirebaseAuthPlatform auth, String uid)
    : super(
        auth,
        _FakeMultiFactor(auth),
        InternalUserDetails(
          userInfo: InternalUserInfo(
            uid: uid,
            isAnonymous: false,
            isEmailVerified: true,
          ),
          providerData: const [],
        ),
      );
}

class _FakeMultiFactor extends MultiFactorPlatform {
  _FakeMultiFactor(super.auth);
}

/// Documents in memory, with the ways a real Firestore keeps a caller
/// waiting: reads that take their time ([holdReads]) and writes the server
/// has not confirmed ([holdWrites]).
///
/// Only single documents, and only what the synced managers use.
class FakeFirestore extends FirebaseFirestorePlatform {
  FakeFirestore() {
    FieldValueFactoryPlatform.instance = _FakeFieldValues();
  }

  final Map<String, Map<String, dynamic>> docs = {};
  final _changes = StreamController<String>.broadcast();
  Completer<void>? _reads;
  Completer<void>? _writes;

  /// Reads begun so far, by document path.
  final List<String> reads = [];

  /// Transactions committed so far.
  int transactions = 0;

  /// As offline: a transaction fails rather than waiting.
  bool failTransactions = false;

  /// As offline: a read fails.
  bool failReads = false;

  /// Makes every read from now on wait for [releaseReads].
  void holdReads() => _reads ??= Completer<void>();

  void releaseReads() {
    _reads?.complete();
    _reads = null;
  }

  /// As offline: a write lands in the local copy at once, but its future,
  /// and any transaction, waits for [releaseWrites]. Snapshots say so, unless
  /// they are to look like the server's from before the write.
  void holdWrites({bool showPending = true}) {
    _showPending = showPending;
    _writes ??= Completer<void>();
  }

  bool _showPending = true;

  void releaseWrites() {
    _writes?.complete();
    _writes = null;
    docs.keys.forEach(_changes.add);
  }

  void reset() {
    releaseReads();
    releaseWrites();
    docs.clear();
    reads.clear();
    transactions = 0;
    failTransactions = false;
    failReads = false;
  }

  DocumentSnapshotPlatform _snapshot(String path) => DocumentSnapshotPlatform(
    this,
    path,
    docs[path],
    InternalSnapshotMetadata(
      hasPendingWrites: _writes != null && _showPending,
      isFromCache: false,
    ),
  );

  void _write(String path, Map<String, dynamic> data, SetOptions? options) {
    final merge = options?.merge ?? false;
    docs[path] = _merged(merge ? docs[path] ?? const {} : const {}, data);
    _changes.add(path);
  }

  static Map<String, dynamic> _merged(
    Map<dynamic, dynamic> into,
    Map<dynamic, dynamic> from,
  ) {
    final result = Map<String, dynamic>.from(into);
    from.forEach((key, given) {
      final value = given is FieldValuePlatform
          ? FieldValuePlatform.getDelegate(given)
          : given;
      final current = result[key];
      if (value is _FieldOperation) {
        final next = value.apply(current);
        next == null ? result.remove(key) : result['$key'] = next;
      } else if (value is Map) {
        result['$key'] = _merged(
          current is Map && value.isNotEmpty ? current : const {},
          value,
        );
      } else {
        result['$key'] = value;
      }
    });
    return result;
  }

  @override
  FirebaseFirestorePlatform delegateFor({
    required FirebaseApp app,
    required String databaseId,
  }) => this;

  @override
  CollectionReferencePlatform collection(String collectionPath) =>
      _FakeCollection(this, collectionPath);

  @override
  DocumentReferencePlatform doc(String documentPath) =>
      _FakeDocument(this, documentPath);

  @override
  WriteBatchPlatform batch() => _FakeBatch(this);

  @override
  Future<T?> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    await _writes?.future;
    if (failTransactions) throw StateError('offline');
    final transaction = _FakeTransaction(this);
    final result = await transactionHandler(transaction);
    for (final write in transaction.writes) {
      write();
    }
    transactions++;
    return result;
  }
}

class _FakeCollection extends CollectionReferencePlatform {
  _FakeCollection(super.firestore, super.path);

  @override
  DocumentReferencePlatform doc([String? path]) =>
      firestore.doc('${this.path}/$path');
}

class _FakeDocument extends DocumentReferencePlatform {
  _FakeDocument(FakeFirestore super.firestore, super.path);

  FakeFirestore get _fake => firestore as FakeFirestore;

  @override
  Future<DocumentSnapshotPlatform> get([
    GetOptions options = const GetOptions(),
  ]) async {
    _fake.reads.add(path);
    await _fake._reads?.future;
    if (_fake.failReads) throw StateError('offline');
    return _fake._snapshot(path);
  }

  @override
  Stream<DocumentSnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    required ListenSource listenSource,
  }) async* {
    yield _fake._snapshot(path);
    yield* _fake._changes.stream
        .where((changed) => changed == path)
        .map((_) => _fake._snapshot(path));
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    _fake._write(path, data, options);
    await _fake._writes?.future;
  }

  @override
  Future<void> delete() async {
    _fake.docs.remove(path);
    await _fake._writes?.future;
  }
}

class _FakeTransaction extends TransactionPlatform {
  _FakeTransaction(this._fake);

  final FakeFirestore _fake;
  final List<void Function()> writes = [];

  @override
  Future<DocumentSnapshotPlatform> get(String documentPath) async =>
      _fake._snapshot(documentPath);

  @override
  TransactionPlatform set(
    String documentPath,
    Map<String, dynamic> data, [
    SetOptions? options,
  ]) {
    writes.add(() => _fake._write(documentPath, data, options));
    return this;
  }
}

class _FakeBatch extends WriteBatchPlatform {
  _FakeBatch(this._fake);

  final FakeFirestore _fake;
  final List<void Function()> _batched = [];

  @override
  void set(
    String documentPath,
    Map<String, dynamic> data, [
    SetOptions? options,
  ]) => _batched.add(() => _fake._write(documentPath, data, options));

  @override
  Future<void> commit() async {
    for (final write in _batched) {
      write();
    }
    await _fake._writes?.future;
  }
}

/// A [FieldValue]: what becomes of the field's current value.
class _FieldOperation {
  const _FieldOperation(this.apply);

  final Object? Function(Object? current) apply;
}

class _FakeFieldValues extends FieldValueFactoryPlatform {
  static bool _same(Object? a, Object? b) => a is Map && b is Map
      ? a.length == b.length && a.keys.every((key) => _same(a[key], b[key]))
      : a == b;

  static List<dynamic> _without(Object? current, List<dynamic> elements) => [
    if (current is List)
      for (final item in current)
        if (!elements.any((element) => _same(element, item))) item,
  ];

  @override
  dynamic arrayUnion(List<dynamic> elements) => _FieldOperation((current) {
    final existing = current is List ? current : const [];
    return [
      ...existing,
      ...elements.where((e) => !existing.any((item) => _same(item, e))),
    ];
  });

  @override
  dynamic arrayRemove(List<dynamic> elements) =>
      _FieldOperation((current) => _without(current, elements));

  @override
  dynamic delete() => _FieldOperation((_) => null);

  @override
  dynamic serverTimestamp() =>
      _FieldOperation((_) => Timestamp.fromDate(DateTime.now()));
}
