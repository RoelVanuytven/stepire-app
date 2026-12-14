/// Een fout bij het praten met de backend, met een melding die we aan de
/// gebruiker kunnen tonen.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  /// Begrijpelijke melding voor de gebruiker.
  final String message;

  /// HTTP-statuscode, of `null` als de server niet bereikt werd.
  final int? statusCode;

  /// Vaste foutcode van de backend (bv. `PLAYER_ALREADY_EXISTS`), of `null`.
  final String? code;

  /// `true` als de server niet bereikt werd (geen netwerk of geen antwoord).
  bool get isNetworkError => statusCode == null;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
