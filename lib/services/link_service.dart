import 'package:url_launcher/url_launcher.dart';

/// Opent een link in de browser van de gsm (Wikipedia, MapComplete).
class LinkService {
  LinkService({Future<bool> Function(Uri uri)? open})
    : _open = open ?? _openInBrowser;

  final Future<bool> Function(Uri uri) _open;

  /// Opent [url]; `false` als dat niet lukte (geen browser, ongeldige link).
  Future<bool> open(String url) async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await _open(uri);
    } on Exception {
      return false;
    }
  }

  static Future<bool> _openInBrowser(Uri uri) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
