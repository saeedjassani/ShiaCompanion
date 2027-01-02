import 'package:material_ui/material_ui.dart';

import '../../services/quran_circle_service.dart';

/// What makes the Quran reader part of a Quran circle: the page then marks
/// and follows the circle's verse - or, for whoever's turn it is, moves it -
/// and shows the circle's bar in place of its tools.
class QuranCircleReading {
  const QuranCircleReading({
    required this.session,
    required this.returnToVerse,
    required this.buildBar,
    required this.topAction,
  });

  final QuranCircleSession session;

  /// Fires when the reader asks to go back to the verse being recited.
  final Listenable returnToVerse;

  /// The circle's bar; [onText] opens the reader's Text & reading sheet.
  final Widget Function(BuildContext context, {required VoidCallback onText})
  buildBar;

  /// The circle's own action, at the end of the reader's top bar.
  final Widget topAction;
}
