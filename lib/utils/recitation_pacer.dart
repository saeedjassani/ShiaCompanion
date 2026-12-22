import 'dart:math' as math;

import 'quran_index.dart';

/// Lets verses count as read no faster than they could have been recited.
///
/// The Quran reader reports what is on screen: every verse from the top of
/// the view to the last one wholly shown, and the rest of the surah once the
/// end is reached. Crediting that straight away let a flick count as reading
/// - and in Arabic-only paragraph view, where a whole short surah is one
/// screen of text, opening a surah and nudging it marked it Completed, with
/// the Khatm, streak and stats to match.
///
/// So what is seen only queues up here. It is paid for in words, out of a
/// budget that grows with time on the page at [wordsPerSecond], and leaves in
/// the order it was seen. The budget never holds more than [maxBankedTime]'s
/// worth, so time spent with the page open but idle cannot be cashed in by a
/// fling later.
///
/// Set generously, so that no real reader - however fast - loses a verse:
/// the pace is far beyond any recitation, and the bank holds more words than
/// any screen shows, so a screen read slowly before the first scroll still
/// counts in full. Only a scroll faster than reading, or closing the page
/// before the text on it could have been read, is held back.
///
/// Verses dragged past - the scrollbar's thumb pulled from one end of
/// al-Baqarah to the other - never queue at all: a verse has to stay on
/// screen for [minTimeOnScreen], or it would be paid for later by the time
/// spent reading wherever the drag stopped. See [show].
class RecitationPacer {
  RecitationPacer({
    required this.start,
    required this.wordsPerSecond,
    required this.wordsOf,
    this.maxBankedTime = const Duration(minutes: 1),
    this.minTimeOnScreen = const Duration(seconds: 1),
  }) : _budgetAt = start;

  /// When reading began - the page opening.
  final DateTime start;

  /// The fastest believable recitation, in Arabic words a second.
  final double wordsPerSecond;

  /// How many Arabic words a verse has.
  final int Function(VerseKey verse) wordsOf;

  /// The most unspent reading time the budget keeps.
  final Duration maxBankedTime;

  /// How long a verse has to stay on screen to have been read there.
  final Duration minTimeOnScreen;

  final List<VerseKey> _queue = [];
  final Set<VerseKey> _seen = {};
  double _budget = 0;
  DateTime _budgetAt;

  /// The verses on screen now, in reading order, and since when; null until
  /// the first [show].
  Map<VerseKey, DateTime>? _onScreen;

  double get _maxBudget =>
      wordsPerSecond * maxBankedTime.inMilliseconds / 1000;

  /// Whether anything has been reported as seen yet.
  bool get hasSeen => _seen.isNotEmpty;

  /// Whether anything is still waiting to count.
  bool get hasPending => _queue.isNotEmpty;

  /// Reports [verses], in reading order, as all that is on screen at [now].
  /// Each is seen once it has stayed there for [minTimeOnScreen]; one that
  /// leaves sooner went by unread. What is showing at the first report has
  /// been there since the page opened.
  void show(Iterable<VerseKey> verses, DateTime now) {
    _seeSettled(now);
    final before = _onScreen;
    _onScreen = {
      for (final verse in verses)
        verse: before == null ? start : before[verse] ?? now,
    };
    _seeSettled(now);
  }

  void _seeSettled(DateTime now) {
    see([
      for (final MapEntry(key: verse, value: since)
          in (_onScreen ?? const <VerseKey, DateTime>{}).entries)
        if (now.difference(since) >= minTimeOnScreen) verse,
    ]);
  }

  /// Queues [verses], in reading order, leaving out any seen before.
  void see(Iterable<VerseKey> verses) {
    for (final verse in verses) {
      if (verse.ayah == null || !_seen.add(verse)) continue;
      _queue.add(verse);
    }
  }

  void _accrue(DateTime now) {
    if (!now.isAfter(_budgetAt)) return;
    final seconds = now.difference(_budgetAt).inMicroseconds / 1e6;
    _budgetAt = now;
    // While verses wait, the budget goes to them as fast as it grows, so the
    // cap only bites on time nothing was waiting for - except where one
    // verse alone costs more than the cap, which must still be reachable.
    final cap = _queue.isEmpty
        ? _maxBudget
        : math.max(_maxBudget, _costOf(_queue.first));
    _budget = math.min(cap, _budget + seconds * wordsPerSecond);
  }

  double _costOf(VerseKey verse) => math.max(1, wordsOf(verse)).toDouble();

  /// The queued verses that count by [now], oldest first.
  List<VerseKey> release(DateTime now) {
    _seeSettled(now);
    _accrue(now);
    final released = <VerseKey>[];
    while (_queue.isNotEmpty && _budget >= _costOf(_queue.first)) {
      _budget -= _costOf(_queue.first);
      released.add(_queue.removeAt(0));
    }
    return released;
  }

  /// How long from [now] until the next queued verse can count, or null
  /// with nothing queued or on screen waiting to be.
  Duration? untilNext(DateTime now) {
    _seeSettled(now);
    if (_queue.isEmpty) {
      Duration? soonest;
      for (final MapEntry(key: verse, value: since)
          in (_onScreen ?? const <VerseKey, DateTime>{}).entries) {
        if (_seen.contains(verse)) continue;
        final wait = minTimeOnScreen - now.difference(since);
        if (soonest == null || wait < soonest) soonest = wait;
      }
      return soonest;
    }
    _accrue(now);
    final short = _costOf(_queue.first) - _budget;
    return short <= 0
        ? Duration.zero
        : Duration(microseconds: (short / wordsPerSecond * 1e6).ceil());
  }
}
