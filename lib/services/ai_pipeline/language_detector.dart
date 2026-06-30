enum AppLanguage { english, telugu }

class LanguageDetector {
  static AppLanguage detect(String text) {
    // Telugu Unicode Block: U+0C00 to U+0C7F
    final teluguRegex = RegExp(r'[\u0c00-\u0c7f]');
    if (teluguRegex.hasMatch(text)) {
      return AppLanguage.telugu;
    }
    return AppLanguage.english;
  }
}
