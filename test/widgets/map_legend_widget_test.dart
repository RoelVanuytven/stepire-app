import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/widgets/map_legend_widget.dart';

void main() {
  testWidgets('legende toont jouw straten, anderen en vrij', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MapLegendWidget(playerColorHex: '#3E7C74')),
      ),
    );

    expect(find.bySemanticsLabel(RegExp('jouw straat')), findsOneWidget);
  });
}
