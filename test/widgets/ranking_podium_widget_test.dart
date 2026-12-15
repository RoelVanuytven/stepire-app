import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:stepire_app/widgets/ranking_podium_widget.dart';
import 'package:stepire_app/widgets/ranking_tile_widget.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );

  // Zoals op de gsm van Roel: Mieke heeft het grootste rijk, Roel de
  // meeste punten.
  const List<RankingEntry> top = [
    RankingEntry(
      rank: 1,
      playerName: 'Mieke_W',
      color: '#8A6A88',
      empireMeters: 2600,
      points: 431,
      isMe: false,
      title: 'Baron',
    ),
    RankingEntry(
      rank: 2,
      playerName: 'RoelVanuytven',
      color: '#C4552D',
      empireMeters: 1900,
      points: 1285,
      isMe: true,
    ),
    RankingEntry(
      rank: 3,
      playerName: 'Fien',
      color: '#D9A441',
      empireMeters: 1500,
      points: 267,
      isMe: false,
    ),
  ];

  test('labelsFor zet de sorteerwaarde eerst', () {
    expect(top[1].labelsFor(RankingType.empire), [
      '1,9 km rijk',
      '1285 punten',
    ]);
    expect(top[1].labelsFor(RankingType.points), [
      '1285 punten',
      '1,9 km rijk',
    ]);
  });

  testWidgets('podium op rijk toont het rijk onder elke naam', (tester) async {
    await tester.pumpWidget(wrap(const RankingPodiumWidget(top: top)));

    expect(find.text('2,6 km rijk'), findsOneWidget);
    expect(find.text('1,9 km rijk'), findsOneWidget);
    expect(find.text('1,5 km rijk'), findsOneWidget);
    expect(find.text('1285 punten'), findsOneWidget);
    expect(find.text('RoelVanuytven (jij)'), findsOneWidget);
  });

  testWidgets('podium op punten toont eerst de punten', (tester) async {
    await tester.pumpWidget(
      wrap(const RankingPodiumWidget(top: top, type: RankingType.points)),
    );

    // De punten staan boven het rijk.
    expect(
      tester.getTopLeft(find.text('431 punten')).dy,
      lessThan(tester.getTopLeft(find.text('2,6 km rijk')).dy),
    );
  });

  testWidgets('een lijn op punten zet de punten eerst', (tester) async {
    await tester.pumpWidget(
      wrap(RankingTileWidget(entry: top[2], type: RankingType.points)),
    );

    expect(find.text('267 punten · 1,5 km rijk'), findsOneWidget);
  });
}
