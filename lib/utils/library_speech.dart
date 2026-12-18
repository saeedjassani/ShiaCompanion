import 'markdown_block.dart';

/// Which voice a [SpeechSegment] needs. The books are English, with quoted
/// Arabic (Quran, hadith, duas) and now and then Persian or Urdu poetry,
/// which an English voice can only mangle.
enum SpeechLanguage { english, arabic, persian }

/// One stretch of a chapter for the voice to read: a paragraph, or part of
/// a long one, in one language. [blockIndex] is the [MarkdownBlock] it came
/// from - the unit the reader pages by, highlights, and saves progress in.
class SpeechSegment {
  const SpeechSegment({
    required this.blockIndex,
    required this.text,
    this.language = SpeechLanguage.english,
    this.isHeading = false,
  });

  final int blockIndex;
  final String text;
  final SpeechLanguage language;

  /// Read with a pause after it, as a narrator would.
  final bool isHeading;

  @override
  String toString() =>
      'SpeechSegment($blockIndex, ${language.name}'
      '${isHeading ? ', heading' : ''}: $text)';
}

/// Turns a chapter's blocks into what a voice should say, in order.
///
/// Leaves out what is for the eye: footnote markers and the footnotes
/// themselves, images, link targets, emphasis marks, separators. Reads
/// honorifics as words ("(a.s.)" -> "peace be upon him"), and splits quoted
/// Arabic out of the English so each goes to a voice that can read it.
/// Paragraphs longer than [maxChars] are cut at sentence ends, so the first
/// audio of a chapter is ready quickly.
List<SpeechSegment> speechSegmentsFor(
  List<MarkdownBlock> blocks, {
  int maxChars = 600,
}) {
  final segments = <SpeechSegment>[];
  for (var i = 0; i < blocks.length; i++) {
    final block = blocks[i];
    if (block.type == MarkdownBlockType.horizontalRule) continue;
    final text = block.strippedText.trim();
    if (_footnoteDefinition.hasMatch(text)) continue;
    final isHeading = block.headingLevel > 0;

    for (final run in _languageRuns(_cleanMarkup(text))) {
      final spoken = run.language == SpeechLanguage.english
          ? spokenEnglish(run.text)
          : run.text.trim();
      if (!_hasLetter.hasMatch(spoken)) continue;
      final pieces = run.language == SpeechLanguage.english
          ? _splitLong(spoken, maxChars)
          : [spoken];
      for (final piece in pieces) {
        segments.add(
          SpeechSegment(
            blockIndex: i,
            text: piece,
            language: run.language,
            isHeading: isHeading,
          ),
        );
      }
    }
  }
  return segments;
}

/// [text] with its honorifics spelled out and stray symbols gone, ready for
/// an English voice.
String spokenEnglish(String text) {
  var out = text;
  for (final honorific in _honorifics) {
    out = out.replaceAllMapped(honorific.pattern, (m) {
      final before = out.substring(0, m.start);
      final spoken = honorific.spoken(before);
      return spoken == null ? m[0]! : ', $spoken,';
    });
  }
  out = out
      .replaceAll(RegExp('[ﷺ]'), ', peace be upon him and his family,')
      .replaceAll(RegExp('[ﷻ]'), ', glorified and exalted is He,')
      // A comma the honorific left before closing punctuation or another.
      .replaceAllMapped(RegExp(r',\s*([,.;:!?)”’"])'), (m) => m[1]!)
      .replaceAll(RegExp(r'\(\s*,\s*'), '(')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m[1]!)
      .replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), '');
  return out;
}

// --- Markup -----------------------------------------------------------------

/// "[^12]: Al-Kafi, vol. 2, p. 15." - a footnote, read nowhere.
final RegExp _footnoteDefinition = RegExp(r'^\[\^?\d+\]:');

final List<(RegExp, String)> _markupRules = [
  (RegExp(r'!\[[^\]]*\]\([^)]*\)'), ''), // image
  (RegExp(r'\[\s*\]\([^)]*\)'), ''), // empty link (an image in these books)
  (RegExp(r'\[([^\]]+)\]\([^)]*\)'), r'$1'), // link -> its words
  (RegExp(r'\[\^?\d+\]'), ''), // footnote marker
  (RegExp(r'<[^>]+>'), ''), // stray HTML
  (RegExp(r'https?://\S+'), ''), // bare URL
  (RegExp(r'`+'), ''),
  (RegExp(r'\*+'), ''),
  (RegExp(r'(?<![\w])_+|_+(?![\w])'), ''),
  (RegExp(r'^\s*(?:[-+]|\d+[.)])\s+', multiLine: true), ''), // list markers
  (RegExp(r'\\([\\`*_{}\[\]()#+\-.!])'), r'$1'), // escapes
  // Some books carry the ayn of a name as a backslash: "\Ali", "Me\raj".
  (RegExp(r'\\(?=\w)'), ''),
  (RegExp(r'^\|?[\s:|-]+\|[\s:|-]*$', multiLine: true), ''), // table rule
  (RegExp(r'\s*\|\s*'), ', '), // table cells
];

