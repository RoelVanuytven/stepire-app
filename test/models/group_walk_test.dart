import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/club_ranking_entry.dart';
import 'package:stepire_app/models/group_walk.dart';
import 'package:stepire_app/services/group_walk_service.dart';

import '../helpers/test_data.dart';

void main() {
  test('GroupWalk leest code, link en deelnemers', () {
    final GroupWalk walk = GroupWalk.fromJson(
      jsonDecode(testGroupWalkJson) as Map<String, dynamic>,
    );

    expect(walk.code, 'K7Q2MX');
    expect(walk.joinLink, 'stepire://groepswandeling/K7Q2MX');
    expect(walk.isOpen, isTrue);
    expect(walk.isHost, isTrue);
    expect(walk.participants, hasLength(2));
    expect(walk.presentCount, 1);
  });

  test('ClubRankingEntry leest maandscore en kaartstand', () {
    final List<dynamic> list = jsonDecode(testClubRankingJson) as List;
    final ClubRankingEntry first = ClubRankingEntry.fromJson(
      list.first as Map<String, dynamic>,
    );

    expect(first.monthScore, 340);
    expect(first.empireMeters, 18400);
    expect(first.isMine, isTrue);
  });

  test('codeFrom haalt de code uit een link of getypte tekst', () {
    expect(
      GroupWalkService.codeFrom('stepire://groepswandeling/K7Q2MX'),
      'K7Q2MX',
    );
    expect(GroupWalkService.codeFrom(' k7q2mx '), 'K7Q2MX');
    expect(GroupWalkService.codeFrom('K7Q'), isNull);
    expect(GroupWalkService.codeFrom('K7Q2M!'), isNull);
  });
}
