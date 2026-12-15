import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/empire_share.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/notification_type.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/models/points_breakdown.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/services/share_service.dart';

import '../helpers/test_data.dart';

void main() {
  test('Walk leest de puntenopbouw en de dekking per straat', () {
    final Walk walk = Walk.fromJson(
      jsonDecode(testWalkJson) as Map<String, dynamic>,
    );

    expect(walk.breakdown?.basePoints, 80);
    expect(walk.breakdown?.discoveryPoints, 92);
    expect(walk.breakdown?.total, 184);
    expect(walk.streets.first.coveragePercent, 100);
    expect(walk.streets.last.coveragePercent, 35);
  });

  test('een oudere wandeling zonder opbouw of dekking', () {
    final Walk walk = Walk.fromJson(
      jsonDecode(testPendingWalkJson) as Map<String, dynamic>,
    );

    expect(walk.breakdown, isNull);
  });

  test('PointsBreakdown telt de schatkist mee', () {
    final Walk walk = Walk.fromJson(
      jsonDecode(
            testWalkJson.replaceFirst(
              '"weatherPoints":0}',
              '"weatherPoints":0,"treasurePoints":50}',
            ),
          )
          as Map<String, dynamic>,
    );

    expect(walk.breakdown?.treasurePoints, 50);
    expect(walk.breakdown?.total, 234);
  });

  test('Player bewaart zijn schild', () {
    final Player player = Player.fromJson(
      jsonDecode(testPlayerJson) as Map<String, dynamic>,
    );
    final Player again = Player.fromJson(player.toJson());

    expect(again.shield?.activeStreakDays, 4);
    expect(again.shield?.daysToShield, 3);
    expect(again.shield?.active, isFalse);
  });

  test('Player bewaart zijn rijk per gemeente', () {
    final Player player = Player.fromJson(
      jsonDecode(testPlayerJson) as Map<String, dynamic>,
    );
    final Player again = Player.fromJson(player.toJson());

    expect(again.empireByMunicipality.map((e) => e.municipalityId), [
      'balen',
      'mol',
    ]);
    expect(again.empireByMunicipality.first.empireMeters, 6800);
  });

  test('Municipality leest de totale lengte', () {
    final List<dynamic> list = jsonDecode(testMunicipalitiesJson) as List;
    final Municipality balen = Municipality.fromJson(
      list.first as Map<String, dynamic>,
    );
    final Municipality mol = Municipality.fromJson(
      list.last as Map<String, dynamic>,
    );

    expect(balen.totalLengthMeters, 200000);
    expect(mol.totalLengthMeters, 0);
  });

  test('EmpireShare rekent het deel van de gemeente', () {
    const EmpireShare share = EmpireShare(
      name: 'Balen',
      empireMeters: 6800,
      totalLengthMeters: 200000,
    );
    const EmpireShare tiny = EmpireShare(
      name: 'Balen',
      empireMeters: 50,
      totalLengthMeters: 200000,
    );
    const EmpireShare unknown = EmpireShare(
      name: 'Mol',
      empireMeters: 50,
      totalLengthMeters: 0,
    );

    expect(share.percentLabel, '3,4%');
    expect(tiny.percentLabel, '<0,1%');
    expect(unknown.percentLabel, isNull);
  });

  test('ShareService maakt een korte deeltekst', () {
    final Walk walk = Walk.fromJson(
      jsonDecode(testWalkJson) as Map<String, dynamic>,
    );

    expect(
      ShareService.walkText(walk),
      'Ik wandelde 2,3 km met Stepire en verdiende 184 punten. '
      'Ik veroverde de Kerkstraat! Wandel je mee?',
    );
  });

  test('jarige straat telt mee in het totaal', () {
    final PointsBreakdown breakdown = PointsBreakdown.fromJson({
      'basePoints': 20,
      'fullStreetPoints': 0,
      'discoveryPoints': 0,
      'weatherPoints': 0,
      'birthdayPoints': 80,
    });

    expect(breakdown.birthdayPoints, 80);
    expect(breakdown.goldenPoints, 0);
    expect(breakdown.total, 100);
  });

  test('nieuwe soorten meldingen worden herkend', () {
    expect(
      NotificationType.fromApi('JUBILEE_TOMORROW'),
      NotificationType.jubileeTomorrow,
    );
    expect(
      NotificationType.fromApi('STORY_APPROVED'),
      NotificationType.storyApproved,
    );
    expect(
      NotificationType.fromApi('STORY_REJECTED'),
      NotificationType.storyRejected,
    );
  });
}
