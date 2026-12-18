import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/help_topic.dart';
import 'package:stepire_app/pages/help_page.dart';
import 'package:stepire_app/pages/welcome_page.dart';

void main() {
  testWidgets('Hoe werkt Stepire? toont de spelregels', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HelpPage()));

    expect(find.text('Hoe werkt Stepire?'), findsOneWidget);
    expect(find.text(HelpTopic.all.first.title), findsOneWidget);
    expect(find.text('Punten'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Eerlijk spel en privacy'), 200);
    expect(find.text('Eerlijk spel en privacy'), findsOneWidget);
  });

  testWidgets('welkomscherm opent Hoe werkt Stepire?', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomePage()));

    await tester.ensureVisible(find.text('Hoe werkt Stepire?'));
    await tester.tap(find.text('Hoe werkt Stepire?'));
    await tester.pumpAndSettle();

    expect(find.byType(HelpPage), findsOneWidget);
  });
}
