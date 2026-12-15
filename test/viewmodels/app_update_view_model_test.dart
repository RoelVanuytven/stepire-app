import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/install_progress.dart';
import 'package:stepire_app/services/apk_install_service.dart';
import 'package:stepire_app/services/app_update_service.dart';
import 'package:stepire_app/viewmodels/app_update_view_model.dart';

/// Nep-installatie: de test bepaalt wat er gebeurt.
class FakeApkInstallService implements ApkInstallService {
  final StreamController<InstallProgress> events =
      StreamController<InstallProgress>();
  String? url;
  String? sha256;

  @override
  Stream<InstallProgress> install(String url, {String? sha256}) {
    this.url = url;
    this.sha256 = sha256;
    return events.stream;
  }
}

String versionJson({int build = 60, int? minBuild}) =>
    '{"build":$build,"minBuild":${minBuild ?? build},"name":"1.0.0+$build",'
    '"apkUrl":"https://example.test/stepire-test.apk","sha256":"abc123"}';

void main() {
  late int requests;
  late http.Response answer;
  late FakeApkInstallService installer;
  late DateTime now;

  AppUpdateViewModel viewModel({int installedBuild = 57}) {
    requests = 0;
    installer = FakeApkInstallService();
    now = DateTime(2026, 12, 15, 23);
    final AppUpdateViewModel vm = AppUpdateViewModel(
      installedBuild: installedBuild,
      clock: () => now,
      service: AppUpdateService(
        versionUrl: 'https://example.test/version.json',
        installer: installer,
        httpClient: MockClient((request) async {
          requests++;
          return answer;
        }),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  setUp(() => answer = http.Response(versionJson(), 200));

  group('AppUpdateViewModel', () {
    test('een lokale build (0) kijkt nooit', () async {
      final AppUpdateViewModel vm = viewModel(installedBuild: 0);

      await vm.check(force: true);

      expect(requests, 0);
      expect(vm.showUpdate, isFalse);
    });

    test('een nieuwere build is verplicht en toont het scherm', () async {
      final AppUpdateViewModel vm = viewModel();

      await vm.check();

      expect(vm.available?.build, 60);
      expect(vm.isRequired, isTrue);
      expect(vm.showUpdate, isTrue);
      vm.postpone();
      expect(vm.showUpdate, isTrue, reason: 'verplicht: geen "Later"');
    });

    test('dezelfde of een oudere build: niets', () async {
      final AppUpdateViewModel vm = viewModel(installedBuild: 60);

      await vm.check();

      expect(vm.available, isNull);
      expect(vm.showUpdate, isFalse);
    });

    test('geen version.json of onleesbaar: de app gaat gewoon door', () async {
      final AppUpdateViewModel vm = viewModel();
      answer = http.Response('Not Found', 404);
      await vm.check(force: true);
      answer = http.Response('<html>', 200);
      await vm.check(force: true);

      expect(requests, 2);
      expect(vm.showUpdate, isFalse);
    });

    test('hoogstens om de 30 minuten kijken, tenzij geforceerd', () async {
      final AppUpdateViewModel vm = viewModel(installedBuild: 60);

      await vm.check();
      now = now.add(const Duration(minutes: 10));
      await vm.check();
      expect(requests, 1);
      await vm.check(force: true);
      expect(requests, 2);
      now = now.add(const Duration(minutes: 31));
      await vm.check();
      expect(requests, 3);
    });

    test('een gewone update kan later', () async {
      answer = http.Response(versionJson(build: 60, minBuild: 50), 200);
      final AppUpdateViewModel vm = viewModel();

      await vm.check();
      expect(vm.isRequired, isFalse);
      vm.postpone();

      expect(vm.showUpdate, isFalse);
    });

    test('bijwerken: downloaden met %, dan het scherm van Android', () async {
      final AppUpdateViewModel vm = viewModel();
      await vm.check();

      vm.update();
      expect(vm.step, InstallStep.downloading);
      expect(vm.isBusy, isTrue);
      expect(installer.url, 'https://example.test/stepire-test.apk');
      expect(installer.sha256, 'abc123');

      installer.events.add(
        const InstallProgress(InstallStep.downloading, percent: 42),
      );
      await Future<void>.delayed(Duration.zero);
      expect(vm.percent, 42);

      installer.events.add(const InstallProgress(InstallStep.installing));
      await Future<void>.delayed(Duration.zero);
      expect(vm.step, InstallStep.installing);
      expect(vm.isBusy, isFalse, reason: 'wie Android wegtikt, kan opnieuw');
    });

    test('bijwerken mislukt: het probleem staat erbij', () async {
      final AppUpdateViewModel vm = viewModel();
      await vm.check();

      vm.update();
      installer.events.add(
        const InstallProgress(
          InstallStep.failed,
          problem: InstallProblem.permission,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(vm.step, InstallStep.failed);
      expect(vm.problem, InstallProblem.permission);
    });

    test('de download stopt halverwege: mislukt', () async {
      final AppUpdateViewModel vm = viewModel();
      await vm.check();

      vm.update();
      installer.events.add(
        const InstallProgress(InstallStep.downloading, percent: 5),
      );
      await installer.events.close();
      await Future<void>.delayed(Duration.zero);

      expect(vm.step, InstallStep.failed);
      expect(vm.problem, InstallProblem.download);
    });
  });
}
