import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/municipality.dart';

void main() {
  group('Municipality.fromJson', () {
    test('wachtende gemeente met kader (0.17.0)', () {
      final Municipality municipality = Municipality.fromJson({
        'municipalityId': 'dessel',
        'name': 'Dessel',
        'center': [5.11, 51.24],
        'districts': [],
        'loaded': false,
        'bounds': [5.05, 51.2, 5.17, 51.28],
      });

      expect(municipality.loaded, isFalse);
      expect(municipality.bounds!.maxLat, 51.28);
      expect(municipality.bounds!.contains(51.24, 5.11), isTrue);
    });

    test('een oudere server zonder loaded: alles is ingeladen', () {
      final Municipality municipality = Municipality.fromJson({
        'municipalityId': 'balen',
        'name': 'Balen',
        'center': [5.17, 51.17],
      });

      expect(municipality.loaded, isTrue);
      expect(municipality.bounds, isNull);
    });
  });
}
