import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/utils/sync_removals.dart';

void main() {
  final start = DateTime.utc(2026, 1, 1);

  test('keeps the later of two removals', () {
    final later = start.add(const Duration(days: 1));
    var removals = recordSyncRemoval(const {}, 'a', later);
    removals = recordSyncRemoval(removals, 'a', start);
    expect(removals['a'], later);
  });

  test('forgets the oldest removals past the limit', () {
    var removals = const <String, DateTime>{};
    for (var i = 0; i <= maxSyncRemovals; i++) {
      removals = recordSyncRemoval(
        removals,
        'item $i',
        start.add(Duration(minutes: i)),
      );
    }
    expect(removals.length, maxSyncRemovals);
    expect(removals.containsKey('item 0'), isFalse);
    expect(removals.containsKey('item $maxSyncRemovals'), isTrue);
  });

  test('nonsense in the document is dropped', () {
    expect(syncRemovalsFromJson('nope'), isEmpty);
    expect(
      syncRemovalsFromJson({'a': 3, 'b': start.toIso8601String()}).keys,
      ['b'],
    );
  });
}
