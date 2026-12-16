import 'dart:math' as math;
import 'dart:ui';

/// Waar en hoe de naam van één straat op de kaart komt: het midden van de
/// tekst op het scherm en de hoek (in radialen) langs de straat.
///
/// [place] kiest de plaatsen zoals een gewone kaart dat doet:
/// - de naam staat in het midden van de straat, langs haar richting;
/// - altijd leesbaar: nooit ondersteboven;
/// - enkel als de straat op het scherm lang genoeg is voor de naam;
/// - namen die elkaar zouden raken, vallen weg (de langste straten eerst).
class StreetLabel {
  const StreetLabel({
    required this.text,
    required this.center,
    required this.angle,
  });

  /// De straatnaam.
  final String text;

  /// Midden van de tekst, in schermpunten.
  final Offset center;

  /// Hoek van de tekst in radialen (tussen -pi/2 en pi/2: nooit ondersteboven).
  final double angle;

  /// Kiest de namen voor [streets]: per straat haar naam en haar langste lijn
  /// in schermpunten. [measure] geeft de grootte van een naam; [viewport] is
  /// het zichtbare stuk; [gap] de ruimte die minstens tussen twee namen moet.
  static List<StreetLabel> place({
    required List<({String name, List<Offset> line})> streets,
    required Size Function(String name) measure,
    required Size viewport,
    double gap = 4,
  }) {
    final Rect screen = Offset.zero & viewport;
    final List<({String name, List<Offset> line, double length})> candidates = [
      for (final street in streets)
        if (street.line.length >= 2)
          (name: street.name, line: street.line, length: _length(street.line)),
    ]..sort((a, b) => b.length.compareTo(a.length));

    final List<StreetLabel> labels = [];
    final List<Rect> taken = [];
    for (final candidate in candidates) {
      final Size size = measure(candidate.name);
      // De naam moet op de straat passen, met wat ruimte aan beide kanten.
      if (candidate.length < size.width + 2 * gap) continue;
      final double half = candidate.length / 2;
      final Offset from = _pointAt(candidate.line, half - size.width / 2);
      final Offset to = _pointAt(candidate.line, half + size.width / 2);
      final Offset center = (from + to) / 2;
      if (!screen.contains(center)) continue;
      double angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
      if (angle > math.pi / 2) angle -= math.pi;
      if (angle < -math.pi / 2) angle += math.pi;
      final Rect box = _bounds(center, size, angle).inflate(gap);
      if (taken.any(box.overlaps)) continue;
      taken.add(box);
      labels.add(
        StreetLabel(text: candidate.name, center: center, angle: angle),
      );
    }
    return labels;
  }

  static double _length(List<Offset> line) {
    double total = 0;
    for (int i = 1; i < line.length; i++) {
      total += (line[i] - line[i - 1]).distance;
    }
    return total;
  }

  /// Het punt op [distance] van het begin van [line].
  static Offset _pointAt(List<Offset> line, double distance) {
    double left = math.max(0, distance);
    for (int i = 1; i < line.length; i++) {
      final Offset step = line[i] - line[i - 1];
      final double length = step.distance;
      if (left <= length && length > 0) {
        return line[i - 1] + step * (left / length);
      }
      left -= length;
    }
    return line.last;
  }

  /// De rechthoek rond een gedraaide tekst (recht op het scherm).
  static Rect _bounds(Offset center, Size size, double angle) {
    final double cos = math.cos(angle).abs();
    final double sin = math.sin(angle).abs();
    return Rect.fromCenter(
      center: center,
      width: size.width * cos + size.height * sin,
      height: size.width * sin + size.height * cos,
    );
  }
}
