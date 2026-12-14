/// In welke toestand de app zit wat inloggen betreft.
enum AuthStatus {
  /// Bij het starten: we weten nog niet of er een token bewaard is.
  unknown,

  /// Niemand ingelogd: toon het welkomscherm.
  signedOut,

  /// Ingelogd: toon de app.
  signedIn,
}
