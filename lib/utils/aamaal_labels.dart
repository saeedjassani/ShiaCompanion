import '../constants.dart';
import '../l10n/l10n.dart';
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
    aamaalFajr => l10n.prayerFajr,
    aamaalZuhr => l10n.prayerZuhr,
    aamaalAsr => l10n.prayerAsr,
    aamaalMaghrib => l10n.prayerMaghrib,
    aamaalIsha => l10n.prayerIsha,
    aamaalTasbih => l10n.tasbeehModeZahra,
    aamaalQuran => l10n.menuQuran,
    aamaalDua => l10n.aamaalItemDua,
    aamaalNightPrayer => l10n.aamaalItemNightPrayer,
    aamaalSalawat => l10n.aamaalItemSalawat,
    aamaalIstighfar => l10n.aamaalItemIstighfar,
    aamaalSadaqah => l10n.aamaalItemSadaqah,
    aamaalFridayGhusl => l10n.aamaalItemFridayGhusl,
    _ => item.name ?? '',
  };
}

/// [aamaalTitle] where there is only room for a word or two: under Home's
/// circles.
String aamaalShortTitle(AamaalItem item, AppLocalizations l10n) =>
    item.id == aamaalTasbih
    ? l10n.aamaalItemTasbihShort
    : aamaalTitle(item, l10n);
