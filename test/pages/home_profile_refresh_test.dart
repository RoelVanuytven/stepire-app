import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/home_page.dart';
import 'package:stepire_app/pages/map_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

/// Bug uit fase 6: Profiel toonde na het inloggen en na een wandeling 0 km
/// en 0 punten tot je het scherm ververste. Het profiel moet opnieuw laden
/// bij het openen van het tabblad en na een bewaarde wandeling.
void main() {
  /// Profiel zoals de server het nu kent; de test past de punten aan.
  int serverPoints = 0;

  String playerJson() => testPlayerJson
      .replaceFirst(
        '"empireMeters":12400',
        '"empireMeters":${serverPoints * 10}',
      )
      .replaceFirst('"points":3210', '"points":$serverPoints');

  FakeBackend backendWithLivePlayer() {
    final FakeBackend happy = FakeBackend.happy();
    return FakeBackend((request) async {
      if (request.url.path == '/players/me') {
        return http.Response(playerJson(), 200);
      }
      if (request.url.path == '/auth/login') {
        return http.Response(
          '{"token":"het-token","player":${playerJson()}}',
          200,
        );
      }
      return happy.handler(request);
    });
  }

  int profileCalls(FakeBackend backend) =>
      backend.requests.where((r) => r == 'GET /players/me').length;

  setUp(() {
    serverPoints = 0;
  });

  testWidgets('na inloggen toont Profiel de punten van de server', (
    tester,
  ) async {
    final FakeBackend backend = backendWithLivePlayer();
    final AuthViewModel viewModel = backend.createViewModel();
    serverPoints = 0;
    await viewModel.login(email: 'stap@example.com', password: 'geheim123');

    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const HomePage()),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Intussen gewandeld (bv. punten nog verwerkt op de server).
    serverPoints = 80;
    await tester.tap(find.text('Profiel').last);
    await tester.pump(const Duration(milliseconds: 100));

    expect(viewModel.player!.points, 80);
    expect(find.text('80').hitTestable(), findsOneWidget);
    expect(find.text('0,8 km').hitTestable(), findsOneWidget);
  });

  testWidgets('openen van het tabblad Profiel laadt het profiel opnieuw', (
    tester,
  ) async {
    final FakeBackend backend = backendWithLivePlayer();
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();

    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const HomePage()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final int before = profileCalls(backend);

    await tester.tap(find.text('Profiel').last);
    await tester.pump(const Duration(milliseconds: 100));

    expect(profileCalls(backend), before + 1);
  });

  testWidgets('na een bewaarde wandeling laadt het profiel opnieuw', (
    tester,
  ) async {
    final FakeBackend backend = backendWithLivePlayer();
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();

    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const HomePage()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(viewModel.player!.points, 0);

    // De wandeling is bewaard en gescoord: de server kent nu 120 punten.
    serverPoints = 120;
    final BuildContext context = tester.element(find.byType(MapPage));
    GameEventsScopeWidget.maybeOf(context)!.notifyWalkSaved();
    await tester.pump(const Duration(milliseconds: 100));

    // Zonder het tabblad te openen of te verversen staat de nieuwe stand er.
    expect(viewModel.player!.points, 120);
  });
}
