/// Mag de app de plaats van de speler gebruiken?
enum LocationAccess {
  /// De speler gaf toestemming.
  granted,

  /// Nog niet gevraagd, of de speler zei deze keer nee. Opnieuw vragen mag.
  denied,

  /// De speler zei "niet meer vragen": enkel nog aan te zetten in de
  /// instellingen van het toestel.
  deniedForever,

  /// Locatie staat uit op het toestel (gps uit).
  serviceOff,

  /// Het toestel kan geen plaats bepalen (bv. in een test of op een pc).
  unavailable;

  /// `true` als de toestemming enkel nog in de instellingen te geven is.
  bool get isDeniedForever => this == LocationAccess.deniedForever;

  /// Waarom er zonder toestemming geen wandeling opgenomen kan worden.
  String get recordMessage => switch (this) {
    LocationAccess.serviceOff =>
      'Zet de locatie van je gsm aan om een wandeling op te nemen.',
    LocationAccess.deniedForever =>
      'Geef Stepire toegang tot je locatie in de instellingen van je gsm.',
    _ => 'Zonder je locatie kan Stepire je wandeling niet opnemen.',
  };
}
