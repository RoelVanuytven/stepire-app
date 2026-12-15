import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/pages/walks_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/viewmodels/game_events_view_model.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';
import 'package:stepire_app/widgets/walk_tile_widget.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  /// Laat timers en antwoorden van de nagemaakte backend afhandelen.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<GameEventsViewModel> openWalks(
    WidgetTester tester,
    FakeBackend backend, {
    FakeLocationService? location,
  }) async {
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();
    final GameEventsViewModel events = GameEventsViewModel();
    await tester.pumpWidget(
      testApp(
        viewModel: viewModel,
        child: GameEventsScopeWidget(
          events: events,
          child: WalksPage(locationService: location ?? FakeLocationService()),
        ),
      ),
    );
    await settle(tester);
    return events;
  }

  testWidgets('de lijst toont de eigen wandelingen met punten', (tester) async {
    await openWalks(tester, FakeBackend.happy());

    expect(find.widgetWithText(AppBar, 'Wandelingen'), findsOneWidget);
    expect(find.byType(WalkTileWidget), findsNWidgets(2));
    expect(find.text('Avondwandeling'), findsOneWidget);
    expect(find.text('184 p'), findsOneWidget);
    expect(find.byTooltip('Punten worden nog berekend'), findsOneWidget);
  });

  testWidgets('zoeken zonder resultaat geeft een melding', (tester) async {
    final FakeBackend backend = FakeBackend((request) async {
      final bool searching = request.url.queryParameters.containsKey('q');
      if (request.url.path == '/walks') {
        return utf8Response(searching ? '[]' : testWalksJson);
      }
      return utf8Response(testPlayerJson);
    });
    await openWalks(tester, backend);

    await tester.enterText(find.byType(TextField), 'bestaat niet');
    await settle(tester);

    expect(find.text('Niets gevonden'), findsOneWidget);
    expect(find.textContaining('bestaat niet'), findsWidgets);
  });

  testWidgets('sorteren op punten vraagt de lijst opnieuw op', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    await openWalks(tester, backend);

    await tester.tap(find.text('Meeste punten'));
    await settle(tester);

    expect(backend.requests.where((r) => r == 'GET /walks'), hasLength(2));
  });

  testWidgets('geen wandelingen: uitnodiging om te starten', (tester) async {
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path == '/walks') return utf8Response('[]');
      return utf8Response(testPlayerJson);
    });
    await openWalks(tester, backend);

    expect(find.text('Nog geen wandelingen'), findsOneWidget);
  });

  testWidgets('geen verbinding: melding met opnieuw proberen', (tester) async {
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path == '/walks') {
        throw http.ClientException('geen netwerk');
      }
      return utf8Response(testPlayerJson);
    });
    await openWalks(tester, backend);

    expect(find.text('Wandelingen niet geladen'), findsOneWidget);
    expect(find.text('Opnieuw proberen'), findsOneWidget);
  });

  testWidgets(
    'een wandeling opnemen: start, stoppen, resultaat, kaart ververst',
    (tester) async {
      final FakeBackend backend = FakeBackend.happy();
      final FakeLocationService location = FakeLocationService();
      final GameEventsViewModel events = await openWalks(
        tester,
        backend,
        location: location,
      );
      int walkSavedEvents = 0;
      events.addListener(() => walkSavedEvents++);

      await tester.tap(find.text('Wandeling starten'));
      await settle(tester);
      expect(find.widgetWithText(AppBar, 'Wandeling opnemen'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await settle(tester);
      final DateTime now = DateTime.now();
      location.emitTrackPoint(
        GpsPoint(lat: 51.17, lon: 5.170, time: now, accuracyMeters: 5),
      );
      location.emitTrackPoint(
        GpsPoint(lat: 51.17, lon: 5.171, time: now, accuracyMeters: 5),
      );
      await settle(tester);
      expect(find.text('Stoppen en bewaren'), findsOneWidget);

      await tester.tap(find.text('Stoppen en bewaren'));
      await settle(tester);

      expect(backend.requests, contains('POST /walks'));
      expect(find.widgetWithText(AppBar, 'Resultaat'), findsOneWidget);
      expect(find.text('+184 punten'), findsOneWidget);
      expect(find.text('Je veroverde 1 straat!'), findsOneWidget);
      expect(find.text('Veroverd! · 100% gewandeld'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Klaar'), 200);
      await tester.tap(find.text('Klaar'));
      await settle(tester);

      expect(find.widgetWithText(AppBar, 'Wandelingen'), findsOneWidget);
      expect(walkSavedEvents, 1);
    },
  );
}
