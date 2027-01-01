import 'dart:math' as math;

import '../services/zikr_translations.dart';

/// Where every zikr recording is hosted: the app's own Cloudflare R2 bucket.
///
/// assets/zikr_audio.json names each track by its path inside the bucket, so
/// moving the bucket is this one line. The bucket's r2.dev address, which
/// Cloudflare rate-limits, has to stay enabled for app versions up to 4.4.0.
const String zikrAudioBaseUrl = 'https://audio.shiacompanion.app/';

/// One recitation recording attached to a zikr.
///
/// A zikr can carry several — Salat Jafar-e-Tayyar, for instance, has a
/// separate recording for the dua after the salat.
class ZikrAudioTrack {
  final String url;
  final String? label;

  /// Who recites it, when known - shown under the title on the lock screen.
  final String? reciter;

  const ZikrAudioTrack({required this.url, this.label, this.reciter});

  /// The recording's file name - what a playlist remembers a chosen
  /// recording by, since it survives the bucket moving where [url] would not.
  String get file => Uri.decodeComponent(url.split('/').last);

  /// The recording's path inside the bucket - its `file` in
  /// assets/zikr_audio.json, which is what translations key its label by.
  String get path => url.startsWith(zikrAudioBaseUrl)
      ? Uri.decodeComponent(url.substring(zikrAudioBaseUrl.length))
      : file;

  /// [label] in the reader's zikr language - null where that language has
  /// no translation of it yet. What every screen shows; [label] itself is
  /// the English from assets/zikr_audio.json.
  String? get displayLabel =>
      ZikrTranslations.instance.audioLabelFor(path, label);

  /// The lock screen's second line: the reciter, in the reader's zikr
  /// language, or the app when unknown.
  String get artist {
    final name = reciter;
    return (name == null
            ? null
            : ZikrTranslations.instance.reciterName(name)) ??
        'Shia Companion';
  }

  /// Parses one zikr's entry in assets/zikr_audio.json - a list of
  /// `{"file": ..., "label": ..., "reciter": ...}` - tolerating anything that is not the
  /// expected shape: a malformed entry should cost the player, not the whole
  /// page.
  static List<ZikrAudioTrack> listFrom(dynamic raw) {
    if (raw is! List) return const [];

    final tracks = <ZikrAudioTrack>[];
    final seen = <String>{};
    for (final entry in raw) {
      if (entry is! Map) continue;
      final file = entry['file']?.toString().trim() ?? '';
      if (file.isEmpty) continue;
      final url =
          '$zikrAudioBaseUrl${file.split('/').map(Uri.encodeComponent).join('/')}';
      if (!seen.add(url)) continue;

      tracks.add(
        ZikrAudioTrack(
          url: url,
          label: _optional(entry['label']),
          reciter: _optional(entry['reciter']),
        ),
      );
    }
    return tracks;
  }

  static String? _optional(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  @override
  bool operator ==(Object other) =>
      other is ZikrAudioTrack &&
      other.url == url &&
      other.label == label &&
      other.reciter == reciter;

  @override
  int get hashCode => Object.hash(url, label, reciter);

  @override
  String toString() =>
      'ZikrAudioTrack(url: $url, label: $label, reciter: $reciter)';
}

/// Which of [tracks] is of the part of a zikr headed [partTitle] (the
/// English heading), by their labels: "Farewell to the Four Imams" is the
/// part "Farewell to the Four Imams (a.s.)". Null when none names it, or
/// when they all do - several reciters of one text.
int? trackIndexForPart(List<ZikrAudioTrack> tracks, String? partTitle) {
  String plain(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'\([^)]*\)'), '')
      .replaceAll(RegExp('[^a-z0-9]'), '');
  final part = plain(partTitle ?? '');
  if (part.isEmpty) return null;
  final matches = [
    for (var i = 0; i < tracks.length; i++)
      if (plain(tracks[i].label ?? '') case final label
          when label.isNotEmpty &&
              (label == part ||
                  (math.min(label.length, part.length) >= 6 &&
                      (part.contains(label) || label.contains(part)))))
        i,
  ];
  return matches.isEmpty || matches.length == tracks.length
      ? null
      : matches.first;
}
