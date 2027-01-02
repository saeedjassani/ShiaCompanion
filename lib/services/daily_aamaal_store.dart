import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/aamaal_plan.dart';
import '../models/activity_stats.dart' show activityDayKey, parseActivityDay;
import '../models/daily_aamaal.dart';
import '../utils/aamaal_day.dart';
import '../utils/aamaal_occasions.dart';
import '../utils/shared_preferences.dart';
import '../utils/todays_recitation.dart';
import 'aamaal_plans_repository.dart';
import 'analytics_service.dart';

/// Where [DailyAamaalStore] keeps the account's copy. An interface so tests
/// can stand in for Firestore.
abstract class DailyAamaalRemote {
  String? get currentUserId;

  /// The account's copy; [DailyAamaal.empty] when it has none.
  Future<DailyAamaal> fetch(String userId);

  /// Merges [local] into the account's copy and returns the result, writing
  /// only if that changed anything.
  Future<DailyAamaal> merge(String userId, DailyAamaal local);

  Future<void> delete(String userId);
}

class FirestoreDailyAamaalRemote implements DailyAamaalRemote {
  const FirestoreDailyAamaalRemote();

  /// Beside the stats document rather than in a collection of its own:
  /// `users/{uid}/stats/{docId}` is already open to its owner in
  /// firestore.rules, for any docId.
  static DocumentReference<Map<String, dynamic>> _doc(String userId) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('stats')
          .doc('daily_aamaal');

  @override
  String? get currentUserId =>
      Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser?.uid : null;

  @override
  Future<DailyAamaal> fetch(String userId) async {
    final snapshot = await _doc(userId)
        .get()
        .timeout(const Duration(seconds: 8));
    return _decode(snapshot.data());
  }

