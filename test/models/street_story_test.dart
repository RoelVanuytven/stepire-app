import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/street_birthday.dart';
import 'package:stepire_app/models/street_story.dart';

import '../helpers/test_data.dart';

void main() {
  test('een geopend verhaal leest titel, tekst, dagen en verjaardag', () {
    final StreetStory story = StreetStory.fromJson(
      jsonDecode(testStoryUnlockedJson) as Map<String, dynamic>,
    );

    expect(story.status, StoryStatus.unlocked);
    expect(story.title, 'Pieter Coutereel');
    expect(story.dates.single.label, 'geboren op 15 december 1826');
    expect(story.birthday!.isJubilee, isTrue);
    expect(story.isFromPlayer, isFalse);
    expect(story.suggestUrl, contains('mapcomplete.org/etymology'));
  });

  test('op slot en zonder verhaal', () {
    expect(
      StreetStory.fromJson(
        jsonDecode(testStoryLockedJson) as Map<String, dynamic>,
      ).status,
      StoryStatus.locked,
    );
    final StreetStory none = StreetStory.fromJson(
      jsonDecode(testStoryNoneJson) as Map<String, dynamic>,
    );
    expect(none.status, StoryStatus.none);
    expect(none.title, isNull);
    expect(none.birthday, isNull);
  });

  test('de tekst bij een verjaardag', () {
    expect(
      const StreetBirthday(
        title: 'Pieter Coutereel',
        kind: 'GEBOORTE',
        years: 200,
        multiplier: 5,
      ).description,
      '200 jaar geleden geboren: Pieter Coutereel',
    );
    expect(
      const StreetBirthday(
        title: 'Sint-Jozef',
        kind: 'FEESTDAG',
        multiplier: 3,
      ).description,
      'Vandaag feestdag van Sint-Jozef',
    );
  });

  test('een straat leest birthday en heeft een middelste punt', () {
    final Street street = Street.fromJson({
      'streetId': 's',
      'name': 'Kerkstraat',
      'districtId': 'd',
      'lengthMeters': 100,
      'lines': [
        [
          [5.1, 51.1],
          [5.2, 51.2],
          [5.3, 51.3],
        ],
      ],
      'birthday': {
        'title': 'X',
        'kind': 'STERFDAG',
        'years': 50,
        'multiplier': 3,
      },
    });

    expect(street.birthday!.multiplier, 3);
    expect(street.middle!.longitude, 5.2);
  });
}
