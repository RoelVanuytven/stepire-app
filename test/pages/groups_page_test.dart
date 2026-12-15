import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/groups_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/group_tile_widget.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  /// Laat timers, animaties en antwoorden van de nagemaakte backend afhandelen.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openGroups(WidgetTester tester, FakeBackend backend) async {
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const GroupsPage()),
    );
    await settle(tester);
  }

  testWidgets('de lijst toont groepen met eigenaar en aantal leden', (
    tester,
  ) async {
    await openGroups(tester, FakeBackend.happy());

    expect(find.widgetWithText(AppBar, 'Groepen'), findsOneWidget);
    expect(find.byType(GroupTileWidget), findsOneWidget);
    expect(find.text('van StapGraaf42 · 12 leden'), findsOneWidget);
  });

  testWidgets('openen en aansluiten', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    await openGroups(tester, backend);

    await tester.tap(find.text('Chiro zondag'));
    await settle(tester);
    expect(find.text('Leden'), findsOneWidget);
    expect(find.text('Wandelaar'), findsOneWidget);

    await tester.tap(find.text('Aansluiten'));
    await settle(tester);

    expect(backend.requests, contains('POST /groups/g1/join'));
  });

  testWidgets('een groep maken met validatie', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    await openGroups(tester, backend);

    await tester.tap(find.text('Groep maken'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Groep maken'));
    await settle(tester);
    expect(find.text('Geef de groep een naam'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Mijn ploeg');
    await tester.tap(find.widgetWithText(FilledButton, 'Groep maken'));
    await settle(tester);

    expect(backend.requests, contains('POST /groups'));
  });

  testWidgets('de eigenaar verwijdert na bevestiging', (tester) async {
    final FakeBackend backend = FakeBackend((request) async {
      if (request.method == 'DELETE') return http.Response('', 204);
      if (request.url.path == '/groups') return utf8Response(testGroupsJson);
      if (request.url.path.startsWith('/groups/')) {
        return utf8Response(testOwnGroupJson);
      }
      return http.Response(testPlayerJson, 200);
    });
    await openGroups(tester, backend);
    await tester.tap(find.text('Chiro zondag'));
    await settle(tester);

    await tester.tap(find.byTooltip('Verwijderen'));
    await settle(tester);
    expect(find.text('Groep verwijderen?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Verwijderen'));
    await settle(tester);

    expect(backend.requests, contains('DELETE /groups/g1'));
    expect(find.text('Groep verwijderd'), findsOneWidget);
  });

  testWidgets('niets gevonden bij zoeken', (tester) async {
    await openGroups(
      tester,
      FakeBackend((request) async {
        final bool searching = request.url.queryParameters.containsKey('q');
        if (request.url.path == '/groups') {
          return utf8Response(searching ? '[]' : testGroupsJson);
        }
        return http.Response(testPlayerJson, 200);
      }),
    );

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);

    expect(find.text('Niets gevonden'), findsOneWidget);
  });

  testWidgets('fout bij laden toont opnieuw proberen', (tester) async {
    await openGroups(
      tester,
      FakeBackend(
        (_) async => http.Response(
          '{"status":503,"code":"X","message":"Server weg"}',
          503,
        ),
      ),
    );

    expect(find.text('Groepen niet geladen'), findsOneWidget);
  });

  testWidgets('Ik wandel mee: code typen en de groepswandeling zien', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeBackend backend = FakeBackend.happy();
    await openGroups(tester, backend);

    await tester.tap(find.text('Ik wandel mee'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'abc');
    await tester.tap(find.text('Meedoen'));
    await settle(tester);
    expect(find.text('Een code heeft 6 letters of cijfers.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'k7q2mx');
    await tester.tap(find.text('Meedoen'));
    await settle(tester);

    expect(backend.requests, contains('POST /group-walks/join'));
    expect(
      find.widgetWithText(AppBar, 'Wandelclub De Wezelaars'),
      findsOneWidget,
    );
    expect(find.text('K7Q2MX'), findsOneWidget);
    expect(find.text('Fien'), findsOneWidget);
    expect(find.text('nog niet aanwezig'), findsOneWidget);
    expect(find.text('Start mijn wandeling'), findsOneWidget);
    expect(find.text('Groepswandeling afsluiten'), findsOneWidget);
  });

  testWidgets('een lid start een groepswandeling vanuit de groep', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path.startsWith('/groups/') &&
          !request.url.path.endsWith('/walks')) {
        return utf8Response(
          testGroupJson.replaceFirst('"isMember":false', '"isMember":true'),
        );
      }
      return FakeBackend.happy().handler(request);
    });
    await openGroups(tester, backend);

    await tester.tap(find.text('Chiro zondag'));
    await settle(tester);
    await tester.tap(find.text('Start groepswandeling'));
    await settle(tester);

    expect(backend.requests, contains('POST /groups/g1/walks'));
    expect(find.text('K7Q2MX'), findsOneWidget);
  });
}
