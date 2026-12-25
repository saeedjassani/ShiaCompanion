import 'package:flutter/foundation.dart';

import '../../l10n/app_language.dart';
import '../../services/zikr_translations.dart';
import 'zikr_content_parser.dart';

/// What a slide can show besides a translation, as kept in the reader's
/// choice of lines ([shownSlideLines]). A translation is kept as its language
/// code; the Arabic text shares Arabic's.
const String arabicSlideLine = arabicLanguageCode;
const String transliterationSlideLine = 'translit';

enum ZikrSlideKind {
  /// The name of what starts here: a part of the zikr, a surah of a juz.
  title,

  /// A `## ` section heading.
  heading,

  /// A line that stands on its own: an instruction, a narration.
  note,

  /// An Arabic line with its transliteration and translations.
  verse,
}

/// One screen of the slideshow: one segment of the zikr (see [ZikrSegment]),
/// or the name of the part or surah that starts there.
@immutable
class ZikrSlide {
  const ZikrSlide({
    required this.kind,
    required this.tabIndex,
    this.lineIndex,
    this.segment,
    this.arabic,
    this.transliteration,
    this.english,
    this.name,
  });

  final ZikrSlideKind kind;

  /// The part it belongs to, as a position among the reader's tabs.
  final int tabIndex;

  /// The line of that part's parsed content it stands on; null for a part's
  /// own title, which is not one of its lines.
  final int? lineIndex;

  /// Its number within the whole zikr, which translations are keyed by. Null
  /// for a surah's name, which is not part of the text.
  final int? segment;

  final String? arabic;
  final String? transliteration;
  final String? english;

  /// Shown whatever the languages chosen: a surah's name.
  final String? name;

  /// Whether this is the same place in the zikr as [other].
  bool isSamePlaceAs(ZikrSlide other) =>
      kind == other.kind &&
      tabIndex == other.tabIndex &&
      lineIndex == other.lineIndex;

  String? _translated(
    String code,
    Map<String, ZikrDocumentTranslation> translations,
  ) {
    if (code == englishLanguageCode) return english;
    final number = segment;
    final text = number == null ? null : translations[code]?.segment(number);
    return text == null ? null : _plain(text);
  }

  /// What this slide says with [lines] chosen, or null when that leaves it
  /// nothing to say: an instruction in none of the languages on screen is
  /// passed over.
  ///
  /// A verse is never passed over. One with nothing in the chosen languages
  /// shows its Arabic, so the recitation has no hole in it.
  ZikrSlideText? textFor(
    List<String> lines,
    Map<String, ZikrDocumentTranslation> translations,
  ) {
    final arabicShown = lines.contains(arabicSlideLine);
    final translated = <ZikrSlideTranslation>[
      for (final code in lines)
        if (code != arabicSlideLine && code != transliterationSlideLine)
          if (appLanguageFor(code) case final language?)
            if (_translated(code, translations) case final text?)
              ZikrSlideTranslation(language, text),
    ];

    if (name != null) return ZikrSlideText(name: name);

    if (kind == ZikrSlideKind.verse) {
      final spelled = lines.contains(transliterationSlideLine)
          ? transliteration
          : null;
      final empty = translated.isEmpty && spelled == null;
      return ZikrSlideText(
        arabic: arabicShown || empty ? arabic : null,
        transliteration: spelled,
        translations: translated,
      );
    }

    // A part labelled in Arabic reads the same in every language.
    if (arabic != null) return ZikrSlideText(arabic: arabic);
    // An instruction is said once per language on screen. Its Arabic, itself
    // a translation, stands in only where nothing else would say it.
    if (translated.isEmpty && arabicShown) {
      final text = _translated(arabicLanguageCode, translations);
      if (text != null) {
        translated.add(
          ZikrSlideTranslation(appLanguageFor(arabicLanguageCode)!, text),
        );
      }
    }
    if (translated.isNotEmpty) return ZikrSlideText(translations: translated);
    // The page numbers a part whose label nobody on screen could read.
    return kind == ZikrSlideKind.title ? const ZikrSlideText() : null;
  }
}

/// One translation on a slide.
@immutable
class ZikrSlideTranslation {
  const ZikrSlideTranslation(this.language, this.text);

  final AppLanguage language;
  final String text;
}

/// The text of one slide, in the order it is drawn.
@immutable
class ZikrSlideText {
  const ZikrSlideText({
    this.name,
    this.arabic,
    this.transliteration,
    this.translations = const [],
  });

  final String? name;
  final String? arabic;
  final String? transliteration;
  final List<ZikrSlideTranslation> translations;

  bool get isEmpty =>
      name == null &&
      arabic == null &&
      transliteration == null &&
      translations.isEmpty;
}

/// A zikr's text as one Arabic font draws it. The Quran is written differently
/// for each (see `quran_script.dart`), line for line the same.
@immutable
class SlideScript {
  const SlideScript({
    required this.tabContents,
    required this.arabicFontFamily,
    this.names = const {},
  });

  /// The parts to show, as the reader shows them.
  final List<String> tabContents;
  final String arabicFontFamily;

  /// Titles to add before a line - see [buildZikrSlides].
  final Map<int, String> names;
}

/// [line] as plain text: links keep their words, headings lose their marker.
String _plain(String line) =>
    ZikrContentParser.parseLineSegments(line)
        .map((segment) => segment.text)
        .join()
        .trim();

