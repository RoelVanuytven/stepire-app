import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/map_attribution_widget.dart';
import 'package:stepire_app/widgets/player_marker_widget.dart';
import 'package:stepire_app/widgets/route_endpoint_widget.dart';
import 'package:stepire_app/widgets/street_layer_widget.dart';
import 'package:stepire_app/widgets/street_name_layer_widget.dart';

/// Kaart met het spoor van één wandeling, op dezelfde effen achtergrond als
/// de spelkaart, met de straten eronder in de kleur van hun eigenaar
/// ([streets]). Tijdens het opnemen volgt de kaart de speler ([follow]);
/// bij een bewaarde wandeling past het hele spoor in beeld. Zonder spoor
/// staat de kaart op [center] (je plaats vóór de start).
///
/// Bij een bewaarde wandeling ([routeColor] gezet) staat je route centraal:
/// een dikke lijn in jouw kleur met begin en einde, op grijze straten
/// ([showOwners] `false`). Tijdens het opnemen blijven de kleuren van de
/// eigenaars en is het spoor een stippellijn.
class TrackMapWidget extends StatefulWidget {
  const TrackMapWidget({
    super.key,
    required this.track,
    this.playerColorHex,
    this.follow = false,
    this.streets = const [],
    this.center,
    this.plannedRoute = const [],
    this.routeColor,
    this.showOwners = true,
    this.playerName,
  });

  /// Het spoor.
  final List<LatLng> track;

  /// Kleur van de speler; met een kleur staat er een bolletje op het einde.
  final String? playerColorHex;

  /// `true` om de kaart mee te laten schuiven met het laatste punt.
  final bool follow;

  /// De straten onder het spoor.
  final List<Street> streets;

  /// Waar de kaart staat zolang er geen spoor is.
  final LatLng? center;

  /// Een geplande lus, breed en doorschijnend onder het spoor.
  final List<LatLng> plannedRoute;

  /// Kleur van de route bij een bewaarde wandeling: een dikke, doorlopende
  /// lijn met begin en einde. Zonder kleur: een stippellijn (opnemen).
  final Color? routeColor;

  /// `false`: de straten grijs, zonder kleuren van eigenaars.
  final bool showOwners;

  /// Naam van de speler: zijn straten springen eruit.
  final String? playerName;

  @override
  State<TrackMapWidget> createState() => _TrackMapWidgetState();
}

class _TrackMapWidgetState extends State<TrackMapWidget> {
  final MapController _controller = MapController();
  bool _isReady = false;

  @override
  void didUpdateWidget(TrackMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isReady) return;
    if (widget.follow && widget.track.isNotEmpty) {
      _controller.move(widget.track.last, _controller.camera.zoom);
    } else if (widget.track.isEmpty &&
        widget.center != null &&
        widget.center != oldWidget.center) {
      _controller.move(widget.center!, _controller.camera.zoom);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  MapOptions _options(ThemeData theme) {
    final bool canFit = !widget.follow && widget.track.length >= 2;
    return MapOptions(
      initialCenter: widget.track.isEmpty
          ? (widget.center ?? MapConfig.fallbackCenter)
          : widget.track.last,
      initialZoom: MapConfig.initialZoom + 1,
      initialCameraFit: canFit
          ? CameraFit.coordinates(
              coordinates: widget.track,
              padding: const EdgeInsets.all(AppSpacing.xxl),
              maxZoom: MapConfig.maxZoom,
            )
          : null,
      minZoom: MapConfig.minZoom,
      maxZoom: MapConfig.maxZoom,
      backgroundColor: theme.colorScheme.surface,
      backgroundGridOptions: null,
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
      onMapReady: () => _isReady = true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? color = widget.playerColorHex;

    return FlutterMap(
      mapController: _controller,
      options: _options(theme),
      children: [
        if (widget.streets.isNotEmpty)
          StreetLayerWidget(
            streets: widget.streets,
            showOwners: widget.showOwners,
            myName: widget.playerName,
          ),
        // De gekozen lus tijdens het opnemen, breed en doorschijnend.
        if (widget.plannedRoute.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.plannedRoute,
                color: theme.colorScheme.secondary.withValues(alpha: 0.7),
                strokeWidth: MapConfig.ownedStreetWidth * 2,
              ),
            ],
          ),
        if (widget.routeColor != null && widget.track.length >= 2)
          _route(widget.routeColor!, theme),
        if (widget.routeColor == null && widget.track.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.track,
                color: theme.colorScheme.onSurface,
                strokeWidth: MapConfig.freeStreetWidth,
                borderColor: theme.colorScheme.surface,
                borderStrokeWidth: MapConfig.streetBorderWidth,
                pattern: StrokePattern.dashed(segments: const [12, 6]),
              ),
            ],
          ),
        StreetNameLayerWidget(streets: widget.streets),
        if (widget.routeColor != null && widget.track.length >= 2)
          _endpoints(widget.routeColor!),
        if (color != null && widget.track.isNotEmpty)
          MarkerLayer(
            markers: [
              Marker(
                point: widget.track.last,
                width: PlayerMarkerWidget.size,
                height: PlayerMarkerWidget.size,
                child: PlayerMarkerWidget(colorHex: color),
              ),
            ],
          ),
        const MapAttributionWidget(),
      ],
    );
  }

  /// Je route bij een bewaarde wandeling: dikke lijn met witte rand.
  Widget _route(Color color, ThemeData theme) {
    return PolylineLayer(
      polylines: [
        Polyline(
          points: widget.track,
          color: color,
          strokeWidth: MapConfig.routeWidth,
          borderColor: theme.colorScheme.surface,
          borderStrokeWidth: MapConfig.routeBorderWidth,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      ],
    );
  }

  /// Een open bolletje bij het begin en een vlag bij het einde (boven de
  /// straatnamen).
  Widget _endpoints(Color color) {
    return MarkerLayer(
      markers: [
        for (final (LatLng point, bool isFinish) in [
          (widget.track.first, false),
          (widget.track.last, true),
        ])
          Marker(
            point: point,
            width: RouteEndpointWidget.size,
            height: RouteEndpointWidget.size,
            child: RouteEndpointWidget(color: color, isFinish: isFinish),
          ),
      ],
    );
  }
}
