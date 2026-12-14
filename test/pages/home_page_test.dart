import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/pages/home_page.dart';

void main() {
  testWidgets('de navigatiebalk toont vijf schermen en wisselt van scherm', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const HomePage()),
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
