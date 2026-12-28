// ignore_for_file: deprecated_member_use

import 'package:flutter_localizations/flutter_localizations.dart' as legacy;
import 'package:material_ui/material_ui.dart';

import '../l10n/roman_urdu.dart';

/// Gives [child] the `package:flutter/material.dart` theme and strings that
/// flutter_markdown_plus (the reader) and fl_chart still read, a different
/// class from material_ui's since Flutter 3.47. The bridge mirrors the app's
/// colours and text styles into it - without it they'd get the light fallback
/// theme even in dark mode. Drop it once they move to material_ui.
///
/// The bridge puts Flutter's own localizations over the app's for everything
/// under it, the text direction included, so Roman Urdu's have to go first
/// here too: Flutter's would lay the whole app out right to left.
class LegacyMaterialBridge extends StatelessWidget {
  const LegacyMaterialBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialUiCompatibilityBridge(
      delegates: const [
        ...romanUrduLegacyDelegates,
        ...legacy.GlobalMaterialLocalizations.delegates,
      ],
      child: child,
    );
  }
}
