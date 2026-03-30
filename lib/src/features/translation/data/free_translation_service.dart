import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

import '../domain/translation_repository.dart';

class FreeTranslationService implements TranslationRepository {
  FreeTranslationService(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<String> translate({
    required String input,
    required String targetLanguage,
    String sourceLanguage = 'en',
  }) async {
    final List<ConnectivityResult> status = await _connectivity.checkConnectivity();
    if (status.contains(ConnectivityResult.none)) {
      throw const TranslationException('No internet connection for translation.');
    }

    final Uri url = Uri.parse('https://api.mymemory.translated.net/get').replace(
      queryParameters: <String, String>{
        'q': input,
        'langpair': '$sourceLanguage|$targetLanguage',
      },
    );

    final http.Response response = await http.get(url);
    if (response.statusCode != 200) {
      throw const TranslationException('Translation service failed. Try again later.');
    }

    final Map<String, dynamic> payload = jsonDecode(response.body) as Map<String, dynamic>;
    final Map<String, dynamic> responseData =
        payload['responseData'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final String translated = (responseData['translatedText'] as String? ?? '').trim();

    if (translated.isEmpty) {
      throw const TranslationException('Translation result was empty.');
    }

    return translated;
  }
}

class TranslationException implements Exception {
  const TranslationException(this.message);

  final String message;

  @override
  String toString() => message;
}
