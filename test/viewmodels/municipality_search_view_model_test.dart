import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/viewmodels/municipality_search_view_model.dart';

void main() {
  const Municipality balen = Municipality(
    municipalityId: 'balen',
    name: 'Balen',
    center: LatLng(51.17, 5.17),
    bounds: GeoBounds(minLon: 5.1, minLat: 51.1, maxLon: 5.25, maxLat: 51.25),
  );
  const Municipality mol = Municipality(
    municipalityId: 'mol',
    name: 'Mol',
    center: LatLng(51.19, 5.11),
    bounds: GeoBounds(minLon: 5.0, minLat: 51.1, maxLon: 5.2, maxLat: 51.3),
  );
  const Municipality luik = Municipality(
    municipalityId: 'luik',
    name: 'Liège',
    center: LatLng(50.63, 5.57),
    loaded: false,
  );
  const MunicipalitySearchViewModel search = MunicipalitySearchViewModel([
    balen,
    mol,
    luik,
  ]);

  group('MunicipalitySearchViewModel', () {
    test('zoekt zonder hoofdletters en accenten, ook wachtende', () {
      expect(search.search('LIEGE'), [luik]);
    });

    test('namen die met de zoektekst beginnen komen eerst', () {
      expect(search.search('l').first, luik);
      expect(search.search('o'), [mol]);
    });

    test('zonder zoektekst: enkel ingeladen, de dichtste eerst', () {
      expect(search.search('', near: const LatLng(51.19, 5.11)), [mol, balen]);
    });

    test('hoogstens het gevraagde aantal', () {
      expect(search.search('', limit: 1), hasLength(1));
    });

    test('de gemeente op een plaats: het dichtste midden wint', () {
      expect(search.containing(const LatLng(51.17, 5.17)), balen);
      expect(search.containing(const LatLng(51.28, 5.05)), mol);
      expect(search.containing(const LatLng(50.0, 3.0)), isNull);
    });
  });
}
