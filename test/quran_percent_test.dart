import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/utils/quran_percent.dart';

void main() {
  test('only the whole Quran is 100', () {
    expect(quranPercentDigits(0), '0');
    expect(quranPercentDigits(0.02), '0.0');
    expect(quranPercentDigits(4.56), '4.5');
    expect(quranPercentDigits(9.99), '9.9');
    expect(quranPercentDigits(42.9), '42');
    expect(quranPercentDigits(6231 / 6236 * 100), '99');
    expect(quranPercentDigits(100), '100');
  });
}
