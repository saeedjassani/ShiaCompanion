import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';

const String aamaalPlansAssetPath = 'assets/aamaal_tracker.json';

/// The languages `assets/aamaal_tracker_i18n/` translates the names into.
const Set<String> aamaalPlansLanguages = {
  'ar',
  'ur',
  'ur_Latn',
  'fa',
  'gu',
  'fr',
};

String aamaalPlansTranslationPath(String languageCode) =>
    'assets/aamaal_tracker_i18n/$languageCode.json';

/// The aamaal of the year's special nights, days and months, in the app
/// language. Read once per language; [plans] is empty until then, and
/// listeners hear when it has loaded.
class AamaalPlansRepository extends ChangeNotifier {
  AamaalPlansRepository({AssetBundle? bundle}) : _bundle = bundle;

  static final AamaalPlansRepository instance = AamaalPlansRepository();

  final AssetBundle? _bundle;

  final Map<String, AamaalPlans> _loaded = {};
  final Set<String> _loading = {};

  AamaalPlans? _pinned;

  /// What is loaded for the app language now, starting to load it if it is
  /// not.
  AamaalPlans get plans {
    if (_pinned case final pinned?) return pinned;
    final code = L10n.current.localeName;
    final loaded = _loaded[code];
    if (loaded != null) return loaded;
    load();
    return AamaalPlans.empty;
  }

  Future<void> load([String? languageCode]) async {
    final code = languageCode ?? L10n.current.localeName;
    if (_loaded.containsKey(code) || !_loading.add(code)) return;
    try {
      final bundle = _bundle ?? rootBundle;
      final source = json.decode(await bundle.loadString(aamaalPlansAssetPath));
      final translations = aamaalPlansLanguages.contains(code)
          ? (json.decode(
              await bundle.loadString(aamaalPlansTranslationPath(code)),
            ) as Map).cast<String, String>()
          : const <String, String>{};
      _loaded[code] = AamaalPlans.fromJson(
        (source as Map).cast<String, dynamic>(),
        translations: translations,
      );
      notifyListeners();
    } catch (error) {
      // Tried again the next time something asks.
      debugPrint('AamaalPlansRepository: could not load $code: $error');
    } finally {
      _loading.remove(code);
    }
  }

  /// Stands in for the assets in tests; null goes back to them.
  @visibleForTesting
  set debugPlans(AamaalPlans? plans) {
    _pinned = plans;
    notifyListeners();
  }
}
