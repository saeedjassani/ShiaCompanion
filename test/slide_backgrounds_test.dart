import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/pages/zikr/slide_backgrounds.dart';

/// A JPEG's width and height, from its start-of-frame marker.
(int, int) _jpegSize(File file) {
  final bytes = ByteData.sublistView(file.readAsBytesSync());
  expect(bytes.getUint16(0), 0xFFD8, reason: '${file.path} is not a JPEG');
  var at = 2;
  while (true) {
    final marker = bytes.getUint16(at);
    if (marker >= 0xFFC0 && marker <= 0xFFC2) {
      return (bytes.getUint16(at + 7), bytes.getUint16(at + 5));
    }
    at += 2 + bytes.getUint16(at + 2);
  }
}

void main() {
  test('every slideshow photo is on the website, wide and sharp', () {
    for (final photo in slideBackgrounds) {
      final (width, height) = _jpegSize(File('web/slideshow/${photo.id}.jpg'));
      expect(width, greaterThanOrEqualTo(2560), reason: photo.id);
      expect(width / height, closeTo(16 / 9, 0.01), reason: photo.id);
      final small = File('web/slideshow/${photo.id}-small.jpg');
      expect(small.lengthSync(), lessThan(40 * 1024), reason: photo.id);
    }
  });

  test('and nothing else is', () {
    expect(
      Directory('web/slideshow').listSync().map((f) => f.uri.pathSegments.last),
      unorderedEquals([
        for (final photo in slideBackgrounds) ...[
          '${photo.id}.jpg',
          '${photo.id}-small.jpg',
        ],
      ]),
    );
  });

  test('no app carries them', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('slideshow')),
    );
  });

  test('each is credited in docs/SLIDESHOW_PHOTOS.md as it is on screen', () {
    final rows = File('docs/SLIDESHOW_PHOTOS.md').readAsLinesSync();
    for (final photo in slideBackgrounds) {
      final row = rows.singleWhere(
        (row) => row.startsWith('| `${photo.id}` |'),
      );
      expect(row, contains(photo.source.toString()));
      expect(row, contains(photo.author));
      expect(row, contains('| ${photo.license} |'));
    }
  });
}
