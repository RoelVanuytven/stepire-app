import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/street_story_page.dart';
import 'package:stepire_app/services/link_service.dart';
import 'package:stepire_app/services/story_service.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<FakeBackend> open(
    WidgetTester tester,
    String storyJson, {
    List<Uri>? opened,
    int suggestStatus = 201,
    int storyStatus = 200,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeBackend backend = FakeBackend((request) async {
      if (request.url.path.endsWith('/story')) {
        return utf8Response(storyJson, storyStatus);
      }
      if (request.url.path.endsWith('/story-suggestions')) {
        return suggestStatus == 201
            ? utf8Response('{"suggestionId":1,"status":"PENDING"}', 201)
            : utf8Response(
                '{"status":409,"code":"SUGGESTION_EXISTS",'
                '"message":"Je hebt al een voorstel voor deze straat"}',
                409,
              );
      }
      return http.Response(testPlayerJson, 200);
    });
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();
    await tester.pumpWidget(
      testApp(
        viewModel: viewModel,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StreetStoryPage(
                      storyService: StoryService(
                        apiClient: viewModel.apiClient,
                      ),
                      streetId: 'balen-olmen-kerkstraat',
                      streetName: 'Kerkstraat',
                      linkService: LinkService(
                        open: (uri) async {
                          opened?.add(uri);
                          return true;
                        },
                      ),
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

  testWidgets('geopend: tekst, jarige dag, jubileum en Wikipedia', (
    tester,
  ) async {
    final List<Uri> opened = [];
    final FakeBackend backend = await open(
      tester,
      testStoryUnlockedJson,
      opened: opened,
    );

    expect(
      backend.requests,
      contains('GET /map/streets/balen-olmen-kerkstraat/story'),
    );
    expect(find.text('Pieter Coutereel'), findsOneWidget);
    expect(find.text('Pieter Coutereel was een dichter.'), findsOneWidget);
    expect(find.text('geboren op 15 december 1826'), findsOneWidget);
    expect(find.text('Jubileum vandaag: x5'), findsOneWidget);

    await tester.tap(find.text('Lees meer op Wikipedia'));
    await settle(tester);
    expect(opened.single.host, 'nl.wikipedia.org');
  });

  testWidgets('op slot: wandel de straat eerst', (tester) async {
    await open(tester, testStoryLockedJson);

    expect(find.text('Genoemd naar Pieter Coutereel'), findsOneWidget);
    expect(find.textContaining('om haar verhaal te lezen'), findsOneWidget);
    expect(find.text('Lees meer op Wikipedia'), findsNothing);
  });

  testWidgets('geen verhaal: MapComplete openen', (tester) async {
    final List<Uri> opened = [];
    await open(tester, testStoryNoneJson, opened: opened);

    expect(find.text('Nog geen verhaal voor de Kerkstraat.'), findsOneWidget);
    await tester.tap(find.text('Aanvullen op MapComplete'));
    await settle(tester);

    expect(opened.single.host, 'mapcomplete.org');
    expect(opened.single.path, '/etymology');
  });

  testWidgets('voorstel: controle van de velden, versturen en bedankt', (
    tester,
  ) async {
    final FakeBackend backend = await open(tester, testStoryNoneJson);
    await tester.tap(find.text('Stel het voor'));
    await settle(tester);

    await tester.tap(find.text('Voorstel versturen'));
    await settle(tester);
    expect(
      find.text('Vul in naar wie of wat de straat genoemd is'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Pastoor Peeters');
    await tester.enterText(find.byType(TextFormField).at(1), 'X12');
    await tester.tap(find.text('Voorstel versturen'));
    await settle(tester);
    expect(find.textContaining('begint met Q'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'Q42');
    await tester.tap(find.text('Voorstel versturen'));
    await settle(tester);

    expect(
      backend.requests,
      contains('POST /map/streets/balen-olmen-kerkstraat/story-suggestions'),
    );
    expect(
      find.text('Bedankt! Een beheerder bekijkt je voorstel.'),
      findsOneWidget,
    );
  });

  testWidgets('voorstel dat al bestaat: melding van de server', (tester) async {
    await open(tester, testStoryNoneJson, suggestStatus: 409);
    await tester.tap(find.text('Stel het voor'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Pastoor Peeters');
    await tester.tap(find.text('Voorstel versturen'));
    await settle(tester);

    expect(
      find.text('Je hebt al een voorstel voor deze straat'),
      findsOneWidget,
    );
    expect(find.text('Verhaal voorstellen'), findsOneWidget);
  });

  testWidgets('fout bij laden: opnieuw proberen', (tester) async {
    await open(
      tester,
      '{"status":503,"code":"MAP_UNAVAILABLE","message":"Even geen kaart"}',
      storyStatus: 503,
    );

    expect(find.text('Straatverhaal niet geladen'), findsOneWidget);
    expect(find.text('Opnieuw proberen'), findsOneWidget);
  });
}
