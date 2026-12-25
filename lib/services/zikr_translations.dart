import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants.dart';
import '../l10n/app_language.dart';
import '../utils/data_search_filter.dart' show foldSearchText;

/// Where a language's zikr translations live: `<root>/<code>/index.json` for
/// the titles and audio labels, and `<root>/<code>/<uid>.json` for each
/// translated zikr. See docs/TRANSLATIONS.md for the format.
const String zikrTranslationsRoot = 'assets/zikr_i18n';

String zikrTranslationIndexPath(String languageCode) =>
    '$zikrTranslationsRoot/$languageCode/index.json';

String zikrTranslationDocumentPath(String languageCode, String uid) =>
    '$zikrTranslationsRoot/$languageCode/$uid.json';

/// The translation of one zikr into another language.
///
/// A zikr is read as a run of numbered *segments* - see
/// [ParsedZikrContent.segments]: each Arabic verse is one, each line that
/// stands on its own (an instruction, a heading, a citation) is one, and so
/// is each tab's label. They are numbered 0, 1, 2... through the whole zikr,
/// tab after tab, and a translation is keyed by that number.
///
/// A verse's translation translates the Arabic, so it is keyed to the verse
/// and not to the English line it replaces: fixing the English never
/// orphans it. The numbering is pinned for every translated zikr in
/// scripts/zikr_i18n/segment_anchors.json, and test/zikr_translations_test.dart
/// fails when a corpus edit shifts it - `zikr_i18n.py rebase` renumbers the
/// translations to follow.
@immutable
class ZikrDocumentTranslation {
  const ZikrDocumentTranslation({
    required this.language,
    this.segments = const {},
    this.merits,
  });

  final AppLanguage language;

  /// Segment number -> its translation.
  final Map<int, String> segments;

  /// The whole merits text, translated as one piece of prose.
  final String? merits;

  /// The translation of segment [number], or null when it has none.
  String? segment(int number) {
    final translated = segments[number]?.trim();
    return translated == null || translated.isEmpty ? null : translated;
  }

  bool get isEmpty =>
      segments.isEmpty && (merits == null || merits!.trim().isEmpty);

  factory ZikrDocumentTranslation.fromJson(
    AppLanguage language,
    Map<String, dynamic> json,
  ) {
    final segments = <int, String>{};
    _stringMap(json['segments'], language).forEach((key, value) {
      final number = int.tryParse(key);
      if (number != null && number >= 0) segments[number] = value;
    });
    final rawMerits = json['merits'];
    return ZikrDocumentTranslation(
      language: language,
      segments: segments,
      merits: rawMerits is String && rawMerits.trim().isNotEmpty
          ? language.nativeDigits(rawMerits)
          : null,
    );
  }
}

/// One language's corpus-wide translation data: zikr titles, and the labels
/// and reciters of the recordings in assets/zikr_audio.json.
@immutable
class ZikrTranslationIndex {
  const ZikrTranslationIndex({
    required this.language,
    this.titles = const {},
    this.audioLabels = const {},
    this.reciters = const {},
  });

  final AppLanguage language;

  /// `assets/zikr.json` key -> translated title. An alias key
  /// (`"<uid>|<targetUid>"`) has its own entry, since an alias's title often
  /// differs from its canonical's.
  final Map<String, String> titles;

  /// A recording's `file` in assets/zikr_audio.json -> its translated label.
  final Map<String, String> audioLabels;

  /// A reciter's name as assets/zikr_audio.json spells it -> that name in
  /// this language's script.
  final Map<String, String> reciters;

  factory ZikrTranslationIndex.fromJson(
    AppLanguage language,
    Map<String, dynamic> json,
  ) {
    final audio = json['audio'];
    return ZikrTranslationIndex(
      language: language,
      titles: _stringMap(json['titles'], language),
      audioLabels: audio is Map
          ? _stringMap(audio['labels'], language)
          : const {},
      reciters: audio is Map ? _stringMap(audio['reciters']) : const {},
    );
  }
}

