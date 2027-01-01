import 'package:flutter/foundation.dart';

import '../utils/quran_index.dart';

/// The longest a circle's name and a person's name can be, in letters as they
/// are seen; `database.rules.json` allows four times as many code points.
const int quranCircleNameMax = 60;
const int quranCirclePersonNameMax = 40;

/// Where a Quran circle is: the verse being recited, and whether the circle
/// goes on juz by juz or surah by surah, which decides the page everyone has
/// open.
@immutable
class QuranCirclePlace {
  const QuranCirclePlace(this.verse, {required this.byJuz});

  /// Reads "2:255/3" (juz by juz) or "2:255" (surah by surah); null for
  /// anything that is not a verse of the Quran.
  static QuranCirclePlace? tryParse(Object? value) {
    final match = _pattern.firstMatch(value?.toString() ?? '');
    if (match == null) return null;
    final surah = int.parse(match.group(1)!);
    final ayah = int.parse(match.group(2)!);
    final count = isSurahNumber(surah) ? ayahCountOf(surah) : null;
    if (count == null || ayah < 1 || ayah > count) return null;
    return QuranCirclePlace(
      VerseKey(surah, ayah),
      byJuz: match.group(3) != null,
    );
  }

  static final RegExp _pattern = RegExp(r'^(\d{1,3}):(\d{1,3})(/\d{1,2})?$');

  /// Always with an ayah.
  final VerseKey verse;
  final bool byJuz;

  int get surah => verse.surah;
  int get ayah => verse.ayah!;
  int get juz => juzOf(surah, ayah);

  /// The place at [verse], a bare surah being its start.
  QuranCirclePlace at(VerseKey verse) =>
      QuranCirclePlace(VerseKey(verse.surah, verse.ayah ?? 1), byJuz: byJuz);

  /// The verse after this one, or null at the end of the Quran.
  QuranCirclePlace? get next {
    if (ayah < ayahCountOf(surah)!) return at(VerseKey(surah, ayah + 1));
    return isSurahNumber(surah + 1) ? at(VerseKey(surah + 1, 1)) : null;
  }

  /// The verse before this one, or null at the start of the Quran.
  QuranCirclePlace? get previous {
    if (ayah > 1) return at(VerseKey(surah, ayah - 1));
    final before = isSurahNumber(surah - 1) ? ayahCountOf(surah - 1) : null;
    return before == null ? null : at(VerseKey(surah - 1, before));
  }

  /// Whether [other] is on the same page of the reader: the same juz, or the
  /// same surah.
  bool sharesPageWith(QuranCirclePlace other) =>
      byJuz == other.byJuz && (byJuz ? juz == other.juz : surah == other.surah);

  @override
  String toString() => byJuz ? '$verse/$juz' : '$verse';

  @override
  bool operator ==(Object other) =>
      other is QuranCirclePlace && other.verse == verse && other.byJuz == byJuz;

  @override
  int get hashCode => Object.hash(verse, byJuz);
}

/// A Quran circle as everyone in it sees it: one person recites, and every
/// page follows the verse they are at.
@immutable
class QuranCircle {
  const QuranCircle({
    required this.id,
    required this.name,
    required this.host,
    required this.reciter,
    this.reciterName = '',
    required this.place,
    this.isReciting = true,
    this.count = 1,
    this.isReciterHere = true,
    this.version = 0,
  });

  /// Null when [data] is not a circle this app can show.
  static QuranCircle? fromMap(String id, Object? data) {
    if (id.isEmpty || data is! Map) return null;
    final place = QuranCirclePlace.tryParse(data['p']);
    final name = data['name']?.toString() ?? '';
    final host = data['host']?.toString() ?? '';
    final reciter = data['by']?.toString() ?? '';
    if (place == null || name.isEmpty || host.isEmpty || reciter.isEmpty) {
      return null;
    }
    final count = data['n'];
    final version = data['v'];
    return QuranCircle(
      id: id,
      name: name,
      host: host,
      reciter: reciter,
      reciterName: data['who']?.toString() ?? '',
      place: place,
      isReciting: data['on'] == true,
      count: count is num ? count.toInt() : 1,
      isReciterHere: data['here'] != false,
      version: version is num ? version.toInt() : 0,
    );
  }

  final String id;
  final String name;

  /// Who started it, by the id they are in the circle under.
  final String host;

  /// Whose turn it is: the one person whose page the others follow.
  final String reciter;

  /// Empty for someone who gave no name.
  final String reciterName;

  final QuranCirclePlace place;

  /// False between sittings: the circle keeps its link and its place.
  final bool isReciting;

  /// How many have it open, the reader included.
  final int count;

  /// Whether the phone of whoever's turn it is has the circle open now.
  final bool isReciterHere;

  /// Goes up with every move, so that an older place is known for one.
  final int version;

  QuranCircle movedTo(QuranCirclePlace place, {int? version}) => QuranCircle(
    id: id,
    name: name,
    host: host,
    reciter: reciter,
    reciterName: reciterName,
    place: place,
    isReciting: isReciting,
    count: count,
    isReciterHere: isReciterHere,
    version: version ?? this.version,
  );

  /// As the server sends it (cloudflare/circles/worker.js).
  Map<String, Object> toMap() => {
    'name': name,
    'host': host,
    'by': reciter,
    'who': reciterName,
    'p': '$place',
    'on': isReciting,
    'n': count,
    'here': isReciterHere,
    'v': version,
  };

  @override
  bool operator ==(Object other) =>
      other is QuranCircle &&
      id == other.id &&
      mapEquals(toMap(), other.toMap());

  @override
  int get hashCode =>
      Object.hash(id, place, reciter, isReciting, count, version);
}
