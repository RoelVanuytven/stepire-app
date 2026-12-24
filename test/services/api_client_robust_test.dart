import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';

/// Elke fout van het netwerk moet een [ApiException] worden: de schermen
/// vangen enkel die op. Een andere fout laat een scherm eindeloos laden.
void main() {
  ApiClient client(Future<http.Response> Function(http.Request) handler) =>
      ApiClient(baseUrl: 'http://test', httpClient: MockClient(handler));

  test('geen veilige verbinding (aanmeldpagina van wifi) = geen netwerk', () {
    final ApiClient api = client(
      (_) async => throw const HandshakeException('geen certificaat'),
    );

    expect(
      () => api.getJson('/players/me'),
      throwsA(
        isA<ApiException>().having((e) => e.isNetworkError, 'netwerk', isTrue),
      ),
    );
  });

  test('een antwoord dat geen JSON is, geeft een nette melding', () {
    final ApiClient api = client(
      (_) async => http.Response('<html>Meld je aan</html>', 200),
    );

    expect(
      () => api.getJson('/players/me'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'melding',
          'De server gaf een onverwacht antwoord.',
        ),
      ),
    );
  });

  test('een antwoord dat halverwege blijft hangen, stopt na de wachttijd', () {
    final ApiClient api = ApiClient(
      baseUrl: 'http://test',
      httpClient: _HangingBodyClient(),
    );

    expect(
      () => api.postJson(
        '/walks',
        const {},
        timeout: const Duration(milliseconds: 50),
      ),
      throwsA(
        isA<ApiException>().having((e) => e.isNetworkError, 'netwerk', isTrue),
      ),
    );
  });
}

/// Stuurt de headers meteen, maar de inhoud komt nooit.
class _HangingBodyClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(StreamController<List<int>>().stream, 200);
  }
}
