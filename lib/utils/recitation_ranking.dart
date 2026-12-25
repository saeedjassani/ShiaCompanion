import 'package:flutter/foundation.dart' show visibleForTesting;

import '../data/uid_title_data.dart';
import 'quran_index.dart';

/// What kind of recitation a zikr is, for Today's order and glyph.
enum TodayRecitationType { dua, ziyarat, munajat, other }

final RegExp _leadingLetters = RegExp(r'^[A-Za-z]+');

/// Duas, ziyarats and munajat by category (E and AS, G, H) or, for those
/// filed with a month's aamal (Dua Iftitah, Ziyarat Rajabiyah, Munajat
/// Shabaniyah, Sahifa Sajjadiya 44), by title. Everything else is aamal,
/// rites and merits pages.
TodayRecitationType todayRecitationType(UidTitleData entry) {
  final prefix = _leadingLetters.stringMatch(entry.uid) ?? '';
  final title = entry.title.trimLeft();
  if (prefix == 'G' || title.startsWith('Ziyarat ')) {
    return TodayRecitationType.ziyarat;
  }
  if (prefix == 'H' || title.startsWith('Munajat ')) {
    return TodayRecitationType.munajat;
  }
  // AS: Sahifa Sajjadiya, a group of the Duas list; its Ramazan duas are
  // filed with the month's aamal (Sahifa Sajjadiya 44 is AA48).
  if (prefix == 'E' ||
      prefix == 'AS' ||
      title.startsWith('Dua ') ||
      title.startsWith('Duas ') ||
      title.startsWith('Sahifa Sajjadiya ')) {
    return TodayRecitationType.dua;
  }
  return TodayRecitationType.other;
}

/// The recitations of the year's occasions and months, most sought first.
///
/// From what readers opened (GA4, December 2025 - April 2026, and the usage
/// counters of Rajab 1448) and what Mafatih al-Jinan and duas.org give for
/// each time; how to redo it is in docs/DESIGN_SPEC.md, "Home", Today. Only
/// the order *within* one occasion, month or weekday means anything: the
/// first of Rajab's never meets the first of Ramazan's.
@visibleForTesting
final List<String> rankedRecitations = [
  // Rajab's days and nights.
  'X6', // Laylat al-Raghaib
  'X7', // First Night of Rajab
  'G65', // Ziyarat of Imam Muhammad al-Baqir, 1 Rajab
  'X14', // Aamal & Dua of Umm Dawood, 15 Rajab
  'G73', // Ziyarat of Lady Zainab, 15 Rajab
  'X12', // Aamal of the 15th of Rajab
  'X13', // Ziyarat on the 15th of Rajab
  'X10', // Namaz-e-Salman
  'X15', // Aamal of Laylat al-Mab'ath
  'X18', // Aamal of the Day of Mab'ath
  'X17', // Dua of the Mab'ath
  'G50', // Ziyarat of the Holy Prophet
  // Shaban's.
  'Y5', // First Night of Shaban
  'Y7', // Third of Shaban
  'Y9', // Fifteenth Night of Shaban
  'G72', // Ziyarat of Imam-e-Zamana
  'E31', // Dua Kumayl
  'Y11', // Ziyarat on the 15th of Shaban
  'G1', // Ziyarat Aal-e-Yasin
  'F11', // Namaz of Jafar Tayyar
  'Y10', // Fifteenth Day of Shaban
  'G74', // Ziyarat of Imam Husayn, 1 & 15 Rajab and 15 Shaban
  // Ramazan's.
  'AA20', // First Night of Ramazan
  'AA22', // Other Aamal of the First Night
  'AA48', // Sahifa Sajjadiya 44: Welcoming Ramazan
  'E29', // Dua Jawshan Kabir
  'AA30', // 19th Night
  'AA31', // 21st Night
  'AA34', // 23rd Night
  'AA29', // Common Aamal of the Qadr Nights
  'G14', // Ziyarat of Imam Husayn on the Qadr Nights
  'A33', // Al-'Ankabut, the 23rd night
  'A34', // Ar-Rum
  'A48', // Ad-Dukhan
  'AA35', // Dua for the 23rd Night
  'AC1', // Ziyarat on the Day of Ghadir (with G2)
  'G51', // Ziyarat of Imam Ali, 13 Rajab and 21 Ramazan
  'G2', // Ziyarat Aminullah
  'X11', // Thirteenth of Rajab
  'E28', // Dua Mujeer, 13-15 Ramazan
  'G53', // Ziyarat of Imam Hasan, 15 Ramazan
  for (var day = 2; day <= 31; day++) 'Z$day', // Duas for Ramazan's days
  'AA23', // The 1st Day of Ramazan
  'AA47', // Farewell Prayer of Ramazan
  'AA43', // Last Night of Ramazan
  'AA49', // Sahifa Sajjadiya 45: Farewell to Ramazan
  // Eid.
  'AD1', // Night of Eid al-Fitr
  'AD4', // Eid Prayer
  'AD3', // Day of Eid al-Fitr
  // All through Rajab.
  'X19|X5', // Dua Ya Man Arjuhu
  'X4', // Ziyarat Rajabiyah
  'X20|X5', // Namaz on Fridays of Rajab
  'X3', // Daily Supplications of Rajab
  'H17', // Munajat of Amir al-Mu'minin
  'X2', // General Aamal in Rajab
  // All through Shaban.
  'Y3', // Daily Salawat of Shaban
  'Y4', // Munajat Shabaniyah
  'Y2', // General Aamal in Shaban
  // All through Ramazan.
  'AA5', // Duas after Every Obligatory Prayer
  'AA10', // Dua Iftitah
  'AA50|AA3', // Duas for Breaking the Fast
  'AA14', // Dua Sahar (Ya Mafza'i)
  'AA11', // Dua Baha
  'AA15', // Aamal & Duas for Every Night of Ramazan
  'AA12', // Dua Abu Hamza Thumali
  'AA13', // Ya Uddati
  'AA17', // Tasbeehat at the Time of Sahar
  'AA9', // Dua Hajj
  'AA18', // Aamal & Duas for the Days of Ramazan
  'AA19', // Tasbeehat & Salawat for Every Day in Ramazan
  // The rest of the year, the week and every day.
  'G4', // Ziyarat Ashura
  'AC12', // Dua Arafah
  // The weekday's. Its ziyarat is opened more than Nudba and Simat, less than
  // Tawassul on Tuesday and Kumayl (above, with Shaban's) on Thursday.
  'E24', // Dua Tawassul
  'K3', // Ziyarat on Saturday
  'L3', // Ziyarat on Sunday
  'M3', // Ziyarat on Monday
  'N3', // Ziyarat on Tuesday
  'O3', // Ziyarat on Wednesday
  'Q3', // Ziyarat on Thursday
  'J3', // Ziyarat on Friday
  'E34', // Dua Nudba
  'E26', // Dua Simat
  'G3', // Ziyarat Arbaeen
  'E8', // Dua Alqama
  'G11', // Ziyarat Nahiya
  'E27', // Dua Mashlool
  'E18', // Dua Ahad
  'G6', // Ziyarat Warith
];

