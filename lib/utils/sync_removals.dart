/// When each item of a synced document was last removed, keyed as the
/// document keys its items.
///
/// Without a record of it, a removal leaves nothing behind for a late save
/// to lose to: an item saved offline on one device, removed meanwhile on
/// another, would come back when the first one reconnects.
///
/// An app version that does not know the field drops it when it next writes
/// the document, which only loses the protection, never an item.
const String syncRemovalsField = 'removed';

/// How many removals a document remembers. A removal only matters to a device
/// that was offline when it was made, so the oldest can be forgotten.
const int maxSyncRemovals = 200;

Map<String, DateTime> syncRemovalsFromJson(dynamic value) {
  if (value is! Map) return const {};
  final removals = <String, DateTime>{};
  for (final entry in value.entries) {
    final key = entry.key.toString();
    final at = DateTime.tryParse(entry.value?.toString() ?? '');
    if (key.isNotEmpty && at != null) removals[key] = at;
  }
  return removals;
}

Map<String, String> syncRemovalsToJson(Map<String, DateTime> removals) => {
  for (final key in removals.keys.toList()..sort())
    key: removals[key]!.toUtc().toIso8601String(),
};

/// [removals] with [key] removed at [at], keeping the later time if it was
/// already there and forgetting the oldest past [maxSyncRemovals].
Map<String, DateTime> recordSyncRemoval(
  Map<String, DateTime> removals,
  String key,
  DateTime at,
) {
  final previous = removals[key];
  if (previous != null && !at.isAfter(previous)) return removals;
  final next = {...removals, key: at};
  if (next.length <= maxSyncRemovals) return next;
  final newestFirst = next.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(newestFirst.take(maxSyncRemovals));
}

/// Whether something changed at [changedAt] was removed since.
bool isRemovedSince(
  Map<String, DateTime> removals,
  String key,
  DateTime changedAt,
) {
  final removedAt = removals[key];
  return removedAt != null && !changedAt.isAfter(removedAt);
}

/// The time to stamp on a change the reader makes here, now, given the times
/// already recorded for the same item: [at], or just after the latest of
/// [others] when a device whose clock runs ahead dated one of them later.
DateTime stampAfter(DateTime at, Iterable<DateTime?> others) {
  var stamp = at;
  for (final other in others) {
    if (other != null && !stamp.isAfter(other)) {
      stamp = other.add(const Duration(milliseconds: 1));
    }
  }
  return stamp;
}
