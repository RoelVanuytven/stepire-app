import 'package:share_plus/share_plus.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/walk.dart';

/// Delen via het deelmenu van de gsm (WhatsApp, Messenger, mail …).
class ShareService {
  ShareService({Future<void> Function(String text)? share})
    : _share = share ?? _shareWithSystem;

  final Future<void> Function(String text) _share;

  /// Deelt een korte tekst over [walk].
  Future<void> shareWalk(Walk walk) => _share(walkText(walk));

  /// De tekst die gedeeld wordt, bv. "Ik wandelde 2,3 km met Stepire en
  /// verdiende 184 punten. 2 straten veroverd: Kerkstraat, Molenweg."
  static String walkText(Walk walk) {
    final StringBuffer text = StringBuffer(
      'Ik wandelde ${Formatters.distance(walk.distanceMeters)} met Stepire',
    );
    text.write(walk.isPending ? '.' : ' en verdiende ${walk.points} punten.');
    final List<String> conquered = walk.streets
        .where((street) => street.conquered)
        .map((street) => street.name)
        .toList();
    if (conquered.length == 1) {
      text.write(' Ik veroverde de ${conquered.single}!');
    } else if (conquered.length > 1) {
      text.write(
        ' ${conquered.length} straten veroverd: ${conquered.join(', ')}.',
      );
    }
    text.write(' Wandel je mee?');
    return text.toString();
  }

  static Future<void> _shareWithSystem(String text) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: 'Mijn wandeling met Stepire'),
    );
  }
}
