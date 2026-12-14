import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/location_access.dart';

/// Wat de app over de plaats van de speler kan vragen. De echte versie is
/// [GeolocatorLocationService]; tests gebruiken een nagemaakte versie.
abstract class LocationService {
  /// Mag de app de plaats gebruiken? Vraagt niets aan de speler.
  Future<LocationAccess> checkAccess();

  /// Toont de vraag van Android om de plaats te mogen gebruiken.
  Future<LocationAccess> requestAccess();

  /// De huidige plaats, of `null` als die niet te bepalen is.
  Future<LatLng?> currentPosition();

  /// Meldt elke verplaatsing van de speler.
  Stream<LatLng> positions();

  /// Meet de plaats zo nauwkeurig mogelijk om een wandeling op te nemen, met
  /// tijd en nauwkeurigheid. Op Android loopt dit als voorgrondservice met een
  /// melding, zodat het doorgaat als het scherm vergrendeld is.
  Stream<GpsPoint> trackPoints();

  /// Opent de instellingen van de app, waar de speler de toestemming alsnog
  /// kan geven.
  Future<void> openSettings();
}
