import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/auth_service.dart';
import 'package:stepire_app/viewmodels/auth_status.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

import '../helpers/in_memory_token_storage.dart';
import '../helpers/test_data.dart';

/// Maakt een viewmodel met opslag in het geheugen en een nagemaakte backend.
AuthViewModel viewModelWith(
  MockClientHandler handler,
  InMemoryTokenStorage storage,
) {
  final ApiClient apiClient = ApiClient(
    httpClient: MockClient(handler),
    baseUrl: 'http://test',
    tokenProvider: storage.readToken,
  );
  final AuthViewModel viewModel = AuthViewModel(
    authService: AuthService(apiClient: apiClient),
    tokenStorage: storage,
  );
  apiClient.onUnauthorized = viewModel.handleUnauthorized;
  return viewModel;
}

void main() {
  test('zonder bewaard token is de speler uitgelogd', () async {
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response('', 500),
      InMemoryTokenStorage(),
    );

    await viewModel.restoreSession();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(viewModel.player, isNull);
  });

  test('met een geldig bewaard token is de speler meteen ingelogd', () async {
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response(testPlayerJson, 200),
      InMemoryTokenStorage(token: 'het-token'),
    );

    await viewModel.restoreSession();

    expect(viewModel.status, AuthStatus.signedIn);
    expect(viewModel.player!.playerName, 'StapGraaf42');
  });

  test(
    'een onbegrijpelijk profiel laat de app niet hangen op het startscherm',
    () async {
      final AuthViewModel viewModel = viewModelWith(
        // Geldige JSON, maar geen profiel: de app kan er geen speler van maken.
        (request) async => http.Response('{"iets":"anders"}', 200),
        InMemoryTokenStorage(token: 'het-token'),
      );

      await viewModel.restoreSession();

      expect(viewModel.status, AuthStatus.signedOut);
    },
  );

  test('een geweigerd token (401) wist de opslag en logt uit', () async {
    final InMemoryTokenStorage storage = InMemoryTokenStorage(
      token: 'verlopen-token',
      player: testPlayer,
    );
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response('{"status":401}', 401),
      storage,
    );

    await viewModel.restoreSession();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(storage.token, isNull);
  });

  test(
    'zonder netwerk blijft de speler ingelogd met het bewaarde profiel',
    () async {
      final AuthViewModel viewModel = viewModelWith(
        (request) async => throw http.ClientException('geen netwerk'),
        InMemoryTokenStorage(token: 'het-token', player: testPlayer),
      );

      await viewModel.restoreSession();

      expect(viewModel.status, AuthStatus.signedIn);
      expect(viewModel.player!.playerName, 'StapGraaf42');
    },
  );

  test('login bewaart het token en meldt de wijziging', () async {
    final InMemoryTokenStorage storage = InMemoryTokenStorage();
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response(testSessionJson, 200),
      storage,
    );
    int notifications = 0;
    viewModel.addListener(() => notifications++);

    await viewModel.login(email: 'stap@example.com', password: 'wandelen123');

    expect(viewModel.status, AuthStatus.signedIn);
    expect(storage.token, 'het-token');
    expect(notifications, 1);
  });

  test(
    'een mislukte login laat de speler uitgelogd en geeft de fout door',
    () async {
      final InMemoryTokenStorage storage = InMemoryTokenStorage();
      final AuthViewModel viewModel = viewModelWith(
        (request) async =>
            http.Response('{"status":401,"message":"Fout"}', 401),
        storage,
      );

      await expectLater(
        () => viewModel.login(email: 'stap@example.com', password: 'fout'),
        throwsA(isA<ApiException>()),
      );
      expect(viewModel.status, AuthStatus.unknown);
      expect(storage.token, isNull);
    },
  );

  test('updateProfile bewaart het nieuwe profiel', () async {
    final InMemoryTokenStorage storage = InMemoryTokenStorage(
      token: 'het-token',
      player: testPlayer,
    );
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response(
        testPlayerJson.replaceFirst('StapGraaf42', 'NieuweNaam'),
        200,
      ),
      storage,
    );

    await viewModel.updateProfile(playerName: 'NieuweNaam');

    expect(viewModel.player!.playerName, 'NieuweNaam');
    expect(storage.player!.playerName, 'NieuweNaam');
  });

  test('logout wist het token', () async {
    final InMemoryTokenStorage storage = InMemoryTokenStorage(
      token: 'het-token',
      player: testPlayer,
    );
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response(testPlayerJson, 200),
      storage,
    );
    await viewModel.restoreSession();

    await viewModel.logout();

    expect(viewModel.status, AuthStatus.signedOut);
    expect(storage.token, isNull);
    expect(storage.player, isNull);
  });

  test('logout meldt eerst de gsm af, met het token nog geldig', () async {
    final InMemoryTokenStorage storage = InMemoryTokenStorage(
      token: 'het-token',
      player: testPlayer,
    );
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response(testPlayerJson, 200),
      storage,
    );
    await viewModel.restoreSession();
    final List<String?> tokens = [];
    viewModel.beforeLogout = () async => tokens.add(storage.token);

    await viewModel.logout();
    await viewModel.logout();

    expect(tokens, ['het-token']);
    expect(storage.token, isNull);
  });

  test('een geweigerd token logt uit zonder de gsm af te melden', () async {
    final InMemoryTokenStorage storage = InMemoryTokenStorage(
      token: 'het-token',
      player: testPlayer,
    );
    final AuthViewModel viewModel = viewModelWith(
      (request) async => http.Response(testPlayerJson, 200),
      storage,
    );
    await viewModel.restoreSession();
    int calls = 0;
    viewModel.beforeLogout = () async => calls++;

    viewModel.handleUnauthorized();
    await pumpEventQueue();

    expect(calls, 0);
    expect(viewModel.status, AuthStatus.signedOut);
  });

  test('deleteAccount verwijdert op de backend en logt uit', () async {
    final List<String> calls = [];
    final InMemoryTokenStorage storage = InMemoryTokenStorage(
      token: 'het-token',
      player: testPlayer,
    );
    final AuthViewModel viewModel = viewModelWith((request) async {
      calls.add('${request.method} ${request.url.path}');
      return request.method == 'DELETE'
          ? http.Response('', 204)
          : http.Response(testPlayerJson, 200);
    }, storage);
    await viewModel.restoreSession();

    await viewModel.deleteAccount();

    expect(calls, contains('DELETE /players/me'));
    expect(viewModel.status, AuthStatus.signedOut);
    expect(storage.token, isNull);
  });
}
