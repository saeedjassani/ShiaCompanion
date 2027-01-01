import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/prayer_guide.dart';

const String prayerGuideAssetPath = 'assets/prayer_guide.json';

/// The languages `assets/prayer_guide_i18n/` translates the guide into.
const Set<String> prayerGuideLanguages = {
  'ar',
  'ur',
  'ur_Latn',
  'fa',
  'gu',
  'fr',
};

String prayerGuideTranslationPath(String languageCode) =>
    'assets/prayer_guide_i18n/$languageCode.json';

/// Loads the prayer guide's text once per language for the life of the app.
class PrayerGuideRepository {
  PrayerGuideRepository._();

  static final Map<String, Future<PrayerGuideText>> _cache = {};

  /// The guide in [languageCode] (the app language when omitted). A
  /// [bundle] (tests) bypasses the cache.
  static Future<PrayerGuideText> load({
    String? languageCode,
    AssetBundle? bundle,
  }) {
    final code = languageCode ?? L10n.current.localeName;
    if (bundle != null) return _load(code, bundle);
    return _cache[code] ??= _load(code, rootBundle).onError((error, stack) {
      // A failed read must not be what every later visit gets.
      _cache.remove(code);
      Error.throwWithStackTrace(error!, stack);
    });
  }

  static Future<PrayerGuideText> _load(
    String language,
    AssetBundle bundle,
  ) async {
    final source = json.decode(await bundle.loadString(prayerGuideAssetPath));
    return PrayerGuideText.fromJson(
      (source as Map).cast<String, dynamic>(),
      translations: prayerGuideLanguages.contains(language)
          ? (json.decode(
              await bundle.loadString(prayerGuideTranslationPath(language)),
            ) as Map).cast<String, String>()
          : const {},
    );
  }

  @visibleForTesting
  static void clearCache() => _cache.clear();
}
