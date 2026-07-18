class LanguageService {
  static const Map<String, String> speechLocales = {
    '🇯🇵': 'ja_JP',
    '🇰🇷': 'ko_KR',
    '🇵🇰': 'ur_PK',
  };

  static String getLocale(String flag) {
    return speechLocales[flag] ?? 'en_US';
  }
}
