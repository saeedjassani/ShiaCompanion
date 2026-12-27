import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Dua Hazeen is an entry of its own (E15) and is printed in full inside both
// Namaz-e-Shab entries, so that nobody has to leave the page in the middle of
// the night prayer. The three copies break their lines differently, but the
// words have to be the same: they had drifted apart once, each with its own
// misspellings.

final _marks = RegExp('[\u0610-\u061a\u0640\u064b-\u065f\u0670\u06d6-\u06ed]');
final _notLetter = RegExp('[^\u0621-\u064a]');

const _letters = {
  '\u0623': '\u0627', // alif with hamza above
  '\u0625': '\u0627', // alif with hamza below
  '\u0622': '\u0627', // alif madda
  '\u0649': '\u064a', // alif maqsura
  '\u06cc': '\u064a', // Farsi yeh
  '\u06a9': '\u0643', // keheh
  '\u06be': '\u0647', // heh doachashmee
  '\u06c1': '\u0647', // heh goal
  '\u06c3': '\u0629', // teh marbuta goal
};

/// The Arabic letters of [text], without vowels, spaces or letterforms.
String _arabicLetters(String text) => text
    .replaceAll(_marks, '')
    .split('')
    .map((c) => _letters[c] ?? c)
    .join()
    .replaceAll(_notLetter, '');

/// Each tab's text; the first is `data`.
List<String> _tabs(String uid) {
  final zikr = jsonDecode(
    File('assets/zikr/$uid').readAsStringSync(),
  ) as Map<String, dynamic>;
  return [zikr['data'] as String, ...?(zikr['tabs'] as List?)?.cast<String>()];
}

void main() {
  // From the dua's first words, past the Basmalah only some copies open with.
  final dua = _arabicLetters(_tabs('E15').single);
  final start = dua.indexOf(_arabicLetters('اناجيك'));

  test('Dua Hazeen starts where it should', () {
    expect(start, greaterThan(0));
    expect(dua.length - start, greaterThan(700));
  });

  for (final uid in ['F2', 'F3']) {
    test('$uid prints Dua Hazeen word for word as E15 has it', () {
      final tab = _arabicLetters(_tabs(uid).last);
      final from = tab.indexOf(_arabicLetters('اناجيك'));
      expect(from, isNot(-1), reason: 'Dua Hazeen is not in the last tab');
      final printed = tab.substring(from);
      // F3 goes on to the prostration after it; F2 ends with the dua.
      expect(
        printed,
        uid == 'F3' ? startsWith(dua.substring(start)) : dua.substring(start),
      );
    });
  }
}
