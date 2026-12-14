import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/register_page.dart';
import 'package:stepire_app/viewmodels/auth_status.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

import '../helpers/test_app.dart';

/// Vult de vier vaste velden van het registratieformulier in.
Future<void> fillForm(
  WidgetTester tester, {
  String name = 'StapGraaf42',
  String email = 'stap@example.com',
  String password = 'wandelen123',
  String? repeat,
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), name);
  await tester.enterText(find.byType(TextFormField).at(1), email);
  await tester.enterText(find.byType(TextFormField).at(2), password);
  await tester.enterText(find.byType(TextFormField).at(3), repeat ?? password);
}

Future<void> submit(WidgetTester tester) async {
  final Finder button = find.widgetWithText(FilledButton, 'Account aanmaken');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ongeldige invoer: meldingen bij de velden en geen verzoek', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend.happy();
    await tester.pumpWidget(
      testApp(
        viewModel: backend.createViewModel(),
        child: const RegisterPage(),
      ),
    );

    await fillForm(
      tester,
      name: 'ab',
      email: 'geen-adres',
      password: 'kort',
      repeat: 'anders',
    );
    await submit(tester);

    expect(find.text('Minstens 3 tekens'), findsOneWidget);
    expect(find.text('Dit is geen geldig e-mailadres'), findsOneWidget);
    expect(find.text('Minstens 8 tekens'), findsWidgets);
    expect(find.text('De wachtwoorden zijn niet gelijk'), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  testWidgets(
    'jonger dan 13: het veld voor de ouder verschijnt en is verplicht',
    (tester) async {
      final FakeBackend backend = FakeBackend.happy();
      await tester.pumpWidget(
        testApp(
          viewModel: backend.createViewModel(),
          child: const RegisterPage(),
        ),
      );
      expect(find.text('E-mailadres van een ouder'), findsNothing);

      await fillForm(tester);
      await tester.ensureVisible(find.byType(SwitchListTile));
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(find.text('E-mailadres van een ouder'), findsOneWidget);

      await submit(tester);

      expect(find.text('Vul je e-mailadres in'), findsOneWidget);
      expect(backend.requests, isEmpty);
    },
  );

  testWidgets('geldige invoer: account aangemaakt en ingelogd', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    final AuthViewModel viewModel = backend.createViewModel();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const RegisterPage()),
    );

    await fillForm(tester);
    await submit(tester);

    expect(backend.requests, ['POST /auth/register']);
    expect(viewModel.status, AuthStatus.signedIn);
  });

  testWidgets('bestaande spelersnaam: de melding van de backend verschijnt', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend(
      (request) async => http.Response(
        '{"status":409,"code":"PLAYER_ALREADY_EXISTS",'
        '"message":"Deze spelersnaam is al in gebruik"}',
        409,
      ),
    );
    await tester.pumpWidget(
      testApp(
        viewModel: backend.createViewModel(),
        child: const RegisterPage(),
      ),
    );

    await fillForm(tester);
    await submit(tester);

    expect(find.text('Deze spelersnaam is al in gebruik'), findsOneWidget);
  });
}
