import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/auth_session.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/auth_service.dart';

import '../helpers/test_data.dart';

/// Maakt een [AuthService] die niet naar het netwerk gaat maar het antwoord
/// van [handler] krijgt. Met [token] doet de client alsof iemand ingelogd is.
AuthService serviceWith(
  MockClientHandler handler, {
  String? token,
  void Function()? onUnauthorized,
}) {
  final ApiClient apiClient = ApiClient(
    httpClient: MockClient(handler),
    baseUrl: 'http://test',
    tokenProvider: () async => token,
  )..onUnauthorized = onUnauthorized;
  return AuthService(apiClient: apiClient);
}

void main() {
  test('register stuurt de gegevens als JSON en leest de sessie', () async {
    // Arrange
    http.Request? sent;
    final AuthService service = serviceWith((request) async {
      sent = request;
      return http.Response(testSessionJson, 201);
    });

    // Act
    final AuthSession session = await service.register(
      playerName: 'StapGraaf42',
      email: 'stap@example.com',
      password: 'wandelen123',
      isThirteenOrOlder: true,
    );

    // Assert
    final Map<String, dynamic> body =
        json.decode(sent!.body) as Map<String, dynamic>;
    expect(sent!.method, 'POST');
    expect(sent!.url.toString(), 'http://test/auth/register');
    expect(body['playerName'], 'StapGraaf42');
    expect(body['isThirteenOrOlder'], true);
    expect(body.containsKey('parentEmail'), false);
    expect(sent!.headers.containsKey('Authorization'), false);
    expect(session.token, 'het-token');
  });

  test(
    'register stuurt het e-mailadres van de ouder bij jonger dan 13',
    () async {
      http.Request? sent;
      final AuthService service = serviceWith((request) async {
        sent = request;
        return http.Response(testSessionJson, 201);
      });

      await service.register(
        playerName: 'JongeStapper',
        email: 'jong@example.com',
        password: 'wandelen123',
        isThirteenOrOlder: false,
        parentEmail: 'ouder@example.com',
      );

      final Map<String, dynamic> body =
          json.decode(sent!.body) as Map<String, dynamic>;
      expect(body['parentEmail'], 'ouder@example.com');
    },
  );

  test('login met foute gegevens geeft de melding van de backend', () async {
    final AuthService service = serviceWith((request) async {
      return http.Response.bytes(
        utf8.encode(
          '{"status":401,"code":"INVALID_CREDENTIALS",'
          '"message":"E-mailadres of wachtwoord klopt niet"}',
        ),
        401,
      );
    });

    expect(
      () => service.login(email: 'stap@example.com', password: 'fout'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.code, 'code', 'INVALID_CREDENTIALS')
            .having(
              (e) => e.message,
              'message',
              'E-mailadres of wachtwoord klopt niet',
            ),
      ),
    );
  });

  test('een validatiefout wordt een zin zonder Engelse veldnaam', () async {
    final AuthService service = serviceWith((request) async {
      return http.Response(
        '{"status":400,"code":"VALIDATION_ERROR",'
        '"message":"password: moet 8 tot 72 tekens lang zijn"}',
        400,
      );
    });

    expect(
      () => service.login(email: 'stap@example.com', password: 'kort'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Het wachtwoord moet 8 tot 72 tekens lang zijn.',
        ),
      ),
    );
  });

  test('fetchMe stuurt het token mee in de Authorization-header', () async {
    http.Request? sent;
    final AuthService service = serviceWith((request) async {
      sent = request;
      return http.Response(testPlayerJson, 200);
    }, token: 'het-token');

    final Player player = await service.fetchMe();

    expect(sent!.url.toString(), 'http://test/players/me');
    expect(sent!.headers['Authorization'], 'Bearer het-token');
    expect(player.playerName, 'StapGraaf42');
  });

  test('updateMe stuurt enkel de velden die wijzigen', () async {
    http.Request? sent;
    final AuthService service = serviceWith((request) async {
      sent = request;
      return http.Response(testPlayerJson, 200);
    }, token: 'het-token');

    await service.updateMe(color: '#8A6A88');

    final Map<String, dynamic> body =
        json.decode(sent!.body) as Map<String, dynamic>;
    expect(sent!.method, 'PUT');
    expect(body, {'color': '#8A6A88'});
  });

  test(
    'deleteMe doet een DELETE en aanvaardt een leeg antwoord (204)',
    () async {
      http.Request? sent;
      final AuthService service = serviceWith((request) async {
        sent = request;
        return http.Response('', 204);
      }, token: 'het-token');

      await service.deleteMe();

      expect(sent!.method, 'DELETE');
      expect(sent!.url.toString(), 'http://test/players/me');
    },
  );

  test(
    'een 401 op een verzoek met token meldt dat de sessie voorbij is',
    () async {
      bool wasCalled = false;
      final AuthService service = serviceWith(
        (request) async =>
            http.Response('{"status":401,"code":"UNAUTHORIZED"}', 401),
        token: 'verlopen-token',
        onUnauthorized: () => wasCalled = true,
      );

      await expectLater(service.fetchMe, throwsA(isA<ApiException>()));
      expect(wasCalled, true);
    },
  );

  test('een 401 bij inloggen (zonder token) logt niemand uit', () async {
    bool wasCalled = false;
    final AuthService service = serviceWith(
      (request) async => http.Response('{"status":401}', 401),
      onUnauthorized: () => wasCalled = true,
    );

    await expectLater(
      () => service.login(email: 'a@b.be', password: 'fout'),
      throwsA(isA<ApiException>()),
    );
    expect(wasCalled, false);
  });
}
