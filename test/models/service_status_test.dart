import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/service_status.dart';

void main() {
  test('fromJson leest naam, versie en tijd', () {
    // Arrange
    final Map<String, dynamic> json = {
      'service': 'auth-service',
      'version': '1.2.3',
      'time': '2027-01-29T12:00:00Z',
    };

    // Act
    final ServiceStatus status = ServiceStatus.fromJson(json);

    // Assert
    expect(status.service, 'auth-service');
    expect(status.version, '1.2.3');
    expect(status.time, DateTime.utc(2027, 1, 29, 12));
  });
}
