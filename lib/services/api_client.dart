import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:stepire_app/config/api_config.dart';
import 'package:stepire_app/services/api_exception.dart';

/// Doet de HTTP-aanroepen naar de gateway en vertaalt elke fout naar een
/// [ApiException]. Alle serviceklassen gebruiken deze client, zodat
/// foutafhandeling en het serveradres op één plaats staan.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _httpClient = httpClient ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _httpClient;
  final String _baseUrl;

  /// Haalt JSON op van [path] (bv. `/auth/status`).
  Future<Map<String, dynamic>> getJson(String path) async {
    final Uri url = Uri.parse('$_baseUrl$path');
    try {
      final http.Response response = await _httpClient
          .get(url)
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw const ApiException(
        'De server antwoordt niet. Probeer later opnieuw.',
      );
    } on http.ClientException {
      throw const ApiException('Geen verbinding met de server.');
    }
  }

  /// Zet een antwoord om naar JSON, of gooit een [ApiException] bij een
  /// foutcode. De backend stuurt fouten altijd als `{status, code, message}`.
  Map<String, dynamic> _decode(http.Response response) {
    final bool isSuccess =
        response.statusCode >= 200 && response.statusCode < 300;
    if (isSuccess) {
      return json.decode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }
    throw ApiException(
      _errorMessage(response),
      statusCode: response.statusCode,
    );
  }

  String _errorMessage(http.Response response) {
    try {
      final Object? body = json.decode(utf8.decode(response.bodyBytes));
      if (body is Map<String, dynamic> && body['message'] is String) {
        return body['message'] as String;
      }
    } on FormatException {
      // Geen JSON in het antwoord: we tonen de algemene melding hieronder.
    }
    return 'Er ging iets mis (code ${response.statusCode}).';
  }
}
