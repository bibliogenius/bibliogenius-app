import 'package:flutter/widgets.dart';

/// Normalize a BCP 47 language tag (e.g. "pt-BR", "zh_TW") to its
/// base ISO 639-1 language code (e.g. "pt", "zh").
/// Already-simple codes like "fr" pass through unchanged.
String normalizeLanguageCode(String code) {
  // Split on hyphen or underscore, take the language part, lowercase it.
  final base = code.split(RegExp(r'[-_]')).first.toLowerCase();
  return base;
}

/// The reader's languages, normalized, UI locale first.
///
/// Combines the explicit `userLanguages` setting with the UI locale so a
/// reader who never opened the language picker still counts as reading
/// their interface language. ORDER is meaningful and load-bearing: the
/// curated import picks the edition of the first matching language, and a
/// trilingual reader whose first language is French must get the French
/// edition even when the file lists another one first (the ADR-061 recette
/// A4 lesson). Deduplicated while preserving that order.
///
/// One resolver for the whole app: the curated import screen and the
/// editorial affinity tier (ADR-066) both call this, so a list can never be
/// eligible under one definition of "my languages" and imported under
/// another.
List<String> resolveReaderLanguages(
  String uiLocale,
  List<String> userLanguages,
) {
  final ordered = <String>[];
  for (final code in [uiLocale, ...userLanguages]) {
    final normalized = normalizeLanguageCode(code);
    if (normalized.isEmpty || ordered.contains(normalized)) continue;
    ordered.add(normalized);
  }
  return ordered;
}

/// Parse a BCP 47 tag string into a [Locale].
///
/// Examples:
///   'pt-BR' → Locale('pt', 'BR')
///   'zh-TW' → Locale('zh', 'TW')
///   'en'    → Locale('en')
Locale parseLocaleTag(String tag) {
  final parts = tag.split(RegExp(r'[-_]'));
  if (parts.length >= 2) {
    return Locale(parts[0].toLowerCase(), parts[1].toUpperCase());
  }
  return Locale(parts[0].toLowerCase());
}

/// Convert a [Locale] back to a BCP 47 tag string.
///
/// Examples:
///   Locale('pt', 'BR') → 'pt-BR'
///   Locale('en')        → 'en'
String localeToTag(Locale locale) {
  if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
    return '${locale.languageCode}-${locale.countryCode}';
  }
  return locale.languageCode;
}

/// Normalize a locale tag to the closest key in [kLanguageNativeNames].
/// 'fr-FR' → 'fr' (exact 'fr-FR' not in map, but 'fr' is).
/// 'pt-BR' → 'pt-BR' (exact match exists).
/// 'zh-Hans-CN' → 'zh-CN' (fallback to base-region).
/// Returns the original tag if no mapping is found.
String normalizeToKnownLanguage(String tag) {
  if (kLanguageNativeNames.containsKey(tag)) return tag;
  // Try base language code
  final base = tag.split(RegExp(r'[-_]')).first.toLowerCase();
  if (kLanguageNativeNames.containsKey(base)) return base;
  return tag;
}

/// Shared map of language codes to their native display names.
/// Used by settings_screen.dart and external_search_screen.dart.
///
/// Regional variants use BCP 47 tags (e.g. 'pt-BR') and appear as
/// distinct entries. Generic codes (e.g. 'pt') remain for users who
/// don't need a regional distinction.
const Map<String, String> kLanguageNativeNames = {
  'fr': 'Français',
  'en': 'English',
  'es': 'Español',
  'de': 'Deutsch',
  'it': 'Italiano',
  'pt': 'Português',
  'pt-BR': 'Português (Brasil)',
  'pt-PT': 'Português (Portugal)',
  'nl': 'Nederlands',
  'ru': 'Русский',
  'ja': '日本語',
  'zh-CN': '中文 (简体)',
  'zh-TW': '中文 (繁體)',
  'ar': 'العربية',
  'ko': '한국어',
  'pl': 'Polski',
  'sv': 'Svenska',
  'da': 'Dansk',
  'nb': 'Norsk',
  'fi': 'Suomi',
  'cs': 'Čeština',
  'el': 'Ελληνικά',
  'tr': 'Türkçe',
  'he': 'עברית',
  'la': 'Latina',
  'ro': 'Română',
  'hu': 'Magyar',
  'ca': 'Català',
  'uk': 'Українська',
  'bg': 'Български',
};

/// ISO 639-2 codes (bibliographic and terminology) and English language
/// names, as audiobook sources return them, mapped to the ISO 639-1 key of
/// [kLanguageNativeNames]: LibriVox says "French", Internet Archive "fre".
const Map<String, String> _languageAliases = {
  'fre': 'fr',
  'fra': 'fr',
  'french': 'fr',
  'eng': 'en',
  'english': 'en',
  'spa': 'es',
  'spanish': 'es',
  'ger': 'de',
  'deu': 'de',
  'german': 'de',
  'ita': 'it',
  'italian': 'it',
  'por': 'pt',
  'portuguese': 'pt',
  'dut': 'nl',
  'nld': 'nl',
  'dutch': 'nl',
  'rus': 'ru',
  'russian': 'ru',
  'jpn': 'ja',
  'japanese': 'ja',
  'ara': 'ar',
  'arabic': 'ar',
  'kor': 'ko',
  'korean': 'ko',
  'pol': 'pl',
  'polish': 'pl',
  'swe': 'sv',
  'swedish': 'sv',
  'dan': 'da',
  'danish': 'da',
  'nob': 'nb',
  'nor': 'nb',
  'norwegian': 'nb',
  'fin': 'fi',
  'finnish': 'fi',
  'cze': 'cs',
  'ces': 'cs',
  'czech': 'cs',
  'gre': 'el',
  'ell': 'el',
  'greek': 'el',
  'tur': 'tr',
  'turkish': 'tr',
  'heb': 'he',
  'hebrew': 'he',
  'lat': 'la',
  'latin': 'la',
  'rum': 'ro',
  'ron': 'ro',
  'romanian': 'ro',
  'hun': 'hu',
  'hungarian': 'hu',
  'cat': 'ca',
  'catalan': 'ca',
  'ukr': 'uk',
  'ukrainian': 'uk',
  'bul': 'bg',
  'bulgarian': 'bg',
};

/// The native name of a language given as an ISO 639-1 or 639-2 code or as
/// an English name ("fr", "fre", "French" all give "Français"), or null when
/// the value is not recognized.
String? languageNativeName(String value) {
  final key = value.trim().toLowerCase();
  if (key.isEmpty) return null;
  return kLanguageNativeNames[_languageAliases[key] ?? key];
}
