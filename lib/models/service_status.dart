/// Status van een backend-service, zoals `GET /auth/status` die teruggeeft.
class ServiceStatus {
  const ServiceStatus({
    required this.service,
    required this.version,
    required this.time,
  });

  /// API -> app: maakt een [ServiceStatus] uit JSON.
  factory ServiceStatus.fromJson(Map<String, dynamic> json) {
    return ServiceStatus(
      service: json['service'] as String,
      version: json['version'] as String,
      time: DateTime.parse(json['time'] as String),
    );
  }

  /// Naam van de service, bv. `auth-service`.
  final String service;

  /// Versie van de service.
  final String version;

  /// Tijdstip van het antwoord (UTC).
  final DateTime time;
}
