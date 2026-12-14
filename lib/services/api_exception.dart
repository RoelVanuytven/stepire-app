/// Een fout bij het praten met de backend, met een melding die we aan de
/// gebruiker kunnen tonen.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  /// Begrijpelijke melding voor de gebruiker.
  final String message;

  /// HTTP-statuscode, of `null` als de server niet bereikt werd.
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