/// Suhoor's duas, which lead the nights of Ramazan from midnight to Fajr;
/// before midnight Dua Iftitah and the duas of iftar do.
@visibleForTesting
const List<String> suhoorRecitations = [
  'AA14', // Dua Sahar (Ya Mafza'i)
  'AA11', // Dua Baha
  'AA12', // Dua Abu Hamza Thumali
  'AA13', // Ya Uddati
  'AA17', // Tasbeehat at the Time of Sahar
  'AA16', // Aamal of Sahar
];

final Map<String, int> _ranks = {
  for (final (i, uid) in rankedRecitations.indexed) uid: i,
};

/// Whether [uid] is one of the best-known recitations of its time.
bool isRankedRecitation(String uid) => _ranks.containsKey(uid);

/// Where [entry] comes among recitations of the same occasion, smallest
/// first: suhoor's duas [beforeDawn], then the ranked ones, then the Duas,
/// Ziyarats and Munajat categories' own entries, then ones known only by
/// title, then aamal and rites, and surahs last, so Surah al-Kahf doesn't
/// push Dua Nudba out of a widget's few rows.
int recitationRank(UidTitleData entry, {bool beforeDawn = false}) {
  if (beforeDawn) {
    final suhoor = suhoorRecitations.indexOf(entry.uid);
    if (suhoor >= 0) return suhoor - suhoorRecitations.length;
  }
  final rank = _ranks[entry.uid];
  if (rank != null) return rank;
  final unranked = rankedRecitations.length;
  if (surahForUid(entry.uid) != null) return unranked + 3;
  if (todayRecitationType(entry) == TodayRecitationType.other) {
    return unranked + 2;
  }
  final category = _leadingLetters.stringMatch(entry.uid);
  return const {'E', 'AS', 'G', 'H'}.contains(category)
      ? unranked
      : unranked + 1;
}
