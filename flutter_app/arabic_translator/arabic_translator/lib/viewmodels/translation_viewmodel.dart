import "package:flutter/foundation.dart";

import "../services/translation_service.dart";

class TranslationViewModel extends ChangeNotifier {
  TranslationViewModel({TranslationService? service})
    : _service = service ?? TranslationService();

  final TranslationService _service;

  String _inputText = "";
  String _translatedText = "";
  bool _isLoading = false;

  String get inputText => _inputText;
  String get translatedText => _translatedText;
  bool get isLoading => _isLoading;

  void updateInput(String value) {
    _inputText = value;
  }

  Future<void> translate() async {
    final trimmed = _inputText.trim();
    if (trimmed.isEmpty) {
      _translatedText = "";
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _service.translate(
        text: trimmed,
        baseUrl: _resolveBaseUrl(),
        maxNewTokens: 128,
      );
      _translatedText = response.translatedText;
    } catch (error) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _resolveBaseUrl() {
    if (kIsWeb) {
      return "http://localhost:8000";
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return "http://10.0.2.2:8000";
    }

    return "http://localhost:8000";
  }
}
