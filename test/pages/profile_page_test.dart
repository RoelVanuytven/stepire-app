import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/pages/edit_profile_page.dart';
import 'package:stepire_app/pages/profile_page.dart';
import 'package:stepire_app/viewmodels/auth_status.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/color_picker_widget.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

/// Start het profielscherm met een ingelogde speler.
Future<(FakeBackend, AuthViewModel)> pumpProfile(WidgetTester tester) async {
  // Hoog scherm: het hele profiel past erop, zonder scrollen.
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeBackend backend = FakeBackend.happy();
  backend.storage.token = 'het-token';
  backend.storage.player = testPlayer;
  final AuthViewModel viewModel = backend.createViewModel();
  await viewModel.restoreSession();
  backend.requests.clear();
  await tester.pumpWidget(
    testApp(viewModel: viewModel, child: const ProfilePage()),
  );
  await tester.pumpAndSettle();
  return (backend, viewModel);
}

void main() {
  testWidgets('toont naam, e-mailadres, rijk en punten', (tester) async {
    await pumpProfile(tester);

    expect(find.text('StapGraaf42'), findsOneWidget);
    expect(find.text('stap@example.com'), findsOneWidget);
    expect(find.text('12,4 km'), findsOneWidget);
    expect(find.text('3210'), findsOneWidget);
  });

  testWidgets('toont je rijk per gemeente en werkt het profiel bij', (
    tester,
  ) async {
    final (FakeBackend backend, _) = await pumpProfile(tester);

    expect(find.text('Jouw rijk per gemeente'), findsOneWidget);
    expect(find.text('Nog 3 actieve dagen tot een schild'), findsOneWidget);
    expect(find.text('Badges (1 van 2)'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Balen'), findsOneWidget);
    expect(find.text('6,8 km · 3,4%'), findsOneWidget);
    expect(find.text('5,6 km'), findsOneWidget);
    expect(backend.requests, contains('GET /map/municipalities'));
    expect(backend.requests, contains('GET /players/me'));
  });

  testWidgets(
    'account verwijderen vraagt eerst bevestiging; annuleren doet niets',
    (tester) async {
      final (FakeBackend backend, AuthViewModel viewModel) = await pumpProfile(
        tester,
      );
      await tester.tap(find.text('Account verwijderen'));
      await tester.pumpAndSettle();
      expect(find.text('Account verwijderen?'), findsOneWidget);

      await tester.tap(find.text('Annuleren'));
      await tester.pumpAndSettle();

      expect(backend.requests.where((r) => r.startsWith('DELETE')), isEmpty);
      expect(viewModel.status, AuthStatus.signedIn);
    },
  );

  testWidgets('account verwijderen na bevestiging: DELETE en uitgelogd', (
    tester,
  ) async {
    final (FakeBackend backend, AuthViewModel viewModel) = await pumpProfile(
      tester,
    );
    await tester.tap(find.text('Account verwijderen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verwijderen'));
    // Geen pumpAndSettle: na het uitloggen draait hier een laadindicator
    // (in de echte app neemt de AuthGate het scherm meteen over).
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(backend.requests, contains('DELETE /players/me'));
    expect(viewModel.status, AuthStatus.signedOut);
    expect(backend.storage.token, isNull);
  });

  testWidgets('uitloggen na bevestiging wist het token', (tester) async {
    final (FakeBackend backend, AuthViewModel viewModel) = await pumpProfile(
      tester,
    );
    await tester.tap(find.text('Uitloggen'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Uitloggen'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(viewModel.status, AuthStatus.signedOut);
    expect(backend.storage.token, isNull);
  });

  testWidgets('profiel aanpassen stuurt enkel de gewijzigde kleur', (
    tester,
  ) async {
    final (FakeBackend backend, _) = await pumpProfile(tester);
    await tester.tap(find.text('Profiel aanpassen'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfilePage), findsOneWidget);

    // Tik op het vierde bolletje (pruim) en bewaar.
    final Finder dots = find.descendant(
      of: find.byType(ColorPickerWidget),
      matching: find.byType(InkWell),
    );
    await tester.tap(dots.at(3));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Bewaren'));
    await tester.pumpAndSettle();

    expect(backend.requests, contains('PUT /players/me'));
    expect(find.byType(EditProfilePage), findsNothing);
  });

  testWidgets('een te korte spelersnaam wordt niet verstuurd', (tester) async {
    final (FakeBackend backend, _) = await pumpProfile(tester);
    await tester.tap(find.text('Profiel aanpassen'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'ab');
    await tester.tap(find.widgetWithText(FilledButton, 'Bewaren'));
    await tester.pumpAndSettle();

    expect(find.text('Minstens 3 tekens'), findsOneWidget);
    expect(backend.requests.where((r) => r.startsWith('PUT')), isEmpty);
  });
}
