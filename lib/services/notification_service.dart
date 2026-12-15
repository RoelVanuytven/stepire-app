import 'package:stepire_app/models/notification_list.dart';
import 'package:stepire_app/services/api_client.dart';

/// Je meldingen via de gateway (`/notifications`).
class NotificationService {
  NotificationService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// De nieuwste 50 meldingen en het aantal ongelezen.
  Future<NotificationList> fetch() async {
    return NotificationList.fromJson(
      await _apiClient.getJson('/notifications'),
    );
  }

  /// Markeert alles als gelezen.
  Future<void> markAllRead() async {
    await _apiClient.postJson('/notifications/read', const {});
  }
}
