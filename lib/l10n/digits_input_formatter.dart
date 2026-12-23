import 'package:flutter/services.dart';

import 'l10n.dart';

/// Keeps a number field to digits, accepting them in any script the app
/// reads - someone's keyboard types ۳, ٣ or ૩ as readily as 3 - and showing
/// them in the app language's own. `FilteringTextInputFormatter.digitsOnly`
/// alone takes only 0-9, so those keystrokes silently vanished.
///
/// Read the field back with [parseTypedInt].
class DigitsInputFormatter extends TextInputFormatter {
  const DigitsInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Each digit is one code unit in every script, so swapping scripts
    // leaves the selection where it was.
    final digits = FilteringTextInputFormatter.digitsOnly.formatEditUpdate(
      oldValue.copyWith(text: asciiDigits(oldValue.text)),
      newValue.copyWith(text: asciiDigits(newValue.text)),
    );
    return digits.copyWith(text: localizeDigits(digits.text));
  }
}

/// The number typed in a field, whatever script its digits are in; null if
/// there is none.
int? parseTypedInt(String text) => int.tryParse(asciiDigits(text.trim()));
