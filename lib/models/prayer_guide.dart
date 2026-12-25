/// The five daily prayers as an ordered list of steps, and the text the guide
/// shows for each. Pure Dart: the sequence is unit-tested per prayer.
///
/// The rulings behind the order, the wording and the recommended marks are
/// listed step by step in `docs/PRAYER_GUIDE.md`.
library;

enum DailyPrayer {
  fajr(rakaats: 2, aloud: true),
  zuhr(rakaats: 4, aloud: false),
  asr(rakaats: 4, aloud: false),
  maghrib(rakaats: 3, aloud: true),
  isha(rakaats: 4, aloud: true);

  const DailyPrayer({required this.rakaats, required this.aloud});

  final int rakaats;

  /// Whether men recite the two surahs of the first two rakaats aloud.
  final bool aloud;

  /// The English name `PrayerGlyph` and analytics know this prayer by.
  String get englishName => name[0].toUpperCase() + name.substring(1);
}

/// What the body is doing, one photo each (`PrayerPosturePhoto`).
enum PrayerPosture { standing, takbir, qunut, ruku, sajdah, sitting }

/// How a step's recitation is said, where the rulings tell the two apart.
enum PrayerVoice {
  /// Men aloud, women either way.
  aloud,

  /// Everyone quietly.
  quiet,

  /// Aloud is recommended for everyone.
  aloudRecommended,
}

/// How often a recitation is said.
enum RecitationRepeat {
  once,

  /// Once is enough, three times is better.
  onceOrThrice,

  /// One, two or three times.
  upToThrice,
}

/// One thing said during a step.
class PrayerRecitation {
  const PrayerRecitation(
    this.id, {
    this.lines = 1,
    this.surahUid,
    this.recommended = false,
    this.repeat = RecitationRepeat.once,
    this.cue,
  });

  /// Its key in the guide's `recitations`, or a name for a surah.
  final String id;

  /// How many lines of Arabic it has; a surah's come from its own file.
  final int lines;

  /// The zikr this is read from instead: the Quran is never retyped here.
  final String? surahUid;

  final bool recommended;
  final RecitationRepeat repeat;

  /// `cue.<name>`: when to say it, for a step that has more than one.
  final String? cue;
}

/// Every kind of step, once. [prayerSteps] puts them in order.
enum PrayerStepKind {
  intention(PrayerPosture.standing, notes: 2),
  openingTakbir(
    PrayerPosture.takbir,
    notes: 2,
    recitations: [PrayerRecitation('takbir')],
  ),
  fatihah(PrayerPosture.standing, notes: 1),
  surah(
    PrayerPosture.standing,
    notes: 3,
    recitations: [
      PrayerRecitation('ikhlas', surahUid: 'A116'),
      PrayerRecitation(
        'kadhalika',
        recommended: true,
        repeat: RecitationRepeat.upToThrice,
        cue: 'afterIkhlas',
      ),
    ],
  ),
  qunut(
    PrayerPosture.qunut,
    notes: 1,
    recommended: true,
    voice: PrayerVoice.aloudRecommended,
    recitations: [PrayerRecitation('qunut', lines: 5)],
  ),
  ruku(
    PrayerPosture.ruku,
    notes: 2,
    recitations: [
      PrayerRecitation('takbir', recommended: true, cue: 'beforeBowing'),
      PrayerRecitation(
        'ruku',
        repeat: RecitationRepeat.onceOrThrice,
        cue: 'inRuku',
      ),
      PrayerRecitation('salawat', recommended: true, cue: 'thenAdd'),
    ],
  ),
  standAfterRuku(
    PrayerPosture.standing,
    recitations: [
      PrayerRecitation('samiallah', recommended: true, cue: 'onceStill'),
      PrayerRecitation('takbir', recommended: true, cue: 'beforeGoingDown'),
    ],
  ),
  firstSajdah(
    PrayerPosture.sajdah,
    notes: 5,
    recitations: [
      PrayerRecitation('sajdah', repeat: RecitationRepeat.onceOrThrice),
      PrayerRecitation('salawat', recommended: true, cue: 'thenAdd'),
    ],
  ),
  sitBetween(
    PrayerPosture.sitting,
    notes: 1,
    recitations: [
      PrayerRecitation('takbir', recommended: true, cue: 'onceStill'),
      PrayerRecitation('istighfar', recommended: true, cue: 'thenAdd'),
      PrayerRecitation('takbir', recommended: true, cue: 'beforeSecondSajdah'),
    ],
  ),
  secondSajdah(
    PrayerPosture.sajdah,
    recitations: [
      PrayerRecitation('sajdah', repeat: RecitationRepeat.onceOrThrice),
      PrayerRecitation('salawat', recommended: true, cue: 'thenAdd'),
    ],
  ),
  sitAfter(
    PrayerPosture.sitting,
    recitations: [
      PrayerRecitation('takbir', recommended: true, cue: 'onceStill'),
    ],
  ),
  rise(
    PrayerPosture.standing,
    notes: 1,
    recitations: [
      PrayerRecitation('bihawlillah', recommended: true, cue: 'whileRising'),
    ],
  ),
  tashahhud(
    PrayerPosture.sitting,
    notes: 2,
    recitations: [
      PrayerRecitation('takbir', recommended: true, cue: 'onceStill'),
      PrayerRecitation('alhamdulillah', recommended: true, cue: 'beforeIt'),
      PrayerRecitation('tashahhud', lines: 3, cue: 'theTashahhud'),
      PrayerRecitation('taqabbal', recommended: true, cue: 'thenAdd'),
    ],
  ),
  tasbihat(
    PrayerPosture.standing,
    notes: 1,
    voice: PrayerVoice.quiet,
    recitations: [
      PrayerRecitation('tasbihat', repeat: RecitationRepeat.onceOrThrice),
      PrayerRecitation('istighfar', recommended: true, cue: 'thenAdd'),
    ],
  ),
  salam(
    PrayerPosture.sitting,
    notes: 1,
    recitations: [
      PrayerRecitation('salamProphet', recommended: true, cue: 'firstSalam'),
      // May be left out, but is not singled out as recommended: Ruling 1091.
      PrayerRecitation('salamUs', cue: 'secondSalam'),
      PrayerRecitation('salamAll', cue: 'thirdSalam'),
    ],
  );

