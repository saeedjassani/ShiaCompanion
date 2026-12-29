import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';

import '../models/shared_khatm.dart';

/// What is known of a shared khatm at a moment: [SharedKhatmFound],
/// [SharedKhatmGone] or [SharedKhatmUnreachable].
sealed class SharedKhatmLookup {
  const SharedKhatmLookup();
}

class SharedKhatmFound extends SharedKhatmLookup {
  const SharedKhatmFound(this.khatm);

  final SharedKhatm khatm;
}

/// The server says there is no such khatm: deleted, or a mistyped link.
class SharedKhatmGone extends SharedKhatmLookup {
  const SharedKhatmGone();
}

/// The server could not be asked.
class SharedKhatmUnreachable extends SharedKhatmLookup {
  const SharedKhatmUnreachable();
}

/// Why a change to a shared khatm did not happen.
enum SharedKhatmFailure {
  /// Somebody else took the juz first.
  taken,

  /// The khatm moved on under the change: the juz was freed, or a new round
  /// began.
  changed,

  /// The khatm is not there any more.
  gone,

  /// No connection, or the server refused.
  failed,
}

class SharedKhatmException implements Exception {
  const SharedKhatmException(this.failure, {this.takenBy});

  final SharedKhatmFailure failure;

  /// Who has the juz, for [SharedKhatmFailure.taken].
  final String? takenBy;

  @override
  String toString() => 'SharedKhatmException(${failure.name})';
}

/// Where shared khatms are kept. [SharedKhatmFirestore] in the app; tests
/// keep them in memory.
abstract class SharedKhatmRemote {
  /// A new id nobody could guess: knowing it is what lets someone in.
  String newId();

  Future<void> create(SharedKhatm khatm, {required String organizerKey});

  Stream<SharedKhatmLookup> watch(String id);

  Future<SharedKhatmLookup> read(String id);

  /// Changes one juz: [update] is given the khatm as the server has it now
  /// and returns what the juz becomes, null for open. It throws a
  /// [SharedKhatmException] when the change no longer makes sense.
  Future<void> changePart(
    String id,
    int juz,
    SharedKhatmPart? Function(SharedKhatm current) update,
  );

  Future<void> edit(
    String id,
    SharedKhatmDetails details, {
    required String organizerKey,
  });

  /// Opens every juz again as round [round].
  Future<void> startRound(
    String id,
    int round, {
    required String organizerKey,
  });

  Future<void> delete(String id, {required String organizerKey});
}

/// The SHA-256 of an organizer's key as `firestore.rules` checks it.
String sharedKhatmKeyHash(String key) =>
    sha256.convert(utf8.encode(key)).toString();

/// Shared khatms in Firestore, `shared_khatms/{id}`.
///
/// Nobody signs in for this. Anyone with the id can take, tick or free a
/// juz, as anyone in a group chat can edit a copied list; renaming, a new
/// round and deleting carry the organizer's key in the same batch, which the
/// rules check against its hash (docs/SHARED_KHATM.md).
class SharedKhatmFirestore implements SharedKhatmRemote {
  const SharedKhatmFirestore();

  static const String _collection = 'shared_khatms';

  /// Firestore keeps retrying while offline; a reader waiting on a tap is
  /// told sooner.
  static const Duration _timeout = Duration(seconds: 12);

  CollectionReference<Map<String, dynamic>> get _khatms =>
      FirebaseFirestore.instance.collection(_collection);

  @override
  String newId() => _khatms.doc().id;

