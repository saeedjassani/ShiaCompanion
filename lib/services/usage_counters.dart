import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../utils/shared_preferences.dart';

/// The usage counters this device has not sent yet.
///
/// Counts add up here, kept across launches, and go to the Realtime Database
/// together, [sendEvery] at most: as the reader leaves the app, or soon after
/// the next launch. One short web request, where the database's own SDK held
/// a connection open for the whole visit and wrote on every tap: downloads
/// and connections are what that database bills for (docs/analytics.md).
class UsageCounters {
  UsageCounters({http.Client? client, DateTime Function()? now, Uri? endpoint})
    : _client = client,
      _now = now ?? DateTime.now,
      _endpoint = endpoint;

  static final UsageCounters instance = UsageCounters();

  static const Duration sendEvery = Duration(hours: 6);

  /// The most `database.rules.json` lets one write add to a counter.
  static const int maxStep = 100;

  /// Paths in one request; the rest wait for the next.
  static const int maxPaths = 300;

  /// Counters kept while there is no connection. New ones are dropped beyond
  /// it, so a device that never gets through does not fill its storage.
  static const int maxKept = 1000;

  static const String _countsKey = 'usage_counters_pending';
  static const String _labelsKey = 'usage_counters_labels';
  static const String _sentAtKey = 'usage_counters_sent_at';

  final http.Client? _client;
  final DateTime Function() _now;
  final Uri? _endpoint;

  /// What to add, by path under `usage/`.
  final Map<String, int> _counts = {};
  final Map<String, String> _labels = {};
  bool _restored = false;
  bool _sending = false;
  AppLifecycleListener? _lifecycle;

  @visibleForTesting
  Map<String, int> get pending => Map.unmodifiable(_counts);

  /// Sends what earlier visits left, and from now on whenever the reader
  /// leaves the app.
  void start() {
    if (_lifecycle != null) return;
    _lifecycle = AppLifecycleListener(onHide: () => unawaited(sendIfDue()));
    // Clear of the launch's own work.
    Timer(const Duration(seconds: 15), () => unawaited(sendIfDue()));
  }

  /// Counts [key] once, for all time and for [day].
  void add(String metric, String key, {required String day, String? label}) {
    _restore();
    for (final path in ['totals/$metric/$key', 'daily/$day/$metric/$key']) {
      if (_counts.length >= maxKept && !_counts.containsKey(path)) continue;
      _counts[path] = (_counts[path] ?? 0) + 1;
    }
    if (label != null && _labels.length < maxKept) {
      _labels['labels/$metric/$key'] = label;
    }
    _keep();
  }

  Future<void> sendIfDue() async {
    _restore();
    if (_counts.isEmpty || _sending) return;
    final sentAt = SP.isInitialized ? SP.prefs.getInt(_sentAtKey) : null;
    if (sentAt != null) {
      final since = _now().difference(
        DateTime.fromMillisecondsSinceEpoch(sentAt),
      );
      // A clock set back since then would otherwise hold them for good.
      if (!since.isNegative && since < sendEvery) return;
    }
    _sending = true;
    try {
      await _send();
    } catch (error) {
      // No connection: they go with the next.
      debugPrint('UsageCounters: not sent: $error');
    } finally {
      _sending = false;
    }
  }

  Future<void> _send() async {
    final endpoint = _endpoint ?? _databaseEndpoint();
    if (endpoint == null) return;
    final counts = {
      for (final entry in _counts.entries.take(maxPaths))
        entry.key: entry.value > maxStep ? maxStep : entry.value,
    };
    final labels = Map.of(_labels);
    final body = jsonEncode({
      for (final entry in counts.entries)
        entry.key: {
          '.sv': {'increment': entry.value},
        },
      ...labels,
    });
    final response = await (_client?.patch ?? http.patch)(
      endpoint,
      body: body,
    ).timeout(const Duration(seconds: 20));
    final status = response.statusCode;
    if (status >= 500 || status == 429) {
      throw http.ClientException('HTTP $status', endpoint);
    }
    // Any other refusal is the rules', and would be the same next time: the
    // counts are let go rather than block every later one.
    if (status >= 400) debugPrint('UsageCounters: refused: HTTP $status');

    // Taken off rather than cleared: more may have been counted meanwhile.
    for (final entry in counts.entries) {
      final left = (_counts[entry.key] ?? 0) - entry.value;
      left > 0 ? _counts[entry.key] = left : _counts.remove(entry.key);
    }
    _labels.removeWhere((path, label) => labels[path] == label);
    _keep();
    if (SP.isInitialized) {
      await SP.prefs.setInt(_sentAtKey, _now().millisecondsSinceEpoch);
    }
  }

  static Uri? _databaseEndpoint() {
    if (Firebase.apps.isEmpty) return null;
    final database = Firebase.app().options.databaseURL;
    return database == null
        ? null
        : Uri.parse('$database/usage.json?print=silent');
  }

  void _restore() {
    if (_restored || !SP.isInitialized) return;
    _restored = true;
    try {
      final counts = jsonDecode(SP.prefs.getString(_countsKey) ?? '{}') as Map;
      for (final MapEntry(:key, :value) in counts.entries) {
        if (value is int && value > 0) {
          _counts['$key'] = (_counts['$key'] ?? 0) + value;
        }
      }
      final labels = jsonDecode(SP.prefs.getString(_labelsKey) ?? '{}') as Map;
      for (final MapEntry(:key, :value) in labels.entries) {
        _labels.putIfAbsent('$key', () => '$value');
      }
    } catch (error) {
      debugPrint('UsageCounters: could not read the kept counts: $error');
    }
  }

  void _keep() {
    if (!SP.isInitialized) return;
    unawaited(SP.prefs.setString(_countsKey, jsonEncode(_counts)));
    unawaited(SP.prefs.setString(_labelsKey, jsonEncode(_labels)));
  }
}