/// Loads the zikr translations for the reader's chosen translation language,
/// and the zikr titles for the app language.
///
/// Titles name zikrs in menus, lists, search and the reader's app bar, so
/// they are part of the app's own text and follow the app language: picking
/// Urdu translations with English menus must not turn every list Urdu.
///
/// English is the corpus itself, so in English there is nothing to load and
/// every lookup returns null.
class ZikrTranslations extends ChangeNotifier {
  ZikrTranslations._();

  static final ZikrTranslations instance = ZikrTranslations._();

  AppLanguage _language = englishLanguage;
  ZikrTranslationIndex? _index;
  AppLanguage _titleLanguage = englishLanguage;
  ZikrTranslationIndex? _titleIndex;
  final Map<String, Future<ZikrDocumentTranslation?>> _documents = {};
  Future<Set<String>>? _translationAssets;

  /// The language translations are currently being shown in.
  AppLanguage get language => _language;

  bool get isEnglish => _language.code == englishLanguageCode;

  /// The language zikr titles are currently being shown in.
  AppLanguage get titleLanguage => _titleLanguage;

  /// In Arabic the zikr is already in the reader's language, so it is read
  /// with no translation lines.
  bool get isArabic => _language.code == arabicLanguageCode;

  /// Whether the reader can be shown transliteration lines: in English, and
  /// in a language that [AppLanguage.readsEnglishWhereUntranslated] - French
  /// readers read the Latin letters it is spelled in.
  bool get showsTransliteration =>
      isEnglish || _language.readsEnglishWhereUntranslated;

  /// Whether a zikr whose translation is [translation] (null: nothing of it
  /// translated) is read in English: always in English, and in a language
  /// that [AppLanguage.readsEnglishWhereUntranslated] while nothing of it is
  /// translated.
  bool readsInEnglish(ZikrDocumentTranslation? translation) =>
      isEnglish ||
      (translation == null && _language.readsEnglishWhereUntranslated);

  /// Codes of the languages that ship zikr translations, English included.
  ///
  /// Discovered from the bundle rather than listed in code, so adding a
  /// language's folder (and its pubspec entry) is all it takes.
  Future<Set<String>> availableLanguageCodes(AssetBundle bundle) async {
    final assets = await _bundledTranslations(bundle);
    return {
      englishLanguageCode,
      for (final language in appLanguages)
        if (assets.contains(zikrTranslationIndexPath(language.code)))
          language.code,
    };
  }

  /// Every translation file in the bundle, so a zikr nobody has translated
  /// yet is known to be missing without a failed load.
  Future<Set<String>> _bundledTranslations(AssetBundle bundle) {
    return _translationAssets ??= () async {
      try {
        final manifest = await AssetManifest.loadFromAssetBundle(bundle);
        return manifest
            .listAssets()
            .where((path) => path.startsWith('$zikrTranslationsRoot/'))
            .toSet();
      } catch (error) {
        debugPrint('Unable to list zikr translations: $error');
        return <String>{};
      }
    }();
  }

  /// Switches to [code], loading its index. A language with no translations
  /// shipped (or an unknown code) leaves the reader in English.
  ///
  /// In any other language the reader sees no English at all: a zikr shows
  /// its Arabic and whatever of it has been translated, and the English of
  /// everything else is hidden rather than shown in its place.
  Future<void> setLanguage(String code, AssetBundle bundle) async {
    final language = appLanguageFor(code) ?? englishLanguage;
    if (language.code == _language.code && (_index != null || isEnglish)) {
      return;
    }

    _language = language;
    _index = null;
    _documents.clear();
    if (language.code != englishLanguageCode) {
      final index = language.code == _titleIndex?.language.code
          ? _titleIndex
          : await _loadIndex(language, bundle);
      // Another switch may have landed while this one was loading.
      if (_language.code != language.code) return;
      _index = index;
      // A language with nothing shipped is not one zikrs can be read in:
      // reading in it would hide all the English and leave nothing in its
      // place.
      if (index == null) _language = englishLanguage;
    }
    notifyListeners();
  }