String _cleanMarkup(String text) {
  var out = text;
  for (final (pattern, replacement) in _markupRules) {
    out = out.replaceAllMapped(pattern, (m) {
      return replacement.replaceAllMapped(
        RegExp(r'\$(\d)'),
        (g) => m[int.parse(g[1]!)] ?? '',
      );
    });
  }
  return out;
}

// --- Languages --------------------------------------------------------------

const String _arabicLetters = 'ء-يٱ-ۓە-ۿݐ-ݿࢠ-ࣿﭐ-﷽ﹰ-ﻼ';
const String _arabicMarks = 'ً-ٰٟۖ-ۭـ';

/// A stretch of Arabic-script words with what sits between them.
final RegExp _arabicRun = RegExp(
  '[$_arabicLetters][$_arabicLetters$_arabicMarks]*'
  '(?:[\\s\\u200C\\u200D،؛؟.:!«»()\\[\\]0-9٠-٩-]*'
  '[$_arabicLetters][$_arabicLetters$_arabicMarks]*)*'
  '[$_arabicMarks]*[.،؛؟!»)]*',
);

/// Letters only Persian and Urdu use. Not ی and ک: Arabic typed on a
/// Persian keyboard uses them too.
final RegExp _persianOnly = RegExp('[پچژگےٹڈڑں]');
final RegExp _hasLetter = RegExp(r'\p{L}', unicode: true);
final RegExp _arabicWord = RegExp('[$_arabicLetters]+');

/// Shorter Arabic than this inside English (a term, a name) is dropped
/// rather than read in a second voice for a word or two: the books nearly
/// always give its transliteration or meaning beside it.
const int _minArabicWords = 3;

typedef _Run = ({String text, SpeechLanguage language});

List<_Run> _languageRuns(String text) {
  final runs = <_Run>[];
  var english = StringBuffer();
  var last = 0;

  void flushEnglish() {
    if (english.toString().trim().isNotEmpty) {
      runs.add((text: english.toString(), language: SpeechLanguage.english));
    }
    english = StringBuffer();
  }

  for (final m in _arabicRun.allMatches(text)) {
    english.write(text.substring(last, m.start));
    last = m.end;
    final arabic = m[0]!;
    final words = _arabicWord.allMatches(arabic).length;
    final standsAlone = text.replaceRange(m.start, m.end, '').trim().isEmpty;
    if (words < _minArabicWords && !standsAlone) continue;
    flushEnglish();
    runs.add((
      text: arabic,
      language: _persianOnly.hasMatch(arabic)
          ? SpeechLanguage.persian
          : SpeechLanguage.arabic,
    ));
  }
  english.write(text.substring(last));
  flushEnglish();
  return runs;
}

// --- Long paragraphs --------------------------------------------------------

final RegExp _sentenceEnd = RegExp(r'(?<=[.!?…]["”’)\]]?)\s+(?=["“‘(\[]?\S)');

/// Where a single sentence too long to read as one piece can break.
final RegExp _clauseEnd = RegExp(r'(?<=[;:])\s+');

List<String> _splitLong(String text, int maxChars, {RegExp? at}) {
  if (text.length <= maxChars) return [text];
  final pieces = <String>[];
  var current = StringBuffer();
  var start = 0;
  for (final m in [...(at ?? _sentenceEnd).allMatches(text), null]) {
    final end = m?.start ?? text.length;
    final sentence = text.substring(start, end).trim();
    start = m?.end ?? text.length;
    if (sentence.isEmpty) continue;
    if (current.isNotEmpty && current.length + sentence.length + 1 > maxChars) {
      pieces.add(current.toString());
      current = StringBuffer();
    }
    if (current.isNotEmpty) current.write(' ');
    current.write(sentence);
  }
  if (current.isNotEmpty) pieces.add(current.toString());
  if (at != null) return pieces;
  return [
    for (final piece in pieces) ..._splitLong(piece, maxChars, at: _clauseEnd),
  ];
}

