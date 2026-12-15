import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/municipality.dart';

/// Zoekt in de lijst van gemeenten (sinds 0.17.0 heel België, ±565).
///
/// Geen eigen toestand: elk scherm met een gemeentekiezer (kaart, rankings,
/// offline) maakt er een met zijn lijst en vraagt de treffers op. Zoeken
/// gebeurt zonder hoofdletters en zonder accenten ("liege" vindt "Liège").
class MunicipalitySearchViewModel {
  const MunicipalitySearchViewModel(this.municipalities);

  /// Alle gemeenten waarin gezocht wordt.
  final List<Municipality> municipalities;

  static const Distance _distance = Distance();

  /// Gemeenten waarvan de naam [query] bevat, de namen die ermee beginnen
  /// eerst; hoogstens [limit]. Zonder zoektekst: de ingeladen gemeenten,
  /// de dichtste bij [near] eerst (of op naam).
  List<Municipality> search(String query, {LatLng? near, int limit = 6}) {
    final String wanted = normalize(query.trim());
    final List<Municipality> found = municipalities
        .where(
          (municipality) => wanted.isEmpty
              ? municipality.loaded
              : normalize(municipality.name).contains(wanted),
        )
        .toList();
    found.sort((a, b) {
      if (wanted.isNotEmpty) {
        final bool aStarts = normalize(a.name).startsWith(wanted);
        final bool bStarts = normalize(b.name).startsWith(wanted);
        if (aStarts != bStarts) return aStarts ? -1 : 1;
      }
      if (near != null) {
        return _distance(near, a.center).compareTo(_distance(near, b.center));
      }
      return a.name.compareTo(b.name);
    });
    return found.take(limit).toList();
  }

  /// De gemeente waarin [position] ligt (volgens haar kader; liggen er meer
  /// kaders over de plaats, dan die met het dichtste midden), of null.
  Municipality? containing(LatLng position) {
    Municipality? best;
    double bestDistance = double.infinity;
    for (final Municipality municipality in municipalities) {
      final bounds = municipality.bounds;
      if (bounds == null ||
          !bounds.contains(position.latitude, position.longitude)) {
        continue;
      }
      final double distance = _distance(position, municipality.center);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = municipality;
      }
    }
    return best;
  }

  /// Kleine letters zonder accenten, om te vergelijken.
  static String normalize(String text) {
    const String from = 'àáâäãåèéêëìíîïòóôöõùúûüýÿçñ';
    const String to = 'aaaaaaeeeeiiiiooooouuuuyycn';
    final StringBuffer out = StringBuffer();
    for (final int rune in text.toLowerCase().runes) {
      final String char = String.fromCharCode(rune);
      final int index = from.indexOf(char);
      out.write(index < 0 ? char : to[index]);
    }
    return out.toString();
  }
}
