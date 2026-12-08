import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../constants.dart';

/// One person with admin access, as the `admins` registry lists them.
@immutable
class AdminAccount {
  const AdminAccount({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.isSuperAdmin,
    required this.grantedBy,
    required this.grantedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final bool isSuperAdmin;

  /// Who added them from the app; empty for admins made with setAdmin.js or
  /// found by "Find existing admins".
  final String grantedBy;
  final DateTime? grantedAt;

  /// Pure so it can be tested without a live [DocumentSnapshot].
  static AdminAccount fromMap(String uid, Map<String, dynamic> data) {
    return AdminAccount(
      uid: uid,
      email: data['email']?.toString() ?? '',
      displayName: data['displayName']?.toString() ?? '',
      isSuperAdmin: data['superAdmin'] == true,
      grantedBy: data['grantedBy']?.toString() ?? '',
      grantedAt: (data['grantedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Super admins first, then by email.
  static int compare(AdminAccount a, AdminAccount b) {
    if (a.isSuperAdmin != b.isSuperAdmin) return a.isSuperAdmin ? -1 : 1;
    return a.email.toLowerCase().compareTo(b.email.toLowerCase());
  }
}

/// What came of a request: whether it went through, and what to tell the
/// super admin either way.
@immutable
class AdminRequestOutcome {
  const AdminRequestOutcome(this.succeeded, this.message);

  final bool succeeded;
  final String message;
}

/// One account a search for the "Add admin" picker found.
@immutable
class UserMatch {
  const UserMatch({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.isAdmin,
  });

  final String uid;
  final String email;
  final String displayName;

  /// Already holds admin access, so there is nothing to add.
  final bool isAdmin;

  /// Pure so it can be tested; tolerates a malformed entry.
  static List<UserMatch> listFrom(Object? results) {
    if (results is! List) return const [];
    return [
      for (final entry in results)
        if (entry is Map)
          UserMatch(
            uid: entry['uid']?.toString() ?? '',
            email: entry['email']?.toString() ?? '',
            displayName: entry['displayName']?.toString() ?? '',
            isAdmin: entry['admin'] == true,
          ),
    ];
  }
}

/// What a search found, and the line to show above the matches.
@immutable
class AdminSearchOutcome {
  const AdminSearchOutcome(this.succeeded, this.message, this.matches);

  final bool succeeded;
  final String message;
  final List<UserMatch> matches;
}

/// Lets a super admin add and remove admins from the app.
///
/// Admin rights are Firebase Auth custom claims, which only the Admin SDK can
/// set. So the app files a request in `admin_requests` (only a super admin
/// may, see `firestore.rules`), the `processAdminRequest` Cloud Function
/// (`functions/src/index.ts`) carries it out and writes the outcome back onto
/// the request, and [_submit] waits for that. Who holds access is mirrored in
/// `admins`, which the function keeps up to date and [watchAdmins] lists.
class AdminAccessService {
  const AdminAccessService._();

  /// How long to wait for the function before giving up on hearing back. A
  /// cold start takes a few seconds; the request still runs if this passes.
  static const Duration _timeout = Duration(seconds: 45);

  static bool get _isLive => Firebase.apps.isNotEmpty;

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Whether a request can be filed at all: Firebase is up and someone is
  /// signed in. Manage Admins only syncs on opening when this holds.
  static bool get canSubmit => _isLive && user != null;

  /// The shortest query [search] sends; `firestore.rules` refuses less.
  static const int minSearchLength = 2;

  /// Everyone with admin access, super admins first. Anyone else gets a
  /// permission-denied stream error from `firestore.rules`.
  static Stream<List<AdminAccount>> watchAdmins() {
    if (!_isLive) return const Stream.empty();
    return _db.collection('admins').snapshots().map((snapshot) {
      final admins = [
        for (final doc in snapshot.docs)
          AdminAccount.fromMap(doc.id, doc.data()),
      ]..sort(AdminAccount.compare);
      return admins;
    });
  }

  /// Gives the account signed in as [email] admin access. They must have
  /// signed in to the app at least once.
  static Future<AdminRequestOutcome> grant(String email) =>
      _submit({'action': 'grant', 'email': email.trim().toLowerCase()});

  /// Takes admin access away from [uid]. Super admins can't be removed here.
  static Future<AdminRequestOutcome> revoke(String uid) =>
      _submit({'action': 'revoke', 'uid': uid});

  /// Rebuilds the list from the claims every account actually holds, so
  /// admins made before this screen existed show up.
  static Future<AdminRequestOutcome> sync() => _submit({'action': 'sync'});

  /// Accounts whose email or name contains [query], best matches first, so
  /// an admin can be picked without typing their whole email. The request is
  /// deleted once read: its results name other people.
  static Future<AdminSearchOutcome> search(String query) async {
    List<UserMatch> matches = const [];
    final outcome = await _submit(
      {'action': 'search', 'query': query.trim()},
      onDone: (ref, data) async {
        matches = UserMatch.listFrom(data['results']);
        try {
          await ref.delete();
        } catch (error) {
          debugPrint('Unable to delete admin search request: $error');
        }
      },
    );
    return AdminSearchOutcome(outcome.succeeded, outcome.message, matches);
  }

  static Future<AdminRequestOutcome> _submit(
    Map<String, Object> fields, {
    Future<void> Function(
      DocumentReference<Map<String, dynamic>> ref,
      Map<String, dynamic> data,
    )?
    onDone,
  }) async {
    final requester = user;
    if (!canSubmit || requester == null) {
      return const AdminRequestOutcome(false, 'Sign in first.');
    }
    final DocumentReference<Map<String, dynamic>> ref;
    try {
      ref = await _db.collection('admin_requests').add({
        ...fields,
        'requestedBy': requester.uid,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('Unable to file admin request: $error');
      return AdminRequestOutcome(
        false,
        error is FirebaseException && error.code == 'permission-denied'
            ? 'Only a super admin can manage admins. If you just became one, '
                  'reopen the app.'
            : 'Could not send the request. Check your connection.',
      );
    }

    try {
      final done = await ref
          .snapshots()
          .map((snapshot) => snapshot.data())
          .where(
            (data) =>
                data != null &&
                (data['status'] == 'done' || data['status'] == 'error'),
          )
          .map((data) => data!)
          .first
          .timeout(_timeout);
      if (onDone != null) await onDone(ref, done);
      return AdminRequestOutcome(
        done['status'] == 'done',
        done['message']?.toString() ?? '',
      );
    } on TimeoutException {
      return const AdminRequestOutcome(
        false,
        'No answer yet. The change may still go through; check the list '
        'again in a minute.',
      );
    } catch (error) {
      debugPrint('Unable to read admin request outcome: $error');
      return const AdminRequestOutcome(
        false,
        'Could not hear back about the request. Check the list again in a '
        'minute.',
      );
    }
  }
}
