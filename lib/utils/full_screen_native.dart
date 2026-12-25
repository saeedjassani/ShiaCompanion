import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const bool canToggle = false;

final ValueNotifier<bool> active = ValueNotifier(false);

void enter() {
  active.value = true;
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
}

void exit() {
  active.value = false;
  // Every bar back, as the app starts with. Not edgeToEdge, which would
  // newly draw the app behind the navigation bar before Android 15.
  unawaited(
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    ),
  );
}
