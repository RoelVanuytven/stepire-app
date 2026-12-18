import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/map_attribution_widget.dart';
import 'package:stepire_app/widgets/player_marker_widget.dart';
import 'package:stepire_app/widgets/street_layer_widget.dart';
import 'package:stepire_app/widgets/street_name_layer_widget.dart';

/// De spelkaart zelf: een effen achtergrond in de kleur van het thema met
/// daarop de straten en de speler. Er zijn bewust geen kaarttegels van
/// OpenStreetMap: de kaart toont enkel wat bij het spel hoort en heeft geen
/// extra internetverkeer nodig.
class GameMapWidget extends StatelessWidget {
  const GameMapWidget({
    super.key,
    required this.mapController,
    required this.initialCenter,
    required this.streets,
    required this.playerColorHex,
    this.playerName,
    required this.onMoved,
    required this.onStreetTap,
    this.playerPosition,
    this.markers = const [],
    this.routeLine = const [],
    this.overlayTileUrl,
  });

  /// Waarmee het scherm de kaart kan verplaatsen.
  final MapController mapController;

  /// Waar de kaart opent.
  final LatLng initialCenter;

  /// De straten om te tekenen.
  final List<Street> streets;

  /// Kleur van de speler als `#RRGGBB`.
  final String playerColorHex;

  /// Naam van de speler: zijn straten springen eruit.
  final String? playerName;

  /// Het nieuwe midden van de kaart nadat de speler ze versleepte.
  final ValueChanged<LatLng> onMoved;

  /// De straat waarop de speler tikte.
  final ValueChanged<Street> onStreetTap;

  /// Waar de speler is, of `null` als we dat niet weten.
  final LatLng? playerPosition;

  /// Extra markers boven de straten (bv. de schatkist).
  final List<Marker> markers;

  /// Een gekozen lus, breed en doorschijnend boven de straten.
  final List<LatLng> routeLine;

  /// Tegels over de kaart (radarbeeld), met `{z}`, `{x}` en `{y}`, of null.
  final String? overlayTileUrl;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final LatLng? position = playerPosition;

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: MapConfig.initialZoom,
        minZoom: MapConfig.minZoom,
        maxZoom: MapConfig.maxZoom,
        backgroundColor: theme.colorScheme.surface,
        // flutter_map tekent standaard een ruitjespatroon als er geen kaarttegels
        // zijn. Wij willen een effen achtergrond.
        backgroundGridOptions: null,
        // Draaien staat uit: het noorden blijft boven, dat leest makkelijker.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onPositionChanged: (camera, hasGesture) => onMoved(camera.center),
      ),
      children: [
        if (overlayTileUrl != null)
          Opacity(
            opacity: 0.6,
            child: TileLayer(
              urlTemplate: overlayTileUrl,
              userAgentPackageName: 'be.stepire.stepire_app',
              maxNativeZoom: 7,
            ),
          ),
        StreetLayerWidget(
          streets: streets,
          onStreetTap: onStreetTap,
          myName: playerName,
        ),
        if (routeLine.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: routeLine,
                color: theme.colorScheme.secondary.withValues(alpha: 0.7),
                strokeWidth: MapConfig.ownedStreetWidth * 2,
              ),
            ],
          ),
        StreetNameLayerWidget(streets: streets),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
        if (position != null)
          MarkerLayer(
            markers: [
              Marker(
                point: position,
                width: PlayerMarkerWidget.size,
                height: PlayerMarkerWidget.size,
                child: PlayerMarkerWidget(colorHex: playerColorHex),
              ),
            ],
          ),
        MapAttributionWidget(
          extra: overlayTileUrl == null ? null : 'Radar: LibreWXR',
        ),
      ],
    );
  }
}
