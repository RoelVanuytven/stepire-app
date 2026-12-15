import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/notification_type.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/notification_service.dart';
import 'package:stepire_app/viewmodels/notifications_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late List<String> requests;
  late bool fail;

  NotificationsViewModel viewModel() {
    requests = [];
    fail = false;
    final NotificationsViewModel vm = NotificationsViewModel(
      notificationService: NotificationService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests.add('${request.method} ${request.url.path}');
            if (fail) throw http.ClientException('geen netwerk');
            if (request.method == 'POST') return http.Response('', 204);
            return utf8Response(testNotificationsJson);
          }),
        ),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  group('NotificationsViewModel', () {
    test('laadt de meldingen met het aantal ongelezen', () async {
      final NotificationsViewModel vm = viewModel();

      await vm.load();

      expect(vm.unreadCount, 1);
      expect(vm.items, hasLength(2));
      expect(vm.items.first.type, NotificationType.streetLost);
      expect(vm.items.first.otherPlayerName, 'Fien');
      expect(vm.items.last.points, 50);
      expect(vm.isLoading, isFalse);
    });

    test('alles gelezen: POST en het belletje wordt 0', () async {
      final NotificationsViewModel vm = viewModel();
      await vm.load();

      await vm.markAllRead();
      await vm.markAllRead();

      expect(vm.unreadCount, 0);
      expect(vm.items, hasLength(2));
      expect(
        requests.where((r) => r == 'POST /notifications/read'),
        hasLength(1),
      );
    });

    test('fout bij laden: melding; stil bijwerken zwijgt', () async {
      final NotificationsViewModel vm = viewModel();
      fail = true;

      await vm.load();
      expect(vm.errorMessage, 'Geen verbinding met de server.');

      await vm.refresh();
      expect(vm.unreadCount, 0);
    });
  });
}
