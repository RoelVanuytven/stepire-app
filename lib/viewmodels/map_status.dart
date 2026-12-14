/// In welke toestand het kaartscherm zich bevindt.
enum MapStatus {
  /// De kaart wordt geopend: toestemming nakijken, plaats zoeken, gemeenten
  /// ophalen.
  starting,

  /// De app heeft de plaats van de speler nog niet en legt eerst uit waarom
  /// ze die vraagt.
  needsPermission,

  /// De kaart is zichtbaar (straten kunnen nog bijladen).
  ready,

  /// De kaart kon niet geopend worden (bv. geen verbinding).
  error,
}
