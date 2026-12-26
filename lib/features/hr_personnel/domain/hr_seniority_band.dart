/// Les quatre tranches d'ancienneté du personnel, en années révolues : moins
/// de 2 ans, 2 à 5, 6 à 10, plus de 10.
///
/// Un agent sans date d'entrée n'est dans **aucune** tranche : il se compte à
/// part, jamais parmi les plus récents.
enum HrSeniorityBand {
  underTwo('LT_2'),
  twoToFive('Y2_5'),
  sixToTen('Y6_10'),
  overTen('GT_10');

  /// Valeur du fil, partagée avec le serveur.
  final String wire;

  const HrSeniorityBand(this.wire);

  static HrSeniorityBand? fromWire(String? wire) =>
      values.where((band) => band.wire == wire).firstOrNull;

  static HrSeniorityBand? of(int? years) => switch (years) {
    null => null,
    < 2 => underTwo,
    <= 5 => twoToFive,
    <= 10 => sixToTen,
    _ => overTen,
  };
}
