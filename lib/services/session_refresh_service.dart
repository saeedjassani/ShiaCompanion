import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants.dart';

class SessionRefreshService {
  const SessionRefreshService._();

  static Future<void> refreshSessionState() async {
    await restoreSignedInUser();
    user = FirebaseAuth.instance.currentUser;
    // Settled once, at the end, rather than reset to false up front: the tab
    // shell listens to it, and a false between here and the claim read would
    // swap an admin's Quran tab to the surah list and back, losing its place.
    if (user == null) {
      isUserSuperAdmin = false;
      isUserAdmin = false;
    }

    // Load the bundled zikr index first: it's a local asset read with no
    // network dependency. Running it before the admin-claim check below
    // means a slow/stalled connection never delays the index that deep
    // links, search, and Today's Recitation all depend on.
    await loadItemsFromAssets();

    if (user != null) {
      Map<String, dynamic>? claims;
      try {
        final idTokenResult = await user!.getIdTokenResult().timeout(
          const Duration(seconds: 4),
        );
        claims = idTokenResult.claims;
      } catch (error) {
        debugPrint(
          'Unable to refresh admin claim, using bundled index: $error',
        );
      }
      _applyClaims(claims);
      unawaited(_refreshAdminClaim(user!));
    }
  }

  /// Resolves once Firebase Auth knows who is signed in, so
  /// `FirebaseAuth.instance.currentUser` can be trusted.
  ///
  /// On a phone that is already true when Firebase starts. The web restores
  /// the session from browser storage after start-up, and until it has,
  /// `currentUser` is null - an admin read as signed out there lost the
  /// admin tools, and their synced data loaded as a guest's. Waited for once;
  /// later calls return at once.
  static Future<void> restoreSignedInUser() => _authRestore ??= _restore();

  static Future<void>? _authRestore;

  static Future<void> _restore() async {
    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseAuth.instance.authStateChanges().first.timeout(
        const Duration(seconds: 5),
      );
    } catch (error) {
      debugPrint('Auth state not restored, going on without it: $error');
    }
  }

  /// Re-reads the admin claim from a freshly minted ID token.
  ///
  /// A cached token carries whatever claims were true when it was minted, up
  /// to an hour ago, so a claim granted or revoked since would otherwise not
  /// show up until the token happens to expire. Forcing a refresh is a
  /// network round-trip, though, so it runs behind the cached read above
  /// rather than holding up startup or a deep-link launch, and a failure -
  /// offline, say - leaves the cached answer standing.
  static Future<void> _refreshAdminClaim(User forUser) async {
    try {
      final idTokenResult = await forUser
          .getIdTokenResult(true)
          .timeout(const Duration(seconds: 10));
      if (!identical(user, forUser)) return;
      _applyClaims(idTokenResult.claims);
    } catch (error) {
      debugPrint('Unable to force-refresh admin claim: $error');
    }
  }

  /// Super admin first: whatever rebuilds on [adminState] then already sees
  /// it, so Manage Admins appears together with the other admin tools.
  static void _applyClaims(Map<String, dynamic>? claims) {
    isUserSuperAdmin = claims?['superAdmin'] == true;
    isUserAdmin = claims?['admin'] == true;
  }

  /// The one load of the bundled zikr index, started by main() before the
  /// first frame so Home's Today shows on it. The asset never changes under
  /// a running build, so later session refreshes reuse it rather than
  /// reload it - and never flip [zikrIndexReady] back to false, which hid
  /// everything waiting on it for a moment.
  static Future<void>? _itemsLoad;

  static Future<void> loadItemsFromAssets() =>
      _itemsLoad ??= _loadItemsFromAssets();

  static Future<void> _loadItemsFromAssets() async {
    try {
      String data = await rootBundle.loadString("assets/zikr.json");
      final decoded = json.decode(data);
      items = {};
      itemOrder = {};
      itemMetadata = {};
      itemTabs = {};
      clearLocalSlugMaps();
      decoded.forEach((key, value) {
        if (value is Map) {
          final title = value['title']?.toString() ?? '';
          if (title.isEmpty) return;
          items[key] = title;
          final order = value['order'];
          if (order is num) itemOrder[key] = order.toDouble();
          final day = value['day'];
          if (day != null) {
            itemMetadata[key] = {'day': day};
          }
          final tabs = value['tabs'];
          if (tabs is List && key.toString().contains('|')) {
            final numbers = tabs.whereType<num>().map((n) => n.toInt());
            if (numbers.isNotEmpty) itemTabs[key] = numbers.toList();
          }
          setLocalSlugData(
            key.toString(),
            slug: value['slug']?.toString(),
            aliases: value['slugAliases'] is Iterable
                ? value['slugAliases']
                : null,
          );
        } else {
          final title = value?.toString() ?? '';
          if (title.isEmpty) return;
          items[key] = title;
        }
      });
    } catch (e) {
      debugPrint("Error loading zikr index from assets: $e");
      // Tried again on the next session refresh.
      _itemsLoad = null;
    } finally {
      // Flip even on failure: a page waiting on this must stop spinning
      // (and fall back to whatever's currently in `items`, even if empty)
      // rather than hang indefinitely.
      zikrIndexReady.value = true;
    }
  }
}
