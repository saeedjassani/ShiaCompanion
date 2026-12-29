import 'package:flutter/foundation.dart';

import '../utils/quran_index.dart';
import 'activity_stats.dart';
import 'recitation_tracker_state.dart';

/// How many juz a shared khatm is divided into.
const int sharedKhatmJuzCount = 30;

/// The longest a khatm's name, its dedication and a reader's name can be, in
/// letters as they are seen. `firestore.rules` counts code points, of which a
/// letter can have several, and so allows four times as many.
const int sharedKhatmNameMax = 60;
const int sharedKhatmDedicationMax = 80;
const int sharedKhatmReaderNameMax = 40;

/// One juz of a [SharedKhatm] that somebody has taken.
@immutable
class SharedKhatmPart {
  const SharedKhatmPart({
    required this.name,
    required this.claim,
    this.done = false,
  });

  static SharedKhatmPart? fromMap(dynamic value) {
    if (value is! Map) return null;
    final name = value['name']?.toString().trim() ?? '';
    final claim = value['claim']?.toString() ?? '';
    if (name.isEmpty || claim.isEmpty) return null;
    return SharedKhatmPart(
      name: name,
      claim: claim,
      done: value['done'] == true,
    );
  }

  /// Who is reading it, as they gave it.
  final String name;

  /// A random id for this taking of the juz. The device that took it keeps
  /// the id, which is how it knows the juz as its own: a juz freed and taken
  /// again by someone of the same name has another.
  final String claim;

  final bool done;

  SharedKhatmPart withDone(bool done) =>
      SharedKhatmPart(name: name, claim: claim, done: done);

  Map<String, Object> toMap() => {'name': name, 'claim': claim, 'done': done};

  @override
  bool operator ==(Object other) =>
      other is SharedKhatmPart &&
      other.name == name &&
      other.claim == claim &&
      other.done == done;

  @override
  int get hashCode => Object.hash(name, claim, done);
}

/// A khatm several people read together, a juz each: one Firestore document,
/// open to whoever has its link (docs/SHARED_KHATM.md).
@immutable
class SharedKhatm {
  SharedKhatm({
    required this.id,
    required this.name,
    this.dedication = '',
    this.finishBy,
    this.round = 1,
    Map<int, SharedKhatmPart> parts = const {},
  }) : parts = Map.unmodifiable(parts);

  /// Reads a document's data, or the copy of one kept on the device; null
  /// when it is not a khatm.
  static SharedKhatm? fromMap(String id, Map<dynamic, dynamic>? data) {
    final name = data?['name']?.toString().trim() ?? '';
    if (data == null || id.isEmpty || name.isEmpty) return null;
    final parts = <int, SharedKhatmPart>{};
    final rawParts = data['juz'];
    if (rawParts is Map) {
      for (final entry in rawParts.entries) {
        final juz = int.tryParse(entry.key.toString());
        final part = SharedKhatmPart.fromMap(entry.value);
        if (juz == null || juz < 1 || juz > sharedKhatmJuzCount) continue;
        if (part != null) parts[juz] = part;
      }
    }
    final round = data['round'];
    return SharedKhatm(
      id: id,
      name: name,
      dedication: data['dedication']?.toString().trim() ?? '',
      finishBy: parseActivityDay(data['finishBy']?.toString() ?? ''),
      round: round is num && round >= 1 ? round.toInt() : 1,
      parts: parts,
    );
  }

  final String id;
  final String name;

  /// Whose soul the khatm is for; empty when it is not for anyone's.
  final String dedication;

  /// The local day to finish by, if one was set.
  final DateTime? finishBy;

  /// 1 for the first time round, and one more each time the organizer starts
  /// it over.
  final int round;

  /// The juz somebody has taken, by number. The rest are open.
  final Map<int, SharedKhatmPart> parts;

  int get doneCount => parts.values.where((part) => part.done).length;

  /// Taken but not read yet.
  int get readingCount => parts.length - doneCount;

  List<int> get openJuz => [
    for (var juz = 1; juz <= sharedKhatmJuzCount; juz++)
      if (!parts.containsKey(juz)) juz,
  ];

  bool get isComplete => doneCount == sharedKhatmJuzCount;

  /// What the document and the copy on the device both hold. [finishBy] is a
  /// plain day, "2027-03-08", or empty.
  Map<String, Object> toMap() => {
    'name': name,
    'dedication': dedication,
    'finishBy': finishBy == null ? '' : activityDayKey(finishBy!),
    'round': round,
    'juz': {for (final e in parts.entries) '${e.key}': e.value.toMap()},
  };

