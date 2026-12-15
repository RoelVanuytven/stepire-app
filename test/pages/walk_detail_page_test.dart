import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/walk_detail_page.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<FakeBackend> openDetail(WidgetTester tester) async {
    // Een hoog scherm, zodat de hele lijst met straten zichtbaar is.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final List<String> walkCalls = [];
    late final FakeBackend backend;
    backend = FakeBackend((request) async {
      if (request.url.path.startsWith('/walks/')) {
        walkCalls.add(request.method);
        if (request.method == 'DELETE') return http.Response('', 204);
        if (request.method == 'PUT') {
          return utf8Response(
            testWalkJson.replaceFirst('Avondwandeling', 'Langs de Nete'),
          );
        }
        return utf8Response(testWalkJson);
      }
      return utf8Response(testPlayerJson);
    });
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();
    final ApiClient apiClient = viewModel.apiClient;
    await tester.pumpWidget(
      testApp(
        viewModel: viewModel,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<bool>(
                    builder: (_) => WalkDetailPage(
                      walkId: 'w1',
                      walkService: WalkService(apiClient: apiClient),
                    ),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    return backend;
  }

  testWidgets('toont spoor, cijfers, notitie en straten', (tester) async {
    await openDetail(tester);

    expect(find.widgetWithText(AppBar, 'Avondwandeling'), findsOneWidget);
    expect(find.text('2,3 km'), findsOneWidget);
    expect(find.text('42 min'), findsOneWidget);
    expect(find.text('184'), findsWidgets);
    expect(find.text('Zo verdiende je je punten'), findsOneWidget);
    expect(find.text('Mooi weer'), findsOneWidget);
    expect(find.text('Kerkstraat'), findsOneWidget);
    expect(find.text('Molenweg'), findsOneWidget);
  });

  testWidgets('aanpassen: lege naam wordt geweigerd, een nieuwe naam bewaard', (
    tester,
  ) async {
    final FakeBackend backend = await openDetail(tester);

    await tester.tap(find.byTooltip('Aanpassen'));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Naam'), ' ');
    await tester.tap(find.text('Bewaren'));
    await settle(tester);
    expect(find.text('Geef de wandeling een naam'), findsOneWidget);
    expect(backend.requests, isNot(contains('PUT /walks/w1')));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Naam'),
      'Langs de Nete',
    );
    await tester.tap(find.text('Bewaren'));
    await settle(tester);

    expect(backend.requests, contains('PUT /walks/w1'));
    expect(find.widgetWithText(AppBar, 'Langs de Nete'), findsOneWidget);
  });

  testWidgets('verwijderen vraagt eerst bevestiging', (tester) async {
    final FakeBackend backend = await openDetail(tester);

    await tester.tap(find.byTooltip('Verwijderen'));
    await settle(tester);
    expect(find.text('Wandeling verwijderen?'), findsOneWidget);
    await tester.tap(find.text('Annuleren'));
    await settle(tester);
    expect(backend.requests, isNot(contains('DELETE /walks/w1')));

    await tester.tap(find.byTooltip('Verwijderen'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Verwijderen'));
    await settle(tester);

    expect(backend.requests, contains('DELETE /walks/w1'));
    expect(find.text('Open'), findsOneWidget);
  });
}
