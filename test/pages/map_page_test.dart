import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/pages/map_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/game_map_widget.dart';
import 'package:stepire_app/widgets/location_permission_widget.dart';
import 'package:stepire_app/widgets/map_notice_widget.dart';
import 'package:stepire_app/widgets/municipality_picker_widget.dart';
import 'package:stepire_app/widgets/player_marker_widget.dart';
import 'package:stepire_app/widgets/recenter_button_widget.dart';
import 'package:stepire_app/widgets/treasure_marker_widget.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  const LatLng olmen = LatLng(51.172, 5.17);

  /// Opent het kaartscherm met een ingelogde speler.
  Future<void> openMap(
    WidgetTester tester,
    FakeBackend backend,
    FakeLocationService location,
  ) async {
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();
    await tester.pumpWidget(
      testApp(
        viewModel: viewModel,
        child: MapPage(locationService: location),
      ),
    );
    // Geen pumpAndSettle: de laadindicator blijft draaien.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('met toestemming: de kaart toont de speler en zijn straten', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend.happy();

    await openMap(tester, backend, FakeLocationService(position: olmen));

    expect(find.widgetWithText(AppBar, 'Kaart'), findsOneWidget);
    expect(find.byType(GameMapWidget), findsOneWidget);
    expect(find.byType(PlayerMarkerWidget), findsOneWidget);
    expect(find.byType(RecenterButtonWidget), findsOneWidget);
    expect(find.text('© OpenStreetMap-bijdragers'), findsOneWidget);
    expect(find.text('Start wandeling'), findsOneWidget);
    expect(backend.requests, contains('GET /weather/bonus'));
    expect(find.byType(TreasureMarkerWidget), findsOneWidget);
    expect(find.byTooltip('Meldingen, 1 ongelezen'), findsOneWidget);

    await tester.tap(find.byTooltip('Radar aan'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(backend.requests, contains('GET /weather/radar'));
    expect(
      find.text('© OpenStreetMap-bijdragers · Radar: LibreWXR'),
      findsOneWidget,
    );
    // De speler staat op de kaart: de knoppen naar een gemeente zijn niet nodig.
    expect(find.byType(MunicipalityPickerWidget), findsNothing);
    expect(backend.requests, contains('GET /map/municipalities'));
    expect(
      backend.requests.where((request) => request == 'GET /map/streets'),
      hasLength(25),
    );
  });

  testWidgets(
    'zonder toestemming: eerst uitleg, daarna de kaart zonder speler',
    (tester) async {
      final FakeBackend backend = FakeBackend.happy();
      final FakeLocationService location = FakeLocationService(
        access: LocationAccess.denied,
      );

      await openMap(tester, backend, location);

      expect(find.byType(LocationPermissionWidget), findsOneWidget);
      expect(find.byType(GameMapWidget), findsNothing);
      expect(backend.requests, isNot(contains('GET /map/streets')));

      await tester.tap(find.text('Verder zonder locatie'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(location.requestCount, 0);
      expect(find.byType(GameMapWidget), findsOneWidget);
      expect(find.byType(PlayerMarkerWidget), findsNothing);
      expect(find.byType(RecenterButtonWidget), findsNothing);
      // Zonder plaats kan de speler naar een gemeente springen.
      expect(find.widgetWithText(ActionChip, 'Balen'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Mol'), findsOneWidget);
    },
  );

  testWidgets('een tik op een gemeente laadt de straten daar', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    await openMap(
      tester,
      backend,
      FakeLocationService(access: LocationAccess.serviceOff),
    );
    final int before = backend.requests.length;

    await tester.tap(find.widgetWithText(ActionChip, 'Mol'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(backend.requests.length, greaterThan(before));
  });

  testWidgets('geen verbinding: foutmelding met opnieuw proberen', (
    tester,
  ) async {
    bool isOffline = true;
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path.startsWith('/map/') && isOffline) {
        throw http.ClientException('geen netwerk');
      }
      if (request.url.path == '/map/municipalities') {
        return utf8Response(testMunicipalitiesJson);
      }
      if (request.url.path == '/map/streets') {
        return utf8Response(testStreetsJson);
      }
      return utf8Response(testPlayerJson);
    });

    await openMap(tester, backend, FakeLocationService(position: olmen));

    expect(find.text('De kaart is niet bereikbaar'), findsOneWidget);
    expect(find.text('Geen verbinding met de server.'), findsOneWidget);

    isOffline = false;
    await tester.tap(find.text('Opnieuw proberen'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(GameMapWidget), findsOneWidget);
  });

  testWidgets('buiten het speelgebied: melding en knoppen naar een gemeente', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path == '/map/municipalities') {
        return utf8Response(testMunicipalitiesJson);
      }
      if (request.url.path == '/map/streets') {
        return utf8Response('[]');
      }
      return utf8Response(testPlayerJson);
    });

    await openMap(
      tester,
      backend,
      FakeLocationService(position: const LatLng(50.85, 4.35)),
    );

    expect(find.byType(MapNoticeWidget), findsOneWidget);
    expect(find.text('Hier liggen geen straten van het spel'), findsOneWidget);
    expect(find.textContaining('heel België'), findsOneWidget);
    expect(find.text('Zoek een gemeente'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Balen'), findsOneWidget);
  });

  testWidgets('de server laadt nog in: melding met opnieuw proberen', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path.startsWith('/map/')) {
        return utf8Response('[]');
      }
      return utf8Response(testPlayerJson);
    });

    await openMap(tester, backend, FakeLocationService(position: olmen));

    expect(find.text('De kaart wordt nog klaargezet'), findsOneWidget);
    expect(find.text('Opnieuw proberen'), findsOneWidget);
  });

  testWidgets('het belletje opent de meldingen en zet ze op gelezen', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend.happy();
    await openMap(tester, backend, FakeLocationService(position: olmen));

    await tester.tap(find.byTooltip('Meldingen, 1 ongelezen'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.widgetWithText(AppBar, 'Meldingen'), findsOneWidget);
    expect(
      find.text('Fien heeft de Kerkstraat veroverd. Pak ze terug!'),
      findsOneWidget,
    );
    expect(backend.requests, contains('POST /notifications/read'));
  });

  testWidgets('knop "Plan een lus" op de kaart opent de lusplanner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeBackend backend = FakeBackend.happy();
    await openMap(tester, backend, FakeLocationService(position: olmen));

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Plan een lus'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('4,1 km · ±640 punten'), findsOneWidget);
    expect(backend.requests, contains('GET /map/loops'));

    // Een lus gekozen: die staat op de kaart met haar eigen startknop, de
    // knop "Plan een lus" verdwijnt.
    await tester.tap(find.text('4,1 km · ±640 punten'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Lus van 4,1 km · ±640 punten'), findsOneWidget);
    expect(
      find.widgetWithText(FloatingActionButton, 'Plan een lus'),
      findsNothing,
    );
  });

  testWidgets('op een smalle gsm passen de balk en de lusplanner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openMap(
      tester,
      FakeBackend.happy(),
      FakeLocationService(position: olmen),
    );

    expect(find.byTooltip('Radar aan'), findsOneWidget);
    final Object? barError = tester.takeException();
    expect(barError, isNull, reason: 'balk: $barError');
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Plan een lus'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Zoek lussen'), findsOneWidget);
    final Object? error = tester.takeException();
    expect(error, isNull, reason: error.toString());
  });

  testWidgets('lusplanner: zelf km typen en zoeken op een puntendoel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeBackend backend = FakeBackend.happy();
    await openMap(tester, backend, FakeLocationService(position: olmen));
    Future<void> settle() async {
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Plan een lus'));
    await settle();
    expect(find.textContaining('Een wandeling die terugkomt'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '3,7');
    await tester.tap(find.widgetWithText(FilledButton, 'Zoek lussen'));
    await settle();
    expect(find.text('4,1 km · ±640 punten'), findsOneWidget);

    await tester.tap(find.text('Punten'));
    await settle();
    expect(find.text('500 punten'), findsOneWidget);
    // 410 punten haalt het doel van 500 niet.
    expect(find.text('3,8 km · ±410 punten · 90 te weinig'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5000');
    await tester.tap(find.widgetWithText(FilledButton, 'Zoek lussen'));
    await settle();
    expect(find.text('Kies tussen 10 en 3000 punten.'), findsOneWidget);
  });

  testWidgets('lusplanner: lus kiezen en starten met de lus op de kaart', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeBackend backend = FakeBackend.happy();
    await openMap(tester, backend, FakeLocationService(position: olmen));

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Plan een lus'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Plan een lus'), findsWidgets);
    expect(find.text('4,1 km · ±640 punten'), findsOneWidget);

    await tester.tap(find.text('4,1 km · ±640 punten'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Lus van 4,1 km · ±640 punten'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.widgetWithText(AppBar, 'Wandeling opnemen'), findsOneWidget);
    expect(find.text('Geplande lus'), findsOneWidget);
    expect(backend.requests, contains('GET /map/loops'));
  });
}
