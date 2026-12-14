import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/pages/home_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  testWidgets('de navigatiebalk toont vijf schermen en wisselt van scherm', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend.happy();
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await viewModel.restoreSession();

    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const HomePage()),
    );

    // De vijf bestemmingen staan in de balk.
    expect(find.byType(NavigationDestination), findsNWidgets(5));

    // Start op Kaart.
    expect(find.widgetWithText(AppBar, 'Kaart'), findsOneWidget);

    // Tik op Rankings: de titel van dat scherm is zichtbaar.
    await tester.tap(find.text('Rankings').last);
    await tester.pump();
    expect(
      find.widgetWithText(AppBar, 'Rankings').hitTestable(),
      findsOneWidget,
    );
  });
}
