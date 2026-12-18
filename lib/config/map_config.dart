import 'package:latlong2/latlong.dart';

/// Vaste instellingen van de spelkaart, op één plaats.
class MapConfig {
  const MapConfig._();

  /// Waar de kaart opent als we de speler niet kunnen plaatsen en de backend
  /// nog geen gemeenten kent: ongeveer het midden van Balen, Mol en Geel.
  static const LatLng fallbackCenter = LatLng(51.19, 5.12);

  /// Zoomniveau bij het openen: ongeveer een wijk.
  static const double initialZoom = 15;

  /// Verst uitgezoomd: ongeveer een hele gemeente.
  static const double minZoom = 12;

  /// Dichtst ingezoomd: een paar huizen.
  static const double maxZoom = 18;

  /// Tot welke ring rond de speler we straten laden: 0 = het eigen vak,
  /// 1 = de 8 vakken errond, 2 = de 16 daarrond. Samen 25 vakken.
  static const int maxRing = 2;

  /// Dikte van een straat zonder eigenaar, in pixels.
  static const double freeStreetWidth = 3;

  /// Dikte van een veroverde straat: iets dikker, zodat ze opvalt.
  static const double ownedStreetWidth = 5;

  /// Dikte van je eigen straten: het dikst, met een donkere rand, zodat je
  /// ze herkent zonder op de kleur te moeten letten.
  static const double myStreetWidth = 7;

  /// Lichte rand rond elke straat, zodat kruisende straten leesbaar blijven.
  static const double streetBorderWidth = 1.5;

  /// Breedte van je route bij een bewaarde wandeling (boven de straten).
  static const double routeWidth = 6;

  /// Witte rand rond je route, zodat ze loskomt van de straten eronder.
  static const double routeBorderWidth = 2;

  /// Vanaf deze zoom staan de straatnamen op de kaart: dezelfde zoom als
  /// bij het openen ([initialZoom]), zodat de namen er meteen staan. Verder
  /// uitgezoomd zouden ze over elkaar vallen.
  static const double streetNamesMinZoom = initialZoom;

  /// Lichte rand rond de letters van een straatnaam.
  static const double streetNameHaloWidth = 3;
}
