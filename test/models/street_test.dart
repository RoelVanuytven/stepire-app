import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/street.dart';

import '../helpers/test_data.dart';

void main() {
  group('Street', () {
    final List<dynamic> json = jsonDecode(testStreetsJson) as List<dynamic>;

    test('fromJson leest de lijnen en draait [lon, lat] om naar LatLng', () {
      final Street street = Street.fromJson(json[0] as Map<String, dynamic>);

      expect(street.streetId, 'balen-olmen-kerkstraat');
      expect(street.name, 'Kerkstraat');
      expect(street.districtId, 'balen-olmen');
      expect(street.lengthMeters, 340);
      expect(street.lines, hasLength(2));
      expect(street.lines[0][0], const LatLng(51.170, 5.170));
      expect(street.lines[1][1], const LatLng(51.171, 5.173));
    });

    test('een straat zonder eigenaar heeft geen eigenaar', () {
      final Street street = Street.fromJson(json[0] as Map<String, dynamic>);

      expect(street.hasOwner, isFalse);
      expect(street.ownerColor, isNull);
    });

    test('een veroverde straat kent naam en kleur van de eigenaar', () {
      final Street street = Street.fromJson(json[1] as Map<String, dynamic>);

      expect(street.hasOwner, isTrue);
      expect(street.ownerName, 'StapGraaf42');
      expect(street.ownerColor, '#C4552D');
    });
  });

  group('Municipality', () {
    test('fromJson leest het midden en de deelgemeenten', () {
      final List<dynamic> json =
          jsonDecode(testMunicipalitiesJson) as List<dynamic>;

      final Municipality balen = Municipality.fromJson(
        json[0] as Map<String, dynamic>,
      );

      expect(balen.municipalityId, 'balen');
      expect(balen.name, 'Balen');
      expect(balen.center, const LatLng(51.17, 5.17));
      expect(balen.districts.map((district) => district.name), [
        'Balen',
        'Olmen',
      ]);
    });
  });

  group('GeoBounds', () {
    test('toQuery geeft minLon,minLat,maxLon,maxLat met vijf decimalen', () {
      const GeoBounds bounds = GeoBounds(
        minLon: 5.1,
        minLat: 51.15,
        maxLon: 5.116,
        maxLat: 51.16,
      );

      expect(bounds.toQuery(), '5.10000,51.15000,5.11600,51.16000');
    });
  });
}
