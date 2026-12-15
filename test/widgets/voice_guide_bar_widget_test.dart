import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/widgets/voice_guide_bar_widget.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/fake_voice_service.dart';
import '../helpers/square_loop.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late RecordWalkViewModel recording;
  late FakeVoiceService voice;

  setUp(() {
    voice = FakeVoiceService();
    recording = RecordWalkViewModel(
      locationService: FakeLocationService(),
      walkService: WalkService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((_) async => utf8Response(testWalkJson, 201)),
        ),
      ),
    );
  });

  tearDown(() => recording.dispose());

  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );

  testWidgets('zonder lus: spraak uit, de knop zet ze aan', (tester) async {
    await tester.pumpWidget(
      wrap(VoiceGuideBarWidget(viewModel: recording, voice: voice)),
    );

    expect(find.text('Spraak staat uit'), findsOneWidget);

    await tester.tap(find.byTooltip('Spraak aanzetten'));
    await tester.pump();

    expect(find.text('Spraak staat aan'), findsOneWidget);
    expect(find.byTooltip('Spraak uitzetten'), findsOneWidget);
    expect(voice.spoken, ['Spraak staat aan.']);
  });

  testWidgets('met een lus: toont waar je vertrekt', (tester) async {
    await tester.pumpWidget(
      wrap(
        VoiceGuideBarWidget(
          viewModel: recording,
          voice: voice,
          loop: SquareLoop.loop(),
        ),
      ),
    );

    expect(find.text('Vertrek via de Astraat'), findsOneWidget);
    expect(find.byTooltip('Spraak uitzetten'), findsOneWidget);
  });
}