String? _plainOrNull(String? line) {
  final text = line == null ? '' : _plain(line);
  return text.isEmpty ? null : text;
}

/// Every slide of the zikr whose parts are [tabContents], in reading order.
///
/// A zikr of several parts opens each with its label. [names] adds a title
/// before the slide on a line - by its index in the first part - as a juz does
/// where one surah gives way to the next.
List<ZikrSlide> buildZikrSlides(
  List<String> tabContents, {
  Map<int, String> names = const {},
}) {
  final hasLabels = tabContents.length > 1;
  final slides = <ZikrSlide>[];
  var number = 0;
  for (final (tabIndex, content) in tabContents.indexed) {
    if (hasLabels) {
      final label = _plainOrNull(ZikrContentParser.tabHeaderLine(content));
      final isArabic = label != null && ZikrContentParser.isArabic(label);
      slides.add(
        ZikrSlide(
          kind: ZikrSlideKind.title,
          tabIndex: tabIndex,
          segment: number++,
          arabic: isArabic ? label : null,
          english: isArabic ? null : label,
        ),
      );
    }

    final parsed = ZikrContentParser.parseContent(
      content,
      hideHeaderLine: hasLabels,
    );
    String? lineAt(int index, Set<int> role) =>
        role.contains(index) ? _plainOrNull(parsed.lines[index]) : null;
    for (final segment in parsed.segments) {
      final line = segment.anchorLine;
      if (tabIndex == 0 && names.containsKey(line)) {
        slides.add(
          ZikrSlide(
            kind: ZikrSlideKind.title,
            tabIndex: tabIndex,
            lineIndex: line,
            name: names[line],
          ),
        );
      }
      final isVerse = parsed.arabicCodes.contains(line);
      slides.add(
        ZikrSlide(
          kind: isVerse
              ? ZikrSlideKind.verse
              : parsed.headingLines.contains(line)
              ? ZikrSlideKind.heading
              : ZikrSlideKind.note,
          tabIndex: tabIndex,
          lineIndex: line,
          segment: number++,
          arabic: isVerse ? _plain(parsed.lines[line]) : null,
          transliteration: isVerse
              ? lineAt(line + 1, parsed.transliCodes)
              : null,
          english: isVerse
              ? switch (segment.slotLine) {
                  final slot? => _plainOrNull(parsed.lines[slot]),
                  null => null,
                }
              : _plainOrNull(parsed.lines[line]),
        ),
      );
    }
  }
  return slides;
}

/// [slides] that say something with [lines] chosen. When none do - a zikr of
/// prose alone, read for its Arabic - they are shown in English instead of
/// not at all.
({List<ZikrSlide> slides, List<String> lines}) visibleZikrSlides(
  List<ZikrSlide> slides,
  List<String> lines,
  Map<String, ZikrDocumentTranslation> translations,
) {
  List<ZikrSlide> readable(List<String> lines) => [
    for (final slide in slides)
      if (slide.textFor(lines, translations) != null) slide,
  ];
  final visible = readable(lines);
  if (visible.any((slide) => slide.kind != ZikrSlideKind.title)) {
    return (slides: visible, lines: lines);
  }
  final withEnglish = [...lines, englishLanguageCode];
  return (slides: readable(withEnglish), lines: withEnglish);
}

/// Where in [slides] to start for a reader at [lineIndex] of part [tabIndex]:
/// the slide that line is on. At the top of a part ([lineIndex] null) or on
/// its first line, that is the part's title.
int zikrSlideIndexAt(List<ZikrSlide> slides, int tabIndex, int? lineIndex) {
  final first = slides.indexWhere((slide) => slide.tabIndex >= tabIndex);
  if (first < 0) return slides.isEmpty ? 0 : slides.length - 1;
  if (lineIndex == null) return first;
  var found = first;
  for (var i = first; i < slides.length; i++) {
    final slide = slides[i];
    if (slide.tabIndex != tabIndex || (slide.lineIndex ?? -1) > lineIndex) {
      break;
    }
    found = i;
  }
  // Nothing above it but the title of what it opens.
  final opensTitle =
      found == first + 1 && slides[first].kind == ZikrSlideKind.title;
  return opensTitle ? first : found;
}

/// The lines a slide shows: what was chosen last time ([chosen]), in that
/// order, less the languages this zikr is not [offered] in. Before anyone has
/// chosen, or when none of it is offered here, [fallback].
List<String> shownSlideLines({
  required List<String>? chosen,
  required List<String> offered,
  required List<String> fallback,
}) {
  final kept = [
    for (final line in chosen ?? const <String>[])
      if (offered.contains(line)) line,
  ];
  if (kept.isNotEmpty) return kept;
  final defaults = [
    for (final line in fallback)
      if (offered.contains(line)) line,
  ];
  return defaults.isNotEmpty ? defaults : [arabicSlideLine];
}

/// [lines] in the order a slide stacks them: the Arabic, then how it is
/// spelled, then the translations in the order they were chosen.
List<String> orderedSlideLines(Iterable<String> lines) => [
  for (final fixed in const [arabicSlideLine, transliterationSlideLine])
    if (lines.contains(fixed)) fixed,
  for (final line in lines)
    if (line != arabicSlideLine && line != transliterationSlideLine) line,
];
