/// La couleur d'un résultat : rouge sous 50 %, ocre de 50 à 69 %, vert à
/// partir de 70 %.
enum MarkBand {
  low,
  middle,
  high;

  /// Le pourcentage se juge **tel qu'affiché**, à l'unité : « 70 % » ne doit
  /// jamais s'écrire en ocre.
  static MarkBand of(double percent) {
    final shown = percent.round();
    if (shown < 50) return MarkBand.low;
    return shown < 70 ? MarkBand.middle : MarkBand.high;
  }
}
