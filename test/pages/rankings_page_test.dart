import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/rankings_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/my_rank_bar_widget.dart';
import 'package:stepire_app/widgets/ranking_scope_bar_widget.dart';
import 'package:stepire_app/widgets/ranking_podium_widget.dart';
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
    // Een hoog scherm zoals een gsm: filters, podium en lijst passen erop.
    tester.view.physicalSize = const Size(800, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
    await tester.tap(find.byType(RankingScopeBarWidget));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Gemeente'));
    await settle(tester);
    await tester.tap(find.text('Klaar'));
    await settle(tester);

    expect(backend.requests, contains('GET /rankings/municipality/balen'));
    expect(find.text('Gemeente'), findsOneWidget);
  });

  testWidgets('één rij filters, eigen plaats onderaan, zoeken in de balk', (
    tester,
  ) async {
    final FakeBackend backend = await openRankings(tester, FakeBackend.happy());

    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(MyRankBarWidget), findsOneWidget);
    expect(find.textContaining('Jouw plaats'), findsOneWidget);

    final int before = backend.requests.length;
    await tester.tap(find.byTooltip('Zoeken op spelersnaam'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'fie');
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(backend.requests.length, greaterThan(before));

    await tester.tap(find.byTooltip('Zoeken sluiten'));
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Rankings'), findsOneWidget);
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

  testWidgets('de top 3 staat op een podium', (tester) async {
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path.startsWith('/rankings/')) {
        return utf8Response(
          '[{"rank":1,"playerName":"Fien","color":"#D9A441",'
          '"empireMeters":4100,"points":980,"title":"Baron","isMe":false},'
          '{"rank":2,"playerName":"StapGraaf42","color":"#C4552D",'
          '"empireMeters":3600,"points":870,"title":null,"isMe":true},'
          '{"rank":3,"playerName":"Tuur","color":"#5B6C9E",'
          '"empireMeters":900,"points":310,"title":null,"isMe":false},'
          '{"rank":4,"playerName":"Mieke_W","color":"#8A6A88",'
          '"empireMeters":400,"points":120,"title":null,"isMe":false}]',
        );
      }
      return FakeBackend.happy().handler(request);
    });
    await openRankings(tester, backend);

    expect(find.byType(RankingPodiumWidget), findsOneWidget);
    expect(find.text('Fien'), findsOneWidget);
    expect(find.text('StapGraaf42 (jij)'), findsOneWidget);
    // Op rijk staat het rijk onder de naam, de punten kleiner eronder.
    expect(find.text('4,1 km rijk'), findsOneWidget);
    expect(find.text('980 punten'), findsOneWidget);
    expect(find.text('400 m rijk · 120 punten'), findsOneWidget);
    expect(find.byType(RankingTileWidget), findsOneWidget);
    expect(find.text('Mieke_W'), findsOneWidget);
  });

  testWidgets('tab Verenigingen: maandscore en kaartstand', (tester) async {
    final FakeBackend backend = await openRankings(tester, FakeBackend.happy());

    await tester.tap(find.text('Verenigingen'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Wandelclub De Wezelaars (jouw club)'), findsOneWidget);
    expect(find.text('Joggers van Balen'), findsOneWidget);

    await tester.tap(find.text('Kaartstand'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      backend.requests.where((r) => r == 'GET /groups/rankings'),
      hasLength(2),
    );
  });

  testWidgets('provincie en land: rankings op het hoogste niveau', (
    tester,
  ) async {
    final FakeBackend backend = await openRankings(tester, FakeBackend.happy());

    await tester.tap(find.byType(RankingScopeBarWidget));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Land'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Heel België'), findsOneWidget);
    expect(backend.requests, contains('GET /rankings/country/be'));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Provincie'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(backend.requests, contains('GET /rankings/province/antwerpen'));
  });

  testWidgets('lang drukken op een speler: naam melden', (tester) async {
    final FakeBackend backend = await openRankings(tester, FakeBackend.happy());

    await tester.longPress(find.text('StapGraaf42'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Naam melden?'), findsOneWidget);
    await tester.tap(find.text('Melden'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(backend.requests, contains('POST /players/report'));
    expect(
      find.text('Bedankt, we bekijken de naam StapGraaf42.'),
      findsOneWidget,
    );
  });
}
