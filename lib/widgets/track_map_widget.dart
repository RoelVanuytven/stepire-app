import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/widgets/map_attribution_widget.dart';
import 'package:stepire_app/widgets/player_marker_widget.dart';

/// Kaart met het spoor van één wandeling, op dezelfde effen achtergrond als
/// de spelkaart. Tijdens het opnemen volgt de kaart de speler ([follow]);
/// bij een bewaarde wandeling past het hele spoor in beeld.
class TrackMapWidget extends StatefulWidget {
  const TrackMapWidget({
    super.key,
    required this.track,
    this.playerColorHex,
    this.follow = false,
  });

  /// Het spoor.
  final List<LatLng> track;

  /// Kleur van de speler; met een kleur staat er een bolletje op het einde.
  final String? playerColorHex;

  /// `true` om de kaart mee te laten schuiven met het laatste punt.
  final bool follow;

  @override
  State<TrackMapWidget> createState() => _TrackMapWidgetState();
}

class _TrackMapWidgetState extends State<TrackMapWidget> {
  final MapController _controller = MapController();
  bool _isReady = false;

  @override
  void didUpdateWidget(TrackMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.follow && _isReady && widget.track.isNotEmpty) {
      _controller.move(widget.track.last, _controller.camera.zoom);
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
          ? MapConfig.fallbackCenter
          : widget.track.last,
      initialZoom: MapConfig.initialZoom + 1,
      initialCameraFit: canFit
          ? CameraFit.coordinates(
              coordinates: widget.track,
              padding: const EdgeInsets.all(32),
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
        if (widget.track.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.track,
                color: theme.colorScheme.primary,
                strokeWidth: MapConfig.ownedStreetWidth,
                borderColor: theme.colorScheme.surface,
                borderStrokeWidth: MapConfig.streetBorderWidth,
              ),
            ],
          ),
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
}
