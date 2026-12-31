import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:wakelock_plus/wakelock_plus.dart';

import 'shared_preferences.dart';

final Set<Object> _activeZikrWakelockOwners = <Object>{};

/// Owners keeping the screen on whatever the Keep screen on setting says -
/// a reader auto-scrolling, whose hands are off the screen by design.
final Set<Object> _forcedZikrWakelockOwners = <Object>{};

/// Keeps the screen on, or lets it sleep again.
///
/// The device may say no - a browser does when the tab is in the background or
/// the battery is low, which is how a shared link opened in a new tab starts -
/// and reading carries on without it, so this never fails.
Future<void> setScreenWakelock(bool enable) async {
  try {
    await WakelockPlus.toggle(enable: enable);
  } catch (error) {
    debugPrint(
      'Unable to ${enable ? 'keep' : 'stop keeping'} screen on: $error',
    );
  }
}

void syncZikrWakelockPreference({
  required Object owner,
  required bool isActive,
  bool forceAwake = false,
}) {
  if (isActive) {
    _activeZikrWakelockOwners.add(owner);
  } else {
    _activeZikrWakelockOwners.remove(owner);
  }
  if (isActive && forceAwake) {
    _forcedZikrWakelockOwners.add(owner);
  } else {
    _forcedZikrWakelockOwners.remove(owner);
  }

  final keepAwake = SP.isInitialized
      ? SP.prefs.getBool('keep_awake') ?? true
      : false;

  unawaited(
    setScreenWakelock(
      _forcedZikrWakelockOwners.isNotEmpty ||
          (_activeZikrWakelockOwners.isNotEmpty && keepAwake),
    ),
  );
}