  @override
  bool operator ==(Object other) =>
      other is SharedKhatm &&
      other.id == id &&
      other.name == name &&
      other.dedication == dedication &&
      other.finishBy == finishBy &&
      other.round == round &&
      mapEquals(other.parts, parts);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dedication,
    finishBy,
    round,
    Object.hashAllUnordered(parts.values),
  );
}

/// What an organizer writes in the form: a khatm's name and what goes with
/// it.
@immutable
class SharedKhatmDetails {
  const SharedKhatmDetails({
    required this.name,
    this.dedication = '',
    this.finishBy,
  });

  final String name;
  final String dedication;
  final DateTime? finishBy;

  Map<String, Object> toMap() => {
    'name': name,
    'dedication': dedication,
    'finishBy': finishBy == null ? '' : activityDayKey(finishBy!),
  };
}

/// Juz numbers as a list would write them, runs joined: "1-6", "9", "12-30".
List<(int, int)> juzRuns(Iterable<int> juz) {
  final runs = <(int, int)>[];
  for (final number in juz.toList()..sort()) {
    if (runs.isNotEmpty && number == runs.last.$2 + 1) {
      runs.add((runs.removeLast().$1, number));
    } else {
      runs.add((number, number));
    }
  }
  return runs;
}

/// How far this device has read through a juz since it was taken.
@immutable
class JuzReading {
  const JuzReading({
    required this.read,
    required this.total,
    required this.next,
    this.lastReadAt,
  });

  /// Verses of the juz read, and how many it has.
  final int read;
  final int total;

  /// The first verse not read yet; the juz's first once all are.
  final VerseKey next;

  /// When any of it was last read; null before it is started, and for
  /// reading old enough to have been archived.
  final DateTime? lastReadAt;

  bool get isStarted => read > 0;
  bool get isComplete => read >= total;
  double get fraction => read / total;

  /// Never 0 once begun, nor 100 before the end.
  int get percent => isComplete
      ? 100
      : isStarted
      ? (fraction * 100).round().clamp(1, 99)
      : 0;
}

/// Works out [JuzReading] for [juz] from everything read since [since], under
/// any Khatm or none: however the juz was opened, it has been read.
JuzReading juzReadingSince(
  RecitationTrackerState recitations,
  int juz,
  DateTime since,
) {
  final bounds = allJuz()[juz - 1];
  (int, int) ayahsIn(int surah) => (
    surah == bounds.start.surah ? bounds.start.ayah! : 1,
    surah == bounds.end.surah ? bounds.end.ayah! : surahAyahCounts[surah - 1],
  );

  var ranges = <int, List<(int, int)>>{};
  DateTime? lastReadAt;
  for (final entry in recitations.entries.values) {
    // A session's time is when it was last added to, so one that was open
    // while the juz was being taken counts.
    if (entry.recitedAt.isBefore(since) ||
        entry.surah < bounds.start.surah ||
        entry.surah > bounds.end.surah) {
      continue;
    }
    final (from, to) = ayahsIn(entry.surah);
    if (entry.toAyah < from || entry.fromAyah > to) continue;
    if (lastReadAt == null || entry.recitedAt.isAfter(lastReadAt)) {
      lastReadAt = entry.recitedAt;
    }
    (ranges[entry.surah] ??= []).add((entry.fromAyah, entry.toAyah));
  }
  final sinceDay = activityDayKey(since);
  for (final day in recitations.archive.entries) {
    // Day keys sort as dates do.
    if (day.key.compareTo(sinceDay) < 0) continue;
    for (final summary in day.value.values) {
      ranges = unionAyahRanges(ranges, summary.ranges);
    }
  }
  ranges = {
    for (final e in ranges.entries) e.key: mergeAyahRanges(e.value),
  };

  var read = 0;
  var total = 0;
  VerseKey? next;
  for (var surah = bounds.start.surah; surah <= bounds.end.surah; surah++) {
    final (from, to) = ayahsIn(surah);
    total += to - from + 1;
    var unread = from;
    for (final (start, end) in ranges[surah] ?? const <(int, int)>[]) {
      final first = start < from ? from : start;
      final last = end > to ? to : end;
      if (last < first) continue;
      read += last - first + 1;
      if (first <= unread) unread = last + 1;
    }
    if (next == null && unread <= to) next = VerseKey(surah, unread);
  }
  return JuzReading(
    read: read,
    total: total,
    next: next ?? bounds.start,
    lastReadAt: lastReadAt,
  );
}
