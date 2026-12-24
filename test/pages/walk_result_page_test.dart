import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/pages/walk_result_page.dart';
import 'package:stepire_app/services/share_service.dart';

import '../helpers/test_data.dart';

void main() {
  testWidgets('toont de puntenopbouw, de dekking en deelt de wandeling', (
    tester,
  ) async {
    final List<String> shared = [];
    final Walk walk = Walk.fromJson(
      jsonDecode(testWalkJson) as Map<String, dynamic>,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: WalkResultPage(
          walk: walk,
          shareService: ShareService(share: (text) async => shared.add(text)),
        ),
      ),
    );

    expect(find.text('Zo verdiende je je punten'), findsOneWidget);
    expect(find.text('+80'), findsOneWidget);
    expect(find.text('Volledige straten (+25%)'), findsOneWidget);
    expect(find.text('+92'), findsOneWidget);
    expect(find.text('Weerbonus (x1,5)'), findsNothing);
    expect(find.text('Veroverd! · 100% gewandeld'), findsOneWidget);
    expect(find.text('35% gewandeld'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Deel je wandeling'), 200);
    await tester.tap(find.text('Deel je wandeling'));
    await tester.pump();

    expect(shared.single, contains('184 punten'));
  });

  testWidgets('een wandeling in de wachtrij: uitleg, niet delen', (
    tester,
  ) async {
    final Walk walk = Walk.queued(
      startedAt: DateTime(2026, 12, 15, 9),
      endedAt: DateTime(2026, 12, 15, 9, 40),
      distanceMeters: 2300,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: WalkResultPage(walk: walk),
      ),
    );

    expect(find.text('Wandeling bewaard'), findsOneWidget);
    expect(
      find.text(
        'Bewaard op je gsm: de server was niet bereikbaar. Je wandeling '
        'wordt vanzelf verstuurd zodra het weer kan.',
      ),
      findsOneWidget,
    );
    expect(find.text('Deel je wandeling'), findsNothing);
  });
}
