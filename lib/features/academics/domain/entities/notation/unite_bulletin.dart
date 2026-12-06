/// L'unité du bulletin d'une classe, dite par l'archétype de sa grille : un
/// bulletin par période (semestre, trimestre), ou un par étape (CPL : quatre
/// étapes à plat, sans semestre, le bulletin de l'étape 4 étant l'annuel).
enum UniteBulletin {
  periode,
  etape;

  /// `PERIODE` | `ETAPE`. Absent ou inconnu : par période, comme une classe
  /// sans grille.
  static UniteBulletin fromApi(Object? value) =>
      value == 'ETAPE' ? UniteBulletin.etape : UniteBulletin.periode;

  bool get parEtape => this == UniteBulletin.etape;
}
