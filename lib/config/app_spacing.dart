/// Vaste afstanden van het design system. Gebruik altijd deze waarden voor
/// padding en tussenruimte, nooit losse getallen: zo blijft elk scherm in
/// hetzelfde ritme (veelvouden van 4).
class AppSpacing {
  const AppSpacing._();

  /// 4: tussen een icoon en zijn tekst.
  static const double xs = 4;

  /// 8: tussen elementen die bij elkaar horen.
  static const double sm = 8;

  /// 12: tussen knoppen onder elkaar.
  static const double md = 12;

  /// 16: standaardrand van een scherm of kaart; tussen formuliervelden.
  static const double lg = 16;

  /// 24: rand van een formulierscherm; tussen groepen.
  static const double xl = 24;

  /// 32: voor de hoofdknop of tussen grote blokken.
  static const double xxl = 32;

  /// Breedste maat van een formulier, zodat het op een tablet niet uitrekt.
  static const double maxFormWidth = 420;

  /// Kleinste maat van iets waar je op tikt (toegankelijkheid).
  static const double minTapTarget = 48;
}