  /// Switches the zikr titles to [code], loading its index. A language with
  /// no translations shipped (or an unknown code) leaves the titles in
  /// English.
  Future<void> setTitleLanguage(String code, AssetBundle bundle) async {
    final language = appLanguageFor(code) ?? englishLanguage;
    if (language.code == _titleLanguage.code &&
        (_titleIndex != null || language.code == englishLanguageCode)) {
      return;
    }

    _titleLanguage = language;
    _titleIndex = null;
    if (language.code != englishLanguageCode) {
      final index = language.code == _index?.language.code
          ? _index
          : await _loadIndex(language, bundle);
      // Another switch may have landed while this one was loading.
      if (_titleLanguage.code != language.code) return;
      _titleIndex = index;
      if (index == null) _titleLanguage = englishLanguage;
    }
    notifyListeners();
  }

  Future<ZikrTranslationIndex?> _loadIndex(
    AppLanguage language,
    AssetBundle bundle,
  ) async {
    final available = await availableLanguageCodes(bundle);
    if (!available.contains(language.code)) return null;
    try {
      final raw = await bundle.loadString(
        zikrTranslationIndexPath(language.code),
      );
      final decoded = json.decode(raw);
      if (decoded is! Map) return null;
      return ZikrTranslationIndex.fromJson(
        language,
        Map<String, dynamic>.from(decoded),
      );
    } catch (error) {
      debugPrint('Unable to load ${language.code} zikr translations: $error');
      return null;
    }
  }

  /// The title for `assets/zikr.json` key [key] in [titleLanguage], or null
  /// to show the English one.
  String? titleFor(String key) {
    final title = _titleIndex?.titles[key]?.trim();
    return title == null || title.isEmpty ? null : title;
  }

  /// The languages search matches titles in whatever the app language is:
  /// those in a script of their own. French titles would only add noise to
  /// an English search.
  static const List<String> _searchTitleLanguages = ['ur', 'fa', 'ar', 'gu'];

  Map<String, List<String>> _searchTitles = const {};
  Future<void>? _searchTitlesLoad;

  /// Loads every language's titles for [searchTitlesFor], once. Search calls
  /// it as it opens, so a reader who never searches never pays for it.
  Future<void> loadSearchTitles(AssetBundle bundle) =>
      _searchTitlesLoad ??= () async {
        final indexes = await Future.wait([
          for (final code in _searchTitleLanguages)
            if (appLanguageFor(code) case final language?)
              _loadIndex(language, bundle),
        ]);
        final titles = <String, Set<String>>{};
        for (final index in indexes.nonNulls) {
          index.titles.forEach((key, title) {
            (titles[key] ??= {}).add(foldSearchText(title));
          });
        }
        _searchTitles = {
          for (final MapEntry(:key, :value) in titles.entries)
            key: value.toList(growable: false),
        };
        notifyListeners();
      }();

  /// The titles of `assets/zikr.json` key [key] in every language with a
  /// script of its own, as `foldSearchText` leaves them; empty until
  /// [loadSearchTitles] has run.
  List<String> searchTitlesFor(String key) => _searchTitles[key] ?? const [];

  /// [englishTitle], translated when a translation for [key] exists.
  String displayTitle(String key, String englishTitle) =>
      titleFor(key) ?? englishTitle;

  /// The translation of zikr [uid] (the uid whose content file is read, i.e.
  /// an alias's target), or null when the reader is in English or nothing of
  /// this zikr has been translated.
  Future<ZikrDocumentTranslation?> documentFor(String uid, AssetBundle bundle) {
    final index = _index;
    if (index == null) return Future.value(null);
    return _documents[uid] ??= _loadDocument(index.language, uid, bundle);
  }

  /// The languages zikr [uid] has a translation in, besides English, whatever
  /// the reader's own - what the slideshow can put on screen together.
  Future<List<AppLanguage>> languagesOf(String uid, AssetBundle bundle) async {
    final assets = await _bundledTranslations(bundle);
    return [
      for (final language in appLanguages)
        if (assets.contains(zikrTranslationDocumentPath(language.code, uid)))
          language,
    ];
  }

