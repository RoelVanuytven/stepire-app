import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/widgets/location_permission_widget.dart';
import 'package:stepire_app/widgets/map_status_widget.dart';

void main() {
  Widget host(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  group('LocationPermissionWidget', () {
    testWidgets('legt uit waarom en biedt toestaan of overslaan aan', (
      tester,
    ) async {
      final List<String> taps = [];
      await tester.pumpWidget(
        host(
          LocationPermissionWidget(
            isDeniedForever: false,
            onAllow: () => taps.add('toestaan'),
            onOpenSettings: () => taps.add('instellingen'),
            onSkip: () => taps.add('overslaan'),
          ),
        ),
      );

      expect(find.text('Waar ben je?'), findsOneWidget);
      expect(find.textContaining('om de kaart rond jou te tonen'), findsOne);

      await tester.tap(find.text('Locatie toestaan'));
      await tester.tap(find.text('Verder zonder locatie'));

      expect(taps, ['toestaan', 'overslaan']);
    });

    testWidgets('na "niet meer vragen" leidt de knop naar de instellingen', (
      tester,
    ) async {
      final List<String> taps = [];
      await tester.pumpWidget(
        host(
          LocationPermissionWidget(
            isDeniedForever: true,
            onAllow: () => taps.add('toestaan'),
            onOpenSettings: () => taps.add('instellingen'),
            onSkip: () => taps.add('overslaan'),
          ),
        ),
      );

      expect(find.text('Locatie toestaan'), findsNothing);
      expect(find.textContaining('eerder geweigerd'), findsOneWidget);

      await tester.tap(find.text('Instellingen openen'));

      expect(taps, ['instellingen']);
    });
  });

  group('MapStatusWidget', () {
    testWidgets('toont niets als er niets te melden is', (tester) async {
      await tester.pumpWidget(
        host(
          MapStatusWidget(isLoading: false, hasError: false, onRetry: () {}),
        ),
      );

      expect(find.byType(Card), findsNothing);
    });

    testWidgets('toont dat er straten geladen worden', (tester) async {
      await tester.pumpWidget(
        host(MapStatusWidget(isLoading: true, hasError: false, onRetry: () {})),
      );

      expect(find.text('Straten laden…'), findsOneWidget);
      expect(find.text('Opnieuw'), findsNothing);
    });

    testWidgets('bij een fout kan de speler opnieuw proberen', (tester) async {
      int retries = 0;
      await tester.pumpWidget(
        host(
          MapStatusWidget(
            isLoading: false,
            hasError: true,
            onRetry: () => retries++,
          ),
        ),
      );

      await tester.tap(find.text('Opnieuw'));

      expect(find.text('Niet alle straten geladen'), findsOneWidget);
      expect(retries, 1);
    });
  });
}
