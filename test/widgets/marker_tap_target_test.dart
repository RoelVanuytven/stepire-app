import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/widgets/birthday_marker_widget.dart';
import 'package:stepire_app/widgets/treasure_marker_widget.dart';

void main() {
  testWidgets('taart en schatkist hebben een klikzone van 48 px', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BirthdayMarkerWidget(streetName: 'A', onTap: () => taps++),
                TreasureMarkerWidget(streetName: 'B', onTap: () => taps++),
              ],
            ),
          ),
        ),
      ),
    );

    for (final Type type in [BirthdayMarkerWidget, TreasureMarkerWidget]) {
      final Size size = tester.getSize(find.byType(type));
      expect(size.width, greaterThanOrEqualTo(AppSpacing.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTapTarget));
      // Tik in de hoek: buiten het zichtbare rondje, binnen de klikzone.
      await tester.tapAt(
        tester.getTopLeft(find.byType(type)) + const Offset(2, 2),
      );
    }
    expect(taps, 2);
  });
}