  /// The translation of zikr [uid] into [language], whatever language the
  /// reader is in; null when there is none. Not kept: the caller holds what
  /// it shows.
  Future<ZikrDocumentTranslation?> documentIn(
    AppLanguage language,
    String uid,
    AssetBundle bundle,
  ) => _loadDocument(language, uid, bundle);

  Future<ZikrDocumentTranslation?> _loadDocument(
    AppLanguage language,
    String uid,
    AssetBundle bundle,
  ) async {
    final path = zikrTranslationDocumentPath(language.code, uid);
    try {
      // No file for this zikr means it is untranslated.
      if (!(await _bundledTranslations(bundle)).contains(path)) return null;
      final decoded = json.decode(await bundle.loadString(path));
      if (decoded is! Map) return null;
      final translation = ZikrDocumentTranslation.fromJson(
        language,
        Map<String, dynamic>.from(decoded),
      );
      return translation.isEmpty ? null : translation;
    } catch (error) {
      debugPrint(
        'Unable to load ${language.code} translation of '
        '$uid: $error',
      );
      return null;
    }
  }

  /// The label of recording [file] as the reader is shown it: in English,
  /// [englishLabel]; in another language, its translation, or null while it
  /// has none - the caller then names the recording some other way (the
  /// zikr's title, "Recording 2"), never in English. A language that
  /// [AppLanguage.readsEnglishWhereUntranslated] falls back to
  /// [englishLabel].
  String? audioLabelFor(String file, String? englishLabel) {
    if (englishLabel == null || isEnglish) return englishLabel;
    final label = _index?.audioLabels[file]?.trim();
    if (label != null && label.isNotEmpty) return label;
    return _language.readsEnglishWhereUntranslated ? englishLabel : null;
  }

  /// Reciter [englishName] as the reader is shown it: in English, as is; in
  /// another language, written in that language's script, or null while
  /// nobody has.
  String? reciterName(String englishName) {
    if (isEnglish) return englishName;
    final name = _index?.reciters[englishName]?.trim();
    if (name != null && name.isNotEmpty) return name;
    return _language.readsEnglishWhereUntranslated ? englishName : null;
  }

  @visibleForTesting
  void debugReset() {
    _language = englishLanguage;
    _index = null;
    _titleLanguage = englishLanguage;
    _titleIndex = null;
    _documents.clear();
    _translationAssets = null;
    _searchTitles = const {};
    _searchTitlesLoad = null;
  }
}

/// [raw]'s string entries; with a [language], their values in its digits
/// (a translator's "رمضان کی 13ویں رات" reads "۱۳" in Urdu).
Map<String, String> _stringMap(Object? raw, [AppLanguage? language]) {
  if (raw is! Map) return const {};
  final result = <String, String>{};
  raw.forEach((key, value) {
    if (key is String && value is String && value.trim().isNotEmpty) {
      result[key.trim()] = language?.nativeDigits(value) ?? value;
    }
  });
  return result;
}

/// [englishTitle] of `assets/zikr.json` entry [uid], in the app language
/// when it has been translated.
///
/// Titles are translated where they are shown, never in the `items` index
/// itself: several things read structure out of the English titles (a surah's
/// number, a deep link's slug), and must keep seeing them.
String zikrDisplayTitle(String uid, String englishTitle) =>
    ZikrTranslations.instance.displayTitle(uid, englishTitle);

/// Whether the reader shows transliteration lines: the reader's own setting,
/// and only while zikrs are read in English or French
/// ([ZikrTranslations.showsTransliteration]). Transliteration is the Arabic
/// spelled out in Latin letters - an aid for English and French readers that
/// someone reading in Urdu, Persian, Arabic or Gujarati has no use for.
bool get transliterationShown =>
    showTransliteration && ZikrTranslations.instance.showsTransliteration;

/// Whether the reader shows translation lines: the reader's own setting,
/// except in Arabic, where the zikr is already in the reader's language and
/// there is nothing to translate it into.
bool get translationShown =>
    showTranslation && !ZikrTranslations.instance.isArabic;
