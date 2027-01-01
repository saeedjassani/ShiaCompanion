import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/shrine_plan.dart';
import '../models/ziyarat_guide.dart';

const String ziyaratGuideAssetPath = 'assets/ziyarat_guide.json';

/// The languages `assets/ziyarat_guide_i18n/` translates the guide into.
const Set<String> ziyaratGuideLanguages = {
  'ar',
  'ur',
  'ur_Latn',
  'fa',
  'gu',
  'fr',
};

String ziyaratGuideTranslationPath(String languageCode) =>
    'assets/ziyarat_guide_i18n/$languageCode.json';

/// Loads the Ziyarat Guide once per language for the life of the app: the
/// files never change under a running build. Files are read past the bundle's
/// own cache, which would keep a failed read for good.
class ZiyaratGuideRepository {
  ZiyaratGuideRepository._();

  static final Map<String, Future<ZiyaratGuide>> _cache = {};
  static final Map<String, Future<ShrinePlan?>> _plans = {};

  /// The drawing of [plan], or null when its asset is missing or broken.
  static Future<ShrinePlan?> loadPlan(GuidePlan plan, {AssetBundle? bundle}) {
    if (bundle != null) return _loadPlan(plan.assetPath, bundle);
    return _plans[plan.id] ??= _loadPlan(plan.assetPath, rootBundle).then((
      drawing,
    ) {
      // Not kept, so Retry reads it again.
      if (drawing == null) _plans.remove(plan.id)?.ignore();
      return drawing;
    });
  }

  static Future<ShrinePlan?> _loadPlan(String path, AssetBundle bundle) async {
    try {
      final decoded =
          json.decode(await bundle.loadString(path, cache: false)) as Map;
      return ShrinePlan.fromJson(decoded.cast<String, dynamic>());
    } catch (error) {
      debugPrint('Ziyarat guide: no plan at $path ($error)');
      return null;
    }
  }

  /// The guide in [languageCode] (the app language when omitted). A
  /// [bundle] (tests) bypasses the cache.
  static Future<ZiyaratGuide> load({
    String? languageCode,
    AssetBundle? bundle,
  }) {
    final code = languageCode ?? L10n.current.localeName;
    if (bundle != null) return _load(code, bundle);
    return _cache[code] ??= _forgetOnError(code, _load(code, rootBundle));
  }

  /// Keeps a failed load out of the cache, so Retry loads again (on the web
  /// the files come over the network).
  static Future<ZiyaratGuide> _forgetOnError(
    String code,
    Future<ZiyaratGuide> load,
  ) async {
    try {
      return await load;
    } catch (_) {
      _cache.remove(code)?.ignore();
      rethrow;
    }
  }

  static Future<ZiyaratGuide> _load(String language, AssetBundle bundle) async {
    // A language the guide is not translated into reads it in English
    // rather than with its prose hidden.
    final code = ziyaratGuideLanguages.contains(language) ? language : 'en';
    final source = json.decode(
      await bundle.loadString(ziyaratGuideAssetPath, cache: false),
    ) as Map;
    return ZiyaratGuide.fromJson(
      source.cast<String, dynamic>(),
      languageCode: code,
      translations: code == 'en' ? const {} : await _overlay(code, bundle),
    );
  }

  static Future<Map<String, String>> _overlay(
    String code,
    AssetBundle bundle,
  ) async {
    try {
      final decoded = json.decode(
        await bundle.loadString(
          ziyaratGuideTranslationPath(code),
          cache: false,
        ),
      );
      if (decoded is! Map) return const {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is String)
            entry.key.toString(): entry.value as String,
      };
    } catch (error) {
      // No overlay for this language yet: names fall back, prose is hidden.
      debugPrint('Ziyarat guide: no $code overlay ($error)');
      return const {};
    }
  }

  @visibleForTesting
  static void clearCache() {
    _cache.clear();
    _plans.clear();
  }
}
