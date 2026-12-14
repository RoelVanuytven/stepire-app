import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/service_status.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/status_service.dart';

/// Maakt een [StatusService] die niet naar het netwerk gaat maar het
/// antwoord van [handler] krijgt.
StatusService serviceWith(MockClientHandler handler) {
  final ApiClient apiClient = ApiClient(
    httpClient: MockClient(handler),
    baseUrl: 'http://test',
  );
  return StatusService(apiClient: apiClient);
}

void main() {
  test('fetchAuthStatus roept /auth/status aan en leest het antwoord', () async {
    // Arrange
    Uri? calledUrl;
    final StatusService service = serviceWith((request) async {
      calledUrl = request.url;
      return http.Response(
        '{"service":"auth-service","version":"0.0.1","time":"2027-01-29T12:00:00Z"}',
        200,
      );
    });

    // Act
    final ServiceStatus status = await service.fetchAuthStatus();

    // Assert
    expect(calledUrl.toString(), 'http://test/auth/status');
    expect(status.service, 'auth-service');
  });

  test(
    'een foutcode geeft een ApiException met de melding van de backend',
    () async {
      final StatusService service = serviceWith((request) async {
        return http.Response(
          '{"status":500,"code":"INTERNAL_ERROR","message":"Er ging iets mis"}',
          500,
        );
      });

      expect(
        service.fetchAuthStatus,
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'Er ging iets mis')
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    },
  );

  test('geen verbinding geeft een begrijpelijke melding', () async {
    final StatusService service = serviceWith((request) async {
      throw http.ClientException('Connection refused');
    });

    expect(
      service.fetchAuthStatus,
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Geen verbinding met de server.',
        ),
      ),
    );
  });
}
