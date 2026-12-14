import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/login_page.dart';
import 'package:stepire_app/viewmodels/auth_status.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('lege velden: meldingen bij de velden en geen verzoek', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend.happy();
    await tester.pumpWidget(
      testApp(viewModel: backend.createViewModel(), child: const LoginPage()),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Inloggen'));
    await tester.pump();

    expect(find.text('Vul je e-mailadres in'), findsOneWidget);
    expect(find.text('Vul je wachtwoord in'), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  testWidgets('een ongeldig e-mailadres wordt geweigerd', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    await tester.pumpWidget(
      testApp(viewModel: backend.createViewModel(), child: const LoginPage()),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'geen-adres');
    await tester.enterText(find.byType(TextFormField).at(1), 'wandelen123');
    await tester.tap(find.widgetWithText(FilledButton, 'Inloggen'));
    await tester.pump();

    expect(find.text('Dit is geen geldig e-mailadres'), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  testWidgets('juiste gegevens: de speler is ingelogd', (tester) async {
    final FakeBackend backend = FakeBackend.happy();
    final AuthViewModel viewModel = backend.createViewModel();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const LoginPage()),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'stap@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wandelen123');
    await tester.tap(find.widgetWithText(FilledButton, 'Inloggen'));
    await tester.pumpAndSettle();

    expect(backend.requests, ['POST /auth/login']);
    expect(viewModel.status, AuthStatus.signedIn);
    expect(backend.storage.token, 'het-token');
  });

  testWidgets('foute gegevens: melding onderaan en de knop werkt opnieuw', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend(
      (request) async => http.Response(
        '{"status":401,"code":"INVALID_CREDENTIALS",'
        '"message":"E-mailadres of wachtwoord klopt niet"}',
        401,
      ),
    );
    final AuthViewModel viewModel = backend.createViewModel();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const LoginPage()),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'stap@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'fout-wachtwoord');
    await tester.tap(find.widgetWithText(FilledButton, 'Inloggen'));
    await tester.pumpAndSettle();

    expect(find.text('E-mailadres of wachtwoord klopt niet'), findsOneWidget);
    expect(viewModel.status, isNot(AuthStatus.signedIn));
    final FilledButton button = tester.widget(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
  });
}
