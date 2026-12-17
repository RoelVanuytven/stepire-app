import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/privacy_zone.dart';

/// Filtert de GPS-punten van een opname:
///
/// - Punten in je privacyzone krijgen het merk `hidden`: ze tellen mee voor
///   afstand en punten, maar de server bewaart en toont ze nooit in je spoor.
/// - Geeft het toestel 10 punten na elkaar onnauwkeuriger dan 25 m, dan kan
///   het niet meetellen (de server negeert zulke punten): [isTooInaccurate].
class TrackPointFilter {
  TrackPointFilter({this.zone});

  /// Zo onnauwkeurig mag een punt hoogstens zijn (zoals op de server).
  static const double maxAccuracyMeters = 25;

  /// Na zoveel slechte punten na elkaar waarschuwen we.
  static const int poorStreakLimit = 10;

  /// Je privacyzone, of null.
  final PrivacyZone? zone;

  int _poorStreak = 0;

  /// `true` als het toestel nu niet kan meetellen.
  bool get isTooInaccurate => _poorStreak >= poorStreakLimit;

  /// Het punt zoals het bewaard wordt: in je privacyzone met het merk
  /// `hidden`, anders ongewijzigd.
  GpsPoint apply(GpsPoint point) {
    _poorStreak = point.accuracyMeters > maxAccuracyMeters
        ? _poorStreak + 1
        : 0;
    final PrivacyZone? privacy = zone;
    if (privacy != null && privacy.contains(LatLng(point.lat, point.lon))) {
      return point.asHidden();
    }
    return point;
  }
}
