import "dart:convert";

import "package:http/http.dart" as http;

import "../models/translation.dart";

class TranslationService {
  TranslationService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<TranslationResponse> translate({
    required String text,
    required String baseUrl,
    int? maxNewTokens,
  }) async {
    final uri = Uri.parse("$baseUrl/translate");
    final payload = {
      "text": text,
      if (maxNewTokens != null) "max_new_tokens": maxNewTokens,
    };
    final response = await _client.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception("Translation failed. Please try again.");
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return TranslationResponse.fromJson(json);
  }
}
