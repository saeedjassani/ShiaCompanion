import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/utils/deep_links.dart';

/// The links written into zikr text and its translations - `[Surah
/// al-Fatihah](A5)` - open an entry the app has. One that names nothing sends
/// the reader to a browser at https://G8 instead.
void main() {
  test('every link between zikrs names a live entry', () {
    final index =
        json.decode(File('assets/zikr.json').readAsStringSync())
            as Map<String, dynamic>;
    final files = [
      for (final directory in ['assets/zikr', 'assets/zikr_i18n'])
        ...Directory(directory).listSync(recursive: true).whereType<File>(),
    ];
    final link = RegExp(r'\]\(([^)\s]+)\)');
    final broken = <String>[];
    var checked = 0;
    for (final file in files) {
      for (final match in link.allMatches(file.readAsStringSync())) {
        final href = match.group(1)!;
        if (Uri.tryParse(href)?.hasScheme ?? false) continue;
        checked++;
        final uid = extractZikrLinkTarget(href)?.segments.first;
        if (!index.containsKey(uid)) broken.add('${file.path}: $href');
      }
    }
    expect(checked, greaterThan(500));
    expect(broken, isEmpty);
  });
}
