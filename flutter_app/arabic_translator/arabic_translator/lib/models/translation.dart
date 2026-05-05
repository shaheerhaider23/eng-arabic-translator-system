class TranslationResponse {
  final String translatedText;

  const TranslationResponse({required this.translatedText});

  factory TranslationResponse.fromJson(Map<String, dynamic> json) {
    final translated =
        json["translated_text"] ??
        json["translatedText"] ??
        json["translation"] ??
        json["arabic"];
    return TranslationResponse(translatedText: translated as String? ?? "");
  }
}