  @override
  Future<DailyAamaal> merge(String userId, DailyAamaal local) {
    return FirebaseFirestore.instance.runTransaction((transaction) async {
      final ref = _doc(userId);
      final remote = _decode((await transaction.get(ref)).data());
      final merged = remote.merge(local).pruned(DateTime.now());
      if (merged != remote) {
        // One JSON string rather than nested maps: Firestore indexes every
        // map field by default, and a year of ticks would be thousands of
        // index entries that nothing ever queries.
        transaction.set(ref, {
          'version': DailyAamaal.version,
          'state': jsonEncode(merged.toJson()),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return merged;
    });
  }

  @override
  Future<void> delete(String userId) => _doc(userId).delete();

  static DailyAamaal _decode(Map<String, dynamic>? data) {
    final state = data?['state'];
    if (state is! String) return DailyAamaal.empty;
    final version = data?['version'];
    // Written by an app that stores it differently. Failing keeps what is on
    // this device and, above all, does not overwrite the account's copy.
    if (version is! int || version > DailyAamaal.version) {
      throw StateError('daily aamaal version $version is not readable');
    }
    return DailyAamaal.fromJson(jsonDecode(state));
  }
}

/// The daily checklist: kept on the device first, and in step with the
/// account when there is one.
///
/// A tick is saved here at once and never waits for the network. Signed in,
/// changes go up together - [pushDelay] after the last one, or as the app
/// goes to the background - so ticking off five things is one write. There
/// is no live listener: other devices' changes come in at launch, on
/// returning to the app and on opening the page, at most once per
/// [pullInterval]. [DailyAamaal.merge] settles whatever two devices changed
/// meanwhile, so nothing here depends on the order things arrive in.
class DailyAamaalStore extends ChangeNotifier {
  DailyAamaalStore({
    DailyAamaalRemote remote = const FirestoreDailyAamaalRemote(),
    DateTime Function()? clock,
  }) : _remote = remote,
       _clock = clock ?? DateTime.now;

  static final DailyAamaalStore instance = DailyAamaalStore(
    clock: () => debugNow(),
  );

  /// Lets tests pin [instance]'s "now".
  @visibleForTesting
  static DateTime Function() debugNow = DateTime.now;

  static const String _guestKey = 'daily_aamaal_guest';
  static const String _trackerHiddenKey = 'aamaal_tracker_hidden_from_home';
  static const String _closedKey = 'aamaal_tracker_closed';
  static const String _hiddenFromHomeKey = 'daily_aamaal_hidden_from_home';
  static const String _listClosedKey = 'daily_aamaal_closed_on';

  static String _userKey(String userId) => 'daily_aamaal_user_$userId';
  static String _dirtyKey(String userId) => 'daily_aamaal_dirty_$userId';
  static String _pulledKey(String userId) => 'daily_aamaal_pulled_ms_$userId';

  static const Duration pushDelay = Duration(seconds: 8);

  /// After a count rather than a tick. A surah said a hundred times is a tap
  /// every quarter of a minute, and each would be a write of its own: this
  /// outlasts the longest of them, so that one sitting is one write, sent as
  /// the counter closes or the app goes to the background.
  static const Duration countPushDelay = Duration(minutes: 3);
  static const Duration pullInterval = Duration(minutes: 10);

  /// How often to look for a list started on another device, for an account
  /// that has none here: most never will.
  static const Duration unusedPullInterval = Duration(hours: 24);

  static const Duration _firstRetry = Duration(minutes: 1);
  static const Duration _lastRetry = Duration(minutes: 30);

  final DailyAamaalRemote _remote;
  final DateTime Function() _clock;

  DailyAamaal _state = DailyAamaal.empty;

  /// Whose list [_state] is: a user id, or null for the guest's.
  String? _owner;
  bool _loaded = false;

  Timer? _pushTimer;
  Duration _retryDelay = _firstRetry;
  Future<void>? _syncing;

  /// Counts changes made here, so a sync knows whether there were more
  /// while it was on its way.
  int _changes = 0;

  /// The current reader's list.
  DailyAamaal get state {
    _ensureLoaded();
    return _state;
  }

  /// The day the checklist is on right now; see [aamaalDayAt].
  DateTime get today => aamaalDayAt(_clock());

  DateTime get now => _clock();

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  /// Reads the list of whoever is signed in now, if it is not the one in
  /// memory: nothing is ever shown or saved as another account's.
  void _ensureLoaded() {
    if (!SP.isInitialized) return;
    final userId = _remote.currentUserId;
    if (_loaded && userId == _owner) return;
    _pushTimer?.cancel();
    _pushTimer = null;
    _retryDelay = _firstRetry;
    _owner = userId;
    _loaded = true;
    _state = _read(userId == null ? _guestKey : _userKey(userId));
    if (userId == null) return;

    // What was kept before signing in joins the account. The account's copy
    // is written before the guest's is let go; if the app dies in between,
    // it is merged again, which changes nothing.
    final guest = _read(_guestKey);
    if (!guest.isUnused) {
      _state = _state.merge(guest.forImport());
      unawaited(_save());
      unawaited(SP.prefs.remove(_guestKey));
      _schedulePush();
    }
  }

  static DailyAamaal _read(String key) {
    final encoded = SP.prefs.getString(key);
    if (encoded == null || encoded.isEmpty) return DailyAamaal.empty;
    try {
      return DailyAamaal.fromJson(jsonDecode(encoded));
    } catch (error) {
      debugPrint('DailyAamaalStore: could not read $key: $error');
      return DailyAamaal.empty;
    }
  }

  Future<void> _save({bool changed = true}) async {
    final userId = _owner;
    final encoded = jsonEncode(_state.toJson());
    if (userId == null) {
      await SP.prefs.setString(_guestKey, encoded);
      return;
    }
    // Together, so the flag is never behind the change it is about.
    await Future.wait([
      if (changed) SP.prefs.setBool(_dirtyKey(userId), true),
      SP.prefs.setString(_userKey(userId), encoded),
    ]);
  }

  Future<void> _apply(
    DailyAamaal Function(DailyAamaal state) change, {
    Duration pushAfter = pushDelay,
  }) async {
    if (!SP.isInitialized) return;
    _ensureLoaded();
    final next = change(_state);
    if (identical(next, _state)) return;
    _state = next.pruned(_clock());
    _changes++;
    notifyListeners();
    await _save();
    _schedulePush(pushAfter);
  }

  // ---------------------------------------------------------------------------
  // The list
  // ---------------------------------------------------------------------------

  Future<void> start() {
    unawaited(
      AnalyticsService.feature(
        'daily_aamaal_started',
        label: 'Daily Aamaal started',
      ),
    );
    // Merged, not replaced: the special days' ticks are kept with the list.
    return _apply(
      (state) => state.isStarted ? state : DailyAamaal.starter().merge(state),
    );
  }

  Future<void> setDone(String id, DateTime day, bool done) =>
      _apply((state) => state.mark(id, day, done: done, now: _clock()));

  /// Ticks or unticks [act] of the special night, day or month [key].
  Future<void> setOccasionDone(String key, String act, bool done) =>
      _apply((state) => _markOccasion(state, key, act, done));

  /// Ticking an act takes back the tick of what it stands in for: a day is
  /// fasted, or its tasbih said instead.
  DailyAamaal _markOccasion(
    DailyAamaal state,
    String key,
    String act,
    bool done,
  ) =>
      [
        if (done)
          ...AamaalPlansRepository.instance.plans.alternativesTo(key, act),
      ].fold(
        state.markOccasion(key, act, done: done, now: _clock()),
        (state, other) =>
            state.markOccasion(key, other, done: false, now: _clock()),
      );

  /// After how many prayers [act] of [key] has been said; all of them for one
  /// ticked whole, as builds before the count did.
  int countAfterPrayers(String key, AamaalAct act) {
    final marks = state.occasion(key);
    return marks.isDone(act.id)
        ? act.times!
        : math.min(marks.countOf(_prayersId(act)), act.times!);
  }

  /// Counts [act] of [key] after one more prayer, or one fewer, and ticks it
  /// when that is all of them.
  Future<void> countAfterPrayer(String key, AamaalAct act, int by) =>
      _apply((state) {
        final goal = act.times!;
        final id = _prayersId(act);
        final stored = state.occasion(key).countOf(id);
        // One ticked whole has no count to go back to.
        final before = state.occasion(key).isDone(act.id) && stored == 0
            ? 0
            : countAfterPrayers(key, act);
        final after = (before + by).clamp(0, goal);
        final counted = state.countOccasion(
          key,
          id,
          by: after - stored,
          // The list's own day, whichever day it is counted on.
          day: parseActivityDay(key.split('/').last) ?? today,
          now: _clock(),
        );
        final isDone = after == goal;
        return counted.occasion(key).isDone(act.id) == isDone
            ? counted
            : _markOccasion(counted, key, act.id, isDone);
      });

  /// Apart from the tick's own id: 4.5.0, which has no count for these acts,
  /// fails on one it finds there.
  static String _prayersId(AamaalAct act) => '${act.id}-prayers';

  /// Counts [act] of [key] [by] more times today, or fewer. Reaching its
  /// number ticks it, and falling back below it takes that back.
  Future<void> countOccasion(String key, AamaalAct act, int by) =>
      _apply((state) {
        final before = state.occasion(key).countOf(act.id);
        final counted = state.countOccasion(
          key,
          act.id,
          by: by,
          day: today,
          now: _clock(),
        );
        final goal = act.times!;
        final isReached = counted.occasion(key).countOf(act.id) >= goal;
        return isReached == (before >= goal)
            ? counted
            : _markOccasion(counted, key, act.id, isReached);
      }, pushAfter: countPushDelay);

  /// How often [act] of [key] has been counted today.
  int occasionCountToday(String key, AamaalAct act) =>
      state.occasion(key).countOn(act.id, activityDayKey(today));

  /// Adds [item], or saves a change to it. False when the list is full.
  Future<bool> put(AamaalItem item) async {
    final list = state.list;
    if (list.length >= aamaalMaxItems &&
        !list.any((other) => other.id == item.id)) {
      return false;
    }
    await _apply((state) => state.put(item, _clock()));
    return true;
  }

  Future<void> remove(String id) =>
      _apply((state) => state.remove(id, _clock()));

  Future<void> reorder(List<String> ids) =>
      _apply((state) => state.reorder(ids, _clock()));

  // ---------------------------------------------------------------------------
  // Ticks the app makes itself
  // ---------------------------------------------------------------------------

  /// A dua, ziyarat or surah was read to the end.
  Future<void> recordRecited(String uid) async {
    if (!SP.isInitialized) return;
    final canonical = uid.split('|').last.trim();
    await _recordRecitedForOccasions(canonical);
    if (!state.isStarted) return;
    final ids = {aamaalIdForZikr(canonical)};
    if (_isOpen(aamaalDua) &&
        buildTodaysRecitationItems(now: _clock())
            .any((entry) => entry.uid == canonical)) {
      ids.add(aamaalDua);
    }
    await _tickUntouched(ids);
  }

  /// Ticks [uid] where tonight's, today's or the month's aamaal have it, and
  /// the reader has not already ticked or unticked it there.
  Future<void> _recordRecitedForOccasions(String uid) async {
    final plans = AamaalPlansRepository.instance.plans;
    if (plans.isEmpty) return;
    final now = _clock();
    final open = <(String, String)>[];
    void look(String key, Iterable<AamaalAct> acts) {
      for (final act in acts) {
        if (act.isDoneByReading &&
            act.uid!.split('|').last == uid &&
            !state.occasion(key).marks.containsKey(act.id)) {
          open.add((key, act.id));
        }
      }
    }

    for (final occurrence in currentAamaalOccasions(plans, now)) {
      look(occurrence.key, occurrence.plan.acts);
    }
    for (final day in currentAamaalPeriods(plans, now)) {
      look(day.key, day.actsAt(now));
      look(day.monthKey, day.monthActs);
    }
    if (open.isEmpty) return;
    await _apply(
      (state) => open.fold(
        state,
        (state, mark) =>
            state.markOccasion(mark.$1, mark.$2, done: true, now: now),
      ),
    );
  }

  Future<void> recordQuranRead() => _tickUntouched(const {aamaalQuran});

  Future<void> recordTasbihCounted() => _tickUntouched(const {aamaalTasbih});

  /// Whether [id] is on today's list and has been neither ticked nor
  /// unticked today.
  bool _isOpen(String id) {
    final day = today;
    return !state.day(day).marks.containsKey(id) &&
        state.itemsOn(day).any((item) => item.id == id);
  }

  /// Only what the reader has not touched today: having taken a tick back,
  /// they should not see it return with the next verse they read.
  Future<void> _tickUntouched(Set<String> ids) async {
    if (!SP.isInitialized || !state.isStarted) return;
    final open = ids.where(_isOpen).toList();
    if (open.isEmpty) return;
    final day = today;
    await _apply(
      (state) => open.fold(
        state,
        (state, id) => state.mark(id, day, done: true, now: _clock()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Home
  // ---------------------------------------------------------------------------

  /// Whether special nights, days and months show on Home at all. This
  /// device's choice alone, as are the others below.
  bool get showsTrackerOnHome =>
      SP.isInitialized && SP.prefs.getBool(_trackerHiddenKey) != true;

  /// What is on now, each by the keys that close it: a night's or day's own;
  /// a month's for the day, or for all of it, as builds before 5.0 closed it.
  List<List<String>> _onNow() {
    final plans = AamaalPlansRepository.instance.plans;
    final now = _clock();
    return [
      for (final occurrence in currentAamaalOccasions(plans, now))
        [occurrence.key],
      for (final day in currentAamaalPeriods(plans, now))
        if (day.actsAt(now).isNotEmpty) [day.key, day.monthKey],
    ];
  }

  /// Whether the reader has closed all there is to show now, so that Home
  /// has no card though [showsTrackerOnHome] is on. What the switch shows
  /// goes by this too: on, it must mean that the card is there.
  bool get isTrackerClosedForNow {
    final onNow = _onNow();
    return onNow.isNotEmpty && onNow.every((keys) => keys.any(isClosedOnHome));
  }

  /// Takes everything on now off Home: the special night or day and the
  /// month's list with it, or one would only take the other's place. What
  /// begins next, tonight or tomorrow, shows again. Returns what was closed,
  /// for [setClosedOnHome] to undo.
  Future<List<String>> closeTrackerForNow() async {
    final keys = [
      for (final keys in _onNow())
        if (!keys.any(isClosedOnHome)) keys.first,
    ];
    await setClosedOnHome(keys, true);
    return keys;
  }

  /// Turned on again, it shows what is on now, closed before or not; with
  /// [keepClosed], to undo turning it off, what was closed stays so.
  Future<void> setTrackerShownOnHome(
    bool shown, {
    bool keepClosed = false,
  }) async {
    await SP.prefs.setBool(_trackerHiddenKey, !shown);
    if (shown && !keepClosed) await SP.prefs.remove(_closedKey);
    notifyListeners();
  }

  /// Whether the reader closed Home's card for [key]: this one night or day,
  /// and not the next.
  bool isClosedOnHome(String key) =>
      SP.isInitialized &&
      (SP.prefs.getStringList(_closedKey) ?? const []).contains(key);

  Future<void> setClosedOnHome(List<String> changed, bool closed) async {
    final keys = [...?SP.prefs.getStringList(_closedKey)]
      ..removeWhere(changed.contains);
    if (closed) keys.addAll(changed);
    // The oldest are long past.
    await SP.prefs.setStringList(
      _closedKey,
      keys.length > 20 ? keys.sublist(keys.length - 20) : keys,
    );
    notifyListeners();
  }

  /// Whether a started list shows on Home. This device's choice alone.
  bool get showsOnHome =>
      SP.isInitialized && SP.prefs.getBool(_hiddenFromHomeKey) != true;

  Future<void> setShownOnHome(bool shown) async {
    await SP.prefs.setBool(_hiddenFromHomeKey, !shown);
    if (shown) await SP.prefs.remove(_listClosedKey);
    notifyListeners();
  }

  /// Whether the list is off Home until [today] is over.
  bool get isListClosedForToday =>
      SP.isInitialized &&
      SP.prefs.getString(_listClosedKey) == activityDayKey(today);

  Future<void> setListClosedForToday(bool closed) async {
    closed
        ? await SP.prefs.setString(_listClosedKey, activityDayKey(today))
        : await SP.prefs.remove(_listClosedKey);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  bool _isDirty(String userId) => SP.prefs.getBool(_dirtyKey(userId)) == true;

  void _schedulePush([Duration delay = pushDelay]) {
    if (_owner == null) return;
    _pushTimer?.cancel();
    _pushTimer = Timer(delay, () {
      _pushTimer = null;
      unawaited(sync());
    });
  }

  /// Sends what changed here and takes in what changed elsewhere, if there
  /// is anything to send or it is time to look. [force] looks regardless:
  /// at a sign-in.
  Future<void> sync({bool force = false}) async {
    if (!SP.isInitialized) return;
    final before = _owner;
    final wasLoaded = _loaded;
    _ensureLoaded();
    if (wasLoaded && before != _owner) notifyListeners();
    // One at a time; what this call was about may be for another account,
    // or newer than what is on its way.
    while (_syncing != null) {
      await _syncing;
    }
    _ensureLoaded();
    final userId = _owner;
    if (userId == null) return;
    if (!_isDirty(userId) && !force && !_isPullDue(userId)) return;
    await (_syncing = _sync(userId).whenComplete(() => _syncing = null));
  }

  bool _isPullDue(String userId) {
    // Kept across launches: opening the app again a minute later is no
    // reason to read the account again.
    final last = SP.prefs.getInt(_pulledKey(userId));
    if (last == null) return true;
    final since = _clock().difference(
      DateTime.fromMillisecondsSinceEpoch(last),
    );
    return since.isNegative ||
        since >= (_state.isUnused ? unusedPullInterval : pullInterval);
  }

  Future<void> _sync(String userId) async {
    _pushTimer?.cancel();
    _pushTimer = null;
    final changes = _changes;
    final sending = _isDirty(userId);
    final DailyAamaal remote;
    try {
      remote = sending
          ? await _remote.merge(userId, _state)
          : await _remote.fetch(userId);
    } catch (error) {
      debugPrint('DailyAamaalStore: sync failed: $error');
      // Still marked as unsent. Tried again shortly, less and less often,
      // and whenever the app is next opened.
      if (sending && _owner == userId && _remote.currentUserId == userId) {
        _schedulePush(_retryDelay);
        final next = _retryDelay * 2;
        _retryDelay = next > _lastRetry ? _lastRetry : next;
      }
      return;
    }
    // Signed out, or in as someone else, meanwhile. This account's changes
    // stay marked as unsent, and are merged again when it is back.
    if (_remote.currentUserId != userId || _owner != userId) return;

    _retryDelay = _firstRetry;
    // Not waited for: whoever is signed in must not change between the check
    // above and the merge below.
    unawaited(
      SP.prefs.setInt(_pulledKey(userId), _clock().millisecondsSinceEpoch),
    );
    final merged = _state.merge(remote);
    if (merged != _state) {
      _state = merged;
      notifyListeners();
      await _save(changed: false);
    }
    if (!sending) return;
    if (changes == _changes) {
      await SP.prefs.setBool(_dirtyKey(userId), false);
    } else {
      _schedulePush();
    }
  }

  /// Call as the app goes to the background: sends anything still waiting.
  Future<void> flush() async {
    if (!SP.isInitialized) return;
    _ensureLoaded();
    final userId = _owner;
    if (userId == null || !_isDirty(userId)) return;
    await sync();
  }

  /// Account deletion: the account's copy, here and in the cloud.
  Future<void> deleteAccountData(String userId) async {
    _pushTimer?.cancel();
    _pushTimer = null;
    // One on its way would write the document back.
    await _syncing;
    await _remote.delete(userId);
    if (!SP.isInitialized) return;
    await SP.prefs.remove(_userKey(userId));
    await SP.prefs.remove(_dirtyKey(userId));
    await SP.prefs.remove(_pulledKey(userId));
    if (_owner == userId) {
      _state = DailyAamaal.empty;
      notifyListeners();
    }
  }

  @visibleForTesting
  void resetForTesting() {
    _pushTimer?.cancel();
    _pushTimer = null;
    _loaded = false;
    _owner = null;
    _state = DailyAamaal.empty;
    _syncing = null;
    _retryDelay = _firstRetry;
  }

  @override
  void dispose() {
    _pushTimer?.cancel();
    super.dispose();
  }
}