  @override
  Future<void> create(SharedKhatm khatm, {required String organizerKey}) {
    // In a transaction, which fails offline: a plain write would wait there
    // for a connection while its link is already being shared.
    final doc = _khatms.doc(khatm.id);
    return _run((transaction) async {
      transaction.set(doc, {
        ...khatm.toMap(),
        'last': '',
        'organizerKeyHash': sharedKhatmKeyHash(organizerKey),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Stream<SharedKhatmLookup> watch(String id) => _khatms
      .doc(id)
      // With metadata, or "not there" from an empty offline cache would
      // never be followed by the server saying the same.
      .snapshots(includeMetadataChanges: true)
      .map(_lookup)
      .distinct(_sameLookup);

  @override
  Future<SharedKhatmLookup> read(String id) async {
    try {
      return _lookup(
        await _khatms
            .doc(id)
            .get(const GetOptions(source: Source.server))
            .timeout(_timeout),
      );
    } catch (_) {
      return const SharedKhatmUnreachable();
    }
  }

  static SharedKhatmLookup _lookup(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final khatm = SharedKhatm.fromMap(snapshot.id, snapshot.data());
    if (khatm != null) return SharedKhatmFound(khatm);
    return snapshot.metadata.isFromCache
        ? const SharedKhatmUnreachable()
        : const SharedKhatmGone();
  }

  static bool _sameLookup(SharedKhatmLookup a, SharedKhatmLookup b) =>
      switch ((a, b)) {
        (SharedKhatmFound(khatm: final x), SharedKhatmFound(khatm: final y)) =>
          x == y,
        (SharedKhatmGone(), SharedKhatmGone()) => true,
        (SharedKhatmUnreachable(), SharedKhatmUnreachable()) => true,
        _ => false,
      };

  @override
  Future<void> changePart(
    String id,
    int juz,
    SharedKhatmPart? Function(SharedKhatm current) update,
  ) {
    final doc = _khatms.doc(id);
    return _run((transaction) async {
      final snapshot = await transaction.get(doc);
      final current = SharedKhatm.fromMap(id, snapshot.data());
      if (current == null) {
        throw const SharedKhatmException(SharedKhatmFailure.gone);
      }
      final part = update(current);
      if (part == current.parts[juz]) return;
      transaction.update(doc, {
        'juz.$juz': part?.toMap() ?? FieldValue.delete(),
        'last': '$juz',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> edit(
    String id,
    SharedKhatmDetails details, {
    required String organizerKey,
  }) => _asOrganizer(
    id,
    organizerKey,
    (transaction, doc) => transaction.update(doc, {
      ...details.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> startRound(
    String id,
    int round, {
    required String organizerKey,
  }) => _asOrganizer(
    id,
    organizerKey,
    (transaction, doc) => transaction.update(doc, {
      'round': round,
      'juz': const <String, Object>{},
      'last': '',
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> delete(String id, {required String organizerKey}) =>
      _asOrganizer(id, organizerKey, (transaction, doc) {
        transaction.delete(doc);
      });

  /// [write] with the organizer's key beside it, where only the rules can
  /// see it.
  Future<void> _asOrganizer(
    String id,
    String organizerKey,
    void Function(Transaction, DocumentReference<Map<String, dynamic>>) write,
  ) {
    final doc = _khatms.doc(id);
    return _run((transaction) async {
      transaction.set(doc.collection('organizer').doc('proof'), {
        'key': organizerKey,
        'at': FieldValue.serverTimestamp(),
      });
      write(transaction, doc);
    });
  }

  Future<void> _run(Future<void> Function(Transaction) body) async {
    // Kept aside: what a transaction's body throws comes back from some
    // platforms as an error of their own.
    SharedKhatmException? refused;
    Future<void> attempt() => FirebaseFirestore.instance
        .runTransaction((transaction) async {
          refused = null;
          try {
            await body(transaction);
          } on SharedKhatmException catch (error) {
            refused = error;
            rethrow;
          }
        }, timeout: _timeout, maxAttempts: 5)
        .timeout(_timeout + const Duration(seconds: 3));
    try {
      try {
        await attempt();
      } on FirebaseException catch (error) {
        // Two people took the same juz at once: the rules turn the second
        // away before Firestore gets to say that the document has changed,
        // which it would have retried. Reading again finds who has it.
        if (refused != null || error.code != 'permission-denied') rethrow;
        await attempt();
      }
    } catch (_) {
      throw refused ?? const SharedKhatmException(SharedKhatmFailure.failed);
    }
  }
}
