import 'package:stepire_app/models/service_status.dart';
import 'package:stepire_app/services/api_client.dart';

/// Vraagt aan de backend of hij bereikbaar is.
class StatusService {
  StatusService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Status van de auth-service, via de gateway.
  Future<ServiceStatus> fetchAuthStatus() async {
    final Map<String, dynamic> body = await _apiClient.getJson('/auth/status');
    return ServiceStatus.fromJson(body);
  }
}
