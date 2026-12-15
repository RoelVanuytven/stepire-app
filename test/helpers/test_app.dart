import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/auth_service.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';

import 'in_memory_token_storage.dart';
import 'test_data.dart';

/// Een nagemaakte backend voor schermtests: onthoudt elk verzoek in
/// [requests] en antwoordt met wat [handler] teruggeeft.
class FakeBackend {
  FakeBackend(this.handler);

  /// Standaardgedrag: inloggen/registreren lukt, het profiel bestaat.
  factory FakeBackend.happy() {
    return FakeBackend((request) async {
      if (request.method == 'DELETE') return http.Response('', 204);
      if (request.url.path.startsWith('/auth/')) {
        return http.Response(testSessionJson, 200);
      }
      if (request.url.path == '/map/municipalities') {
        return utf8Response(testMunicipalitiesJson);
      }
      if (request.url.path == '/map/streets') {
        return utf8Response(testStreetsJson);
      }
      if (request.url.path == '/map/loops') {
        return utf8Response(testLoopsJson);
      }
      if (request.url.path == '/walks') {
        return request.method == 'POST'
            ? utf8Response(testWalkJson, 201)
            : utf8Response(testWalksJson);
      }
      if (request.url.path.startsWith('/walks/')) {
        return utf8Response(testWalkJson);
      }
      if (request.url.path.startsWith('/rankings/')) {
        return utf8Response(testRankingJson);
      }
      if (request.url.path == '/groups/rankings') {
        return utf8Response(testClubRankingJson);
      }
      if (request.url.path.startsWith('/group-walks/') ||
          request.url.path.endsWith('/walks') &&
              request.url.path.startsWith('/groups/')) {
        return request.url.path.endsWith('/ping') ||
                request.url.path.endsWith('/end')
            ? http.Response('', 204)
            : utf8Response(testGroupWalkJson);
      }
      if (request.url.path == '/groups') {
        return request.method == 'POST'
            ? utf8Response(testOwnGroupJson, 201)
            : utf8Response(testGroupsJson);
      }
      if (request.url.path.startsWith('/groups/')) {
        return utf8Response(testGroupJson);
      }
      if (request.url.path == '/badges') {
        return utf8Response(testBadgesJson);
      }
      if (request.url.path == '/weather/radar') {
        return utf8Response(testRadarJson);
      }
      if (request.url.path == '/notifications') {
        return utf8Response(testNotificationsJson);
      }
      if (request.url.path == '/notifications/read') {
        return http.Response('', 204);
      }
      if (request.url.path == '/treasure') {
        return utf8Response(testTreasureJson);
      }
      return http.Response(testPlayerJson, 200);
    });
  }

  final MockClientHandler handler;

  /// Alle verzoeken die de app deed, als `METHODE /pad`.
  final List<String> requests = [];

  /// Opslag in het geheugen die het viewmodel gebruikt.
  final InMemoryTokenStorage storage = InMemoryTokenStorage();

  /// Maakt een viewmodel dat met deze nagemaakte backend praat.
  AuthViewModel createViewModel() {
    final ApiClient apiClient = ApiClient(
      httpClient: MockClient((request) {
        requests.add('${request.method} ${request.url.path}');
        return handler(request);
      }),
      baseUrl: 'http://test',
      tokenProvider: storage.readToken,
    );
    final AuthViewModel viewModel = AuthViewModel(
      authService: AuthService(apiClient: apiClient),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    apiClient.onUnauthorized = viewModel.handleUnauthorized;
    return viewModel;
  }
}

/// Een geslaagd JSON-antwoord. Met de juiste header, zodat letters met
/// accenten correct aankomen.
http.Response utf8Response(
  String body, [
  int status = 200,
  Map<String, String> headers = const {},
]) {
  return http.Response(
    body,
    status,
    headers: {'content-type': 'application/json; charset=utf-8', ...headers},
  );
}

/// Zet [child] in een app met het Stepire-thema en het [viewModel] erboven,
/// zoals in de echte app.
Widget testApp({required AuthViewModel viewModel, required Widget child}) {
  return AuthScopeWidget(
    viewModel: viewModel,
    child: MaterialApp(theme: AppTheme.light(), home: child),
  );
}
