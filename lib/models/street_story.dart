import 'package:stepire_app/models/story_date.dart';
import 'package:stepire_app/models/street_birthday.dart';

/// Hoe ver je in het verhaal van een straat kan kijken.
enum StoryStatus {
  /// Je wandelde de straat al: alles is zichtbaar.
  unlocked,

  /// Er is een verhaal, maar wandel de straat eerst.
  locked,

  /// Nog geen verhaal.
  none,
}

/// Het verhaal van een straat: naar wie of wat ze genoemd is, zoals
/// `GET /map/streets/{streetId}/story` het geeft.
class StreetStory {
  const StreetStory({
    required this.streetId,
    required this.streetName,
    required this.status,
    required this.dates,
    required this.suggestUrl,
    this.title,
    this.description,
    this.text,
    this.wikipediaUrl,
    this.source,
    this.birthday,
  });

  /// API -> app.
  factory StreetStory.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? birthday =
        json['birthday'] as Map<String, dynamic>?;
    return StreetStory(
      streetId: json['streetId'] as String? ?? '',
      streetName: json['streetName'] as String? ?? '',
      status: switch (json['status']) {
        'UNLOCKED' => StoryStatus.unlocked,
        'LOCKED' => StoryStatus.locked,
        _ => StoryStatus.none,
      },
      title: json['title'] as String?,
      description: json['description'] as String?,
      text: json['text'] as String?,
      wikipediaUrl: json['wikipediaUrl'] as String?,
      source: json['source'] as String?,
      dates: (json['dates'] as List<dynamic>? ?? const [])
          .map((item) => StoryDate.fromJson(item as Map<String, dynamic>))
          .toList(),
      birthday: birthday == null ? null : StreetBirthday.fromJson(birthday),
      suggestUrl: json['suggestUrl'] as String? ?? '',
    );
  }

  /// De straat.
  final String streetId;

  /// Naam van de straat.
  final String streetName;

  /// Hoe ver je kan kijken.
  final StoryStatus status;

  /// Naar wie of wat de straat genoemd is, of null.
  final String? title;

  /// Korte omschrijving, of null.
  final String? description;

  /// Inleiding van Wikipedia of uitleg uit een voorstel, of null.
  final String? text;

  /// Link naar Wikipedia, of null.
  final String? wikipediaUrl;

  /// OPENSTREETMAP of VOORSTEL, of null.
  final String? source;

  /// De dagen waarop de straat jarig is.
  final List<StoryDate> dates;

  /// Vandaag jarig, of null.
  final StreetBirthday? birthday;

  /// MapComplete (thema etymologie) op deze straat.
  final String suggestUrl;

  /// `true` als het verhaal uit een voorstel van een speler komt.
  bool get isFromPlayer => source == 'VOORSTEL';
}