// --- Honorifics -------------------------------------------------------------

/// Who an honorific is for, read from the words just before it: "Lady
/// Fatimah (a.s.)" is "her", "the Imams (a.s.)" "them".
enum _Who { him, her, them }

final RegExp _herBefore = RegExp(
  r"\b(?:Fatim(?:a|ah)|Zahra(?:'a)?|Zaynab|Zainab|Zeinab|Maryam|Mary|"
  r"Khadij(?:a|ah)|Ruqay(?:y)?a(?:h)?|Sakina(?:h)?|Masuma(?:h)?|"
  r"Ma'suma(?:h)?|Umm(?: al-)? ?Banin|Nargis|Narjis|Hawwa|Eve|Asiya(?:h)?|"
  r"Lady|her|she|daughter|mother)\b[^.;:]{0,25}$",
  caseSensitive: false,
);

final RegExp _themBefore = RegExp(
  r"\b(?:Imams|Infallibles|Ahl[ -]al[ -]Bayt|Ahlul[ -]?Bayt|Household|"
  r"family|Prophets|Messengers|Masumeen|Ma'sumin|both|all|them|they)\b"
  r"[^.;:]{0,15}$",
  caseSensitive: false,
);

/// A single letter in brackets is an honorific only right after a name:
/// "Imam Ali (a)" but not "(a) the first condition".
final RegExp _nameBefore = RegExp(r"[A-Z][\w'’-]*[\s,]*$");

class _Honorific {
  const _Honorific(this.pattern, this.forms, {this.afterNameOnly = false});

  final RegExp pattern;

  /// The spoken words for him, her and them.
  final Map<_Who, String> forms;
  final bool afterNameOnly;

  String? spoken(String before) {
    if (afterNameOnly && !_nameBefore.hasMatch(before)) return null;
    final who = _herBefore.hasMatch(before)
        ? _Who.her
        : _themBefore.hasMatch(before)
        ? _Who.them
        : _Who.him;
    return forms[who] ?? forms[_Who.him];
  }
}

/// "(a.s.)", "(as)", "(A.S)", "( a.s. )": the letters, with or without
/// dots and spaces, in brackets.
RegExp _abbrev(List<String> spellings) {
  final alternatives = spellings
      .map((s) => s.split('').map((c) => '$c\\.?\\s*').join())
      .join('|');
  return RegExp('\\(\\s*(?:$alternatives)\\)', caseSensitive: false);
}

const _peace = {
  _Who.him: 'peace be upon him',
  _Who.her: 'peace be upon her',
  _Who.them: 'peace be upon them',
};

final List<_Honorific> _honorifics = [
  // The Prophet, with his family.
  _Honorific(_abbrev(['saww', 'sawa', 'saaw', 'saw', 'sws', 'pbuhahp']), const {
    _Who.him: 'peace be upon him and his family',
  }),
  // Allah.
  _Honorific(_abbrev(['swt', 'azwj', 'jj']), const {
    _Who.him: 'glorified and exalted is He',
  }),
  // Imam al-Mahdi.
  _Honorific(_abbrev(['atfs', 'ajtf', 'ajtfs', 'aj']), const {
    _Who.him: 'may Allah hasten his reappearance',
  }),
  // Lady Fatimah, Lady Zaynab.
  _Honorific(_abbrev(['sa']), const {_Who.him: 'peace be upon her'}),
  // Scholars.
  _Honorific(_abbrev(['qs']), const {_Who.him: 'may his soul be sanctified'}),
  _Honorific(_abbrev(['ra']), const {
    _Who.him: 'may Allah have mercy on him',
    _Who.her: 'may Allah have mercy on her',
    _Who.them: 'may Allah have mercy on them',
  }),
  _Honorific(_abbrev(['as', 'pbuh', 'pbut']), _peace),
  // Single letters: (S) for the Prophet, (a) and (p) for the rest, but only
  // straight after a name, since (a), (s), (p) also letter a list.
  _Honorific(RegExp(r'\(\s*S\.?\s*\)'), const {
    _Who.him: 'peace be upon him and his family',
  }, afterNameOnly: true),
  _Honorific(RegExp(r'\(\s*[aApP]\.?\s*\)'), _peace, afterNameOnly: true),
  _Honorific(RegExp(r'\(\s*s\.?\s*\)'), const {
    _Who.him: 'peace be upon him and his family',
  }, afterNameOnly: true),
];
