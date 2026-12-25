import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

bool get canToggle => web.document.fullscreenEnabled;

final ValueNotifier<bool> active = _listen();

ValueNotifier<bool> _listen() {
  bool isFull() => web.document.fullscreenElement != null;
  final notifier = ValueNotifier(isFull());
  web.document.addEventListener(
    'fullscreenchange',
    ((web.Event _) => notifier.value = isFull()).toJS,
  );
  return notifier;
}

void enter() {
  if (!canToggle || active.value) return;
  unawaited(_quietly(web.document.documentElement?.requestFullscreen()));
}

void exit() {
  if (web.document.fullscreenElement == null) return;
  unawaited(_quietly(web.document.exitFullscreen()));
}

/// The browser may refuse; the slideshow then runs in the window.
Future<void> _quietly(JSPromise<JSAny?>? request) async {
  try {
    await request?.toDart;
  } catch (error) {
    debugPrint('Full screen change refused: $error');
  }
}
