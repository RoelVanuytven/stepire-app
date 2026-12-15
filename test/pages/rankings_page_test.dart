import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/pages/rankings_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/ranking_tile_widget.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  /// Laat timers en antwoorden van de nagemaakte backend afhandelen.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<FakeBackend> openRankings(
    WidgetTester tester,
    FakeBackend backend,
  ) async {
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const RankingsPage()),
    );
    await settle(tester);
    return backend;
  }

  testWidgets('toont de ranking met titel en de eigen lijn', (tester) async {
    final FakeBackend backend = await openRankings(tester, FakeBackend.happy());

    expect(find.widgetWithText(AppBar, 'Rankings'), findsOneWidget);
    expect(find.byType(RankingTileWidget), findsNWidgets(2));
    expect(find.text('Baron'), findsOneWidget);
    expect(find.text('Wandelaar (jij)'), findsOneWidget);
    expect(backend.requests, contains('GET /rankings/district/balen-balen'));
  });

  testWidgets('sorteren op punten en ander niveau laden opnieuw', (
    tester,
  ) async {
    final FakeBackend backend = await openRankings(tester, FakeBackend.happy());

    await tester.tap(find.text('Punten'));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<RankingLevel>),
        matching: find.text('Gemeente'),
      ),
    );
    await settle(tester);

    expect(backend.requests, contains('GET /rankings/municipality/balen'));
  });

  testWidgets('niveau straat zonder straat legt uit hoe je kiest', (
    tester,
  ) async {
    await openRankings(tester, FakeBackend.happy());

    await tester.tap(find.text('Straat'));
    await settle(tester);

    expect(find.text('Kies een straat'), findsOneWidget);
  });

  testWidgets('lege ranking geeft een melding', (tester) async {
    await openRankings(
      tester,
      FakeBackend((request) async {
        if (request.url.path == '/map/municipalities') {
          return utf8Response(testMunicipalitiesJson);
        }
        if (request.url.path.startsWith('/rankings/')) {
          return utf8Response('[]');
        }
        return http.Response(testPlayerJson, 200);
      }),
    );

    expect(find.text('Nog niemand in deze ranking'), findsOneWidget);
  });

  testWidgets('fout bij laden toont opnieuw proberen', (tester) async {
    await openRankings(
      tester,
      FakeBackend((request) async {
        if (request.url.path.startsWith('/rankings/') ||
            request.url.path == '/map/municipalities') {
          return http.Response(
            '{"status":503,"code":"X","message":"Server weg"}',
            503,
          );
        }
        return http.Response(testPlayerJson, 200);
      }),
    );

    expect(find.text('Ranking niet geladen'), findsOneWidget);
    expect(find.text('Opnieuw proberen'), findsOneWidget);
  });
}
