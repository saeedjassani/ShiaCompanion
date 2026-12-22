import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/l10n/digits_input_formatter.dart';
import 'package:shia_companion/l10n/l10n.dart';
import 'package:shia_companion/l10n/app_localizations_en.dart';
import 'package:shia_companion/l10n/app_localizations_fa.dart';

void main() {
  tearDown(() => L10n.current = AppLocalizationsEn());

  TextEditingValue type(String text) =>
      const DigitsInputFormatter().formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );

  test('takes digits in any script the app reads', () {
    for (final typed in ['12', '۱۲', '١٢', '૧૨']) {
      expect(type(typed).text, '12');
      expect(parseTypedInt(typed), 12);
    }
  });

  test('shows them in the app language, cursor kept', () {
    L10n.current = AppLocalizationsFa();
    final value = type('12');
    expect(value.text, '۱۲');
    expect(value.selection.baseOffset, 2);
    expect(parseTypedInt(value.text), 12);
  });

  test('drops anything that is not a digit', () {
    expect(type('1a-۲.').text, '12');
    expect(parseTypedInt(''), isNull);
  });
}
