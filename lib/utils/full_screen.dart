import 'full_screen_native.dart'
    if (dart.library.js_interop) 'full_screen_web.dart'
    as platform;

import 'package:flutter/foundation.dart';

/// Fills the screen with the app, for the slideshow: the system bars go on a
/// phone, the browser's own bars on the web.
abstract final class FullScreen {
  /// Whether going full screen is something to offer a button for. On the
  /// web, where the browser allows it (an iPhone's does not); a phone just
  /// does it.
  static bool get canToggle => platform.canToggle;

  /// Whether the browser is full screen now. It can leave on its own: Esc
  /// does, without the page seeing the key.
  static ValueListenable<bool> get active => platform.active;

  /// On the web this has to be called straight from a tap or a key press, or
  /// the browser refuses.
  static void enter() => platform.enter();

  static void exit() => platform.exit();
}
