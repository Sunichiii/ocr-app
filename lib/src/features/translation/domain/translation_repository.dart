abstract class TranslationRepository {
  Future<String> translate({
    required String input,
    required String targetLanguage,
    String sourceLanguage,
  });
}
