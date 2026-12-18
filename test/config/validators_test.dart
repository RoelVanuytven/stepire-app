import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/validators.dart';

void main() {
  group('spelersnaam', () {
    test('een gewone naam is goed', () {
      expect(Validators.playerName('StapGraaf42'), isNull);
      expect(Validators.playerName('Baron-van_Balen'), isNull);
      expect(Validators.playerName('Zoë'), isNull);
    });

    test('leeg, te kort, te lang of met vreemde tekens geeft een melding', () {
      expect(Validators.playerName(''), 'Kies een spelersnaam');
      expect(Validators.playerName('ab'), 'Minstens 3 tekens');
      expect(Validators.playerName('a' * 21), 'Hoogstens 20 tekens');
      expect(Validators.playerName('Stap Graaf'), isNotNull);
      expect(Validators.playerName('stap@graaf'), isNotNull);
    });
  });

  group('e-mailadres', () {
    test('een geldig adres is goed', () {
      expect(Validators.email('stap@example.com'), isNull);
      expect(Validators.email('  stap@example.com '), isNull);
    });

    test('leeg of zonder @ of domein geeft een melding', () {
      expect(Validators.email(''), 'Vul je e-mailadres in');
      expect(Validators.email('stap'), isNotNull);
      expect(Validators.email('stap@example'), isNotNull);
    });
  });

  group('wachtwoord', () {
    test('minstens 8 tekens', () {
      expect(Validators.newPassword('wandelen123'), isNull);
      expect(Validators.newPassword('kort'), 'Minstens 8 tekens');
      expect(Validators.newPassword(''), 'Kies een wachtwoord');
    });

    test('de herhaling moet gelijk zijn', () {
      expect(Validators.repeatPassword('wandelen123', 'wandelen123'), isNull);
      expect(
        Validators.repeatPassword('wandelen124', 'wandelen123'),
        'De wachtwoorden zijn niet gelijk',
      );
    });
  });

  group('kleuren', () {
    test('fromHex en toHex zijn elkaars omgekeerde', () {
      expect(AppColors.toHex(AppColors.fromHex('#8A6A88')), '#8A6A88');
      expect(AppColors.toHex(AppColors.terracotta), '#C4552D');
    });

    test('een onleesbare kleur wordt terracotta', () {
      expect(AppColors.fromHex('rood'), AppColors.terracottaDeep);
    });
  });

  test('voorstel voor een straatverhaal', () {
    expect(Validators.namedAfter(''), isNotNull);
    expect(Validators.namedAfter('ab'), 'Minstens 3 tekens');
    expect(Validators.namedAfter('Pastoor Peeters'), isNull);
    expect(Validators.wikidataId(''), isNull);
    expect(Validators.wikidataId('Q2183476'), isNull);
    expect(Validators.wikidataId('Q0'), isNotNull);
    expect(Validators.wikidataId('2183476'), isNotNull);
    expect(Validators.storyNote('x' * 501), 'Hoogstens 500 tekens');
    expect(Validators.storyNote(null), isNull);
  });
}