  const PrayerStepKind(
    this.posture, {
    this.notes = 0,
    this.recommended = false,
    this.voice,
    this.recitations = const [],
  });

  final PrayerPosture posture;

  /// How many `step.<name>.note.<n>` lines the guide has for it.
  final int notes;

  /// Whether the whole step may be left out.
  final bool recommended;
  final PrayerVoice? voice;

  /// What is said, in order. The same in every rakaat but for [fatihah] and
  /// [surah], whose first rakaat [PrayerStep] knows.
  final List<PrayerRecitation> recitations;
}

const _fatihah = PrayerRecitation('fatihah', surahUid: 'A5');
const _afterFatihah = PrayerRecitation(
  'alhamdRabb',
  recommended: true,
  cue: 'afterFatihah',
);

/// Recommended as the first rakaat's second surah, with al-Ikhlas in the
/// second (Ruling 1004).
const _qadr = PrayerRecitation('qadr', surahUid: 'A101');

/// One screen of a prayer: a [kind] in its [rakaat].
class PrayerStep {
  const PrayerStep(this.prayer, this.rakaat, this.kind);

  final DailyPrayer prayer;

  /// Counted from 1.
  final int rakaat;
  final PrayerStepKind kind;

  PrayerPosture get posture => kind.posture;

  bool get _isFirstSurah => kind == PrayerStepKind.surah && rakaat == 1;

  /// The guide's key for what to do.
  String get textKey =>
      _isFirstSurah ? 'step.surah.firstText' : 'step.${kind.name}.text';

  PrayerVoice? get voice => switch (kind) {
    PrayerStepKind.fatihah || PrayerStepKind.surah =>
      prayer.aloud ? PrayerVoice.aloud : PrayerVoice.quiet,
    _ => kind.voice,
  };

  List<PrayerRecitation> get recitations => kind == PrayerStepKind.fatihah
      ? [
          // Seeking refuge is said before the first rakaat's Fatihah only.
          if (rakaat == 1)
            const PrayerRecitation(
              'istiadha',
              recommended: true,
              cue: 'beforeFatihah',
            ),
          _fatihah,
          _afterFatihah,
        ]
      : _isFirstSurah
      ? const [_qadr]
      : kind.recitations;
}

/// [prayer] from the intention to the salam.
List<PrayerStep> prayerSteps(DailyPrayer prayer) {
  final steps = <PrayerStep>[];
  for (var rakaat = 1; rakaat <= prayer.rakaats; rakaat++) {
    final last = rakaat == prayer.rakaats;
    final kinds = [
      if (rakaat == 1) ...[
        PrayerStepKind.intention,
        PrayerStepKind.openingTakbir,
      ] else
        PrayerStepKind.rise,
      if (rakaat <= 2) ...[
        PrayerStepKind.fatihah,
        PrayerStepKind.surah,
      ] else
        PrayerStepKind.tasbihat,
      if (rakaat == 2) PrayerStepKind.qunut,
      PrayerStepKind.ruku,
      PrayerStepKind.standAfterRuku,
      PrayerStepKind.firstSajdah,
      PrayerStepKind.sitBetween,
      PrayerStepKind.secondSajdah,
      if (rakaat == 2 || last)
        PrayerStepKind.tashahhud
      else
        PrayerStepKind.sitAfter,
      if (last) PrayerStepKind.salam,
    ];
    steps.addAll([for (final kind in kinds) PrayerStep(prayer, rakaat, kind)]);
  }
  return steps;
}

/// The steps of wudu, each `wudu.<name>.title` and `.text` in the guide.
enum WuduStep { intention, face, rightArm, leftArm, head, rightFoot, leftFoot }

/// One line of a recitation: its Arabic and how it is pronounced.
class RecitationLine {
  const RecitationLine(this.arabic, this.transliteration);

  final String arabic;
  final String transliteration;
}

/// The guide's words in one language.
class PrayerGuideText {
  const PrayerGuideText({
    required this.recitations,
    required Map<String, String> text,
  }) : _text = text;

  factory PrayerGuideText.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> translations = const {},
  }) => PrayerGuideText(
    recitations: {
      for (final entry in (json['recitations'] as Map).entries)
        entry.key as String: [
          for (final line in entry.value as List)
            RecitationLine((line as Map)['ar'] as String, line['tr'] as String),
        ],
    },
    text: {...(json['text'] as Map).cast<String, String>(), ...translations},
  );

  final Map<String, List<RecitationLine>> recitations;
  final Map<String, String> _text;

  /// The text at [key], with `{prayer}` filled in; empty when there is none.
  String text(String key, {String prayer = ''}) =>
      (_text[key] ?? '').replaceAll('{prayer}', prayer);

  /// `<prefix>.0`, `<prefix>.1`... for as many as there are.
  List<String> list(String prefix) => [
    for (var i = 0; _text.containsKey('$prefix.$i'); i++) _text['$prefix.$i']!,
  ];

  /// What line [index] of the recitation [id] means.
  String meaning(String id, int index) => text('recite.$id.$index');
}
