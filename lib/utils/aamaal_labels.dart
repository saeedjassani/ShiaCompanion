import 'package:intl/intl.dart' show NumberFormat;

import '../constants.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../models/daily_aamaal.dart';
import '../services/zikr_translations.dart';
import '../widgets/zikr_list_row.dart' show splitTrailingArabic;

/// [item] as the checklist names it, in the app language.
String aamaalTitle(AamaalItem item, AppLocalizations l10n) {
  final uid = item.zikrUid;
  if (uid != null) {
    final title = items[uid];
    // One that has since left the app keeps the name it was added with.
    final english = title is String && title.trim().isNotEmpty
        ? title
        : item.name ?? uid;
    return splitTrailingArabic(zikrDisplayTitle(uid, english)).text;
  }
  return switch (item.id) {
    aamaalTasbih => l10n.tasbeehModeZahra,
    aamaalQuran => l10n.menuQuran,
    aamaalDua => l10n.aamaalItemDua,
    aamaalNightPrayer => l10n.aamaalItemNightPrayer,
    aamaalSalawat => l10n.aamaalItemSalawat,
    aamaalIstighfar => l10n.aamaalItemIstighfar,
    aamaalSadaqah => l10n.aamaalItemSadaqah,
    aamaalFridayGhusl => l10n.aamaalItemFridayGhusl,
    'p:fajr' => l10n.prayerFajr,
    'p:zuhr' => l10n.prayerZuhr,
    'p:asr' => l10n.prayerAsr,
    'p:maghrib' => l10n.prayerMaghrib,
    'p:isha' => l10n.prayerIsha,
    _ => item.name ?? '',
  };
}

/// [aamaalTitle] where there is only room for a word or two: under Home's
/// circles.
String aamaalShortTitle(AamaalItem item, AppLocalizations l10n) =>
    item.id == aamaalTasbih
    ? l10n.aamaalItemTasbihShort
    : aamaalTitle(item, l10n);

final RegExp _surahNumber = RegExp(r'^[\d۰-۹٠-٩૦-૯]+\s*:\s*');
final RegExp _bracketedArabic = RegExp(r'\s*\([\u0600-\u06FF\s]+\)$');

/// A zikr's title in the app language, without a surah's number and, but for
/// languages written in it, without its Arabic.
String _zikrTitle(String uid) {
  final title = items[uid];
  final name = splitTrailingArabic(
    zikrDisplayTitle(uid, title is String ? title : uid),
  ).text.replaceFirst(_surahNumber, '');
  final latin = name.replaceFirst(_bracketedArabic, '');
  return latin.contains(RegExp('[A-Za-z]')) ? latin : name;
}

/// [act] of a special night, day or month, in the app language.
String aamaalActTitle(AamaalAct act, AppLocalizations l10n) {
  final times = act.times;
  final count = times == null ? '' : aamaalNumber(times, l10n);
  final name = switch (act.kind) {
    AamaalActKind.ghusl => l10n.aamaalActGhusl,
    AamaalActKind.fast => l10n.aamaalActFast,
    AamaalActKind.vigil => l10n.aamaalActVigil,
    AamaalActKind.prayer =>
      times == null
          ? l10n.aamaalActAnyPrayer
          : l10n.aamaalActPrayer(times, count),
    AamaalActKind.read => _zikrTitle(act.uid!),
    AamaalActKind.surah => l10n.aamaalActSurah(_zikrTitle(act.uid!)),
    AamaalActKind.dhikr => l10n.aamaalActDhikr,
    AamaalActKind.istighfar => l10n.aamaalItemIstighfar,
    AamaalActKind.salawat => l10n.aamaalItemSalawat,
    AamaalActKind.sadaqah => l10n.aamaalItemSadaqah,
    AamaalActKind.custom => act.label ?? '',
  };
  return times == null ||
          act.kind == AamaalActKind.prayer ||
          act.isAfterEachPrayer
      ? name
      : l10n.aamaalActTimes(name, times, count);
}

/// "1,000", with the app language's own digits.
String aamaalNumber(int number, AppLocalizations l10n) =>
    localizeDigits(NumberFormat.decimalPattern().format(number), l10n);

/// "340 of 1,000 · 100 today"; without its end when none were [today].
String aamaalCountText(int count, int goal, int today, AppLocalizations l10n) =>
    [
      l10n.aamaalCountProgress(
        aamaalNumber(count, l10n),
        aamaalNumber(goal, l10n),
      ),
      if (today > 0) l10n.aamaalCountToday(aamaalNumber(today, l10n)),
    ].join(' · ');

/// "2 of 5 done", with the app language's own digits.
String aamaalProgressText(int done, int total, AppLocalizations l10n) =>
    localizeDigits(l10n.aamaalProgress(done, total), l10n);

/// "3 more", with the app language's own digits.
String aamaalMoreText(int count, AppLocalizations l10n) =>
    localizeDigits(l10n.aamaalMore(count), l10n);
