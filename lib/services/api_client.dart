import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:stepire_app/config/api_config.dart';
import 'package:stepire_app/services/api_exception.dart';

/// Geeft het bewaarde token terug, of `null` als niemand ingelogd is.
typedef TokenProvider = Future<String?> Function();

/// Doet de HTTP-aanroepen naar de gateway en vertaalt elke fout naar een
/// [ApiException]. Alle serviceklassen gebruiken deze client, zodat
/// foutafhandeling, het token en het serveradres op één plaats staan.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    TokenProvider? tokenProvider,
  }) : _httpClient = httpClient ?? http.Client(),
       _baseUrl = baseUrl ?? ApiConfig.baseUrl,
       // ignore: prefer_initializing_formals, de publieke naam is duidelijker
       _tokenProvider = tokenProvider;

  final http.Client _httpClient;
  final String _baseUrl;
  final TokenProvider? _tokenProvider;

  /// Wordt aangeroepen als de backend 401 antwoordt op een verzoek mét token:
  /// het token is verlopen of het account bestaat niet meer. De app logt dan
  /// uit (ingesteld door het AuthViewModel).
  void Function()? onUnauthorized;

  /// Haalt JSON op van [path] (bv. `/auth/status`).
  Future<Map<String, dynamic>> getJson(String path) {
    return _send('GET', path);
  }

  /// Haalt een JSON-lijst op van [path] (bv. `/map/municipalities`).
  Future<List<dynamic>> getList(String path) async {
    final Object? body = await _sendRaw('GET', path);
    if (body is List<dynamic>) {
      return body;
    }
    throw const ApiException('De server gaf een onverwacht antwoord.');
  }

  /// Zoals [getListWithHeaders], maar met de [etag] van het vorige antwoord
  /// (`If-None-Match`, sinds 0.18.0). Is er niets veranderd, dan antwoordt de
  /// server 304 en is `body` null: gebruik dan wat je bewaard had.
  Future<({List<dynamic>? body, Map<String, String> headers})> getListIfChanged(
    String path, {
    String? etag,
  }) async {
    final (Object? body, Map<String, String> headers) = await _exchange(
      'GET',
      path,
      headers: {'If-None-Match': ?etag},
    );
    if (body == null || body is List<dynamic>) {
      return (body: body as List<dynamic>?, headers: headers);
    }
    throw const ApiException('De server gaf een onverwacht antwoord.');
  }

  /// Zoals [getList], met de headers van het antwoord erbij (namen in kleine
  /// letters, bv. `x-map-complete`).
  Future<({List<dynamic> body, Map<String, String> headers})>
  getListWithHeaders(String path) async {
    final (Object? body, Map<String, String> headers) = await _exchange(
      'GET',
      path,
    );
    if (body is List<dynamic>) {
      return (body: body, headers: headers);
    }
    throw const ApiException('De server gaf een onverwacht antwoord.');
  }

  /// Stuurt [body] als JSON naar [path] en geeft het antwoord terug.
  ///
  /// Met [timeout] wacht de app langer dan gewoonlijk op het antwoord (bv.
  /// een wandeling bewaren: de server rekent dan de punten uit).
  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) {
    return _send('POST', path, body: body, timeout: timeout);
  }

  /// Vervangt gegevens op [path] door [body] en geeft het antwoord terug.
  Future<Map<String, dynamic>> putJson(String path, Map<String, dynamic> body) {
    return _send('PUT', path, body: body);
  }

  /// Verwijdert wat op [path] staat.
  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  /// Bouwt het verzoek, stuurt het token mee als er een is en vertaalt
  /// netwerkfouten naar een [ApiException].
  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Duration? timeout,
  }) async {
    final Object? decoded = await _sendRaw(
      method,
      path,
      body: body,
      timeout: timeout,
    );
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const ApiException('De server gaf een onverwacht antwoord.');
  }

  /// Zoals [_send], maar geeft het antwoord terug zoals het is: een object
  /// of een lijst.
  Future<Object?> _sendRaw(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Duration? timeout,
  }) async {
    return (await _exchange(method, path, body: body, timeout: timeout)).$1;
  }

  /// Stuurt het verzoek en geeft het ontcijferde antwoord én de headers.
  Future<(Object?, Map<String, String>)> _exchange(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String> headers = const {},
    Duration? timeout,
  }) async {
    final String? token = await _tokenProvider?.call();
    final http.Request request = http.Request(
      method,
      Uri.parse('$_baseUrl$path'),
    );
    request.headers['Accept'] = 'application/json';
    request.headers.addAll(headers);
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = json.encode(body);
    }

    try {
      // De wachttijd geldt voor het hele antwoord, ook het binnenhalen van
      // de inhoud: anders kan een half antwoord de app eindeloos laten wachten.
      final http.Response response = await _httpClient
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout ?? ApiConfig.timeout);
      if (response.statusCode == 401 && token != null) {
        onUnauthorized?.call();
      }
      return (
        _decode(response),
        {
          for (final MapEntry<String, String> header
              in response.headers.entries)
            header.key.toLowerCase(): header.value,
        },
      );
    } on TimeoutException {
      throw const ApiException(
        'De server antwoordt niet. Probeer later opnieuw.',
      );
    } on http.ClientException {
      throw const ApiException('Geen verbinding met de server.');
    } on IOException {
      // Bv. een wifi-netwerk dat eerst een aanmeldpagina toont (geen veilige
      // verbinding mogelijk): voor de app is dat hetzelfde als geen netwerk.
      throw const ApiException('Geen verbinding met de server.');
    } on FormatException {
      // Een antwoord dat geen JSON is (bv. een pagina van het wifi-netwerk).
      throw const ApiException('De server gaf een onverwacht antwoord.');
    }
  }

  /// Zet een antwoord om naar JSON, of gooit een [ApiException] bij een
  /// foutcode. De backend stuurt fouten altijd als `{status, code, message}`.
  Object? _decode(http.Response response) {
    if (response.statusCode == 304) {
      // Niets veranderd (antwoord op If-None-Match): geen inhoud.
      return null;
    }
    final bool isSuccess =
        response.statusCode >= 200 && response.statusCode < 300;
    if (isSuccess) {
      if (response.bodyBytes.isEmpty) {
        // Bv. 204 na een DELETE: gelukt, maar zonder inhoud.
        return const <String, dynamic>{};
      }
      return json.decode(utf8.decode(response.bodyBytes));
    }
    final Map<String, dynamic>? error = _errorBody(response);
    throw ApiException(
      _errorMessage(error, response.statusCode),
      statusCode: response.statusCode,
      code: error?['code'] as String?,
    );
  }

  Map<String, dynamic>? _errorBody(http.Response response) {
    try {
      final Object? body = json.decode(utf8.decode(response.bodyBytes));
      return body is Map<String, dynamic> ? body : null;
    } on FormatException {
      // Geen JSON in het antwoord: we tonen de algemene melding.
      return null;
    }
  }

  /// Maakt van de foutmelding van de backend een zin voor de gebruiker.
  /// Bij een validatiefout stuurt de backend `veld: uitleg`; de veldnaam
  /// (Engels, voor programmeurs) laten we weg.
  String _errorMessage(Map<String, dynamic>? error, int statusCode) {
    final Object? message = error?['message'];
    if (message is! String || message.isEmpty) {
      return 'Er ging iets mis (code $statusCode).';
    }
    if (error?['code'] == 'VALIDATION_ERROR' && message.contains(': ')) {
      final String field = message.substring(0, message.indexOf(': '));
      final String detail = message.substring(message.indexOf(': ') + 2);
      return '${_fieldLabels[field] ?? field} $detail.';
    }
    return message;
  }

  static const Map<String, String> _fieldLabels = {
    'playerName': 'De spelersnaam',
    'email': 'Het e-mailadres',
    'password': 'Het wachtwoord',
    'parentEmail': 'Het e-mailadres van je ouder',
    'isThirteenOrOlder': 'De leeftijdsvraag',
    'color': 'De kleur',
  };
}
