import 'package:flutter/foundation.dart';

/// What an act of an [AamaalPlan] is: how it is named, and what opening it
/// shows. The names are stored in `assets/aamaal_tracker.json`.
enum AamaalActKind {
  ghusl,
  fast,
  vigil,

  /// [AamaalAct.times] is its number of rakats.
  prayer,

  /// A dua, ziyarat or named prayer with an entry of its own.
  read,
  surah,
  dhikr,
  istighfar,
  salawat,
  sadaqah,

  /// Anything else, named by [AamaalAct.label].
  custom,
}

/// When in a month an act of its plan is for.
enum AamaalRepeat {
  day,

  /// Of the day, but still open in the night after it: the evening's
  /// istighfar.
  evening,

  /// After each obligatory prayer of the day and the night after it, and
  /// counted: [AamaalAct.times] is how many of those prayers are in the month.
  prayer,
  night,
  month,
}

/// One recommended act of a special night, day or month: one thing to tick.
@immutable
class AamaalAct {
  const AamaalAct({
    required this.id,
    required this.kind,
    this.main = false,
    this.uid,
    this.times,
    this.arabic,
    this.label,
    this.openUid,
    this.openTab,
    this.repeat,
    this.weekdays = const {},
    this.when = const [],
    this.isDoneByReading = false,
    this.insteadOf,
  });

  factory AamaalAct.fromJson(
    Map<String, dynamic> json, {
    String Function(String key, String english)? translate,
  }) {
    final open = (json['open'] as Map?)?.cast<String, dynamic>();
    final label = json['label'] as String?;
    return AamaalAct(
      id: json['id'] as String,
      kind: AamaalActKind.values.byName(json['kind'] as String),
      main: json['main'] == true,
      uid: json['uid'] as String?,
      times: json['n'] as int?,
      arabic: json['ar'] as String?,
      label: label == null
          ? null
          : translate?.call(aamaalLabelKey(label), label) ?? label,
      openUid: open?['uid'] as String?,
      openTab: open?['tab'] as int?,
      repeat: switch (json['every']) {
        final String every => AamaalRepeat.values.byName(every),
        _ => null,
      },
      weekdays: {
        if (json['weekdays'] case final List days)
          for (final day in days) day as int,
      },
      when: [
        if (json['when'] case final List patterns)
          for (final pattern in patterns) pattern as String,
      ],
      isDoneByReading: json['auto'] == true,
      insteadOf: json['insteadOf'] as String?,
    );
  }

  /// Unique inside its plan. Stored and synced with the tick: never rename.
  final String id;
  final AamaalActKind kind;

  /// Whether it is one of the few shown first; the rest wait under More.
  final bool main;

  /// The zikr a [AamaalActKind.read] or [AamaalActKind.surah] is.
  final String? uid;
  final int? times;

  /// The words of a dhikr, a line to each of its lines in the zikr.
  final String? arabic;

  /// The name of a [AamaalActKind.custom] act; a second line under any other,
  /// where two would look the same.
  final String? label;

  /// Where the full instructions are, when not simply [uid].
  final String? openUid;

  /// A position among the tabs [openUid]'s page shows.
  final int? openTab;

  final AamaalRepeat? repeat;

  /// ISO weekdays (1 = Monday); empty for any. A night counts as the evening
  /// it begins on.
  final Set<int> weekdays;

  /// The days of its month it is for (`day` patterns); empty for all of
  /// them. For a night, the day that night leads into.
  final List<String> when;

  /// Whether reading [uid] to its end is the whole of this act, so that the
  /// app can tick it. Instructions read are not the act done, nor is one
  /// reading of something said a hundred times.
  final bool isDoneByReading;

  /// The act of the same plan this one stands in for, when that cannot be
  /// done: the tasbih of a day in Rajab not fasted. Either is enough.
  final String? insteadOf;

  /// Whether it is something said many times over, and so can be counted.
  bool get isCounted =>
      (times ?? 0) > 1 && kind != AamaalActKind.prayer && !isAfterEachPrayer;

