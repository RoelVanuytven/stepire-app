/// Validatie van de formuliervelden. Zelfde regels als de backend, zodat de
/// speler de fout meteen bij het veld ziet, nog voor er iets verstuurd wordt.
///
/// Elke methode geeft `null` terug als de waarde goed is, anders de melding.
class Validators {
  const Validators._();

  static final RegExp _playerNamePattern = RegExp(
    r'^[\p{L}0-9_-]+$',
    unicode: true,
  );
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Spelersnaam: 3 tot 20 letters, cijfers, _ of -.
  static String? playerName(String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return 'Kies een spelersnaam';
    if (name.length < 3) return 'Minstens 3 tekens';
    if (name.length > 20) return 'Hoogstens 20 tekens';
    if (!_playerNamePattern.hasMatch(name)) {
      return 'Enkel letters, cijfers, _ en -';
    }
    return null;
  }

  /// E-mailadres: verplicht en van de vorm naam@domein.be.
  static String? email(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return 'Vul je e-mailadres in';
    if (!_emailPattern.hasMatch(email)) return 'Dit is geen geldig e-mailadres';
    return null;
  }

  /// Nieuw wachtwoord: minstens 8 tekens (hoogstens 72, de grens van BCrypt).
  static String? newPassword(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) return 'Kies een wachtwoord';
    if (password.length < 8) return 'Minstens 8 tekens';
    if (password.length > 72) return 'Hoogstens 72 tekens';
    return null;
  }

  /// Wachtwoord bij het inloggen: enkel verplicht.
  static String? requiredPassword(String? value) {
    return (value ?? '').isEmpty ? 'Vul je wachtwoord in' : null;
  }

  /// Herhaling van het wachtwoord: moet gelijk zijn aan [original].
  static String? repeatPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Herhaal je wachtwoord';
    return value == original ? null : 'De wachtwoorden zijn niet gelijk';
  }

  /// Groepsnaam: 3 tot 40 tekens.
  static String? groupName(String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return 'Geef de groep een naam';
    if (name.length < 3) return 'Minstens 3 tekens';
    if (name.length > 40) return 'Hoogstens 40 tekens';
    return null;
  }

  /// Uitleg bij een groep: niet verplicht, hoogstens 300 tekens.
  static String? groupDescription(String? value) {
    return (value ?? '').trim().length > 300 ? 'Hoogstens 300 tekens' : null;
  }

  /// Naar wie of wat een straat genoemd is: 3 tot 120 tekens.
  static String? namedAfter(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) return 'Vul in naar wie of wat de straat genoemd is';
    if (text.length < 3) return 'Minstens 3 tekens';
    if (text.length > 120) return 'Hoogstens 120 tekens';
    return null;
  }

  /// Wikidata-id: niet verplicht; anders Q met cijfers, bv. Q2183476.
  static String? wikidataId(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) return null;
    return RegExp(r'^Q[1-9][0-9]{0,10}$').hasMatch(text)
        ? null
        : 'Een Wikidata-id begint met Q, bv. Q2183476';
  }

  /// Uitleg bij een voorstel: niet verplicht, hoogstens 500 tekens.
  static String? storyNote(String? value) {
    return (value ?? '').trim().length > 500 ? 'Hoogstens 500 tekens' : null;
  }
}
