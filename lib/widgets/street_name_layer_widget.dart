import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/street_label.dart';

/// Schrijft de straatnamen op de kaart, langs de straat en altijd leesbaar,
/// met een lichte rand rond de letters zodat ze loskomen van de lijnen.
///
/// - Pas vanaf zoom [minZoom]: verder uitgezoomd wordt het een brij.
/// - Enkel straten die op het scherm lang genoeg zijn voor hun naam; namen
///   die elkaar zouden raken, vallen weg ([StreetLabel.place]).
/// - Reageert niet op tikken: de kaart eronder blijft gewoon werken.
class StreetNameLayerWidget extends StatefulWidget {
  const StreetNameLayerWidget({
    super.key,
    required this.streets,
    this.minZoom = MapConfig.streetNamesMinZoom,
  });

  /// De straten waarvan de naam getoond mag worden.
  final List<Street> streets;

  /// Vanaf deze zoom verschijnen de namen.
  final double minZoom;

  @override
  State<StreetNameLayerWidget> createState() => _StreetNameLayerWidgetState();
}

class _StreetNameLayerWidgetState extends State<StreetNameLayerWidget> {
  /// Per naam de tekst, één keer opgemaakt: met en zonder rand.
  final Map<String, (TextPainter, TextPainter)> _painters = {};
  TextStyle? _style;
  Color? _halo;

  @override
  void dispose() {
    _disposePainters();
    super.dispose();
  }

  void _disposePainters() {
    for (final (TextPainter halo, TextPainter text) in _painters.values) {
      halo.dispose();
      text.dispose();
    }
    _painters.clear();
  }

  (TextPainter, TextPainter) _painter(String name) {
    return _painters.putIfAbsent(name, () {
      final TextStyle style = _style!;
      TextPainter make(TextStyle textStyle) => TextPainter(
        text: TextSpan(text: name, style: textStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      return (
        make(
          style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = MapConfig.streetNameHaloWidth
              ..strokeJoin = StrokeJoin.round
              ..color = _halo!,
          ),
        ),
        make(style),
      );
    });
  }

  /// `true` als de rechthoek rond [line] het zichtbare gebied raakt (ook een
  /// lange straat zonder punt in beeld die het scherm kruist).
  static bool _overlaps(List<LatLng> line, LatLngBounds visible) {
    if (line.isEmpty) return false;
    double south = line.first.latitude;
    double north = south;
    double west = line.first.longitude;
    double east = west;
    for (final LatLng point in line) {
      south = math.min(south, point.latitude);
      north = math.max(north, point.latitude);
      west = math.min(west, point.longitude);
      east = math.max(east, point.longitude);
    }
    return north >= visible.south &&
        south <= visible.north &&
        east >= visible.west &&
        west <= visible.east;
  }

  /// De langste lijn van een straat (meestal het grootste stuk).
  static List<LatLng> _longest(Street street) {
    List<LatLng> best = const [];
    double bestLength = -1;
    for (final List<LatLng> line in street.lines) {
      double length = 0;
      for (int i = 1; i < line.length; i++) {
        length +=
            (line[i].latitude - line[i - 1].latitude).abs() +
            (line[i].longitude - line[i - 1].longitude).abs();
      }
      if (length > bestLength) {
        best = line;
        bestLength = length;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final MapCamera camera = MapCamera.of(context);
    if (camera.zoom < widget.minZoom || widget.streets.isEmpty) {
      return const SizedBox.shrink();
    }
    final ThemeData theme = Theme.of(context);
    final TextStyle style = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.onSurface,
    );
    if (style != _style || theme.colorScheme.surface != _halo) {
      _disposePainters();
      _style = style;
      _halo = theme.colorScheme.surface;
    }
    final LatLngBounds visible = camera.visibleBounds;
    final List<StreetLabel> labels = StreetLabel.place(
      streets: [
        for (final Street street in widget.streets)
          if (street.lines.any((line) => _overlaps(line, visible)))
            (
              name: street.name,
              line: [
                for (final LatLng point in _longest(street))
                  camera.getOffsetFromOrigin(point),
              ],
            ),
      ],
      measure: (name) => _painter(name).$2.size,
      viewport: camera.size,
    );
    return IgnorePointer(
      child: CustomPaint(
        size: camera.size,
        painter: _StreetNamePainter(labels: labels, painterFor: _painter),
      ),
    );
  }
}

/// Tekent de gekozen namen, gedraaid langs hun straat.
class _StreetNamePainter extends CustomPainter {
  _StreetNamePainter({required this.labels, required this.painterFor});

  final List<StreetLabel> labels;
  final (TextPainter, TextPainter) Function(String name) painterFor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final StreetLabel label in labels) {
      final (TextPainter halo, TextPainter text) = painterFor(label.text);
      final Offset topLeft = Offset(-text.width / 2, -text.height / 2);
      canvas
        ..save()
        ..translate(label.center.dx, label.center.dy)
        ..rotate(label.angle);
      halo.paint(canvas, topLeft);
      text.paint(canvas, topLeft);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StreetNamePainter oldDelegate) =>
      oldDelegate.labels != labels;
}