  /// Whether it is said once after each obligatory prayer: its circle counts
  /// them, and its row opens the words.
  bool get isAfterEachPrayer => repeat == AamaalRepeat.prayer;

  String? get opensUid => openUid ?? uid;

  bool isForWeekday(int weekday) =>
      weekdays.isEmpty || weekdays.contains(weekday);

  /// This act, to be done [times] times.
  AamaalAct withTimes(int times) => AamaalAct(
    id: id,
    kind: kind,
    main: main,
    uid: uid,
    times: times,
    arabic: arabic,
    label: label,
    openUid: openUid,
    openTab: openTab,
    repeat: repeat,
    weekdays: weekdays,
    when: when,
    isDoneByReading: isDoneByReading,
    insteadOf: insteadOf,
  );
}

/// The aamaal of one special night or day ("19th Night of Ramazan") or of a
/// whole month.
@immutable
class AamaalPlan {
  const AamaalPlan({
    required this.id,
    required this.name,
    this.note,
    required this.when,
    required this.acts,
  });

  factory AamaalPlan.fromJson(
    Map<String, dynamic> json, {
    String Function(String key, String english)? translate,
  }) {
    final id = json['id'] as String;
    final name = json['name'] as String;
    final note = json['note'] as String?;
    return AamaalPlan(
      id: id,
      name: translate?.call('name.$id', name) ?? name,
      note: note == null ? null : translate?.call('note.$id', note) ?? note,
      when: [for (final pattern in json['when'] as List) pattern as String],
      acts: [
        for (final act in json['acts'] as List)
          AamaalAct.fromJson(
            (act as Map).cast<String, dynamic>(),
            translate: translate,
          ),
      ],
    );
  }

  /// Stored and synced with its ticks: never rename.
  final String id;
  final String name;

  /// What the date is known for ("Laylat al-Qadr"), when [name] is the date.
  final String? note;

  /// `day` patterns as `assets/zikr.json` writes them (see
  /// `matchesLunarDatePattern`): all nights or all days, never both.
  final List<String> when;
  final List<AamaalAct> acts;

  bool get isNight => when.first.startsWith('N');

  List<AamaalAct> get mainActs {
    final main = [
      for (final act in acts)
        if (act.main) act,
    ];
    return main.isEmpty ? acts : main;
  }

  List<AamaalAct> get moreActs {
    final main = mainActs;
    return [
      for (final act in acts)
        if (!main.contains(act)) act,
    ];
  }
}

/// All of `assets/aamaal_tracker.json`, in one language.
@immutable
class AamaalPlans {
  const AamaalPlans({this.occasions = const [], this.periods = const []});

  factory AamaalPlans.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> translations = const {},
  }) {
    String translate(String key, String english) =>
        translations[key] ?? english;
    List<AamaalPlan> plans(String key) => [
      for (final plan in json[key] as List)
        AamaalPlan.fromJson(
          (plan as Map).cast<String, dynamic>(),
          translate: translate,
        ),
    ];
    return AamaalPlans(
      occasions: plans('occasions'),
      periods: plans('periods'),
    );
  }

  static const AamaalPlans empty = AamaalPlans();

  final List<AamaalPlan> occasions;
  final List<AamaalPlan> periods;

  bool get isEmpty => occasions.isEmpty && periods.isEmpty;

  /// The plan whose ticks [key] holds; null for one this build does not have.
  AamaalPlan? planOf(String key) {
    final id = key.split('/').elementAtOrNull(1);
    return [
      ...occasions,
      ...periods,
    ].where((plan) => plan.id == id).firstOrNull;
  }

  /// What [act] is an alternative to in [key]'s plan, either way round.
  Iterable<String> alternativesTo(String key, String act) sync* {
    for (final other in planOf(key)?.acts ?? const <AamaalAct>[]) {
      if (other.insteadOf == act) yield other.id;
      if (other.id == act && other.insteadOf != null) yield other.insteadOf!;
    }
  }
}

/// The translation key of an act's label: by its English, so that the same
/// words on two nights are translated once.
String aamaalLabelKey(String label) => 'label.$label';
