import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/install_progress.dart';
import 'package:stepire_app/services/apk_install_service.dart';
import 'package:stepire_app/services/app_update_service.dart';
import 'package:stepire_app/viewmodels/app_update_view_model.dart';
import 'package:stepire_app/widgets/update_gate_widget.dart';

class _FakeInstaller implements ApkInstallService {
  final StreamController<InstallProgress> events =
      StreamController<InstallProgress>();

  @override
  Stream<InstallProgress> install(String url, {String? sha256}) =>
      events.stream;
}

void main() {
  late _FakeInstaller installer;

  Future<AppUpdateViewModel> open(
    WidgetTester tester, {
    required int minBuild,
  }) async {
    installer = _FakeInstaller();
    final AppUpdateViewModel vm = AppUpdateViewModel(
      installedBuild: 57,
      service: AppUpdateService(
        versionUrl: 'https://example.test/version.json',
        installer: installer,
        httpClient: MockClient(
          (_) async => http.Response(
            '{"build":60,"minBuild":$minBuild,"name":"1.0.0+60",'
            '"apkUrl":"https://example.test/stepire-test.apk"}',
            200,
          ),
        ),
      ),
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: UpdateGateWidget(
          viewModel: vm,
          child: const Scaffold(body: Text('De app')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return vm;
  }

  testWidgets('verplichte update: het scherm staat vóór de app', (
    tester,
  ) async {
    await open(tester, minBuild: 60);

    expect(find.text('Nieuwe versie nodig'), findsOneWidget);
    expect(find.text('Versie 1.0.0+60'), findsOneWidget);
    expect(find.text('De app'), findsNothing);
    expect(find.text('Later'), findsNothing);

    await tester.tap(find.text('Bijwerken'));
    await tester.pump();
    installer.events.add(
      const InstallProgress(InstallStep.downloading, percent: 30),
    );
    await tester.pump();
    expect(find.text('Downloaden… 30%'), findsOneWidget);

    installer.events.add(
      const InstallProgress(
        InstallStep.failed,
        problem: InstallProblem.download,
      ),
    );
    await tester.pump();
    expect(find.textContaining('Downloaden lukte niet'), findsOneWidget);
    expect(find.text('Opnieuw proberen'), findsOneWidget);
  });

  testWidgets('gewone update: met "Later" verder naar de app', (tester) async {
    await open(tester, minBuild: 50);

    expect(find.text('Nieuwe versie'), findsOneWidget);
    await tester.tap(find.text('Later'));
    await tester.pump();

    expect(find.text('De app'), findsOneWidget);
  });
}
