import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stepire_app/pages/home_page.dart';
import 'package:stepire_app/pages/welcome_page.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/auth_gate_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  testWidgets('bij het starten toont de poort een laadscherm', (tester) async {
    final AuthViewModel viewModel = FakeBackend.happy().createViewModel();

    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const AuthGateWidget()),
    );

    expect(find.byType(LoadingWidget), findsOneWidget);
  });

  testWidgets('niet ingelogd: het welkomscherm', (tester) async {
    final AuthViewModel viewModel = FakeBackend.happy().createViewModel();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const AuthGateWidget()),
    );

    await viewModel.restoreSession();
    await tester.pump();

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.text('Account aanmaken'), findsOneWidget);
    expect(find.text('Ik heb al een account'), findsOneWidget);
  });

  testWidgets('ingelogd: de app; na uitloggen opnieuw het welkomscherm', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend.happy();
    backend.storage.token = 'het-token';
    backend.storage.player = testPlayer;
    final AuthViewModel viewModel = backend.createViewModel();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const AuthGateWidget()),
    );

    await viewModel.restoreSession();
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);

    await viewModel.logout();
    await tester.pump();
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('een geweigerd token (401) brengt je naar het welkomscherm', (
    tester,
  ) async {
    final FakeBackend backend = FakeBackend(
      (request) async => http.Response('{"status":401}', 401),
    );
    backend.storage.token = 'verlopen-token';
    final AuthViewModel viewModel = backend.createViewModel();
    await tester.pumpWidget(
      testApp(viewModel: viewModel, child: const AuthGateWidget()),
    );

    await viewModel.restoreSession();
    await tester.pump();

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(backend.storage.token, isNull);
  });
}
