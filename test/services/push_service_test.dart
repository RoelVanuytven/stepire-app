import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/push_messaging.dart';
import 'package:stepire_app/services/push_service.dart';

/// Firebase nagemaakt.
class FakeMessaging extends PushMessaging {
  FakeMessaging({this.allowed = true});

  final bool allowed;
  final StreamController<String> refresh = StreamController<String>();
  final StreamController<String> messages = StreamController<String>();

  @override
  Future<bool> start() async => allowed;

  @override
  Future<String?> token() async => 'gsm/token:1';

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Stream<String> get onForegroundMessage => messages.stream;
}

void main() {
  late List<String> calls;
  late ApiClient apiClient;

  setUp(() {
    calls = [];
    apiClient = ApiClient(
      httpClient: MockClient((request) async {
        calls.add('${request.method} ${request.url.path} ${request.body}');
        return http.Response('', 204);
      }),
      baseUrl: 'http://test',
    );
  });

  test('aanmelden, nieuw token, melding in de app en afmelden', () async {
    final FakeMessaging messaging = FakeMessaging();
    final List<String> shown = [];
    final PushService push = PushService(
      apiClient: apiClient,
      messaging: messaging,
      enabled: true,
    );

    await push.start(onMessage: shown.add);
    messaging.refresh.add('nieuw-token');
    messaging.messages.add('Fien heeft de Kerkstraat veroverd.');
    await pumpEventQueue();
    await push.stop();

    expect(calls[0], contains('POST /notifications/devices'));
    expect(calls[0], contains('"token":"gsm/token:1"'));
    expect(calls[1], contains('"token":"nieuw-token"'));
    expect(calls[2], startsWith('DELETE /notifications/devices/nieuw-token'));
    expect(shown, ['Fien heeft de Kerkstraat veroverd.']);
    expect(push.token, isNull);
  });

  test('geweigerd of uitgeschakeld: niets naar de backend', () async {
    await PushService(
      apiClient: apiClient,
      messaging: FakeMessaging(allowed: false),
      enabled: true,
    ).start();
    await PushService(
      apiClient: apiClient,
      messaging: FakeMessaging(),
      enabled: false,
    ).start();
    await PushService(apiClient: apiClient, enabled: false).stop();

    expect(calls, isEmpty);
  });
}
